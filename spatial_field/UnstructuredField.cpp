// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "SpatialField.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>
#include <unordered_map>

namespace anari_webgpu
{

namespace
{

// VTK's cell type numbers, which ANARI uses.
constexpr uint8_t kTetrahedron = 10, kHexahedron = 12, kWedge = 13, kPyramid = 14;

uint32_t cornersOf(uint8_t type)
{
  switch (type)
  {
    case kTetrahedron:
      return 4;
    case kHexahedron:
      return 8;
    case kWedge:
      return 6;
    case kPyramid:
      return 5;
    default:
      return 0;
  }
}

uint8_t typeWith(uint64_t corners)
{
  for (uint8_t type : { kTetrahedron, kHexahedron, kWedge, kPyramid })
    if (cornersOf(type) == corners)
      return type;
  return 0;
}

uint64_t indexAt(const Array1D& array, size_t i)
{
  return array.elementType() == ANARI_UINT64 ? array.beginAs<uint64_t>()[i]
                                             : array.beginAs<uint32_t>()[i];
}

bool holdsIndices(const Array1D* array)
{
  return array && (array->elementType() == ANARI_UINT32 || array->elementType() == ANARI_UINT64);
}

}

UnstructuredField::UnstructuredField(WebGPUDeviceGlobalState* s)
  : StructuredRegularField(s)
  , m_position(this)
  , m_vertexData(this)
  , m_cellData(this)
  , m_index(this)
  , m_cellType(this)
  , m_cellIndex(this)
{
}

void UnstructuredField::commitParameters()
{
  m_position = getParamObject<Array1D>("vertex.position");
  m_vertexData = getParamObject<Array1D>("vertex.data");
  m_cellData = getParamObject<Array1D>("cell.data");
  m_index = getParamObject<Array1D>("index");
  m_cellType = getParamObject<Array1D>("cell.type");
  m_cellIndex = getParamObject<Array1D>("cell.index");
}

const TetMesh& UnstructuredField::mesh() const
{
  return m_mesh;
}

MeshBuffers& UnstructuredField::meshBuffers() const
{
  return m_meshBuffers;
}

void UnstructuredField::loadValues()
{
  m_mesh.clear();
  if (!m_position || m_position->elementType() != ANARI_FLOAT32_VEC3 ||
    !holdsIndices(m_index.get()))
  {
    reportMessage(ANARI_SEVERITY_WARNING,
      "unstructured field needs 'vertex.position' (FLOAT32_VEC3) and 'index' (UINT32)");
    return;
  }
  if (!m_vertexData && !m_cellData)
  {
    reportMessage(ANARI_SEVERITY_WARNING, "unstructured field needs 'vertex.data' or 'cell.data'");
    return;
  }
  if (m_cellType && m_cellType->elementType() != ANARI_UINT8)
  {
    reportMessage(ANARI_SEVERITY_WARNING, "unstructured field: 'cell.type' must be UINT8");
    return;
  }
  if (m_cellIndex && !holdsIndices(m_cellIndex.get()))
  {
    reportMessage(ANARI_SEVERITY_WARNING, "unstructured field: 'cell.index' must be UINT32");
    return;
  }

  const float3* positions = m_position->beginAs<float3>();
  const size_t numVertices = m_position->totalSize();
  const size_t numIndices = m_index->totalSize();

  // Where each cell starts in the index array, and its type. Without 'cell.type' a cell's type
  // follows from its number of corners, and without 'cell.index' the cells follow each other.
  struct Cell
  {
    uint64_t first;
    uint8_t type;
  };
  std::vector<Cell> cells;
  if (m_cellIndex)
  {
    const size_t count = m_cellIndex->totalSize();
    for (size_t c = 0; c < count; c++)
    {
      const uint64_t first = indexAt(*m_cellIndex, c);
      const uint64_t end = c + 1 < count ? indexAt(*m_cellIndex, c + 1) : numIndices;
      const uint8_t type = m_cellType && c < m_cellType->totalSize()
        ? m_cellType->beginAs<uint8_t>()[c]
        : typeWith(end > first ? end - first : 0);
      cells.push_back({ first, type });
    }
  }
  else
  {
    uint64_t first = 0;
    const size_t count = m_cellType ? m_cellType->totalSize() : numIndices / 4;
    for (size_t c = 0; c < count; c++)
    {
      const uint8_t type = m_cellType ? m_cellType->beginAs<uint8_t>()[c] : kTetrahedron;
      cells.push_back({ first, type });
      first += cornersOf(type);
    }
  }

  auto cellValid = [&](const Cell& cell)
  {
    const uint32_t corners = cornersOf(cell.type);
    if (corners == 0 || cell.first + corners > numIndices)
      return false;
    for (uint32_t k = 0; k < corners; k++)
      if (indexAt(*m_index, cell.first + k) >= numVertices)
        return false;
    return true;
  };

  float3 lower(std::numeric_limits<float>::max()), upper(std::numeric_limits<float>::lowest());
  size_t numValid = 0;
  for (const Cell& cell : cells)
  {
    if (!cellValid(cell))
      continue;
    numValid++;
    for (uint32_t k = 0; k < cornersOf(cell.type); k++)
    {
      const float3 p = positions[indexAt(*m_index, cell.first + k)];
      lower = linalg::min(lower, p);
      upper = linalg::max(upper, p);
    }
  }
  if (numValid < cells.size())
    reportMessage(ANARI_SEVERITY_WARNING,
      "unstructured field: %zu of %zu cells have an unknown type or indices out of range",
      cells.size() - numValid, cells.size());
  if (numValid == 0)
    return;

  // Vertices at the same position rank the same, so that cells with corners of their own still
  // meet face to face.
  std::vector<uint32_t> order(numVertices);
  {
    struct Key
    {
      uint32_t x, y, z;
      bool operator==(const Key& o) const { return x == o.x && y == o.y && z == o.z; }
    };
    struct Hash
    {
      size_t operator()(const Key& k) const
      {
        return size_t(k.x) * 73856093u ^ size_t(k.y) * 19349663u ^ size_t(k.z) * 83492791u;
      }
    };
    std::unordered_map<Key, uint32_t, Hash> first;
    first.reserve(numVertices);
    for (uint32_t v = 0; v < numVertices; v++)
    {
      const float3 p = positions[v] + float3(0.f);
      Key key;
      std::memcpy(&key, &p, sizeof(key));
      order[v] = first.emplace(key, v).first->second;
    }
  }

  std::vector<float> vertexValues;
  if (m_vertexData)
  {
    vertexValues.resize(numVertices, 0.f);
    const size_t count = std::min<size_t>(numVertices, m_vertexData->totalSize());
    for (size_t v = 0; v < count; v++)
      vertexValues[v] =
        readAsAttributeValueFlat(m_vertexData->begin(), m_vertexData->elementType(), v).x;
  }

  std::vector<TetMesh::Corners> tets;
  std::vector<float> tetValues;
  for (size_t c = 0; c < cells.size(); c++)
  {
    const Cell& cell = cells[c];
    if (!cellValid(cell))
      continue;
    uint32_t corners[8];
    for (uint32_t k = 0; k < cornersOf(cell.type); k++)
      corners[k] = uint32_t(indexAt(*m_index, cell.first + k));
    TetMesh::split(cell.type, corners, order.data(), tets, positions);
    if (!m_vertexData)
      tetValues.resize(tets.size(),
        c < m_cellData->totalSize()
          ? readAsAttributeValueFlat(m_cellData->begin(), m_cellData->elementType(), c).x
          : 0.f);
  }
  m_mesh.build(positions, uint32_t(numVertices), m_vertexData ? vertexValues.data() : nullptr, tets,
    tetValues, order.data());

  // About eight voxels per cell, between 32^3 and 160^3 in all, and as cubic as the bounds allow.
  const float3 extent = linalg::max(upper - lower, float3(1e-20f));
  const float target = std::clamp(8.f * float(numValid), 32768.f, 4096000.f);
  const float step = std::cbrt(extent.x * extent.y * extent.z / target);
  uint3 dims;
  for (int a = 0; a < 3; a++)
    dims[a] = uint32_t(std::clamp(std::ceil(extent[a] / step) + 1.f, 2.f, 512.f));
  resize(dims, kInvalidSample);
  m_origin = lower;
  m_spacing = extent / float3(dims - 1u);

  for (size_t t = 0; t < tets.size(); t++)
  {
    float3 p[4];
    float v[4];
    for (int k = 0; k < 4; k++)
    {
      p[k] = positions[tets[t][k]];
      v[k] = m_vertexData ? vertexValues[tets[t][k]] : tetValues[t];
    }
    const linalg::mat<float, 3, 3> edges(p[1] - p[0], p[2] - p[0], p[3] - p[0]);
    if (std::abs(linalg::determinant(edges)) < 1e-30f)
      continue;
    const linalg::mat<float, 3, 3> toWeights = linalg::inverse(edges);
    const float3 low = linalg::min(linalg::min(p[0], p[1]), linalg::min(p[2], p[3]));
    const float3 high = linalg::max(linalg::max(p[0], p[1]), linalg::max(p[2], p[3]));
    uint3 first, last;
    for (int a = 0; a < 3; a++)
    {
      first[a] = uint32_t(std::max(std::ceil((low[a] - m_origin[a]) / m_spacing[a] - 1e-4f), 0.f));
      last[a] = uint32_t(std::clamp(
        std::floor((high[a] - m_origin[a]) / m_spacing[a] + 1e-4f), 0.f, float(dims[a] - 1)));
    }
    for (uint32_t z = first.z; z <= last.z; z++)
    {
      for (uint32_t y = first.y; y <= last.y; y++)
      {
        for (uint32_t x = first.x; x <= last.x; x++)
        {
          const float3 at = m_origin + float3(uint3(x, y, z)) * m_spacing;
          const float3 w = linalg::mul(toWeights, at - p[0]);
          const float w0 = 1.f - w.x - w.y - w.z;
          if (std::min({ w0, w.x, w.y, w.z }) < -1e-4f)
            continue;
          m_values[(size_t(z) * dims.y + y) * dims.x + x] =
            w0 * v[0] + w.x * v[1] + w.y * v[2] + w.z * v[3];
        }
      }
    }
  }
}

} // namespace anari_webgpu

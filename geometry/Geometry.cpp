// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#include "Geometry.h"
// std
#include <algorithm>
#include <iterator>

namespace anari_webgpu {

Geometry::Geometry(WebGPUDeviceGlobalState *s) : Object(ANARI_GEOMETRY, s) {}

Geometry *Geometry::createInstance(
    std::string_view subtype, WebGPUDeviceGlobalState *s)
{
  if (subtype == "triangle")
    return new TriangleGeometry(s);
  if (subtype == "quad")
    return new QuadGeometry(s);
  return (Geometry *)new UnknownObject(ANARI_GEOMETRY, s);
}

// TriangleGeometry ///////////////////////////////////////////////////////////

static const char *kAttributeNames[5] = {
    "color", "attribute0", "attribute1", "attribute2", "attribute3"};

TriangleGeometry::TriangleGeometry(WebGPUDeviceGlobalState *s, uint32_t corners)
    : Geometry(s), m_corners(corners)
{}

void TriangleGeometry::commitParameters()
{
  m_vertex_position = getParamObject<Array1D>("vertex.position");
  m_vertex_normal = getParamObject<Array1D>("vertex.normal");
  for (int i = 0; i < 5; i++) {
    const std::string name = kAttributeNames[i];
    m_vertex_attributes[i] = getParamObject<Array1D>("vertex." + name);
    m_primitive_attributes[i] = getParamObject<Array1D>("primitive." + name);
  }
  m_index = getParamObject<Array1D>("primitive.index");

  if (!m_vertex_position) {
    reportMessage(ANARI_SEVERITY_WARNING,
        "missing 'vertex.position' on %s geometry",
        quads() ? "quad" : "triangle");
  }
}

bool TriangleGeometry::isValid() const
{
  return m_vertex_position;
}

const float *TriangleGeometry::vertexPositions() const
{
  return m_vertex_position ? (const float *)m_vertex_position->data() : nullptr;
}

uint32_t TriangleGeometry::numVertices() const
{
  return m_vertex_position ? (uint32_t)m_vertex_position->totalSize() : 0;
}

static std::vector<float4> readColors(const Array1D *array, size_t count)
{
  std::vector<float4> colors(count, DEFAULT_ATTRIBUTE_VALUE);
  if (array) {
    const size_t n = std::min(count, array->size());
    for (size_t i = 0; i < n; i++)
      colors[i] =
          readAsAttributeValueFlat(array->begin(), array->elementType(), i);
  }
  return colors;
}

std::vector<float4> TriangleGeometry::attribute(
    const std::string &name, bool &perPrimitive) const
{
  perPrimitive = false;
  const auto it =
      std::find(std::begin(kAttributeNames), std::end(kAttributeNames), name);
  if (it == std::end(kAttributeNames))
    return readColors(nullptr, numVertices());
  const size_t i = it - std::begin(kAttributeNames);
  if (m_vertex_attributes[i])
    return readColors(m_vertex_attributes[i].ptr, numVertices());
  if (m_primitive_attributes[i]) {
    perPrimitive = true;
    std::vector<float4> values =
        readColors(m_primitive_attributes[i].ptr, numPrimitives());
    if (!quads())
      return values;
    std::vector<float4> perTriangle(numTriangles());
    for (uint32_t t = 0; t < perTriangle.size(); t++)
      perTriangle[t] = values[primitiveOf(t)];
    return perTriangle;
  }
  return readColors(nullptr, numVertices());
}

const float *TriangleGeometry::vertexNormals() const
{
  return m_vertex_normal ? (const float *)m_vertex_normal->data() : nullptr;
}

std::vector<uint32_t> TriangleGeometry::triangleIndices() const
{
  const uint32_t n = numPrimitives();
  const uint32_t *index = m_index ? (const uint32_t *)m_index->data() : nullptr;
  std::vector<uint32_t> corners(size_t(n) * m_corners);
  for (size_t i = 0; i < corners.size(); i++)
    corners[i] = index ? index[i] : uint32_t(i);
  if (!quads())
    return corners;

  std::vector<uint32_t> triangles(size_t(n) * 6);
  for (uint32_t q = 0; q < n; q++) {
    const uint32_t *c = &corners[q * 4];
    const uint32_t split[6] = {c[0], c[1], c[3], c[2], c[3], c[1]};
    std::copy(split, split + 6, &triangles[q * 6]);
  }
  return triangles;
}

uint32_t TriangleGeometry::numPrimitives() const
{
  if (m_index)
    return (uint32_t)m_index->totalSize();
  return numVertices() / m_corners;
}

uint32_t TriangleGeometry::numTriangles() const
{
  return numPrimitives() * (m_corners - 2);
}

uint32_t TriangleGeometry::primitiveOf(uint32_t triangle) const
{
  return quads() ? triangle / 2 : triangle;
}

bool TriangleGeometry::quads() const
{
  return m_corners == 4;
}

QuadGeometry::QuadGeometry(WebGPUDeviceGlobalState *s) : TriangleGeometry(s, 4)
{}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Geometry *);

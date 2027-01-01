// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "SpatialField.h"

#include <nanovdb/NanoVDB.h>

#include <cmath>
#include <cstring>

namespace anari_webgpu
{

NanoVDBField::NanoVDBField(WebGPUDeviceGlobalState* s)
  : StructuredRegularField(s)
  , m_blob(this)
{
}

void NanoVDBField::commitParameters()
{
  m_blob = getParamObject<Array1D>("data");
  m_nearest = getParamString("filter", "linear") == "nearest";
}

void NanoVDBField::loadValues()
{
  if (!m_blob || m_blob->elementType() != ANARI_UINT8 ||
    m_blob->totalSize() < sizeof(nanovdb::GridData))
  {
    reportMessage(ANARI_SEVERITY_WARNING, "nanovdb field needs 'data', a UINT8 array with a grid");
    return;
  }

  // NanoVDB reads its grid in place and expects it aligned, which the array need not be.
  struct alignas(NANOVDB_DATA_ALIGNMENT) Block
  {
    uint8_t bytes[NANOVDB_DATA_ALIGNMENT];
  };
  const size_t size = m_blob->totalSize();
  std::vector<Block> aligned((size + sizeof(Block) - 1) / sizeof(Block));
  std::memcpy(aligned.data(), m_blob->begin(), size);

  const auto* data = reinterpret_cast<const nanovdb::GridData*>(aligned.data());
  if (!data->isValid() || data->mGridSize > size)
  {
    reportMessage(ANARI_SEVERITY_WARNING,
      "nanovdb field: 'data' is not a grid that NanoVDB %d.%d reads", NANOVDB_MAJOR_VERSION_NUMBER,
      NANOVDB_MINOR_VERSION_NUMBER);
    return;
  }
  if (data->mGridType != nanovdb::GridType::Float)
  {
    reportMessage(ANARI_SEVERITY_WARNING, "nanovdb field: only grids of floats are read");
    return;
  }

  const auto* grid = reinterpret_cast<const nanovdb::NanoGrid<float>*>(aligned.data());
  const nanovdb::CoordBBox box = grid->indexBBox();
  if (box.empty())
    return;
  const nanovdb::Vec3d voxel = grid->voxelSize();
  const nanovdb::Vec3d corner =
    grid->indexToWorld(nanovdb::Vec3d(box.min()[0], box.min()[1], box.min()[2]));
  const nanovdb::Vec3d next =
    grid->indexToWorld(nanovdb::Vec3d(box.min()[0] + 1, box.min()[1] + 1, box.min()[2] + 1));
  for (int a = 0; a < 3; a++)
  {
    if (std::abs((next[a] - corner[a]) - voxel[a]) > 1e-4 * voxel[a])
    {
      reportMessage(
        ANARI_SEVERITY_WARNING, "nanovdb field: the grid is rotated or sheared, which is not read");
      return;
    }
  }

  // A grid with more voxels than this in its bounding box is read at every second, third, ...
  // voxel.
  const uint64_t limit = 1ull << 26;
  const nanovdb::Coord extent = box.dim();
  int stride = 1;
  auto count = [&](int a) { return uint64_t((extent[a] + stride - 1) / stride); };
  while (count(0) * count(1) * count(2) > limit)
    stride++;
  if (stride > 1)
    reportMessage(ANARI_SEVERITY_WARNING,
      "nanovdb field: the grid spans %d x %d x %d voxels and is read at every %d voxels", extent[0],
      extent[1], extent[2], stride);

  resize(uint3(uint32_t(count(0)), uint32_t(count(1)), uint32_t(count(2))), 0.f);
  m_origin = float3(float(corner[0]), float(corner[1]), float(corner[2]));
  m_spacing = float3(float(voxel[0]), float(voxel[1]), float(voxel[2])) * float(stride);
  auto accessor = grid->getAccessor();
  for (uint32_t z = 0; z < m_dims.z; z++)
    for (uint32_t y = 0; y < m_dims.y; y++)
      for (uint32_t x = 0; x < m_dims.x; x++)
        m_values[(size_t(z) * m_dims.y + y) * m_dims.x + x] =
          accessor.getValue(nanovdb::Coord(box.min()[0] + int(x) * stride,
            box.min()[1] + int(y) * stride, box.min()[2] + int(z) * stride));
}

} // namespace anari_webgpu

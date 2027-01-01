// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "GpuCache.h"
#include "Object.h"
#include "array/Array1D.h"
#include "array/Array3D.h"
#include "spatial_field/TetMesh.h"

#include <array>
#include <vector>

namespace anari_webgpu
{

struct SpatialField : public Object
{
  SpatialField(WebGPUDeviceGlobalState* d);
  ~SpatialField() override = default;
  static SpatialField* createInstance(std::string_view subtype, WebGPUDeviceGlobalState* d);
};

// The value of a voxel that lies outside its field. It is low enough that a sample blended with
// it stays below the limit that invalidSample() tests.
constexpr float kInvalidSample = -1e37f;

inline bool invalidSample(float value)
{
  return value < -1e30f;
}

struct FieldBuffers
{
  CachedBuffer voxels;
  CachedBuffer ranges;
  CacheKey key;
};

struct MeshBuffers
{
  CachedBuffer vertices;
  CachedBuffer tets;
  CachedBuffer shell;
  CacheKey key;
};

struct StructuredRegularField : public SpatialField
{
  static constexpr uint32_t kCellSize = 8;

  StructuredRegularField(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  void finalize() override;
  bool isValid() const override;

  // Fills m_values, m_dims, m_origin and m_spacing.
  virtual void loadValues();

  float sampleVoxel(float3 voxel) const;

  float3 origin() const;
  float3 spacing() const;
  uint3 dims() const;
  float3 worldMin() const;
  float3 worldMax() const;
  bool nearestFilter() const;
  float stepSize() const;

  const std::vector<float>& values() const;
  uint3 cellDims() const;
  const std::vector<float2>& cellRanges() const;
  FieldBuffers& buffers() const;

protected:
  float valueAt(uint32_t x, uint32_t y, uint32_t z) const;
  void resize(uint3 dims, float value);

  float3 m_origin{ 0.f, 0.f, 0.f };
  float3 m_spacing{ 1.f, 1.f, 1.f };
  uint3 m_dims{ 0u, 0u, 0u };
  bool m_nearest{ false };
  std::vector<float> m_values;
  uint3 m_cellDims{ 0u, 0u, 0u };
  std::vector<float2> m_cellRanges;
  mutable FieldBuffers m_buffers;

private:
  void buildCellRanges();

  helium::ChangeObserverPtr<Array3D> m_data;
};

// Tetrahedra, hexahedra, wedges and pyramids. A volume renders the cells themselves, as the
// tetrahedra of mesh(). The isosurface code, and a volume whose mesh does not fit the device's
// buffers, read a regular grid that the cells are sampled onto like a structuredRegular field.
// Voxels of that grid outside every cell are invalid.
struct UnstructuredField : public StructuredRegularField
{
  UnstructuredField(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  void loadValues() override;

  const TetMesh& mesh() const;
  MeshBuffers& meshBuffers() const;

private:
  TetMesh m_mesh;
  mutable MeshBuffers m_meshBuffers;
  helium::ChangeObserverPtr<Array1D> m_position;
  helium::ChangeObserverPtr<Array1D> m_vertexData;
  helium::ChangeObserverPtr<Array1D> m_cellData;
  helium::ChangeObserverPtr<Array1D> m_index;
  helium::ChangeObserverPtr<Array1D> m_cellType;
  helium::ChangeObserverPtr<Array1D> m_cellIndex;
};

// A NanoVDB grid of floats, copied into a regular grid over the grid's bounding box.
struct NanoVDBField : public StructuredRegularField
{
  NanoVDBField(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  void loadValues() override;

private:
  helium::ChangeObserverPtr<Array1D> m_blob;
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::SpatialField*, ANARI_SPATIAL_FIELD);

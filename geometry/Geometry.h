// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "GpuCache.h"
#include "Object.h"
#include "array/Array1D.h"
// std
#include <string>
#include <vector>

namespace anari_webgpu {

struct GeometryBuffers
{
  CachedBuffer positions;
  CachedBuffer normals;
  CachedBuffer indices;
  CacheKey key;
  uint32_t count{0};
};

struct Geometry : public Object
{
  Geometry(WebGPUDeviceGlobalState *s);
  ~Geometry() override = default;
  static Geometry *createInstance(
      std::string_view subtype, WebGPUDeviceGlobalState *s);

  uint32_t primitiveId(uint32_t primitive) const;
  GeometryBuffers &buffers() const;

 protected:
  helium::IntrusivePtr<Array1D> m_primitive_id;

 private:
  mutable GeometryBuffers m_buffers;
};

struct TriangleGeometry : public Geometry
{
  TriangleGeometry(WebGPUDeviceGlobalState *s, uint32_t corners = 3);
  void commitParameters() override;
  bool isValid() const override;

  const float *vertexPositions() const;
  uint32_t numVertices() const;
  std::vector<float4> attribute(
      const std::string &name, bool &perPrimitive) const;
  const float *vertexNormals() const;
  std::vector<uint32_t> triangleIndices() const;
  uint32_t numPrimitives() const;
  uint32_t numTriangles() const;
  uint32_t primitiveOf(uint32_t triangle) const;
  bool quads() const;
  CacheKey shapeKey() const;
  CacheKey attributeKey(const std::string &name) const;

 private:
  uint32_t m_corners{3};
  helium::IntrusivePtr<Array1D> m_vertex_position;
  helium::IntrusivePtr<Array1D> m_vertex_normal;
  helium::IntrusivePtr<Array1D> m_vertex_attributes[5];
  helium::IntrusivePtr<Array1D> m_primitive_attributes[5];
  helium::IntrusivePtr<Array1D> m_index;
};

struct QuadGeometry : public TriangleGeometry
{
  QuadGeometry(WebGPUDeviceGlobalState *s);
};

enum GeometryShape : uint32_t
{
  SHAPE_TRIANGLES = 0,
  SHAPE_SPHERE = 1,
  SHAPE_CYLINDER = 2,
  SHAPE_CONE = 3,
  SHAPE_CURVE = 4,
};

struct RoundPrimitive
{
  float3 p0{0.f, 0.f, 0.f};
  float r0{0.f};
  float3 p1{0.f, 0.f, 0.f};
  float r1{0.f};
};

struct RoundGeometry : public Geometry
{
  RoundGeometry(WebGPUDeviceGlobalState *s, GeometryShape shape);
  void commitParameters() override;
  bool isValid() const override;

  GeometryShape shape() const;
  std::vector<RoundPrimitive> primitives() const;
  std::vector<uint32_t> caps() const;
  uint32_t numPrimitives() const;
  std::vector<float4> attribute(const std::string &name) const;
  CacheKey shapeKey() const;
  CacheKey attributeKey(const std::string &name) const;

 private:
  uint32_t numVertices() const;
  std::vector<uint32_t> indices() const;
  std::vector<uint2> endpoints() const;
  float radius(uint32_t primitive, uint32_t vertex) const;

  GeometryShape m_shape;
  helium::IntrusivePtr<Array1D> m_vertex_position;
  helium::IntrusivePtr<Array1D> m_vertex_radius;
  helium::IntrusivePtr<Array1D> m_primitive_radius;
  helium::IntrusivePtr<Array1D> m_vertex_cap;
  helium::IntrusivePtr<Array1D> m_index;
  helium::IntrusivePtr<Array1D> m_vertex_attributes[5];
  helium::IntrusivePtr<Array1D> m_primitive_attributes[5];
  float m_radius{1.f};
  std::string m_caps;
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Geometry *, ANARI_GEOMETRY);

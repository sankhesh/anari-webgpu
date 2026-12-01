// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "Object.h"
#include "array/Array1D.h"
// std
#include <string>
#include <vector>

namespace anari_webgpu {

struct Geometry : public Object
{
  Geometry(WebGPUDeviceGlobalState *s);
  ~Geometry() override = default;
  static Geometry *createInstance(
      std::string_view subtype, WebGPUDeviceGlobalState *s);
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

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Geometry *, ANARI_GEOMETRY);

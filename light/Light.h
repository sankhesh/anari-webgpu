// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "GpuCache.h"
#include "Object.h"
#include "array/Array2D.h"

#include <array>
#include <vector>

namespace anari_webgpu
{

enum LightType : uint32_t
{
  LIGHT_DIRECTIONAL = 0,
  LIGHT_POINT = 1,
  LIGHT_SPOT = 2,
  LIGHT_AREA = 3
};

struct LightRecord
{
  float3 position{ 0.f, 0.f, 0.f };
  uint32_t type{ LIGHT_DIRECTIONAL };
  float3 direction{ 0.f, 0.f, -1.f };
  float coneAngle{ 0.f };
  float3 emission{ 0.f, 0.f, 0.f };
  float coneSoftAngle{ 0.f };
  float softening{ 0.f };
  uint32_t sides{ 1 };
  float pad[2]{ 0.f, 0.f };
};

// Diffuse light from an environment: the radiance a Lambertian surface with a given normal
// reflects per unit of albedo, as nine spherical harmonics coefficients in the light's frame.
struct Environment
{
  float4 coefficients[9]{};
  mat4 toLocal{ linalg::identity };

  float3 radiance(const float3& normal) const;
};

LightRecord transformLight(const LightRecord& light, const mat4& xfm);
float3 evalLight(const LightRecord& light, const float3& position, float3& L);

struct Light : public Object
{
  Light(WebGPUDeviceGlobalState* d);
  ~Light() override = default;
  static Light* createInstance(std::string_view subtype, WebGPUDeviceGlobalState* d);

  virtual bool record(LightRecord& r) const;
  virtual void records(std::vector<LightRecord>& out) const;
};

struct DirectionalLight : public Light
{
  DirectionalLight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;
  bool record(LightRecord& r) const override;

private:
  float3 m_direction{ 0.f, 0.f, -1.f };
  float3 m_emission{ 1.f, 1.f, 1.f };
};

struct PointLight : public Light
{
  PointLight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;
  bool record(LightRecord& r) const override;

protected:
  float intensity(float powerToIntensity) const;

  float3 m_position{ 0.f, 0.f, 0.f };
  float3 m_emission{ 1.f, 1.f, 1.f };
};

// A rectangle that emits from a grid of points on it.
struct QuadLight : public Light
{
  QuadLight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;
  void records(std::vector<LightRecord>& out) const override;

private:
  float3 m_position{ 0.f, 0.f, 0.f };
  float3 m_edge1{ 1.f, 0.f, 0.f };
  float3 m_edge2{ 0.f, 1.f, 0.f };
  float3 m_radiance{ 1.f, 1.f, 1.f };
  uint32_t m_sides{ 1 };
  bool m_back{ false };
};

struct SpotLight : public PointLight
{
  SpotLight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;
  bool record(LightRecord& r) const override;

protected:
  float3 m_direction{ 0.f, 0.f, -1.f };
  float m_coneAngle{ 0.f };
  float m_coneSoftAngle{ 0.f };
};

// A spot light whose emitter is a disk or a ring. It emits from points spread over it.
struct RingLight : public SpotLight
{
  RingLight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  void records(std::vector<LightRecord>& out) const override;

private:
  float m_radius{ 0.f };
  float m_innerRadius{ 0.f };
};

struct HDRILight : public Light
{
  HDRILight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;

  bool visible() const;
  mat4 worldToLocal() const;
  float3 radianceAlong(const float3& localDirection) const;
  const std::array<float4, 9>& coefficients() const;
  CacheKey key() const;

private:
  float3 m_up{ 0.f, 0.f, 1.f };
  float3 m_direction{ 1.f, 0.f, 0.f };
  float3 m_scale{ 1.f, 1.f, 1.f };
  bool m_visible{ true };
  helium::IntrusivePtr<Array2D> m_radiance;
  mutable CacheKey m_coefficientsKey;
  mutable std::array<float4, 9> m_coefficients{};
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Light*, ANARI_LIGHT);

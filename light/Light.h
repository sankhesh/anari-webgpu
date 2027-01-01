// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "Object.h"

namespace anari_webgpu
{

enum LightType : uint32_t
{
  LIGHT_DIRECTIONAL = 0,
  LIGHT_POINT = 1,
  LIGHT_SPOT = 2
};

struct LightRecord
{
  float3 position{ 0.f, 0.f, 0.f };
  uint32_t type{ LIGHT_DIRECTIONAL };
  float3 direction{ 0.f, 0.f, -1.f };
  float coneAngle{ 0.f };
  float3 emission{ 0.f, 0.f, 0.f };
  float coneSoftAngle{ 0.f };
};

LightRecord transformLight(const LightRecord& light, const mat4& xfm);
float3 evalLight(const LightRecord& light, const float3& position, float3& L);

struct Light : public Object
{
  Light(WebGPUDeviceGlobalState* d);
  ~Light() override = default;
  static Light* createInstance(std::string_view subtype, WebGPUDeviceGlobalState* d);

  virtual bool record(LightRecord& r) const;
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

struct SpotLight : public PointLight
{
  SpotLight(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;
  bool record(LightRecord& r) const override;

private:
  float3 m_direction{ 0.f, 0.f, -1.f };
  float m_coneAngle{ 0.f };
  float m_coneSoftAngle{ 0.f };
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Light*, ANARI_LIGHT);

// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#include "Light.h"
// std
#include <algorithm>
#include <cmath>

namespace anari_webgpu {

static float coneWeight(float theta, float coneAngle, float coneSoftAngle)
{
  const float length = coneAngle - coneSoftAngle;
  if (length <= 0.f)
    return theta <= coneAngle ? 1.f : 0.f;
  const float t = std::clamp((theta - coneSoftAngle) / length, 0.f, 1.f);
  return 1.f - t * t * (3.f - 2.f * t);
}

static float3 normalizedOrZero(const float3 &v)
{
  const float l = linalg::length(v);
  return l > 0.f && std::isfinite(l) ? v / l : float3(0.f, 0.f, 0.f);
}

static float nonNegative(float v)
{
  return std::isfinite(v) ? std::max(v, 0.f) : 0.f;
}

LightRecord transformLight(const LightRecord &light, const mat4 &xfm)
{
  LightRecord r = light;
  r.position = linalg::mul(xfm, float4(light.position, 1.f)).xyz();
  r.direction =
      normalizedOrZero(linalg::mul(xfm, float4(light.direction, 0.f)).xyz());
  return r;
}

float3 evalLight(const LightRecord &light, const float3 &position, float3 &L)
{
  if (light.type == LIGHT_DIRECTIONAL) {
    L = -light.direction;
    return light.emission;
  }
  const float3 toLight = light.position - position;
  const float d2 = std::max(linalg::dot(toLight, toLight), 1e-8f);
  L = toLight / std::sqrt(d2);
  float weight = 1.f;
  if (light.type == LIGHT_SPOT) {
    const float c = std::clamp(linalg::dot(-L, light.direction), -1.f, 1.f);
    weight = coneWeight(std::acos(c), light.coneAngle, light.coneSoftAngle);
  }
  return light.emission * (weight / d2);
}

Light::Light(WebGPUDeviceGlobalState *s) : Object(ANARI_LIGHT, s) {}

Light *Light::createInstance(
    std::string_view subtype, WebGPUDeviceGlobalState *s)
{
  if (subtype == "directional")
    return new DirectionalLight(s);
  if (subtype == "point")
    return new PointLight(s);
  if (subtype == "spot")
    return new SpotLight(s);
  return (Light *)new UnknownObject(ANARI_LIGHT, s);
}

bool Light::record(LightRecord &) const
{
  return false;
}

// DirectionalLight ///////////////////////////////////////////////////////////

DirectionalLight::DirectionalLight(WebGPUDeviceGlobalState *s) : Light(s) {}

void DirectionalLight::commitParameters()
{
  m_direction = normalizedOrZero(
      getParam<float3>("direction", float3(0.f, 0.f, -1.f)));
  m_emission = getParam<float3>("color", float3(1.f, 1.f, 1.f))
      * nonNegative(getParam<float>("irradiance", 1.f));
}

bool DirectionalLight::isValid() const
{
  return m_direction != float3(0.f, 0.f, 0.f);
}

bool DirectionalLight::record(LightRecord &r) const
{
  if (!isValid())
    return false;
  r = LightRecord();
  r.type = LIGHT_DIRECTIONAL;
  r.direction = m_direction;
  r.emission = m_emission;
  return true;
}

// PointLight /////////////////////////////////////////////////////////////////

PointLight::PointLight(WebGPUDeviceGlobalState *s) : Light(s) {}

float PointLight::intensity(float powerToIntensity) const
{
  if (hasParam("intensity", ANARI_FLOAT32) || !hasParam("power", ANARI_FLOAT32))
    return nonNegative(getParam<float>("intensity", 1.f));
  return nonNegative(getParam<float>("power", 1.f)) * powerToIntensity;
}

void PointLight::commitParameters()
{
  m_position = getParam<float3>("position", float3(0.f, 0.f, 0.f));
  m_emission = getParam<float3>("color", float3(1.f, 1.f, 1.f))
      * intensity(1.f / (4.f * float(M_PI)));
}

bool PointLight::isValid() const
{
  return std::isfinite(m_position.x) && std::isfinite(m_position.y)
      && std::isfinite(m_position.z);
}

bool PointLight::record(LightRecord &r) const
{
  if (!isValid())
    return false;
  r = LightRecord();
  r.type = LIGHT_POINT;
  r.position = m_position;
  r.emission = m_emission;
  return true;
}

// SpotLight //////////////////////////////////////////////////////////////////

SpotLight::SpotLight(WebGPUDeviceGlobalState *s) : PointLight(s) {}

void SpotLight::commitParameters()
{
  m_position = getParam<float3>("position", float3(0.f, 0.f, 0.f));
  m_direction = normalizedOrZero(
      getParam<float3>("direction", float3(0.f, 0.f, -1.f)));
  float openingAngle = getParam<float>("openingAngle", float(M_PI));
  openingAngle = std::isfinite(openingAngle)
      ? std::clamp(openingAngle, 0.f, 2.f * float(M_PI))
      : float(M_PI);
  float falloffAngle = getParam<float>("falloffAngle", 0.1f);
  falloffAngle = std::isfinite(falloffAngle) ? falloffAngle : 0.1f;
  m_coneAngle = 0.5f * openingAngle;
  m_coneSoftAngle = m_coneAngle - std::clamp(falloffAngle, 0.f, m_coneAngle);

  const int steps = 1024;
  const float end = std::min(m_coneAngle, 0.5f * float(M_PI));
  float solidAngle = 0.f;
  for (int i = 0; i < steps; i++) {
    const float theta = (i + 0.5f) * end / steps;
    solidAngle += coneWeight(theta, m_coneAngle, m_coneSoftAngle)
        * std::cos(theta) * std::sin(theta);
  }
  solidAngle *= 2.f * float(M_PI) * end / steps;
  m_emission = getParam<float3>("color", float3(1.f, 1.f, 1.f))
      * intensity(solidAngle > 0.f ? 1.f / solidAngle : 0.f);
}

bool SpotLight::isValid() const
{
  return PointLight::isValid() && m_direction != float3(0.f, 0.f, 0.f);
}

bool SpotLight::record(LightRecord &r) const
{
  if (!isValid() || m_coneAngle <= 0.f)
    return false;
  r = LightRecord();
  r.type = LIGHT_SPOT;
  r.position = m_position;
  r.direction = m_direction;
  r.coneAngle = m_coneAngle;
  r.coneSoftAngle = m_coneSoftAngle;
  r.emission = m_emission;
  return true;
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Light *);

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "Light.h"
// std
#include <algorithm>
#include <cmath>

namespace anari_webgpu
{

static float coneWeight(float theta, float coneAngle, float coneSoftAngle)
{
  const float length = coneAngle - coneSoftAngle;
  if (length <= 0.f)
    return theta <= coneAngle ? 1.f : 0.f;
  const float t = std::clamp((theta - coneSoftAngle) / length, 0.f, 1.f);
  return 1.f - t * t * (3.f - 2.f * t);
}

static float3 normalizedOrZero(const float3& v)
{
  const float l = linalg::length(v);
  return l > 0.f && std::isfinite(l) ? v / l : float3(0.f, 0.f, 0.f);
}

static float nonNegative(float v)
{
  return std::isfinite(v) ? std::max(v, 0.f) : 0.f;
}

LightRecord transformLight(const LightRecord& light, const mat4& xfm)
{
  LightRecord r = light;
  r.position = linalg::mul(xfm, float4(light.position, 1.f)).xyz();
  r.direction = normalizedOrZero(linalg::mul(xfm, float4(light.direction, 0.f)).xyz());
  return r;
}

float3 evalLight(const LightRecord& light, const float3& position, float3& L)
{
  if (light.type == LIGHT_DIRECTIONAL)
  {
    L = -light.direction;
    return light.emission;
  }
  const float3 toLight = light.position - position;
  const float d2 = std::max(linalg::dot(toLight, toLight), 1e-8f);
  L = toLight / std::sqrt(d2);
  if (light.type == LIGHT_POINT)
    return light.emission / d2;
  const float c = std::clamp(linalg::dot(-L, light.direction), -1.f, 1.f);
  const float weight = coneWeight(std::acos(c), light.coneAngle, light.coneSoftAngle);
  if (light.type == LIGHT_SPOT)
    return light.emission * (weight / d2);
  const float facing = std::max(light.sides == 2 ? std::abs(c) : c, 0.f);
  return light.emission * (weight * facing / (d2 + light.softening));
}

float3 Environment::radiance(const float3& normal) const
{
  const float3 n = normalizedOrZero(linalg::mul(toLocal, float4(normal, 0.f)).xyz());
  const float4 r = coefficients[0] + coefficients[1] * n.y + coefficients[2] * n.z +
    coefficients[3] * n.x + coefficients[4] * (n.x * n.y) + coefficients[5] * (n.y * n.z) +
    coefficients[6] * (3.f * n.z * n.z - 1.f) + coefficients[7] * (n.x * n.z) +
    coefficients[8] * (n.x * n.x - n.y * n.y);
  return linalg::max(r.xyz(), float3(0.f));
}

Light::Light(WebGPUDeviceGlobalState* s)
  : Object(ANARI_LIGHT, s)
{
}

Light* Light::createInstance(std::string_view subtype, WebGPUDeviceGlobalState* s)
{
  if (subtype == "directional")
    return new DirectionalLight(s);
  if (subtype == "point")
    return new PointLight(s);
  if (subtype == "spot")
    return new SpotLight(s);
  if (subtype == "quad")
    return new QuadLight(s);
  if (subtype == "ring")
    return new RingLight(s);
  if (subtype == "hdri")
    return new HDRILight(s);
  return (Light*)new UnknownObject(ANARI_LIGHT, s);
}

bool Light::record(LightRecord&) const
{
  return false;
}

void Light::records(std::vector<LightRecord>& out) const
{
  LightRecord r;
  if (record(r))
    out.push_back(r);
}

// DirectionalLight ///////////////////////////////////////////////////////////

DirectionalLight::DirectionalLight(WebGPUDeviceGlobalState* s)
  : Light(s)
{
}

void DirectionalLight::commitParameters()
{
  m_direction = normalizedOrZero(getParam<float3>("direction", float3(0.f, 0.f, -1.f)));
  m_emission = getParam<float3>("color", float3(1.f, 1.f, 1.f)) *
    nonNegative(getParam<float>("irradiance", 1.f));
}

bool DirectionalLight::isValid() const
{
  return m_direction != float3(0.f, 0.f, 0.f);
}

bool DirectionalLight::record(LightRecord& r) const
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

PointLight::PointLight(WebGPUDeviceGlobalState* s)
  : Light(s)
{
}

float PointLight::intensity(float powerToIntensity) const
{
  if (hasParam("intensity", ANARI_FLOAT32) || !hasParam("power", ANARI_FLOAT32))
    return nonNegative(getParam<float>("intensity", 1.f));
  return nonNegative(getParam<float>("power", 1.f)) * powerToIntensity;
}

void PointLight::commitParameters()
{
  m_position = getParam<float3>("position", float3(0.f, 0.f, 0.f));
  m_emission =
    getParam<float3>("color", float3(1.f, 1.f, 1.f)) * intensity(1.f / (4.f * float(M_PI)));
}

bool PointLight::isValid() const
{
  return std::isfinite(m_position.x) && std::isfinite(m_position.y) && std::isfinite(m_position.z);
}

bool PointLight::record(LightRecord& r) const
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

SpotLight::SpotLight(WebGPUDeviceGlobalState* s)
  : PointLight(s)
{
}

void SpotLight::commitParameters()
{
  m_position = getParam<float3>("position", float3(0.f, 0.f, 0.f));
  m_direction = normalizedOrZero(getParam<float3>("direction", float3(0.f, 0.f, -1.f)));
  float openingAngle = getParam<float>("openingAngle", float(M_PI));
  openingAngle =
    std::isfinite(openingAngle) ? std::clamp(openingAngle, 0.f, 2.f * float(M_PI)) : float(M_PI);
  float falloffAngle = getParam<float>("falloffAngle", 0.1f);
  falloffAngle = std::isfinite(falloffAngle) ? falloffAngle : 0.1f;
  m_coneAngle = 0.5f * openingAngle;
  m_coneSoftAngle = m_coneAngle - std::clamp(falloffAngle, 0.f, m_coneAngle);

  const int steps = 1024;
  const float end = std::min(m_coneAngle, 0.5f * float(M_PI));
  float solidAngle = 0.f;
  for (int i = 0; i < steps; i++)
  {
    const float theta = (i + 0.5f) * end / steps;
    solidAngle +=
      coneWeight(theta, m_coneAngle, m_coneSoftAngle) * std::cos(theta) * std::sin(theta);
  }
  solidAngle *= 2.f * float(M_PI) * end / steps;
  m_emission = getParam<float3>("color", float3(1.f, 1.f, 1.f)) *
    intensity(solidAngle > 0.f ? 1.f / solidAngle : 0.f);
}

bool SpotLight::isValid() const
{
  return PointLight::isValid() && m_direction != float3(0.f, 0.f, 0.f);
}

bool SpotLight::record(LightRecord& r) const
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

// QuadLight //////////////////////////////////////////////////////////////////

QuadLight::QuadLight(WebGPUDeviceGlobalState* s)
  : Light(s)
{
}

void QuadLight::commitParameters()
{
  m_position = getParam<float3>("position", float3(0.f, 0.f, 0.f));
  m_edge1 = getParam<float3>("edge1", float3(1.f, 0.f, 0.f));
  m_edge2 = getParam<float3>("edge2", float3(0.f, 1.f, 0.f));
  const std::string side = getParamString("side", "front");
  m_sides = side == "both" ? 2 : 1;
  m_back = side == "back";

  const float area = linalg::length(linalg::cross(m_edge1, m_edge2));
  float radiance = 0.f;
  if (area > 0.f && std::isfinite(area))
  {
    if (hasParam("radiance", ANARI_FLOAT32))
      radiance = nonNegative(getParam<float>("radiance", 1.f));
    else if (hasParam("intensity", ANARI_FLOAT32) || !hasParam("power", ANARI_FLOAT32))
      radiance = nonNegative(getParam<float>("intensity", 1.f)) / area;
    else
      radiance = nonNegative(getParam<float>("power", 1.f)) / (float(M_PI) * area * float(m_sides));
  }
  m_radiance = getParam<float3>("color", float3(1.f, 1.f, 1.f)) * radiance;
}

bool QuadLight::isValid() const
{
  const float area = linalg::length(linalg::cross(m_edge1, m_edge2));
  return area > 0.f && std::isfinite(area) && std::isfinite(linalg::length(m_position));
}

void QuadLight::records(std::vector<LightRecord>& out) const
{
  if (!isValid())
    return;
  const int n = 4;
  const float3 normal = linalg::cross(m_edge1, m_edge2);
  const float cell = linalg::length(normal) / float(n * n);
  LightRecord r;
  r.type = LIGHT_AREA;
  r.direction = linalg::normalize(normal) * (m_back ? -1.f : 1.f);
  r.coneAngle = r.coneSoftAngle = float(M_PI);
  r.emission = m_radiance * cell;
  r.softening = cell / float(M_PI);
  r.sides = m_sides;
  for (int j = 0; j < n; j++)
  {
    for (int i = 0; i < n; i++)
    {
      r.position = m_position + m_edge1 * ((float(i) + 0.5f) / float(n)) +
        m_edge2 * ((float(j) + 0.5f) / float(n));
      out.push_back(r);
    }
  }
}

// RingLight //////////////////////////////////////////////////////////////////

RingLight::RingLight(WebGPUDeviceGlobalState* s)
  : SpotLight(s)
{
}

void RingLight::commitParameters()
{
  SpotLight::commitParameters();
  m_radius = nonNegative(getParam<float>("radius", 0.f));
  m_innerRadius = std::min(nonNegative(getParam<float>("innerRadius", 0.f)), m_radius);
  const float area = float(M_PI) * (m_radius * m_radius - m_innerRadius * m_innerRadius);
  if (area > 0.f && hasParam("radiance", ANARI_FLOAT32))
    m_emission = getParam<float3>("color", float3(1.f, 1.f, 1.f)) *
      (nonNegative(getParam<float>("radiance", 1.f)) * area);
}

void RingLight::records(std::vector<LightRecord>& out) const
{
  LightRecord r;
  if (!SpotLight::record(r))
    return;
  const float area = float(M_PI) * (m_radius * m_radius - m_innerRadius * m_innerRadius);
  if (area <= 0.f)
  {
    out.push_back(r);
    return;
  }
  const int rings = m_innerRadius > 0.5f * m_radius ? 1 : 2;
  const int perRing = 16 / rings;
  const float3 axis = m_direction;
  const float3 other = std::abs(axis.x) < 0.9f ? float3(1.f, 0.f, 0.f) : float3(0.f, 1.f, 0.f);
  const float3 u = linalg::normalize(linalg::cross(axis, other));
  const float3 v = linalg::cross(axis, u);
  const float cell = area / float(rings * perRing);
  r.type = LIGHT_AREA;
  r.emission = m_emission / float(rings * perRing);
  r.softening = cell / float(M_PI);
  for (int j = 0; j < rings; j++)
  {
    // The radius that halves the area of band j.
    const float inner2 = m_innerRadius * m_innerRadius;
    const float radius =
      std::sqrt(inner2 + (float(j) + 0.5f) / float(rings) * (m_radius * m_radius - inner2));
    for (int i = 0; i < perRing; i++)
    {
      const float phi = 2.f * float(M_PI) * (float(i) + 0.5f * float(j)) / float(perRing);
      r.position = m_position + radius * (std::cos(phi) * u + std::sin(phi) * v);
      out.push_back(r);
    }
  }
}

// HDRILight //////////////////////////////////////////////////////////////////

HDRILight::HDRILight(WebGPUDeviceGlobalState* s)
  : Light(s)
{
}

void HDRILight::commitParameters()
{
  m_up = normalizedOrZero(getParam<float3>("up", float3(0.f, 0.f, 1.f)));
  m_direction = normalizedOrZero(getParam<float3>("direction", float3(1.f, 0.f, 0.f)));
  m_scale =
    getParam<float3>("color", float3(1.f, 1.f, 1.f)) * nonNegative(getParam<float>("scale", 1.f));
  m_visible = getParam<bool>("visible", true);
  m_radiance = getParamObject<Array2D>("radiance");
  if (getParamString("layout", "equirectangular") != "equirectangular")
    reportMessage(ANARI_SEVERITY_WARNING, "hdri light: only the equirectangular layout is known");
}

bool HDRILight::isValid() const
{
  return m_radiance && m_radiance->size().x > 0 && m_radiance->size().y > 0 &&
    linalg::length(linalg::cross(m_up, m_direction)) > 1e-6f;
}

bool HDRILight::visible() const
{
  return m_visible;
}

// The first row of the image is straight down, and its center column is 'direction'.
mat4 HDRILight::worldToLocal() const
{
  const float3 down = -m_up;
  const float3 forward = -linalg::normalize(linalg::cross(down, m_direction));
  const float3 right = linalg::normalize(linalg::cross(forward, down));
  mat4 m = linalg::identity;
  m[0] = float4(right.x, forward.x, down.x, 0.f);
  m[1] = float4(right.y, forward.y, down.y, 0.f);
  m[2] = float4(right.z, forward.z, down.z, 0.f);
  return m;
}

float3 HDRILight::radianceAlong(const float3& d) const
{
  using anari::math::int2;
  const int w = int(m_radiance->size().x), h = int(m_radiance->size().y);
  const float theta = std::acos(std::clamp(d.z, -1.f, 1.f));
  float phi = std::atan2(d.y, d.x);
  if (phi < 0.f)
    phi += 2.f * float(M_PI);
  const float x = phi / (2.f * float(M_PI)) * float(w) - 0.5f;
  const float y = std::clamp(theta / float(M_PI) * float(h) - 0.5f, 0.f, float(h - 1));
  const int x0 = int(std::floor(x)), y0 = int(y);
  const float fx = x - float(x0), fy = y - float(y0);
  auto texel = [&](int i, int j)
  { return m_radiance->readAsAttributeValue(int2(((i % w) + w) % w, std::min(j, h - 1))).xyz(); };
  const float3 low = linalg::lerp(texel(x0, y0), texel(x0 + 1, y0), fx);
  const float3 high = linalg::lerp(texel(x0, y0 + 1), texel(x0 + 1, y0 + 1), fx);
  return linalg::lerp(low, high, fy) * m_scale;
}

CacheKey HDRILight::key() const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_radiance.ptr);
  return key;
}

const std::array<float4, 9>& HDRILight::coefficients() const
{
  using anari::math::int2;
  const CacheKey current = key();
  if (current == m_coefficientsKey)
    return m_coefficients;
  m_coefficientsKey = current;

  // A small image is sampled several times per texel, so that the sums over the sphere of the
  // basis functions stay accurate.
  const int w = int(m_radiance->size().x), h = int(m_radiance->size().y);
  const int rows = h * std::max(1, 64 / h), columns = w * std::max(1, 8 / w);
  std::array<float3, 9> sum{};
  for (int j = 0; j < rows; j++)
  {
    const float theta = (float(j) + 0.5f) / float(rows) * float(M_PI);
    const float solidAngle = (std::cos(float(j) / float(rows) * float(M_PI)) -
                               std::cos(float(j + 1) / float(rows) * float(M_PI))) *
      (2.f * float(M_PI) / float(columns));
    for (int i = 0; i < columns; i++)
    {
      const float phi = (float(i) + 0.5f) / float(columns) * 2.f * float(M_PI);
      const float3 d(
        std::sin(theta) * std::cos(phi), std::sin(theta) * std::sin(phi), std::cos(theta));
      const float3 radiance =
        m_radiance->readAsAttributeValue(int2(i * w / columns, j * h / rows)).xyz() * solidAngle;
      const float basis[9] = { 1.f, d.y, d.z, d.x, d.x * d.y, d.y * d.z, 3.f * d.z * d.z - 1.f,
        d.x * d.z, d.x * d.x - d.y * d.y };
      for (int k = 0; k < 9; k++)
        sum[k] += radiance * basis[k];
    }
  }
  // The squared basis constants, times the cosine lobe's weight for the band over pi.
  const float weight[9] = { 0.282095f * 0.282095f, 0.488603f * 0.488603f * 2.f / 3.f,
    0.488603f * 0.488603f * 2.f / 3.f, 0.488603f * 0.488603f * 2.f / 3.f,
    1.092548f * 1.092548f / 4.f, 1.092548f * 1.092548f / 4.f, 0.315392f * 0.315392f / 4.f,
    1.092548f * 1.092548f / 4.f, 0.546274f * 0.546274f / 4.f };
  for (int k = 0; k < 9; k++)
    m_coefficients[k] = float4(sum[k] * weight[k] * m_scale, 0.f);
  return m_coefficients;
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Light*);

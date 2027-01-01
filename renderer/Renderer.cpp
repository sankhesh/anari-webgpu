// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "Renderer.h"

#include <algorithm>

namespace anari_webgpu
{

Renderer::Renderer(WebGPUDeviceGlobalState* s)
  : Object(ANARI_RENDERER, s)
{
}

Renderer* Renderer::createInstance(std::string_view /* subtype */, WebGPUDeviceGlobalState* s)
{
  return new Renderer(s);
}

void Renderer::commitParameters()
{
  m_background = getParam<float4>("background", float4(float3(0.f), 1.f));
  m_backgroundImage = getParamObject<Array2D>("background");
  m_ambientRadiance = getParam<float>("ambientRadiance", 1.f);
  m_volumeSamplingRate = std::clamp(getParam<float>("volumeSamplingRate", 0.5f), 0.001f, 10.f);
}

float4 Renderer::background() const
{
  return m_background;
}

const Array2D* Renderer::backgroundImage() const
{
  return m_backgroundImage.ptr;
}

float4 Renderer::backgroundAt(float2 screen) const
{
  if (!m_backgroundImage)
    return m_background;
  const Array2D& image = *m_backgroundImage;
  const uint2 size(uint32_t(image.size().x), uint32_t(image.size().y));
  if (size.x == 0 || size.y == 0)
    return m_background;
  const float2 at = linalg::clamp(screen * float2(size) - 0.5f, float2(0.f), float2(size) - 1.f);
  const uint2 lower(uint32_t(at.x), uint32_t(at.y));
  const uint2 upper = linalg::min(lower + 1u, size - 1u);
  const float2 frac = at - float2(lower);
  using anari::math::int2;
  const float4 bottom = linalg::lerp(image.readAsAttributeValue(int2(lower.x, lower.y)),
    image.readAsAttributeValue(int2(upper.x, lower.y)), frac.x);
  const float4 top = linalg::lerp(image.readAsAttributeValue(int2(lower.x, upper.y)),
    image.readAsAttributeValue(int2(upper.x, upper.y)), frac.x);
  return linalg::lerp(bottom, top, frac.y);
}

CacheKey Renderer::backgroundKey() const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_backgroundImage.ptr);
  return key;
}

float Renderer::ambientRadiance() const
{
  return m_ambientRadiance;
}

float Renderer::volumeSamplingRate() const
{
  return m_volumeSamplingRate;
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Renderer*);

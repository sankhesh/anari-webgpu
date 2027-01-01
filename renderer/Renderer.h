// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "GpuCache.h"
#include "Object.h"
#include "array/Array2D.h"
#include <limits>

namespace anari_webgpu
{

struct PixelSample
{
  float4 color{ 0.f, 0.f, 0.f, 1.f };
  float depth{ std::numeric_limits<float>::max() };
  uint32_t primId{ ~0u };
  uint32_t objId{ ~0u };
  uint32_t instId{ ~0u };
  float3 normal{ 0.f, 0.f, 0.f };
  float3 albedo{ 0.f, 0.f, 0.f };

  PixelSample() = default;
  PixelSample(float4 c)
    : color(c)
  {
  }
  PixelSample(float4 c, float d)
    : color(c)
    , depth(d)
  {
  }
};

struct Renderer : public Object
{
  Renderer(WebGPUDeviceGlobalState* s);
  ~Renderer() override = default;

  static Renderer* createInstance(std::string_view subtype, WebGPUDeviceGlobalState* d);

  void commitParameters() override;

  float4 background() const;
  const Array2D* backgroundImage() const;
  float4 backgroundAt(float2 screen) const;
  CacheKey backgroundKey() const;
  float ambientRadiance() const;
  float volumeSamplingRate() const;

private:
  float4 m_background{ 0.f, 0.f, 0.f, 1.f };
  helium::IntrusivePtr<Array2D> m_backgroundImage;
  float m_ambientRadiance{ 1.f };
  float m_volumeSamplingRate{ 0.5f };
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Renderer*, ANARI_RENDERER);

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "GpuCache.h"
#include "Object.h"
#include "array/Array1D.h"

#include <string>
#include <vector>

namespace anari_webgpu
{

struct Sampler : public Object
{
  Sampler(WebGPUDeviceGlobalState* d);
  ~Sampler() override = default;
  static Sampler* createInstance(std::string_view subtype, WebGPUDeviceGlobalState* d);

  virtual float4 eval(float4 attribute) const;
  float4 eval(float2 uv) const { return eval(float4(uv.x, uv.y, 0.f, 1.f)); }
  virtual std::string inAttribute() const;
};

enum class SamplerWrap : uint32_t
{
  CLAMP_TO_EDGE,
  REPEAT,
  MIRROR_REPEAT
};

struct SamplerBuffers
{
  CachedBuffer texels;
  CacheKey key;
};

struct ImageSampler : public Sampler
{
  struct Params
  {
    mat4 inTransform{ linalg::identity };
    float4 inOffset{ 0.f, 0.f, 0.f, 0.f };
    mat4 outTransform{ linalg::identity };
    float4 outOffset{ 0.f, 0.f, 0.f, 0.f };
    bool linearFilter{ true };
    SamplerWrap wrap[3]{ SamplerWrap::CLAMP_TO_EDGE, SamplerWrap::CLAMP_TO_EDGE,
      SamplerWrap::CLAMP_TO_EDGE };
  };

  ImageSampler(WebGPUDeviceGlobalState* s, int dimensions);
  void commitParameters() override;
  bool isValid() const override;

  using Sampler::eval;
  float4 eval(float4 attribute) const override;
  std::string inAttribute() const override;

  const Params& params() const { return m_params; }
  uint3 size() const { return m_size; }
  std::vector<float4> texels() const;
  CacheKey texelKey() const;
  SamplerBuffers& buffers() const;

private:
  const void* imageData() const;
  float4 texel(int32_t x, int32_t y, int32_t z) const;

  int m_dimensions{ 2 };
  helium::IntrusivePtr<helium::Array> m_image;
  std::string m_inAttribute{ "attribute0" };
  Params m_params;
  uint3 m_size{ 0u, 0u, 0u };
  mutable SamplerBuffers m_buffers;
};

struct TransformSampler : public Sampler
{
  TransformSampler(WebGPUDeviceGlobalState* s);
  void commitParameters() override;

  using Sampler::eval;
  float4 eval(float4 attribute) const override;
  std::string inAttribute() const override;

private:
  std::string m_inAttribute{ "attribute0" };
  mat4 m_outTransform{ linalg::identity };
  float4 m_outOffset{ 0.f, 0.f, 0.f, 0.f };
};

struct PrimitiveSampler : public Sampler
{
  PrimitiveSampler(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  bool isValid() const override;

  float4 at(uint32_t primitive) const;
  CacheKey key() const;

private:
  helium::IntrusivePtr<Array1D> m_array;
  uint64_t m_offset{ 0 };
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Sampler*, ANARI_SAMPLER);

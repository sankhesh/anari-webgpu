// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "GpuCache.h"
#include "Object.h"
#include "array/Array1D.h"
#include "spatial_field/SpatialField.h"

#include <vector>

namespace anari_webgpu
{

struct Volume : public Object
{
  Volume(WebGPUDeviceGlobalState* d);
  ~Volume() override = default;
  static Volume* createInstance(std::string_view subtype, WebGPUDeviceGlobalState* d);

  void commitParameters() override;
  uint32_t id() const;

private:
  uint32_t m_id{ ~0u };
};

struct VolumeBuffers
{
  CachedBuffer tables;
  CachedBuffer extremes;
  CachedBuffer cells;
  CachedBuffer integral;
  CacheKey key;
  CacheKey integralKey;
};

// Composites stretches of a ray along which the value changes linearly, front to back. The
// opacity of a stretch is exact for the table, whatever its length.
struct SegmentIntegrator
{
  static constexpr float kOpaque = 0.999f;

  std::vector<float4> table;
  float valueMin{ 0.f };
  float valueScale{ 1.f };
  float unitDistance{ 1.f };
  float3 color{ 0.f, 0.f, 0.f };
  float alpha{ 0.f };

  float4 value(float s) const;
  float4 integral(float s) const;
  float4 mean(float s0, float s1) const;
  // Returns false once nothing behind the stretch can show.
  bool add(float t0, float t1, float value0, float value1);
};

struct TransferFunction1DVolume : public Volume
{
  static constexpr uint32_t kExtremesSize = 1024;
  static constexpr uint32_t kExtremesLevels = 11;
  static constexpr uint32_t kIntegralBins = 1024;

  TransferFunction1DVolume(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  void finalize() override;
  bool isValid() const override;

  const StructuredRegularField* field() const;

  float2 valueRange() const;
  float unitDistance() const;

  float normalized(float value) const;
  float4 colorOf(float normalized) const;
  float opacityOf(float normalized) const;

  const std::vector<float4>& colors() const;
  const std::vector<float>& opacities() const;
  std::vector<float2> opacityExtremes() const;
  // The transfer function at kIntegralBins + 1 values spread evenly over the value range, as the
  // extinction over one unit distance times the color, then the extinction. The first half of
  // the table is the integral over the range up to each of those values, and the second half is
  // the function at them. Between two values the function is linear.
  std::vector<float4> integralTable() const;
  VolumeBuffers& buffers() const;

private:
  helium::IntrusivePtr<SpatialField> m_field;
  helium::ChangeObserverPtr<Array1D> m_colorData;
  helium::ChangeObserverPtr<Array1D> m_opacityData;
  float4 m_uniformColor{ 1.f, 1.f, 1.f, 1.f };
  float m_uniformOpacity{ 1.f };
  float2 m_valueRange{ 0.f, 1.f };
  float m_unitDistance{ 1.f };
  std::vector<float4> m_colors;
  std::vector<float> m_opacities;
  mutable VolumeBuffers m_buffers;
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Volume*, ANARI_VOLUME);

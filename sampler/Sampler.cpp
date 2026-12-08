// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#include "Sampler.h"
#include "array/Array2D.h"
#include "array/Array3D.h"
#include <algorithm>
#include <cmath>

namespace anari_webgpu {

Sampler::Sampler(WebGPUDeviceGlobalState *s) : Object(ANARI_SAMPLER, s) {}

Sampler *Sampler::createInstance(
    std::string_view subtype, WebGPUDeviceGlobalState *s)
{
  if (subtype == "image1D")
    return new ImageSampler(s, 1);
  if (subtype == "image2D")
    return new ImageSampler(s, 2);
  if (subtype == "image3D")
    return new ImageSampler(s, 3);
  if (subtype == "transform")
    return new TransformSampler(s);
  if (subtype == "primitive")
    return new PrimitiveSampler(s);
  return (Sampler *)new UnknownObject(ANARI_SAMPLER, s);
}

float4 Sampler::eval(float4) const
{
  return float4(1.f, 1.f, 1.f, 1.f);
}

std::string Sampler::inAttribute() const
{
  return {};
}

static SamplerWrap wrapFromString(const std::string &s)
{
  if (s == "repeat")
    return SamplerWrap::REPEAT;
  if (s == "mirrorRepeat")
    return SamplerWrap::MIRROR_REPEAT;
  return SamplerWrap::CLAMP_TO_EDGE;
}

static int32_t wrapIndex(int32_t i, int32_t size, SamplerWrap wrap)
{
  switch (wrap) {
  case SamplerWrap::REPEAT:
    return ((i % size) + size) % size;
  case SamplerWrap::MIRROR_REPEAT: {
    const int32_t x = std::abs(i + (i < 0)) % (2 * size);
    return x >= size ? 2 * size - x - 1 : x;
  }
  default:
    return std::clamp(i, 0, size - 1);
  }
}

// ImageSampler ///////////////////////////////////////////////////////////////

ImageSampler::ImageSampler(WebGPUDeviceGlobalState *s, int dimensions)
    : Sampler(s), m_dimensions(dimensions)
{}

void ImageSampler::commitParameters()
{
  if (m_dimensions == 1)
    m_image = getParamObject<Array1D>("image");
  else if (m_dimensions == 2)
    m_image = getParamObject<Array2D>("image");
  else
    m_image = getParamObject<Array3D>("image");
  m_inAttribute = getParamString("inAttribute", "attribute0");
  m_params.linearFilter = getParamString("filter", "linear") != "nearest";
  for (int i = 0; i < 3; i++) {
    const std::string name = m_dimensions == 1
        ? std::string("wrapMode")
        : "wrapMode" + std::to_string(i + 1);
    m_params.wrap[i] = i < m_dimensions
        ? wrapFromString(getParamString(name, "clampToEdge"))
        : SamplerWrap::CLAMP_TO_EDGE;
  }
  m_params.inTransform = getParam<mat4>("inTransform", mat4(linalg::identity));
  m_params.inOffset = getParam<float4>("inOffset", float4(0.f, 0.f, 0.f, 0.f));
  m_params.outTransform =
      getParam<mat4>("outTransform", mat4(linalg::identity));
  m_params.outOffset =
      getParam<float4>("outOffset", float4(0.f, 0.f, 0.f, 0.f));

  m_size = uint3(0u, 0u, 0u);
  if (!m_image) {
    reportMessage(ANARI_SEVERITY_WARNING,
        "missing 'image' on image%dD sampler",
        m_dimensions);
    return;
  }

  if (m_dimensions == 1) {
    const auto *a = static_cast<const Array1D *>(m_image.ptr);
    m_size = uint3(uint32_t(a->size()), 1u, 1u);
  } else if (m_dimensions == 2) {
    const auto *a = static_cast<const Array2D *>(m_image.ptr);
    m_size = uint3(uint32_t(a->size(0)), uint32_t(a->size(1)), 1u);
  } else {
    const auto *a = static_cast<const Array3D *>(m_image.ptr);
    m_size = uint3(
        uint32_t(a->size(0)), uint32_t(a->size(1)), uint32_t(a->size(2)));
  }
}

bool ImageSampler::isValid() const
{
  return m_image && m_size.x > 0 && m_size.y > 0 && m_size.z > 0;
}

std::string ImageSampler::inAttribute() const
{
  return m_inAttribute;
}

const void *ImageSampler::imageData() const
{
  if (m_dimensions == 1)
    return static_cast<const Array1D *>(m_image.ptr)->begin();
  return m_image->data();
}

float4 ImageSampler::texel(int32_t x, int32_t y, int32_t z) const
{
  const size_t w = m_size.x;
  const size_t h = m_size.y;
  const size_t i =
      (size_t(wrapIndex(z, int32_t(m_size.z), m_params.wrap[2])) * h
          + size_t(wrapIndex(y, int32_t(h), m_params.wrap[1])))
          * w
      + size_t(wrapIndex(x, int32_t(w), m_params.wrap[0]));
  return readAsAttributeValueFlat(imageData(), m_image->elementType(), i);
}

float4 ImageSampler::eval(float4 attribute) const
{
  if (!isValid())
    return float4(1.f, 1.f, 1.f, 1.f);

  const float4 a =
      linalg::mul(m_params.inTransform, attribute) + m_params.inOffset;
  helium::Interpolant ip[3];
  for (int i = 0; i < 3; i++) {
    const float c =
        m_params.wrap[i] == SamplerWrap::REPEAT ? a[i] - std::floor(a[i]) : a[i];
    ip[i] = getInterpolant(c, m_size[i], true);
  }

  float4 v;
  if (m_params.linearFilter) {
    float4 slices[2];
    for (int k = 0; k < 2; k++) {
      const int32_t z = k == 0 ? ip[2].lower : ip[2].upper;
      const float4 v00 = texel(ip[0].lower, ip[1].lower, z);
      const float4 v01 = texel(ip[0].lower, ip[1].upper, z);
      const float4 v10 = texel(ip[0].upper, ip[1].lower, z);
      const float4 v11 = texel(ip[0].upper, ip[1].upper, z);
      slices[k] = linalg::lerp(linalg::lerp(v00, v01, ip[1].frac),
          linalg::lerp(v10, v11, ip[1].frac),
          ip[0].frac);
    }
    v = linalg::lerp(slices[0], slices[1], ip[2].frac);
  } else {
    auto nearest = [](const helium::Interpolant &i) {
      return i.frac < 0.5f ? i.lower : i.upper;
    };
    v = texel(nearest(ip[0]), nearest(ip[1]), nearest(ip[2]));
  }
  return linalg::mul(m_params.outTransform, v) + m_params.outOffset;
}

std::vector<float4> ImageSampler::texels() const
{
  std::vector<float4> t;
  if (!isValid())
    return t;
  t.resize(size_t(m_size.x) * m_size.y * m_size.z);
  const void *data = imageData();
  for (size_t i = 0; i < t.size(); i++)
    t[i] = readAsAttributeValueFlat(data, m_image->elementType(), i);
  return t;
}

CacheKey ImageSampler::texelKey() const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_image.ptr);
  return key;
}

SamplerBuffers &ImageSampler::buffers() const
{
  return m_buffers;
}

// TransformSampler ///////////////////////////////////////////////////////////

TransformSampler::TransformSampler(WebGPUDeviceGlobalState *s) : Sampler(s) {}

void TransformSampler::commitParameters()
{
  m_inAttribute = getParamString("inAttribute", "attribute0");
  m_outTransform = getParam<mat4>(
      "outTransform", getParam<mat4>("transform", mat4(linalg::identity)));
  m_outOffset = getParam<float4>("outOffset", float4(0.f, 0.f, 0.f, 0.f));
}

float4 TransformSampler::eval(float4 attribute) const
{
  return linalg::mul(m_outTransform, attribute) + m_outOffset;
}

std::string TransformSampler::inAttribute() const
{
  return m_inAttribute;
}

// PrimitiveSampler ///////////////////////////////////////////////////////////

PrimitiveSampler::PrimitiveSampler(WebGPUDeviceGlobalState *s) : Sampler(s) {}

void PrimitiveSampler::commitParameters()
{
  m_array = getParamObject<Array1D>("array");
  m_offset = 0;
  if (hasParam("inOffset", ANARI_UINT64))
    m_offset = getParam<uint64_t>("inOffset", 0);
  else if (hasParam("inOffset", ANARI_UINT32))
    m_offset = getParam<uint32_t>("inOffset", 0);
  if (!m_array)
    reportMessage(ANARI_SEVERITY_WARNING, "missing 'array' on primitive sampler");
}

bool PrimitiveSampler::isValid() const
{
  return m_array && m_array->size() > 0;
}

float4 PrimitiveSampler::at(uint32_t primitive) const
{
  if (!isValid())
    return DEFAULT_ATTRIBUTE_VALUE;
  const uint64_t i = std::min<uint64_t>(primitive + m_offset, m_array->size() - 1);
  return readAsAttributeValueFlat(
      m_array->begin(), m_array->elementType(), size_t(i));
}

CacheKey PrimitiveSampler::key() const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_array.ptr);
  return key;
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Sampler *);

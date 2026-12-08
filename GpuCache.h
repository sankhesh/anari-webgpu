// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "WebGPUDeviceGlobalState.h"
// helium
#include "helium/array/Array.h"
#include "helium/utility/TimeStamp.h"
// std
#include <array>
#include <cstdint>

typedef struct WGPUBufferImpl *WGPUBuffer;

namespace anari_webgpu {

struct CacheKey
{
  CacheKey &add(helium::TimeStamp stamp);
  CacheKey &addData(const helium::Array *array);
  CacheKey &addCommit(const helium::BaseObject *object);
  CacheKey &add(const CacheKey &other);

  bool operator==(const CacheKey &other) const;
  bool operator!=(const CacheKey &other) const;

 private:
  std::array<helium::TimeStamp, 16> m_stamps{};
  uint32_t m_count{0};
};

struct CachedBuffer
{
  CachedBuffer() = default;
  ~CachedBuffer();
  CachedBuffer(const CachedBuffer &) = delete;
  CachedBuffer &operator=(const CachedBuffer &) = delete;

  void upload(WebGPUDeviceGlobalState *state,
      const void *data,
      uint64_t bytes,
      const char *label);
  void reserve(
      WebGPUDeviceGlobalState *state, uint64_t bytes, const char *label);
  void release();

  WGPUBuffer buffer{nullptr};
  uint64_t size{0};
};

} // namespace anari_webgpu

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "GpuCache.h"
// webgpu
#include <webgpu/webgpu.h>
// std
#include <cassert>
#include <cstring>

namespace anari_webgpu
{

CacheKey& CacheKey::add(helium::TimeStamp stamp)
{
  assert(m_count < m_stamps.size());
  if (m_count < m_stamps.size())
    m_stamps[m_count++] = stamp;
  return *this;
}

CacheKey& CacheKey::add(const CacheKey& other)
{
  for (uint32_t i = 0; i < other.m_count; i++)
    add(other.m_stamps[i]);
  return *this;
}

CacheKey& CacheKey::addData(const helium::Array* array)
{
  return add(array ? array->lastDataModified() : 0);
}

CacheKey& CacheKey::addCommit(const helium::BaseObject* object)
{
  return add(object ? object->lastCommitted() : 0);
}

bool CacheKey::operator==(const CacheKey& other) const
{
  return m_count == other.m_count && m_stamps == other.m_stamps;
}

bool CacheKey::operator!=(const CacheKey& other) const
{
  return !(*this == other);
}

CachedBuffer::~CachedBuffer()
{
  release();
}

void CachedBuffer::reserve(WebGPUDeviceGlobalState* state, uint64_t bytes, const char* label)
{
  if (buffer && size == bytes)
    return;
  release();
  WGPUBufferDescriptor desc{};
  desc.label = WGPUStringView{ label, std::strlen(label) };
  desc.usage = WGPUBufferUsage_Storage | WGPUBufferUsage_CopyDst | WGPUBufferUsage_CopySrc;
  desc.size = bytes;
  buffer = wgpuDeviceCreateBuffer(state->wgpuDevice, &desc);
  size = bytes;
}

void CachedBuffer::upload(
  WebGPUDeviceGlobalState* state, const void* data, uint64_t bytes, const char* label)
{
  reserve(state, bytes, label);
  wgpuQueueWriteBuffer(state->wgpuQueue, buffer, 0, data, bytes);
  state->uploadedBytes += bytes;
}

void CachedBuffer::release()
{
  if (buffer)
    wgpuBufferRelease(buffer);
  buffer = nullptr;
  size = 0;
}

} // namespace anari_webgpu

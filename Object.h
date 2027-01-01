// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "WebGPUDeviceGlobalState.h"
#include "WebGPUMath.h"
// helium
#include "helium/BaseObject.h"
#include "helium/utility/ChangeObserverPtr.h"
// std
#include <string_view>

namespace anari_webgpu
{

struct Object : public helium::BaseObject
{
  Object(ANARIDataType type, WebGPUDeviceGlobalState* s);
  ~Object() override = default;

  bool getProperty(const std::string_view& name, ANARIDataType type, void* ptr, uint64_t size,
    uint32_t flags) override;

  void commitParameters() override;
  void finalize() override;

  bool isValid() const override;

  WebGPUDeviceGlobalState* deviceState() const;
};

struct UnknownObject : public Object
{
  UnknownObject(ANARIDataType type, WebGPUDeviceGlobalState* s);
  ~UnknownObject() override = default;
  bool isValid() const override;
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Object*, ANARI_OBJECT);

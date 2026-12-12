// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <webgpu/webgpu.h>
#if defined(__EMSCRIPTEN__)
#include <emscripten.h>
#endif

namespace anari_webgpu {

inline void waitFor(WGPUInstance instance, WGPUFuture future, const bool &done)
{
  while (!done) {
#if defined(__EMSCRIPTEN__)
    WGPUFutureWaitInfo info{future, false};
    if (wgpuInstanceWaitAny(instance, 1, &info, UINT64_MAX)
        != WGPUWaitStatus_Success)
      emscripten_sleep(0);
#else
    (void)future;
#endif
    wgpuInstanceProcessEvents(instance);
  }
}

} // namespace anari_webgpu

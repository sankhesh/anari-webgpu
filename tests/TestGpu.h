// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include <anari/anari.h>

#include <cstdio>
#include <cstdlib>

// With ANARI_WEBGPU_TEST_GPU set, a test is skipped unless the device renders on a GPU.
// The device looks for a GPU when its first object is created.
inline void skipWithoutGpu(ANARIDevice device)
{
  if (!std::getenv("ANARI_WEBGPU_TEST_GPU"))
    return;
  anariRelease(device, anariNewCamera(device, "perspective"));
  void* gpu = nullptr;
  anariGetProperty(
    device, device, "webgpu.device", ANARI_VOID_POINTER, &gpu, sizeof(gpu), ANARI_WAIT);
  if (gpu)
    return;
  printf("SKIPPED: no GPU device\n");
  std::exit(77);
}

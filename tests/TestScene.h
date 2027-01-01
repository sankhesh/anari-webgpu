// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "TestGpu.h"

#include <anari/anari_cpp.hpp>
#include <anari/anari_cpp/ext/linalg.h>

#include <cassert>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

namespace test
{

using namespace anari::math;

inline void statusFunc(const void*, ANARIDevice, ANARIObject, ANARIDataType,
  ANARIStatusSeverity severity, ANARIStatusCode, const char* message)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    fprintf(stderr, "[%s] %s\n", severity == ANARI_SEVERITY_ERROR ? "ERROR" : "WARN", message);
}

struct Device
{
  anari::Library library{ nullptr };
  anari::Device device{ nullptr };

  Device()
  {
    library = anari::loadLibrary("webgpu", statusFunc);
    assert(library);
    device = anari::newDevice(library, "default");
    assert(device);
    skipWithoutGpu(device);
  }
  ~Device()
  {
    anari::release(device, device);
    anari::unloadLibrary(library);
  }
  operator anari::Device() const { return device; }

  bool hasExtension(const std::string& name) const
  {
    const char* const* extensions = anariGetDeviceExtensions(library, "default");
    for (; extensions && *extensions; ++extensions)
      if (name == *extensions)
        return true;
    return false;
  }
};

// Rows run bottom up, as ANARI maps them.
struct Image
{
  uint32_t width{ 0 }, height{ 0 };
  std::vector<float4> color;
  std::vector<float> depth;

  float4 at(uint32_t x, uint32_t y) const { return color[size_t(y) * width + x]; }
  float depthAt(uint32_t x, uint32_t y) const { return depth[size_t(y) * width + x]; }
};

inline bool near(float a, float b, float tolerance = 0.02f)
{
  return std::abs(a - b) <= tolerance;
}

inline bool near(float4 a, float4 b, float tolerance = 0.02f)
{
  return near(a.x, b.x, tolerance) && near(a.y, b.y, tolerance) && near(a.z, b.z, tolerance) &&
    near(a.w, b.w, tolerance);
}

inline anari::Geometry triangles(
  anari::Device d, const std::vector<float3>& positions, const std::vector<uint3>& indices)
{
  anari::Geometry geometry = anari::newObject<anari::Geometry>(d, "triangle");
  anari::setParameterArray1D(d, geometry, "vertex.position", positions.data(), positions.size());
  anari::setParameterArray1D(d, geometry, "primitive.index", indices.data(), indices.size());
  anari::commitParameters(d, geometry);
  return geometry;
}

// A rectangle facing +z at depth z, from (x0, y0) to (x1, y1).
inline anari::Geometry rectangle(anari::Device d, float x0, float y0, float x1, float y1, float z)
{
  return triangles(d, { { x0, y0, z }, { x1, y0, z }, { x0, y1, z }, { x1, y1, z } },
    { { 0, 1, 2 }, { 2, 1, 3 } });
}

inline anari::Material matte(
  anari::Device d, float3 color, float opacity = 1.f, const char* alphaMode = "opaque")
{
  anari::Material material = anari::newObject<anari::Material>(d, "matte");
  anari::setParameter(d, material, "color", color);
  anari::setParameter(d, material, "opacity", opacity);
  anari::setParameter(d, material, "alphaMode", alphaMode);
  anari::commitParameters(d, material);
  return material;
}

inline anari::Surface surface(anari::Device d, anari::Geometry geometry, anari::Material material)
{
  anari::Surface s = anari::newObject<anari::Surface>(d);
  anari::setAndReleaseParameter(d, s, "geometry", geometry);
  anari::setAndReleaseParameter(d, s, "material", material);
  anari::commitParameters(d, s);
  return s;
}

inline anari::World world(anari::Device d, const std::vector<anari::Surface>& surfaces,
  const std::vector<anari::Light>& lights = {}, const std::vector<anari::Volume>& volumes = {})
{
  anari::World w = anari::newObject<anari::World>(d);
  if (!surfaces.empty())
    anari::setParameterArray1D(d, w, "surface", surfaces.data(), surfaces.size());
  if (!lights.empty())
    anari::setParameterArray1D(d, w, "light", lights.data(), lights.size());
  if (!volumes.empty())
    anari::setParameterArray1D(d, w, "volume", volumes.data(), volumes.size());
  anari::commitParameters(d, w);
  for (auto s : surfaces)
    anari::release(d, s);
  for (auto l : lights)
    anari::release(d, l);
  for (auto v : volumes)
    anari::release(d, v);
  return w;
}

// Looks down -z from z = 1 and sees [-1, 1] on both axes.
inline anari::Camera orthographicCamera(anari::Device d)
{
  anari::Camera camera = anari::newObject<anari::Camera>(d, "orthographic");
  anari::setParameter(d, camera, "position", float3(0.f, 0.f, 1.f));
  anari::setParameter(d, camera, "direction", float3(0.f, 0.f, -1.f));
  anari::setParameter(d, camera, "up", float3(0.f, 1.f, 0.f));
  anari::setParameter(d, camera, "height", 2.f);
  anari::commitParameters(d, camera);
  return camera;
}

// Black background and no ambient light unless the test sets them.
inline anari::Renderer renderer(
  anari::Device d, float4 background = float4(0.f, 0.f, 0.f, 1.f), float ambientRadiance = 0.f)
{
  anari::Renderer r = anari::newObject<anari::Renderer>(d, "default");
  anari::setParameter(d, r, "background", background);
  anari::setParameter(d, r, "ambientRadiance", ambientRadiance);
  anari::commitParameters(d, r);
  return r;
}

inline anari::Frame frame(anari::Device d, anari::World w, anari::Camera camera, anari::Renderer r,
  uint32_t width = 64, uint32_t height = 64)
{
  anari::Frame f = anari::newObject<anari::Frame>(d);
  anari::setParameter(d, f, "size", uint2(width, height));
  anari::setParameter(d, f, "channel.color", ANARI_FLOAT32_VEC4);
  anari::setParameter(d, f, "channel.depth", ANARI_FLOAT32);
  anari::setAndReleaseParameter(d, f, "world", w);
  anari::setAndReleaseParameter(d, f, "camera", camera);
  anari::setAndReleaseParameter(d, f, "renderer", r);
  anari::commitParameters(d, f);
  return f;
}

inline Image render(anari::Device d, anari::Frame f)
{
  anari::render(d, f);
  anari::wait(d, f);
  Image image;
  auto color = anari::map<float4>(d, f, "channel.color");
  image.width = color.width;
  image.height = color.height;
  image.color.assign(color.data, color.data + size_t(color.width) * color.height);
  anari::unmap(d, f, "channel.color");
  auto depth = anari::map<float>(d, f, "channel.depth");
  if (depth.data)
    image.depth.assign(depth.data, depth.data + size_t(depth.width) * depth.height);
  anari::unmap(d, f, "channel.depth");
  return image;
}

} // namespace test

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0
#include "TestGpu.h"

#include <anari/anari.h>
#include <cassert>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

static void statusFunc(const void*, ANARIDevice, ANARIObject, ANARIDataType,
  ANARIStatusSeverity severity, ANARIStatusCode, const char* msg)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    fprintf(stderr, "[%s] %s\n", severity == ANARI_SEVERITY_ERROR ? "ERROR" : "WARN", msg);
}

static const int kSize = 64;
static const float kPi = float(M_PI);

struct Image
{
  std::vector<uint8_t> color;
  const uint8_t* at(int x, int y) const { return &color[(y * kSize + x) * 4]; }
};

// World x of the center of pixel column x (and y of row y): the camera sees
// [-1, 1] on both axes.
static float worldOf(int x)
{
  return (x + 0.5f) / kSize * 2.f - 1.f;
}

// A white matte plane at z = 0 facing +z, covering the frame.
static ANARISurface plane(ANARIDevice d)
{
  float pos[] = { -1, -1, 0, 1, -1, 0, -1, 1, 0, 1, 1, 0 };
  uint32_t index[] = { 0, 1, 2, 2, 1, 3 };
  ANARIGeometry geom = anariNewGeometry(d, "triangle");
  ANARIArray1D posArr = anariNewArray1D(d, pos, 0, 0, ANARI_FLOAT32_VEC3, 4);
  ANARIArray1D idxArr = anariNewArray1D(d, index, 0, 0, ANARI_UINT32_VEC3, 2);
  anariSetParameter(d, geom, "vertex.position", ANARI_ARRAY1D, &posArr);
  anariSetParameter(d, geom, "primitive.index", ANARI_ARRAY1D, &idxArr);
  anariCommitParameters(d, geom);
  ANARIMaterial mat = anariNewMaterial(d, "matte");
  float white[] = { 1, 1, 1 };
  anariSetParameter(d, mat, "color", ANARI_FLOAT32_VEC3, white);
  anariCommitParameters(d, mat);
  ANARISurface surf = anariNewSurface(d);
  anariSetParameter(d, surf, "geometry", ANARI_GEOMETRY, &geom);
  anariSetParameter(d, surf, "material", ANARI_MATERIAL, &mat);
  anariCommitParameters(d, surf);
  for (ANARIObject o :
    { (ANARIObject)posArr, (ANARIObject)idxArr, (ANARIObject)geom, (ANARIObject)mat })
    anariRelease(d, o);
  return surf;
}

static ANARILight directional(ANARIDevice d, const float color[3], float irradiance)
{
  ANARILight light = anariNewLight(d, "directional");
  float dir[] = { 0, 0, -1 };
  anariSetParameter(d, light, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, light, "color", ANARI_FLOAT32_VEC3, color);
  anariSetParameter(d, light, "irradiance", ANARI_FLOAT32, &irradiance);
  anariCommitParameters(d, light);
  return light;
}

static ANARILight point(ANARIDevice d, const float position[3], const char* brightness, float value)
{
  ANARILight light = anariNewLight(d, "point");
  anariSetParameter(d, light, "position", ANARI_FLOAT32_VEC3, position);
  anariSetParameter(d, light, brightness, ANARI_FLOAT32, &value);
  anariCommitParameters(d, light);
  return light;
}

// Renders the plane under 'lights' (in the world) and 'groupLights' (in a
// group placed by an instance translated by 'offset').
static Image render(ANARIDevice d, std::vector<ANARILight> lights,
  std::vector<ANARILight> groupLights = {}, const float* offset = nullptr,
  const float* up = nullptr)
{
  ANARISurface surf = plane(d);
  ANARIWorld world = anariNewWorld(d);
  ANARIArray1D surfArr = anariNewArray1D(d, &surf, 0, 0, ANARI_SURFACE, 1);
  anariSetParameter(d, world, "surface", ANARI_ARRAY1D, &surfArr);
  ANARIArray1D lightArr = nullptr;
  if (!lights.empty())
  {
    lightArr = anariNewArray1D(d, lights.data(), 0, 0, ANARI_LIGHT, lights.size());
    anariSetParameter(d, world, "light", ANARI_ARRAY1D, &lightArr);
  }
  ANARIGroup group = nullptr;
  ANARIInstance inst = nullptr;
  ANARIArray1D groupLightArr = nullptr, instArr = nullptr;
  if (!groupLights.empty())
  {
    assert(offset);
    group = anariNewGroup(d);
    groupLightArr = anariNewArray1D(d, groupLights.data(), 0, 0, ANARI_LIGHT, groupLights.size());
    anariSetParameter(d, group, "light", ANARI_ARRAY1D, &groupLightArr);
    anariCommitParameters(d, group);
    inst = anariNewInstance(d, "transform");
    float xfm[] = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, offset[0], offset[1], offset[2], 1 };
    anariSetParameter(d, inst, "group", ANARI_GROUP, &group);
    anariSetParameter(d, inst, "transform", ANARI_FLOAT32_MAT4, xfm);
    anariCommitParameters(d, inst);
    instArr = anariNewArray1D(d, &inst, 0, 0, ANARI_INSTANCE, 1);
    anariSetParameter(d, world, "instance", ANARI_ARRAY1D, &instArr);
  }
  anariCommitParameters(d, world);

  ANARICamera cam = anariNewCamera(d, "orthographic");
  float pos[] = { 0, 0, 1 }, dir[] = { 0, 0, -1 }, defaultUp[] = { 0, 1, 0 }, height = 2.f;
  anariSetParameter(d, cam, "position", ANARI_FLOAT32_VEC3, pos);
  anariSetParameter(d, cam, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, cam, "up", ANARI_FLOAT32_VEC3, up ? up : defaultUp);
  anariSetParameter(d, cam, "height", ANARI_FLOAT32, &height);
  anariCommitParameters(d, cam);
  ANARIRenderer renderer = anariNewRenderer(d, "default");
  float bg[] = { 0, 0, 0, 1 }, ambient = 0.f;
  anariSetParameter(d, renderer, "background", ANARI_FLOAT32_VEC4, bg);
  anariSetParameter(d, renderer, "ambientRadiance", ANARI_FLOAT32, &ambient);
  anariCommitParameters(d, renderer);
  ANARIFrame frame = anariNewFrame(d);
  uint32_t size[] = { kSize, kSize };
  ANARIDataType colorType = ANARI_UFIXED8_VEC4;
  anariSetParameter(d, frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(d, frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  anariSetParameter(d, frame, "renderer", ANARI_RENDERER, &renderer);
  anariSetParameter(d, frame, "camera", ANARI_CAMERA, &cam);
  anariSetParameter(d, frame, "world", ANARI_WORLD, &world);
  anariCommitParameters(d, frame);
  anariRenderFrame(d, frame);
  anariFrameReady(d, frame, ANARI_WAIT);

  Image image;
  uint32_t w, h;
  ANARIDataType type;
  const uint8_t* px = (const uint8_t*)anariMapFrame(d, frame, "channel.color", &w, &h, &type);
  assert(px && w == kSize && h == kSize);
  image.color.assign(px, px + kSize * kSize * 4);
  anariUnmapFrame(d, frame, "channel.color");

  for (ANARIObject o : { (ANARIObject)frame, (ANARIObject)renderer, (ANARIObject)cam,
         (ANARIObject)world, (ANARIObject)surfArr, (ANARIObject)surf, (ANARIObject)lightArr,
         (ANARIObject)groupLightArr, (ANARIObject)instArr, (ANARIObject)inst, (ANARIObject)group })
    if (o)
      anariRelease(d, o);
  for (ANARILight l : lights)
    anariRelease(d, l);
  for (ANARILight l : groupLights)
    anariRelease(d, l);
  return image;
}

static bool is(const uint8_t* p, float r, float g, float b, int tolerance = 3)
{
  auto ok = [&](uint8_t v, float e)
  { return std::abs(int(v) - int(std::lround(std::fmin(e, 1.f) * 255.f))) <= tolerance; };
  bool result = ok(p[0], r) && ok(p[1], g) && ok(p[2], b);
  if (!result)
    fprintf(
      stderr, "\n    got (%d, %d, %d), expected (%.3f, %.3f, %.3f)", p[0], p[1], p[2], r, g, b);
  return result;
}

static bool gray(const uint8_t* p, float v, int tolerance = 3)
{
  return is(p, v, v, v, tolerance);
}

// What a white matte plane reflects at world (x, y, 0) under a point light at
// (lx, ly, 1) of 'intensity' times pi.
static float pointIrradiance(float intensity, float x, float y, float lx, float ly)
{
  const float d2 = (x - lx) * (x - lx) + (y - ly) * (y - ly) + 1.f;
  return intensity / (d2 * std::sqrt(d2));
}

static void test_directional_color(ANARIDevice d)
{
  printf("  test_directional_color...");
  const float color[] = { 1.f, 0.5f, 0.25f };
  Image image = render(d, { directional(d, color, 0.8f * kPi) });
  assert(is(image.at(kSize / 2, kSize / 2), 0.8f, 0.4f, 0.2f));
  printf(" PASSED\n");
}

static void test_lights_add(ANARIDevice d)
{
  printf("  test_lights_add...");
  const float white[] = { 1, 1, 1 }, red[] = { 1, 0, 0 };
  Image image = render(d, { directional(d, white, 0.25f * kPi), directional(d, red, 0.25f * kPi) });
  assert(is(image.at(kSize / 2, kSize / 2), 0.5f, 0.25f, 0.25f));
  printf(" PASSED\n");
}

static void test_point_falloff(ANARIDevice d)
{
  printf("  test_point_falloff...");
  const float at[] = { 0, 0, 1 };
  Image image = render(d, { point(d, at, "intensity", 0.5f * kPi) });
  for (int x : { kSize / 2, 3 * kSize / 4, kSize - 4 })
    for (int y : { kSize / 2, kSize / 8 })
      assert(gray(image.at(x, y), pointIrradiance(0.5f, worldOf(x), worldOf(y), 0, 0)));
  printf(" PASSED\n");
}

static void test_point_power(ANARIDevice d)
{
  printf("  test_point_power...");
  const float at[] = { 0, 0, 1 };
  Image image = render(d, { point(d, at, "power", 4.f * kPi * 0.5f * kPi) });
  const int c = kSize / 2;
  assert(gray(image.at(c, c), pointIrradiance(0.5f, worldOf(c), worldOf(c), 0, 0)));
  printf(" PASSED\n");
}

static void test_spot_cone(ANARIDevice d)
{
  printf("  test_spot_cone...");
  ANARILight light = anariNewLight(d, "spot");
  float at[] = { 0, 0, 1 }, dir[] = { 0, 0, -1 }, opening = 2.f * std::atan(0.5f), falloff = 0.f,
        intensity = kPi;
  anariSetParameter(d, light, "position", ANARI_FLOAT32_VEC3, at);
  anariSetParameter(d, light, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, light, "openingAngle", ANARI_FLOAT32, &opening);
  anariSetParameter(d, light, "falloffAngle", ANARI_FLOAT32, &falloff);
  anariSetParameter(d, light, "intensity", ANARI_FLOAT32, &intensity);
  anariCommitParameters(d, light);
  Image image = render(d, { light });
  const int c = kSize / 2, inside = 5 * kSize / 8, outside = 7 * kSize / 8;
  assert(gray(image.at(c, c), pointIrradiance(1.f, worldOf(c), worldOf(c), 0, 0)));
  assert(gray(image.at(inside, c), pointIrradiance(1.f, worldOf(inside), worldOf(c), 0, 0)));
  assert(gray(image.at(outside, c), 0.f, 0));
  assert(gray(image.at(c, outside), 0.f, 0));
  printf(" PASSED\n");
}

static void test_instanced_light(ANARIDevice d)
{
  printf("  test_instanced_light...");
  const float origin[] = { 0, 0, 0 }, offset[] = { 0.5f, 0, 1 };
  Image image = render(d, {}, { point(d, origin, "intensity", 0.5f * kPi) }, offset);
  for (int x : { kSize / 4, kSize / 2, 3 * kSize / 4 })
  {
    const int y = kSize / 2;
    assert(gray(image.at(x, y), pointIrradiance(0.5f, worldOf(x), worldOf(y), 0.5f, 0)));
  }
  printf(" PASSED\n");
}

static void test_light_follows_view(ANARIDevice d)
{
  printf("  test_light_follows_view...");
  // With up along +x the image's up is world +x and its right is world -y.
  const float at[] = { 0.5f, 0, 1 }, up[] = { 1, 0, 0 };
  Image image = render(d, { point(d, at, "intensity", 0.5f * kPi) }, {}, nullptr, up);
  for (int y : { kSize / 4, kSize / 2, 3 * kSize / 4 })
  {
    const int x = kSize / 2;
    assert(gray(image.at(x, y), pointIrradiance(0.5f, worldOf(y), -worldOf(x), 0.5f, 0)));
  }
  printf(" PASSED\n");
}

int main()
{
  printf("=== Light Rendering Tests ===\n");
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, nullptr);
  assert(lib);
  ANARIDevice d = anariNewDevice(lib, "default");
  assert(d);
  skipWithoutGpu(d);
  test_directional_color(d);
  test_lights_add(d);
  test_point_falloff(d);
  test_point_power(d);
  test_spot_cone(d);
  test_instanced_light(d);
  test_light_follows_view(d);
  anariRelease(d, d);
  anariUnloadLibrary(lib);
  printf("All light rendering tests passed.\n");
  return 0;
}

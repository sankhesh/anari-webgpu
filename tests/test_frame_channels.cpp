// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0
#include "TestGpu.h"

#include <anari/anari.h>
#include <cassert>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

static void statusFunc(const void*, ANARIDevice, ANARIObject, ANARIDataType,
  ANARIStatusSeverity severity, ANARIStatusCode, const char* msg)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    fprintf(stderr, "[%s] %s\n", severity == ANARI_SEVERITY_ERROR ? "ERROR" : "WARN", msg);
}

static const int kSize = 64;
static const uint32_t kNone = ~0u;
static const float kTilt = float(M_PI) / 4.f;

// The orthographic camera sees [-1, 1] on both axes and frame rows run bottom
// up, so this is the pixel containing a world coordinate.
static int pixelAt(float x, float y)
{
  return int((y + 1.f) / 2.f * kSize) * kSize + int((x + 1.f) / 2.f * kSize);
}

static void check(bool ok, const char* what)
{
  if (!ok)
  {
    fprintf(stderr, "\n  FAILED: %s\n", what);
    exit(1);
  }
}

template <typename T>
static ANARIArray1D array(
  ANARIDevice d, const std::vector<T>& values, ANARIDataType type, size_t count)
{
  return anariNewArray1D(d, values.data(), 0, 0, type, count);
}

static ANARISurface surface(ANARIDevice d, ANARIGeometry geom, const float* color)
{
  ANARIMaterial mat = anariNewMaterial(d, "matte");
  anariSetParameter(d, mat, "color", ANARI_FLOAT32_VEC3, color);
  anariCommitParameters(d, mat);
  ANARISurface surf = anariNewSurface(d);
  anariSetParameter(d, surf, "geometry", ANARI_GEOMETRY, &geom);
  anariSetParameter(d, surf, "material", ANARI_MATERIAL, &mat);
  anariRelease(d, geom);
  anariRelease(d, mat);
  return surf;
}

static ANARIInstance instance(ANARIDevice d, ANARISurface surf, const float* xfm, uint32_t id)
{
  ANARIArray1D surfaces = anariNewArray1D(d, &surf, 0, 0, ANARI_SURFACE, 1);
  ANARIGroup group = anariNewGroup(d);
  anariSetParameter(d, group, "surface", ANARI_ARRAY1D, &surfaces);
  anariCommitParameters(d, group);
  ANARIInstance inst = anariNewInstance(d, "transform");
  anariSetParameter(d, inst, "group", ANARI_GROUP, &group);
  anariSetParameter(d, inst, "transform", ANARI_FLOAT32_MAT4, xfm);
  anariSetParameter(d, inst, "id", ANARI_UINT32, &id);
  anariCommitParameters(d, inst);
  anariRelease(d, surfaces);
  anariRelease(d, group);
  anariRelease(d, surf);
  return inst;
}

// A square tilted 45 degrees about x in instance 7, with surface id 3 and
// primitive ids 40 and 41; a sphere in instance 9 whose surface has no id; and
// a volume with id 11 straight in the world.
static ANARIWorld scene(ANARIDevice d)
{
  const std::vector<float> corners = { -0.3f, -0.3f, 0, 0.3f, -0.3f, 0, 0.3f, 0.3f, 0, -0.3f, 0.3f,
    0 };
  const std::vector<uint32_t> index = { 0, 1, 2, 0, 2, 3 };
  const std::vector<uint32_t> ids = { 40, 41 };
  ANARIGeometry square = anariNewGeometry(d, "triangle");
  ANARIArray1D positions = array(d, corners, ANARI_FLOAT32_VEC3, 4);
  ANARIArray1D indices = array(d, index, ANARI_UINT32_VEC3, 2);
  ANARIArray1D primitiveIds = array(d, ids, ANARI_UINT32, 2);
  anariSetParameter(d, square, "vertex.position", ANARI_ARRAY1D, &positions);
  anariSetParameter(d, square, "primitive.index", ANARI_ARRAY1D, &indices);
  anariSetParameter(d, square, "primitive.id", ANARI_ARRAY1D, &primitiveIds);
  anariCommitParameters(d, square);
  const float blue[] = { 0.2f, 0.4f, 0.6f };
  ANARISurface squareSurface = surface(d, square, blue);
  const uint32_t surfaceId = 3;
  anariSetParameter(d, squareSurface, "id", ANARI_UINT32, &surfaceId);
  anariCommitParameters(d, squareSurface);
  const float c = std::cos(kTilt), s = std::sin(kTilt);
  const float tilted[] = { 1, 0, 0, 0, 0, c, s, 0, 0, -s, c, 0, -0.5f, 0, 0, 1 };

  const std::vector<float> center = { 0, 0, 0 };
  const float radius = 0.3f;
  ANARIGeometry sphere = anariNewGeometry(d, "sphere");
  ANARIArray1D centers = array(d, center, ANARI_FLOAT32_VEC3, 1);
  anariSetParameter(d, sphere, "vertex.position", ANARI_ARRAY1D, &centers);
  anariSetParameter(d, sphere, "radius", ANARI_FLOAT32, &radius);
  anariCommitParameters(d, sphere);
  const float white[] = { 1, 1, 1 };
  ANARISurface sphereSurface = surface(d, sphere, white);
  anariCommitParameters(d, sphereSurface);
  const float moved[] = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0.5f, 0, 0, 1 };

  ANARIInstance instances[] = { instance(d, squareSurface, tilted, 7),
    instance(d, sphereSurface, moved, 9) };
  ANARIArray1D instanceArray = anariNewArray1D(d, instances, 0, 0, ANARI_INSTANCE, 2);

  const std::vector<float> voxels(8, 1.f);
  ANARIArray3D data = anariNewArray3D(d, voxels.data(), 0, 0, ANARI_FLOAT32, 2, 2, 2);
  ANARISpatialField field = anariNewSpatialField(d, "structuredRegular");
  const float origin[] = { -0.25f, 0.5f, 0 }, spacing[] = { 0.5f, 0.4f, 0.4f };
  anariSetParameter(d, field, "data", ANARI_ARRAY3D, &data);
  anariSetParameter(d, field, "origin", ANARI_FLOAT32_VEC3, origin);
  anariSetParameter(d, field, "spacing", ANARI_FLOAT32_VEC3, spacing);
  anariCommitParameters(d, field);
  ANARIVolume volume = anariNewVolume(d, "transferFunction1D");
  const std::vector<float> colors = { 1, 0, 0, 1, 0, 0 }, opacities = { 1, 1 };
  ANARIArray1D colorArray = array(d, colors, ANARI_FLOAT32_VEC3, 2);
  ANARIArray1D opacityArray = array(d, opacities, ANARI_FLOAT32, 2);
  const uint32_t volumeId = 11;
  anariSetParameter(d, volume, "value", ANARI_SPATIAL_FIELD, &field);
  anariSetParameter(d, volume, "color", ANARI_ARRAY1D, &colorArray);
  anariSetParameter(d, volume, "opacity", ANARI_ARRAY1D, &opacityArray);
  anariSetParameter(d, volume, "id", ANARI_UINT32, &volumeId);
  anariCommitParameters(d, volume);
  ANARIArray1D volumeArray = anariNewArray1D(d, &volume, 0, 0, ANARI_VOLUME, 1);

  ANARILight light = anariNewLight(d, "directional");
  const float down[] = { 0, 0, -1 };
  anariSetParameter(d, light, "direction", ANARI_FLOAT32_VEC3, down);
  anariCommitParameters(d, light);
  ANARIArray1D lightArray = anariNewArray1D(d, &light, 0, 0, ANARI_LIGHT, 1);

  ANARIWorld world = anariNewWorld(d);
  anariSetParameter(d, world, "instance", ANARI_ARRAY1D, &instanceArray);
  anariSetParameter(d, world, "volume", ANARI_ARRAY1D, &volumeArray);
  anariSetParameter(d, world, "light", ANARI_ARRAY1D, &lightArray);
  anariCommitParameters(d, world);
  for (ANARIObject o :
    { (ANARIObject)positions, (ANARIObject)indices, (ANARIObject)primitiveIds, (ANARIObject)centers,
      (ANARIObject)instances[0], (ANARIObject)instances[1], (ANARIObject)instanceArray,
      (ANARIObject)data, (ANARIObject)field, (ANARIObject)colorArray, (ANARIObject)opacityArray,
      (ANARIObject)volume, (ANARIObject)volumeArray, (ANARIObject)light, (ANARIObject)lightArray })
    anariRelease(d, o);
  return world;
}

struct Channel
{
  const char* name;
  ANARIDataType type;
};

struct Rendered
{
  ANARIDevice device;
  ANARIFrame frame;

  template <typename T>
  std::vector<T> map(const char* channel, ANARIDataType expected, int components) const
  {
    uint32_t w = 0, h = 0;
    ANARIDataType type = ANARI_UNKNOWN;
    const T* px = (const T*)anariMapFrame(device, frame, channel, &w, &h, &type);
    check(px && w == kSize && h == kSize && type == expected, channel);
    std::vector<T> out(px, px + size_t(kSize) * kSize * components);
    anariUnmapFrame(device, frame, channel);
    return out;
  }
  bool has(const char* channel) const
  {
    uint32_t w = 0, h = 0;
    ANARIDataType type = ANARI_UNKNOWN;
    const void* px = anariMapFrame(device, frame, channel, &w, &h, &type);
    anariUnmapFrame(device, frame, channel);
    return px != nullptr;
  }
  void release() { anariRelease(device, frame); }
};

static Rendered render(ANARIDevice d, ANARIWorld world, const std::vector<Channel>& channels)
{
  ANARICamera cam = anariNewCamera(d, "orthographic");
  const float position[] = { 0, 0, 5 }, dir[] = { 0, 0, -1 }, up[] = { 0, 1, 0 }, height = 2.f;
  anariSetParameter(d, cam, "position", ANARI_FLOAT32_VEC3, position);
  anariSetParameter(d, cam, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, cam, "up", ANARI_FLOAT32_VEC3, up);
  anariSetParameter(d, cam, "height", ANARI_FLOAT32, &height);
  anariCommitParameters(d, cam);
  ANARIRenderer renderer = anariNewRenderer(d, "default");
  anariCommitParameters(d, renderer);
  ANARIFrame frame = anariNewFrame(d);
  const uint32_t size[] = { kSize, kSize };
  const ANARIDataType colorType = ANARI_UFIXED8_VEC4;
  anariSetParameter(d, frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(d, frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  for (const Channel& c : channels)
    anariSetParameter(d, frame, c.name, ANARI_DATA_TYPE, &c.type);
  anariSetParameter(d, frame, "renderer", ANARI_RENDERER, &renderer);
  anariSetParameter(d, frame, "camera", ANARI_CAMERA, &cam);
  anariSetParameter(d, frame, "world", ANARI_WORLD, &world);
  anariCommitParameters(d, frame);
  anariRenderFrame(d, frame);
  anariFrameReady(d, frame, ANARI_WAIT);
  anariRelease(d, cam);
  anariRelease(d, renderer);
  return { d, frame };
}

static bool vec3Near(const float* v, float x, float y, float z, float tolerance)
{
  const bool ok = std::abs(v[0] - x) <= tolerance && std::abs(v[1] - y) <= tolerance &&
    std::abs(v[2] - z) <= tolerance;
  if (!ok)
    fprintf(stderr, "\n    got (%.4f, %.4f, %.4f), expected (%.4f, %.4f, %.4f)", v[0], v[1], v[2],
      x, y, z);
  return ok;
}

static const int kBackground = pixelAt(0.f, -0.8f);
static const int kLowerTriangle = pixelAt(-0.35f, -0.1f);
static const int kUpperTriangle = pixelAt(-0.65f, 0.1f);
static const int kSphere = pixelAt(0.5f, 0.f);
static const int kVolume = pixelAt(0.f, 0.7f);

static void test_ids(ANARIDevice d, ANARIWorld world)
{
  printf("  ids...");
  Rendered r = render(d, world,
    { { "channel.primitiveId", ANARI_UINT32 }, { "channel.objectId", ANARI_UINT32 },
      { "channel.instanceId", ANARI_UINT32 } });
  const auto prim = r.map<uint32_t>("channel.primitiveId", ANARI_UINT32, 1);
  const auto obj = r.map<uint32_t>("channel.objectId", ANARI_UINT32, 1);
  const auto inst = r.map<uint32_t>("channel.instanceId", ANARI_UINT32, 1);
  auto is = [&](int px, uint32_t p, uint32_t o, uint32_t i)
  {
    const bool ok = prim[px] == p && obj[px] == o && inst[px] == i;
    if (!ok)
      fprintf(stderr, "\n    got (%u, %u, %u), expected (%u, %u, %u)", prim[px], obj[px], inst[px],
        p, o, i);
    return ok;
  };
  check(is(kBackground, kNone, kNone, kNone), "the background has no ids");
  check(is(kLowerTriangle, 40, 3, 7),
    "the first triangle reports primitive.id, the surface id and the instance id");
  check(is(kUpperTriangle, 41, 3, 7), "the second triangle reports its own primitive.id");
  check(is(kSphere, 0, kNone, 9),
    "a sphere reports its index, and a surface without an id reports none");
  check(is(kVolume, 0, 11, kNone), "a volume reports its id and primitive 0");
  check(!r.has("channel.normal") && !r.has("channel.albedo"),
    "channels that were not requested do not map");
  r.release();
  printf(" OK\n");
}

static void test_one_id_channel(ANARIDevice d, ANARIWorld world)
{
  printf("  one id channel...");
  Rendered r = render(d, world, { { "channel.objectId", ANARI_UINT32 } });
  const auto obj = r.map<uint32_t>("channel.objectId", ANARI_UINT32, 1);
  check(
    obj[kLowerTriangle] == 3 && obj[kVolume] == 11 && obj[kBackground] == kNone, "objectId alone");
  check(!r.has("channel.primitiveId") && !r.has("channel.instanceId"),
    "the other id channels do not map");
  r.release();
  printf(" OK\n");
}

static void test_normal_and_albedo(ANARIDevice d, ANARIWorld world)
{
  printf("  normal and albedo...");
  Rendered r = render(d, world,
    { { "channel.normal", ANARI_FLOAT32_VEC3 }, { "channel.albedo", ANARI_FLOAT32_VEC3 } });
  const auto normal = r.map<float>("channel.normal", ANARI_FLOAT32_VEC3, 3);
  const auto albedo = r.map<float>("channel.albedo", ANARI_FLOAT32_VEC3, 3);
  const float s = std::sin(kTilt), c = std::cos(kTilt);
  check(vec3Near(&normal[kBackground * 3], 0, 0, 0, 0.f) &&
      vec3Near(&albedo[kBackground * 3], 0, 0, 0, 0.f),
    "the background has a zero normal and albedo");
  check(vec3Near(&normal[kLowerTriangle * 3], 0, -s, c, 1e-3f),
    "the tilted square's normal is in world space");
  check(vec3Near(&albedo[kLowerTriangle * 3], 0.2f, 0.4f, 0.6f, 1e-3f),
    "albedo is the unlit material color");
  check(vec3Near(&normal[kSphere * 3], 0, 0, 1, 0.1f), "the sphere faces the camera at its center");
  check(vec3Near(&albedo[kSphere * 3], 1, 1, 1, 1e-3f), "the sphere is white");
  check(!r.has("channel.primitiveId"), "id channels that were not requested do not map");
  r.release();
  printf(" OK\n");
}

static void test_fixed_formats(ANARIDevice d, ANARIWorld world)
{
  printf("  fixed-point formats...");
  Rendered r = render(d, world,
    { { "channel.normal", ANARI_FIXED16_VEC3 }, { "channel.albedo", ANARI_UFIXED8_VEC3 },
      { "channel.objectId", ANARI_UINT32 } });
  const auto normal = r.map<int16_t>("channel.normal", ANARI_FIXED16_VEC3, 3);
  const auto albedo = r.map<uint8_t>("channel.albedo", ANARI_UFIXED8_VEC3, 3);
  const auto obj = r.map<uint32_t>("channel.objectId", ANARI_UINT32, 1);
  const int16_t* n = &normal[kLowerTriangle * 3];
  const int expected = int(std::lround(std::sin(kTilt) * 32767.f));
  check(n[0] == 0 && std::abs(n[1] + expected) <= 40 && std::abs(n[2] - expected) <= 40,
    "FIXED16_VEC3 normal");
  const uint8_t* a = &albedo[kLowerTriangle * 3];
  check(std::abs(a[0] - 51) <= 1 && std::abs(a[1] - 102) <= 1 && std::abs(a[2] - 153) <= 1,
    "UFIXED8_VEC3 albedo");
  check(obj[kLowerTriangle] == 3, "ids alongside normal and albedo");
  r.release();

  Rendered srgb = render(d, world, { { "channel.albedo", ANARI_UFIXED8_RGB_SRGB } });
  const auto encoded = srgb.map<uint8_t>("channel.albedo", ANARI_UFIXED8_RGB_SRGB, 3);
  const int expectedSrgb = int(std::pow(0.2f, 1.f / 2.2f) * 255.f);
  check(std::abs(encoded[kLowerTriangle * 3] - expectedSrgb) <= 1,
    "UFIXED8_RGB_SRGB albedo is encoded like the color channel");
  srgb.release();
  printf(" OK\n");
}

int main()
{
  printf("=== Frame Channel Tests ===\n");
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, nullptr);
  assert(lib);
  ANARIDevice d = anariNewDevice(lib, "default");
  assert(d);
  skipWithoutGpu(d);
  ANARIWorld world = scene(d);
  test_ids(d, world);
  test_one_id_channel(d, world);
  test_normal_and_albedo(d, world);
  test_fixed_formats(d, world);
  anariRelease(d, world);
  anariRelease(d, d);
  anariUnloadLibrary(lib);
  printf("All frame channel tests passed.\n");
  return 0;
}

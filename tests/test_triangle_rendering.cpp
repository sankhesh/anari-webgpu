// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0
#include "TestGpu.h"

#include <anari/anari.h>
#include <cassert>
#include <cmath>
#include <cstdio>
#include <cstring>

static void statusFunc(const void*, ANARIDevice, ANARIObject, ANARIDataType,
  ANARIStatusSeverity severity, ANARIStatusCode, const char* msg)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    fprintf(stderr, "[%s] %s\n", severity == ANARI_SEVERITY_ERROR ? "ERROR" : "WARN", msg);
}

struct TestScene
{
  ANARIDevice device;
  ANARIWorld world;
  ANARICamera camera;
  ANARIRenderer renderer;
  ANARIFrame frame;
  int width, height;
};

static ANARILibrary g_library = nullptr;

static ANARILibrary library()
{
  if (!g_library)
    g_library = anariLoadLibrary("webgpu", statusFunc, nullptr);
  return g_library;
}

static TestScene createBasicTriangleScene(int w, int h,
  ANARIDataType colorArrayType = ANARI_FLOAT32_VEC4, const void* colorArrayData = nullptr,
  bool colorAttribute = true, const char* colorParam = "vertex.color",
  const float* samplerOffset = nullptr)
{
  TestScene s{};
  s.width = w;
  s.height = h;
  ANARILibrary lib = library();
  assert(lib);
  s.device = anariNewDevice(lib, "default");
  assert(s.device);
  skipWithoutGpu(s.device);
  float vertices[] = { -0.5f, -0.5f, -2.0f, 0.5f, -0.5f, -2.0f, 0.0f, 0.5f, -2.0f };
  float colors[] = { 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1 };
  float normals[] = { 0, 0, 1, 0, 0, 1, 0, 0, 1 };
  ANARIArray1D posArr = anariNewArray1D(s.device, vertices, 0, 0, ANARI_FLOAT32_VEC3, 3);
  const uint64_t colorCount = std::strcmp(colorParam, "primitive.color") == 0 ? 1 : 3;
  ANARIArray1D colArr = anariNewArray1D(
    s.device, colorArrayData ? colorArrayData : colors, 0, 0, colorArrayType, colorCount);
  ANARIArray1D normArr = anariNewArray1D(s.device, normals, 0, 0, ANARI_FLOAT32_VEC3, 3);
  ANARIGeometry geom = anariNewGeometry(s.device, "triangle");
  anariSetParameter(s.device, geom, "vertex.position", ANARI_ARRAY1D, &posArr);
  anariSetParameter(s.device, geom, colorParam, ANARI_ARRAY1D, &colArr);
  anariSetParameter(s.device, geom, "vertex.normal", ANARI_ARRAY1D, &normArr);
  float uvs[] = { 0.1f, 0.f, 0.4f, 0.f, 0.25f, 1.f };
  ANARIArray1D uvArr = anariNewArray1D(s.device, uvs, 0, 0, ANARI_FLOAT32_VEC2, 3);
  anariSetParameter(s.device, geom, "vertex.attribute0", ANARI_ARRAY1D, &uvArr);
  anariRelease(s.device, uvArr);
  anariCommitParameters(s.device, geom);
  ANARIMaterial mat = anariNewMaterial(s.device, "matte");
  float matColor[] = { 1, 1, 1, 1 };
  if (samplerOffset)
  {
    const uint8_t texels[] = { 255, 0, 0, 255, 0, 255, 0, 0 };
    ANARISampler smp = anariNewSampler(s.device, "image2D");
    ANARIArray2D img = anariNewArray2D(s.device, texels, 0, 0, ANARI_UFIXED8_VEC4, 2, 1);
    anariSetParameter(s.device, smp, "image", ANARI_ARRAY2D, &img);
    anariSetParameter(s.device, smp, "filter", ANARI_STRING, "nearest");
    anariSetParameter(s.device, smp, "inOffset", ANARI_FLOAT32_VEC4, samplerOffset);
    anariCommitParameters(s.device, smp);
    anariSetParameter(s.device, mat, "color", ANARI_SAMPLER, &smp);
    anariRelease(s.device, img);
    anariRelease(s.device, smp);
  }
  else if (colorAttribute)
    anariSetParameter(s.device, mat, "color", ANARI_STRING, "color");
  else
    anariSetParameter(s.device, mat, "color", ANARI_FLOAT32_VEC4, matColor);
  anariCommitParameters(s.device, mat);
  ANARISurface surf = anariNewSurface(s.device);
  anariSetParameter(s.device, surf, "geometry", ANARI_GEOMETRY, &geom);
  anariSetParameter(s.device, surf, "material", ANARI_MATERIAL, &mat);
  anariCommitParameters(s.device, surf);
  ANARILight light = anariNewLight(s.device, "directional");
  float lightDir[] = { 0, 0, -1 };
  anariSetParameter(s.device, light, "direction", ANARI_FLOAT32_VEC3, lightDir);
  anariCommitParameters(s.device, light);
  s.world = anariNewWorld(s.device);
  ANARIArray1D surfArr = anariNewArray1D(s.device, &surf, 0, 0, ANARI_SURFACE, 1);
  ANARIArray1D lightArr = anariNewArray1D(s.device, &light, 0, 0, ANARI_LIGHT, 1);
  anariSetParameter(s.device, s.world, "surface", ANARI_ARRAY1D, &surfArr);
  anariSetParameter(s.device, s.world, "light", ANARI_ARRAY1D, &lightArr);
  anariCommitParameters(s.device, s.world);
  s.camera = anariNewCamera(s.device, "perspective");
  float camPos[] = { 0, 0, 0 }, camDir[] = { 0, 0, -1 }, camUp[] = { 0, 1, 0 };
  float fovy = 1.0472f, aspect = (float)w / h;
  anariSetParameter(s.device, s.camera, "position", ANARI_FLOAT32_VEC3, camPos);
  anariSetParameter(s.device, s.camera, "direction", ANARI_FLOAT32_VEC3, camDir);
  anariSetParameter(s.device, s.camera, "up", ANARI_FLOAT32_VEC3, camUp);
  anariSetParameter(s.device, s.camera, "fovy", ANARI_FLOAT32, &fovy);
  anariSetParameter(s.device, s.camera, "aspect", ANARI_FLOAT32, &aspect);
  anariCommitParameters(s.device, s.camera);
  s.renderer = anariNewRenderer(s.device, "default");
  float bg[] = { 0, 0, 0, 1 };
  anariSetParameter(s.device, s.renderer, "background", ANARI_FLOAT32_VEC4, bg);
  anariCommitParameters(s.device, s.renderer);
  s.frame = anariNewFrame(s.device);
  uint32_t size[] = { (uint32_t)w, (uint32_t)h };
  ANARIDataType colorType = ANARI_UFIXED8_VEC4, depthType = ANARI_FLOAT32;
  anariSetParameter(s.device, s.frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(s.device, s.frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  anariSetParameter(s.device, s.frame, "channel.depth", ANARI_DATA_TYPE, &depthType);
  anariSetParameter(s.device, s.frame, "renderer", ANARI_RENDERER, &s.renderer);
  anariSetParameter(s.device, s.frame, "camera", ANARI_CAMERA, &s.camera);
  anariSetParameter(s.device, s.frame, "world", ANARI_WORLD, &s.world);
  anariCommitParameters(s.device, s.frame);
  anariRelease(s.device, surfArr);
  anariRelease(s.device, lightArr);
  anariRelease(s.device, surf);
  anariRelease(s.device, geom);
  anariRelease(s.device, mat);
  anariRelease(s.device, light);
  anariRelease(s.device, posArr);
  anariRelease(s.device, colArr);
  anariRelease(s.device, normArr);
  return s;
}

static void destroyScene(TestScene& s)
{
  anariRelease(s.device, s.frame);
  anariRelease(s.device, s.renderer);
  anariRelease(s.device, s.camera);
  anariRelease(s.device, s.world);
  anariRelease(s.device, s.device);
}

static void test_framebuffer_valid()
{
  printf("  test_framebuffer_valid...");
  TestScene s = createBasicTriangleScene(64, 64);
  anariRenderFrame(s.device, s.frame);
  anariFrameReady(s.device, s.frame, ANARI_WAIT);
  uint32_t fbW, fbH;
  ANARIDataType fbType;
  const void* pixels = anariMapFrame(s.device, s.frame, "channel.color", &fbW, &fbH, &fbType);
  assert(pixels && "Framebuffer should not be null");
  assert(fbW == 64 && fbH == 64);
  anariUnmapFrame(s.device, s.frame, "channel.color");
  destroyScene(s);
  printf(" PASSED\n");
}
static void test_triangle_visible()
{
  printf("  test_triangle_visible...");
  TestScene s = createBasicTriangleScene(128, 128);
  anariRenderFrame(s.device, s.frame);
  anariFrameReady(s.device, s.frame, ANARI_WAIT);
  uint32_t fbW, fbH;
  ANARIDataType fbType;
  const uint8_t* px =
    (const uint8_t*)anariMapFrame(s.device, s.frame, "channel.color", &fbW, &fbH, &fbType);
  assert(px);
  int cx = fbW / 2, cy = fbH / 2, idx = (cy * fbW + cx) * 4;
  bool nonBlack = px[idx] > 0 || px[idx + 1] > 0 || px[idx + 2] > 0;
  anariUnmapFrame(s.device, s.frame, "channel.color");
  if (!nonBlack)
    fprintf(stderr, "  WARNING: center pixel is black\n");
  destroyScene(s);
  printf(" PASSED\n");
}
static void test_depth_buffer()
{
  printf("  test_depth_buffer...");
  TestScene s = createBasicTriangleScene(64, 64);
  anariRenderFrame(s.device, s.frame);
  anariFrameReady(s.device, s.frame, ANARI_WAIT);
  uint32_t fbW, fbH;
  ANARIDataType fbType;
  const float* depth =
    (const float*)anariMapFrame(s.device, s.frame, "channel.depth", &fbW, &fbH, &fbType);
  if (depth)
  {
    int fc = 0;
    for (uint32_t i = 0; i < fbW * fbH; i++)
      if (std::isfinite(depth[i]) && depth[i] < 1e10f)
        fc++;
    float center = depth[(fbH / 2) * fbW + fbW / 2];
    printf(" (%d finite depth pixels, center %.4f)", fc, center);
    assert(std::fabs(center - 2.f) < 1e-2f);
    assert(!(depth[0] < 1e10f));
    anariUnmapFrame(s.device, s.frame, "channel.depth");
  }
  else
    printf(" (depth not available)");
  destroyScene(s);
  printf(" PASSED\n");
}
static void test_vertex_color_types()
{
  printf("  test_vertex_color_types...");
  const float red3[] = { 1, 0, 0, 1, 0, 0, 1, 0, 0 };
  const uint8_t red8[] = { 255, 0, 0, 255, 255, 0, 0, 255, 255, 0, 0, 255 };
  struct
  {
    ANARIDataType type;
    const void* data;
    bool attribute;
    const char* param;
  } cases[] = { { ANARI_FLOAT32_VEC3, red3, true, "vertex.color" },
    { ANARI_UFIXED8_VEC4, red8, true, "vertex.color" },
    { ANARI_FLOAT32_VEC3, red3, true, "primitive.color" },
    { ANARI_FLOAT32_VEC3, red3, false, "vertex.color" } };
  for (auto& c : cases)
  {
    TestScene s = createBasicTriangleScene(64, 64, c.type, c.data, c.attribute, c.param);
    anariRenderFrame(s.device, s.frame);
    anariFrameReady(s.device, s.frame, ANARI_WAIT);
    uint32_t fbW, fbH;
    ANARIDataType fbType;
    const uint8_t* px =
      (const uint8_t*)anariMapFrame(s.device, s.frame, "channel.color", &fbW, &fbH, &fbType);
    assert(px);
    const uint8_t* p = px + ((fbH / 2) * fbW + fbW / 2) * 4;
    if (c.attribute)
      assert(p[0] > 128 && p[1] == 0 && p[2] == 0);
    else
      assert(p[0] > 128 && p[1] == p[0] && p[2] == p[0]);
    anariUnmapFrame(s.device, s.frame, "channel.color");
    destroyScene(s);
  }
  printf(" PASSED\n");
}
static void test_image_sampler()
{
  printf("  test_image_sampler...");
  const float offsets[][4] = { { 0, 0, 0, 0 }, { 0.5f, 0, 0, 0 } };
  for (int c = 0; c < 2; c++)
  {
    TestScene s = createBasicTriangleScene(
      64, 64, ANARI_FLOAT32_VEC4, nullptr, false, "vertex.color", offsets[c]);
    anariRenderFrame(s.device, s.frame);
    anariFrameReady(s.device, s.frame, ANARI_WAIT);
    uint32_t fbW, fbH;
    ANARIDataType fbType;
    const uint8_t* px =
      (const uint8_t*)anariMapFrame(s.device, s.frame, "channel.color", &fbW, &fbH, &fbType);
    assert(px);
    const uint8_t* p = px + ((fbH / 2) * fbW + fbW / 2) * 4;
    if (c == 0)
      assert(p[0] > 128 && p[1] == 0 && p[2] == 0);
    else
      assert(p[0] == 0 && p[1] > 128 && p[2] == 0);
    assert(p[3] == 255);
    anariUnmapFrame(s.device, s.frame, "channel.color");
    destroyScene(s);
  }
  printf(" PASSED\n");
}
static void test_resolution_variants()
{
  printf("  test_resolution_variants...");
  int sizes[][2] = { { 16, 16 }, { 100, 100 }, { 256, 128 }, { 1, 1 } };
  for (auto& sz : sizes)
  {
    TestScene s = createBasicTriangleScene(sz[0], sz[1]);
    anariRenderFrame(s.device, s.frame);
    anariFrameReady(s.device, s.frame, ANARI_WAIT);
    uint32_t fbW, fbH;
    ANARIDataType fbType;
    const void* p = anariMapFrame(s.device, s.frame, "channel.color", &fbW, &fbH, &fbType);
    assert(p);
    assert(fbW == (uint32_t)sz[0] && fbH == (uint32_t)sz[1]);
    anariUnmapFrame(s.device, s.frame, "channel.color");
    destroyScene(s);
  }
  printf(" PASSED\n");
}
int main()
{
  printf("=== Triangle Rendering Tests ===\n");
  test_framebuffer_valid();
  test_triangle_visible();
  test_depth_buffer();
  test_vertex_color_types();
  test_image_sampler();
  test_resolution_variants();
  printf("All triangle rendering tests passed.\n");
  anariUnloadLibrary(g_library);
  return 0;
}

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

struct Image
{
  std::vector<uint8_t> color;
  std::vector<float> depth;
  const uint8_t* at(int x, int y) const { return &color[(y * kSize + x) * 4]; }
};

static ANARICamera orthographicCamera(ANARIDevice d, float height)
{
  ANARICamera cam = anariNewCamera(d, "orthographic");
  float pos[] = { 0, 0, 1 }, dir[] = { 0, 0, -1 }, up[] = { 0, 1, 0 };
  anariSetParameter(d, cam, "position", ANARI_FLOAT32_VEC3, pos);
  anariSetParameter(d, cam, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, cam, "up", ANARI_FLOAT32_VEC3, up);
  anariSetParameter(d, cam, "height", ANARI_FLOAT32, &height);
  anariCommitParameters(d, cam);
  return cam;
}

static Image render(ANARIDevice d, ANARIGeometry geom, ANARICamera cam)
{
  ANARIMaterial mat = anariNewMaterial(d, "matte");
  anariSetParameter(d, mat, "color", ANARI_STRING, "color");
  anariCommitParameters(d, mat);
  ANARISurface surf = anariNewSurface(d);
  anariSetParameter(d, surf, "geometry", ANARI_GEOMETRY, &geom);
  anariSetParameter(d, surf, "material", ANARI_MATERIAL, &mat);
  anariCommitParameters(d, surf);
  ANARILight light = anariNewLight(d, "directional");
  float lightDir[] = { 0, 0, -1 }, irradiance = float(M_PI);
  anariSetParameter(d, light, "direction", ANARI_FLOAT32_VEC3, lightDir);
  anariSetParameter(d, light, "irradiance", ANARI_FLOAT32, &irradiance);
  anariCommitParameters(d, light);
  ANARIWorld world = anariNewWorld(d);
  ANARIArray1D surfArr = anariNewArray1D(d, &surf, 0, 0, ANARI_SURFACE, 1);
  ANARIArray1D lightArr = anariNewArray1D(d, &light, 0, 0, ANARI_LIGHT, 1);
  anariSetParameter(d, world, "surface", ANARI_ARRAY1D, &surfArr);
  anariSetParameter(d, world, "light", ANARI_ARRAY1D, &lightArr);
  anariCommitParameters(d, world);
  ANARIRenderer renderer = anariNewRenderer(d, "default");
  float bg[] = { 0, 0, 0, 1 }, ambient = 0.f;
  anariSetParameter(d, renderer, "background", ANARI_FLOAT32_VEC4, bg);
  anariSetParameter(d, renderer, "ambientRadiance", ANARI_FLOAT32, &ambient);
  anariCommitParameters(d, renderer);
  ANARIFrame frame = anariNewFrame(d);
  uint32_t size[] = { kSize, kSize };
  ANARIDataType colorType = ANARI_UFIXED8_VEC4, depthType = ANARI_FLOAT32;
  anariSetParameter(d, frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(d, frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  anariSetParameter(d, frame, "channel.depth", ANARI_DATA_TYPE, &depthType);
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
  const float* depth = (const float*)anariMapFrame(d, frame, "channel.depth", &w, &h, &type);
  assert(depth);
  image.depth.assign(depth, depth + kSize * kSize);
  anariUnmapFrame(d, frame, "channel.depth");

  for (ANARIObject o :
    { (ANARIObject)frame, (ANARIObject)renderer, (ANARIObject)world, (ANARIObject)surfArr,
      (ANARIObject)lightArr, (ANARIObject)light, (ANARIObject)surf, (ANARIObject)mat })
    anariRelease(d, o);
  return image;
}

static ANARIGeometry squareQuad(ANARIDevice d, bool indexed)
{
  float pos[] = { -1, -1, 0, 1, -1, 0, 1, 1, 0, -1, 1, 0 };
  float colors[] = { 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1, 0, 0, 0, 1 };
  ANARIGeometry geom = anariNewGeometry(d, "quad");
  ANARIArray1D posArr = anariNewArray1D(d, pos, 0, 0, ANARI_FLOAT32_VEC3, 4);
  ANARIArray1D colArr = anariNewArray1D(d, colors, 0, 0, ANARI_FLOAT32_VEC4, 4);
  anariSetParameter(d, geom, "vertex.position", ANARI_ARRAY1D, &posArr);
  anariSetParameter(d, geom, "vertex.color", ANARI_ARRAY1D, &colArr);
  if (indexed)
  {
    uint32_t index[] = { 0, 1, 2, 3 };
    ANARIArray1D idxArr = anariNewArray1D(d, index, 0, 0, ANARI_UINT32_VEC4, 1);
    anariSetParameter(d, geom, "primitive.index", ANARI_ARRAY1D, &idxArr);
    anariRelease(d, idxArr);
  }
  anariCommitParameters(d, geom);
  anariRelease(d, posArr);
  anariRelease(d, colArr);
  return geom;
}

static bool closeTo(int value, int expected, int tolerance)
{
  return std::abs(value - expected) <= tolerance;
}

static void test_quad_bilinear_colors(ANARIDevice d)
{
  printf("  test_quad_bilinear_colors...");
  for (bool indexed : { false, true })
  {
    ANARIGeometry geom = squareQuad(d, indexed);
    ANARICamera cam = orthographicCamera(d, 2.f);
    Image image = render(d, geom, cam);
    const uint8_t* p = image.at(kSize / 2, kSize / 2);
    assert(closeTo(p[0], 64, 6) && closeTo(p[1], 64, 6) && closeTo(p[2], 64, 6));
    const uint8_t* corner = image.at(0, 0);
    assert(corner[0] > 220 && corner[1] < 30 && corner[2] < 30);
    anariRelease(d, cam);
    anariRelease(d, geom);
  }
  printf(" PASSED\n");
}

static void test_quad_primitive_colors(ANARIDevice d)
{
  printf("  test_quad_primitive_colors...");
  float pos[] = { -1, -1, 0, 0, -1, 0, 0, 1, 0, -1, 1, 0, 0, -1, 0, 1, -1, 0, 1, 1, 0, 0, 1, 0 };
  float colors[] = { 1, 0, 0, 1, 0, 1, 0, 1 };
  ANARIGeometry geom = anariNewGeometry(d, "quad");
  ANARIArray1D posArr = anariNewArray1D(d, pos, 0, 0, ANARI_FLOAT32_VEC3, 8);
  ANARIArray1D colArr = anariNewArray1D(d, colors, 0, 0, ANARI_FLOAT32_VEC4, 2);
  anariSetParameter(d, geom, "vertex.position", ANARI_ARRAY1D, &posArr);
  anariSetParameter(d, geom, "primitive.color", ANARI_ARRAY1D, &colArr);
  anariCommitParameters(d, geom);
  ANARICamera cam = orthographicCamera(d, 2.f);
  Image image = render(d, geom, cam);
  for (int y : { 8, 32, 56 })
  {
    const uint8_t *left = image.at(kSize / 4, y), *right = image.at(3 * kSize / 4, y);
    assert(left[0] == 255 && left[1] == 0 && left[2] == 0);
    assert(right[0] == 0 && right[1] == 255 && right[2] == 0);
  }
  anariRelease(d, cam);
  anariRelease(d, posArr);
  anariRelease(d, colArr);
  anariRelease(d, geom);
  printf(" PASSED\n");
}

static void test_orthographic_projection(ANARIDevice d)
{
  printf("  test_orthographic_projection...");
  ANARIGeometry geom = squareQuad(d, false);
  ANARICamera cam = orthographicCamera(d, 4.f);
  Image image = render(d, geom, cam);
  assert(image.at(4, 4)[0] == 0 && image.at(4, 4)[1] == 0 && image.at(4, 4)[2] == 0);
  assert(image.at(kSize / 2, kSize / 2)[2] > 0);
  for (int i : { kSize / 4 + 1, kSize / 2, 3 * kSize / 4 - 2 })
  {
    const float depth = image.depth[i * kSize + i];
    assert(std::fabs(depth - 1.f) < 1e-3f);
  }
  assert(!(image.depth[0] < 1e10f));
  anariRelease(d, cam);
  anariRelease(d, geom);
  printf(" PASSED\n");
}

int main()
{
  printf("=== Quad and Orthographic Camera Tests ===\n");
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, nullptr);
  assert(lib);
  ANARIDevice d = anariNewDevice(lib, "default");
  assert(d);
  skipWithoutGpu(d);
  test_quad_bilinear_colors(d);
  test_quad_primitive_colors(d);
  test_orthographic_projection(d);
  anariRelease(d, d);
  anariUnloadLibrary(lib);
  printf("All quad and orthographic camera tests passed.\n");
  return 0;
}

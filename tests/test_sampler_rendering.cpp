// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0
#include "TestGpu.h"

#include <algorithm>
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
  const uint8_t* at(int x, int y) const { return &color[(y * kSize + x) * 4]; }
};

// Two triangles covering the frame: the first below the diagonal from the
// bottom right to the top left, the second above it.
static ANARIGeometry fullFrame(ANARIDevice d)
{
  float pos[] = { -1, -1, 0, 1, -1, 0, -1, 1, 0, 1, 1, 0 };
  uint32_t index[] = { 0, 1, 2, 2, 1, 3 };
  ANARIGeometry geom = anariNewGeometry(d, "triangle");
  ANARIArray1D posArr = anariNewArray1D(d, pos, 0, 0, ANARI_FLOAT32_VEC3, 4);
  ANARIArray1D idxArr = anariNewArray1D(d, index, 0, 0, ANARI_UINT32_VEC3, 2);
  anariSetParameter(d, geom, "vertex.position", ANARI_ARRAY1D, &posArr);
  anariSetParameter(d, geom, "primitive.index", ANARI_ARRAY1D, &idxArr);
  anariRelease(d, posArr);
  anariRelease(d, idxArr);
  return geom;
}

static void setAttribute(
  ANARIDevice d, ANARIGeometry geom, const char* name, ANARIDataType type, const void* data)
{
  ANARIArray1D arr = anariNewArray1D(d, data, 0, 0, type, 4);
  anariSetParameter(d, geom, name, ANARI_ARRAY1D, &arr);
  anariRelease(d, arr);
}

static Image render(ANARIDevice d, ANARIGeometry geom, ANARISampler sampler)
{
  anariCommitParameters(d, geom);
  anariCommitParameters(d, sampler);
  ANARIMaterial mat = anariNewMaterial(d, "matte");
  anariSetParameter(d, mat, "color", ANARI_SAMPLER, &sampler);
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
  ANARICamera cam = anariNewCamera(d, "orthographic");
  float pos[] = { 0, 0, 1 }, height = 2.f;
  anariSetParameter(d, cam, "position", ANARI_FLOAT32_VEC3, pos);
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
         (ANARIObject)world, (ANARIObject)surfArr, (ANARIObject)lightArr, (ANARIObject)light,
         (ANARIObject)surf, (ANARIObject)mat, (ANARIObject)sampler, (ANARIObject)geom })
    anariRelease(d, o);
  return image;
}

static bool is(const uint8_t* p, int r, int g, int b)
{
  return std::abs(p[0] - r) <= 2 && std::abs(p[1] - g) <= 2 && std::abs(p[2] - b) <= 2;
}

static void test_image1d_sampler(ANARIDevice d)
{
  printf("  test_image1d_sampler...");
  ANARIGeometry geom = fullFrame(d);
  float u[] = { 0, 1, 0, 1 };
  setAttribute(d, geom, "vertex.attribute1", ANARI_FLOAT32, u);
  const uint8_t texels[] = { 255, 0, 0, 255, 0, 255, 0, 255 };
  ANARISampler sampler = anariNewSampler(d, "image1D");
  ANARIArray1D img = anariNewArray1D(d, texels, 0, 0, ANARI_UFIXED8_VEC4, 2);
  anariSetParameter(d, sampler, "image", ANARI_ARRAY1D, &img);
  anariSetParameter(d, sampler, "inAttribute", ANARI_STRING, "attribute1");
  anariSetParameter(d, sampler, "filter", ANARI_STRING, "nearest");
  anariRelease(d, img);
  Image image = render(d, geom, sampler);
  assert(is(image.at(kSize / 4, kSize / 2), 255, 0, 0));
  assert(is(image.at(3 * kSize / 4, kSize / 2), 0, 255, 0));
  printf(" PASSED\n");
}

static void test_image3d_sampler(ANARIDevice d)
{
  printf("  test_image3d_sampler...");
  ANARIGeometry geom = fullFrame(d);
  float uvw[] = { 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 1 };
  setAttribute(d, geom, "vertex.attribute1", ANARI_FLOAT32_VEC3, uvw);
  std::vector<uint8_t> texels(8 * 4, 255);
  const uint8_t red[] = { 255, 0, 0, 255 }, green[] = { 0, 255, 0, 255 },
                blue[] = { 0, 0, 255, 255 };
  std::copy(red, red + 4, &texels[0]);
  std::copy(green, green + 4, &texels[1 * 4]);
  std::copy(blue, blue + 4, &texels[5 * 4]);
  ANARISampler sampler = anariNewSampler(d, "image3D");
  ANARIArray3D img = anariNewArray3D(d, texels.data(), 0, 0, ANARI_UFIXED8_VEC4, 2, 2, 2);
  anariSetParameter(d, sampler, "image", ANARI_ARRAY3D, &img);
  anariSetParameter(d, sampler, "inAttribute", ANARI_STRING, "attribute1");
  anariSetParameter(d, sampler, "filter", ANARI_STRING, "nearest");
  anariRelease(d, img);
  Image image = render(d, geom, sampler);
  assert(is(image.at(kSize / 4, kSize / 2), 255, 0, 0));
  assert(is(image.at(3 * kSize / 4, kSize / 2), 0, 0, 255));
  printf(" PASSED\n");
}

static void test_transform_sampler(ANARIDevice d)
{
  printf("  test_transform_sampler...");
  ANARIGeometry geom = fullFrame(d);
  float red[] = { 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1 };
  setAttribute(d, geom, "vertex.attribute0", ANARI_FLOAT32_VEC4, red);
  float swapRedGreen[] = { 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 };
  float offset[] = { 0, 0, 0.5f, 0 };
  ANARISampler sampler = anariNewSampler(d, "transform");
  anariSetParameter(d, sampler, "outTransform", ANARI_FLOAT32_MAT4, swapRedGreen);
  anariSetParameter(d, sampler, "outOffset", ANARI_FLOAT32_VEC4, offset);
  Image image = render(d, geom, sampler);
  assert(is(image.at(kSize / 2, kSize / 2), 0, 255, 128));
  printf(" PASSED\n");
}

static void test_primitive_sampler(ANARIDevice d)
{
  printf("  test_primitive_sampler...");
  const float colors[] = { 1, 0, 0, 0, 1, 0, 0, 0, 1 };
  for (uint64_t offset : { 0, 1 })
  {
    ANARIGeometry geom = fullFrame(d);
    ANARISampler sampler = anariNewSampler(d, "primitive");
    ANARIArray1D arr = anariNewArray1D(d, colors, 0, 0, ANARI_FLOAT32_VEC3, 3);
    anariSetParameter(d, sampler, "array", ANARI_ARRAY1D, &arr);
    if (offset)
      anariSetParameter(d, sampler, "inOffset", ANARI_UINT64, &offset);
    anariRelease(d, arr);
    Image image = render(d, geom, sampler);
    const uint8_t *below = image.at(8, 8), *above = image.at(kSize - 8, kSize - 8);
    if (offset == 0)
      assert(is(below, 255, 0, 0) && is(above, 0, 255, 0));
    else
      assert(is(below, 0, 255, 0) && is(above, 0, 0, 255));
  }
  printf(" PASSED\n");
}

int main()
{
  printf("=== Sampler Rendering Tests ===\n");
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, nullptr);
  assert(lib);
  ANARIDevice d = anariNewDevice(lib, "default");
  assert(d);
  skipWithoutGpu(d);
  test_image1d_sampler(d);
  test_image3d_sampler(d);
  test_transform_sampler(d);
  test_primitive_sampler(d);
  anariRelease(d, d);
  anariUnloadLibrary(lib);
  printf("All sampler rendering tests passed.\n");
  return 0;
}

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

using namespace test;

namespace
{

const float3 kRed(1.f, 0.f, 0.f);
const float3 kGreen(0.f, 1.f, 0.f);
const float3 kWhite(1.f);
const float4 kClear(0.f);

// Only ambient light, so a surface shows its material color.
anari::Renderer ambient(anari::Device d, float4 background)
{
  return renderer(d, background, 1.f);
}

anari::Surface sheet(anari::Device d, float z, float3 color, float opacity)
{
  return surface(d, rectangle(d, -1.f, -1.f, 1.f, 1.f, z),
    matte(d, color, opacity, opacity < 1.f ? "blend" : "opaque"));
}

float4 center(const Image& image)
{
  return image.at(image.width / 2, image.height / 2);
}

float4 renderCenter(Device& d, const std::vector<anari::Surface>& surfaces,
  float4 background = kClear, float* depth = nullptr)
{
  anari::Frame f = frame(d, world(d, surfaces), orthographicCamera(d), ambient(d, background));
  const Image image = render(d, f);
  anari::release(d, f);
  if (depth)
    *depth = image.depthAt(image.width / 2, image.height / 2);
  return center(image);
}

void testOverBackground(Device& d)
{
  printf("  test_over_background...");
  float depth = 0.f;
  const float4 c =
    renderCenter(d, { sheet(d, 0.f, kRed, 0.5f) }, float4(0.f, 0.f, 1.f, 1.f), &depth);
  assert(near(c, float4(0.5f, 0.f, 0.5f, 1.f)));
  assert(near(depth, 1.f));
  assert(near(renderCenter(d, { sheet(d, 0.f, kRed, 0.25f) }), float4(0.25f, 0.f, 0.f, 0.25f)));
  printf(" PASSED\n");
}

void testLayersInAnyOrder(Device& d)
{
  printf("  test_layers_in_any_order...");
  const float4 expected(0.25f, 0.5f, 0.f, 0.75f);
  assert(
    near(renderCenter(d, { sheet(d, 0.f, kRed, 0.5f), sheet(d, 0.5f, kGreen, 0.5f) }), expected));
  assert(
    near(renderCenter(d, { sheet(d, 0.5f, kGreen, 0.5f), sheet(d, 0.f, kRed, 0.5f) }), expected));

  std::vector<anari::Surface> stack;
  float4 twelve(0.f);
  for (int i = 0; i < 6; i++)
    stack.push_back(sheet(d, -0.5f + 0.2f * float(i), i % 2 ? kGreen : kRed, 0.25f));
  for (int i = 0; i < 6; i++)
  {
    const float3 color = i % 2 ? kGreen : kRed;
    twelve = float4(0.25f * color + 0.75f * twelve.xyz(), 0.25f + 0.75f * twelve.w);
  }
  assert(near(renderCenter(d, stack), twelve));
  printf(" PASSED\n");
}

void testWithOpaqueSurfaces(Device& d)
{
  printf("  test_with_opaque_surfaces...");
  float depth = 0.f;
  float4 c =
    renderCenter(d, { sheet(d, 0.f, kRed, 0.5f), sheet(d, 0.5f, kWhite, 1.f) }, kClear, &depth);
  assert(near(c, float4(1.f, 1.f, 1.f, 1.f)) && near(depth, 0.5f));
  c = renderCenter(d, { sheet(d, 0.5f, kRed, 0.5f), sheet(d, 0.f, kWhite, 1.f) }, kClear, &depth);
  assert(near(c, float4(1.f, 0.5f, 0.5f, 1.f)) && near(depth, 0.5f));
  c = renderCenter(d, { sheet(d, 0.f, kWhite, 1.f), sheet(d, 0.5f, kRed, 0.5f) }, kClear, &depth);
  assert(near(c, float4(1.f, 0.5f, 0.5f, 1.f)) && near(depth, 0.5f));
  printf(" PASSED\n");
}

anari::Surface sphere(anari::Device d, anari::Material material)
{
  const float3 position(0.f, 0.f, 0.f);
  anari::Geometry geometry = anari::newObject<anari::Geometry>(d, "sphere");
  anari::setParameterArray1D(d, geometry, "vertex.position", &position, 1);
  anari::setParameter(d, geometry, "radius", 0.5f);
  anari::commitParameters(d, geometry);
  return surface(d, geometry, material);
}

anari::Material blendedPbr(anari::Device d, float3 color, float opacity)
{
  anari::Material material = anari::newObject<anari::Material>(d, "physicallyBased");
  anari::setParameter(d, material, "baseColor", color);
  anari::setParameter(d, material, "opacity", opacity);
  anari::setParameter(d, material, "alphaMode", "blend");
  anari::commitParameters(d, material);
  return material;
}

// A sphere is seen through its front and its back.
void testSphere(Device& d)
{
  printf("  test_sphere...");
  const float4 expected(0.75f, 0.f, 0.f, 0.75f);
  float depth = 0.f;
  assert(
    near(renderCenter(d, { sphere(d, matte(d, kRed, 0.5f, "blend")) }, kClear, &depth), expected));
  assert(near(depth, 0.5f));
  const float4 pbr = renderCenter(d, { sphere(d, blendedPbr(d, kRed, 0.5f)) });
  assert(pbr.x > 0.3f && near(pbr.y, 0.f) && near(pbr.z, 0.f) && near(pbr.w, 0.75f));
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Translucency Tests ===\n");
  Device d;
  testOverBackground(d);
  testLayersInAnyOrder(d);
  testWithOpaqueSurfaces(d);
  testSphere(d);
  printf("All translucency tests passed.\n");
  return 0;
}

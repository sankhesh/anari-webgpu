// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

using namespace test;

namespace
{

// A square of side 1 that faces the origin from two units along 'axis'.
anari::Surface square(anari::Device d, float3 axis, float3 u, float3 color)
{
  const float3 v = linalg::cross(axis, u);
  const float3 c = 2.f * axis;
  return surface(d,
    triangles(d,
      { c - 0.5f * u - 0.5f * v, c + 0.5f * u - 0.5f * v, c - 0.5f * u + 0.5f * v,
        c + 0.5f * u + 0.5f * v },
      { { 0, 1, 2 }, { 2, 1, 3 } }),
    matte(d, color));
}

anari::Camera camera(anari::Device d, float3 direction, float3 up)
{
  anari::Camera c = anari::newObject<anari::Camera>(d, "omnidirectional");
  anari::setParameter(d, c, "position", float3(0.f));
  anari::setParameter(d, c, "direction", direction);
  anari::setParameter(d, c, "up", up);
  anari::commitParameters(d, c);
  return c;
}

void testSurroundings(Device& d)
{
  printf("  test_surroundings...");
  assert(d.hasExtension("ANARI_KHR_CAMERA_OMNIDIRECTIONAL"));
  const float3 x(1.f, 0.f, 0.f), y(0.f, 1.f, 0.f), z(0.f, 0.f, 1.f);
  const float4 red(1.f, 0.f, 0.f, 1.f), green(0.f, 1.f, 0.f, 1.f), blue(0.f, 0.f, 1.f, 1.f);
  const float4 white(1.f), gray(0.5f, 0.5f, 0.5f, 1.f);
  anari::World w = world(d,
    { square(d, -z, x, red.xyz()), square(d, x, y, green.xyz()), square(d, y, x, blue.xyz()),
      square(d, z, x, white.xyz()) });
  anari::Frame f = frame(d, w, camera(d, -z, y), renderer(d, gray, 1.f), 64, 32);
  const Image image = render(d, f);
  anari::release(d, f);

  // The middle of the image is ahead, a quarter to its right is +x, and its ends are behind.
  assert(near(image.at(32, 16), red) && near(image.depthAt(32, 16), 2.f, 0.03f));
  assert(near(image.at(48, 16), green) && near(image.depthAt(48, 16), 2.f, 0.03f));
  assert(near(image.at(16, 16), gray));
  assert(near(image.at(0, 16), white) && near(image.at(63, 16), white));
  // The top row is straight up and the bottom row straight down.
  assert(near(image.at(32, 31), blue) && near(image.at(5, 31), blue));
  assert(near(image.at(32, 0), gray));
  // The square ahead spans 14 degrees either side of the middle: 2.5 pixels of 5.6 degrees.
  assert(near(image.at(33, 16), red) && near(image.at(36, 16), gray));
  assert(near(image.at(32, 17), red) && near(image.at(32, 20), gray));
  printf(" PASSED\n");
}

// A camera that is lined up with an hdri light sees the light's image.
void testEnvironment(Device& d)
{
  printf("  test_environment...");
  std::vector<float3> radiance(8 * 4);
  for (size_t i = 0; i < radiance.size(); i++)
    radiance[i] = float3(float(i % 8) / 8.f, std::floor(float(i) / 8.f) / 4.f, 0.5f);
  anari::Light light = anari::newObject<anari::Light>(d, "hdri");
  anari::setParameterArray2D(d, light, "radiance", radiance.data(), 8, 4);
  anari::setParameter(d, light, "up", float3(0.f, 0.f, 1.f));
  anari::setParameter(d, light, "direction", float3(1.f, 0.f, 0.f));
  anari::commitParameters(d, light);
  anari::Frame f = frame(d, world(d, {}, { light }),
    camera(d, float3(1.f, 0.f, 0.f), float3(0.f, 0.f, 1.f)), renderer(d), 8, 4);
  const Image image = render(d, f);
  anari::release(d, f);
  for (size_t i = 0; i < radiance.size(); i++)
    assert(near(image.color[i], float4(radiance[i], 1.f)));
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Omnidirectional Camera Tests ===\n");
  Device d;
  testSurroundings(d);
  testEnvironment(d);
  printf("All omnidirectional camera tests passed.\n");
  return 0;
}

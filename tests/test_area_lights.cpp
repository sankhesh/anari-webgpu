// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

using namespace test;

namespace
{

const float kPi = 3.14159265f;

// A white plane at z = 0 that faces +z, seen from above without ambient light.
Image renderPlane(Device& d, anari::Light light, float halfSize = 1.f)
{
  anari::Surface plane =
    surface(d, rectangle(d, -halfSize, -halfSize, halfSize, halfSize, 0.f), matte(d, float3(1.f)));
  anari::Frame f = frame(d, world(d, { plane }, { light }), orthographicCamera(d), renderer(d));
  const Image image = render(d, f);
  anari::release(d, f);
  return image;
}

float center(const Image& image)
{
  return image.at(image.width / 2, image.height / 2).x;
}

// A 0.1 by 0.1 quad, two units above the middle of the plane.
anari::Light quad(
  anari::Device d, const char* brightness, float value, const char* side, bool facesDown)
{
  anari::Light light = anari::newObject<anari::Light>(d, "quad");
  anari::setParameter(d, light, "position", float3(-0.05f, -0.05f, 2.f));
  anari::setParameter(
    d, light, "edge1", facesDown ? float3(0.f, 0.1f, 0.f) : float3(0.1f, 0.f, 0.f));
  anari::setParameter(
    d, light, "edge2", facesDown ? float3(0.1f, 0.f, 0.f) : float3(0.f, 0.1f, 0.f));
  anari::setParameter(d, light, brightness, value);
  anari::setParameter(d, light, "side", side);
  anari::commitParameters(d, light);
  return light;
}

void testQuad(Device& d)
{
  printf("  test_quad...");
  assert(d.hasExtension("ANARI_KHR_LIGHT_QUAD"));
  // The plane reflects radiance * area / (distance^2 * pi).
  const float radiance = 0.5f * kPi * 4.f / 0.01f;
  assert(near(center(renderPlane(d, quad(d, "radiance", radiance, "front", true))), 0.5f));
  assert(near(center(renderPlane(d, quad(d, "intensity", radiance * 0.01f, "front", true))), 0.5f));
  assert(
    near(center(renderPlane(d, quad(d, "power", radiance * 0.01f * kPi, "front", true))), 0.5f));

  assert(near(center(renderPlane(d, quad(d, "radiance", radiance, "front", false))), 0.f));
  assert(near(center(renderPlane(d, quad(d, "radiance", radiance, "back", false))), 0.5f));
  assert(near(center(renderPlane(d, quad(d, "radiance", radiance, "back", true))), 0.f));
  assert(near(center(renderPlane(d, quad(d, "radiance", radiance, "both", false))), 0.5f));

  const Image image = renderPlane(d, quad(d, "radiance", radiance, "front", true));
  const float corner = image.at(1, 1).x;
  assert(corner > 0.05f && corner < 0.4f);
  printf(" PASSED\n");
}

anari::Light ring(anari::Device d, const char* subtype, float radius, float openingAngle,
  const char* brightness, float value)
{
  anari::Light light = anari::newObject<anari::Light>(d, subtype);
  anari::setParameter(d, light, "position", float3(0.f, 0.f, 2.f));
  anari::setParameter(d, light, "direction", float3(0.f, 0.f, -1.f));
  anari::setParameter(d, light, "openingAngle", openingAngle);
  anari::setParameter(d, light, "falloffAngle", 0.f);
  if (radius > 0.f)
  {
    anari::setParameter(d, light, "radius", radius);
    anari::setParameter(d, light, "innerRadius", 0.5f * radius);
  }
  anari::setParameter(d, light, brightness, value);
  anari::commitParameters(d, light);
  return light;
}

void testRing(Device& d)
{
  printf("  test_ring...");
  assert(d.hasExtension("ANARI_KHR_LIGHT_RING"));
  // The plane reflects intensity / (distance^2 * pi) below the light.
  const float intensity = 0.5f * kPi * 4.f;
  const Image wide = renderPlane(d, ring(d, "ring", 0.05f, kPi, "intensity", intensity));
  assert(near(center(wide), 0.5f));
  const Image spot = renderPlane(d, ring(d, "spot", 0.f, kPi, "intensity", intensity));
  assert(near(center(spot), 0.5f));
  // Unlike a spot light, the ring's emitter dims with the cosine of the angle to its axis.
  assert(wide.at(1, 1).x < spot.at(1, 1).x - 0.02f);

  const float area = kPi * (0.05f * 0.05f - 0.025f * 0.025f);
  assert(
    near(center(renderPlane(d, ring(d, "ring", 0.05f, kPi, "radiance", intensity / area))), 0.5f));
  // Without a radius it is a spot light.
  const Image point = renderPlane(d, ring(d, "ring", 0.f, kPi, "intensity", intensity));
  assert(near(point.at(1, 1).x, spot.at(1, 1).x, 1e-3f));

  // A cone of 0.2 radians lights a disk of radius 0.2 on the plane.
  const Image narrow = renderPlane(d, ring(d, "ring", 0.02f, 0.2f, "intensity", intensity));
  assert(near(center(narrow), 0.5f));
  assert(near(narrow.at(narrow.width / 2 + 12, narrow.height / 2).x, 0.f));
  printf(" PASSED\n");
}

anari::Light hdri(anari::Device d, const std::vector<float3>& texels, uint32_t width,
  float3 up = float3(0.f, 0.f, 1.f), float scale = 1.f)
{
  anari::Light light = anari::newObject<anari::Light>(d, "hdri");
  anari::setParameterArray2D(d, light, "radiance", texels.data(), width, texels.size() / width);
  anari::setParameter(d, light, "up", up);
  anari::setParameter(d, light, "direction", float3(1.f, 0.f, 0.f));
  anari::setParameter(d, light, "scale", scale);
  anari::commitParameters(d, light);
  return light;
}

// What a camera at the origin sees of the environment along 'direction'.
float4 lookAt(Device& d, anari::Light light, float3 direction, float3 up)
{
  anari::Camera camera = anari::newObject<anari::Camera>(d, "orthographic");
  anari::setParameter(d, camera, "position", float3(0.f));
  anari::setParameter(d, camera, "direction", direction);
  anari::setParameter(d, camera, "up", up);
  anari::commitParameters(d, camera);
  anari::Frame f = frame(d, world(d, {}, { light }), camera, renderer(d), 16, 16);
  const Image image = render(d, f);
  anari::release(d, f);
  return image.at(8, 8);
}

void testHdri(Device& d)
{
  printf("  test_hdri...");
  assert(d.hasExtension("ANARI_KHR_LIGHT_HDRI"));
  const float3 x(1.f, 0.f, 0.f), y(0.f, 1.f, 0.f), z(0.f, 0.f, 1.f);

  // A uniform environment lights a white surface to its own radiance, and shows around it.
  const std::vector<float3> uniform(8 * 4, float3(0.5f));
  Image image = renderPlane(d, hdri(d, uniform, 8), 0.5f);
  assert(near(center(image), 0.5f));
  assert(near(image.at(1, 1), float4(0.5f, 0.5f, 0.5f, 1.f)));
  assert(near(center(renderPlane(d, hdri(d, uniform, 8, z, 2.f), 0.5f)), 1.f));

  // The first rows of the image are below the horizon. Light only the sky.
  std::vector<float3> sky(8 * 4, float3(0.f));
  for (size_t i = 8 * 2; i < sky.size(); i++)
    sky[i] = float3(1.f);
  image = renderPlane(d, hdri(d, sky, 8), 0.5f);
  assert(near(center(image), 1.f, 0.03f));
  assert(near(image.at(1, 1), float4(0.f, 0.f, 0.f, 1.f)));
  image = renderPlane(d, hdri(d, sky, 8, -z), 0.5f);
  assert(near(center(image), 0.f, 0.03f));
  assert(near(image.at(1, 1), float4(1.f, 1.f, 1.f, 1.f)));

  // The middle of the image is along 'direction', and the columns turn from +x toward +y.
  const float3 red(1.f, 0.f, 0.f), green(0.f, 1.f, 0.f), blue(0.f, 0.f, 1.f), white(1.f);
  const std::vector<float3> columns = { red, green, blue, white, red, green, blue, white };
  auto mix = [](float3 a, float3 b) { return float4(0.5f * (a + b), 1.f); };
  assert(near(lookAt(d, hdri(d, columns, 4), x, z), mix(green, blue)));
  assert(near(lookAt(d, hdri(d, columns, 4), -x, z), mix(white, red)));
  assert(near(lookAt(d, hdri(d, columns, 4), -y, z), mix(blue, white)));
  assert(near(lookAt(d, hdri(d, columns, 4), y, z), mix(red, green)));
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Area Light Tests ===\n");
  Device d;
  testQuad(d);
  testRing(d);
  testHdri(d);
  printf("All area light tests passed.\n");
  return 0;
}

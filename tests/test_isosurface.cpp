// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

using namespace test;

namespace
{

const float kPi = 3.14159265f;

// The distance to the origin, on 17^3 points that span [-1, 1]^3.
anari::SpatialField distanceField(anari::Device d)
{
  const uint32_t n = 17;
  std::vector<float> values(n * n * n);
  for (uint32_t z = 0; z < n; z++)
    for (uint32_t y = 0; y < n; y++)
      for (uint32_t x = 0; x < n; x++)
        values[(z * n + y) * n + x] =
          linalg::length(float3(float(x), float(y), float(z)) * 0.125f - 1.f);
  anari::SpatialField field = anari::newObject<anari::SpatialField>(d, "structuredRegular");
  anari::setParameterArray3D(d, field, "data", values.data(), n, n, n);
  anari::setParameter(d, field, "origin", float3(-1.f));
  anari::setParameter(d, field, "spacing", float3(0.125f));
  anari::commitParameters(d, field);
  return field;
}

anari::Geometry isosurface(anari::Device d, const std::vector<float>& isovalues)
{
  anari::Geometry geometry = anari::newObject<anari::Geometry>(d, "isosurface");
  anari::setAndReleaseParameter(d, geometry, "field", distanceField(d));
  if (isovalues.size() == 1)
    anari::setParameter(d, geometry, "isovalue", isovalues[0]);
  else
    anari::setParameterArray1D(d, geometry, "isovalue", isovalues.data(), isovalues.size());
  return geometry;
}

anari::Light overhead(anari::Device d)
{
  anari::Light light = anari::newObject<anari::Light>(d, "directional");
  anari::setParameter(d, light, "direction", float3(0.f, 0.f, -1.f));
  anari::setParameter(d, light, "irradiance", 1.f);
  anari::commitParameters(d, light);
  return light;
}

void testSphere(Device& d)
{
  printf("  test_sphere...");
  assert(d.hasExtension("ANARI_KHR_GEOMETRY_ISOSURFACE"));
  anari::Geometry geometry = isosurface(d, { 0.5f });
  anari::commitParameters(d, geometry);
  anari::Frame f =
    frame(d, world(d, { surface(d, geometry, matte(d, float3(1.f))) }, { overhead(d) }),
      orthographicCamera(d), renderer(d));
  const Image image = render(d, f);
  const uint32_t c = image.width / 2;
  // The sphere of radius 0.5 covers 16 pixels either side of the center.
  assert(near(image.at(c, c).x, 1.f / kPi) && near(image.depthAt(c, c), 0.5f));
  assert(image.at(c + 14, c).x > 0.05f && image.at(c, c - 14).x > 0.05f);
  assert(near(image.at(c + 18, c), float4(0.f, 0.f, 0.f, 1.f)));
  assert(near(image.at(c, c - 18), float4(0.f, 0.f, 0.f, 1.f)));
  // It is shaded with the field's gradient, so it darkens toward its edge.
  assert(image.at(c + 8, c).x < image.at(c, c).x - 0.02f);
  assert(near(image.at(c + 8, c).x, std::sqrt(1.f - 0.25f) / kPi, 0.03f));
  anari::release(d, f);
  printf(" PASSED\n");
}

void testIsovalues(Device& d)
{
  printf("  test_isovalues...");
  anari::Geometry geometry = isosurface(d, { 0.25f, 0.5f, 5.f });
  const float3 colors[] = { { 0.f, 1.f, 0.f }, { 1.f, 0.f, 0.f }, { 0.f, 0.f, 1.f } };
  const uint32_t ids[] = { 7, 9, 11 };
  anari::setParameterArray1D(d, geometry, "primitive.color", colors, 3);
  anari::setParameterArray1D(d, geometry, "primitive.id", ids, 3);
  anari::commitParameters(d, geometry);

  anari::Material material = anari::newObject<anari::Material>(d, "matte");
  anari::setParameter(d, material, "color", "color");
  anari::commitParameters(d, material);
  anari::retain(d, geometry);
  anari::Frame f = frame(d, world(d, { surface(d, geometry, material) }), orthographicCamera(d),
    renderer(d, float4(0.f, 0.f, 0.f, 1.f), 1.f));
  anari::setParameter(d, f, "channel.primitiveId", ANARI_UINT32);
  anari::commitParameters(d, f);
  Image image = render(d, f);
  const uint32_t c = image.width / 2;
  // The outer surface hides the inner one, and no surface has the third value.
  assert(near(image.at(c, c), float4(1.f, 0.f, 0.f, 1.f)) && near(image.depthAt(c, c), 0.5f));
  auto primitive = anari::map<uint32_t>(d, f, "channel.primitiveId");
  assert(primitive.data[c * image.width + c] == 9);
  assert(primitive.data[0] == ~0u);
  anari::unmap(d, f, "channel.primitiveId");

  // A new list of values makes the surface again.
  anari::setParameter(d, geometry, "isovalue", 0.25f);
  anari::commitParameters(d, geometry);
  image = render(d, f);
  assert(near(image.at(c, c), float4(0.f, 1.f, 0.f, 1.f)) && near(image.depthAt(c, c), 0.75f));
  assert(near(image.at(c + 12, c), float4(0.f, 0.f, 0.f, 1.f)));
  primitive = anari::map<uint32_t>(d, f, "channel.primitiveId");
  assert(primitive.data[c * image.width + c] == 7);
  anari::unmap(d, f, "channel.primitiveId");
  anari::release(d, f);
  anari::release(d, geometry);
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Isosurface Tests ===\n");
  Device d;
  testSphere(d);
  testIsovalues(d);
  printf("All isosurface tests passed.\n");
  return 0;
}

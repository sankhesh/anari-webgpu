// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

#include <nanovdb/tools/CreatePrimitives.h>

using namespace test;

namespace
{

const float4 kBlack(0.f, 0.f, 0.f, 1.f);

// Blue at 0 and red at 1, and opaque within a hundredth of a unit. With upperHalf, values below
// a half are clear and the ones above are red.
anari::Volume volume(anari::Device d, anari::SpatialField field, bool upperHalf = false)
{
  const float3 blue(0.f, 0.f, 1.f), red(1.f, 0.f, 0.f);
  const std::vector<float3> colors =
    upperHalf ? std::vector<float3>{ blue, red, red } : std::vector<float3>{ blue, red };
  const std::vector<float> opacities =
    upperHalf ? std::vector<float>{ 0.f, 0.f, 1.f } : std::vector<float>{ 1.f, 1.f };
  anari::Volume v = anari::newObject<anari::Volume>(d, "transferFunction1D");
  anari::setAndReleaseParameter(d, v, "value", field);
  anari::setParameterArray1D(d, v, "color", colors.data(), colors.size());
  anari::setParameterArray1D(d, v, "opacity", opacities.data(), opacities.size());
  const float range[] = { 0.f, 1.f };
  anariSetParameter(d, v, "valueRange", ANARI_FLOAT32_BOX1, range);
  anari::setParameter(d, v, "unitDistance", 0.01f);
  anari::commitParameters(d, v);
  return v;
}

Image renderVolume(Device& d, anari::SpatialField field, bool upperHalf = false)
{
  anari::Frame f =
    frame(d, world(d, {}, {}, { volume(d, field, upperHalf) }), orthographicCamera(d), renderer(d));
  const Image image = render(d, f);
  anari::release(d, f);
  return image;
}

// The pixel that shows a point of the plane the camera looks at, which spans [-1, 1].
float4 at(const Image& image, float x, float y)
{
  return image.at(uint32_t((x + 1.f) * 0.5f * float(image.width)),
    uint32_t((y + 1.f) * 0.5f * float(image.height)));
}

anari::SpatialField unstructured(anari::Device d, const std::vector<float3>& positions,
  const std::vector<uint32_t>& indices, const std::vector<float>& vertexData,
  const std::vector<float>& cellData, const std::vector<uint8_t>& types,
  const std::vector<uint32_t>& cellIndex)
{
  anari::SpatialField field = anari::newObject<anari::SpatialField>(d, "unstructured");
  anari::setParameterArray1D(d, field, "vertex.position", positions.data(), positions.size());
  anari::setParameterArray1D(d, field, "index", indices.data(), indices.size());
  if (!vertexData.empty())
    anari::setParameterArray1D(d, field, "vertex.data", vertexData.data(), vertexData.size());
  if (!cellData.empty())
    anari::setParameterArray1D(d, field, "cell.data", cellData.data(), cellData.size());
  if (!types.empty())
    anari::setParameterArray1D(d, field, "cell.type", types.data(), types.size());
  if (!cellIndex.empty())
    anari::setParameterArray1D(d, field, "cell.index", cellIndex.data(), cellIndex.size());
  anari::commitParameters(d, field);
  return field;
}

// The corners of a box, in the order of a VTK hexahedron.
std::vector<float3> box(float3 lo, float3 hi)
{
  return { { lo.x, lo.y, lo.z }, { hi.x, lo.y, lo.z }, { hi.x, hi.y, lo.z }, { lo.x, hi.y, lo.z },
    { lo.x, lo.y, hi.z }, { hi.x, lo.y, hi.z }, { hi.x, hi.y, hi.z }, { lo.x, hi.y, hi.z } };
}

void testHexahedron(Device& d)
{
  printf("  test_hexahedron...");
  assert(d.hasExtension("ANARI_KHR_SPATIAL_FIELD_UNSTRUCTURED"));
  // The value runs from 0 at x = -0.5 to 1 at x = 0.5.
  const std::vector<float3> positions = box(float3(-0.5f), float3(0.5f));
  std::vector<float> data;
  for (const float3& p : positions)
    data.push_back(p.x + 0.5f);
  const Image image = renderVolume(
    d, unstructured(d, positions, { 0, 1, 2, 3, 4, 5, 6, 7 }, data, {}, { 12 }, { 0 }));
  assert(near(at(image, -0.25f, 0.f), float4(0.25f, 0.f, 0.75f, 1.f), 0.04f));
  assert(near(at(image, 0.25f, 0.3f), float4(0.75f, 0.f, 0.25f, 1.f), 0.04f));
  assert(near(at(image, 0.7f, 0.f), kBlack) && near(at(image, 0.f, -0.7f), kBlack));
  printf(" PASSED\n");
}

// A wedge fills half of its bounding box, and the other half has no value.
void testWedge(Device& d)
{
  printf("  test_wedge...");
  const std::vector<float3> positions = { { -0.5f, -0.5f, -0.5f }, { 0.5f, -0.5f, -0.5f },
    { -0.5f, 0.5f, -0.5f }, { -0.5f, -0.5f, 0.5f }, { 0.5f, -0.5f, 0.5f }, { -0.5f, 0.5f, 0.5f } };
  const Image image =
    renderVolume(d, unstructured(d, positions, { 0, 1, 2, 3, 4, 5 }, {}, { 1.f }, { 13 }, {}));
  assert(near(at(image, -0.25f, -0.25f), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(at(image, -0.4f, 0.3f), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(at(image, 0.25f, 0.25f), kBlack) && near(at(image, 0.4f, -0.2f), kBlack));
  printf(" PASSED\n");
}

// A tetrahedron and a pyramid to the left of a hexahedron, each with a value of its own.
void testMixedCells(Device& d)
{
  printf("  test_mixed_cells...");
  std::vector<float3> positions = { { -0.5f, -0.25f, -0.25f }, { 0.f, -0.25f, -0.25f },
    { -0.5f, 0.25f, -0.25f }, { -0.5f, -0.25f, 0.25f } };
  const std::vector<float3> base = { { -0.5f, 0.5f, -0.25f }, { 0.f, 0.5f, -0.25f },
    { 0.f, 0.9f, -0.25f }, { -0.5f, 0.9f, -0.25f }, { -0.25f, 0.7f, 0.25f } };
  positions.insert(positions.end(), base.begin(), base.end());
  const std::vector<float3> hexahedron =
    box(float3(0.f, -0.25f, -0.25f), float3(0.5f, 0.25f, 0.25f));
  positions.insert(positions.end(), hexahedron.begin(), hexahedron.end());
  std::vector<uint32_t> indices(positions.size());
  for (uint32_t i = 0; i < indices.size(); i++)
    indices[i] = i;

  const float4 blue(0.f, 0.f, 1.f, 1.f), purple(0.5f, 0.f, 0.5f, 1.f), red(1.f, 0.f, 0.f, 1.f);
  for (bool withCellIndex : { true, false })
  {
    const Image image = renderVolume(d,
      unstructured(d, positions, indices, {}, { 0.f, 0.5f, 1.f }, { 10, 14, 12 },
        withCellIndex ? std::vector<uint32_t>{ 0, 4, 9 } : std::vector<uint32_t>{}));
    assert(near(at(image, -0.4f, -0.15f), blue));
    assert(near(at(image, -0.25f, 0.7f), purple));
    assert(near(at(image, 0.25f, 0.f), red));
    assert(near(at(image, -0.1f, 0.2f), kBlack) && near(at(image, 0.25f, 0.7f), kBlack));
  }
  // Without cell types, a cell's type follows from its number of corners.
  const Image image =
    renderVolume(d, unstructured(d, positions, indices, {}, { 0.f, 0.5f, 1.f }, {}, { 0, 4, 9 }));
  assert(near(at(image, -0.4f, -0.15f), blue) && near(at(image, -0.25f, 0.7f), purple) &&
    near(at(image, 0.25f, 0.f), red));
  printf(" PASSED\n");
}

anari::Surface isosurface(anari::Device d, anari::SpatialField field, float isovalue)
{
  anari::Geometry geometry = anari::newObject<anari::Geometry>(d, "isosurface");
  anari::setAndReleaseParameter(d, geometry, "field", field);
  anari::setParameter(d, geometry, "isovalue", isovalue);
  anari::commitParameters(d, geometry);
  return surface(d, geometry, matte(d, float3(1.f)));
}

void testUnstructuredIsosurface(Device& d)
{
  printf("  test_unstructured_isosurface...");
  const std::vector<float3> positions = { { -0.5f, -0.5f, -0.5f }, { 0.5f, -0.5f, -0.5f },
    { -0.5f, 0.5f, -0.5f }, { -0.5f, -0.5f, 0.5f }, { 0.5f, -0.5f, 0.5f }, { -0.5f, 0.5f, 0.5f } };
  std::vector<float> data;
  for (const float3& p : positions)
    data.push_back(p.z + 0.5f);
  anari::Frame f = frame(d,
    world(d,
      { isosurface(
        d, unstructured(d, positions, { 0, 1, 2, 3, 4, 5 }, data, {}, { 13 }, {}), 0.25f) }),
    orthographicCamera(d), renderer(d, kBlack, 1.f));
  const Image image = render(d, f);
  anari::release(d, f);
  // The surface is the triangle of the wedge at z = -0.25.
  assert(near(at(image, -0.3f, -0.3f), float4(1.f)));
  assert(near(image.depthAt(uint32_t(0.35f * 64.f), uint32_t(0.35f * 64.f)), 1.25f, 0.03f));
  assert(near(at(image, 0.25f, 0.25f), kBlack) && near(at(image, -0.7f, 0.f), kBlack));
  printf(" PASSED\n");
}

anari::SpatialField nanovdbField(anari::Device d, const void* blob, size_t size)
{
  anari::SpatialField field = anari::newObject<anari::SpatialField>(d, "nanovdb");
  anari::setParameterArray1D(d, field, "data", static_cast<const uint8_t*>(blob), size);
  anari::commitParameters(d, field);
  return field;
}

// A fog sphere: 1 inside, falling to 0 at a radius of 0.5 over three voxels of 0.05.
void testNanoVDB(Device& d)
{
  printf("  test_nanovdb...");
  assert(d.hasExtension("ANARI_KHR_SPATIAL_FIELD_NANOVDB"));
  const auto handle =
    nanovdb::tools::createFogVolumeSphere<float>(0.5, nanovdb::Vec3d(0.0), 0.05, 3.0);
  assert(handle.bufferSize() > 0);
  Image image = renderVolume(d, nanovdbField(d, handle.data(), handle.bufferSize()), true);
  assert(near(at(image, 0.f, 0.f), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(at(image, 0.2f, -0.2f), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(at(image, 0.3f, 0.f), float4(1.f, 0.f, 0.f, 1.f)));
  // A ray 0.47 from the center stays where the density is below a half.
  assert(near(at(image, 0.47f, 0.f), kBlack) && near(at(image, 0.6f, 0.f), kBlack));

  // The density is a half at 0.075 below the sphere's surface.
  anari::Frame f =
    frame(d, world(d, { isosurface(d, nanovdbField(d, handle.data(), handle.bufferSize()), 0.5f) }),
      orthographicCamera(d), renderer(d, kBlack, 1.f));
  image = render(d, f);
  anari::release(d, f);
  assert(near(at(image, 0.f, 0.f), float4(1.f)));
  assert(near(image.depthAt(32, 32), 0.575f, 0.03f));
  assert(near(at(image, 0.3f, 0.f), float4(1.f)) && near(at(image, 0.5f, 0.f), kBlack));

  // Bytes that are no grid leave the field empty.
  const std::vector<uint8_t> zeros(4096, 0);
  image = renderVolume(d, nanovdbField(d, zeros.data(), zeros.size()));
  assert(near(at(image, 0.f, 0.f), kBlack));
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Spatial Field Tests ===\n");
  Device d;
  testHexahedron(d);
  testWedge(d);
  testMixedCells(d);
  testUnstructuredIsosurface(d);
  testNanoVDB(d);
  printf("All spatial field tests passed.\n");
  return 0;
}

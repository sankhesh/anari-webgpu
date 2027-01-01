// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

using namespace test;

namespace
{

const float4 kBlack(0.f, 0.f, 0.f, 1.f);
const float3 kBlue(0.f, 0.f, 1.f), kRed(1.f, 0.f, 0.f);

struct Mesh
{
  std::vector<float3> positions;
  std::vector<uint32_t> indices;
  std::vector<uint8_t> types;
  std::vector<float> vertexData;
  std::vector<float> cellData;

  // A box as one hexahedron with a value for the cell.
  void addBox(float3 lo, float3 hi, float value)
  {
    const uint32_t first = uint32_t(positions.size());
    const float3 corners[] = { { lo.x, lo.y, lo.z }, { hi.x, lo.y, lo.z }, { hi.x, hi.y, lo.z },
      { lo.x, hi.y, lo.z }, { lo.x, lo.y, hi.z }, { hi.x, lo.y, hi.z }, { hi.x, hi.y, hi.z },
      { lo.x, hi.y, hi.z } };
    for (uint32_t k = 0; k < 8; k++)
    {
      positions.push_back(corners[k]);
      indices.push_back(first + k);
    }
    types.push_back(12);
    cellData.push_back(value);
  }
};

// n hexahedra along each axis of [-half, half]. With shared, neighbors use the same vertices.
Mesh grid(uint32_t n, float half, bool shared)
{
  std::vector<float3> points;
  for (uint32_t z = 0; z <= n; z++)
    for (uint32_t y = 0; y <= n; y++)
      for (uint32_t x = 0; x <= n; x++)
        points.push_back((float3{ float(x), float(y), float(z) } / float(n) - 0.5f) * 2.f * half);
  auto at = [n](uint32_t x, uint32_t y, uint32_t z) { return (z * (n + 1) + y) * (n + 1) + x; };

  Mesh mesh;
  if (shared)
    mesh.positions = points;
  for (uint32_t z = 0; z < n; z++)
  {
    for (uint32_t y = 0; y < n; y++)
    {
      for (uint32_t x = 0; x < n; x++)
      {
        const uint32_t corners[] = { at(x, y, z), at(x + 1, y, z), at(x + 1, y + 1, z),
          at(x, y + 1, z), at(x, y, z + 1), at(x + 1, y, z + 1), at(x + 1, y + 1, z + 1),
          at(x, y + 1, z + 1) };
        for (uint32_t corner : corners)
        {
          if (!shared)
            mesh.positions.push_back(points[corner]);
          mesh.indices.push_back(shared ? corner : uint32_t(mesh.positions.size() - 1));
        }
        mesh.types.push_back(12);
      }
    }
  }
  return mesh;
}

anari::SpatialField field(anari::Device d, const Mesh& mesh)
{
  anari::SpatialField f = anari::newObject<anari::SpatialField>(d, "unstructured");
  anari::setParameterArray1D(d, f, "vertex.position", mesh.positions.data(), mesh.positions.size());
  anari::setParameterArray1D(d, f, "index", mesh.indices.data(), mesh.indices.size());
  anari::setParameterArray1D(d, f, "cell.type", mesh.types.data(), mesh.types.size());
  if (!mesh.vertexData.empty())
    anari::setParameterArray1D(d, f, "vertex.data", mesh.vertexData.data(), mesh.vertexData.size());
  else
    anari::setParameterArray1D(d, f, "cell.data", mesh.cellData.data(), mesh.cellData.size());
  anari::commitParameters(d, f);
  return f;
}

struct Transfer
{
  std::vector<float3> colors{ kRed, kRed };
  std::vector<float> opacities{ 0.5f, 0.5f };
  float unitDistance{ 1.f };
};

anari::Volume volume(anari::Device d, anari::SpatialField f, const Transfer& transfer)
{
  anari::Volume v = anari::newObject<anari::Volume>(d, "transferFunction1D");
  anari::setAndReleaseParameter(d, v, "value", f);
  anari::setParameterArray1D(d, v, "color", transfer.colors.data(), transfer.colors.size());
  anari::setParameterArray1D(d, v, "opacity", transfer.opacities.data(), transfer.opacities.size());
  const float range[] = { 0.f, 1.f };
  anariSetParameter(d, v, "valueRange", ANARI_FLOAT32_BOX1, range);
  anari::setParameter(d, v, "unitDistance", transfer.unitDistance);
  anari::commitParameters(d, v);
  return v;
}

Image renderWorld(Device& d, anari::World w, anari::Camera camera = nullptr, float ambient = 0.f)
{
  anari::Frame f =
    frame(d, w, camera ? camera : orthographicCamera(d), renderer(d, kBlack, ambient));
  const Image image = render(d, f);
  anari::release(d, f);
  return image;
}

Image renderMesh(Device& d, const Mesh& mesh, const Transfer& transfer = {})
{
  return renderWorld(d, world(d, {}, {}, { volume(d, field(d, mesh), transfer) }));
}

// The pixel that shows a point of the plane the camera looks at, which spans [-1, 1].
float4 at(const Image& image, float x, float y)
{
  return image.at(uint32_t((x + 1.f) * 0.5f * float(image.width)),
    uint32_t((y + 1.f) * 0.5f * float(image.height)));
}

// What shows of red with an opacity of a half over a unit distance, through a length of it.
float4 through(float length)
{
  return float4(1.f - std::pow(0.5f, length), 0.f, 0.f, 1.f);
}

// A cell a fiftieth of the width of its neighbors shows, which it would not if the field were
// sampled at the spacing the other cells suggest.
void testThinCell(Device& d)
{
  printf("  test_thin_cell...");
  Mesh mesh;
  mesh.addBox(float3(-0.5f, -0.5f, -0.5f), float3(0.5f, 0.5f, 0.f), 0.f);
  mesh.addBox(float3(-0.3f, -0.3f, 0.f), float3(0.3f, 0.3f, 0.002f), 1.f);
  mesh.addBox(float3(-0.5f, -0.5f, 0.002f), float3(0.5f, 0.5f, 0.5f), 0.f);
  Transfer transfer;
  transfer.colors = { kBlue, kRed };
  transfer.opacities = { 0.f, 1.f };
  transfer.unitDistance = 0.001f;
  const Image image = renderMesh(d, mesh, transfer);
  assert(near(at(image, 0.f, 0.f), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(at(image, 0.25f, -0.25f), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(at(image, 0.4f, 0.4f), kBlack) && near(at(image, 0.7f, 0.f), kBlack));
  printf(" PASSED\n");
}

// A ray that leaves the mesh and enters it again adds up both stretches.
void testGap(Device& d)
{
  printf("  test_gap...");
  Mesh mesh;
  mesh.addBox(float3(-0.5f, -0.5f, 0.25f), float3(0.f, 0.5f, 0.5f), 0.5f);
  mesh.addBox(float3(-0.5f, -0.5f, -0.5f), float3(0.5f, 0.5f, -0.25f), 0.5f);
  const Image image = renderMesh(d, mesh);
  assert(near(at(image, -0.25f, 0.f), through(0.5f), 0.01f));
  assert(near(at(image, 0.25f, 0.2f), through(0.25f), 0.01f));
  assert(near(at(image, 0.7f, 0.f), kBlack));
  // The depth is where the ray first meets the mesh.
  assert(near(image.depthAt(16, 32), 0.5f, 0.01f) && near(image.depthAt(44, 32), 1.25f, 0.01f));
  printf(" PASSED\n");
}

// What a ray shows that crosses the box of testRamp from the front, by a fine sum.
float4 rampReference(const Transfer& transfer, bool rising)
{
  float3 color(0.f);
  float alpha = 0.f;
  const int steps = 200000;
  for (int i = 0; i < steps; i++)
  {
    const float depth = (float(i) + 0.5f) / float(steps);
    const float s = rising ? depth : 1.f - depth;
    const float opacity =
      transfer.opacities[0] + (transfer.opacities[1] - transfer.opacities[0]) * s;
    const float a = 1.f - std::pow(1.f - opacity, 1.f / (float(steps) * transfer.unitDistance));
    color +=
      (1.f - alpha) * a * (transfer.colors[0] + (transfer.colors[1] - transfer.colors[0]) * s);
    alpha += (1.f - alpha) * a;
  }
  return float4(color.x, color.y, color.z, 1.f);
}

// One cell whose value changes along the ray. The result does not depend on a step size, so it
// matches the integral closely.
void testRamp(Device& d)
{
  printf("  test_ramp...");
  Transfer transfer;
  transfer.colors = { kBlue, kRed };
  transfer.opacities = { 0.f, 0.9f };
  transfer.unitDistance = 0.5f;
  for (bool rising : { true, false })
  {
    Mesh mesh;
    mesh.addBox(float3(-0.5f), float3(0.5f), 0.f);
    for (const float3& p : mesh.positions)
      mesh.vertexData.push_back(rising ? 0.5f - p.z : p.z + 0.5f);
    const Image image = renderMesh(d, mesh, transfer);
    const float4 expected = rampReference(transfer, rising);
    assert(near(at(image, 0.f, 0.f), expected, 0.01f));
    assert(near(at(image, -0.3f, 0.4f), expected, 0.01f));
  }
  printf(" PASSED\n");
}

// A camera inside the mesh sees what lies between it and the far side.
void testInside(Device& d)
{
  printf("  test_inside...");
  Mesh mesh = grid(4, 0.5f, true);
  mesh.cellData.assign(mesh.types.size(), 0.5f);
  const float fovy = 1.0471976f;
  anari::Camera camera = anari::newObject<anari::Camera>(d, "perspective");
  anari::setParameter(d, camera, "position", float3(0.05f, 0.05f, 0.f));
  anari::setParameter(d, camera, "direction", float3(0.f, 0.f, -1.f));
  anari::setParameter(d, camera, "up", float3(0.f, 1.f, 0.f));
  anari::setParameter(d, camera, "fovy", fovy);
  anari::setParameter(d, camera, "aspect", 1.f);
  anari::commitParameters(d, camera);
  const Image image =
    renderWorld(d, world(d, {}, {}, { volume(d, field(d, mesh), Transfer()) }), camera);
  for (uint32_t x : { 8u, 32u, 56u })
  {
    const float slope = ((float(x) + 0.5f) / 32.f - 1.f) * std::tan(0.5f * fovy);
    const float sideways = (0.5f / 32.f) * std::tan(0.5f * fovy);
    const float length = 0.5f * std::sqrt(1.f + slope * slope + sideways * sideways);
    assert(near(image.at(x, 32), through(length), 0.01f));
  }

  // The same for a camera whose rays start on a plane inside the mesh.
  Mesh box;
  box.addBox(float3(-0.5f, -0.5f, 0.5f), float3(0.5f, 0.5f, 1.5f), 0.5f);
  const Image inside = renderMesh(d, box);
  assert(near(at(inside, 0.1f, 0.2f), through(0.5f), 0.01f));
  printf(" PASSED\n");
}

// A surface inside the mesh hides what is behind it.
void testSurfaceInside(Device& d)
{
  printf("  test_surface_inside...");
  Mesh mesh = grid(3, 0.5f, true);
  mesh.cellData.assign(mesh.types.size(), 0.5f);
  const Image image = renderWorld(d,
    world(d, { surface(d, rectangle(d, -0.5f, -0.5f, 0.f, 0.5f, 0.f), matte(d, float3(1.f))) }, {},
      { volume(d, field(d, mesh), Transfer()) }),
    nullptr, 1.f);
  const float a = through(0.5f).x;
  assert(near(at(image, -0.25f, 0.1f), float4(1.f, 1.f - a, 1.f - a, 1.f), 0.01f));
  assert(near(at(image, 0.25f, 0.1f), through(1.f), 0.01f));
  printf(" PASSED\n");
}

float3 turned(float3 p)
{
  const float c = std::sqrt(0.5f);
  return float3(c * (p.x + p.z), p.y, c * (p.z - p.x));
}

// A cube of cells turned an eighth of a turn, so that no face lines up with the pixels. The
// length of a ray through it is known, and the cells give the same picture whether they share
// their vertices or not.
void testTurnedGrid(Device& d)
{
  printf("  test_turned_grid...");
  const float half = 0.3f;
  Image images[2];
  for (bool shared : { true, false })
  {
    Mesh mesh = grid(5, half, shared);
    for (float3& p : mesh.positions)
      p = turned(p);
    mesh.cellData.assign(mesh.types.size(), 0.5f);
    images[shared ? 0 : 1] = renderMesh(d, mesh);
    for (float x : { 0.f, 0.2f, -0.3f })
    {
      const float center = (std::floor((x + 1.f) * 32.f) + 0.5f) / 32.f - 1.f;
      const float length = 2.f * (half * std::sqrt(2.f) - std::abs(center));
      assert(near(at(images[shared ? 0 : 1], x, 0.1f), through(length), 0.01f));
    }
    assert(near(at(images[shared ? 0 : 1], 0.5f, 0.f), kBlack));
  }

  // A value that changes across the cells, looked up in a transfer function with a sharp edge.
  Transfer transfer;
  transfer.colors = { kBlue, kRed };
  transfer.opacities = { 0.f, 0.f, 0.8f, 0.2f };
  transfer.unitDistance = 0.2f;
  for (bool shared : { true, false })
  {
    Mesh mesh = grid(5, half, shared);
    for (float3& p : mesh.positions)
    {
      mesh.vertexData.push_back(0.5f + p.x + 0.5f * p.y - 0.7f * p.z);
      p = turned(p);
    }
    images[shared ? 0 : 1] = renderMesh(d, mesh, transfer);
  }
  float difference = 0.f, brightest = 0.f;
  for (size_t i = 0; i < images[0].color.size(); i++)
  {
    const float4 delta = images[0].color[i] - images[1].color[i];
    difference = std::max({ difference, std::abs(delta.x), std::abs(delta.y), std::abs(delta.z) });
    brightest = std::max(brightest, images[0].color[i].x);
  }
  assert(brightest > 0.3f && difference < 0.01f);
  printf(" PASSED\n");
}

// An instance moves and scales the mesh. The opacity follows distances in the world.
void testInstance(Device& d)
{
  printf("  test_instance...");
  Mesh mesh = grid(2, 0.5f, true);
  mesh.cellData.assign(mesh.types.size(), 0.5f);
  anari::Volume v = volume(d, field(d, mesh), Transfer());
  anari::Group group = anari::newObject<anari::Group>(d);
  anari::setParameterArray1D(d, group, "volume", &v, 1);
  anari::commitParameters(d, group);
  anari::release(d, v);
  anari::Instance instance = anari::newObject<anari::Instance>(d, "transform");
  mat4 transform = linalg::identity;
  transform[0][0] = transform[1][1] = transform[2][2] = 0.5f;
  transform[3] = float4(0.4f, 0.f, 0.f, 1.f);
  anari::setParameter(d, instance, "transform", transform);
  anari::setAndReleaseParameter(d, instance, "group", group);
  anari::commitParameters(d, instance);
  anari::World w = anari::newObject<anari::World>(d);
  anari::setParameterArray1D(d, w, "instance", &instance, 1);
  anari::commitParameters(d, w);
  anari::release(d, instance);
  const Image image = renderWorld(d, w);
  assert(near(at(image, 0.4f, 0.f), through(0.5f), 0.01f));
  assert(near(at(image, 0.6f, 0.2f), through(0.5f), 0.01f));
  assert(near(at(image, 0.1f, 0.f), kBlack) && near(at(image, 0.7f, 0.f), kBlack));
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Unstructured Volume Tests ===\n");
  Device d;
  testThinCell(d);
  testGap(d);
  testRamp(d);
  testInside(d);
  testSurfaceInside(d);
  testTurnedGrid(d);
  testInstance(d);
  printf("All unstructured volume tests passed.\n");
  return 0;
}

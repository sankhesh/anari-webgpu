// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "spatial_field/TetMesh.h"

#include <cmath>
#include <cstdio>
#include <cstdlib>

using namespace anari_webgpu;

namespace
{

void check(bool ok, const char* what)
{
  if (!ok)
  {
    fprintf(stderr, "\n  FAILED: %s\n", what);
    exit(1);
  }
}

// The same numbers on every run and every platform.
struct Random
{
  uint32_t state;
  // Between -1 and 1.
  float next()
  {
    state = state * 1664525u + 1013904223u;
    return float(state >> 8) / float(1u << 23) - 1.f;
  }
};

struct Cells
{
  std::vector<float3> positions;
  std::vector<uint8_t> types;
  std::vector<std::vector<uint32_t>> corners;
};

// n hexahedra along each axis of [-0.5, 0.5]. With shared, neighbors use the same vertices.
// jitter moves the vertices inside the box by that fraction of a cell.
Cells grid(uint32_t n, bool shared, float jitter = 0.f)
{
  Random random{ 7u };
  std::vector<float3> points;
  for (uint32_t z = 0; z <= n; z++)
  {
    for (uint32_t y = 0; y <= n; y++)
    {
      for (uint32_t x = 0; x <= n; x++)
      {
        float3 p{ float(x), float(y), float(z) };
        if (x > 0 && x < n && y > 0 && y < n && z > 0 && z < n)
          p += jitter * float3(random.next(), random.next(), random.next());
        points.push_back(p / float(n) - 0.5f);
      }
    }
  }
  auto at = [n](uint32_t x, uint32_t y, uint32_t z) { return (z * (n + 1) + y) * (n + 1) + x; };

  Cells cells;
  if (shared)
    cells.positions = points;
  for (uint32_t z = 0; z < n; z++)
  {
    for (uint32_t y = 0; y < n; y++)
    {
      for (uint32_t x = 0; x < n; x++)
      {
        std::vector<uint32_t> c = { at(x, y, z), at(x + 1, y, z), at(x + 1, y + 1, z),
          at(x, y + 1, z), at(x, y, z + 1), at(x + 1, y, z + 1), at(x + 1, y + 1, z + 1),
          at(x, y + 1, z + 1) };
        if (!shared)
        {
          for (uint32_t& i : c)
          {
            cells.positions.push_back(points[i]);
            i = uint32_t(cells.positions.size() - 1);
          }
        }
        cells.types.push_back(12);
        cells.corners.push_back(c);
      }
    }
  }
  return cells;
}

float valueAt(float3 p)
{
  return p.x + 2.f * p.y + 3.f * p.z;
}

// weld ranks vertices at the same position the same, as the unstructured field does.
TetMesh build(const Cells& cells, bool weld)
{
  const uint32_t count = uint32_t(cells.positions.size());
  std::vector<uint32_t> order(count);
  for (uint32_t v = 0; v < count; v++)
  {
    order[v] = v;
    for (uint32_t u = 0; weld && u < v; u++)
    {
      if (cells.positions[u] == cells.positions[v])
      {
        order[v] = u;
        break;
      }
    }
  }
  std::vector<float> values;
  for (const float3& p : cells.positions)
    values.push_back(valueAt(p));
  std::vector<TetMesh::Corners> tets;
  for (size_t c = 0; c < cells.types.size(); c++)
    TetMesh::split(
      cells.types[c], cells.corners[c].data(), order.data(), tets, cells.positions.data());
  TetMesh mesh;
  mesh.build(cells.positions.data(), count, values.data(), tets, {}, order.data());
  return mesh;
}

void testConnectivity()
{
  printf("  test_connectivity...");
  // Six tetrahedra to a hexahedron, and two triangles to each square of the outside.
  TetMesh mesh = build(grid(4, true), false);
  check(mesh.tetCount == 6 * 64 && mesh.triangleCount == 12 * 16, "shared grid");
  mesh = build(grid(4, false), true);
  check(mesh.tetCount == 6 * 64 && mesh.triangleCount == 12 * 16, "welded grid");
  // Without welding every hexahedron stands alone.
  mesh = build(grid(4, false), false);
  check(mesh.tetCount == 6 * 64 && mesh.triangleCount == 12 * 64, "separate cells");
  mesh = build(grid(5, true, 0.3f), false);
  check(mesh.tetCount == 6 * 125 && mesh.triangleCount == 12 * 25, "jittered grid");

  // Two wedges that make a cube, a pyramid on one of its sides and a tetrahedron on one side of
  // that.
  Cells cells;
  cells.positions = { { 0, 0, 0 }, { 1, 0, 0 }, { 1, 1, 0 }, { 0, 1, 0 }, { 0, 0, 1 }, { 1, 0, 1 },
    { 1, 1, 1 }, { 0, 1, 1 }, { 2, 0.5f, 0.5f }, { 1.5f, 0.5f, -1 } };
  cells.types = { 13, 13, 14, 10 };
  cells.corners = { { 0, 1, 2, 4, 5, 6 }, { 0, 2, 3, 4, 6, 7 }, { 1, 2, 6, 5, 8 }, { 1, 2, 8, 9 } };
  for (int rotation = 0; rotation < 4; rotation++)
  {
    // Renumbering the vertices changes which diagonals the cells are cut along.
    Cells renumbered = cells;
    const uint32_t count = 10;
    for (uint32_t v = 0; v < count; v++)
      renumbered.positions[(v * 3 + rotation) % count] = cells.positions[v];
    for (auto& c : renumbered.corners)
      for (uint32_t& i : c)
        i = (i * 3 + rotation) % count;
    mesh = build(renumbered, false);
    // The cube shows five squares, the pyramid three triangles and the tetrahedron three.
    check(mesh.tetCount == 3 + 3 + 2 + 1 && mesh.triangleCount == 10 + 3 + 3, "mixed cells");
  }
  printf(" PASSED\n");
}

struct Walk
{
  float length{ 0.f };
  float error{ 0.f };
  float gap{ 0.f };
  float entry{ 0.f };
  bool met{ false };
};

Walk walk(const TetMesh& mesh, float3 origin, float3 direction, float tLimit = 1e30f)
{
  Walk w;
  float last = -1.f;
  const float epsilon = 1e-5f * (linalg::length(mesh.upper - mesh.lower) + linalg::length(origin));
  w.met = mesh.march(origin, direction, tLimit, epsilon, w.entry,
    [&](float t0, float t1, float v0, float v1)
    {
      w.length += t1 - t0;
      w.error = std::max({ w.error, std::abs(v0 - valueAt(origin + t0 * direction)),
        std::abs(v1 - valueAt(origin + t1 * direction)) });
      if (last >= 0.f)
        w.gap = std::max(w.gap, std::abs(t0 - last));
      last = t1;
      return true;
    });
  return w;
}

// How much of the ray lies in [-0.5, 0.5] on every axis.
float chord(float3 origin, float3 direction)
{
  float tNear = 0.f, tFar = 1e30f;
  for (int a = 0; a < 3; a++)
  {
    const float t0 = (-0.5f - origin[a]) / direction[a], t1 = (0.5f - origin[a]) / direction[a];
    tNear = std::max(tNear, std::min(t0, t1));
    tFar = std::min(tFar, std::max(t0, t1));
  }
  return std::max(tFar - tNear, 0.f);
}

void testWalk()
{
  printf("  test_walk...");
  Random random{ 11u };
  for (bool weld : { true, false })
  {
    // With weld the ray steps from a cell to its neighbor. Without, it looks for the next cell
    // each time it leaves one, and those cells keep flat faces so that they still fit together.
    const TetMesh mesh = build(grid(6, weld, weld ? 0.2f : 0.f), false);
    for (int i = 0; i < 4000; i++)
    {
      // Half of the rays start inside the mesh.
      const float reach = i % 2 ? 0.45f : 2.f;
      const float3 origin = reach * float3(random.next(), random.next(), random.next());
      const float3 target = 0.45f * float3(random.next(), random.next(), random.next());
      if (linalg::length(target - origin) < 0.05f)
        continue;
      const float3 direction = linalg::normalize(target - origin);
      const Walk w = walk(mesh, origin, direction);
      check(w.met, "the ray meets the mesh");
      check(std::abs(w.length - chord(origin, direction)) < 2e-4f, "length inside the mesh");
      check(w.error < 1e-3f, "value along the ray");
      check(w.gap < 1e-4f, "no gap between cells");
    }
  }

  // A surface in front of the far side cuts the walk short.
  const TetMesh mesh = build(grid(4, true), false);
  Walk w = walk(mesh, float3(0.1f, 0.2f, 2.f), float3(0.f, 0.f, -1.f), 2.25f);
  check(std::abs(w.length - 0.75f) < 1e-5f && std::abs(w.entry - 1.5f) < 1e-5f, "depth limit");
  // A ray that passes beside the mesh meets nothing.
  w = walk(mesh, float3(0.7f, 0.f, 2.f), float3(0.f, 0.f, -1.f));
  check(!w.met && w.length == 0.f, "miss");
  printf(" PASSED\n");
}

// Two boxes with a gap between them that the ray crosses.
void testGap()
{
  printf("  test_gap...");
  Cells cells = grid(2, true);
  const uint32_t count = uint32_t(cells.positions.size());
  const size_t numCells = cells.types.size();
  for (uint32_t v = 0; v < count; v++)
    cells.positions.push_back(cells.positions[v] + float3(0.f, 0.f, 3.f));
  for (size_t c = 0; c < numCells; c++)
  {
    std::vector<uint32_t> corners = cells.corners[c];
    for (uint32_t& i : corners)
      i += count;
    cells.types.push_back(12);
    cells.corners.push_back(corners);
  }
  const TetMesh mesh = build(cells, false);
  float length = 0.f, entry = 0.f;
  int pieces = 0;
  float last = 0.f;
  mesh.march(float3(0.1f, 0.15f, 5.f), float3(0.f, 0.f, -1.f), 1e30f, 1e-4f, entry,
    [&](float t0, float t1, float, float)
    {
      if (t0 - last > 0.5f)
        pieces++;
      last = t1;
      length += t1 - t0;
      return true;
    });
  check(std::abs(length - 2.f) < 1e-4f && pieces == 2 && std::abs(entry - 1.5f) < 1e-5f, "gap");
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Tetrahedral Mesh Tests ===\n");
  testConnectivity();
  testWalk();
  testGap();
  printf("All tetrahedral mesh tests passed.\n");
  return 0;
}

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "WebGPUMath.h"

#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <limits>
#include <vector>

namespace anari_webgpu
{

// A mesh of tetrahedra that a ray walks from cell to cell. Each tetrahedron knows the one behind
// each of its faces, and a bounding volume hierarchy over the faces that have none finds where a
// ray enters the mesh. shaders/unstructured.slang reads the same three arrays.
struct TetMesh
{
  static constexpr uint32_t kNone = ~0u;
  static constexpr uint32_t kLeafSize = 4;
  static constexpr uint32_t kStackSize = 32;
  static constexpr uint32_t kStallLimit = 4;

  using Corners = std::array<uint32_t, 4>;

  // The position and the value of each vertex. With values per cell, one value for each
  // tetrahedron follows, four to an entry.
  std::vector<float4> vertices;
  // Eight words for each tetrahedron: its corners, then the tetrahedron across the face opposite
  // each corner, or kNone.
  std::vector<uint32_t> tets;
  // Eight words for each node of the hierarchy (lower bound, first child or first triangle, upper
  // bound, triangle count), then four for each boundary triangle (its corners with the normal
  // pointing out of the mesh, then four times its tetrahedron plus the face).
  std::vector<uint32_t> shell;
  uint32_t vertexCount{ 0 };
  uint32_t tetCount{ 0 };
  uint32_t nodeCount{ 0 };
  uint32_t triangleCount{ 0 };
  bool cellValues{ false };
  float3 lower{ 0.f, 0.f, 0.f };
  float3 upper{ 0.f, 0.f, 0.f };

  bool empty() const { return tetCount == 0; }
  // A ray stops after this many tetrahedra and boundary searches.
  uint32_t maxSteps() const
  {
    return uint32_t(std::min<uint64_t>(2ull * tetCount + 64ull, 1ull << 20));
  }
  void clear();

  // Adds the tetrahedra that fill a cell of one of VTK's types to out. order ranks the vertices;
  // two cells that share a quadrilateral split it along the same diagonal because both pick the
  // corner that ranks lowest.
  static void split(uint8_t type, const uint32_t* corners, const uint32_t* order,
    std::vector<Corners>& out, const float3* positions);

  // corners index positions and vertexValues. values holds one value for each tetrahedron when
  // the data is per cell. Faces match when the order of their corners matches.
  void build(const float3* positions, uint32_t numVertices, const float* vertexValues,
    const std::vector<Corners>& corners, const std::vector<float>& values, const uint32_t* order);

  // Calls segment(t0, t1, value0, value1) for each stretch of the ray inside a tetrahedron, front
  // to back, until it returns false. Returns whether the ray met the mesh, and where.
  template <typename F>
  bool march(
    float3 origin, float3 direction, float tLimit, float epsilon, float& tEntry, F&& segment) const;

private:
  struct Hit
  {
    float t{ std::numeric_limits<float>::max() };
    uint32_t tet{ kNone };
    uint32_t face{ 0 };
    bool front{ false };
  };

  struct Crossing
  {
    float tIn{ 0.f }, tOut{ 0.f };
    uint32_t faceIn{ 4 }, faceOut{ 4 };
    float base{ 0.f }, slope{ 0.f };
  };

  float3 position(uint32_t vertex) const { return vertices[vertex].xyz(); }
  uint32_t corner(uint32_t tet, uint32_t k) const { return tets[size_t(tet) * 8 + k]; }
  uint32_t neighbor(uint32_t tet, uint32_t face) const { return tets[size_t(tet) * 8 + 4 + face]; }
  float word(size_t i) const
  {
    float f;
    std::memcpy(&f, &shell[i], sizeof(f));
    return f;
  }

  // Where the ray leaves and enters a tetrahedron, looking at every face but skip.
  Crossing cross(uint32_t tet, float3 origin, float3 direction, uint32_t skip) const;
  uint32_t faceToward(uint32_t tet, uint32_t other) const
  {
    uint32_t face = 4u;
    for (uint32_t k = 0; k < 4; k++)
      if (neighbor(tet, k) == other)
        face = k;
    return face;
  }
  // The nearest boundary face the ray meets from tMin on that is not a face of skipTet. Of two
  // faces within tie of each other, one that the ray leaves the mesh through is the nearer.
  Hit trace(
    float3 origin, float3 direction, float tMin, float tMax, float tie, uint32_t skipTet) const;
};

template <typename F>
bool TetMesh::march(
  float3 origin, float3 direction, float tLimit, float epsilon, float& tEntry, F&& segment) const
{
  if (empty())
    return false;

  const uint32_t maxSteps = this->maxSteps();
  uint32_t tet = kNone, faceIn = 4u, lastTet = kNone, stall = 0;
  float t = 0.f, tShell = std::numeric_limits<float>::lowest();
  bool entered = false;
  for (uint32_t step = 0; step < maxSteps; step++)
  {
    if (tet == kNone)
    {
      // Outside every tetrahedron the ray knows of. The nearest boundary face ahead tells where
      // it is: in front of the mesh if the face looks at the ray, and inside it otherwise.
      const float tMin = stall > kStallLimit ? t + epsilon : std::max(t - epsilon, 0.f);
      const Hit hit = trace(origin, direction, tMin, tLimit, epsilon, lastTet);
      if (hit.tet == kNone)
        break;
      stall = hit.t <= tShell + epsilon ? stall + 1 : 0;
      tShell = hit.t;
      tet = hit.tet;
      faceIn = hit.face;
      if (hit.front)
        t = std::max(t, hit.t);
      else
      {
        // Walk back to the tetrahedron that holds the point the ray has reached.
        uint32_t faceOut = hit.face;
        for (; step < maxSteps; step++)
        {
          const Crossing c = cross(tet, origin, direction, faceOut);
          faceIn = 4u;
          if (c.faceIn == 4u || c.tIn <= t)
            break;
          const uint32_t next = neighbor(tet, c.faceIn);
          if (next == kNone)
          {
            faceIn = c.faceIn;
            t = c.tIn;
            break;
          }
          faceOut = faceToward(next, tet);
          tet = next;
        }
      }
      if (!entered)
        tEntry = t;
      entered = true;
      continue;
    }

    const Crossing c = cross(tet, origin, direction, faceIn);
    const float tOut = c.faceOut == 4u ? t : std::max(c.tOut, t);
    const float tEnd = std::min(tOut, tLimit);
    if (tEnd > t && !segment(t, tEnd, c.base + c.slope * t, c.base + c.slope * tEnd))
      break;
    if (tOut >= tLimit)
      break;
    const uint32_t next = c.faceOut == 4u ? kNone : neighbor(tet, c.faceOut);
    t = tOut;
    if (next == kNone)
    {
      lastTet = tet;
      tet = kNone;
      continue;
    }
    faceIn = faceToward(next, tet);
    tet = next;
  }
  return entered;
}

} // namespace anari_webgpu

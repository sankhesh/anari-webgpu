// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TetMesh.h"

#include <algorithm>
#include <cmath>

namespace anari_webgpu
{

namespace
{

// VTK's cell type numbers, which ANARI uses.
constexpr uint8_t kTetrahedron = 10, kHexahedron = 12, kWedge = 13, kPyramid = 14;

struct Face
{
  int count;
  int corner[4];
};

const std::vector<Face>& facesOf(uint8_t type)
{
  static const std::vector<Face> hexahedron = { { 4, { 0, 1, 5, 4 } }, { 4, { 1, 2, 6, 5 } },
    { 4, { 2, 3, 7, 6 } }, { 4, { 3, 0, 4, 7 } }, { 4, { 0, 3, 2, 1 } }, { 4, { 4, 5, 6, 7 } } };
  static const std::vector<Face> wedge = { { 3, { 0, 1, 2, 0 } }, { 3, { 3, 5, 4, 0 } },
    { 4, { 0, 3, 4, 1 } }, { 4, { 1, 4, 5, 2 } }, { 4, { 2, 5, 3, 0 } } };
  static const std::vector<Face> pyramid = { { 4, { 0, 3, 2, 1 } }, { 3, { 0, 1, 4, 0 } },
    { 3, { 1, 2, 4, 0 } }, { 3, { 2, 3, 4, 0 } }, { 3, { 3, 0, 4, 0 } } };
  static const std::vector<Face> none;
  switch (type)
  {
    case kHexahedron:
      return hexahedron;
    case kWedge:
      return wedge;
    case kPyramid:
      return pyramid;
    default:
      return none;
  }
}

float volumeOf(const float3* positions, const TetMesh::Corners& c)
{
  const float3 p = positions[c[0]];
  return linalg::dot(positions[c[1]] - p, linalg::cross(positions[c[2]] - p, positions[c[3]] - p));
}

// Adds a tetrahedron with its corners ordered so that its volume is positive, unless it is flat.
void add(std::vector<TetMesh::Corners>& out, TetMesh::Corners c, const float3* positions)
{
  float3 lo = positions[c[0]], hi = lo;
  for (int k = 1; k < 4; k++)
  {
    lo = linalg::min(lo, positions[c[k]]);
    hi = linalg::max(hi, positions[c[k]]);
  }
  const float size = linalg::length(hi - lo);
  const float volume = volumeOf(positions, c);
  if (!(std::abs(volume) > 1e-10f * size * size * size))
    return;
  if (volume < 0.f)
    std::swap(c[2], c[3]);
  out.push_back(c);
}

struct FaceKey
{
  uint32_t a, b, c;
  uint32_t id;
  bool operator<(const FaceKey& o) const
  {
    return a != o.a ? a < o.a : b != o.b ? b < o.b : c != o.c ? c < o.c : id < o.id;
  }
  bool sameFace(const FaceKey& o) const { return a == o.a && b == o.b && c == o.c; }
};

// The corners of the face opposite each corner of a tetrahedron of positive volume, with the
// normal pointing out.
constexpr int kFaceCorners[4][3] = { { 1, 2, 3 }, { 0, 3, 2 }, { 0, 1, 3 }, { 0, 2, 1 } };

struct Triangle
{
  uint32_t corner[3];
  uint32_t id;
  float3 lower, upper, center;
};

struct Node
{
  float3 lower;
  uint32_t first;
  float3 upper;
  uint32_t count;
};

void buildNode(std::vector<Node>& nodes, std::vector<Triangle>& triangles, uint32_t node,
  uint32_t first, uint32_t count, float pad)
{
  float3 lower(std::numeric_limits<float>::max()), upper(std::numeric_limits<float>::lowest());
  float3 centerLower = lower, centerUpper = upper;
  for (uint32_t i = first; i < first + count; i++)
  {
    lower = linalg::min(lower, triangles[i].lower);
    upper = linalg::max(upper, triangles[i].upper);
    centerLower = linalg::min(centerLower, triangles[i].center);
    centerUpper = linalg::max(centerUpper, triangles[i].center);
  }
  nodes[node].lower = lower - pad;
  nodes[node].upper = upper + pad;
  if (count <= TetMesh::kLeafSize)
  {
    nodes[node].first = first;
    nodes[node].count = count;
    return;
  }

  const float3 extent = centerUpper - centerLower;
  const int axis = extent.x >= extent.y && extent.x >= extent.z ? 0 : extent.y >= extent.z ? 1 : 2;
  const uint32_t half = count / 2;
  std::nth_element(triangles.begin() + first, triangles.begin() + first + half,
    triangles.begin() + first + count,
    [axis](const Triangle& a, const Triangle& b) { return a.center[axis] < b.center[axis]; });

  const uint32_t left = uint32_t(nodes.size());
  nodes.resize(nodes.size() + 2);
  nodes[node].first = left;
  nodes[node].count = 0;
  buildNode(nodes, triangles, left, first, half, pad);
  buildNode(nodes, triangles, left + 1, first + half, count - half, pad);
}

// Spreads the low ten bits of x so that two zero bits follow each.
uint32_t spread(uint32_t x)
{
  x = (x | (x << 16)) & 0x030000ffu;
  x = (x | (x << 8)) & 0x0300f00fu;
  x = (x | (x << 4)) & 0x030c30c3u;
  x = (x | (x << 2)) & 0x09249249u;
  return x;
}

uint32_t bits(float f)
{
  uint32_t u;
  std::memcpy(&u, &f, sizeof(u));
  return u;
}

}

void TetMesh::clear()
{
  vertices.clear();
  tets.clear();
  shell.clear();
  vertexCount = tetCount = nodeCount = triangleCount = 0;
  cellValues = false;
}

// A cell is a cone of tetrahedra from its lowest corner to the faces that do not touch it. Each
// of those that is a quadrilateral is cut along the diagonal from its own lowest corner.
void TetMesh::split(uint8_t type, const uint32_t* corners, const uint32_t* order,
  std::vector<Corners>& out, const float3* positions)
{
  if (type == kTetrahedron)
  {
    add(out, { corners[0], corners[1], corners[2], corners[3] }, positions);
    return;
  }

  const std::vector<Face>& faces = facesOf(type);
  int count = 0;
  for (const Face& face : faces)
    for (int k = 0; k < face.count; k++)
      count = std::max(count, face.corner[k] + 1);
  int apex = 0;
  for (int k = 1; k < count; k++)
    if (order[corners[k]] < order[corners[apex]])
      apex = k;

  for (const Face& face : faces)
  {
    bool touches = false;
    int lowest = 0;
    for (int k = 0; k < face.count; k++)
    {
      touches = touches || face.corner[k] == apex;
      if (order[corners[face.corner[k]]] < order[corners[face.corner[lowest]]])
        lowest = k;
    }
    if (touches)
      continue;
    for (int k = 1; k + 1 < face.count; k++)
      add(out,
        { corners[apex], corners[face.corner[lowest]],
          corners[face.corner[(lowest + k) % face.count]],
          corners[face.corner[(lowest + k + 1) % face.count]] },
        positions);
  }
}

void TetMesh::build(const float3* positions, uint32_t numVertices, const float* vertexValues,
  const std::vector<Corners>& corners, const std::vector<float>& values, const uint32_t* order)
{
  clear();
  if (corners.empty() || corners.size() >= (1u << 30))
    return;

  vertexCount = numVertices;
  tetCount = uint32_t(corners.size());
  cellValues = !vertexValues;

  lower = float3(std::numeric_limits<float>::max());
  upper = float3(std::numeric_limits<float>::lowest());
  for (const Corners& c : corners)
  {
    for (uint32_t k = 0; k < 4; k++)
    {
      lower = linalg::min(lower, positions[c[k]]);
      upper = linalg::max(upper, positions[c[k]]);
    }
  }

  // Tetrahedra that are close in space are close in memory, which is what a ray that walks from
  // one to the next wants. They are stored along a Morton curve through their centers.
  std::vector<uint32_t> sequence(tetCount);
  {
    const float3 scale = 1023.f / linalg::max(upper - lower, float3(1e-30f));
    std::vector<uint32_t> code(tetCount);
    for (uint32_t t = 0; t < tetCount; t++)
    {
      const Corners& c = corners[t];
      const float3 center =
        0.25f * (positions[c[0]] + positions[c[1]] + positions[c[2]] + positions[c[3]]);
      const float3 cell = linalg::clamp((center - lower) * scale, float3(0.f), float3(1023.f));
      code[t] =
        spread(uint32_t(cell.x)) | spread(uint32_t(cell.y)) << 1 | spread(uint32_t(cell.z)) << 2;
      sequence[t] = t;
    }
    std::sort(sequence.begin(), sequence.end(),
      [&](uint32_t a, uint32_t b) { return code[a] != code[b] ? code[a] < code[b] : a < b; });
  }

  vertices.resize(size_t(numVertices) + (cellValues ? (size_t(tetCount) + 3) / 4 : 0));
  for (uint32_t v = 0; v < numVertices; v++)
    vertices[v] = float4(positions[v], vertexValues ? vertexValues[v] : 0.f);
  if (cellValues)
    for (uint32_t t = 0; t < tetCount; t++)
      vertices[size_t(numVertices) + t / 4][t % 4] =
        sequence[t] < values.size() ? values[sequence[t]] : 0.f;

  tets.assign(size_t(tetCount) * 8, kNone);
  std::vector<FaceKey> faces(size_t(tetCount) * 4);
  for (uint32_t t = 0; t < tetCount; t++)
  {
    const Corners& c = corners[sequence[t]];
    for (uint32_t k = 0; k < 4; k++)
    {
      tets[size_t(t) * 8 + k] = c[k];
      uint32_t key[3];
      for (int j = 0; j < 3; j++)
        key[j] = order[c[kFaceCorners[k][j]]];
      std::sort(key, key + 3);
      faces[size_t(t) * 4 + k] = { key[0], key[1], key[2], t * 4 + k };
    }
  }

  // Two tetrahedra meet where exactly two faces have the same corners.
  std::sort(faces.begin(), faces.end());
  for (size_t i = 0; i < faces.size();)
  {
    size_t end = i + 1;
    while (end < faces.size() && faces[end].sameFace(faces[i]))
      end++;
    if (end - i == 2)
    {
      const uint32_t a = faces[i].id, b = faces[i + 1].id;
      tets[size_t(a / 4) * 8 + 4 + a % 4] = b / 4;
      tets[size_t(b / 4) * 8 + 4 + b % 4] = a / 4;
    }
    i = end;
  }
  faces = std::vector<FaceKey>();

  std::vector<Triangle> triangles;
  for (uint32_t t = 0; t < tetCount; t++)
  {
    for (uint32_t k = 0; k < 4; k++)
    {
      if (neighbor(t, k) != kNone)
        continue;
      Triangle triangle;
      triangle.id = t * 4 + k;
      triangle.lower = float3(std::numeric_limits<float>::max());
      triangle.upper = float3(std::numeric_limits<float>::lowest());
      for (int j = 0; j < 3; j++)
      {
        triangle.corner[j] = corner(t, uint32_t(kFaceCorners[k][j]));
        triangle.lower = linalg::min(triangle.lower, positions[triangle.corner[j]]);
        triangle.upper = linalg::max(triangle.upper, positions[triangle.corner[j]]);
      }
      triangle.center = 0.5f * (triangle.lower + triangle.upper);
      triangles.push_back(triangle);
    }
  }

  std::vector<Node> nodes(1);
  buildNode(
    nodes, triangles, 0, 0, uint32_t(triangles.size()), 1e-6f * linalg::length(upper - lower));
  nodeCount = uint32_t(nodes.size());
  triangleCount = uint32_t(triangles.size());
  shell.resize(size_t(nodeCount) * 8 + size_t(triangleCount) * 4);
  for (uint32_t n = 0; n < nodeCount; n++)
  {
    uint32_t* w = &shell[size_t(n) * 8];
    for (int a = 0; a < 3; a++)
    {
      w[a] = bits(nodes[n].lower[a]);
      w[4 + a] = bits(nodes[n].upper[a]);
    }
    w[3] = nodes[n].first;
    w[7] = nodes[n].count;
  }
  for (uint32_t i = 0; i < triangleCount; i++)
  {
    uint32_t* w = &shell[size_t(nodeCount) * 8 + size_t(i) * 4];
    for (int j = 0; j < 3; j++)
      w[j] = triangles[i].corner[j];
    w[3] = triangles[i].id;
  }
}

TetMesh::Crossing TetMesh::cross(uint32_t tet, float3 origin, float3 direction, uint32_t skip) const
{
  const float4 v[4] = { vertices[corner(tet, 0)], vertices[corner(tet, 1)],
    vertices[corner(tet, 2)], vertices[corner(tet, 3)] };
  const float3 p = v[0].xyz();
  const float3 a = v[1].xyz() - p, b = v[2].xyz() - p, c = v[3].xyz() - p;
  float3 g[4];
  g[1] = linalg::cross(b, c);
  g[2] = linalg::cross(c, a);
  g[3] = linalg::cross(a, b);
  g[0] = -(g[1] + g[2] + g[3]);
  const float volume = linalg::dot(a, g[1]);

  Crossing r;
  r.tIn = std::numeric_limits<float>::lowest();
  r.tOut = std::numeric_limits<float>::max();
  float base = 0.f, slope = 0.f;
  for (uint32_t k = 0; k < 4; k++)
  {
    const float distance = linalg::dot(g[k], (k == 0 ? v[1].xyz() : p) - origin);
    const float rate = linalg::dot(g[k], direction);
    base -= distance * v[k].w;
    slope += rate * v[k].w;
    if (k == skip || rate == 0.f)
      continue;
    const float t = distance / rate;
    if (rate < 0.f && t < r.tOut)
    {
      r.tOut = t;
      r.faceOut = k;
    }
    if (rate > 0.f && t > r.tIn)
    {
      r.tIn = t;
      r.faceIn = k;
    }
  }
  if (cellValues)
  {
    r.base = vertices[size_t(vertexCount) + tet / 4][tet % 4];
    r.slope = 0.f;
  }
  else
  {
    r.base = base / volume;
    r.slope = slope / volume;
  }
  return r;
}

TetMesh::Hit TetMesh::trace(
  float3 origin, float3 direction, float tMin, float tMax, float tie, uint32_t skipTet) const
{
  Hit best;
  best.t = tMax;
  float3 inverse;
  for (int a = 0; a < 3; a++)
    inverse[a] =
      1.f / (std::abs(direction[a]) > 1e-20f ? direction[a] : std::copysign(1e-20f, direction[a]));

  auto enter = [&](uint32_t node)
  {
    const size_t w = size_t(node) * 8;
    const float3 lo(word(w), word(w + 1), word(w + 2)), hi(word(w + 4), word(w + 5), word(w + 6));
    const float3 t0 = (lo - origin) * inverse, t1 = (hi - origin) * inverse;
    const float3 tn = linalg::min(t0, t1), tf = linalg::max(t0, t1);
    const float tNear = std::max({ tn.x, tn.y, tn.z, tMin });
    const float tFar = std::min({ tf.x, tf.y, tf.z, best.t + tie });
    return tNear <= tFar ? tNear : std::numeric_limits<float>::max();
  };

  uint32_t stack[kStackSize];
  uint32_t top = 0;
  if (enter(0) < std::numeric_limits<float>::max())
    stack[top++] = 0;
  while (top > 0)
  {
    const uint32_t node = stack[--top];
    const uint32_t first = shell[size_t(node) * 8 + 3];
    const uint32_t count = shell[size_t(node) * 8 + 7];
    if (count == 0)
    {
      const float tLeft = enter(first), tRight = enter(first + 1);
      const uint32_t nearChild = tLeft <= tRight ? first : first + 1;
      const uint32_t farChild = tLeft <= tRight ? first + 1 : first;
      if (std::max(tLeft, tRight) < std::numeric_limits<float>::max() && top < kStackSize)
        stack[top++] = farChild;
      if (std::min(tLeft, tRight) < std::numeric_limits<float>::max() && top < kStackSize)
        stack[top++] = nearChild;
      continue;
    }
    for (uint32_t i = first; i < first + count; i++)
    {
      const uint32_t* w = &shell[size_t(nodeCount) * 8 + size_t(i) * 4];
      if (w[3] / 4 == skipTet)
        continue;
      const float3 p = position(w[0]);
      const float3 e1 = position(w[1]) - p, e2 = position(w[2]) - p;
      const float3 h = linalg::cross(direction, e2);
      const float det = linalg::dot(e1, h);
      if (det == 0.f)
        continue;
      const float3 s = origin - p;
      const float u = linalg::dot(s, h) / det;
      const float3 q = linalg::cross(s, e1);
      const float v = linalg::dot(direction, q) / det;
      const float t = linalg::dot(e2, q) / det;
      if (u < -1e-6f || v < -1e-6f || u + v > 1.f + 1e-6f || t < tMin || t >= tMax)
        continue;
      // Where the ray leaves one cell and enters another at the same place, it is still inside
      // the first, so the face it leaves through wins.
      const bool front = det > 0.f;
      const float limit = best.tet == kNone || front == best.front ? best.t
        : front                                                    ? best.t - tie
                                                                   : best.t + tie;
      if (t >= limit)
        continue;
      best.t = t;
      best.tet = w[3] / 4;
      best.face = w[3] % 4;
      best.front = front;
    }
  }
  return best;
}

} // namespace anari_webgpu

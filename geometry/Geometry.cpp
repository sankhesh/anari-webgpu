// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "Geometry.h"

#include "spatial_field/SpatialField.h"
// std
#include <algorithm>
#include <iterator>

namespace anari_webgpu
{

Geometry::Geometry(WebGPUDeviceGlobalState* s)
  : Object(ANARI_GEOMETRY, s)
{
}

Geometry* Geometry::createInstance(std::string_view subtype, WebGPUDeviceGlobalState* s)
{
  if (subtype == "triangle")
    return new TriangleGeometry(s);
  if (subtype == "quad")
    return new QuadGeometry(s);
  if (subtype == "sphere")
    return new RoundGeometry(s, SHAPE_SPHERE);
  if (subtype == "cylinder")
    return new RoundGeometry(s, SHAPE_CYLINDER);
  if (subtype == "cone")
    return new RoundGeometry(s, SHAPE_CONE);
  if (subtype == "curve")
    return new RoundGeometry(s, SHAPE_CURVE);
  if (subtype == "isosurface")
    return new IsosurfaceGeometry(s);
  return (Geometry*)new UnknownObject(ANARI_GEOMETRY, s);
}

uint32_t Geometry::shadedPrimitive(uint32_t index) const
{
  return index;
}

uint32_t Geometry::primitiveId(uint32_t primitive) const
{
  if (!m_primitive_id || primitive >= m_primitive_id->totalSize())
    return primitive;
  if (m_primitive_id->elementType() == ANARI_UINT32)
    return m_primitive_id->beginAs<uint32_t>()[primitive];
  if (m_primitive_id->elementType() == ANARI_UINT64)
    return uint32_t(m_primitive_id->beginAs<uint64_t>()[primitive]);
  return primitive;
}

GeometryBuffers& Geometry::buffers() const
{
  return m_buffers;
}

// TriangleGeometry ///////////////////////////////////////////////////////////

static const char* kAttributeNames[5] = { "color", "attribute0", "attribute1", "attribute2",
  "attribute3" };

static int attributeIndex(const std::string& name)
{
  const auto it = std::find(std::begin(kAttributeNames), std::end(kAttributeNames), name);
  return it == std::end(kAttributeNames) ? -1 : int(it - std::begin(kAttributeNames));
}

TriangleGeometry::TriangleGeometry(WebGPUDeviceGlobalState* s, uint32_t corners)
  : Geometry(s)
  , m_corners(corners)
{
}

void TriangleGeometry::commitParameters()
{
  m_vertex_position = getParamObject<Array1D>("vertex.position");
  m_vertex_normal = getParamObject<Array1D>("vertex.normal");
  for (int i = 0; i < 5; i++)
  {
    const std::string name = kAttributeNames[i];
    m_vertex_attributes[i] = getParamObject<Array1D>("vertex." + name);
    m_primitive_attributes[i] = getParamObject<Array1D>("primitive." + name);
  }
  m_index = getParamObject<Array1D>("primitive.index");
  m_primitive_id = getParamObject<Array1D>("primitive.id");

  if (!m_vertex_position)
  {
    reportMessage(ANARI_SEVERITY_WARNING, "missing 'vertex.position' on %s geometry",
      quads() ? "quad" : "triangle");
  }
}

bool TriangleGeometry::isValid() const
{
  return m_vertex_position;
}

const float* TriangleGeometry::vertexPositions() const
{
  return m_vertex_position ? (const float*)m_vertex_position->data() : nullptr;
}

uint32_t TriangleGeometry::numVertices() const
{
  return m_vertex_position ? (uint32_t)m_vertex_position->totalSize() : 0;
}

static std::vector<float4> readColors(const Array1D* array, size_t count)
{
  std::vector<float4> colors(count, DEFAULT_ATTRIBUTE_VALUE);
  if (array)
  {
    const size_t n = std::min(count, array->size());
    for (size_t i = 0; i < n; i++)
      colors[i] = readAsAttributeValueFlat(array->begin(), array->elementType(), i);
  }
  return colors;
}

std::vector<float4> TriangleGeometry::attribute(const std::string& name, bool& perPrimitive) const
{
  perPrimitive = false;
  const auto it = std::find(std::begin(kAttributeNames), std::end(kAttributeNames), name);
  if (it == std::end(kAttributeNames))
    return readColors(nullptr, numVertices());
  const size_t i = it - std::begin(kAttributeNames);
  if (m_vertex_attributes[i])
    return readColors(m_vertex_attributes[i].ptr, numVertices());
  if (m_primitive_attributes[i])
  {
    perPrimitive = true;
    std::vector<float4> values = readColors(m_primitive_attributes[i].ptr, numPrimitives());
    if (!quads())
      return values;
    std::vector<float4> perTriangle(numTriangles());
    for (uint32_t t = 0; t < perTriangle.size(); t++)
      perTriangle[t] = values[primitiveOf(t)];
    return perTriangle;
  }
  return readColors(nullptr, numVertices());
}

const float* TriangleGeometry::vertexNormals() const
{
  return m_vertex_normal ? (const float*)m_vertex_normal->data() : nullptr;
}

std::vector<uint32_t> TriangleGeometry::triangleIndices() const
{
  const uint32_t n = numPrimitives();
  const uint32_t* index = m_index ? (const uint32_t*)m_index->data() : nullptr;
  std::vector<uint32_t> corners(size_t(n) * m_corners);
  for (size_t i = 0; i < corners.size(); i++)
    corners[i] = index ? index[i] : uint32_t(i);
  if (!quads())
    return corners;

  std::vector<uint32_t> triangles(size_t(n) * 6);
  for (uint32_t q = 0; q < n; q++)
  {
    const uint32_t* c = &corners[q * 4];
    const uint32_t split[6] = { c[0], c[1], c[3], c[2], c[3], c[1] };
    std::copy(split, split + 6, &triangles[q * 6]);
  }
  return triangles;
}

uint32_t TriangleGeometry::numPrimitives() const
{
  if (m_index)
    return (uint32_t)m_index->totalSize();
  return numVertices() / m_corners;
}

uint32_t TriangleGeometry::numTriangles() const
{
  return numPrimitives() * (m_corners - 2);
}

uint32_t TriangleGeometry::primitiveOf(uint32_t triangle) const
{
  return quads() ? triangle / 2 : triangle;
}

bool TriangleGeometry::quads() const
{
  return m_corners == 4;
}

CacheKey TriangleGeometry::shapeKey() const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_vertex_position.ptr);
  key.addData(m_vertex_normal.ptr);
  key.addData(m_index.ptr);
  return key;
}

CacheKey TriangleGeometry::attributeKey(const std::string& name) const
{
  CacheKey key;
  key.addCommit(this);
  const int i = attributeIndex(name);
  if (i >= 0)
  {
    key.addData(m_vertex_attributes[i].ptr);
    key.addData(m_primitive_attributes[i].ptr);
  }
  return key;
}

// IsosurfaceGeometry /////////////////////////////////////////////////////////

IsosurfaceGeometry::IsosurfaceGeometry(WebGPUDeviceGlobalState* s)
  : TriangleGeometry(s)
{
}

void IsosurfaceGeometry::commitParameters()
{
  m_field = getParamObject<Object>("field");
  m_isovalues.clear();
  if (auto* values = getParamObject<Array1D>("isovalue"))
  {
    for (size_t i = 0; i < values->totalSize(); i++)
      m_isovalues.push_back(readAsAttributeValueFlat(values->begin(), values->elementType(), i).x);
  }
  else if (hasParam("isovalue", ANARI_FLOAT32))
  {
    m_isovalues.push_back(getParam<float>("isovalue", 0.f));
  }
  for (int i = 0; i < 5; i++)
    m_isovalue_attributes[i] =
      getParamObject<Array1D>(std::string("primitive.") + kAttributeNames[i]);
  m_primitive_id = getParamObject<Array1D>("primitive.id");

  if (!field())
    reportMessage(ANARI_SEVERITY_WARNING, "missing or unknown 'field' on isosurface geometry");
  if (m_isovalues.empty())
    reportMessage(ANARI_SEVERITY_WARNING, "missing 'isovalue' on isosurface geometry");
}

const StructuredRegularField* IsosurfaceGeometry::field() const
{
  return dynamic_cast<const StructuredRegularField*>(m_field.ptr);
}

bool IsosurfaceGeometry::isValid() const
{
  return field() && field()->isValid() && !m_isovalues.empty();
}

CacheKey IsosurfaceGeometry::shapeKey() const
{
  CacheKey key;
  key.addCommit(this);
  if (field())
    key.add(field()->lastFinalized());
  return key;
}

CacheKey IsosurfaceGeometry::attributeKey(const std::string& name) const
{
  CacheKey key = shapeKey();
  const int i = attributeIndex(name);
  if (i >= 0)
    key.addData(m_isovalue_attributes[i].ptr);
  return key;
}

// Each cell of the field is cut into six tetrahedra around its diagonal, and the surface is
// the part of each tetrahedron where the field, interpolated along its edges, has the value.
void IsosurfaceGeometry::tessellate() const
{
  const CacheKey key = shapeKey();
  if (key == m_meshKey)
    return;
  m_meshKey = key;
  m_positions.clear();
  m_normals.clear();
  m_isovalueOf.clear();
  if (!isValid())
    return;

  const StructuredRegularField& f = *field();
  const uint3 dims = f.dims();
  const std::vector<float>& values = f.values();
  const float3 origin = f.origin(), spacing = f.spacing();
  auto valueAt = [&](uint3 p) { return values[(size_t(p.z) * dims.y + p.y) * dims.x + p.x]; };
  auto gradientAt = [&](uint3 p)
  {
    float3 g(0.f);
    for (int a = 0; a < 3; a++)
    {
      uint3 lower = p, upper = p;
      if (p[a] > 0)
        lower[a]--;
      if (p[a] + 1 < dims[a])
        upper[a]++;
      if (invalidSample(valueAt(lower)))
        lower = p;
      if (invalidSample(valueAt(upper)))
        upper = p;
      if (upper[a] != lower[a])
        g[a] = (valueAt(upper) - valueAt(lower)) / (float(upper[a] - lower[a]) * spacing[a]);
    }
    return g;
  };
  static const int kTetrahedra[6][4] = { { 0, 1, 3, 7 }, { 0, 1, 5, 7 }, { 0, 2, 3, 7 },
    { 0, 2, 6, 7 }, { 0, 4, 5, 7 }, { 0, 4, 6, 7 } };

  struct Corner
  {
    float3 position;
    float3 gradient;
    float value;
  };
  auto emit = [&](
                const Corner& a, const Corner& b, float isovalue, float3& position, float3& normal)
  {
    const float t = (isovalue - a.value) / (b.value - a.value);
    position = linalg::lerp(a.position, b.position, t);
    const float3 gradient = linalg::lerp(a.gradient, b.gradient, t);
    const float length = linalg::length(gradient);
    normal = length > 0.f ? -gradient / length : float3(0.f, 0.f, 1.f);
  };
  auto triangle = [&](const float3 p[3], const float3 n[3], uint32_t index)
  {
    // The front of a triangle is where the field is lower.
    const float3 face = linalg::cross(p[1] - p[0], p[2] - p[0]);
    const bool flip = linalg::dot(face, n[0] + n[1] + n[2]) < 0.f;
    for (int k = 0; k < 3; k++)
    {
      const int v = flip ? 2 - k : k;
      m_positions.insert(m_positions.end(), { p[v].x, p[v].y, p[v].z });
      m_normals.insert(m_normals.end(), { n[v].x, n[v].y, n[v].z });
    }
    m_isovalueOf.push_back(index);
  };

  for (uint32_t index = 0; index < m_isovalues.size(); index++)
  {
    const float isovalue = m_isovalues[index];
    for (uint32_t z = 0; z + 1 < dims.z; z++)
    {
      for (uint32_t y = 0; y + 1 < dims.y; y++)
      {
        for (uint32_t x = 0; x + 1 < dims.x; x++)
        {
          Corner corners[8];
          bool below = false, above = false, outside = false;
          for (uint32_t c = 0; c < 8; c++)
          {
            const uint3 p(x + (c & 1u), y + ((c >> 1) & 1u), z + ((c >> 2) & 1u));
            corners[c].value = valueAt(p);
            below = below || corners[c].value < isovalue;
            above = above || corners[c].value >= isovalue;
            outside = outside || invalidSample(corners[c].value);
          }
          if (!below || !above || outside)
            continue;
          for (uint32_t c = 0; c < 8; c++)
          {
            const uint3 p(x + (c & 1u), y + ((c >> 1) & 1u), z + ((c >> 2) & 1u));
            corners[c].position = origin + float3(p) * spacing;
            corners[c].gradient = gradientAt(p);
          }
          for (const auto& tetrahedron : kTetrahedra)
          {
            int inside[4], outside[4], numInside = 0, numOutside = 0;
            for (int v : tetrahedron)
            {
              if (corners[v].value < isovalue)
                inside[numInside++] = v;
              else
                outside[numOutside++] = v;
            }
            if (numInside == 0 || numOutside == 0)
              continue;
            float3 p[4], n[4];
            if (numInside == 2)
            {
              emit(corners[inside[0]], corners[outside[0]], isovalue, p[0], n[0]);
              emit(corners[inside[0]], corners[outside[1]], isovalue, p[1], n[1]);
              emit(corners[inside[1]], corners[outside[1]], isovalue, p[2], n[2]);
              emit(corners[inside[1]], corners[outside[0]], isovalue, p[3], n[3]);
              triangle(p, n, index);
              const float3 p2[3] = { p[0], p[2], p[3] }, n2[3] = { n[0], n[2], n[3] };
              triangle(p2, n2, index);
              continue;
            }
            const int* lone = numInside == 1 ? inside : outside;
            const int* others = numInside == 1 ? outside : inside;
            for (int k = 0; k < 3; k++)
              emit(corners[lone[0]], corners[others[k]], isovalue, p[k], n[k]);
            triangle(p, n, index);
          }
        }
      }
    }
  }
}

const float* IsosurfaceGeometry::vertexPositions() const
{
  tessellate();
  return m_positions.data();
}

uint32_t IsosurfaceGeometry::numVertices() const
{
  tessellate();
  return uint32_t(m_positions.size() / 3);
}

const float* IsosurfaceGeometry::vertexNormals() const
{
  tessellate();
  return m_normals.data();
}

std::vector<uint32_t> IsosurfaceGeometry::triangleIndices() const
{
  std::vector<uint32_t> indices(numVertices());
  for (uint32_t i = 0; i < indices.size(); i++)
    indices[i] = i;
  return indices;
}

uint32_t IsosurfaceGeometry::numPrimitives() const
{
  tessellate();
  return uint32_t(m_isovalueOf.size());
}

uint32_t IsosurfaceGeometry::primitiveOf(uint32_t triangle) const
{
  tessellate();
  return triangle < m_isovalueOf.size() ? m_isovalueOf[triangle] : 0;
}

uint32_t IsosurfaceGeometry::shadedPrimitive(uint32_t index) const
{
  return primitiveOf(index);
}

std::vector<float4> IsosurfaceGeometry::attribute(const std::string& name, bool& perPrimitive) const
{
  tessellate();
  perPrimitive = true;
  const int i = attributeIndex(name);
  std::vector<float4> perTriangle(m_isovalueOf.size(), DEFAULT_ATTRIBUTE_VALUE);
  if (i < 0 || !m_isovalue_attributes[i])
    return perTriangle;
  const std::vector<float4> values = readColors(m_isovalue_attributes[i].ptr, m_isovalues.size());
  for (size_t t = 0; t < perTriangle.size(); t++)
    perTriangle[t] = values[m_isovalueOf[t]];
  return perTriangle;
}

QuadGeometry::QuadGeometry(WebGPUDeviceGlobalState* s)
  : TriangleGeometry(s, 4)
{
}

// RoundGeometry //////////////////////////////////////////////////////////////

RoundGeometry::RoundGeometry(WebGPUDeviceGlobalState* s, GeometryShape shape)
  : Geometry(s)
  , m_shape(shape)
{
}

void RoundGeometry::commitParameters()
{
  m_vertex_position = getParamObject<Array1D>("vertex.position");
  m_vertex_radius = getParamObject<Array1D>("vertex.radius");
  m_primitive_radius = getParamObject<Array1D>("primitive.radius");
  m_vertex_cap = getParamObject<Array1D>("vertex.cap");
  m_index = getParamObject<Array1D>("primitive.index");
  m_primitive_id = getParamObject<Array1D>("primitive.id");
  m_radius = getParam<float>("radius", 1.f);
  m_caps = getParamString("caps", "none");
  for (int i = 0; i < 5; i++)
  {
    const std::string name = kAttributeNames[i];
    m_vertex_attributes[i] = getParamObject<Array1D>("vertex." + name);
    m_primitive_attributes[i] = getParamObject<Array1D>("primitive." + name);
  }
  if (!m_vertex_position)
    reportMessage(ANARI_SEVERITY_WARNING, "missing 'vertex.position' on round geometry");
}

bool RoundGeometry::isValid() const
{
  return m_vertex_position && numVertices() > 0;
}

GeometryShape RoundGeometry::shape() const
{
  return m_shape;
}

uint32_t RoundGeometry::numVertices() const
{
  return m_vertex_position ? (uint32_t)m_vertex_position->totalSize() : 0;
}

std::vector<uint32_t> RoundGeometry::indices() const
{
  std::vector<uint32_t> values;
  if (!m_index)
    return values;
  const ANARIDataType type = m_index->elementType();
  const size_t count = m_index->totalSize() * anari::componentsOf(type);
  const bool wide = type == ANARI_UINT64 || type == ANARI_UINT64_VEC2 ||
    type == ANARI_UINT64_VEC3 || type == ANARI_UINT64_VEC4;
  values.resize(count);
  for (size_t i = 0; i < count; i++)
  {
    const uint64_t v =
      wide ? ((const uint64_t*)m_index->data())[i] : ((const uint32_t*)m_index->data())[i];
    values[i] = uint32_t(std::min<uint64_t>(v, UINT32_MAX));
  }
  return values;
}

std::vector<uint2> RoundGeometry::endpoints() const
{
  std::vector<uint2> ends;
  const uint32_t n = numVertices();
  if (n == 0)
    return ends;
  const std::vector<uint32_t> index = indices();
  auto clamped = [&](uint32_t v) { return std::min(v, n - 1); };
  if (m_shape == SHAPE_SPHERE)
  {
    const size_t count = m_index ? index.size() : n;
    for (size_t i = 0; i < count; i++)
    {
      const uint32_t v = clamped(m_index ? index[i] : uint32_t(i));
      ends.push_back(uint2(v, v));
    }
  }
  else if (m_shape == SHAPE_CURVE)
  {
    const size_t count = m_index ? index.size() : n - 1;
    for (size_t i = 0; i < count; i++)
    {
      const uint32_t v = m_index ? index[i] : uint32_t(i);
      if (v + 1 < n)
        ends.push_back(uint2(v, v + 1));
    }
  }
  else
  {
    const size_t count = m_index ? index.size() / 2 : n / 2;
    for (size_t i = 0; i < count; i++)
    {
      const uint32_t a = m_index ? index[2 * i] : uint32_t(2 * i);
      const uint32_t b = m_index ? index[2 * i + 1] : uint32_t(2 * i + 1);
      ends.push_back(uint2(clamped(a), clamped(b)));
    }
  }
  return ends;
}

uint32_t RoundGeometry::numPrimitives() const
{
  return uint32_t(endpoints().size());
}

float RoundGeometry::radius(uint32_t primitive, uint32_t vertex) const
{
  const Array1D* radii = m_shape == SHAPE_CYLINDER ? m_primitive_radius.ptr : m_vertex_radius.ptr;
  const uint32_t i = m_shape == SHAPE_CYLINDER ? primitive : vertex;
  const float r = radii && i < radii->totalSize() ? ((const float*)radii->data())[i] : m_radius;
  return std::max(r, 0.f);
}

std::vector<RoundPrimitive> RoundGeometry::primitives() const
{
  std::vector<RoundPrimitive> prims;
  if (!isValid())
    return prims;
  const float3* positions = (const float3*)m_vertex_position->data();
  const std::vector<uint2> ends = endpoints();
  for (uint32_t i = 0; i < ends.size(); i++)
  {
    const uint2 e = ends[i];
    prims.push_back({ positions[e.x], radius(i, e.x), positions[e.y], radius(i, e.y) });
  }
  return prims;
}

static bool capAt(const Array1D* caps, size_t i)
{
  if (caps->elementType() == ANARI_UINT8)
    return ((const uint8_t*)caps->data())[i] != 0;
  return readAsAttributeValueFlat(caps->begin(), caps->elementType(), i).x != 0.f;
}

std::vector<uint32_t> RoundGeometry::caps() const
{
  const std::vector<uint2> ends = endpoints();
  const uint32_t global = (m_caps == "first" || m_caps == "both" ? 1u : 0u) |
    (m_caps == "second" || m_caps == "both" ? 2u : 0u);
  std::vector<uint32_t> bits(ends.size(), global);
  const Array1D* caps = m_vertex_cap.ptr;
  if (!caps || (m_shape != SHAPE_CYLINDER && m_shape != SHAPE_CONE))
    return bits;
  const size_t count = caps->totalSize();
  for (size_t i = 0; i < ends.size(); i++)
  {
    if (count >= numVertices())
      bits[i] = (capAt(caps, ends[i].x) ? 1u : 0u) | (capAt(caps, ends[i].y) ? 2u : 0u);
    else if (count >= 2 * ends.size())
      bits[i] = (capAt(caps, 2 * i) ? 1u : 0u) | (capAt(caps, 2 * i + 1) ? 2u : 0u);
    else if (count >= ends.size())
      bits[i] = capAt(caps, i) ? 3u : 0u;
  }
  return bits;
}

std::vector<float4> RoundGeometry::attribute(const std::string& name) const
{
  const std::vector<uint2> ends = endpoints();
  std::vector<float4> values(ends.size() * 2, DEFAULT_ATTRIBUTE_VALUE);
  const auto it = std::find(std::begin(kAttributeNames), std::end(kAttributeNames), name);
  if (it == std::end(kAttributeNames))
    return values;
  const size_t a = it - std::begin(kAttributeNames);
  if (const Array1D* vertex = m_vertex_attributes[a].ptr)
  {
    for (size_t p = 0; p < ends.size(); p++)
    {
      for (uint32_t e = 0; e < 2; e++)
      {
        const uint32_t v = e == 0 ? ends[p].x : ends[p].y;
        if (v < vertex->totalSize())
          values[p * 2 + e] = readAsAttributeValueFlat(vertex->begin(), vertex->elementType(), v);
      }
    }
  }
  else if (const Array1D* primitive = m_primitive_attributes[a].ptr)
  {
    const std::vector<float4> perPrimitive = readColors(primitive, ends.size());
    for (size_t p = 0; p < ends.size(); p++)
      values[p * 2] = values[p * 2 + 1] = perPrimitive[p];
  }
  return values;
}

CacheKey RoundGeometry::shapeKey() const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_vertex_position.ptr);
  key.addData(m_vertex_radius.ptr);
  key.addData(m_primitive_radius.ptr);
  key.addData(m_vertex_cap.ptr);
  key.addData(m_index.ptr);
  return key;
}

CacheKey RoundGeometry::attributeKey(const std::string& name) const
{
  CacheKey key;
  key.addCommit(this);
  key.addData(m_index.ptr);
  const int i = attributeIndex(name);
  if (i >= 0)
  {
    key.addData(m_vertex_attributes[i].ptr);
    key.addData(m_primitive_attributes[i].ptr);
  }
  return key;
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Geometry*);

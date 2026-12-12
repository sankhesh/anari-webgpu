// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

#include <anari/anari.h>
#include <emscripten.h>

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <vector>

extern "C" ANARILibrary anari_library_webgpu_new_library(
    void *handle, ANARIStatusCallback scb, const void *scbPtr);

namespace {

const float kPi = 3.14159265358979f;
const int kSceneCount = 3;

struct Live
{
  ANARILibrary library{nullptr};
  ANARIDevice device{nullptr};
  ANARIFrame frame{nullptr};
  ANARICamera camera{nullptr};
  ANARIRenderer renderer{nullptr};
  ANARIWorld worlds[kSceneCount]{};
  uint32_t size[2]{0, 0};
  std::vector<uint8_t> pixels;
} g;

void statusFunc(const void *,
    ANARIDevice,
    ANARIObject,
    ANARIDataType,
    ANARIStatusSeverity severity,
    ANARIStatusCode,
    const char *message)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    printf("[anari] %s\n", message);
}

template <typename T>
void set(ANARIObject o, const char *name, ANARIDataType type, const T &v)
{
  anariSetParameter(g.device, o, name, type, &v);
}

void setString(ANARIObject o, const char *name, const char *v)
{
  anariSetParameter(g.device, o, name, ANARI_STRING, v);
}

void commit(ANARIObject o)
{
  anariCommitParameters(g.device, o);
}

template <typename T>
void setArray(ANARIObject o,
    const char *name,
    ANARIDataType type,
    const std::vector<T> &values,
    size_t components = 1)
{
  ANARIArray1D a = anariNewArray1D(
      g.device, nullptr, nullptr, nullptr, type, values.size() / components);
  std::memcpy(
      anariMapArray(g.device, a), values.data(), values.size() * sizeof(T));
  anariUnmapArray(g.device, a);
  set(o, name, ANARI_ARRAY1D, a);
  anariRelease(g.device, a);
}

ANARIMaterial matte(const char *colorAttribute)
{
  ANARIMaterial m = anariNewMaterial(g.device, "matte");
  setString(m, "color", colorAttribute);
  commit(m);
  return m;
}

ANARISurface surface(ANARIGeometry geometry, ANARIMaterial material)
{
  commit(geometry);
  ANARISurface s = anariNewSurface(g.device);
  set(s, "geometry", ANARI_GEOMETRY, geometry);
  set(s, "material", ANARI_MATERIAL, material);
  commit(s);
  anariRelease(g.device, geometry);
  anariRelease(g.device, material);
  return s;
}

ANARILight directional(
    float x, float y, float z, float r, float gr, float b, float irradiance)
{
  ANARILight l = anariNewLight(g.device, "directional");
  const float direction[] = {x, y, z};
  const float color[] = {r, gr, b};
  set(l, "direction", ANARI_FLOAT32_VEC3, direction);
  set(l, "color", ANARI_FLOAT32_VEC3, color);
  set(l, "irradiance", ANARI_FLOAT32, irradiance);
  commit(l);
  return l;
}

template <typename T>
void setObjects(ANARIWorld world,
    const char *name,
    ANARIDataType type,
    const std::vector<T> &objects)
{
  setArray(world, name, type, objects);
  for (T o : objects)
    anariRelease(g.device, o);
}

ANARIWorld pbrSpheres()
{
  const int rings = 24, sectors = 48;
  const float radius = 0.27f;
  std::vector<float> unit;
  std::vector<uint32_t> index;
  for (int r = 0; r <= rings; r++) {
    for (int c = 0; c <= sectors; c++) {
      const float theta = kPi * r / rings;
      const float phi = 2.f * kPi * c / sectors;
      unit.insert(unit.end(),
          {std::sin(theta) * std::cos(phi),
              std::cos(theta),
              std::sin(theta) * std::sin(phi)});
    }
  }
  for (int r = 0; r < rings; r++) {
    for (int c = 0; c < sectors; c++) {
      const uint32_t i = r * (sectors + 1) + c;
      index.insert(index.end(),
          {i, i + 1, i + sectors + 1, i + 1, i + sectors + 2, i + sectors + 1});
    }
  }

  std::vector<ANARISurface> surfaces;
  const float colors[3][3] = {
      {0.85f, 0.2f, 0.15f}, {0.95f, 0.75f, 0.35f}, {0.25f, 0.5f, 0.9f}};
  for (int row = 0; row < 3; row++) {
    for (int col = 0; col < 5; col++) {
      const float center[] = {(col - 2) * 0.62f, (row - 1) * 0.62f, 0.f};
      std::vector<float> positions(unit.size());
      for (size_t i = 0; i < unit.size(); i++)
        positions[i] = center[i % 3] + radius * unit[i];
      ANARIGeometry geom = anariNewGeometry(g.device, "triangle");
      setArray(geom, "vertex.position", ANARI_FLOAT32_VEC3, positions, 3);
      setArray(geom, "vertex.normal", ANARI_FLOAT32_VEC3, unit, 3);
      setArray(geom, "primitive.index", ANARI_UINT32_VEC3, index, 3);
      ANARIMaterial mat = anariNewMaterial(g.device, "physicallyBased");
      anariSetParameter(
          g.device, mat, "baseColor", ANARI_FLOAT32_VEC3, colors[row]);
      set(mat, "metallic", ANARI_FLOAT32, row * 0.5f);
      set(mat, "roughness", ANARI_FLOAT32, 0.1f + col * 0.2f);
      commit(mat);
      surfaces.push_back(surface(geom, mat));
    }
  }

  const int tiles = 24;
  std::vector<float> floorPositions;
  std::vector<uint32_t> floorIndex;
  for (int z = 0; z <= tiles; z++) {
    for (int x = 0; x <= tiles; x++) {
      floorPositions.insert(floorPositions.end(),
          {-2.4f + 4.8f * x / tiles, -1.f, 1.8f - 3.6f * z / tiles});
    }
  }
  for (int z = 0; z < tiles; z++) {
    for (int x = 0; x < tiles; x++) {
      const uint32_t i = z * (tiles + 1) + x;
      floorIndex.insert(
          floorIndex.end(), {i, i + 1, i + tiles + 2, i + tiles + 1});
    }
  }
  ANARIGeometry floor = anariNewGeometry(g.device, "quad");
  setArray(floor, "vertex.position", ANARI_FLOAT32_VEC3, floorPositions, 3);
  setArray(floor, "primitive.index", ANARI_UINT32_VEC4, floorIndex, 4);
  ANARIMaterial floorMat = anariNewMaterial(g.device, "matte");
  const float gray[] = {0.45f, 0.45f, 0.5f};
  set(floorMat, "color", ANARI_FLOAT32_VEC3, gray);
  commit(floorMat);
  surfaces.push_back(surface(floor, floorMat));

  ANARILight point = anariNewLight(g.device, "point");
  const float position[] = {0.f, 1.6f, 1.8f};
  const float warm[] = {1.f, 0.85f, 0.7f};
  set(point, "position", ANARI_FLOAT32_VEC3, position);
  set(point, "color", ANARI_FLOAT32_VEC3, warm);
  set(point, "intensity", ANARI_FLOAT32, 6.f);
  commit(point);

  ANARIWorld world = anariNewWorld(g.device);
  setObjects(world, "surface", ANARI_SURFACE, surfaces);
  setObjects(world,
      "light",
      ANARI_LIGHT,
      std::vector<ANARILight>{
          directional(-0.5f, -0.8f, -0.6f, 1.f, 0.98f, 0.95f, 2.5f),
          directional(0.7f, -0.3f, -0.5f, 0.6f, 0.7f, 1.f, 0.8f),
          point});
  commit(world);
  return world;
}

ANARIWorld volume()
{
  const int n = 96;
  ANARIArray3D data =
      anariNewArray3D(g.device, nullptr, nullptr, nullptr, ANARI_FLOAT32, n, n, n);
  float *voxels = (float *)anariMapArray(g.device, data);
  for (int z = 0; z < n; z++) {
    for (int y = 0; y < n; y++) {
      for (int x = 0; x < n; x++) {
        const float fx = 2.f * (x + 0.5f) / n - 1.f;
        const float fy = 2.f * (y + 0.5f) / n - 1.f;
        const float fz = 2.f * (z + 0.5f) / n - 1.f;
        const float r = std::sqrt(fx * fx + fy * fy + fz * fz);
        const float theta = std::atan2(fy, fx);
        const float phi = r > 1e-6f ? std::acos(fz / (r + 1e-6f)) : 0.f;
        const float lobes = 0.25f * std::sin(6.f * theta) * std::sin(5.f * phi);
        const float shells = 0.5f + 0.5f * std::cos(10.f * r * (1.f + lobes));
        *voxels++ = shells * std::fmax(0.f, 1.f - r);
      }
    }
  }
  anariUnmapArray(g.device, data);

  ANARISpatialField field =
      anariNewSpatialField(g.device, "structuredRegular");
  const float origin[] = {-1.f, -1.f, -1.f};
  const float spacing[] = {2.f / (n - 1), 2.f / (n - 1), 2.f / (n - 1)};
  set(field, "data", ANARI_ARRAY3D, data);
  set(field, "origin", ANARI_FLOAT32_VEC3, origin);
  set(field, "spacing", ANARI_FLOAT32_VEC3, spacing);
  commit(field);

  ANARIVolume vol = anariNewVolume(g.device, "transferFunction1D");
  set(vol, "value", ANARI_SPATIAL_FIELD, field);
  setArray(vol,
      "color",
      ANARI_FLOAT32_VEC3,
      std::vector<float>{
          0.10f, 0.15f, 0.45f, 0.15f, 0.35f, 0.80f, 0.20f, 0.65f, 0.85f,
          0.55f, 0.85f, 0.60f, 0.95f, 0.90f, 0.40f, 0.98f, 0.60f, 0.20f,
          0.90f, 0.25f, 0.15f, 0.98f, 0.95f, 0.90f},
      3);
  setArray(vol,
      "opacity",
      ANARI_FLOAT32,
      std::vector<float>{0.f, 0.f, 0.f, 0.03f, 0.45f, 0.06f, 0.9f, 1.f});
  const float valueRange[] = {0.f, 1.f};
  set(vol, "valueRange", ANARI_FLOAT32_BOX1, valueRange);
  set(vol, "unitDistance", ANARI_FLOAT32, 0.05f);
  commit(vol);

  ANARIWorld world = anariNewWorld(g.device);
  setObjects(world, "volume", ANARI_VOLUME, std::vector<ANARIVolume>{vol});
  commit(world);
  anariRelease(g.device, field);
  anariRelease(g.device, data);
  return world;
}

ANARIWorld roundGeometry()
{
  const int steps = 28;
  std::vector<float> centers, sphereColors, rungs, rungColors, rails;
  auto push = [](std::vector<float> &v, std::initializer_list<float> values) {
    v.insert(v.end(), values);
  };
  float previous[2][3]{};
  for (int i = 0; i < steps; i++) {
    const float t = float(i) / (steps - 1);
    const float angle = t * 3.f * kPi;
    const float y = (t - 0.5f) * 2.2f;
    float strand[2][3];
    for (int s = 0; s < 2; s++) {
      const float a = angle + s * kPi;
      strand[s][0] = 0.6f * std::cos(a);
      strand[s][1] = y;
      strand[s][2] = 0.6f * std::sin(a);
      push(centers, {strand[s][0], strand[s][1], strand[s][2]});
      if (s == 0)
        push(sphereColors, {0.95f, 0.45f - 0.3f * t, 0.15f + 0.6f * t, 1.f});
      else
        push(sphereColors, {0.15f + 0.6f * t, 0.75f, 0.95f - 0.5f * t, 1.f});
      if (i > 0) {
        push(rails, {previous[s][0], previous[s][1], previous[s][2]});
        push(rails, {strand[s][0], strand[s][1], strand[s][2]});
      }
      std::memcpy(previous[s], strand[s], sizeof(strand[s]));
    }
    push(rungs, {strand[0][0], y, strand[0][2], strand[1][0], y, strand[1][2]});
    push(rungColors, {0.9f, 0.9f - 0.5f * t, 0.3f + 0.5f * t, 1.f});
  }

  std::vector<ANARISurface> surfaces;

  ANARIGeometry spheres = anariNewGeometry(g.device, "sphere");
  setArray(spheres, "vertex.position", ANARI_FLOAT32_VEC3, centers, 3);
  setArray(spheres, "vertex.color", ANARI_FLOAT32_VEC4, sphereColors, 4);
  set(spheres, "radius", ANARI_FLOAT32, 0.085f);
  surfaces.push_back(surface(spheres, matte("color")));

  ANARIGeometry rungGeom = anariNewGeometry(g.device, "cylinder");
  setArray(rungGeom, "vertex.position", ANARI_FLOAT32_VEC3, rungs, 3);
  setArray(rungGeom, "primitive.color", ANARI_FLOAT32_VEC4, rungColors, 4);
  set(rungGeom, "radius", ANARI_FLOAT32, 0.03f);
  surfaces.push_back(surface(rungGeom, matte("color")));

  ANARIGeometry railGeom = anariNewGeometry(g.device, "cylinder");
  setArray(railGeom, "vertex.position", ANARI_FLOAT32_VEC3, rails, 3);
  set(railGeom, "radius", ANARI_FLOAT32, 0.04f);
  ANARIMaterial railMat = anariNewMaterial(g.device, "matte");
  const float white[] = {0.85f, 0.85f, 0.85f};
  set(railMat, "color", ANARI_FLOAT32_VEC3, white);
  commit(railMat);
  surfaces.push_back(surface(railGeom, railMat));

  ANARIGeometry cones = anariNewGeometry(g.device, "cone");
  setArray(cones,
      "vertex.position",
      ANARI_FLOAT32_VEC3,
      std::vector<float>{
          1.f, -1.2f, 0.f, 1.f, -0.75f, 0.f, -1.f, -1.2f, 0.f, -1.f, -0.75f,
          0.f, 0.f, -1.2f, 1.f, 0.f, -0.75f, 1.f, 0.f, -1.2f, -1.f, 0.f,
          -0.75f, -1.f},
      3);
  setArray(cones,
      "vertex.radius",
      ANARI_FLOAT32,
      std::vector<float>{0.2f, 0.f, 0.2f, 0.f, 0.2f, 0.f, 0.2f, 0.f});
  setArray(cones,
      "primitive.color",
      ANARI_FLOAT32_VEC4,
      std::vector<float>{
          0.9f, 0.3f, 0.3f, 1.f, 0.3f, 0.8f, 0.4f, 1.f, 0.3f, 0.5f, 0.9f,
          1.f, 0.9f, 0.8f, 0.3f, 1.f},
      4);
  setString(cones, "caps", "first");
  surfaces.push_back(surface(cones, matte("color")));

  ANARIWorld world = anariNewWorld(g.device);
  setObjects(world, "surface", ANARI_SURFACE, surfaces);
  setObjects(world,
      "light",
      ANARI_LIGHT,
      std::vector<ANARILight>{
          directional(-0.4f, -0.7f, -0.6f, 1.f, 1.f, 1.f, 2.5f)});
  commit(world);
  return world;
}

} // namespace

extern "C" {

EMSCRIPTEN_KEEPALIVE int live_resize(int width, int height)
{
  g.size[0] = uint32_t(width);
  g.size[1] = uint32_t(height);
  set(g.frame, "size", ANARI_UINT32_VEC2, g.size);
  set(g.camera, "aspect", ANARI_FLOAT32, float(width) / float(height));
  commit(g.frame);
  return 1;
}

EMSCRIPTEN_KEEPALIVE int live_scene(int index)
{
  if (index < 0 || index >= kSceneCount)
    return 0;
  if (!g.worlds[index]) {
    g.worlds[index] = index == 0 ? pbrSpheres()
        : index == 1 ? volume()
                     : roundGeometry();
  }
  const float backgrounds[kSceneCount][4] = {{0.08f, 0.09f, 0.12f, 1.f},
      {0.02f, 0.02f, 0.05f, 1.f},
      {0.07f, 0.08f, 0.1f, 1.f}};
  anariSetParameter(g.device,
      g.renderer,
      "background",
      ANARI_FLOAT32_VEC4,
      backgrounds[index]);
  set(g.renderer, "ambientRadiance", ANARI_FLOAT32, 0.15f);
  commit(g.renderer);
  set(g.frame, "world", ANARI_WORLD, g.worlds[index]);
  commit(g.frame);
  return 1;
}

EMSCRIPTEN_KEEPALIVE int live_init(int width, int height)
{
  g.library = anari_library_webgpu_new_library(nullptr, statusFunc, nullptr);
  g.device = anariNewDevice(g.library, "default");
  if (!g.device)
    return -1;

  g.camera = anariNewCamera(g.device, "perspective");
  set(g.camera, "fovy", ANARI_FLOAT32, 40.f * kPi / 180.f);
  g.renderer = anariNewRenderer(g.device, "default");
  g.frame = anariNewFrame(g.device);
  set(g.frame, "channel.color", ANARI_DATA_TYPE, ANARI_UFIXED8_VEC4);
  set(g.frame, "renderer", ANARI_RENDERER, g.renderer);
  set(g.frame, "camera", ANARI_CAMERA, g.camera);
  live_resize(width, height);
  live_scene(0);

  void *wgpuDevice = nullptr;
  anariGetProperty(g.device,
      g.device,
      "webgpu.device",
      ANARI_VOID_POINTER,
      &wgpuDevice,
      sizeof(wgpuDevice),
      ANARI_WAIT);
  printf("[live] render path: %s\n",
      wgpuDevice ? "WebGPU compute" : "software fallback");
  return wgpuDevice ? 1 : 0;
}

EMSCRIPTEN_KEEPALIVE const uint8_t *live_render(
    float azimuth, float elevation, float distance)
{
  const float direction[] = {-std::cos(elevation) * std::sin(azimuth),
      -std::sin(elevation),
      -std::cos(elevation) * std::cos(azimuth)};
  const float position[] = {-direction[0] * distance,
      -direction[1] * distance,
      -direction[2] * distance};
  const float up[] = {0.f, 1.f, 0.f};
  set(g.camera, "position", ANARI_FLOAT32_VEC3, position);
  set(g.camera, "direction", ANARI_FLOAT32_VEC3, direction);
  set(g.camera, "up", ANARI_FLOAT32_VEC3, up);
  commit(g.camera);

  anariRenderFrame(g.device, g.frame);
  anariFrameReady(g.device, g.frame, ANARI_WAIT);

  uint32_t width = 0, height = 0;
  ANARIDataType type = ANARI_UNKNOWN;
  const uint8_t *mapped = (const uint8_t *)anariMapFrame(
      g.device, g.frame, "channel.color", &width, &height, &type);
  if (!mapped)
    return nullptr;
  const size_t rowBytes = size_t(width) * 4;
  g.pixels.resize(rowBytes * height);
  for (uint32_t y = 0; y < height; y++) {
    std::memcpy(g.pixels.data() + y * rowBytes,
        mapped + (height - 1 - y) * rowBytes,
        rowBytes);
  }
  anariUnmapFrame(g.device, g.frame, "channel.color");
  return g.pixels.data();
}

EMSCRIPTEN_KEEPALIVE float live_duration()
{
  float duration = 0.f;
  anariGetProperty(g.device,
      g.frame,
      "duration",
      ANARI_FLOAT32,
      &duration,
      sizeof(duration),
      ANARI_NO_WAIT);
  return duration;
}
}

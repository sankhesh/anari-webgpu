// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0
#include <anari/anari.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <vector>

static void statusFunc(const void*, ANARIDevice, ANARIObject, ANARIDataType,
  ANARIStatusSeverity severity, ANARIStatusCode, const char* msg)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    fprintf(stderr, "[%s] %s\n", severity == ANARI_SEVERITY_ERROR ? "ERROR" : "WARN", msg);
}

static const int kSize = 64;
static const int kVoxels = 4;

static void check(bool ok, const char* step, const char* what)
{
  if (!ok)
  {
    fprintf(stderr, "\n  FAILED: %s: %s\n", step, what);
    exit(1);
  }
}

// Everything the application owns. The arrays of a scene share this memory, so
// a copy of it builds an independent scene with the same content.
struct State
{
  std::vector<float> meshPositions = { -0.9f, 0.2f, 0, -0.4f, 0.2f, 0, -0.4f, 0.8f, 0, -0.9f, 0.8f,
    0 };
  std::vector<float> meshColors = { 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1 };
  std::vector<uint32_t> quadIndex = { 0, 1, 2, 0, 2, 3 };
  std::vector<uint32_t> halfIndex = { 0, 1, 2 };
  bool meshHalf = false;
  bool meshVertexColors = true;
  std::vector<float> copyColor = { 0.9f, 0.9f, 0.2f };
  std::vector<float> centers = { -0.1f, 0.5f, 0, 0.2f, 0.5f, 0 };
  std::vector<float> radii = { 0.12f, 0.1f };
  std::vector<float> texturedPositions = { 0.4f, 0.2f, 0, 0.9f, 0.2f, 0, 0.9f, 0.8f, 0, 0.4f, 0.8f,
    0 };
  std::vector<float> texturedCoords = { 0, 0, 1, 0, 1, 1, 0, 1 };
  std::vector<float> texels = { 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1, 0 };
  std::vector<float> sampledPositions = { 0.4f, -0.8f, 0, 0.9f, -0.8f, 0, 0.9f, -0.2f, 0, 0.4f,
    -0.2f, 0 };
  std::vector<float> sampledColors = { 0, 1, 1, 1, 0, 1 };
  bool showSampled = true;
  std::vector<float> voxels = std::vector<float>(kVoxels * kVoxels * kVoxels, 1.f);
  std::vector<float> transferColors = { 0, 0, 1, 1, 1, 1 };
  std::vector<float> transferOpacities = { 0.2f, 1 };
  float spacing = 0.13f;
};

struct Scene
{
  ANARIWorld world;
  ANARIGeometry mesh;
  ANARIMaterial meshMaterial, copyMaterial;
  ANARISpatialField field;
  ANARISurface sampledSurface;
  std::vector<ANARISurface> surfaces;
  ANARIArray1D meshPositions, meshColors, radii, sampledColors, transferOpacities;
  ANARIArray2D texels;
  ANARIArray3D voxels;
  std::vector<ANARIObject> owned;

  template <typename T>
  T own(T object)
  {
    owned.push_back((ANARIObject)object);
    return object;
  }
  void release(ANARIDevice d)
  {
    for (ANARIObject o : owned)
      anariRelease(d, o);
    owned.clear();
  }
};

template <typename T>
static ANARIArray1D array(
  ANARIDevice d, Scene& s, std::vector<T>& values, ANARIDataType type, size_t count)
{
  return s.own(anariNewArray1D(d, values.data(), 0, 0, type, count));
}

static ANARISurface surface(ANARIDevice d, Scene& s, ANARIGeometry geometry, ANARIMaterial material)
{
  ANARISurface surf = s.own(anariNewSurface(d));
  anariSetParameter(d, surf, "geometry", ANARI_GEOMETRY, &geometry);
  anariSetParameter(d, surf, "material", ANARI_MATERIAL, &material);
  anariCommitParameters(d, surf);
  return surf;
}

static ANARIGeometry quad(ANARIDevice d, Scene& s, std::vector<float>& positions,
  std::vector<uint32_t>& index, ANARIArray1D* positionArray = nullptr)
{
  ANARIGeometry geometry = s.own(anariNewGeometry(d, "triangle"));
  ANARIArray1D p = array(d, s, positions, ANARI_FLOAT32_VEC3, 4);
  ANARIArray1D i = array(d, s, index, ANARI_UINT32_VEC3, index.size() / 3);
  anariSetParameter(d, geometry, "vertex.position", ANARI_ARRAY1D, &p);
  anariSetParameter(d, geometry, "primitive.index", ANARI_ARRAY1D, &i);
  if (positionArray)
    *positionArray = p;
  return geometry;
}

static void setMeshColor(ANARIDevice d, Scene& s, const State& state)
{
  const float gray[] = { 0.5f, 0.5f, 0.5f };
  if (state.meshVertexColors)
    anariSetParameter(d, s.meshMaterial, "color", ANARI_STRING, "color");
  else
    anariSetParameter(d, s.meshMaterial, "color", ANARI_FLOAT32_VEC3, gray);
  anariCommitParameters(d, s.meshMaterial);
}

static void setSurfaces(ANARIDevice d, Scene& s, const State& state)
{
  std::vector<ANARISurface> shown = s.surfaces;
  if (state.showSampled)
    shown.push_back(s.sampledSurface);
  ANARIArray1D surfaces = anariNewArray1D(d, shown.data(), 0, 0, ANARI_SURFACE, shown.size());
  anariSetParameter(d, s.world, "surface", ANARI_ARRAY1D, &surfaces);
  anariCommitParameters(d, s.world);
  anariRelease(d, surfaces);
}

static Scene build(ANARIDevice d, State& state)
{
  Scene s{};
  s.mesh = quad(d, s, state.meshPositions, state.meshHalf ? state.halfIndex : state.quadIndex,
    &s.meshPositions);
  s.meshColors = array(d, s, state.meshColors, ANARI_FLOAT32_VEC4, 4);
  anariSetParameter(d, s.mesh, "vertex.color", ANARI_ARRAY1D, &s.meshColors);
  anariCommitParameters(d, s.mesh);
  s.meshMaterial = s.own(anariNewMaterial(d, "matte"));
  setMeshColor(d, s, state);
  s.surfaces.push_back(surface(d, s, s.mesh, s.meshMaterial));

  s.copyMaterial = s.own(anariNewMaterial(d, "matte"));
  anariSetParameter(d, s.copyMaterial, "color", ANARI_FLOAT32_VEC3, state.copyColor.data());
  anariCommitParameters(d, s.copyMaterial);
  ANARISurface copy = surface(d, s, s.mesh, s.copyMaterial);
  ANARIArray1D copies = s.own(anariNewArray1D(d, &copy, 0, 0, ANARI_SURFACE, 1));
  ANARIGroup group = s.own(anariNewGroup(d));
  anariSetParameter(d, group, "surface", ANARI_ARRAY1D, &copies);
  anariCommitParameters(d, group);
  ANARIInstance instance = s.own(anariNewInstance(d, "transform"));
  const float below[] = { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -1, 0, 1 };
  anariSetParameter(d, instance, "group", ANARI_GROUP, &group);
  anariSetParameter(d, instance, "transform", ANARI_FLOAT32_MAT4, below);
  anariCommitParameters(d, instance);
  ANARIArray1D instances = s.own(anariNewArray1D(d, &instance, 0, 0, ANARI_INSTANCE, 1));

  ANARIGeometry spheres = s.own(anariNewGeometry(d, "sphere"));
  ANARIArray1D centers = array(d, s, state.centers, ANARI_FLOAT32_VEC3, 2);
  s.radii = array(d, s, state.radii, ANARI_FLOAT32, 2);
  anariSetParameter(d, spheres, "vertex.position", ANARI_ARRAY1D, &centers);
  anariSetParameter(d, spheres, "vertex.radius", ANARI_ARRAY1D, &s.radii);
  anariCommitParameters(d, spheres);
  ANARIMaterial white = s.own(anariNewMaterial(d, "matte"));
  const float one[] = { 1, 1, 1 };
  anariSetParameter(d, white, "color", ANARI_FLOAT32_VEC3, one);
  anariCommitParameters(d, white);
  s.surfaces.push_back(surface(d, s, spheres, white));

  ANARIGeometry textured = quad(d, s, state.texturedPositions, state.quadIndex);
  ANARIArray1D coords = array(d, s, state.texturedCoords, ANARI_FLOAT32_VEC2, 4);
  anariSetParameter(d, textured, "vertex.attribute0", ANARI_ARRAY1D, &coords);
  anariCommitParameters(d, textured);
  s.texels = s.own(anariNewArray2D(d, state.texels.data(), 0, 0, ANARI_FLOAT32_VEC3, 2, 2));
  ANARISampler image = s.own(anariNewSampler(d, "image2D"));
  anariSetParameter(d, image, "image", ANARI_ARRAY2D, &s.texels);
  anariSetParameter(d, image, "filter", ANARI_STRING, "nearest");
  anariCommitParameters(d, image);
  ANARIMaterial texturedMaterial = s.own(anariNewMaterial(d, "matte"));
  anariSetParameter(d, texturedMaterial, "color", ANARI_SAMPLER, &image);
  anariCommitParameters(d, texturedMaterial);
  s.surfaces.push_back(surface(d, s, textured, texturedMaterial));

  ANARIGeometry sampled = quad(d, s, state.sampledPositions, state.quadIndex);
  anariCommitParameters(d, sampled);
  s.sampledColors = array(d, s, state.sampledColors, ANARI_FLOAT32_VEC3, 2);
  ANARISampler primitive = s.own(anariNewSampler(d, "primitive"));
  anariSetParameter(d, primitive, "array", ANARI_ARRAY1D, &s.sampledColors);
  anariCommitParameters(d, primitive);
  ANARIMaterial sampledMaterial = s.own(anariNewMaterial(d, "matte"));
  anariSetParameter(d, sampledMaterial, "color", ANARI_SAMPLER, &primitive);
  anariCommitParameters(d, sampledMaterial);
  s.sampledSurface = surface(d, s, sampled, sampledMaterial);

  s.voxels =
    s.own(anariNewArray3D(d, state.voxels.data(), 0, 0, ANARI_FLOAT32, kVoxels, kVoxels, kVoxels));
  s.field = s.own(anariNewSpatialField(d, "structuredRegular"));
  const float origin[] = { -0.2f, -0.7f, -0.2f },
              spacing[] = { state.spacing, state.spacing, state.spacing };
  anariSetParameter(d, s.field, "data", ANARI_ARRAY3D, &s.voxels);
  anariSetParameter(d, s.field, "origin", ANARI_FLOAT32_VEC3, origin);
  anariSetParameter(d, s.field, "spacing", ANARI_FLOAT32_VEC3, spacing);
  anariCommitParameters(d, s.field);
  ANARIVolume volume = s.own(anariNewVolume(d, "transferFunction1D"));
  ANARIArray1D transferColors = array(d, s, state.transferColors, ANARI_FLOAT32_VEC3, 2);
  s.transferOpacities = array(d, s, state.transferOpacities, ANARI_FLOAT32, 2);
  anariSetParameter(d, volume, "value", ANARI_SPATIAL_FIELD, &s.field);
  anariSetParameter(d, volume, "color", ANARI_ARRAY1D, &transferColors);
  anariSetParameter(d, volume, "opacity", ANARI_ARRAY1D, &s.transferOpacities);
  anariCommitParameters(d, volume);
  ANARIArray1D volumes = s.own(anariNewArray1D(d, &volume, 0, 0, ANARI_VOLUME, 1));

  ANARILight light = s.own(anariNewLight(d, "directional"));
  const float down[] = { 0, 0, -1 };
  anariSetParameter(d, light, "direction", ANARI_FLOAT32_VEC3, down);
  anariCommitParameters(d, light);
  ANARIArray1D lights = s.own(anariNewArray1D(d, &light, 0, 0, ANARI_LIGHT, 1));

  s.world = s.own(anariNewWorld(d));
  anariSetParameter(d, s.world, "instance", ANARI_ARRAY1D, &instances);
  anariSetParameter(d, s.world, "volume", ANARI_ARRAY1D, &volumes);
  anariSetParameter(d, s.world, "light", ANARI_ARRAY1D, &lights);
  setSurfaces(d, s, state);
  return s;
}

using Image = std::vector<uint8_t>;

struct Renderer
{
  ANARIDevice device;
  ANARICamera camera;
  ANARIFrame frame;
  uint64_t uploaded = 0;

  Image render(ANARIWorld world)
  {
    anariSetParameter(device, frame, "world", ANARI_WORLD, &world);
    anariCommitParameters(device, frame);
    anariRenderFrame(device, frame);
    anariFrameReady(device, frame, ANARI_WAIT);
    anariGetProperty(
      device, frame, "webgpu.uploadedBytes", ANARI_UINT64, &uploaded, sizeof(uploaded), ANARI_WAIT);
    uint32_t w = 0, h = 0;
    ANARIDataType type = ANARI_UNKNOWN;
    const uint8_t* px =
      (const uint8_t*)anariMapFrame(device, frame, "channel.color", &w, &h, &type);
    check(px && w == kSize && h == kSize, "render", "color channel");
    Image image(px, px + size_t(kSize) * kSize * 4);
    anariUnmapFrame(device, frame, "channel.color");
    return image;
  }
};

static int difference(const Image& a, const Image& b)
{
  int pixels = 0;
  for (size_t i = 0; i < a.size(); i += 4)
  {
    int d = 0;
    for (int c = 0; c < 4; c++)
      d = std::max(d, std::abs(int(a[i + c]) - int(b[i + c])));
    pixels += d > 2 ? 1 : 0;
  }
  return pixels;
}

template <typename T, typename F>
static void modify(ANARIDevice d, T array, F change)
{
  change((float*)anariMapArray(d, array));
  anariUnmapArray(d, array);
}

int main()
{
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, nullptr);
  ANARIDevice d = anariNewDevice(lib, "default");

  Renderer r{ d, anariNewCamera(d, "orthographic"), anariNewFrame(d) };
  float position[] = { 0, 0, 5 };
  const float dir[] = { 0, 0, -1 }, up[] = { 0, 1, 0 }, height = 2.f;
  anariSetParameter(d, r.camera, "position", ANARI_FLOAT32_VEC3, position);
  anariSetParameter(d, r.camera, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, r.camera, "up", ANARI_FLOAT32_VEC3, up);
  anariSetParameter(d, r.camera, "height", ANARI_FLOAT32, &height);
  anariCommitParameters(d, r.camera);
  ANARIRenderer renderer = anariNewRenderer(d, "default");
  anariCommitParameters(d, renderer);
  const uint32_t size[] = { kSize, kSize };
  const ANARIDataType colorType = ANARI_UFIXED8_VEC4;
  anariSetParameter(d, r.frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(d, r.frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  anariSetParameter(d, r.frame, "renderer", ANARI_RENDERER, &renderer);
  anariSetParameter(d, r.frame, "camera", ANARI_CAMERA, &r.camera);

  State state;
  Scene scene = build(d, state);
  Image last = r.render(scene.world);
  void* gpu = nullptr;
  anariGetProperty(d, d, "webgpu.device", ANARI_VOID_POINTER, &gpu, sizeof(gpu), ANARI_WAIT);
  if (!gpu)
  {
    printf("No WebGPU device; skipping.\n");
    anariUnloadLibrary(lib);
    return 77;
  }
  const uint64_t all = r.uploaded;
  check(all > 0, "first frame", "nothing was uploaded");

  // Each step changes the live scene, which then has to render like a scene
  // built from scratch with the same content and upload the expected bytes.
  const uint64_t kAny = ~0ull;
  auto step = [&](
                const char* name, bool changes, uint64_t bytes, const std::function<void()>& change)
  {
    printf("  %s...", name);
    change();
    const Image image = r.render(scene.world);
    const uint64_t uploaded = r.uploaded;
    check((difference(image, last) > 0) == changes, name,
      changes ? "the image did not change" : "the image changed");
    if (bytes != kAny)
    {
      if (uploaded != bytes)
        fprintf(stderr, "\n  uploaded %llu bytes, expected %llu", (unsigned long long)uploaded,
          (unsigned long long)bytes);
      check(uploaded == bytes, name, "uploaded bytes");
    }
    check(uploaded < all, name, "everything was uploaded again");
    State copy = state;
    Scene reference = build(d, copy);
    const Image expected = r.render(reference.world);
    reference.release(d);
    check(difference(image, expected) == 0, name, "differs from a scene built from scratch");
    last = image;
    printf(" OK\n");
  };

  const uint64_t tableBytes = (2 * 4 + 2) * sizeof(float) + 1024 * 11 * 2 * sizeof(float);
  const uint64_t voxelBytes = state.voxels.size() * sizeof(float);

  step("no change", false, 0, [] {});
  step("camera", true, 0,
    [&]
    {
      position[0] = 0.1f;
      anariSetParameter(d, r.camera, "position", ANARI_FLOAT32_VEC3, position);
      anariCommitParameters(d, r.camera);
    });
  step("vertex colors in place", true, 4 * 4 * sizeof(float),
    [&] { modify(d, scene.meshColors, [](float* c) { c[0] = 0, c[1] = 1, c[4] = 0, c[6] = 1; }); });
  step("positions in place", true, (4 * 3 + 6) * sizeof(float),
    [&] { modify(d, scene.meshPositions, [](float* p) { p[6] = -0.6f; }); });
  step("new index array", true, kAny,
    [&]
    {
      state.meshHalf = true;
      ANARIArray1D index = anariNewArray1D(d, state.halfIndex.data(), 0, 0, ANARI_UINT32_VEC3, 1);
      anariSetParameter(d, scene.mesh, "primitive.index", ANARI_ARRAY1D, &index);
      anariCommitParameters(d, scene.mesh);
      scene.own(index);
    });
  step("material color", true, 0,
    [&]
    {
      state.copyColor = { 0.2f, 0.9f, 0.9f };
      anariSetParameter(d, scene.copyMaterial, "color", ANARI_FLOAT32_VEC3, state.copyColor.data());
      anariCommitParameters(d, scene.copyMaterial);
    });
  step("vertex colors off", true, 0,
    [&]
    {
      state.meshVertexColors = false;
      setMeshColor(d, scene, state);
    });
  step("vertex colors on", true, 4 * 4 * sizeof(float),
    [&]
    {
      state.meshVertexColors = true;
      setMeshColor(d, scene, state);
    });
  step("sphere radii in place", true, 2 * (8 + 1) * sizeof(float),
    [&] { modify(d, scene.radii, [](float* v) { v[0] = 0.05f; }); });
  step("texels in place", true, 4 * 4 * sizeof(float),
    [&] { modify(d, scene.texels, [](float* t) { t[0] = 0, t[2] = 1; }); });
  step("primitive sampler array in place", true, 2 * 4 * sizeof(float),
    [&] { modify(d, scene.sampledColors, [](float* c) { c[0] = 1, c[1] = 0; }); });
  step("surface removed", true, 0,
    [&]
    {
      state.showSampled = false;
      setSurfaces(d, scene, state);
    });
  step("surface restored", true, 0,
    [&]
    {
      state.showSampled = true;
      setSurfaces(d, scene, state);
    });
  step("transfer function in place", true, tableBytes,
    [&] { modify(d, scene.transferOpacities, [](float* o) { o[1] = 0.2f; }); });
  step("voxels in place", true, voxelBytes + 2 * sizeof(float),
    [&]
    {
      modify(d, scene.voxels,
        [](float* v)
        {
          for (int i = 0; i < kVoxels * kVoxels * kVoxels; i++)
            v[i] = i % kVoxels < 2 ? 0.f : 1.f;
        });
    });
  step("field spacing", true, voxelBytes + 2 * sizeof(float),
    [&]
    {
      state.spacing = 0.1f;
      const float spacing[] = { state.spacing, state.spacing, state.spacing };
      anariSetParameter(d, scene.field, "spacing", ANARI_FLOAT32_VEC3, spacing);
      anariCommitParameters(d, scene.field);
    });
  step("no change again", false, 0, [] {});

  scene.release(d);
  anariRelease(d, r.camera);
  anariRelease(d, r.frame);
  anariRelease(d, renderer);
  anariRelease(d, d);
  anariUnloadLibrary(lib);
  printf("All buffer cache tests passed.\n");
  return 0;
}

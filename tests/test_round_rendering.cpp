// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0
#include "TestGpu.h"

#include <anari/anari.h>
#include <cassert>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

static void statusFunc(const void*, ANARIDevice, ANARIObject, ANARIDataType,
  ANARIStatusSeverity severity, ANARIStatusCode, const char* msg)
{
  if (severity <= ANARI_SEVERITY_WARNING)
    fprintf(stderr, "[%s] %s\n", severity == ANARI_SEVERITY_ERROR ? "ERROR" : "WARN", msg);
}

static const int kSize = 64;
static const float kPi = float(M_PI);

// The orthographic camera sees [-1, 1] on both axes, and frame rows run
// bottom up; these are the world coordinates of a pixel center and the pixel
// containing a world coordinate.
static float worldX(int x)
{
  return (x + 0.5f) / kSize * 2.f - 1.f;
}
static float worldY(int y)
{
  return (y + 0.5f) / kSize * 2.f - 1.f;
}
static int pixelX(float x)
{
  return int((x + 1.f) / 2.f * kSize);
}
static int pixelY(float y)
{
  return int((y + 1.f) / 2.f * kSize);
}

struct Round
{
  std::vector<float> centers;
  std::vector<float> radii;
  std::vector<uint32_t> index;
  std::vector<float> vertexColors;
  std::vector<float> primitiveColors;
  float radius = 0.f;
  std::vector<float> primitiveRadii;
  std::vector<uint8_t> vertexCaps;
  const char* caps = nullptr;
  const char* subtype = "sphere";
};

static ANARISurface roundSurface(ANARIDevice d, const Round& s)
{
  ANARIGeometry geom = anariNewGeometry(d, s.subtype);
  std::vector<ANARIObject> owned = { geom };
  auto array = [&](const char* name, const void* data, ANARIDataType type, size_t count)
  {
    ANARIArray1D a = anariNewArray1D(d, data, 0, 0, type, count);
    anariSetParameter(d, geom, name, ANARI_ARRAY1D, &a);
    owned.push_back(a);
  };
  array("vertex.position", s.centers.data(), ANARI_FLOAT32_VEC3, s.centers.size() / 3);
  if (!s.radii.empty())
    array("vertex.radius", s.radii.data(), ANARI_FLOAT32, s.radii.size());
  if (!s.index.empty())
  {
    const bool pairs = std::string(s.subtype) == "cylinder" || std::string(s.subtype) == "cone";
    array("primitive.index", s.index.data(), pairs ? ANARI_UINT32_VEC2 : ANARI_UINT32,
      s.index.size() / (pairs ? 2 : 1));
  }
  if (!s.primitiveRadii.empty())
    array("primitive.radius", s.primitiveRadii.data(), ANARI_FLOAT32, s.primitiveRadii.size());
  if (!s.vertexCaps.empty())
    array("vertex.cap", s.vertexCaps.data(), ANARI_UINT8, s.vertexCaps.size());
  if (s.caps)
    anariSetParameter(d, geom, "caps", ANARI_STRING, s.caps);
  if (!s.vertexColors.empty())
    array("vertex.color", s.vertexColors.data(), ANARI_FLOAT32_VEC4, s.vertexColors.size() / 4);
  if (!s.primitiveColors.empty())
    array("primitive.color", s.primitiveColors.data(), ANARI_FLOAT32_VEC4,
      s.primitiveColors.size() / 4);
  if (s.radius > 0.f)
    anariSetParameter(d, geom, "radius", ANARI_FLOAT32, &s.radius);
  anariCommitParameters(d, geom);

  ANARIMaterial mat = anariNewMaterial(d, "matte");
  owned.push_back(mat);
  if (!s.vertexColors.empty() || !s.primitiveColors.empty())
  {
    anariSetParameter(d, mat, "color", ANARI_STRING, "color");
  }
  else
  {
    float white[] = { 1, 1, 1 };
    anariSetParameter(d, mat, "color", ANARI_FLOAT32_VEC3, white);
  }
  anariCommitParameters(d, mat);
  ANARISurface surf = anariNewSurface(d);
  anariSetParameter(d, surf, "geometry", ANARI_GEOMETRY, &geom);
  anariSetParameter(d, surf, "material", ANARI_MATERIAL, &mat);
  anariCommitParameters(d, surf);
  for (ANARIObject o : owned)
    anariRelease(d, o);
  return surf;
}

struct View
{
  bool perspective = false;
  float position[3] = { 0, 0, 5 };
};

struct Image
{
  std::vector<uint8_t> color;
  std::vector<float> depth;
  const uint8_t* at(int x, int y) const { return &color[(y * kSize + x) * 4]; }
  float depthAt(int x, int y) const { return depth[y * kSize + x]; }
};

// Renders 'surf' with ambient light 'ambient' and, when 'irradiance' is
// positive, a directional light shining down -z; 'xfm' places it in an
// instance.
static Image render(ANARIDevice d, ANARISurface surf, const View& view, float ambient,
  float irradiance, const float* xfm = nullptr)
{
  ANARIWorld world = anariNewWorld(d);
  std::vector<ANARIObject> owned = { world };
  ANARIArray1D surfArr = anariNewArray1D(d, &surf, 0, 0, ANARI_SURFACE, 1);
  owned.push_back(surfArr);
  if (xfm)
  {
    ANARIGroup group = anariNewGroup(d);
    anariSetParameter(d, group, "surface", ANARI_ARRAY1D, &surfArr);
    anariCommitParameters(d, group);
    ANARIInstance inst = anariNewInstance(d, "transform");
    anariSetParameter(d, inst, "group", ANARI_GROUP, &group);
    anariSetParameter(d, inst, "transform", ANARI_FLOAT32_MAT4, xfm);
    anariCommitParameters(d, inst);
    ANARIArray1D instArr = anariNewArray1D(d, &inst, 0, 0, ANARI_INSTANCE, 1);
    anariSetParameter(d, world, "instance", ANARI_ARRAY1D, &instArr);
    owned.insert(owned.end(), { group, inst, instArr });
  }
  else
  {
    anariSetParameter(d, world, "surface", ANARI_ARRAY1D, &surfArr);
  }
  if (irradiance > 0.f)
  {
    ANARILight light = anariNewLight(d, "directional");
    float dir[] = { 0, 0, -1 };
    anariSetParameter(d, light, "direction", ANARI_FLOAT32_VEC3, dir);
    anariSetParameter(d, light, "irradiance", ANARI_FLOAT32, &irradiance);
    anariCommitParameters(d, light);
    ANARIArray1D lightArr = anariNewArray1D(d, &light, 0, 0, ANARI_LIGHT, 1);
    anariSetParameter(d, world, "light", ANARI_ARRAY1D, &lightArr);
    owned.insert(owned.end(), { light, lightArr });
  }
  anariCommitParameters(d, world);

  ANARICamera cam = anariNewCamera(d, view.perspective ? "perspective" : "orthographic");
  float dir[] = { 0, 0, -1 }, up[] = { 0, 1, 0 }, height = 2.f, fovy = kPi / 2.f;
  anariSetParameter(d, cam, "position", ANARI_FLOAT32_VEC3, view.position);
  anariSetParameter(d, cam, "direction", ANARI_FLOAT32_VEC3, dir);
  anariSetParameter(d, cam, "up", ANARI_FLOAT32_VEC3, up);
  if (view.perspective)
    anariSetParameter(d, cam, "fovy", ANARI_FLOAT32, &fovy);
  else
    anariSetParameter(d, cam, "height", ANARI_FLOAT32, &height);
  anariCommitParameters(d, cam);
  ANARIRenderer renderer = anariNewRenderer(d, "default");
  float bg[] = { 0, 0, 0, 1 };
  anariSetParameter(d, renderer, "background", ANARI_FLOAT32_VEC4, bg);
  anariSetParameter(d, renderer, "ambientRadiance", ANARI_FLOAT32, &ambient);
  anariCommitParameters(d, renderer);
  ANARIFrame frame = anariNewFrame(d);
  uint32_t size[] = { kSize, kSize };
  ANARIDataType colorType = ANARI_UFIXED8_VEC4, depthType = ANARI_FLOAT32;
  anariSetParameter(d, frame, "size", ANARI_UINT32_VEC2, size);
  anariSetParameter(d, frame, "channel.color", ANARI_DATA_TYPE, &colorType);
  anariSetParameter(d, frame, "channel.depth", ANARI_DATA_TYPE, &depthType);
  anariSetParameter(d, frame, "renderer", ANARI_RENDERER, &renderer);
  anariSetParameter(d, frame, "camera", ANARI_CAMERA, &cam);
  anariSetParameter(d, frame, "world", ANARI_WORLD, &world);
  anariCommitParameters(d, frame);
  anariRenderFrame(d, frame);
  anariFrameReady(d, frame, ANARI_WAIT);

  Image image;
  uint32_t w, h;
  ANARIDataType type;
  const uint8_t* px = (const uint8_t*)anariMapFrame(d, frame, "channel.color", &w, &h, &type);
  assert(px && w == kSize && h == kSize);
  image.color.assign(px, px + kSize * kSize * 4);
  anariUnmapFrame(d, frame, "channel.color");
  const float* depth = (const float*)anariMapFrame(d, frame, "channel.depth", &w, &h, &type);
  assert(depth && w == kSize && h == kSize);
  image.depth.assign(depth, depth + kSize * kSize);
  anariUnmapFrame(d, frame, "channel.depth");

  owned.insert(owned.end(), { frame, renderer, cam });
  for (ANARIObject o : owned)
    anariRelease(d, o);
  anariRelease(d, surf);
  return image;
}

static bool is(const uint8_t* p, float r, float g, float b, int tolerance = 3)
{
  auto ok = [&](uint8_t v, float e)
  { return std::abs(int(v) - int(std::lround(std::fmin(e, 1.f) * 255.f))) <= tolerance; };
  bool result = ok(p[0], r) && ok(p[1], g) && ok(p[2], b);
  if (!result)
    fprintf(
      stderr, "\n    got (%d, %d, %d), expected (%.3f, %.3f, %.3f)", p[0], p[1], p[2], r, g, b);
  return result;
}

static bool gray(const uint8_t* p, float v, int tolerance = 3)
{
  return is(p, v, v, v, tolerance);
}

static bool near(float got, float expected, float tolerance)
{
  if (std::abs(got - expected) <= tolerance)
    return true;
  fprintf(stderr, "\n    got depth %.5f, expected %.5f", got, expected);
  return false;
}

static void check(bool ok, const char* what)
{
  if (!ok)
  {
    fprintf(stderr, "\n  FAILED: %s\n", what);
    exit(1);
  }
}

// A sphere of radius 0.5 at the origin, seen from z = 5: its silhouette, and
// the distance to the surface 5 - sqrt(r^2 - x^2 - y^2).
static void test_sphere_coverage_and_depth(ANARIDevice d)
{
  printf("  test_sphere_coverage_and_depth...");
  Image image = render(d, roundSurface(d, { { 0, 0, 0 }, { 0.5f } }), View(), 1.f, 0.f);
  for (int y = 0; y < kSize; y += 3)
  {
    for (int x = 0; x < kSize; x += 3)
    {
      const float r2 = worldX(x) * worldX(x) + worldY(y) * worldY(y);
      if (std::abs(std::sqrt(r2) - 0.5f) < 0.04f)
        continue;
      if (r2 < 0.25f)
      {
        check(gray(image.at(x, y), 1.f), "inside the silhouette is the sphere's color");
        check(near(image.depthAt(x, y), 5.f - std::sqrt(0.25f - r2), 1e-3f),
          "depth is the distance to the surface");
      }
      else
      {
        check(gray(image.at(x, y), 0.f), "outside the silhouette is the background");
      }
    }
  }
  printf(" OK\n");
}

// Lit head-on with an irradiance of pi and no ambient light, a white matte
// sphere reflects the cosine between its normal and the light: n.z.
static void test_sphere_normals(ANARIDevice d)
{
  printf("  test_sphere_normals...");
  Image image = render(d, roundSurface(d, { { 0, 0, 0 }, { 0.5f } }), View(), 0.f, kPi);
  for (float x : { 0.f, 0.2f, 0.3f, 0.4f })
  {
    const int px = pixelX(x), py = pixelY(0.f);
    const float wx = worldX(px), wy = worldY(py);
    const float nz = std::sqrt(0.25f - wx * wx - wy * wy) / 0.5f;
    check(gray(image.at(px, py), nz), "a sphere's normal points away from its center");
  }
  printf(" OK\n");
}

// Indexed spheres take vertex colors through the index and primitive colors in
// index order; an unreferenced vertex draws nothing.
static void test_sphere_colors(ANARIDevice d)
{
  printf("  test_sphere_colors...");
  Round s;
  s.centers = { -0.5f, 0, 0, 0.5f, 0, 0, 0, 0.6f, 0 };
  s.radii = { 0.3f, 0.3f, 0.3f };
  s.index = { 1, 0 };
  s.vertexColors = { 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1, 1 };
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  check(is(image.at(pixelX(-0.5f), pixelY(0.f)), 1, 0, 0), "the left sphere has its vertex's red");
  check(
    is(image.at(pixelX(0.5f), pixelY(0.f)), 0, 1, 0), "the right sphere has its vertex's green");
  check(gray(image.at(pixelX(0.f), pixelY(0.6f)), 0.f), "the unreferenced vertex draws nothing");

  s.vertexColors.clear();
  s.primitiveColors = { 0, 0, 1, 1, 1, 1, 0, 1 };
  image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  check(is(image.at(pixelX(0.5f), pixelY(0.f)), 0, 0, 1),
    "the first sphere has the first primitive color");
  check(is(image.at(pixelX(-0.5f), pixelY(0.f)), 1, 1, 0),
    "the second sphere has the second primitive color");
  printf(" OK\n");
}

static void test_sphere_global_radius(ANARIDevice d)
{
  printf("  test_sphere_global_radius...");
  Round s;
  s.centers = { 0, 0, 0 };
  s.radius = 0.25f;
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  check(gray(image.at(pixelX(0.2f), pixelY(0.f)), 1.f), "inside the global radius is covered");
  check(gray(image.at(pixelX(0.3f), pixelY(0.f)), 0.f), "outside the global radius is not");
  printf(" OK\n");
}

// From the center of a sphere of radius 2, every ray hits its inside wall 2
// away.
static void test_camera_inside_sphere(ANARIDevice d)
{
  printf("  test_camera_inside_sphere...");
  View view;
  view.perspective = true;
  view.position[2] = 0.f;
  Image image = render(d, roundSurface(d, { { 0, 0, 0 }, { 2.f } }), view, 1.f, 0.f);
  for (int y = 0; y < kSize; y += 7)
  {
    for (int x = 0; x < kSize; x += 7)
    {
      check(gray(image.at(x, y), 1.f), "the inside wall covers the frame");
      check(near(image.depthAt(x, y), 2.f, 1e-3f), "the inside wall is a radius away");
    }
  }
  printf(" OK\n");
}

// An instance that doubles x stretches the sphere into an ellipsoid.
static void test_scaled_instance(ANARIDevice d)
{
  printf("  test_scaled_instance...");
  const float xfm[] = { 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1 };
  Image image = render(d, roundSurface(d, { { 0, 0, 0 }, { 0.4f } }), View(), 1.f, 0.f, xfm);
  check(gray(image.at(pixelX(0.7f), pixelY(0.f)), 1.f), "the sphere stretches along x");
  check(gray(image.at(pixelX(0.f), pixelY(0.5f)), 0.f), "but not along y");
  const int px = pixelX(0.5f), py = pixelY(0.f);
  const float u = worldX(px) / 2.f, v = worldY(py);
  check(near(image.depthAt(px, py), 5.f - std::sqrt(0.16f - u * u - v * v), 1e-3f),
    "depth follows the stretched surface");
  printf(" OK\n");
}

// A cylinder along x of radius 0.3, from the side: covered between its ends
// and within its radius, 5 - sqrt(r^2 - y^2) away.
static void test_cylinder_side(ANARIDevice d)
{
  printf("  test_cylinder_side...");
  Round s;
  s.subtype = "cylinder";
  s.centers = { -0.6f, 0, 0, 0.6f, 0, 0 };
  s.radius = 0.3f;
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  for (float y : { 0.f, 0.1f, 0.25f })
  {
    const int px = pixelX(0.f), py = pixelY(y);
    const float wy = worldY(py);
    check(gray(image.at(px, py), 1.f), "within the radius is covered");
    check(near(image.depthAt(px, py), 5.f - std::sqrt(0.09f - wy * wy), 1e-3f),
      "depth follows the round side");
  }
  check(gray(image.at(pixelX(0.f), pixelY(0.4f)), 0.f), "outside the radius is not");
  check(gray(image.at(pixelX(0.8f), pixelY(0.f)), 0.f), "past the end is not");
  printf(" OK\n");
}

// Looking straight down the bore of a cylinder from z = 0 (p1) to z = -1 (p0):
// parallel rays inside it never meet its side, so only its caps show.
static void test_cylinder_caps(ANARIDevice d)
{
  printf("  test_cylinder_caps...");
  struct Case
  {
    const char* caps;
    std::vector<uint8_t> vertexCaps;
    float depth;
  };
  const Case cases[] = { { "none", {}, -1.f }, { "second", {}, 5.f }, { "first", {}, 6.f },
    { "both", {}, 5.f }, { nullptr, { 1, 0 }, 6.f }, { "both", { 0, 0 }, -1.f } };
  for (const Case& c : cases)
  {
    Round s;
    s.subtype = "cylinder";
    s.centers = { 0, 0, -1, 0, 0, 0 };
    s.radius = 0.5f;
    s.caps = c.caps;
    s.vertexCaps = c.vertexCaps;
    Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
    const int px = pixelX(0.1f), py = pixelY(0.1f);
    if (c.depth < 0.f)
    {
      check(gray(image.at(px, py), 0.f), "an open bore shows the background");
    }
    else
    {
      check(gray(image.at(px, py), 1.f), "a cap closes the bore");
      check(near(image.depthAt(px, py), c.depth, 1e-3f), "the cap sits at its end");
    }
  }
  printf(" OK\n");
}

// Two cylinders with their own radii.
static void test_cylinder_primitive_radius(ANARIDevice d)
{
  printf("  test_cylinder_primitive_radius...");
  Round s;
  s.subtype = "cylinder";
  s.centers = { -0.8f, 0.5f, 0, 0.8f, 0.5f, 0, -0.8f, -0.5f, 0, 0.8f, -0.5f, 0 };
  s.primitiveRadii = { 0.1f, 0.3f };
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  check(gray(image.at(pixelX(0.f), pixelY(0.5f + 0.2f)), 0.f), "the first cylinder is thin");
  check(gray(image.at(pixelX(0.f), pixelY(-0.5f + 0.2f)), 1.f), "the second is thick");
  printf(" OK\n");
}

// A cone from a base of radius 0.5 at z = -1 to its apex at the origin, seen
// from above: its side is at z = -2 rho.
static void test_cone(ANARIDevice d)
{
  printf("  test_cone...");
  Round s;
  s.subtype = "cone";
  s.centers = { 0, 0, -1, 0, 0, 0 };
  s.radii = { 0.5f, 0.f };
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  for (float x : { 0.1f, 0.2f, 0.4f })
  {
    const int px = pixelX(x), py = pixelY(0.f);
    const float rho = std::hypot(worldX(px), worldY(py));
    check(gray(image.at(px, py), 1.f), "the cone covers its base's disc");
    check(near(image.depthAt(px, py), 5.f + 2.f * rho, 1e-3f), "depth follows the sloped side");
  }
  check(gray(image.at(pixelX(0.6f), pixelY(0.f)), 0.f), "outside the base is not covered");
  printf(" OK\n");
}

// A curve segment is round at its ends, unlike a cylinder.
static void test_curve(ANARIDevice d)
{
  printf("  test_curve...");
  Round s;
  s.subtype = "curve";
  s.centers = { -0.5f, 0, 0, 0.5f, 0, 0 };
  s.radius = 0.2f;
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  const int px = pixelX(0.6f), py = pixelY(0.f);
  const float x = worldX(px) - 0.5f, y = worldY(py);
  check(gray(image.at(px, py), 1.f), "the end is rounded");
  check(near(image.depthAt(px, py), 5.f - std::sqrt(0.04f - x * x - y * y), 1e-3f),
    "the end is a sphere");
  check(gray(image.at(pixelX(0.75f), pixelY(0.f)), 0.f), "the end stops at the radius");
  printf(" OK\n");
}

// Vertex colors blend along a cylinder.
static void test_cylinder_colors(ANARIDevice d)
{
  printf("  test_cylinder_colors...");
  Round s;
  s.subtype = "cylinder";
  s.centers = { -0.6f, 0, 0, 0.6f, 0, 0 };
  s.radius = 0.3f;
  s.vertexColors = { 1, 0, 0, 1, 0, 1, 0, 1 };
  Image image = render(d, roundSurface(d, s), View(), 1.f, 0.f);
  const int px = pixelX(0.f);
  const float u = (worldX(px) + 0.6f) / 1.2f;
  check(is(image.at(px, pixelY(0.f)), 1.f - u, u, 0.f), "the middle is halfway between the ends");
  check(is(image.at(pixelX(-0.55f), pixelY(0.f)), 1.f, 0.f, 0.f, 12), "the first end is red");
  printf(" OK\n");
}

int main()
{
  printf("=== Round Geometry Rendering Tests ===\n");
  ANARILibrary lib = anariLoadLibrary("webgpu", statusFunc, nullptr);
  assert(lib);
  ANARIDevice d = anariNewDevice(lib, "default");
  assert(d);
  skipWithoutGpu(d);
  test_sphere_coverage_and_depth(d);
  test_sphere_normals(d);
  test_sphere_colors(d);
  test_sphere_global_radius(d);
  test_camera_inside_sphere(d);
  test_scaled_instance(d);
  test_cylinder_side(d);
  test_cylinder_caps(d);
  test_cylinder_primitive_radius(d);
  test_cone(d);
  test_curve(d);
  test_cylinder_colors(d);
  anariRelease(d, d);
  anariUnloadLibrary(lib);
  printf("All round geometry rendering tests passed.\n");
  return 0;
}

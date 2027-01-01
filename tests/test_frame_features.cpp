// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "TestScene.h"

using namespace test;

namespace
{

struct Completion
{
  int calls{ 0 };
  ANARIDevice device{ nullptr };
  ANARIFrame frame{ nullptr };
  ANARIArray1D array{ nullptr };
  const void* mappedArray{ nullptr };
  const void* mappedFrame{ nullptr };
  uint32_t mappedWidth{ 0 };
  int duration{ 0 };
};

void onFrameCompletion(const void* user, ANARIDevice device, ANARIFrame frame)
{
  auto* completion = const_cast<Completion*>(static_cast<const Completion*>(user));
  completion->calls++;
  completion->device = device;
  completion->frame = frame;
  if (!completion->array)
    return;
  // The callback may call the device: map an array of the scene, and query and map its frame.
  completion->mappedArray = anariMapArray(device, completion->array);
  anariUnmapArray(device, completion->array);
  float duration = 0.f;
  completion->duration = anariGetProperty(
    device, frame, "duration", ANARI_FLOAT32, &duration, sizeof(duration), ANARI_WAIT);
  uint32_t height = 0;
  ANARIDataType type = ANARI_UNKNOWN;
  completion->mappedFrame =
    anariMapFrame(device, frame, "channel.color", &completion->mappedWidth, &height, &type);
  anariUnmapFrame(device, frame, "channel.color");
}

anari::Surface whiteRectangle(anari::Device d, float x0, float y0, float x1, float y1)
{
  return surface(d, rectangle(d, x0, y0, x1, y1, 0.f), matte(d, float3(1.f)));
}

void testCompletionCallback(Device& d)
{
  printf("  test_completion_callback...");
  assert(d.hasExtension("ANARI_KHR_FRAME_COMPLETION_CALLBACK"));
  anari::Frame f = frame(d, world(d, {}), orthographicCamera(d), renderer(d));
  Completion completion;
  ANARIFrameCompletionCallback callback = onFrameCompletion;
  anariSetParameter(d, f, "frameCompletionCallback", ANARI_FRAME_COMPLETION_CALLBACK, &callback);
  anariSetParameter(d, f, "frameCompletionCallbackUserData", ANARI_VOID_POINTER, &completion);
  anari::commitParameters(d, f);
  render(d, f);
  assert(completion.calls == 1 && completion.device == d.device && completion.frame == f);
  render(d, f);
  assert(completion.calls == 2);

  const float3 positions[] = { { 0.f, 0.f, 0.f }, { 1.f, 0.f, 0.f }, { 0.f, 1.f, 0.f } };
  anari::Array1D shared = anariNewArray1D(d, positions, nullptr, nullptr, ANARI_FLOAT32_VEC3, 3);
  anari::Geometry triangle = anari::newObject<anari::Geometry>(d, "triangle");
  anari::setParameter(d, triangle, "vertex.position", shared);
  anari::commitParameters(d, triangle);
  anari::setAndReleaseParameter(
    d, f, "world", world(d, { surface(d, triangle, matte(d, float3(1.f))) }));
  anari::commitParameters(d, f);
  completion.array = shared;
  render(d, f);
  assert(completion.calls == 3 && completion.mappedArray == positions);
  assert(completion.duration == 1 && completion.mappedFrame && completion.mappedWidth == 64);
  completion.array = nullptr;
  anari::release(d, shared);

  anari::unsetParameter(d, f, "frameCompletionCallback");
  anari::commitParameters(d, f);
  render(d, f);
  assert(completion.calls == 3);
  anari::release(d, f);
  printf(" PASSED\n");
}

// A 2x2 image: red and green on the bottom row, blue and white on the top row.
anari::Renderer imageRenderer(anari::Device d)
{
  const float4 texels[] = { { 1.f, 0.f, 0.f, 1.f }, { 0.f, 1.f, 0.f, 1.f }, { 0.f, 0.f, 1.f, 1.f },
    { 1.f, 1.f, 1.f, 0.5f } };
  anari::Renderer r = renderer(d);
  anari::setParameterArray2D(d, r, "background", texels, 2, 2);
  anari::commitParameters(d, r);
  return r;
}

void testBackgroundImage(Device& d)
{
  printf("  test_background_image...");
  assert(d.hasExtension("ANARI_KHR_RENDERER_BACKGROUND_IMAGE"));
  anari::Frame f = frame(d, world(d, { whiteRectangle(d, -0.25f, -0.25f, 0.25f, 0.25f) }),
    orthographicCamera(d), imageRenderer(d));
  const Image image = render(d, f);
  const uint32_t last = image.width - 1;
  assert(near(image.at(0, 0), float4(1.f, 0.f, 0.f, 1.f)));
  assert(near(image.at(last, 0), float4(0.f, 1.f, 0.f, 1.f)));
  assert(near(image.at(0, last), float4(0.f, 0.f, 1.f, 1.f)));
  assert(near(image.at(last, last), float4(1.f, 1.f, 1.f, 0.5f)));
  const float4 left = image.at(0, image.height / 2);
  assert(near(left, float4(0.5f, 0.f, 0.5f, 1.f), 0.03f));
  const float4 center = image.at(image.width / 2, image.height / 2);
  assert(
    center.x > 0.5f && near(center.x, center.y) && near(center.y, center.z) && near(center.w, 1.f));

  anari::Renderer plain = renderer(d, float4(0.f, 0.f, 1.f, 1.f));
  anari::setAndReleaseParameter(d, f, "renderer", plain);
  anari::commitParameters(d, f);
  assert(near(render(d, f).at(0, 0), float4(0.f, 0.f, 1.f, 1.f)));
  anari::release(d, f);
  printf(" PASSED\n");
}

size_t partlyCovered(const Image& image)
{
  size_t count = 0;
  for (const float4& c : image.color)
    count += c.x > 0.05f && c.x < 0.65f ? 1 : 0;
  return count;
}

void testAccumulation(Device& d)
{
  printf("  test_accumulation...");
  assert(d.hasExtension("ANARI_KHR_FRAME_ACCUMULATION"));
  // The edges of this rectangle cross pixels, so they alias without accumulation.
  auto scene = [&]() { return world(d, { whiteRectangle(d, -0.51f, -0.49f, 0.47f, 0.53f) }); };
  anari::Frame single = frame(d, scene(), orthographicCamera(d), renderer(d));
  const Image reference = render(d, single);
  assert(partlyCovered(reference) == 0);

  anari::Frame f = frame(d, scene(), orthographicCamera(d), renderer(d));
  anari::setParameter(d, f, "accumulation", true);
  anari::commitParameters(d, f);
  Image image = render(d, f);
  for (size_t i = 0; i < image.color.size(); i++)
    assert(near(image.color[i], reference.color[i], 1e-4f));
  for (int i = 1; i < 16; i++)
    image = render(d, f);
  assert(partlyCovered(image) > 50);
  const uint32_t c = image.width / 2;
  assert(near(image.at(c, c), reference.at(c, c), 1e-3f));
  assert(near(image.at(1, 1), float4(0.f, 0.f, 0.f, 1.f), 1e-3f));

  // A commit anywhere in the scene starts the accumulation again.
  anari::Renderer blue = renderer(d, float4(0.f, 0.f, 1.f, 1.f));
  anari::setAndReleaseParameter(d, f, "renderer", blue);
  anari::commitParameters(d, f);
  image = render(d, f);
  assert(partlyCovered(image) == 0 && near(image.at(1, 1), float4(0.f, 0.f, 1.f, 1.f), 1e-3f));

  anari::release(d, single);
  anari::release(d, f);
  printf(" PASSED\n");
}

}

int main()
{
  printf("=== Frame Feature Tests ===\n");
  Device d;
  testCompletionCallback(d);
  testBackgroundImage(d);
  testAccumulation(d);
  printf("All frame feature tests passed.\n");
  return 0;
}

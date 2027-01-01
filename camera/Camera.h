// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "../Object.h"
#include <optional>

namespace anari_webgpu
{

struct Camera : public Object
{
  Camera(WebGPUDeviceGlobalState* s);
  ~Camera() override = default;
  static Camera* createInstance(std::string_view type, WebGPUDeviceGlobalState* state);

  void commitParameters() override;

  float3 position() const;
  float3 direction() const;
  float3 up() const;
  mat4 viewMatrix() const;
  virtual mat4 projectionMatrix(float frameAspect, float near, float far) const;
  virtual bool orthographic() const;

protected:
  mat4 imageRegionMatrix() const;

  float3 m_position{ 0.f, 0.f, 0.f };
  float3 m_direction{ 0.f, 0.f, -1.f };
  float3 m_up{ 0.f, 1.f, 0.f };
  float4 m_imageRegion{ 0.f, 0.f, 1.f, 1.f };
};

struct PerspectiveCamera : public Camera
{
  PerspectiveCamera(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  float fovy() const;
  float aspect(float frameAspect) const;
  mat4 projectionMatrix(float frameAspect, float near, float far) const override;
  bool isValid() const override;

private:
  float m_fovy{ M_PI / 3.f };
  std::optional<float> m_aspect;
};

// Sees every direction around its position, laid out as a longitude and latitude image whose
// center is 'direction'. A frame renders it as the six faces of a cube.
struct OmnidirectionalCamera : public Camera
{
  OmnidirectionalCamera(WebGPUDeviceGlobalState* s);
  bool isValid() const override;

  // The direction seen at a point of the image, which spans [0, 1] from its lower left corner.
  float3 directionAt(float2 image) const;
  mat4 faceView(int face) const;
  // The face that shows a direction, and where on it, in [0, 1] from its lower left corner.
  int faceAt(float3 direction, float2& at) const;

private:
  void axes(float3& forward, float3& right, float3& up) const;
};

struct OrthographicCamera : public Camera
{
  OrthographicCamera(WebGPUDeviceGlobalState* s);
  void commitParameters() override;
  mat4 projectionMatrix(float frameAspect, float near, float far) const override;
  bool orthographic() const override;
  bool isValid() const override;

private:
  float m_height{ 1.f };
  std::optional<float> m_aspect;
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Camera*, ANARI_CAMERA);

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "Camera.h"
#include <cmath>

namespace anari_webgpu
{

// Camera /////////////////////////////////////////////////////////////////////

Camera::Camera(WebGPUDeviceGlobalState* s)
  : Object(ANARI_CAMERA, s)
{
}

Camera* Camera::createInstance(std::string_view type, WebGPUDeviceGlobalState* s)
{
  if (type == "perspective")
    return new PerspectiveCamera(s);
  if (type == "orthographic")
    return new OrthographicCamera(s);
  if (type == "omnidirectional")
    return new OmnidirectionalCamera(s);
  return (Camera*)new UnknownObject(ANARI_CAMERA, s);
}

void Camera::commitParameters()
{
  m_position = getParam<float3>("position", float3(0.f, 0.f, 0.f));
  m_direction = getParam<float3>("direction", float3(0.f, 0.f, -1.f));
  m_up = getParam<float3>("up", float3(0.f, 1.f, 0.f));
  m_imageRegion = float4(0.f, 0.f, 1.f, 1.f);
  getParam("imageRegion", ANARI_FLOAT32_BOX2, &m_imageRegion);
}

float3 Camera::position() const
{
  return m_position;
}

float3 Camera::direction() const
{
  return m_direction;
}

float3 Camera::up() const
{
  return m_up;
}

mat4 Camera::viewMatrix() const
{
  const float3 f = linalg::normalize(m_direction);
  const float3 s = linalg::normalize(linalg::cross(f, m_up));
  const float3 u = linalg::cross(s, f);

  mat4 view;
  view[0] = { s.x, u.x, -f.x, 0.f };
  view[1] = { s.y, u.y, -f.y, 0.f };
  view[2] = { s.z, u.z, -f.z, 0.f };
  view[3] = { -linalg::dot(s, m_position), -linalg::dot(u, m_position), linalg::dot(f, m_position),
    1.f };
  return view;
}

mat4 Camera::projectionMatrix(float, float, float) const
{
  return linalg::identity;
}

bool Camera::orthographic() const
{
  return false;
}

mat4 Camera::imageRegionMatrix() const
{
  const float4 r = m_imageRegion;
  const float sx = 1.f / (r.z - r.x);
  const float sy = 1.f / (r.w - r.y);
  mat4 region = linalg::identity;
  region[0][0] = sx;
  region[1][1] = sy;
  region[3][0] = (1.f - r.x - r.z) * sx;
  region[3][1] = (1.f - r.y - r.w) * sy;
  return region;
}

// PerspectiveCamera //////////////////////////////////////////////////////////

PerspectiveCamera::PerspectiveCamera(WebGPUDeviceGlobalState* s)
  : Camera(s)
{
}

void PerspectiveCamera::commitParameters()
{
  Camera::commitParameters();
  m_fovy = getParam<float>("fovy", static_cast<float>(M_PI / 3.0));
  if (hasParam("aspect", ANARI_FLOAT32))
    m_aspect = getParam<float>("aspect", 1.f);
  else
    m_aspect.reset();
}

float PerspectiveCamera::fovy() const
{
  return m_fovy;
}

float PerspectiveCamera::aspect(float frameAspect) const
{
  return m_aspect.value_or(frameAspect);
}

mat4 PerspectiveCamera::projectionMatrix(float frameAspect, float near, float far) const
{
  const float th = std::tan(m_fovy / 2.f);
  mat4 proj;
  proj[0] = { 1.f / (aspect(frameAspect) * th), 0.f, 0.f, 0.f };
  proj[1] = { 0.f, 1.f / th, 0.f, 0.f };
  proj[2] = { 0.f, 0.f, far / (near - far), -1.f };
  proj[3] = { 0.f, 0.f, (far * near) / (near - far), 0.f };
  return linalg::mul(imageRegionMatrix(), proj);
}

bool PerspectiveCamera::isValid() const
{
  return true;
}

// OmnidirectionalCamera //////////////////////////////////////////////////////

OmnidirectionalCamera::OmnidirectionalCamera(WebGPUDeviceGlobalState* s)
  : Camera(s)
{
}

bool OmnidirectionalCamera::isValid() const
{
  return linalg::length(linalg::cross(m_direction, m_up)) > 0.f;
}

void OmnidirectionalCamera::axes(float3& forward, float3& right, float3& up) const
{
  forward = linalg::normalize(m_direction);
  right = linalg::normalize(linalg::cross(forward, m_up));
  up = linalg::cross(right, forward);
}

float3 OmnidirectionalCamera::directionAt(float2 image) const
{
  float3 forward, right, up;
  axes(forward, right, up);
  const float2 at(m_imageRegion.x + image.x * (m_imageRegion.z - m_imageRegion.x),
    m_imageRegion.y + image.y * (m_imageRegion.w - m_imageRegion.y));
  const float longitude = (at.x - 0.5f) * 2.f * float(M_PI);
  const float latitude = (at.y - 0.5f) * float(M_PI);
  return std::cos(latitude) * (std::cos(longitude) * forward + std::sin(longitude) * right) +
    std::sin(latitude) * up;
}

static void faceAxes(
  int face, const float3& forward, const float3& right, const float3& up, float3& f, float3& u)
{
  const float3 fs[6] = { forward, -forward, right, -right, up, -up };
  const float3 us[6] = { up, up, up, up, -forward, forward };
  f = fs[face];
  u = us[face];
}

mat4 OmnidirectionalCamera::faceView(int face) const
{
  float3 forward, right, up, f, u;
  axes(forward, right, up);
  faceAxes(face, forward, right, up, f, u);
  const float3 s = linalg::cross(f, u);
  mat4 view;
  view[0] = { s.x, u.x, -f.x, 0.f };
  view[1] = { s.y, u.y, -f.y, 0.f };
  view[2] = { s.z, u.z, -f.z, 0.f };
  view[3] = { -linalg::dot(s, m_position), -linalg::dot(u, m_position), linalg::dot(f, m_position),
    1.f };
  return view;
}

int OmnidirectionalCamera::faceAt(float3 direction, float2& at) const
{
  float3 forward, right, up, f, u;
  axes(forward, right, up);
  int face = 0;
  float best = -1.f;
  for (int i = 0; i < 6; i++)
  {
    faceAxes(i, forward, right, up, f, u);
    const float along = linalg::dot(direction, f);
    if (along > best)
    {
      best = along;
      face = i;
    }
  }
  faceAxes(face, forward, right, up, f, u);
  const float3 s = linalg::cross(f, u);
  at = float2(linalg::dot(direction, s), linalg::dot(direction, u)) / best * 0.5f + 0.5f;
  return face;
}

// OrthographicCamera /////////////////////////////////////////////////////////

OrthographicCamera::OrthographicCamera(WebGPUDeviceGlobalState* s)
  : Camera(s)
{
}

void OrthographicCamera::commitParameters()
{
  Camera::commitParameters();
  m_height = getParam<float>("height", 1.f);
  if (hasParam("aspect", ANARI_FLOAT32))
    m_aspect = getParam<float>("aspect", 1.f);
  else
    m_aspect.reset();
}

mat4 OrthographicCamera::projectionMatrix(float frameAspect, float near, float far) const
{
  const float width = m_height * m_aspect.value_or(frameAspect);
  mat4 proj;
  proj[0] = { 2.f / width, 0.f, 0.f, 0.f };
  proj[1] = { 0.f, 2.f / m_height, 0.f, 0.f };
  proj[2] = { 0.f, 0.f, 1.f / (near - far), 0.f };
  proj[3] = { 0.f, 0.f, near / (near - far), 1.f };
  return linalg::mul(imageRegionMatrix(), proj);
}

bool OrthographicCamera::orthographic() const
{
  return true;
}

bool OrthographicCamera::isValid() const
{
  return m_height > 0.f;
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Camera*);

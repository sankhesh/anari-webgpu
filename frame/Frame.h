// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#pragma once

#include "camera/Camera.h"
#include "material/Material.h"
#include "renderer/Renderer.h"
#include "world/World.h"
// helium
#include "SlangKitCompiler.h"
#include "SlangKitParameters.h"
#include "helium/BaseFrame.h"
// webgpu
#include <webgpu/webgpu.h>
// std
#include <map>
#include <memory>
#include <set>
#include <string>
#include <vector>

namespace anari_webgpu
{

struct Frame : public helium::BaseFrame
{
  Frame(WebGPUDeviceGlobalState* s);
  ~Frame() override;

  bool isValid() const override;

  WebGPUDeviceGlobalState* deviceState() const;

  bool getProperty(const std::string_view& name, ANARIDataType type, void* ptr, uint64_t size,
    uint32_t flags) override;

  void commitParameters() override;
  void finalize() override;

  void renderFrame() override;

  void* map(
    std::string_view channel, uint32_t* width, uint32_t* height, ANARIDataType* pixelType) override;
  void unmap(std::string_view channel) override;
  int frameReady(ANARIWaitMask m) override;
  void discard() override;

  bool ready() const;
  void wait();

  // --- Shared resource access ---
  WGPUBuffer colorStorageBuffer() const { return m_colorStorageBuf; }
  WGPUBuffer depthStorageBuffer() const { return m_depthStorageBuf; }

private:
  void initComputeResources();
  void initPipelines();
  void releaseFrameBuffers();
  void releasePipelines();
  void cleanupComputeResources();
  WGPUShaderModule createBuiltinShader(WGPUDevice device, const char* name);

  struct SlangPipelines
  {
    bool valid{ false };
    WGPUShaderModule shader{ nullptr };
    WGPUComputePipeline color{ nullptr };
    WGPUComputePipeline depth{ nullptr };
    slangkit::BindingPlan plan;
    std::vector<WGPUBindGroupLayout> blockLayouts;
    std::vector<WGPUBindGroupLayout> emptyLayouts;
  };
  struct SlangBindGroups
  {
    std::vector<std::pair<uint32_t, WGPUBindGroup>> groups;
    std::vector<WGPUBuffer> buffers;
  };
  const SlangPipelines* slangPipelines(WGPUDevice device, const char* shader,
    WGPUBindGroupLayout group0, const char* colorEntryPoint, const char* depthEntryPoint,
    const SlangOverride& slangOverride);
  std::vector<uint8_t> packSlangParameters(
    const slangkit::BindingPlan::Block& block, const SlangOverride& slangOverride);
  SlangBindGroups makeSlangBindGroups(WGPUDevice device, WGPUQueue queue, const SlangPipelines* p,
    const SlangOverride& slangOverride);
  void reportOnce(ANARIStatusSeverity severity, const std::string& message);
  WGPUBuffer uniformBuffer(const void* data, uint64_t size);
  void writeSample(int x, int y, const PixelSample& s);
  void writeChannels(int x, int y, const PixelSample& s);
  void clearChannels();
  uint32_t auxMask() const;
  uint32_t outputIndex(int x, int y) const;

  struct View
  {
    mat4 view{ linalg::identity };
    mat4 projection{ linalg::identity };
    float3 eye{ 0.f, 0.f, 0.f };
    bool orthographic{ false };
  };

  void render();
  void renderView(const float4& background, const std::vector<float4>* backgroundImage);
  void renderOmnidirectional(const OmnidirectionalCamera& camera, uint32_t sample);
  void resizeBuffers();
  void jitter(uint32_t sample);
  void waitOnOutstandingWorkIfNeeded();
  View currentView() const;
  uint32_t beginAccumulation();
  void resolveColor(uint32_t sample);
  const std::vector<float4>* backgroundPixels();
  void depthToDistance();
  void softwareRender(const float4& background, const std::vector<float4>* backgroundImage);
  void softwareRasterize();
  void softwareBlend();
  void softwareRaymarchVolume();

  //// Data ////

  bool m_valid{ false };
  int m_perPixelBytes{ 1 };
  uint2 m_size{ 0u, 0u };
  View m_view;

  bool m_accumulate{ false };
  uint32_t m_accumulatedSamples{ 0 };
  helium::TimeStamp m_accumulatedScene{ 0 };
  std::vector<float4> m_accumulation;

  ANARIFrameCompletionCallback m_callback{ nullptr };
  void* m_callbackUserData{ nullptr };

  CacheKey m_backgroundKey;
  std::vector<float4> m_background;
  CachedBuffer m_backgroundBuf;

  anari::DataType m_colorType{ ANARI_UNKNOWN };
  anari::DataType m_depthType{ ANARI_UNKNOWN };
  anari::DataType m_primIdType{ ANARI_UNKNOWN };
  anari::DataType m_objIdType{ ANARI_UNKNOWN };
  anari::DataType m_instIdType{ ANARI_UNKNOWN };
  anari::DataType m_normalType{ ANARI_UNKNOWN };
  anari::DataType m_albedoType{ ANARI_UNKNOWN };

  std::vector<uint8_t> m_pixelBuffer;
  std::vector<float4> m_color;
  struct BlendedFragment
  {
    uint32_t x, y;
    PixelSample sample;
  };
  std::vector<BlendedFragment> m_blended;
  std::vector<float> m_depthBuffer;
  std::vector<float> m_zBuffer;
  std::vector<uint32_t> m_primIdBuffer;
  std::vector<uint32_t> m_objIdBuffer;
  std::vector<uint32_t> m_instIdBuffer;
  std::vector<uint8_t> m_normalBuffer;
  std::vector<uint8_t> m_albedoBuffer;

  helium::IntrusivePtr<Renderer> m_renderer;
  helium::IntrusivePtr<Camera> m_camera;
  helium::IntrusivePtr<World> m_world;

  float m_duration{ 0.f };
  uint64_t m_uploadedBytes{ 0 };
  helium::tasking::Future m_future;

  slangkit::Compiler m_slangCompiler;

  WGPUBuffer m_colorStorageBuf{ nullptr };
  WGPUBuffer m_depthStorageBuf{ nullptr };
  WGPUBuffer m_auxStorageBuf{ nullptr };
  WGPUBuffer m_readbackBuffer{ nullptr };
  CachedBuffer m_defaultBuf;
  CachedBuffer m_surfaceDepthBuf;
  bool m_peelBuffers{ false };
  CachedBuffer m_peelColorClear;
  CachedBuffer m_peelDepthClear;

  struct UniformPool
  {
    std::vector<WGPUBuffer> buffers;
    size_t used{ 0 };
  };
  std::map<uint64_t, UniformPool> m_uniformPools;

  // Clear pass
  WGPUComputePipeline m_clearPipeline{ nullptr };
  WGPUComputePipeline m_resolvePipeline{ nullptr };
  WGPUShaderModule m_clearShader{ nullptr };
  WGPUBindGroupLayout m_clearBGL{ nullptr };

  WGPUComputePipeline m_rasterPipeline{ nullptr };
  WGPUComputePipeline m_rasterDepthPipeline{ nullptr };
  WGPUShaderModule m_rasterShader{ nullptr };
  WGPUBindGroupLayout m_rasterBGL{ nullptr };

  WGPUComputePipeline m_pbrPipeline{ nullptr };
  WGPUComputePipeline m_pbrDepthPipeline{ nullptr };
  WGPUShaderModule m_pbrShader{ nullptr };
  WGPUBindGroupLayout m_pbrBGL{ nullptr };

  WGPUComputePipeline m_volumePipeline{ nullptr };
  WGPUComputePipeline m_volumeClassifyPipeline{ nullptr };
  WGPUShaderModule m_volumeShader{ nullptr };
  WGPUBindGroupLayout m_volumeBGL{ nullptr };
  WGPUBindGroupLayout m_volumeClassifyBGL{ nullptr };

  WGPUComputePipeline m_meshPipeline{ nullptr };
  WGPUShaderModule m_meshShader{ nullptr };
  uint64_t m_maxBindingBytes{ 128ull << 20 };

  std::map<std::string, SlangPipelines> m_slangPipelines;
  std::set<std::string> m_reportedMessages;

  bool m_gpuResourcesInitialized{ false };
  bool m_pipelinesReady{ false };
};

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_SPECIALIZATION(anari_webgpu::Frame*, ANARI_FRAME);

// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "Frame.h"
#include "ShaderPrograms.h"
#include "SlangKitWebGPU.h"
#include "WebGPUWait.h"
#include "geometry/Geometry.h"
#include "material/Material.h"
#include "spatial_field/SpatialField.h"
#include "volume/Volume.h"
// std
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <initializer_list>
#include <limits>
#include <optional>
#include <utility>
#include <vector>

// Context struct for buffer map callback
struct MapContext
{
  bool done{ false };
  WGPUMapAsyncStatus status;
};
// Free function for buffer map callback
namespace
{
void bufferMapCallback(
  WGPUMapAsyncStatus status, WGPUStringView message, void* userdata, void* userdata2)
{
  auto* ctx = static_cast<MapContext*>(userdata);
  ctx->status = status;
  ctx->done = true;
}

template <typename Handle, typename ReleaseFn>
void rel(Handle& h, ReleaseFn fn)
{
  if (h)
  {
    fn(h);
    h = nullptr;
  }
}

constexpr float kNear = 0.1f;
constexpr float kFar = 1000.f;
} // namespace

namespace anari_webgpu
{

Frame::Frame(WebGPUDeviceGlobalState* s)
  : helium::BaseFrame(s)
{
}

Frame::~Frame()
{
  wait();
  cleanupComputeResources();
}

bool Frame::isValid() const
{
  return m_valid;
}

WebGPUDeviceGlobalState* Frame::deviceState() const
{
  return (WebGPUDeviceGlobalState*)helium::BaseObject::m_state;
}

void Frame::commitParameters()
{
  waitOnOutstandingWorkIfNeeded();
  m_renderer = getParamObject<Renderer>("renderer");
  m_camera = getParamObject<Camera>("camera");
  m_world = getParamObject<World>("world");
  m_colorType = getParam<anari::DataType>("channel.color", ANARI_UNKNOWN);
  m_depthType = getParam<anari::DataType>("channel.depth", ANARI_UNKNOWN);
  m_primIdType = getParam<anari::DataType>("channel.primitiveId", ANARI_UNKNOWN);
  m_objIdType = getParam<anari::DataType>("channel.objectId", ANARI_UNKNOWN);
  m_instIdType = getParam<anari::DataType>("channel.instanceId", ANARI_UNKNOWN);
  m_normalType = getParam<anari::DataType>("channel.normal", ANARI_UNKNOWN);
  m_albedoType = getParam<anari::DataType>("channel.albedo", ANARI_UNKNOWN);
  m_size = getParam<uint2>("size", uint2(0u, 0u));
  m_accumulate = getParam<bool>("accumulation", false);
  m_callback = getParam<ANARIFrameCompletionCallback>("frameCompletionCallback", nullptr);
  m_callbackUserData = getParam<void*>("frameCompletionCallbackUserData", nullptr);
}

void Frame::finalize()
{
  waitOnOutstandingWorkIfNeeded();
  if (!m_renderer)
    reportMessage(ANARI_SEVERITY_WARNING, "missing required parameter 'renderer' on frame");
  if (!m_camera)
    reportMessage(ANARI_SEVERITY_WARNING, "missing required parameter 'camera' on frame");
  if (!m_world)
    reportMessage(ANARI_SEVERITY_WARNING, "missing required parameter 'world' on frame");

  m_perPixelBytes = 4 * (m_colorType == ANARI_FLOAT32_VEC4 ? 4 : 1);
  m_pixelBuffer.resize(size_t(m_size.x) * m_size.y * m_perPixelBytes);
  m_accumulation.clear();
  m_accumulatedSamples = 0;
  m_backgroundKey = CacheKey();
  m_background.clear();
  resizeBuffers();

  m_valid = m_renderer && m_camera && m_camera->isValid() && m_world && m_world->isValid();

  releaseFrameBuffers();
}

void Frame::resizeBuffers()
{
  const size_t numPixels = size_t(m_size.x) * m_size.y;
  m_color.resize(numPixels);
  m_depthBuffer.resize(m_depthType == ANARI_FLOAT32 ? numPixels : 0);
  m_zBuffer.resize(numPixels);
  m_primIdBuffer.resize(m_primIdType == ANARI_UINT32 ? numPixels : 0);
  m_objIdBuffer.resize(m_objIdType == ANARI_UINT32 ? numPixels : 0);
  m_instIdBuffer.resize(m_instIdType == ANARI_UINT32 ? numPixels : 0);
  m_normalBuffer.resize(numPixels *
    (m_normalType == ANARI_FLOAT32_VEC3      ? 12
        : m_normalType == ANARI_FIXED16_VEC3 ? 6
                                             : 0));
  m_albedoBuffer.resize(numPixels *
    (m_albedoType == ANARI_FLOAT32_VEC3                                                ? 12
        : m_albedoType == ANARI_UFIXED8_VEC3 || m_albedoType == ANARI_UFIXED8_RGB_SRGB ? 3
                                                                                       : 0));
}

// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------

static WGPUBindGroupLayout makeBGL(
  WGPUDevice device, const WGPUBindGroupLayoutEntry* entries, uint32_t count)
{
  WGPUBindGroupLayoutDescriptor desc{};
  desc.nextInChain = nullptr;
  desc.entryCount = count;
  desc.entries = entries;
  return wgpuDeviceCreateBindGroupLayout(device, &desc);
}

static WGPUBuffer uploadUniform(WGPUDevice device, WGPUQueue queue, const void* data, uint64_t size)
{
  WGPUBufferDescriptor desc{};
  desc.nextInChain = nullptr;
  desc.size = size;
  desc.usage = WGPUBufferUsage_Uniform | WGPUBufferUsage_CopyDst;
  desc.mappedAtCreation = false;
  WGPUBuffer buf = wgpuDeviceCreateBuffer(device, &desc);
  wgpuQueueWriteBuffer(queue, buf, 0, data, size);
  return buf;
}

static WGPUBindGroup makeBindGroup1(
  WGPUDevice device, WGPUBindGroupLayout bgl, WGPUBuffer buffer, uint64_t size)
{
  WGPUBindGroupEntry e{};
  e.binding = 0;
  e.buffer = buffer;
  e.offset = 0;
  e.size = size;
  WGPUBindGroupDescriptor bgDesc{};
  bgDesc.nextInChain = nullptr;
  bgDesc.layout = bgl;
  bgDesc.entryCount = 1;
  bgDesc.entries = &e;
  return wgpuDeviceCreateBindGroup(device, &bgDesc);
}

static WGPUComputePipeline makePipeline(WGPUDevice device, WGPUShaderModule shader,
  const WGPUBindGroupLayout* bgls, uint32_t bglCount, const char* label, const char* entryPoint)
{
  WGPUPipelineLayoutDescriptor plDesc{};
  plDesc.nextInChain = nullptr;
  plDesc.bindGroupLayoutCount = bglCount;
  plDesc.bindGroupLayouts = bgls;
  WGPUPipelineLayout pl = wgpuDeviceCreatePipelineLayout(device, &plDesc);

  WGPUComputePipelineDescriptor cpDesc{};
  cpDesc.nextInChain = nullptr;
  cpDesc.label = WGPUStringView{ label, strlen(label) };
  cpDesc.layout = pl;
  cpDesc.compute.module = shader;
  cpDesc.compute.entryPoint = WGPUStringView{ entryPoint, strlen(entryPoint) };
  cpDesc.compute.constantCount = 0;
  WGPUComputePipeline pipeline = wgpuDeviceCreateComputePipeline(device, &cpDesc);
  wgpuPipelineLayoutRelease(pl);
  return pipeline;
}

static WGPUComputePipeline makePipeline(WGPUDevice device, WGPUShaderModule shader,
  WGPUBindGroupLayout bgl, const char* label, const char* entryPoint)
{
  return makePipeline(device, shader, &bgl, 1, label, entryPoint);
}

static WGPUBindGroupLayoutEntry storageEntry(uint32_t binding, bool readOnly)
{
  WGPUBindGroupLayoutEntry e{};
  e.binding = binding;
  e.visibility = WGPUShaderStage_Compute;
  e.buffer.type = readOnly ? WGPUBufferBindingType_ReadOnlyStorage : WGPUBufferBindingType_Storage;
  e.buffer.minBindingSize = 0;
  return e;
}

static WGPUBindGroupLayoutEntry uniformEntry(uint32_t binding)
{
  WGPUBindGroupLayoutEntry e{};
  e.binding = binding;
  e.visibility = WGPUShaderStage_Compute;
  e.buffer.type = WGPUBufferBindingType_Uniform;
  e.buffer.minBindingSize = 0;
  return e;
}

static std::optional<slangkit::HostValue> hostValue(const helium::AnariAny& value)
{
  using slangkit::ScalarType;
  struct Shape
  {
    ANARIDataType type;
    ScalarType scalar;
    uint32_t width;
    uint32_t runs;
  };
  static const Shape shapes[] = {
    { ANARI_FLOAT32, ScalarType::Float32, 1, 1 },
    { ANARI_FLOAT32_VEC2, ScalarType::Float32, 2, 1 },
    { ANARI_FLOAT32_VEC3, ScalarType::Float32, 3, 1 },
    { ANARI_FLOAT32_VEC4, ScalarType::Float32, 4, 1 },
    { ANARI_INT32, ScalarType::Int32, 1, 1 },
    { ANARI_INT32_VEC2, ScalarType::Int32, 2, 1 },
    { ANARI_INT32_VEC3, ScalarType::Int32, 3, 1 },
    { ANARI_INT32_VEC4, ScalarType::Int32, 4, 1 },
    { ANARI_UINT32, ScalarType::UInt32, 1, 1 },
    { ANARI_UINT32_VEC2, ScalarType::UInt32, 2, 1 },
    { ANARI_UINT32_VEC3, ScalarType::UInt32, 3, 1 },
    { ANARI_UINT32_VEC4, ScalarType::UInt32, 4, 1 },
    { ANARI_FLOAT32_MAT2, ScalarType::Float32, 2, 2 },
    { ANARI_FLOAT32_MAT3, ScalarType::Float32, 3, 3 },
    { ANARI_FLOAT32_MAT4, ScalarType::Float32, 4, 4 },
  };
  for (const Shape& s : shapes)
    if (s.type == value.type())
      return slangkit::HostValue{ s.scalar, s.width, s.runs, value.data() };
  return std::nullopt;
}

static constexpr uint32_t kAuxIds = 1, kAuxNormal = 2, kAuxAlbedo = 4;

struct DrawRecord
{
  uint32_t objectId;
  uint32_t instanceId;
  const Geometry* geometry;
};

static uint32_t auxNormalOffset(uint32_t mask)
{
  return mask & kAuxIds ? 2 : 0;
}

static uint32_t auxAlbedoOffset(uint32_t mask)
{
  return auxNormalOffset(mask) + (mask & kAuxNormal ? 3 : 0);
}

static uint32_t auxStride(uint32_t mask)
{
  return auxAlbedoOffset(mask) + (mask & kAuxAlbedo ? 3 : 0);
}

static uint64_t auxBytes(uint32_t mask, uint32_t numPixels)
{
  return std::max<uint64_t>(
    uint64_t(numPixels) * auxStride(mask) * sizeof(uint32_t), sizeof(uint32_t));
}

uint32_t Frame::auxMask() const
{
  const bool ids = !m_primIdBuffer.empty() || !m_objIdBuffer.empty() || !m_instIdBuffer.empty();
  return (ids ? kAuxIds : 0) | (m_normalBuffer.empty() ? 0 : kAuxNormal) |
    (m_albedoBuffer.empty() ? 0 : kAuxAlbedo);
}

void Frame::initComputeResources()
{
  auto* state = deviceState();
  if (!state->wgpuDevice || m_size.x == 0 || m_size.y == 0)
    return;

  WGPUDevice device = state->wgpuDevice;
  uint32_t numPixels = m_size.x * m_size.y;
  releaseFrameBuffers();

  {
    WGPUBufferDescriptor desc{};
    desc.nextInChain = nullptr;
    desc.label = WGPUStringView{ "anari_fb_color", 14 };
    desc.usage = WGPUBufferUsage_Storage | WGPUBufferUsage_CopySrc | WGPUBufferUsage_CopyDst;
    desc.size = uint64_t(numPixels) * sizeof(float) * 4 * (m_peelBuffers ? 2 : 1);
    desc.mappedAtCreation = false;
    m_colorStorageBuf = wgpuDeviceCreateBuffer(device, &desc);
  }
  {
    WGPUBufferDescriptor desc{};
    desc.nextInChain = nullptr;
    desc.label = WGPUStringView{ "anari_fb_depth", 14 };
    desc.usage = WGPUBufferUsage_Storage | WGPUBufferUsage_CopySrc | WGPUBufferUsage_CopyDst;
    desc.size = uint64_t(numPixels) * sizeof(uint32_t) * (m_peelBuffers ? 4 : 1);
    desc.mappedAtCreation = false;
    m_depthStorageBuf = wgpuDeviceCreateBuffer(device, &desc);
  }
  {
    WGPUBufferDescriptor desc{};
    desc.nextInChain = nullptr;
    desc.label = WGPUStringView{ "anari_fb_aux", 12 };
    desc.usage = WGPUBufferUsage_Storage | WGPUBufferUsage_CopySrc;
    desc.size = auxBytes(auxMask(), numPixels);
    desc.mappedAtCreation = false;
    m_auxStorageBuf = wgpuDeviceCreateBuffer(device, &desc);
  }
  {
    WGPUBufferDescriptor desc{};
    desc.nextInChain = nullptr;
    desc.label = WGPUStringView{ "anari_fb_readback", 17 };
    desc.usage = WGPUBufferUsage_CopyDst | WGPUBufferUsage_MapRead;
    desc.size = numPixels * sizeof(float) * 5 + auxBytes(auxMask(), numPixels);
    desc.mappedAtCreation = false;
    m_readbackBuffer = wgpuDeviceCreateBuffer(device, &desc);
  }
  if (!m_defaultBuf.buffer)
  {
    const float ones[4] = { 1.f, 1.f, 1.f, 1.f };
    m_defaultBuf.upload(state, ones, sizeof(ones), "anari_default");
  }
  if (m_peelBuffers)
  {
    const std::vector<float4> nothing(numPixels, float4(0.f, 0.f, 0.f, 1.f));
    m_peelColorClear.upload(state, nothing.data(), nothing.size() * sizeof(float4), "anari_peel");
    const std::vector<float> farthest(numPixels, 1.f);
    m_peelDepthClear.upload(
      state, farthest.data(), farthest.size() * sizeof(float), "anari_peel_depth");
  }

  if (!m_pipelinesReady)
    initPipelines();
  m_gpuResourcesInitialized = m_pipelinesReady;
}

void Frame::initPipelines()
{
  WGPUDevice device = deviceState()->wgpuDevice;
  releasePipelines();

  {
    m_clearShader = createBuiltinShader(device, "clear");
    if (!m_clearShader)
    {
      reportMessage(ANARI_SEVERITY_ERROR, "Failed to compile clear shader");
      return;
    }

    WGPUBindGroupLayoutEntry entries[4] = { storageEntry(0, false), storageEntry(1, false),
      uniformEntry(2), storageEntry(3, false) };
    m_clearBGL = makeBGL(device, entries, 4);
    m_clearPipeline =
      makePipeline(device, m_clearShader, m_clearBGL, "anari_clear_pipeline", "main");
    m_resolvePipeline =
      makePipeline(device, m_clearShader, m_clearBGL, "anari_resolve_pipeline", "resolve_main");
  }

  {
    m_rasterShader = createBuiltinShader(device, "raster");
    if (!m_rasterShader)
    {
      reportMessage(ANARI_SEVERITY_ERROR, "Failed to compile raster shader");
      return;
    }

    WGPUBindGroupLayoutEntry entries[10] = { storageEntry(0, false), storageEntry(1, false),
      uniformEntry(2), storageEntry(3, true), storageEntry(4, true), storageEntry(5, true),
      storageEntry(6, true), storageEntry(7, true), uniformEntry(8), storageEntry(9, false) };
    m_rasterBGL = makeBGL(device, entries, 10);
    m_rasterPipeline =
      makePipeline(device, m_rasterShader, m_rasterBGL, "anari_raster_pipeline", "main");
    m_rasterDepthPipeline = makePipeline(
      device, m_rasterShader, m_rasterBGL, "anari_raster_depth_pipeline", "depth_main");
  }

  {
    m_pbrShader = createBuiltinShader(device, "pbr");
    if (!m_pbrShader)
    {
      reportMessage(ANARI_SEVERITY_ERROR, "Failed to compile PBR shader");
      return;
    }

    WGPUBindGroupLayoutEntry entries[10] = { storageEntry(0, false), storageEntry(1, false),
      uniformEntry(2), storageEntry(3, true), storageEntry(4, true), storageEntry(5, true),
      storageEntry(6, true), storageEntry(7, true), uniformEntry(8), storageEntry(9, false) };
    m_pbrBGL = makeBGL(device, entries, 10);
    m_pbrPipeline = makePipeline(device, m_pbrShader, m_pbrBGL, "anari_pbr_pipeline", "pbr_main");
    m_pbrDepthPipeline =
      makePipeline(device, m_pbrShader, m_pbrBGL, "anari_pbr_depth_pipeline", "pbr_depth_main");
  }

  {
    m_volumeShader = createBuiltinShader(device, "volume");
    if (!m_volumeShader)
    {
      reportMessage(ANARI_SEVERITY_ERROR, "Failed to compile volume shader");
      return;
    }

    WGPUBindGroupLayoutEntry volEntries[9] = { storageEntry(0, false), storageEntry(1, false),
      uniformEntry(2), storageEntry(3, true), storageEntry(4, true), storageEntry(5, false),
      storageEntry(6, true), storageEntry(7, true), storageEntry(8, true) };
    m_volumeBGL = makeBGL(device, volEntries, 9);
    m_volumePipeline =
      makePipeline(device, m_volumeShader, m_volumeBGL, "anari_volume_pipeline", "vol_main");

    WGPUBindGroupLayoutEntry classifyEntries[4] = { uniformEntry(2), storageEntry(7, true),
      storageEntry(9, true), storageEntry(10, false) };
    m_volumeClassifyBGL = makeBGL(device, classifyEntries, 4);
    m_volumeClassifyPipeline = makePipeline(device, m_volumeShader, m_volumeClassifyBGL,
      "anari_volume_classify_pipeline", "vol_classify");

    // The pass over an unstructured mesh binds its buffers in the same pattern.
    m_meshShader = createBuiltinShader(device, "unstructured");
    if (!m_meshShader)
    {
      reportMessage(ANARI_SEVERITY_ERROR, "Failed to compile unstructured volume shader");
      return;
    }
    m_meshPipeline =
      makePipeline(device, m_meshShader, m_volumeBGL, "anari_mesh_pipeline", "mesh_main");
    WGPULimits limits = WGPU_LIMITS_INIT;
    if (wgpuDeviceGetLimits(device, &limits) == WGPUStatus_Success)
      m_maxBindingBytes = std::min(limits.maxStorageBufferBindingSize, limits.maxBufferSize);
  }

  m_pipelinesReady = true;
}

WGPUShaderModule Frame::createBuiltinShader(WGPUDevice device, const char* name)
{
  slangkit::Artifact artifact = m_slangCompiler.compileProgram(shaderProgram(name));
  if (!artifact)
  {
    reportMessage(ANARI_SEVERITY_ERROR, "SlangKit failed to compile '%s':\n%s", name,
      artifact.diagnostics.c_str());
    return nullptr;
  }
  std::string label = std::string("anari_") + name;
  return slangkit::createShaderModule(device, artifact, label.c_str());
}

void Frame::reportOnce(ANARIStatusSeverity severity, const std::string& message)
{
  if (m_reportedMessages.insert(message).second)
    reportMessage(severity, "%s", message.c_str());
}

const Frame::SlangPipelines* Frame::slangPipelines(WGPUDevice device, const char* shader,
  WGPUBindGroupLayout group0, const char* colorEntryPoint, const char* depthEntryPoint,
  const SlangOverride& o)
{
  std::string key = std::string(shader) + '\0' + o.source + '\0' + o.materialType + '\0' +
    o.lightingType + '\0' + o.normalType + '\0' + o.outputType + '\0' + o.vertexType + '\0' +
    o.hooksType;
  auto it = m_slangPipelines.find(key);
  if (it != m_slangPipelines.end())
    return it->second.valid ? &it->second : nullptr;
  SlangPipelines& p = m_slangPipelines[key];

  slangkit::CompileOptions options;
  options.label = std::string("anari_slang_") + shader;
  if (!o.source.empty())
    options.modules.push_back(o.source);
  if (!o.materialType.empty())
    options.specializations.emplace_back("IMaterial", o.materialType);
  if (!o.lightingType.empty())
    options.specializations.emplace_back("ILightingModel", o.lightingType);
  if (!o.normalType.empty())
    options.specializations.emplace_back("INormalModifier", o.normalType);
  if (!o.outputType.empty())
    options.specializations.emplace_back("ISurfaceOutput", o.outputType);
  if (!o.vertexType.empty())
    options.specializations.emplace_back("IVertexModifier", o.vertexType);
  if (!o.hooksType.empty())
    options.specializations.emplace_back("IShaderHooks", o.hooksType);
  slangkit::Artifact artifact = m_slangCompiler.compileProgram(shaderProgram(shader), options);
  if (!artifact)
  {
    reportOnce(ANARI_SEVERITY_ERROR,
      std::string("WEBGPU_MATERIAL_SLANG: '") + shader +
        "' failed to compile with the material's overrides; using its "
        "default shading:\n" +
        artifact.diagnostics);
    return nullptr;
  }
  p.plan = slangkit::planBindings(
    artifact, [](const slangkit::ReflectedBinding& b) { return b.group == 0; });
  std::vector<std::string> refused;
  for (const auto& block : p.plan.blocks)
    if (block.binding != 0)
      refused.push_back(block.name);
  for (const auto& resource : p.plan.resources)
    refused.push_back(resource.name);
  for (const auto& b : p.plan.unsupported)
    refused.push_back(b.name);
  if (!refused.empty())
  {
    reportOnce(ANARI_SEVERITY_ERROR,
      "WEBGPU_MATERIAL_SLANG: override parameters must be plain data; '" + refused.front() +
        "' is not supported. Using the default shading.");
    return nullptr;
  }

  const std::string label = std::string("anari_slang_") + shader;
  p.shader = slangkit::createShaderModule(device, artifact, label.c_str());
  if (!p.shader)
    return nullptr;
  uint32_t groupCount = 1;
  for (const auto& block : p.plan.blocks)
    groupCount = std::max(groupCount, block.group + 1);
  std::vector<WGPUBindGroupLayout> bgls(groupCount, nullptr);
  bgls[0] = group0;
  for (const auto& block : p.plan.blocks)
  {
    WGPUBindGroupLayoutEntry entry = uniformEntry(0);
    entry.buffer.minBindingSize = block.sizeBytes;
    p.blockLayouts.push_back(makeBGL(device, &entry, 1));
    bgls[block.group] = p.blockLayouts.back();
  }
  for (uint32_t g = 1; g < groupCount; ++g)
  {
    if (!bgls[g])
    {
      p.emptyLayouts.push_back(makeBGL(device, nullptr, 0));
      bgls[g] = p.emptyLayouts.back();
    }
  }
  p.color = makePipeline(device, p.shader, bgls.data(), groupCount, label.c_str(), colorEntryPoint);
  p.depth = makePipeline(device, p.shader, bgls.data(), groupCount, label.c_str(), depthEntryPoint);
  p.valid = p.color && p.depth;
  return p.valid ? &p : nullptr;
}

WGPUBuffer Frame::uniformBuffer(const void* data, uint64_t size)
{
  auto* state = deviceState();
  UniformPool& pool = m_uniformPools[size];
  if (pool.used == pool.buffers.size())
  {
    WGPUBufferDescriptor desc{};
    desc.size = size;
    desc.usage = WGPUBufferUsage_Uniform | WGPUBufferUsage_CopyDst;
    pool.buffers.push_back(wgpuDeviceCreateBuffer(state->wgpuDevice, &desc));
  }
  WGPUBuffer buffer = pool.buffers[pool.used++];
  wgpuQueueWriteBuffer(state->wgpuQueue, buffer, 0, data, size);
  return buffer;
}

Frame::SlangBindGroups Frame::makeSlangBindGroups(
  WGPUDevice device, WGPUQueue queue, const SlangPipelines* p, const SlangOverride& o)
{
  SlangBindGroups result;
  if (!p)
    return result;
  std::vector<std::string> names;
  for (const auto& parameter : o.parameters)
    names.push_back(parameter.first);
  for (const std::string& name : slangkit::unmatched(p->plan, names))
    reportOnce(ANARI_SEVERITY_WARNING,
      "WEBGPU_MATERIAL_SLANG: parameter 'slang." + name +
        "' does not match a field of the override types");
  const auto& blocks = p->plan.blocks;
  for (uint32_t g = 1;; ++g)
  {
    size_t index = blocks.size();
    for (size_t i = 0; i < blocks.size(); ++i)
      index = blocks[i].group == g ? i : index;
    bool any = false;
    for (const auto& b : blocks)
      any |= b.group >= g;
    if (!any)
      break;
    if (index < blocks.size())
    {
      std::vector<uint8_t> values = packSlangParameters(blocks[index], o);
      WGPUBuffer buffer = uploadUniform(device, queue, values.data(), values.size());
      result.buffers.push_back(buffer);
      result.groups.emplace_back(
        g, makeBindGroup1(device, p->blockLayouts[index], buffer, values.size()));
    }
    else
    {
      size_t emptyIndex = 0;
      for (uint32_t h = 1; h < g; ++h)
      {
        bool has = false;
        for (const auto& b : blocks)
          has |= b.group == h;
        emptyIndex += has ? 0 : 1;
      }
      WGPUBindGroupDescriptor desc{};
      desc.layout = p->emptyLayouts[emptyIndex];
      result.groups.emplace_back(g, wgpuDeviceCreateBindGroup(device, &desc));
    }
  }
  return result;
}

std::vector<uint8_t> Frame::packSlangParameters(
  const slangkit::BindingPlan::Block& block, const SlangOverride& o)
{
  std::vector<uint8_t> data = slangkit::blockBytes(block);
  for (const auto& [name, value] : o.parameters)
  {
    const slangkit::UniformField* field = slangkit::findField(block, name);
    if (!field)
      continue;
    const std::string prefix = "WEBGPU_MATERIAL_SLANG: parameter 'slang." + name + "' ";
    const std::optional<slangkit::HostValue> host = hostValue(value);
    if (!host)
    {
      reportOnce(ANARI_SEVERITY_WARNING, prefix + "is not plain data");
      continue;
    }
    const std::string types = std::string("(") + anari::toString(value.type()) +
      ") does not fit its field (" + field->type + ")";
    switch (slangkit::pack(*field, *host, data))
    {
      case slangkit::PackStatus::Packed:
        break;
      case slangkit::PackStatus::ScalarMismatch:
        reportOnce(ANARI_SEVERITY_WARNING, prefix + types + ": the scalar types differ");
        break;
      default:
        reportOnce(ANARI_SEVERITY_WARNING, prefix + types);
        break;
    }
  }
  return data;
}

void Frame::releaseFrameBuffers()
{
  rel(m_readbackBuffer, wgpuBufferRelease);
  rel(m_colorStorageBuf, wgpuBufferRelease);
  rel(m_depthStorageBuf, wgpuBufferRelease);
  rel(m_auxStorageBuf, wgpuBufferRelease);
  m_surfaceDepthBuf.release();
  m_backgroundBuf.release();
  m_peelColorClear.release();
  m_peelDepthClear.release();
  m_gpuResourcesInitialized = false;
}

void Frame::releasePipelines()
{
  rel(m_clearPipeline, wgpuComputePipelineRelease);
  rel(m_resolvePipeline, wgpuComputePipelineRelease);
  rel(m_clearShader, wgpuShaderModuleRelease);
  rel(m_clearBGL, wgpuBindGroupLayoutRelease);

  rel(m_rasterPipeline, wgpuComputePipelineRelease);
  rel(m_rasterDepthPipeline, wgpuComputePipelineRelease);
  rel(m_rasterShader, wgpuShaderModuleRelease);
  rel(m_rasterBGL, wgpuBindGroupLayoutRelease);

  rel(m_pbrPipeline, wgpuComputePipelineRelease);
  rel(m_pbrDepthPipeline, wgpuComputePipelineRelease);
  rel(m_pbrShader, wgpuShaderModuleRelease);
  rel(m_pbrBGL, wgpuBindGroupLayoutRelease);

  rel(m_volumePipeline, wgpuComputePipelineRelease);
  rel(m_volumeClassifyPipeline, wgpuComputePipelineRelease);
  rel(m_volumeShader, wgpuShaderModuleRelease);
  rel(m_meshPipeline, wgpuComputePipelineRelease);
  rel(m_meshShader, wgpuShaderModuleRelease);
  rel(m_volumeBGL, wgpuBindGroupLayoutRelease);
  rel(m_volumeClassifyBGL, wgpuBindGroupLayoutRelease);

  for (auto& entry : m_slangPipelines)
  {
    SlangPipelines& p = entry.second;
    rel(p.color, wgpuComputePipelineRelease);
    rel(p.depth, wgpuComputePipelineRelease);
    rel(p.shader, wgpuShaderModuleRelease);
    for (WGPUBindGroupLayout& layout : p.blockLayouts)
      rel(layout, wgpuBindGroupLayoutRelease);
    for (WGPUBindGroupLayout& layout : p.emptyLayouts)
      rel(layout, wgpuBindGroupLayoutRelease);
  }
  m_slangPipelines.clear();
  m_pipelinesReady = false;
}

void Frame::cleanupComputeResources()
{
  releaseFrameBuffers();
  releasePipelines();
  m_defaultBuf.release();
  for (auto& pool : m_uniformPools)
  {
    for (WGPUBuffer& buffer : pool.second.buffers)
      rel(buffer, wgpuBufferRelease);
  }
  m_uniformPools.clear();
}

bool Frame::getProperty(
  const std::string_view& name, ANARIDataType type, void* ptr, uint64_t size, uint32_t flags)
{
  if (type == ANARI_FLOAT32 && name == "duration")
  {
    if (flags & ANARI_WAIT)
      wait();
    helium::writeToVoidP(ptr, m_duration);
    return true;
  }
  if (type == ANARI_UINT64 && name == "webgpu.uploadedBytes")
  {
    if (flags & ANARI_WAIT)
      wait();
    helium::writeToVoidP(ptr, m_uploadedBytes);
    return true;
  }
  return 0;
}

// ---------------------------------------------------------------------------

static WGPUBindGroup makeBindGroup(WGPUDevice device, WGPUBindGroupLayout bgl,
  std::initializer_list<std::pair<WGPUBuffer, uint64_t>> buffers)
{
  std::vector<WGPUBindGroupEntry> e(buffers.size());
  uint32_t i = 0;
  for (const auto& b : buffers)
  {
    e[i].binding = i;
    e[i].buffer = b.first;
    e[i].offset = 0;
    e[i].size = b.second;
    i++;
  }

  WGPUBindGroupDescriptor bgDesc{};
  bgDesc.nextInChain = nullptr;
  bgDesc.layout = bgl;
  bgDesc.entryCount = e.size();
  bgDesc.entries = e.data();
  return wgpuDeviceCreateBindGroup(device, &bgDesc);
}

struct BufferBinding
{
  uint32_t binding;
  WGPUBuffer buffer;
  uint64_t size;
};

static WGPUBindGroup makeBindGroup(
  WGPUDevice device, WGPUBindGroupLayout bgl, std::initializer_list<BufferBinding> buffers)
{
  std::vector<WGPUBindGroupEntry> e(buffers.size());
  uint32_t i = 0;
  for (const auto& b : buffers)
  {
    e[i].binding = b.binding;
    e[i].buffer = b.buffer;
    e[i].offset = 0;
    e[i].size = b.size;
    i++;
  }

  WGPUBindGroupDescriptor bgDesc{};
  bgDesc.nextInChain = nullptr;
  bgDesc.layout = bgl;
  bgDesc.entryCount = e.size();
  bgDesc.entries = e.data();
  return wgpuDeviceCreateBindGroup(device, &bgDesc);
}

struct VolumeUniforms
{
  float inverseViewProjection[16];
  float viewProjection[16];
  float worldToTexture[16];
  float dims[4];
  float spacing[4];
  float cellDims[4];
  float eye[4];
  float valueMin, valueScale, baseStep, unitDistance;
  uint32_t width, height, colorCount, opacityCount;
  uint32_t maxSteps, nearest, orthographic, cellCount;
  uint32_t auxMask, drawId, auxPad[2];
};

struct MeshUniforms
{
  float inverseViewProjection[16];
  float viewProjection[16];
  float worldToObject[16];
  float eye[4];
  float lower[4];
  float upper[4];
  float valueMin, valueScale, unitDistance, bins;
  uint32_t width, height, orthographic, cellValues;
  uint32_t vertexCount, nodeCount, maxSteps, auxMask;
  uint32_t drawId, pad[3];
};

static mat4 volumeTextureToWorld(const StructuredRegularField& field, const mat4& xfm)
{
  const float3 lower = field.worldMin();
  const float3 extent = field.worldMax() - lower;
  auto nonzero = [](float e) { return e != 0.f ? e : 1e-6f; };
  mat4 m = linalg::identity;
  m[0][0] = nonzero(extent.x);
  m[1][1] = nonzero(extent.y);
  m[2][2] = nonzero(extent.z);
  m[3] = float4(lower.x, lower.y, lower.z, 1.f);
  return linalg::mul(xfm, m);
}

static uint32_t volumeMaxSteps(const mat4& textureToWorld, float baseStep)
{
  float3 lo(std::numeric_limits<float>::max());
  float3 hi(std::numeric_limits<float>::lowest());
  for (int c = 0; c < 8; c++)
  {
    const float4 p = linalg::mul(
      textureToWorld, float4(float(c & 1), float((c >> 1) & 1), float((c >> 2) & 1), 1.f));
    lo = linalg::min(lo, p.xyz());
    hi = linalg::max(hi, p.xyz());
  }
  const float steps = 2.f * std::ceil(linalg::length(hi - lo) / baseStep) + 2.f;
  return uint32_t(std::min(steps, float(1u << 20)));
}

static void copyMatrix(float* dst, const mat4& m)
{
  for (int c = 0; c < 4; c++)
    for (int r = 0; r < 4; r++)
      dst[c * 4 + r] = m[c][r];
}

struct ImageUniforms
{
  float inTransform[16];
  float inOffset[4];
  float outTransform[16];
  float outOffset[4];
  uint32_t enabled, width, height, linearFilter, wrap1, wrap2, depth, wrap3;
};

static ImageUniforms imageUniforms(const ImageSampler* s)
{
  ImageUniforms u{};
  const ImageSampler::Params p = s ? s->params() : ImageSampler::Params{};
  for (int c = 0; c < 4; c++)
  {
    for (int r = 0; r < 4; r++)
    {
      u.inTransform[c * 4 + r] = p.inTransform[c][r];
      u.outTransform[c * 4 + r] = p.outTransform[c][r];
    }
    u.inOffset[c] = p.inOffset[c];
    u.outOffset[c] = p.outOffset[c];
  }
  const uint3 size = s ? s->size() : uint3(1u, 1u, 1u);
  u.enabled = s ? 1 : 0;
  u.width = size.x;
  u.height = size.y;
  u.depth = size.z;
  u.linearFilter = p.linearFilter ? 1 : 0;
  u.wrap1 = static_cast<uint32_t>(p.wrap[0]);
  u.wrap2 = static_cast<uint32_t>(p.wrap[1]);
  u.wrap3 = static_cast<uint32_t>(p.wrap[2]);
  return u;
}

static std::vector<float4> surfaceColors(
  const TriangleGeometry& geom, const Material* material, bool& perPrimitive)
{
  perPrimitive = false;
  std::vector<float4> colors;
  if (!material)
    return colors;
  const Sampler* sampler = material->colorSampler();
  if (auto* primitive = dynamic_cast<const PrimitiveSampler*>(sampler))
  {
    perPrimitive = true;
    colors.resize(geom.numTriangles());
    for (uint32_t t = 0; t < colors.size(); t++)
      colors[t] = primitive->at(geom.primitiveOf(t));
    return colors;
  }
  if (!material->colorAttribute().empty())
    colors = geom.attribute(material->colorAttribute(), perPrimitive);
  if (auto* transform = dynamic_cast<const TransformSampler*>(sampler))
  {
    for (auto& c : colors)
      c = transform->eval(c);
  }
  return colors;
}

static std::vector<float4> roundColors(const RoundGeometry& geom, const Material* material)
{
  std::vector<float4> colors;
  if (!material)
    return colors;
  const Sampler* sampler = material->colorSampler();
  if (auto* primitive = dynamic_cast<const PrimitiveSampler*>(sampler))
  {
    colors.resize(size_t(geom.numPrimitives()) * 2);
    for (uint32_t i = 0; i < geom.numPrimitives(); i++)
      colors[size_t(i) * 2] = colors[size_t(i) * 2 + 1] = primitive->at(i);
    return colors;
  }
  if (!material->colorAttribute().empty())
    colors = geom.attribute(material->colorAttribute());
  if (auto* transform = dynamic_cast<const TransformSampler*>(sampler))
  {
    for (auto& c : colors)
      c = transform->eval(c);
  }
  return colors;
}

static_assert(sizeof(RoundPrimitive) == 32, "RoundPrimitive must be 8 floats");

static const GeometryBuffers* geometryBuffers(
  WebGPUDeviceGlobalState* state, const Geometry* geometry, uint32_t& shape, bool& quads)
{
  if (auto* tri = dynamic_cast<const TriangleGeometry*>(geometry))
  {
    GeometryBuffers& b = tri->buffers();
    const CacheKey key = tri->shapeKey();
    shape = SHAPE_TRIANGLES;
    quads = tri->quads();
    if (b.key != key)
    {
      b.key = key;
      b.count = tri->numTriangles();
      if (b.count > 0)
      {
        const uint64_t bytes = uint64_t(tri->numVertices()) * 3 * sizeof(float);
        const std::vector<uint32_t> indices = tri->triangleIndices();
        b.positions.upload(state, tri->vertexPositions(), bytes, "anari_positions");
        b.indices.upload(state, indices.data(), indices.size() * sizeof(uint32_t), "anari_indices");
        if (tri->vertexNormals())
          b.normals.upload(state, tri->vertexNormals(), bytes, "anari_normals");
      }
      if (b.count == 0 || !tri->vertexNormals())
        b.normals.release();
    }
    return b.count > 0 ? &b : nullptr;
  }
  if (auto* round = dynamic_cast<const RoundGeometry*>(geometry))
  {
    GeometryBuffers& b = round->buffers();
    const CacheKey key = round->shapeKey();
    shape = round->shape();
    quads = false;
    if (b.key != key)
    {
      b.key = key;
      const std::vector<RoundPrimitive> primitives = round->primitives();
      const std::vector<uint32_t> caps = round->caps();
      b.count = uint32_t(primitives.size());
      b.normals.release();
      if (b.count > 0)
      {
        b.positions.upload(
          state, primitives.data(), primitives.size() * sizeof(RoundPrimitive), "anari_positions");
        b.indices.upload(state, caps.data(), caps.size() * sizeof(uint32_t), "anari_indices");
      }
    }
    return b.count > 0 ? &b : nullptr;
  }
  return nullptr;
}

static const SurfaceBuffers& colorBuffers(WebGPUDeviceGlobalState* state, const Surface& surf)
{
  const Material* material = surf.material();
  const Sampler* sampler = material ? material->colorSampler() : nullptr;
  const std::string attribute = material ? material->colorAttribute() : std::string();
  auto* tri = dynamic_cast<const TriangleGeometry*>(surf.geometry());
  auto* round = dynamic_cast<const RoundGeometry*>(surf.geometry());

  CacheKey key;
  key.addCommit(&surf).addCommit(material).addCommit(sampler);
  if (auto* primitive = dynamic_cast<const PrimitiveSampler*>(sampler))
    key.add(primitive->key());
  if (tri)
    key.add(tri->attributeKey(attribute));
  else if (round)
    key.add(round->attributeKey(attribute));

  SurfaceBuffers& b = surf.buffers();
  if (b.key != key)
  {
    b.key = key;
    b.perPrimitive = false;
    std::vector<float4> colors;
    if (tri)
      colors = surfaceColors(*tri, material, b.perPrimitive);
    else if (round)
      colors = roundColors(*round, material);
    if (colors.empty())
      b.colors.release();
    else
      b.colors.upload(state, colors.data(), colors.size() * sizeof(float4), "anari_colors");
  }
  return b;
}

static const CachedBuffer& texelBuffer(
  WebGPUDeviceGlobalState* state, const ImageSampler* image, const CachedBuffer& fallback)
{
  if (!image)
    return fallback;
  SamplerBuffers& b = image->buffers();
  const CacheKey key = image->texelKey();
  if (b.key != key)
  {
    b.key = key;
    const std::vector<float4> texels = image->texels();
    if (texels.empty())
      b.texels.release();
    else
      b.texels.upload(state, texels.data(), texels.size() * sizeof(float4), "anari_texels");
  }
  return b.texels.buffer ? b.texels : fallback;
}

static mat4 projectionOf(const Camera& camera, float aspect)
{
  return camera.projectionMatrix(aspect, camera.orthographic() ? 0.f : kNear, kFar);
}

Frame::View Frame::currentView() const
{
  View v;
  if (dynamic_cast<const OmnidirectionalCamera*>(m_camera.ptr))
    return v;
  v.view = m_camera->viewMatrix();
  v.projection = projectionOf(*m_camera, float(m_size.x) / float(m_size.y));
  v.eye = m_camera->position();
  v.orthographic = m_camera->orthographic();
  return v;
}

static float radicalInverse(uint32_t i, uint32_t base)
{
  float result = 0.f, fraction = 1.f / float(base);
  for (; i > 0; i /= base, fraction /= float(base))
    result += float(i % base) * fraction;
  return result;
}

uint32_t Frame::beginAccumulation()
{
  if (!m_accumulate)
    return 0;
  const auto& commits = deviceState()->commitBuffer;
  const helium::TimeStamp scene =
    std::max(commits.lastObjectCommit(), commits.lastObjectFinalization());
  if (scene != m_accumulatedScene || m_accumulation.size() != m_color.size())
  {
    m_accumulatedScene = scene;
    m_accumulatedSamples = 0;
    m_accumulation.assign(m_color.size(), float4(0.f));
  }
  return m_accumulatedSamples;
}

void Frame::resolveColor(uint32_t sample)
{
  if (m_accumulate && m_accumulation.size() == m_color.size())
  {
    // A fixed point channel shows nothing above 1, so a sample counts as what it would show.
    // An edge between a bright surface and a dark one would otherwise resolve too bright.
    const bool clamped = m_colorType != ANARI_FLOAT32_VEC4;
    const float weight = 1.f / float(sample + 1);
    for (size_t i = 0; i < m_color.size(); i++)
    {
      if (clamped)
        m_color[i] = linalg::clamp(m_color[i], float4(0.f), float4(1.f));
      m_accumulation[i] += (m_color[i] - m_accumulation[i]) * weight;
      m_color[i] = m_accumulation[i];
    }
    m_accumulatedSamples = sample + 1;
  }
  for (size_t i = 0; i < m_color.size(); i++)
  {
    uint8_t* out = m_pixelBuffer.data() + i * m_perPixelBytes;
    if (m_colorType == ANARI_FLOAT32_VEC4)
      std::memcpy(out, &m_color[i], sizeof(float4));
    else if (m_colorType == ANARI_UFIXED8_VEC4 || m_colorType == ANARI_UFIXED8_RGBA_SRGB)
    {
      const uint32_t c = m_colorType == ANARI_UFIXED8_VEC4
        ? helium::cvt_color_to_uint32(m_color[i])
        : helium::cvt_color_to_uint32_srgb(m_color[i]);
      std::memcpy(out, &c, sizeof(c));
    }
  }
}

static bool visibleEnvironment(const World& world, const HDRILight*& hdri, mat4& worldToHdri)
{
  for (auto* inst : world.instances())
  {
    if (!inst || !inst->group())
      continue;
    for (auto* object : inst->group()->lights())
    {
      hdri = dynamic_cast<const HDRILight*>(static_cast<const helium::BaseObject*>(object));
      if (!hdri || !hdri->isValid())
        continue;
      worldToHdri = linalg::mul(hdri->worldToLocal(), linalg::inverse(inst->xfm()));
      return hdri->visible();
    }
  }
  return false;
}

const std::vector<float4>* Frame::backgroundPixels()
{
  const HDRILight* hdri = nullptr;
  mat4 worldToHdri;
  if (m_world && visibleEnvironment(*m_world, hdri, worldToHdri))
  {
    const auto& commits = deviceState()->commitBuffer;
    CacheKey key;
    key.add(std::max(commits.lastObjectCommit(), commits.lastObjectFinalization()));
    key.add(hdri->key());
    if (key != m_backgroundKey || m_background.size() != m_color.size())
    {
      m_backgroundKey = key;
      m_background.resize(m_color.size());
      const auto* omnidirectional = dynamic_cast<const OmnidirectionalCamera*>(m_camera.ptr);
      const View v = currentView();
      const mat4 clipToHdri =
        linalg::mul(worldToHdri, linalg::inverse(linalg::mul(v.projection, v.view)));
      auto along = [&](float2 ndc, float depth)
      {
        const float4 p = linalg::mul(clipToHdri, float4(ndc, depth, 1.f));
        return p.xyz() / p.w;
      };
      for (uint32_t y = 0; y < m_size.y; y++)
      {
        for (uint32_t x = 0; x < m_size.x; x++)
        {
          const float2 ndc((float(x) + 0.5f) / float(m_size.x) * 2.f - 1.f,
            1.f - (float(y) + 0.5f) / float(m_size.y) * 2.f);
          const float3 d = omnidirectional
            ? linalg::mul(worldToHdri, float4(omnidirectional->directionAt(ndc * 0.5f + 0.5f), 0.f))
                .xyz()
            : along(ndc, 1.f) - along(ndc, 0.f);
          m_background[size_t(y) * m_size.x + x] =
            float4(hdri->radianceAlong(linalg::normalize(d)), 1.f);
        }
      }
      m_backgroundBuf.release();
    }
    return &m_background;
  }
  if (!m_renderer || !m_renderer->backgroundImage())
    return nullptr;
  const CacheKey key = m_renderer->backgroundKey();
  if (key != m_backgroundKey || m_background.size() != m_color.size())
  {
    m_backgroundKey = key;
    m_background.resize(m_color.size());
    for (uint32_t y = 0; y < m_size.y; y++)
      for (uint32_t x = 0; x < m_size.x; x++)
        m_background[size_t(y) * m_size.x + x] = m_renderer->backgroundAt(
          float2((float(x) + 0.5f) / float(m_size.x), 1.f - (float(y) + 0.5f) / float(m_size.y)));
    m_backgroundBuf.release();
  }
  return &m_background;
}

static bool blends(const Surface& surface)
{
  const Material* material = surface.material();
  if (const auto* pbr = dynamic_cast<const PhysicallyBasedMaterial*>(material))
    return pbr->alphaMode() == AlphaMode::BLEND;
  if (const auto* matte = dynamic_cast<const MatteMaterial*>(material))
    return matte->alphaMode() == AlphaMode::BLEND;
  return false;
}

static bool blends(const World& world)
{
  for (const auto* inst : world.instances())
  {
    if (!inst || !inst->group())
      continue;
    for (const auto* surf : inst->group()->surfaces())
      if (surf && surf->isValid() && blends(*surf))
        return true;
  }
  return false;
}

static constexpr uint32_t kBlendedLayers = 8;
static constexpr size_t kMaxLights = 64;
static_assert(sizeof(LightRecord) == 64, "LightRecord must match SceneLight");
static_assert(sizeof(Environment) == 208, "Environment must match the shader's");

struct SceneLighting
{
  std::vector<LightRecord> lights;
  Environment environment;
  const HDRILight* hdri{ nullptr };
  mat4 worldToHdri{ linalg::identity };
};

// The lights in view space. The first valid hdri light is the environment.
static SceneLighting sceneLights(const World& world, const mat4& view)
{
  SceneLighting scene;
  bool any = false;
  for (auto* inst : world.instances())
  {
    if (!inst || !inst->group())
      continue;
    const mat4 xfm = linalg::mul(view, inst->xfm());
    for (auto* object : inst->group()->lights())
    {
      auto* light = dynamic_cast<const Light*>(static_cast<const helium::BaseObject*>(object));
      if (!light || !light->isValid())
        continue;
      if (auto* hdri = dynamic_cast<const HDRILight*>(light))
      {
        any = true;
        if (scene.hdri)
          continue;
        scene.hdri = hdri;
        scene.worldToHdri = linalg::mul(hdri->worldToLocal(), linalg::inverse(inst->xfm()));
        scene.environment.toLocal = linalg::mul(hdri->worldToLocal(), linalg::inverse(xfm));
        const auto& coefficients = hdri->coefficients();
        std::copy(coefficients.begin(), coefficients.end(), scene.environment.coefficients);
        continue;
      }
      const size_t first = scene.lights.size();
      light->records(scene.lights);
      for (size_t i = first; i < scene.lights.size(); i++)
        scene.lights[i] = transformLight(scene.lights[i], xfm);
    }
  }
  // The shading treats a surface without lights as unlit, so an environment alone comes with a
  // light that emits nothing.
  if (scene.lights.empty())
  {
    LightRecord r;
    r.direction = linalg::normalize(float3(0.f, -1.f, -1.f));
    r.emission = float3(any ? 0.f : float(M_PI));
    scene.lights.push_back(transformLight(r, view));
  }
  return scene;
}

// ---------------------------------------------------------------------------

void Frame::renderFrame()
{
  auto* state = deviceState();
  wait();
  refInc(helium::RefType::INTERNAL);
  state->taskQueue.enqueue([state]() { state->commitBuffer.flush(); });
  m_future = state->taskQueue.enqueue(
    [this, state]()
    {
      state->renderingSemaphore.frameStart();
      render();
      state->renderingSemaphore.frameEnd();
      if (m_callback)
        m_callback(m_callbackUserData, state->anariDevice, (ANARIFrame)this);
    });
}

void Frame::render()
{
  auto start = std::chrono::steady_clock::now();
  m_uploadedBytes = 0;

  if (m_valid && m_world && m_size.x > 0 && m_size.y > 0)
  {
    const uint32_t sample = beginAccumulation();
    if (auto* omnidirectional = dynamic_cast<const OmnidirectionalCamera*>(m_camera.ptr))
    {
      renderOmnidirectional(*omnidirectional, sample);
    }
    else
    {
      m_view = currentView();
      jitter(sample);
      renderView(
        m_renderer ? m_renderer->background() : float4(0.f, 0.f, 0.f, 1.f), backgroundPixels());
    }
    resolveColor(sample);
  }

  auto end = std::chrono::steady_clock::now();
  m_duration = std::chrono::duration<float>(end - start).count();
}

// Shifts the view within a pixel, by a different amount for each sample of an accumulation.
void Frame::jitter(uint32_t sample)
{
  if (sample == 0)
    return;
  mat4 shift = linalg::identity;
  shift[3][0] = (2.f * radicalInverse(sample, 2) - 1.f) / float(m_size.x);
  shift[3][1] = (2.f * radicalInverse(sample, 3) - 1.f) / float(m_size.y);
  m_view.projection = linalg::mul(shift, m_view.projection);
}

// Renders m_view into the frame's buffers, which are m_size large.
void Frame::renderView(const float4& background, const std::vector<float4>* backgroundImage)
{
  auto* state = deviceState();

  if (state->wgpuDevice)
  {
    if (!m_peelBuffers && blends(*m_world))
    {
      m_peelBuffers = true;
      releaseFrameBuffers();
    }
    if (!m_gpuResourcesInitialized)
      initComputeResources();

    if (m_gpuResourcesInitialized)
    {
      WGPUDevice device = state->wgpuDevice;
      WGPUQueue queue = state->wgpuQueue;
      uint32_t numPixels = m_size.x * m_size.y;
      const uint64_t uploadedBefore = state->uploadedBytes;
      for (auto& pool : m_uniformPools)
        pool.second.used = 0;
      const uint32_t aux = auxMask();
      const uint64_t auxSize = auxBytes(aux, numPixels);
      std::vector<DrawRecord> draws;
      const uint64_t colorStorageBytes = numPixels * 16ULL * (m_peelBuffers ? 2 : 1);
      const uint64_t depthStorageBytes = numPixels * 4ULL * (m_peelBuffers ? 4 : 1);
      bool resolveBlended = false;

      const float4 bgc = background;

      WGPUCommandEncoderDescriptor ceDesc{};
      ceDesc.nextInChain = nullptr;
      ceDesc.label = WGPUStringView{ "anari_cmd_encoder", 17 };
      WGPUCommandEncoder encoder = wgpuDeviceCreateCommandEncoder(device, &ceDesc);

      {
        struct ClearUniforms
        {
          float bgColor[4];
          uint32_t width, height, auxMask, keepColor;
        } cp{};
        cp.bgColor[0] = bgc.x;
        cp.bgColor[1] = bgc.y;
        cp.bgColor[2] = bgc.z;
        cp.bgColor[3] = bgc.w;
        cp.width = m_size.x;
        cp.height = m_size.y;
        cp.auxMask = aux;
        if (backgroundImage)
        {
          const uint64_t bytes = backgroundImage->size() * sizeof(float4);
          if (!m_backgroundBuf.buffer)
            m_backgroundBuf.upload(state, backgroundImage->data(), bytes, "anari_background");
          wgpuCommandEncoderCopyBufferToBuffer(
            encoder, m_backgroundBuf.buffer, 0, m_colorStorageBuf, 0, bytes);
          cp.keepColor = 1;
        }

        WGPUBuffer ub = uniformBuffer(&cp, sizeof(cp));

        WGPUBindGroupEntry be[4]{};
        be[0] = { nullptr, 0, m_colorStorageBuf, 0, numPixels * 16ULL };
        be[1] = { nullptr, 1, m_depthStorageBuf, 0, numPixels * 4ULL };
        be[2] = { nullptr, 2, ub, 0, sizeof(cp) };
        be[3] = { nullptr, 3, m_auxStorageBuf, 0, auxSize };

        WGPUBindGroupDescriptor bgd{};
        bgd.nextInChain = nullptr;
        bgd.layout = m_clearBGL;
        bgd.entryCount = 4;
        bgd.entries = be;
        WGPUBindGroup bg = wgpuDeviceCreateBindGroup(device, &bgd);

        WGPUComputePassDescriptor passDesc{};
        passDesc.nextInChain = nullptr;
        passDesc.label = WGPUStringView{ "anari_clear_pass", 16 };
        passDesc.timestampWrites = nullptr;
        WGPUComputePassEncoder pass = wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
        wgpuComputePassEncoderSetPipeline(pass, m_clearPipeline);
        wgpuComputePassEncoderSetBindGroup(pass, 0, bg, 0, nullptr);
        wgpuComputePassEncoderDispatchWorkgroups(pass, (numPixels + 255) / 256, 1, 1);
        wgpuComputePassEncoderEnd(pass);
        wgpuComputePassEncoderRelease(pass);
        wgpuBindGroupRelease(bg);
      }

      {
        const mat4 view = m_view.view;
        const mat4 proj = m_view.projection;
        mat4 vp = linalg::mul(proj, view);
        const uint32_t parallel = m_view.orthographic ? 1 : 0;

        float ambientRad = m_renderer ? m_renderer->ambientRadiance() : 0.3f;
        const SceneLighting lighting = sceneLights(*m_world, view);
        if (lighting.lights.size() > kMaxLights)
          reportOnce(ANARI_SEVERITY_WARNING,
            "more than 64 light samples; the rest are ignored. A quad or ring light takes 16.");
        const uint32_t numLights = uint32_t(std::min(lighting.lights.size(), kMaxLights));
        struct LightUniforms
        {
          LightRecord lights[kMaxLights];
          Environment environment;
        };
        auto lightUniforms = std::make_unique<LightUniforms>();
        std::copy_n(lighting.lights.begin(), numLights, lightUniforms->lights);
        lightUniforms->environment = lighting.environment;
        const uint64_t lightSize = sizeof(LightUniforms);
        WGPUBuffer lightBuf = uniformBuffer(lightUniforms.get(), lightSize);

        struct Peel
        {
          uint32_t slice;
          uint32_t previous;
          bool depth;
          bool color;
        };
        auto drawSurface = [&](
                             const Instance* inst, const Surface* surf, uint32_t drawId, Peel peel)
        {
          mat4 model = inst->xfm();
          mat4 mvp = linalg::mul(vp, model);
          const mat4 modelView = linalg::mul(view, model);
          const mat4 normalMatrix = linalg::transpose(linalg::inverse(modelView));
          const mat4 clipToModel = linalg::inverse(mvp);

          {
            const auto* material = surf->material();
            uint32_t shape = SHAPE_TRIANGLES;
            bool quads = false;
            const GeometryBuffers* geom = geometryBuffers(state, surf->geometry(), shape, quads);
            if (!geom)
              return;
            const SurfaceBuffers& surfColors = colorBuffers(state, *surf);

            const uint32_t count = geom->count;
            const bool norm = geom->normals.buffer != nullptr;
            const bool twoSided = dynamic_cast<const IsosurfaceGeometry*>(surf->geometry());
            const bool col = surfColors.colors.buffer != nullptr;
            const bool perPrimitive = surfColors.perPrimitive;
            const ImageSampler* image =
              material ? dynamic_cast<const ImageSampler*>(material->colorSampler()) : nullptr;
            const CachedBuffer& normals = norm ? geom->normals : m_defaultBuf;
            const CachedBuffer& colors = col ? surfColors.colors : m_defaultBuf;
            const CachedBuffer& texels = texelBuffer(state, image, m_defaultBuf);

            WGPUBuffer posBuf = geom->positions.buffer;
            WGPUBuffer normBuf = normals.buffer;
            WGPUBuffer colBuf = colors.buffer;
            WGPUBuffer idxBuf = geom->indices.buffer;
            WGPUBuffer texBuf = texels.buffer;
            const uint64_t posSize = geom->positions.size;
            const uint64_t normSize = normals.size;
            const uint64_t colSize = colors.size;
            const uint64_t idxSize = geom->indices.size;
            const uint64_t texSize = texels.size;

            auto* pbrMat = dynamic_cast<const PhysicallyBasedMaterial*>(surf->material());
            auto* matteMat = dynamic_cast<const MatteMaterial*>(surf->material());

            if (pbrMat)
            {
              struct PBRUniforms
              {
                float mvp[16];
                float modelView[16];
                float normalMatrix[16];
                float projection[16];
                float clipToModel[16];
                float baseColor[4];
                float emissive[4];
                float metallicRoughness[4];
                float ambientRadiance;
                uint32_t numLights, parallel, shape;
                uint32_t width, height, numPrimitives, hasNormals;
                uint32_t hasColors;
                uint32_t alphaMode;
                float alphaCutoff;
                uint32_t quads;
                uint32_t auxMask, drawId, peelSlice, peelPrevious;
                ImageUniforms image;
              } pu{};

              copyMatrix(pu.mvp, mvp);
              copyMatrix(pu.modelView, modelView);
              copyMatrix(pu.normalMatrix, normalMatrix);
              copyMatrix(pu.projection, proj);
              copyMatrix(pu.clipToModel, clipToModel);
              float4 bc = pbrMat->baseColor();
              pu.baseColor[0] = bc.x;
              pu.baseColor[1] = bc.y;
              pu.baseColor[2] = bc.z;
              pu.baseColor[3] = bc.w * pbrMat->opacity();
              float3 em = pbrMat->emissive();
              pu.emissive[0] = em.x;
              pu.emissive[1] = em.y;
              pu.emissive[2] = em.z;
              pu.emissive[3] = pbrMat->emissiveStrength();
              pu.metallicRoughness[0] = pbrMat->metallic();
              pu.metallicRoughness[1] = pbrMat->roughness();
              pu.metallicRoughness[2] = pu.metallicRoughness[3] = 0.f;
              pu.ambientRadiance = ambientRad;
              pu.numLights = numLights;
              pu.parallel = parallel;
              pu.shape = shape;
              pu.width = m_size.x;
              pu.height = m_size.y;
              pu.numPrimitives = count;
              pu.hasNormals = norm ? (twoSided ? 2 : 1) : 0;
              pu.hasColors = col ? (perPrimitive ? 2 : 1) : 0;
              pu.alphaMode = static_cast<uint32_t>(pbrMat->alphaMode());
              pu.alphaCutoff = pbrMat->alphaCutoff();
              pu.quads = quads ? 1 : 0;
              pu.auxMask = aux;
              pu.drawId = drawId;
              pu.peelSlice = peel.slice;
              pu.peelPrevious = peel.previous;
              pu.image = imageUniforms(image);

              WGPUBuffer ub = uniformBuffer(&pu, sizeof(pu));

              WGPUBindGroup bg = makeBindGroup(device, m_pbrBGL,
                { { m_colorStorageBuf, colorStorageBytes },
                  { m_depthStorageBuf, depthStorageBytes }, { ub, sizeof(pu) }, { posBuf, posSize },
                  { normBuf, normSize }, { colBuf, colSize }, { idxBuf, idxSize },
                  { texBuf, texSize }, { lightBuf, lightSize }, { m_auxStorageBuf, auxSize } });

              const SlangPipelines* sp = pbrMat->slangOverride().active()
                ? slangPipelines(
                    device, "pbr", m_pbrBGL, "pbr_main", "pbr_depth_main", pbrMat->slangOverride())
                : nullptr;
              WGPUComputePipeline depthPipeline = sp ? sp->depth : m_pbrDepthPipeline;
              WGPUComputePipeline colorPipeline = sp ? sp->color : m_pbrPipeline;
              SlangBindGroups slangGroups = sp
                ? makeSlangBindGroups(device, queue, sp, pbrMat->slangOverride())
                : SlangBindGroups{};

              WGPUComputePassDescriptor passDesc{};
              passDesc.nextInChain = nullptr;
              passDesc.label = WGPUStringView{ "anari_pbr_pass", 14 };
              passDesc.timestampWrites = nullptr;
              if (peel.depth)
              {
                WGPUComputePassEncoder dpass =
                  wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
                wgpuComputePassEncoderSetPipeline(dpass, depthPipeline);
                wgpuComputePassEncoderSetBindGroup(dpass, 0, bg, 0, nullptr);
                for (const auto& group : slangGroups.groups)
                  wgpuComputePassEncoderSetBindGroup(dpass, group.first, group.second, 0, nullptr);
                wgpuComputePassEncoderDispatchWorkgroups(dpass, (count + 255) / 256, 1, 1);
                wgpuComputePassEncoderEnd(dpass);
                wgpuComputePassEncoderRelease(dpass);
              }
              if (peel.color)
              {
                WGPUComputePassEncoder pass =
                  wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
                wgpuComputePassEncoderSetPipeline(pass, colorPipeline);
                wgpuComputePassEncoderSetBindGroup(pass, 0, bg, 0, nullptr);
                for (const auto& group : slangGroups.groups)
                  wgpuComputePassEncoderSetBindGroup(pass, group.first, group.second, 0, nullptr);
                wgpuComputePassEncoderDispatchWorkgroups(pass, (count + 255) / 256, 1, 1);
                wgpuComputePassEncoderEnd(pass);
                wgpuComputePassEncoderRelease(pass);
              }
              wgpuBindGroupRelease(bg);
              for (const auto& group : slangGroups.groups)
                wgpuBindGroupRelease(group.second);
              for (WGPUBuffer buffer : slangGroups.buffers)
                wgpuBufferRelease(buffer);
            }
            else
            {
              float4 matColor = matteMat ? matteMat->color() : float4(0.8f, 0.8f, 0.8f, 1.f);

              struct RasterUniforms
              {
                float mvp[16];
                float modelView[16];
                float normalMatrix[16];
                float projection[16];
                float clipToModel[16];
                float materialColor[4];
                float ambientRadiance;
                uint32_t numLights, parallel, shape;
                uint32_t width, height, numPrimitives, hasNormals;
                uint32_t hasColors, alphaMode;
                float alphaCutoff;
                uint32_t quads;
                uint32_t auxMask, drawId, peelSlice, peelPrevious;
                ImageUniforms image;
              } ru{};

              copyMatrix(ru.mvp, mvp);
              copyMatrix(ru.modelView, modelView);
              copyMatrix(ru.normalMatrix, normalMatrix);
              copyMatrix(ru.projection, proj);
              copyMatrix(ru.clipToModel, clipToModel);
              ru.materialColor[0] = matColor.x;
              ru.materialColor[1] = matColor.y;
              ru.materialColor[2] = matColor.z;
              ru.materialColor[3] = matColor.w * (matteMat ? matteMat->opacity() : 1.f);
              ru.ambientRadiance = ambientRad;
              ru.numLights = numLights;
              ru.parallel = parallel;
              ru.shape = shape;
              ru.width = m_size.x;
              ru.height = m_size.y;
              ru.numPrimitives = count;
              ru.hasNormals = norm ? (twoSided ? 2 : 1) : 0;
              ru.hasColors = col ? (perPrimitive ? 2 : 1) : 0;
              ru.alphaMode = matteMat ? static_cast<uint32_t>(matteMat->alphaMode()) : 0;
              ru.alphaCutoff = matteMat ? matteMat->alphaCutoff() : 0.5f;
              ru.quads = quads ? 1 : 0;
              ru.auxMask = aux;
              ru.drawId = drawId;
              ru.peelSlice = peel.slice;
              ru.peelPrevious = peel.previous;
              ru.image = imageUniforms(image);

              WGPUBuffer ub = uniformBuffer(&ru, sizeof(ru));

              WGPUBindGroup bg = makeBindGroup(device, m_rasterBGL,
                { { m_colorStorageBuf, colorStorageBytes },
                  { m_depthStorageBuf, depthStorageBytes }, { ub, sizeof(ru) }, { posBuf, posSize },
                  { normBuf, normSize }, { colBuf, colSize }, { idxBuf, idxSize },
                  { texBuf, texSize }, { lightBuf, lightSize }, { m_auxStorageBuf, auxSize } });

              const SlangPipelines* sp = matteMat && matteMat->slangOverride().active()
                ? slangPipelines(
                    device, "raster", m_rasterBGL, "main", "depth_main", matteMat->slangOverride())
                : nullptr;
              WGPUComputePipeline depthPipeline = sp ? sp->depth : m_rasterDepthPipeline;
              WGPUComputePipeline colorPipeline = sp ? sp->color : m_rasterPipeline;
              SlangBindGroups slangGroups = sp
                ? makeSlangBindGroups(device, queue, sp, matteMat->slangOverride())
                : SlangBindGroups{};

              WGPUComputePassDescriptor passDesc{};
              passDesc.nextInChain = nullptr;
              passDesc.label = WGPUStringView{ "anari_raster_pass", 17 };
              passDesc.timestampWrites = nullptr;
              if (peel.depth)
              {
                WGPUComputePassEncoder dpass =
                  wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
                wgpuComputePassEncoderSetPipeline(dpass, depthPipeline);
                wgpuComputePassEncoderSetBindGroup(dpass, 0, bg, 0, nullptr);
                for (const auto& group : slangGroups.groups)
                  wgpuComputePassEncoderSetBindGroup(dpass, group.first, group.second, 0, nullptr);
                wgpuComputePassEncoderDispatchWorkgroups(dpass, (count + 255) / 256, 1, 1);
                wgpuComputePassEncoderEnd(dpass);
                wgpuComputePassEncoderRelease(dpass);
              }
              if (peel.color)
              {
                WGPUComputePassEncoder pass =
                  wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
                wgpuComputePassEncoderSetPipeline(pass, colorPipeline);
                wgpuComputePassEncoderSetBindGroup(pass, 0, bg, 0, nullptr);
                for (const auto& group : slangGroups.groups)
                  wgpuComputePassEncoderSetBindGroup(pass, group.first, group.second, 0, nullptr);
                wgpuComputePassEncoderDispatchWorkgroups(pass, (count + 255) / 256, 1, 1);
                wgpuComputePassEncoderEnd(pass);
                wgpuComputePassEncoderRelease(pass);
              }
              wgpuBindGroupRelease(bg);
              for (const auto& group : slangGroups.groups)
                wgpuBindGroupRelease(group.second);
              for (WGPUBuffer buffer : slangGroups.buffers)
                wgpuBufferRelease(buffer);
            }
          }
        };

        struct BlendedSurface
        {
          const Instance* instance;
          const Surface* surface;
          uint32_t drawId;
        };
        std::vector<BlendedSurface> blended;
        for (auto* inst : m_world->instances())
        {
          if (!inst || !inst->group())
            continue;
          for (auto* surf : inst->group()->surfaces())
          {
            if (!surf || !surf->isValid())
              continue;
            const uint32_t drawId = uint32_t(draws.size());
            draws.push_back({ surf->id(), inst->id(), surf->geometry() });
            if (m_peelBuffers && blends(*surf))
              blended.push_back({ inst, surf, drawId });
            else
              drawSurface(inst, surf, drawId, { 0, 0, true, true });
          }
        }

        if (!blended.empty())
        {
          const uint64_t colorSlice = numPixels * 16ULL;
          const uint64_t depthSlice = numPixels * 4ULL;
          wgpuCommandEncoderCopyBufferToBuffer(
            encoder, m_peelColorClear.buffer, 0, m_colorStorageBuf, colorSlice, colorSlice);
          for (uint32_t layer = 0; layer < kBlendedLayers; layer++)
          {
            const uint32_t slice = layer == 0 ? 1 : 2 + (layer + 1) % 2;
            const uint32_t previous = layer == 0 ? 0 : layer == 1 ? 1 : 2 + layer % 2;
            wgpuCommandEncoderCopyBufferToBuffer(encoder, m_peelDepthClear.buffer, 0,
              m_depthStorageBuf, slice * depthSlice, depthSlice);
            for (const auto& b : blended)
              drawSurface(b.instance, b.surface, b.drawId, { slice, previous, true, false });
            for (const auto& b : blended)
              drawSurface(b.instance, b.surface, b.drawId, { slice, previous, false, true });
          }
          resolveBlended = true;
        }
      }

      const mat4 volVP = linalg::mul(m_view.projection, m_view.view);
      const float samplingRate = m_renderer ? m_renderer->volumeSamplingRate() : 0.5f;
      const uint64_t depthBytes = numPixels * sizeof(uint32_t);
      bool surfaceDepthCopied = false;

      for (auto* inst : m_world->instances())
      {
        if (!inst || !inst->group())
          continue;
        for (auto* vol : inst->group()->volumes())
        {
          auto* tfVol = dynamic_cast<const TransferFunction1DVolume*>(vol);
          if (!tfVol || !tfVol->isValid())
            continue;
          const StructuredRegularField& field = *tfVol->field();

          if (!surfaceDepthCopied)
          {
            m_surfaceDepthBuf.reserve(state, depthBytes, "anari_vol_surface_depth");
            wgpuCommandEncoderCopyBufferToBuffer(
              encoder, m_depthStorageBuf, 0, m_surfaceDepthBuf.buffer, 0, depthBytes);
            surfaceDepthCopied = true;
          }

          const auto* unstructured = dynamic_cast<const UnstructuredField*>(&field);
          if (unstructured && !unstructured->mesh().empty())
          {
            const TetMesh& mesh = unstructured->mesh();
            const uint64_t vertexBytes = mesh.vertices.size() * sizeof(float4);
            const uint64_t tetBytes = mesh.tets.size() * sizeof(uint32_t);
            const uint64_t shellBytes = mesh.shell.size() * sizeof(uint32_t);
            if (std::max({ vertexBytes, tetBytes, shellBytes }) <= m_maxBindingBytes)
            {
              const float2 range = tfVol->valueRange();
              MeshUniforms mu{};
              copyMatrix(mu.inverseViewProjection, linalg::inverse(volVP));
              copyMatrix(mu.viewProjection, volVP);
              copyMatrix(mu.worldToObject, linalg::inverse(inst->xfm()));
              const float3 eye = m_view.eye;
              for (int a = 0; a < 3; a++)
              {
                mu.eye[a] = eye[a];
                mu.lower[a] = mesh.lower[a];
                mu.upper[a] = mesh.upper[a];
              }
              mu.valueMin = range.x;
              mu.valueScale = range.y != range.x ? 1.f / (range.y - range.x) : 0.f;
              mu.unitDistance = tfVol->unitDistance();
              mu.bins = float(TransferFunction1DVolume::kIntegralBins);
              mu.width = m_size.x;
              mu.height = m_size.y;
              mu.orthographic = m_view.orthographic ? 1u : 0u;
              mu.cellValues = mesh.cellValues ? 1u : 0u;
              mu.vertexCount = mesh.vertexCount;
              mu.nodeCount = mesh.nodeCount;
              mu.maxSteps = mesh.maxSteps();
              mu.auxMask = aux;
              mu.drawId = uint32_t(draws.size());
              draws.push_back({ vol->id(), inst->id(), nullptr });

              MeshBuffers& meshBuffers = unstructured->meshBuffers();
              const CacheKey meshKey = CacheKey().add(field.lastFinalized());
              if (meshBuffers.key != meshKey)
              {
                meshBuffers.key = meshKey;
                meshBuffers.vertices.upload(
                  state, mesh.vertices.data(), vertexBytes, "anari_mesh_vertices");
                meshBuffers.tets.upload(state, mesh.tets.data(), tetBytes, "anari_mesh_tets");
                meshBuffers.shell.upload(state, mesh.shell.data(), shellBytes, "anari_mesh_shell");
              }
              VolumeBuffers& volumeBuffers = tfVol->buffers();
              const CacheKey volumeKey = CacheKey().add(tfVol->lastFinalized());
              if (volumeBuffers.integralKey != volumeKey)
              {
                volumeBuffers.integralKey = volumeKey;
                const std::vector<float4> table = tfVol->integralTable();
                volumeBuffers.integral.upload(
                  state, table.data(), table.size() * sizeof(float4), "anari_mesh_integral");
              }

              WGPUBindGroup bg = makeBindGroup(device, m_volumeBGL,
                { { m_colorStorageBuf, numPixels * 16ULL }, { m_depthStorageBuf, depthBytes },
                  { uniformBuffer(&mu, sizeof(mu)), sizeof(mu) },
                  { meshBuffers.vertices.buffer, vertexBytes },
                  { meshBuffers.tets.buffer, tetBytes }, { m_auxStorageBuf, auxSize },
                  { meshBuffers.shell.buffer, shellBytes },
                  { volumeBuffers.integral.buffer, volumeBuffers.integral.size },
                  { m_surfaceDepthBuf.buffer, depthBytes } });
              WGPUComputePassDescriptor passDesc{};
              passDesc.label = WGPUStringView{ "anari_mesh_pass", 15 };
              WGPUComputePassEncoder pass = wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
              wgpuComputePassEncoderSetPipeline(pass, m_meshPipeline);
              wgpuComputePassEncoderSetBindGroup(pass, 0, bg, 0, nullptr);
              wgpuComputePassEncoderDispatchWorkgroups(pass, (numPixels + 255) / 256, 1, 1);
              wgpuComputePassEncoderEnd(pass);
              wgpuComputePassEncoderRelease(pass);
              wgpuBindGroupRelease(bg);
              continue;
            }
            reportOnce(ANARI_SEVERITY_PERFORMANCE_WARNING,
              "unstructured field: the mesh does not fit a buffer of this device, so the volume "
              "shows the field sampled onto a regular grid");
          }

          const mat4 textureToWorld = volumeTextureToWorld(field, inst->xfm());
          const float baseStep = field.stepSize() / samplingRate;
          const uint3 dims = field.dims();
          const float3 spacing = field.spacing();
          const uint3 cellDims = field.cellDims();
          const float2 range = tfVol->valueRange();
          const auto& values = field.values();
          const auto& colors = tfVol->colors();
          const auto& opacities = tfVol->opacities();
          const auto& ranges = field.cellRanges();

          VolumeUniforms vu{};
          copyMatrix(vu.inverseViewProjection, linalg::inverse(volVP));
          copyMatrix(vu.viewProjection, volVP);
          copyMatrix(vu.worldToTexture, linalg::inverse(textureToWorld));
          vu.dims[0] = float(dims.x);
          vu.dims[1] = float(dims.y);
          vu.dims[2] = float(dims.z);
          vu.spacing[0] = spacing.x;
          vu.spacing[1] = spacing.y;
          vu.spacing[2] = spacing.z;
          vu.cellDims[0] = float(cellDims.x);
          vu.cellDims[1] = float(cellDims.y);
          vu.cellDims[2] = float(cellDims.z);
          vu.cellDims[3] = float(StructuredRegularField::kCellSize);
          const float3 eye = m_view.eye;
          vu.eye[0] = eye.x;
          vu.eye[1] = eye.y;
          vu.eye[2] = eye.z;
          vu.valueMin = range.x;
          vu.valueScale = range.y != range.x ? 1.f / (range.y - range.x) : 0.f;
          vu.baseStep = baseStep;
          vu.unitDistance = tfVol->unitDistance();
          vu.width = m_size.x;
          vu.height = m_size.y;
          vu.colorCount = uint32_t(colors.size());
          vu.opacityCount = uint32_t(opacities.size());
          vu.maxSteps = volumeMaxSteps(textureToWorld, baseStep);
          vu.nearest = field.nearestFilter() ? 1u : 0u;
          vu.orthographic = m_view.orthographic ? 1u : 0u;
          vu.cellCount = uint32_t(ranges.size());
          vu.auxMask = aux;
          vu.drawId = uint32_t(draws.size());
          draws.push_back({ vol->id(), inst->id(), nullptr });

          const uint64_t voxelBytes = values.size() * sizeof(float);
          const uint64_t cellBytes = ranges.size() * sizeof(float2);
          FieldBuffers& fieldBuffers = field.buffers();
          const CacheKey fieldKey = CacheKey().add(field.lastFinalized());
          if (fieldBuffers.key != fieldKey)
          {
            fieldBuffers.key = fieldKey;
            fieldBuffers.voxels.upload(state, values.data(), voxelBytes, "anari_vol_data");
            fieldBuffers.ranges.upload(state, ranges.data(), cellBytes, "anari_vol_ranges");
          }

          VolumeBuffers& volumeBuffers = tfVol->buffers();
          const CacheKey volumeKey = CacheKey().add(tfVol->lastFinalized());
          if (volumeBuffers.key != volumeKey)
          {
            volumeBuffers.key = volumeKey;
            std::vector<float> tables(colors.size() * 4 + opacities.size());
            std::memcpy(tables.data(), colors.data(), colors.size() * sizeof(float4));
            std::copy(opacities.begin(), opacities.end(), tables.begin() + colors.size() * 4);
            const std::vector<float2> extremes = tfVol->opacityExtremes();
            volumeBuffers.tables.upload(
              state, tables.data(), tables.size() * sizeof(float), "anari_vol_tables");
            volumeBuffers.extremes.upload(
              state, extremes.data(), extremes.size() * sizeof(float2), "anari_vol_extremes");
          }
          volumeBuffers.cells.reserve(state, cellBytes, "anari_vol_cells");

          WGPUBuffer ub = uniformBuffer(&vu, sizeof(vu));
          WGPUBuffer voxBuf = fieldBuffers.voxels.buffer;
          WGPUBuffer rangeBuf = fieldBuffers.ranges.buffer;
          WGPUBuffer tableBuf = volumeBuffers.tables.buffer;
          WGPUBuffer extBuf = volumeBuffers.extremes.buffer;
          WGPUBuffer cellBuf = volumeBuffers.cells.buffer;
          const uint64_t tableBytes = volumeBuffers.tables.size;
          const uint64_t extremesBytes = volumeBuffers.extremes.size;

          WGPUBindGroup classifyBG = makeBindGroup(device, m_volumeClassifyBGL,
            { { 2, ub, sizeof(vu) }, { 7, rangeBuf, cellBytes }, { 9, extBuf, extremesBytes },
              { 10, cellBuf, cellBytes } });
          WGPUBindGroup marchBG = makeBindGroup(device, m_volumeBGL,
            { { m_colorStorageBuf, numPixels * 16ULL }, { m_depthStorageBuf, depthBytes },
              { ub, sizeof(vu) }, { voxBuf, voxelBytes }, { tableBuf, tableBytes },
              { m_auxStorageBuf, auxSize }, { cellBuf, cellBytes }, { rangeBuf, cellBytes },
              { m_surfaceDepthBuf.buffer, depthBytes } });

          WGPUComputePassDescriptor passDesc{};
          passDesc.label = WGPUStringView{ "anari_volume_pass", 17 };
          WGPUComputePassEncoder pass = wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
          const uint32_t rows = (vu.cellCount + 65535u) / 65536u;
          const uint32_t columns = std::min((vu.cellCount + 63u) / 64u, 1024u);
          wgpuComputePassEncoderSetPipeline(pass, m_volumeClassifyPipeline);
          wgpuComputePassEncoderSetBindGroup(pass, 0, classifyBG, 0, nullptr);
          wgpuComputePassEncoderDispatchWorkgroups(pass, columns, rows, 1);
          wgpuComputePassEncoderSetPipeline(pass, m_volumePipeline);
          wgpuComputePassEncoderSetBindGroup(pass, 0, marchBG, 0, nullptr);
          wgpuComputePassEncoderDispatchWorkgroups(pass, (numPixels + 255) / 256, 1, 1);
          wgpuComputePassEncoderEnd(pass);
          wgpuComputePassEncoderRelease(pass);

          wgpuBindGroupRelease(classifyBG);
          wgpuBindGroupRelease(marchBG);
        }
      }

      if (resolveBlended)
      {
        struct ResolveUniforms
        {
          float unused[4];
          uint32_t width, height, auxMask, keepColor;
        } resolve{};
        resolve.width = m_size.x;
        resolve.height = m_size.y;
        WGPUBindGroup bg = makeBindGroup(device, m_clearBGL,
          { { m_colorStorageBuf, colorStorageBytes }, { m_depthStorageBuf, depthStorageBytes },
            { uniformBuffer(&resolve, sizeof(resolve)), sizeof(resolve) },
            { m_auxStorageBuf, auxSize } });
        WGPUComputePassDescriptor passDesc{};
        passDesc.label = WGPUStringView{ "anari_resolve_pass", 18 };
        WGPUComputePassEncoder pass = wgpuCommandEncoderBeginComputePass(encoder, &passDesc);
        wgpuComputePassEncoderSetPipeline(pass, m_resolvePipeline);
        wgpuComputePassEncoderSetBindGroup(pass, 0, bg, 0, nullptr);
        wgpuComputePassEncoderDispatchWorkgroups(pass, (numPixels + 255) / 256, 1, 1);
        wgpuComputePassEncoderEnd(pass);
        wgpuComputePassEncoderRelease(pass);
        wgpuBindGroupRelease(bg);
      }

      const uint64_t colorBytes = numPixels * sizeof(float) * 4;
      const bool readDepth = !m_depthBuffer.empty();
      wgpuCommandEncoderCopyBufferToBuffer(
        encoder, m_colorStorageBuf, 0, m_readbackBuffer, 0, colorBytes);
      if (readDepth)
        wgpuCommandEncoderCopyBufferToBuffer(
          encoder, m_depthStorageBuf, 0, m_readbackBuffer, colorBytes, numPixels * sizeof(float));
      const uint64_t auxStart = colorBytes + numPixels * sizeof(float);
      if (aux)
        wgpuCommandEncoderCopyBufferToBuffer(
          encoder, m_auxStorageBuf, 0, m_readbackBuffer, auxStart, auxSize);

      WGPUCommandBufferDescriptor cbDesc{};
      cbDesc.nextInChain = nullptr;
      cbDesc.label = WGPUStringView{ "anari_cmd_buf", 13 };
      WGPUCommandBuffer cmdBuf = wgpuCommandEncoderFinish(encoder, &cbDesc);
      wgpuQueueSubmit(queue, 1, &cmdBuf);
      wgpuCommandBufferRelease(cmdBuf);
      wgpuCommandEncoderRelease(encoder);

      MapContext mapCtx;
      WGPUBufferMapCallbackInfo mci{};
      mci.nextInChain = nullptr;
      mci.mode = WGPUCallbackMode_AllowProcessEvents;
      mci.callback = bufferMapCallback;
      mci.userdata1 = &mapCtx;
      uint64_t rbSize =
        aux ? auxStart + auxSize : colorBytes + (readDepth ? numPixels * sizeof(float) : 0);
      waitFor(state->wgpuInstance,
        wgpuBufferMapAsync(m_readbackBuffer, WGPUMapMode_Read, 0, rbSize, mci), mapCtx.done);
      if (mapCtx.done && mapCtx.status == WGPUMapAsyncStatus_Success)
      {
        const float* mapped =
          (const float*)wgpuBufferGetConstMappedRange(m_readbackBuffer, 0, rbSize);
        if (mapped)
        {
          const float* depth = readDepth ? mapped + numPixels * 4 : nullptr;
          const uint32_t* auxData =
            aux ? reinterpret_cast<const uint32_t*>(mapped) + numPixels * 5 : nullptr;
          const uint32_t stride = auxStride(aux);
          const mat4 viewToWorld = linalg::transpose(m_view.view);
          auto vec3At = [](const uint32_t* words)
          {
            float3 v;
            std::memcpy(&v, words, sizeof(v));
            return v;
          };
          for (uint32_t y = 0; y < m_size.y; y++)
          {
            for (uint32_t x = 0; x < m_size.x; x++)
            {
              uint32_t i = y * m_size.x + x;
              float4 c{ mapped[i * 4], mapped[i * 4 + 1], mapped[i * 4 + 2], mapped[i * 4 + 3] };
              PixelSample s(c);
              if (depth && depth[i] < 1.f)
                s.depth = depth[i];
              writeSample(x, y, s);
              if (!auxData)
                continue;
              const uint32_t* px = auxData + size_t(i) * stride;
              if ((aux & kAuxIds) && px[1] < draws.size())
              {
                const DrawRecord& draw = draws[px[1]];
                s.primId = draw.geometry
                  ? draw.geometry->primitiveId(draw.geometry->shadedPrimitive(px[0]))
                  : px[0];
                s.objId = draw.objectId;
                s.instId = draw.instanceId;
              }
              if (aux & kAuxNormal)
                s.normal =
                  linalg::mul(viewToWorld, float4(vec3At(px + auxNormalOffset(aux)), 0.f)).xyz();
              if (aux & kAuxAlbedo)
                s.albedo = vec3At(px + auxAlbedoOffset(aux));
              writeChannels(x, y, s);
            }
          }
        }
        wgpuBufferUnmap(m_readbackBuffer);
      }
      m_uploadedBytes += state->uploadedBytes - uploadedBefore;
    }
    else
    {
      softwareRender(background, backgroundImage);
    }
  }
  else
  {
    softwareRender(background, backgroundImage);
  }

  depthToDistance();
}

// Renders the six faces of a cube around the camera at a quarter of the frame's width, which
// is the resolution of the frame along its equator, then looks every pixel up in them.
void Frame::renderOmnidirectional(const OmnidirectionalCamera& camera, uint32_t sample)
{
  struct Face
  {
    std::vector<float4> color;
    std::vector<float> depth;
    std::vector<uint32_t> primId, objId, instId;
    std::vector<uint8_t> normal, albedo;
  };
  auto swapBuffers = [&](Face& f)
  {
    m_color.swap(f.color);
    m_depthBuffer.swap(f.depth);
    m_primIdBuffer.swap(f.primId);
    m_objIdBuffer.swap(f.objId);
    m_instIdBuffer.swap(f.instId);
    m_normalBuffer.swap(f.normal);
    m_albedoBuffer.swap(f.albedo);
  };

  const uint2 size = m_size;
  const uint32_t n = std::max({ 1u, (size.x + 3) / 4, (size.y + 1) / 2 });
  Face output, faces[6];
  swapBuffers(output);
  m_size = uint2(n, n);
  for (int i = 0; i < 6; i++)
  {
    resizeBuffers();
    m_view.view = camera.faceView(i);
    m_view.projection = linalg::identity;
    m_view.projection[2] = { 0.f, 0.f, kFar / (kNear - kFar), -1.f };
    m_view.projection[3] = { 0.f, 0.f, kFar * kNear / (kNear - kFar), 0.f };
    m_view.eye = camera.position();
    m_view.orthographic = false;
    jitter(sample);
    renderView(float4(0.f), nullptr);
    swapBuffers(faces[i]);
  }
  m_size = size;
  swapBuffers(output);
  m_zBuffer.resize(size_t(size.x) * size.y);

  const std::vector<float4>* backgroundImage = backgroundPixels();
  const float4 background = m_renderer ? m_renderer->background() : float4(0.f, 0.f, 0.f, 1.f);
  const size_t normalBytes = m_normalBuffer.size() / m_color.size();
  const size_t albedoBytes = m_albedoBuffer.size() / m_color.size();
  for (uint32_t y = 0; y < size.y; y++)
  {
    for (uint32_t x = 0; x < size.x; x++)
    {
      float2 at;
      const Face& face =
        faces[camera.faceAt(camera.directionAt(float2((float(x) + 0.5f) / float(size.x),
                              (float(y) + 0.5f) / float(size.y))),
          at)];
      const float2 p = linalg::clamp(at * float(n) - 0.5f, float2(0.f), float2(float(n - 1)));
      const uint2 p0(uint32_t(p.x), uint32_t(p.y));
      const uint2 p1 = linalg::min(p0 + 1u, uint2(n - 1));
      const float2 t = p - float2(p0);
      auto texel = [&](uint32_t px, uint32_t py) { return face.color[size_t(py) * n + px]; };
      const float4 color = linalg::lerp(linalg::lerp(texel(p0.x, p0.y), texel(p1.x, p0.y), t.x),
        linalg::lerp(texel(p0.x, p1.y), texel(p1.x, p1.y), t.x), t.y);
      const float4 behind =
        backgroundImage ? (*backgroundImage)[size_t(size.y - 1 - y) * size.x + x] : background;

      const size_t out = size_t(y) * size.x + x;
      const uint2 nearest = linalg::min(uint2(at * float(n)), uint2(n - 1));
      const size_t in = size_t(nearest.y) * n + nearest.x;
      m_color[out] =
        float4(color.xyz() + (1.f - color.w) * behind.xyz(), color.w + (1.f - color.w) * behind.w);
      if (!m_depthBuffer.empty())
        m_depthBuffer[out] = face.depth[in];
      if (!m_primIdBuffer.empty())
        m_primIdBuffer[out] = face.primId[in];
      if (!m_objIdBuffer.empty())
        m_objIdBuffer[out] = face.objId[in];
      if (!m_instIdBuffer.empty())
        m_instIdBuffer[out] = face.instId[in];
      if (normalBytes)
        std::memcpy(
          &m_normalBuffer[out * normalBytes], &face.normal[in * normalBytes], normalBytes);
      if (albedoBytes)
        std::memcpy(
          &m_albedoBuffer[out * albedoBytes], &face.albedo[in * albedoBytes], albedoBytes);
    }
  }
}

void Frame::softwareRender(const float4& background, const std::vector<float4>* backgroundImage)
{
  for (uint32_t y = 0; y < m_size.y; y++)
    for (uint32_t x = 0; x < m_size.x; x++)
      writeSample(x, y,
        PixelSample(backgroundImage ? (*backgroundImage)[size_t(y) * m_size.x + x] : background));
  clearChannels();
  m_blended.clear();
  softwareRasterize();
  softwareRaymarchVolume();
  softwareBlend();
}

void Frame::softwareBlend()
{
  auto pixelOf = [&](const BlendedFragment& f) { return f.y * m_size.x + f.x; };
  std::stable_sort(m_blended.begin(), m_blended.end(),
    [&](const BlendedFragment& a, const BlendedFragment& b) {
      return pixelOf(a) != pixelOf(b) ? pixelOf(a) < pixelOf(b) : a.sample.depth < b.sample.depth;
    });
  for (size_t first = 0; first < m_blended.size();)
  {
    const BlendedFragment& nearest = m_blended[first];
    const uint32_t pixel = pixelOf(nearest);
    const uint32_t idx = outputIndex(int(nearest.x), int(nearest.y));
    float3 color(0.f);
    float transmittance = 1.f;
    size_t next = first;
    for (; next < m_blended.size() && pixelOf(m_blended[next]) == pixel; next++)
    {
      const PixelSample& s = m_blended[next].sample;
      if (s.depth >= m_zBuffer[pixel])
        continue;
      color += transmittance * s.color.w * s.color.xyz();
      transmittance *= 1.f - s.color.w;
    }
    if (nearest.sample.depth < m_zBuffer[pixel])
    {
      const float4 behind = m_color[idx];
      m_color[idx] = float4(
        color + transmittance * behind.xyz(), 1.f - transmittance + transmittance * behind.w);
      if (!m_depthBuffer.empty())
        m_depthBuffer[idx] = std::min(m_depthBuffer[idx], nearest.sample.depth);
      writeChannels(int(nearest.x), int(nearest.y), nearest.sample);
    }
    first = next;
  }
}

void Frame::depthToDistance()
{
  if (m_depthBuffer.empty() || !m_camera)
    return;

  const bool orthographic = m_view.orthographic;
  const mat4 projInv = linalg::inverse(m_view.projection);
  for (uint32_t y = 0; y < m_size.y; y++)
  {
    for (uint32_t x = 0; x < m_size.x; x++)
    {
      float& d = m_depthBuffer[y * m_size.x + x];
      if (d == std::numeric_limits<float>::max())
        continue;
      const float4 p = linalg::mul(projInv,
        float4((x + 0.5f) / m_size.x * 2.f - 1.f, (y + 0.5f) / m_size.y * 2.f - 1.f, d, 1.f));
      d = orthographic ? -p.z : linalg::length(p.xyz() / p.w);
    }
  }
}

// ---------------------------------------------------------------------------
// Software rasterizer fallback
// ---------------------------------------------------------------------------

struct RoundHit
{
  float3 position{ 0.f, 0.f, 0.f };
  float3 normal{ 0.f, 0.f, 1.f };
  float u{ 0.f };
  float depth{ 0.f };
  float distance{ 0.f };
};

static bool roundHit(GeometryShape shape, const RoundPrimitive& p, uint32_t caps,
  const mat4& clipToModel, const mat4& mvp, uint32_t width, uint32_t height, int px, int py,
  float start, RoundHit& h);

static bool roundBounds(
  const RoundPrimitive& p, const mat4& mvp, uint32_t width, uint32_t height, int4& box)
{
  const float W = float(width), H = float(height);
  const float3 lo = linalg::min(p.p0 - p.r0, p.p1 - p.r1);
  const float3 hi = linalg::max(p.p0 + p.r0, p.p1 + p.r1);
  float2 smin(W, H), smax(-1.f, -1.f);
  bool behind = false;
  for (uint32_t i = 0; i < 8; i++)
  {
    const float3 c((i & 1) ? hi.x : lo.x, (i & 2) ? hi.y : lo.y, (i & 4) ? hi.z : lo.z);
    const float4 clip = linalg::mul(mvp, float4(c, 1.f));
    if (clip.w <= 1e-6f)
    {
      behind = true;
      continue;
    }
    const float2 ndc = clip.xy() / clip.w;
    const float2 scr((ndc.x * 0.5f + 0.5f) * W, (1.f - (ndc.y * 0.5f + 0.5f)) * H);
    smin = linalg::min(smin, scr);
    smax = linalg::max(smax, scr);
  }
  if (behind)
  {
    smin = float2(0.f, 0.f);
    smax = float2(W, H);
  }
  box = int4(int(std::max(std::floor(smin.x), 0.f)), int(std::max(std::floor(smin.y), 0.f)),
    int(std::min(smax.x, W - 1.f)), int(std::min(smax.y, H - 1.f)));
  return box.x <= box.z && box.y <= box.w;
}

static void intersectSphere(const float3& o, const float3& d, const float3& c, float r, float u,
  float& tBest, float3& nBest, float& uBest)
{
  const float3 f = o - c;
  const float b = -linalg::dot(f, d);
  const float3 l = f + b * d;
  const float disc = r * r - linalg::dot(l, l);
  if (r <= 0.f || disc < 0.f)
    return;
  const float q = b + (b >= 0.f ? 1.f : -1.f) * std::sqrt(disc);
  const float t0 = q != 0.f ? (linalg::dot(f, f) - r * r) / q : 0.f;
  const float t1 = q;
  const float t = std::min(t0, t1) >= 0.f ? std::min(t0, t1) : std::max(t0, t1);
  if (t < 0.f || t >= tBest)
    return;
  tBest = t;
  nBest = (f + t * d) / r;
  uBest = u;
}

static void intersectConeBody(const float3& o, const float3& d, const float3& pa, const float3& pb,
  float ra, float rb, float& tBest, float3& nBest, float& uBest)
{
  const float3 ba = pb - pa;
  const float3 oa = o - pa;
  const float m0 = linalg::dot(ba, ba);
  if (m0 <= 0.f || std::max(ra, rb) <= 0.f)
    return;
  const float m1 = linalg::dot(oa, ba);
  const float m2 = linalg::dot(d, ba);
  const float m3 = linalg::dot(d, oa);
  const float m5 = linalg::dot(oa, oa);
  const float rr = ra - rb;
  const float hy = m0 + rr * rr;
  const float k2 = m0 * m0 - m2 * m2 * hy;
  const float k1 = m0 * m0 * m3 - m1 * m2 * hy + m0 * ra * rr * m2;
  const float k0 = m0 * m0 * m5 - m1 * m1 * hy + m0 * ra * (2.f * rr * m1 - m0 * ra);
  float roots[2];
  if (std::abs(k2) > 1e-6f * m0 * m0)
  {
    const float h = k1 * k1 - k2 * k0;
    if (h < 0.f)
      return;
    const float sh = std::sqrt(h);
    roots[0] = (-k1 - sh) / k2;
    roots[1] = (-k1 + sh) / k2;
  }
  else if (k1 != 0.f)
  {
    roots[0] = roots[1] = -0.5f * k0 / k1;
  }
  else
  {
    return;
  }
  for (float t : roots)
  {
    const float y = m1 + t * m2;
    if (t < 0.f || t >= tBest || y < 0.f || y > m0)
      continue;
    tBest = t;
    nBest = linalg::normalize(m0 * (m0 * (oa + t * d) + rr * ba * ra) - ba * hy * y);
    uBest = y / m0;
  }
}

static void intersectDisc(const float3& o, const float3& d, const float3& c, const float3& n,
  float r, float u, float& tBest, float3& nBest, float& uBest)
{
  const float denom = linalg::dot(d, n);
  if (r <= 0.f || denom == 0.f)
    return;
  const float t = linalg::dot(c - o, n) / denom;
  const float3 x = o + t * d - c;
  if (t < 0.f || t >= tBest || linalg::dot(x, x) > r * r)
    return;
  tBest = t;
  nBest = n;
  uBest = u;
}

static float roundHitEpsilon(const RoundPrimitive& p)
{
  return 1e-4f * std::max(p.r0, p.r1);
}

static bool roundHit(GeometryShape shape, const RoundPrimitive& p, uint32_t caps,
  const mat4& clipToModel, const mat4& mvp, uint32_t width, uint32_t height, int px, int py,
  bool exit, RoundHit& h)
{
  if (!roundHit(shape, p, caps, clipToModel, mvp, width, height, px, py, 0.f, h))
    return false;
  return !exit ||
    roundHit(
      shape, p, caps, clipToModel, mvp, width, height, px, py, h.distance + roundHitEpsilon(p), h);
}

static bool roundHit(GeometryShape shape, const RoundPrimitive& p, uint32_t caps,
  const mat4& clipToModel, const mat4& mvp, uint32_t width, uint32_t height, int px, int py,
  float start, RoundHit& h)
{
  const float2 ndc((px + 0.5f) / width * 2.f - 1.f, 1.f - (py + 0.5f) / height * 2.f);
  const float4 a = linalg::mul(clipToModel, float4(ndc, 0.f, 1.f));
  const float4 b = linalg::mul(clipToModel, float4(ndc, 1.f, 1.f));
  const float3 near = a.xyz() / a.w;
  const float3 span = b.xyz() / b.w - near;
  const float length = linalg::length(span);
  const float3 d = span / length;
  const float3 o = near + start * d;
  const float tFar = length - start;
  float t = tFar, u = 0.f;
  float3 n(0.f, 0.f, 1.f);
  if (shape == SHAPE_SPHERE)
  {
    intersectSphere(o, d, p.p0, p.r0, 0.f, t, n, u);
  }
  else
  {
    intersectConeBody(o, d, p.p0, p.p1, p.r0, p.r1, t, n, u);
    if (shape == SHAPE_CURVE)
    {
      intersectSphere(o, d, p.p0, p.r0, 0.f, t, n, u);
      intersectSphere(o, d, p.p1, p.r1, 1.f, t, n, u);
    }
    else
    {
      const float3 axis = linalg::normalize(p.p1 - p.p0);
      if (caps & 1u)
        intersectDisc(o, d, p.p0, -axis, p.r0, 0.f, t, n, u);
      if (caps & 2u)
        intersectDisc(o, d, p.p1, axis, p.r1, 1.f, t, n, u);
    }
  }
  if (t >= tFar)
    return false;
  h.position = o + t * d;
  h.normal = n;
  h.u = u;
  h.distance = start + t;
  const float4 clip = linalg::mul(mvp, float4(h.position, 1.f));
  if (clip.w <= 0.f)
    return false;
  h.depth = clip.z / clip.w;
  return h.depth >= 0.f && h.depth <= 1.f;
}

void Frame::softwareRasterize()
{
  if (!m_world || !m_camera || m_size.x == 0 || m_size.y == 0 ||
    m_zBuffer.size() < size_t(m_size.x) * size_t(m_size.y))
    return;

  const mat4 view = m_view.view;
  mat4 vp = linalg::mul(m_view.projection, view);
  const bool parallel = m_view.orthographic;
  float ambientRad = m_renderer ? m_renderer->ambientRadiance() : 0.3f;
  const SceneLighting lighting = sceneLights(*m_world, view);
  const std::vector<LightRecord>& lights = lighting.lights;
  const mat4 viewToWorld = linalg::transpose(view);

  std::fill(m_zBuffer.begin(), m_zBuffer.end(), std::numeric_limits<float>::max());

  for (auto* inst : m_world->instances())
  {
    if (!inst || !inst->group())
      continue;
    mat4 model = inst->xfm();
    mat4 mvp = linalg::mul(vp, model);
    const mat4 modelView = linalg::mul(view, model);
    const mat4 normalMatrix = linalg::transpose(linalg::inverse(modelView));

    auto toView = [&](float3 p) { return linalg::mul(modelView, float4(p, 1.f)).xyz(); };
    auto normalToView = [&](float3 n)
    { return linalg::normalize(linalg::mul(normalMatrix, float4(n, 0.f)).xyz()); };

    for (auto* surf : inst->group()->surfaces())
    {
      if (!surf || !surf->isValid())
        continue;
      const auto* material = surf->material();
      const ImageSampler* image =
        material ? dynamic_cast<const ImageSampler*>(material->colorSampler()) : nullptr;
      auto* pbrMat = dynamic_cast<const PhysicallyBasedMaterial*>(surf->material());
      auto* matteMat = dynamic_cast<const MatteMaterial*>(surf->material());
      if (surf->material() && surf->material()->slangOverride().active())
      {
        reportOnce(ANARI_SEVERITY_WARNING,
          "WEBGPU_MATERIAL_SLANG overrides need the GPU path; software "
          "rendering uses the default shading");
      }

      const bool blend = blends(*surf);
      auto depthTest = [&](int px, int py, float depth)
      {
        const uint32_t idx = py * m_size.x + px;
        if (depth >= m_zBuffer[idx])
          return false;
        if (blend)
          return true;
        m_zBuffer[idx] = depth;
        if (!m_depthBuffer.empty())
          m_depthBuffer[outputIndex(px, py)] = depth;
        return true;
      };

      auto writeFragment = [&](int px, int py, float depth, uint32_t primitive, float3 N,
                             float3 albedo, float4 fragColor)
      {
        PixelSample s(fragColor, depth);
        s.primId = surf->geometry()->primitiveId(primitive);
        s.objId = surf->id();
        s.instId = inst->id();
        s.normal = linalg::mul(viewToWorld, float4(N, 0.f)).xyz();
        s.albedo = albedo;
        if (blend)
        {
          m_blended.push_back({ uint32_t(px), uint32_t(py), s });
          return;
        }
        writeSample(px, py, s);
        writeChannels(px, py, s);
      };

      auto shadeFragment =
        [&](float3 N, float3 P, float4 attr, float2 uv, float4& fragColor, float3& albedo)
      {
        const float3 V = parallel ? float3(0.f, 0.f, 1.f) : linalg::normalize(-P);
        if (image)
          attr = image->eval(attr);
        if (pbrMat)
        {
          float4 bc = pbrMat->baseColor() * attr;
          float2 mr = pbrMat->evalMetallicRoughness(uv);
          float metallic = mr.x;
          float roughness = mr.y;
          float alpha = roughness * roughness;

          float3 baseRGB{ bc.x, bc.y, bc.z };
          albedo = baseRGB;
          float NdotV = std::max(linalg::dot(N, V), 0.0001f);
          auto gSGGX = [&](float NdotX)
          {
            float r = roughness + 1.f, k = (r * r) / 8.f;
            return NdotX / (NdotX * (1.f - k) + k + 0.0001f);
          };
          const float3 F0 = linalg::lerp(float3(0.04f), baseRGB, metallic);
          const float a2 = alpha * alpha;

          float3 Lo = (float3(ambientRad) + lighting.environment.radiance(N)) * baseRGB;
          for (const LightRecord& light : lights)
          {
            float3 L;
            const float3 irr = evalLight(light, P, L);
            float3 H = linalg::normalize(V + L);
            float NdotL = std::max(linalg::dot(N, L), 0.f);
            float NdotH = std::max(linalg::dot(N, H), 0.f);
            float HdotV = std::max(linalg::dot(H, V), 0.f);
            float denom = NdotH * NdotH * (a2 - 1.f) + 1.f;
            float D = a2 / (float(M_PI) * denom * denom + 0.0001f);
            float G = gSGGX(NdotV) * gSGGX(NdotL);
            float fc = 1.f - HdotV;
            float fc5 = fc * fc * fc * fc * fc;
            const float3 F = F0 + (float3(1.f) - F0) * fc5;
            const float3 spec = D * G * F / (4.f * NdotV * NdotL + 0.0001f);
            const float3 kD = (float3(1.f) - F) * (1.f - metallic);
            const float3 diff = kD * baseRGB / float(M_PI);
            Lo += (diff + spec) * irr * NdotL;
          }

          float3 em = pbrMat->evalEmissive(uv);
          fragColor = float4(Lo.x + em.x, Lo.y + em.y, Lo.z + em.z, bc.w);

          float op = pbrMat->evalOpacity(uv, bc.w);
          if (op <= 0.f)
            return false;
          fragColor.w = op;
          return true;
        }
        float4 col4 = (matteMat ? matteMat->color() : float4(0.8f, 0.8f, 0.8f, 1.f)) * attr;
        albedo = col4.xyz();
        float3 radiance = float3(ambientRad) + lighting.environment.radiance(N);
        for (const LightRecord& light : lights)
        {
          float3 L;
          const float3 irr = evalLight(light, P, L);
          radiance += irr * std::max(linalg::dot(N, L), 0.f) / float(M_PI);
        }
        const float3 lit = linalg::min(radiance, float3(1.f)) * col4.xyz();
        fragColor = float4(lit, col4.w);

        if (matteMat)
        {
          float op = matteMat->evalOpacity(uv, col4.w);
          if (op <= 0.f)
            return false;
          fragColor.w = op;
        }
        return true;
      };

      if (auto* round = dynamic_cast<const RoundGeometry*>(surf->geometry()))
      {
        const std::vector<RoundPrimitive> prims = round->primitives();
        const std::vector<float4> roundColor = roundColors(*round, material);
        const std::vector<uint32_t> caps = round->caps();
        const mat4 clipToModel = linalg::inverse(mvp);
        for (uint32_t i = 0; i < prims.size(); i++)
        {
          const float4 c0 = roundColor.empty() ? float4(1.f) : roundColor[size_t(i) * 2];
          const float4 c1 = roundColor.empty() ? float4(1.f) : roundColor[size_t(i) * 2 + 1];
          int4 box;
          if (!roundBounds(prims[i], mvp, m_size.x, m_size.y, box))
            continue;
          for (int py = box.y; py <= box.w; py++)
          {
            for (int px = box.x; px <= box.z; px++)
            {
              for (int side = 0; side < (blend ? 2 : 1); side++)
              {
                RoundHit h;
                if (!roundHit(round->shape(), prims[i], caps[i], clipToModel, mvp, m_size.x,
                      m_size.y, px, py, side == 1, h) ||
                  !depthTest(px, py, h.depth))
                  break;
                float4 fragColor;
                float3 albedo;
                const float3 N = normalToView(h.normal);
                if (shadeFragment(N, toView(h.position), linalg::lerp(c0, c1, h.u),
                      float2(h.u, 0.f), fragColor, albedo))
                  writeFragment(px, py, h.depth, i, N, albedo, fragColor);
              }
            }
          }
        }
        continue;
      }

      auto* geom = dynamic_cast<const TriangleGeometry*>(surf->geometry());
      if (!geom)
        continue;

      const float* positions = geom->vertexPositions();
      const float* normals = geom->vertexNormals();
      bool perPrimitive = false;
      const std::vector<float4> colors = surfaceColors(*geom, material, perPrimitive);
      bool perPrimitiveUV = false;
      const std::vector<float4> texcoords = geom->attribute("attribute0", perPrimitiveUV);
      const std::vector<uint32_t> indices = geom->triangleIndices();
      const bool quads = geom->quads();
      const bool twoSided = dynamic_cast<const IsosurfaceGeometry*>(geom);
      uint32_t numTris = geom->numTriangles();

      for (uint32_t t = 0; t < numTris; t++)
      {
        const uint32_t i0 = indices[t * 3], i1 = indices[t * 3 + 1], i2 = indices[t * 3 + 2];
        const uint32_t i3 = quads ? indices[(t ^ 1u) * 3] : i0;

        float3 p0{ positions[i0 * 3], positions[i0 * 3 + 1], positions[i0 * 3 + 2] };
        float3 p1{ positions[i1 * 3], positions[i1 * 3 + 1], positions[i1 * 3 + 2] };
        float3 p2{ positions[i2 * 3], positions[i2 * 3 + 1], positions[i2 * 3 + 2] };

        float3 n0, n1, n2;
        if (normals)
        {
          n0 = { normals[i0 * 3], normals[i0 * 3 + 1], normals[i0 * 3 + 2] };
          n1 = { normals[i1 * 3], normals[i1 * 3 + 1], normals[i1 * 3 + 2] };
          n2 = { normals[i2 * 3], normals[i2 * 3 + 1], normals[i2 * 3 + 2] };
        }
        else
        {
          n0 = n1 = n2 = linalg::normalize(linalg::cross(p1 - p0, p2 - p0));
        }
        const float3 v0 = toView(p0), v1 = toView(p1), v2 = toView(p2);
        n0 = normalToView(n0);
        n1 = normalToView(n1);
        n2 = normalToView(n2);

        const float4& t0 = texcoords[perPrimitiveUV ? t : i0];
        const float4& t1 = texcoords[perPrimitiveUV ? t : i1];
        const float4& t2 = texcoords[perPrimitiveUV ? t : i2];
        const float4& t3 = texcoords[perPrimitiveUV ? t : i3];
        float2 uv0{ t0.x, t0.y }, uv1{ t1.x, t1.y }, uv2{ t2.x, t2.y };
        const float2 uvCorner{ t0.x - t1.x + t3.x - t2.x, t0.y - t1.y + t3.y - t2.y };

        float4 c0{ 1.f, 1.f, 1.f, 1.f }, c1 = c0, c2 = c0, c3 = c0;
        if (!colors.empty())
        {
          c0 = colors[perPrimitive ? t : i0];
          c1 = colors[perPrimitive ? t : i1];
          c2 = colors[perPrimitive ? t : i2];
          c3 = colors[perPrimitive ? t : i3];
        }
        const float4 cCorner = quads ? c0 - c1 + c3 - c2 : float4(0.f);

        auto transform = [&](float3 p) { return linalg::mul(mvp, float4(p.x, p.y, p.z, 1.f)); };
        float4 clip0 = transform(p0), clip1 = transform(p1), clip2 = transform(p2);
        if (clip0.w <= 0 || clip1.w <= 0 || clip2.w <= 0)
          continue;

        float3 ndc0{ clip0.x / clip0.w, clip0.y / clip0.w, clip0.z / clip0.w };
        float3 ndc1{ clip1.x / clip1.w, clip1.y / clip1.w, clip1.z / clip1.w };
        float3 ndc2{ clip2.x / clip2.w, clip2.y / clip2.w, clip2.z / clip2.w };

        auto toScr = [&](float3 ndc)
        {
          return float3{ (ndc.x * 0.5f + 0.5f) * m_size.x, (1.f - (ndc.y * 0.5f + 0.5f)) * m_size.y,
            ndc.z };
        };
        float3 scr0 = toScr(ndc0), scr1 = toScr(ndc1), scr2 = toScr(ndc2);

        float minX = std::max(0.f, std::min({ scr0.x, scr1.x, scr2.x }));
        float maxX = std::min(float(m_size.x - 1), std::max({ scr0.x, scr1.x, scr2.x }));
        float minY = std::max(0.f, std::min({ scr0.y, scr1.y, scr2.y }));
        float maxY = std::min(float(m_size.y - 1), std::max({ scr0.y, scr1.y, scr2.y }));

        auto edge = [](float3 a, float3 b, float2 c)
        {
          const bool swap = a.x > b.x || (a.x == b.x && a.y > b.y);
          if (swap)
            std::swap(a, b);
          const float e = (c.x - a.x) * (b.y - a.y) - (c.y - a.y) * (b.x - a.x);
          return swap ? -e : e;
        };
        float area = edge(scr0, scr1, float2(scr2.x, scr2.y));
        if (std::abs(area) < 1e-6f)
          continue;

        for (int py = int(minY); py <= int(maxY); py++)
        {
          for (int px = int(minX); px <= int(maxX); px++)
          {
            float2 pp{ px + 0.5f, py + 0.5f };
            float w0 = edge(scr1, scr2, pp) / area;
            float w1 = edge(scr2, scr0, pp) / area;
            float w2 = edge(scr0, scr1, pp) / area;
            if (w0 < 0 || w1 < 0 || w2 < 0)
              continue;

            float depth = w0 * scr0.z + w1 * scr1.z + w2 * scr2.z;
            if (!depthTest(px, py, depth))
              continue;

            float2 uv{ uv0.x * w0 + uv1.x * w1 + uv2.x * w2, uv0.y * w0 + uv1.y * w1 + uv2.y * w2 };
            if (quads)
              uv += w1 * w2 * uvCorner;
            float3 N = linalg::normalize(n0 * w0 + n1 * w1 + n2 * w2);
            const float3 P = v0 * w0 + v1 * w1 + v2 * w2;
            if (twoSided && linalg::dot(N, parallel ? float3(0.f, 0.f, 1.f) : -P) < 0.f)
              N = -N;
            const float4 attr = c0 * w0 + c1 * w1 + c2 * w2 + w1 * w2 * cCorner;

            float4 fragColor;
            float3 albedo;
            if (shadeFragment(N, P, attr, uv, fragColor, albedo))
              writeFragment(px, py, depth, geom->primitiveOf(t), N, albedo, fragColor);
          }
        }
      }
    }
  }
}

void Frame::softwareRaymarchVolume()
{
  if (!m_world || !m_camera || m_size.x == 0 || m_size.y == 0 ||
    m_zBuffer.size() < size_t(m_size.x) * size_t(m_size.y))
    return;

  const mat4 vp = linalg::mul(m_view.projection, m_view.view);
  const mat4 vpInv = linalg::inverse(vp);
  const float samplingRate = m_renderer ? m_renderer->volumeSamplingRate() : 0.5f;
  auto unproject = [&](float2 ndc, float depth)
  {
    const float4 p = linalg::mul(vpInv, float4(ndc.x, ndc.y, depth, 1.f));
    return p.xyz() / p.w;
  };
  std::vector<float> nearest = m_zBuffer;

  for (auto* inst : m_world->instances())
  {
    if (!inst || !inst->group())
      continue;
    for (auto* vol : inst->group()->volumes())
    {
      auto* tfVol = dynamic_cast<const TransferFunction1DVolume*>(vol);
      if (!tfVol || !tfVol->isValid())
        continue;
      const StructuredRegularField& field = *tfVol->field();

      const mat4 worldToTexture = linalg::inverse(volumeTextureToWorld(field, inst->xfm()));
      const float step = field.stepSize() / samplingRate;
      const float unitDistance = tfVol->unitDistance();
      const uint3 dims = field.dims();
      const float3 extent(float(std::max(dims.x, 2u) - 1), float(std::max(dims.y, 2u) - 1),
        float(std::max(dims.z, 2u) - 1));

      const auto* unstructured = dynamic_cast<const UnstructuredField*>(&field);
      const TetMesh* mesh =
        unstructured && !unstructured->mesh().empty() ? &unstructured->mesh() : nullptr;
      const mat4 worldToObject = linalg::inverse(inst->xfm());
      SegmentIntegrator integrator;
      if (mesh)
      {
        const float2 range = tfVol->valueRange();
        integrator.table = tfVol->integralTable();
        integrator.valueMin = range.x;
        integrator.valueScale = range.y != range.x ? 1.f / (range.y - range.x) : 0.f;
        integrator.unitDistance = unitDistance;
      }

      for (uint32_t py = 0; py < m_size.y; py++)
      {
        for (uint32_t px = 0; px < m_size.x; px++)
        {
          const float2 ndc((px + 0.5f) / m_size.x * 2.f - 1.f, 1.f - (py + 0.5f) / m_size.y * 2.f);
          const float3 origin = m_view.orthographic ? unproject(ndc, 0.f) : m_view.eye;
          const float3 farPoint = unproject(ndc, 1.f);
          const float3 dir = linalg::normalize(farPoint - origin);
          float tLimit = linalg::length(farPoint - origin);
          const float surface = m_zBuffer[py * m_size.x + px];
          if (surface < 1.f)
            tLimit = std::min(tLimit, linalg::dot(unproject(ndc, surface) - origin, dir));

          float3 color(0.f, 0.f, 0.f);
          float alpha = 0.f;
          float tNear = 0.f;
          if (mesh)
          {
            const float3 o = linalg::mul(worldToObject, float4(origin, 1.f)).xyz();
            const float3 d = linalg::mul(worldToObject, float4(dir, 0.f)).xyz();
            const float3 center = 0.5f * (mesh->lower + mesh->upper);
            const float epsilon = 1e-5f *
              (linalg::length(mesh->upper - mesh->lower) + linalg::length(o - center)) /
              linalg::length(d);
            integrator.color = float3(0.f, 0.f, 0.f);
            integrator.alpha = 0.f;
            if (!mesh->march(o, d, tLimit, epsilon, tNear,
                  [&](float t0, float t1, float v0, float v1)
                  { return integrator.add(t0, t1, v0, v1); }))
              continue;
            color = integrator.color;
            alpha = integrator.alpha;
          }
          else
          {
            const float3 o = linalg::mul(worldToTexture, float4(origin, 1.f)).xyz();
            const float3 d = linalg::mul(worldToTexture, float4(dir, 0.f)).xyz();
            const float3 inv = 1.f / d;
            const float3 t0 = -o * inv, t1 = (1.f - o) * inv;
            const float3 lo = linalg::min(t0, t1), hi = linalg::max(t0, t1);
            tNear = std::max({ lo.x, lo.y, lo.z, 0.f });
            const float tFar = std::min({ hi.x, hi.y, hi.z, tLimit });
            if (!(tNear < tFar))
              continue;

            for (float t = tNear + 0.5f * step; t < tFar && alpha < 0.99f; t += step)
            {
              const float3 tc = linalg::clamp(o + t * d, float3(0.f), float3(1.f));
              const float value = field.sampleVoxel(tc * extent);
              if (invalidSample(value))
                continue;
              const float n = tfVol->normalized(value);
              float opacity = tfVol->opacityOf(n);
              if (opacity <= 0.f)
                continue;
              opacity = opacity >= 1.f ? 1.f : 1.f - std::pow(1.f - opacity, step / unitDistance);
              const float4 c = tfVol->colorOf(n);
              color += (1.f - alpha) * opacity * float3(c.x, c.y, c.z);
              alpha += (1.f - alpha) * opacity;
            }
          }

          const float4 entry = linalg::mul(vp, float4(origin + tNear * dir, 1.f));
          const uint32_t idx = outputIndex(px, py);
          const float entryDepth = std::clamp(entry.z / entry.w, 0.f, 1.f);
          float depth = std::numeric_limits<float>::max();
          if (!m_depthBuffer.empty())
            depth = std::min(m_depthBuffer[idx], entryDepth);
          float& front = nearest[py * m_size.x + px];
          if (entryDepth < front)
          {
            front = entryDepth;
            PixelSample ids;
            ids.primId = 0;
            ids.objId = vol->id();
            ids.instId = inst->id();
            writeChannels(int(px), int(py), ids);
          }

          color = linalg::min(color, float3(1.f));
          alpha = std::min(alpha, 1.f);
          const float4 behind = m_color[idx];
          writeSample(int(px), int(py),
            PixelSample(
              float4(color.x + behind.x * (1.f - alpha), color.y + behind.y * (1.f - alpha),
                color.z + behind.z * (1.f - alpha), alpha + behind.w * (1.f - alpha)),
              depth));
        }
      }
    }
  }
}

void* Frame::map(
  std::string_view channel, uint32_t* width, uint32_t* height, ANARIDataType* pixelType)
{
  wait();
  *width = m_size.x;
  *height = m_size.y;
  if (channel == "channel.color")
  {
    *pixelType = m_colorType;
    return m_pixelBuffer.data();
  }
  else if (channel == "channel.depth" && !m_depthBuffer.empty())
  {
    *pixelType = ANARI_FLOAT32;
    return m_depthBuffer.data();
  }
  else if (channel == "channel.primitiveId" && !m_primIdBuffer.empty())
  {
    *pixelType = ANARI_UINT32;
    return m_primIdBuffer.data();
  }
  else if (channel == "channel.objectId" && !m_objIdBuffer.empty())
  {
    *pixelType = ANARI_UINT32;
    return m_objIdBuffer.data();
  }
  else if (channel == "channel.instanceId" && !m_instIdBuffer.empty())
  {
    *pixelType = ANARI_UINT32;
    return m_instIdBuffer.data();
  }
  else if (channel == "channel.normal" && !m_normalBuffer.empty())
  {
    *pixelType = m_normalType;
    return m_normalBuffer.data();
  }
  else if (channel == "channel.albedo" && !m_albedoBuffer.empty())
  {
    *pixelType = m_albedoType;
    return m_albedoBuffer.data();
  }
  *width = 0;
  *height = 0;
  *pixelType = ANARI_UNKNOWN;
  return nullptr;
}

void Frame::unmap(std::string_view) {}
int Frame::frameReady(ANARIWaitMask m)
{
  if (m == ANARI_NO_WAIT)
    return ready();
  wait();
  return 1;
}
void Frame::discard() {}

bool Frame::ready() const
{
  return !m_future.valid() || helium::tasking::isReady(m_future);
}

// The completion callback runs on the worker thread, inside the task that m_future stands for.
// A call it makes on its own frame finds the render done and has nothing to wait for.
void Frame::wait()
{
  if (deviceState()->taskQueue.onWorkerThread())
    return;
  if (m_future.valid())
  {
    m_future.get();
    refDec(helium::RefType::INTERNAL);
  }
}

void Frame::waitOnOutstandingWorkIfNeeded()
{
  if (!deviceState()->taskQueue.onWorkerThread())
    wait();
}

uint32_t Frame::outputIndex(int x, int y) const
{
  return (m_size.y - 1 - y) * m_size.x + x;
}

void Frame::writeSample(int x, int y, const PixelSample& s)
{
  const auto idx = outputIndex(x, y);
  m_color[idx] = s.color;
  if (!m_depthBuffer.empty())
    m_depthBuffer[idx] = s.depth;
}

void Frame::writeChannels(int x, int y, const PixelSample& s)
{
  const auto idx = outputIndex(x, y);
  if (!m_primIdBuffer.empty())
    m_primIdBuffer[idx] = s.primId;
  if (!m_objIdBuffer.empty())
    m_objIdBuffer[idx] = s.objId;
  if (!m_instIdBuffer.empty())
    m_instIdBuffer[idx] = s.instId;
  if (m_normalType == ANARI_FLOAT32_VEC3)
  {
    std::memcpy(m_normalBuffer.data() + idx * 12, &s.normal, 12);
  }
  else if (m_normalType == ANARI_FIXED16_VEC3)
  {
    int16_t n[3];
    for (int c = 0; c < 3; c++)
      n[c] = int16_t(std::lround(std::clamp(s.normal[c], -1.f, 1.f) * 32767.f));
    std::memcpy(m_normalBuffer.data() + idx * 6, n, 6);
  }
  if (m_albedoType == ANARI_FLOAT32_VEC3)
  {
    std::memcpy(m_albedoBuffer.data() + idx * 12, &s.albedo, 12);
  }
  else if (!m_albedoBuffer.empty())
  {
    const float4 a(s.albedo, 1.f);
    const uint32_t c = m_albedoType == ANARI_UFIXED8_RGB_SRGB ? helium::cvt_color_to_uint32_srgb(a)
                                                              : helium::cvt_color_to_uint32(a);
    std::memcpy(m_albedoBuffer.data() + idx * 3, &c, 3);
  }
}

void Frame::clearChannels()
{
  std::fill(m_primIdBuffer.begin(), m_primIdBuffer.end(), ~0u);
  std::fill(m_objIdBuffer.begin(), m_objIdBuffer.end(), ~0u);
  std::fill(m_instIdBuffer.begin(), m_instIdBuffer.end(), ~0u);
  std::fill(m_normalBuffer.begin(), m_normalBuffer.end(), uint8_t(0));
  std::fill(m_albedoBuffer.begin(), m_albedoBuffer.end(), uint8_t(0));
}

} // namespace anari_webgpu

WEBGPU_ANARI_TYPEFOR_DEFINITION(anari_webgpu::Frame*);

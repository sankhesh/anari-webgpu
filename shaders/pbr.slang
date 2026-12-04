// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

import anari_raster_common;
import slangkit_surface;

type_param M : IMaterial;
type_param L : ILightingModel;
type_param N : INormalModifier;
type_param O : ISurfaceOutput;
type_param V : IVertexModifier;
type_param H : IShaderHooks;
typealias Default_IMaterial       = HostDrivenMaterial;
typealias Default_ILightingModel  = LinearCookTorranceLighting;
typealias Default_INormalModifier = GeometricNormal;
typealias Default_ISurfaceOutput  = StandardOutput;
typealias Default_IVertexModifier = IdentityVertex;
typealias Default_IShaderHooks    = DefaultHooks;

struct LinearCookTorranceLighting : ILightingModel
{
    float3 direct(MaterialSample m, SurfaceSample s, LightSample light)
    {
        return CookTorranceLighting().direct(m, s, light);
    }
    float3 ambient(MaterialSample m, SurfaceSample s, float3 ambientRadiance)
    {
        return CookTorranceLighting().ambient(m, s, ambientRadiance);
    }
    float3 resolve(float3 radiance, MaterialSample m) { return radiance; }
};

struct PBRUniforms
{
    float4x4 mvp;
    float4x4 modelView;
    float4x4 normalMatrix;
    float4x4 projection;
    float4x4 clipToModel;
    float4   baseColor;
    float4   emissive;
    float4   metallicRoughness;
    float    ambientRadiance;
    uint     numLights;
    uint     parallel;
    uint     shape;
    uint     width;
    uint     height;
    uint     numPrimitives;
    uint     hasNormals;
    uint     hasColors;
    uint     alphaMode;
    float    alphaCutoff;
    uint     quads;
    uint     auxMask;
    uint     drawId;
    uint2    auxPad;
    ImageParams image;
};

[vk::binding(0, 0)] RWStructuredBuffer<float4>    colorBuf;
[vk::binding(1, 0)] RWStructuredBuffer<Atomic<uint>> depthBufI;
[vk::binding(2, 0)] ConstantBuffer<PBRUniforms>   params;
[vk::binding(3, 0)] StructuredBuffer<float>        positions;
[vk::binding(4, 0)] StructuredBuffer<float>        normals;
[vk::binding(5, 0)] StructuredBuffer<float>        colors;
[vk::binding(6, 0)] StructuredBuffer<uint>         indices;
[vk::binding(7, 0)] StructuredBuffer<float4>       texels;
[vk::binding(8, 0)] ConstantBuffer<SceneLights>    sceneLights;
[vk::binding(9, 0)] RWStructuredBuffer<uint>         auxBuf;
ParameterBlock<Shading<M, L, N, O, V>>             shading;
ParameterBlock<HookBlock<H>>                       hookBlock;

float3 pbr_getPos(uint i)   { return float3(positions[i*3u], positions[i*3u+1u], positions[i*3u+2u]); }
float3 pbr_getNorm(uint i)  { return float3(normals[i*3u],   normals[i*3u+1u],   normals[i*3u+2u]);   }
float4 pbr_getColor(uint i) { return float4(colors[i*4u],    colors[i*4u+1u],    colors[i*4u+2u],    colors[i*4u+3u]); }

struct PBRTexels : ITexels
{
    float4 texel(uint i) { return texels[i]; }
};

struct Aux : IAuxBuffer
{
    void store(uint i, uint value) { auxBuf[i] = value; }
};

uint3 pbr_triangleIndices(uint triIdx)
{
    return uint3(indices[triIdx*3u], indices[triIdx*3u+1u], indices[triIdx*3u+2u]);
}

uint pbr_primitiveOf(uint triIdx)
{
    return params.quads != 0u ? triIdx >> 1u : triIdx;
}

VertexSample pbr_fetchVertex(uint triIdx, uint idx, out VertexContext c)
{
    VertexSample v = VertexSample();
    v.position    = pbr_getPos(idx);
    if (params.hasNormals != 0u)
        v.normal  = pbr_getNorm(idx);
    if (params.hasColors != 0u)
        v.color   = pbr_getColor(params.hasColors == 2u ? triIdx : idx);
    v.pointId     = idx;
    v.cellId      = pbr_primitiveOf(triIdx);
    v.primitiveId = pbr_primitiveOf(triIdx);
    v.modelToClip = params.mvp;
    return shadeVertex(shading, hookBlock.hooks, v, c);
}

struct PBRTriangle
{
    VertexSample   v0, v1, v2;
    ScreenTriangle t;
    float4         opposite;
    uint           id;
};

bool pbr_setupTriangle(uint triIdx, out PBRTriangle r)
{
    r = PBRTriangle();
    r.id = pbr_primitiveOf(triIdx);
    uint3 i = pbr_triangleIndices(triIdx);
    VertexContext c0, c1, c2, c3;
    r.v0 = pbr_fetchVertex(triIdx, i.x, c0);
    r.v1 = pbr_fetchVertex(triIdx, i.y, c1);
    r.v2 = pbr_fetchVertex(triIdx, i.z, c2);
    if (params.quads != 0u)
        r.opposite = pbr_fetchVertex(triIdx, indices[(triIdx ^ 1u)*3u], c3).color;
    return setupScreenTriangleClip(projectVertex(hookBlock.hooks, c0, mul(params.mvp, c0.positionMC)),
                                   projectVertex(hookBlock.hooks, c1, mul(params.mvp, c1.positionMC)),
                                   projectVertex(hookBlock.hooks, c2, mul(params.mvp, c2.positionMC)),
                                   params.width, params.height, r.t);
}

FragmentContext pbr_fragment(PBRTriangle r, float3 w, int px, int py, float depth)
{
    FragmentContext f = FragmentContext();
    f.positionVC = float4(r.v0.position*w.x + r.v1.position*w.y + r.v2.position*w.z, 1.f);
    if (params.hasNormals != 0u)
        f.normalVC = normalize(r.v0.normal*w.x + r.v1.normal*w.y + r.v2.normal*w.z);
    else
        f.normalVC = normalize(cross(r.v1.position - r.v0.position, r.v2.position - r.v0.position));
    f.uv          = r.v0.uv*w.x + r.v1.uv*w.y + r.v2.uv*w.z;
    f.fragCoord   = float4(float(px) + 0.5f, float(py) + 0.5f, depth, 1.f);
    f.depth       = depth;
    f.primitiveId = r.id;
    f.cellId      = r.id;
    f.frontFacing = r.t.area < 0.f;
    return f;
}

float4 pbr_triangleColor(PBRTriangle r, float3 w)
{
    float4 vc = r.v0.color*w.x + r.v1.color*w.y + r.v2.color*w.z;
    if (params.quads != 0u)
        vc += w.y*w.z*(r.v0.color - r.v1.color + r.opposite - r.v2.color);
    return vc;
}

RoundPrimitive pbr_fetchRound(uint i)
{
    RoundPrimitive p = RoundPrimitive();
    p.p0 = float3(positions[i*8u],    positions[i*8u+1u], positions[i*8u+2u]);
    p.r0 = positions[i*8u+3u];
    p.p1 = float3(positions[i*8u+4u], positions[i*8u+5u], positions[i*8u+6u]);
    p.r1 = positions[i*8u+7u];
    if (params.hasColors != 0u) {
        p.c0 = pbr_getColor(i*2u);
        p.c1 = pbr_getColor(i*2u+1u);
    }
    p.caps = indices[i];
    return p;
}

FragmentContext pbr_roundFragment(RoundHit h, uint id, int px, int py)
{
    FragmentContext f = FragmentContext();
    f.positionVC  = float4(h.position, 1.f);
    f.normalVC    = h.normal;
    f.uv          = float2(h.u, 0.f);
    f.fragCoord   = float4(float(px) + 0.5f, float(py) + 0.5f, h.depth, 1.f);
    f.depth       = h.depth;
    f.primitiveId = id;
    f.cellId      = id;
    f.frontFacing = h.front;
    return f;
}

struct PBRSource : ISurfaceSource
{
    float4 color;

    void colors(inout FragmentContext f)
    {
        float3 baseRGB = params.baseColor.rgb;
        if (params.hasColors != 0u) {
            float4 vc = color;
            if (params.image.enabled != 0u)
                vc = sampleImage(PBRTexels(), params.image, vc);
            baseRGB = baseRGB * vc.rgb;
        }
        f.diffuseColor = baseRGB;
        f.opacity      = params.baseColor.a;
    }
    SurfaceSample sample(FragmentContext f)
    {
        SurfaceSample s = surfaceSample(f);
        s.position = mul(params.modelView, float4(f.positionVC.xyz, 1.f)).xyz;
        s.normal   = normalize(mul(params.normalMatrix, float4(f.normalVC, 0.f)).xyz);
        s.viewDir  = params.parallel != 0u ? float3(0.f, 0.f, 1.f) : normalize(-s.position);
        s.camera.shadingToClip = params.projection;
        s.camera.parallel      = params.parallel != 0u;
        s.host.metallic  = params.metallicRoughness.x;
        s.host.roughness = params.metallicRoughness.y;
        s.host.emissive  = params.emissive.xyz * params.emissive.w;
        return s;
    }
    uint lightCount(SurfaceSample s) { return params.numLights; }
    LightSample light(uint i, SurfaceSample s)
    {
        LightSample light = LightSample();
        light.irradiance = lightIrradiance(sceneLights.lights[i], s.position, light.direction);
        return light;
    }
    float3 ambientRadiance(SurfaceSample s) { return float3(params.ambientRadiance); }
    override bool opacity(MaterialSample m, inout float4 color)
    {
        if (params.alphaMode == 2u) {
            if (m.opacity < params.alphaCutoff)
                return false;
            color.a = 1.f;
        } else if (params.alphaMode != 1u) {
            color.a = 1.f;
        }
        return true;
    }
};

bool pbr_fragmentDepth(PBRSource source, inout FragmentContext f, out SurfaceSample s,
                       out float depth)
{
    depth = f.depth;
    if (!surfaceCoverage(shading, hookBlock.hooks, source, f, s))
        return false;
    depth = outputDepth(hookBlock.hooks, f);
    return true;
}

void pbr_roundPass(uint idx, bool depthPass)
{
    if (idx >= params.numPrimitives)
        return;
    RoundPrimitive p = pbr_fetchRound(idx);
    int4 box;
    if (!roundBounds(p, params.mvp, params.width, params.height, box))
        return;
    for (int py = box.y; py <= box.w; py++) {
        for (int px = box.x; px <= box.z; px++) {
            RoundHit h;
            if (!roundHit(params.shape, p, params.clipToModel, params.mvp,
                          params.width, params.height, px, py, h))
                continue;
            PBRSource       source = { lerp(p.c0, p.c1, h.u) };
            FragmentContext f      = pbr_roundFragment(h, idx, px, py);
            SurfaceSample   s;
            float           depth;
            if (!pbr_fragmentDepth(source, f, s, depth))
                continue;
            uint pixIdx = uint(py)*params.width + uint(px);
            if (depthPass) {
                depthBufI[pixIdx].min(depthToU32(depth));
                continue;
            }
            if (depthToU32(depth) > depthBufI[pixIdx].load() + kDepthTolerance)
                continue;
            float3 albedo = f.diffuseColor;
            if (!surfaceShade(shading, hookBlock.hooks, source, f, s))
                continue;
            colorBuf[pixIdx] = f.color;
            storeAux(Aux(), params.auxMask, pixIdx, f.primitiveId, params.drawId, s.normal, albedo);
        }
    }
}

[shader("compute")]
[numthreads(256, 1, 1)]
void pbr_depth_main(uint3 gid : SV_DispatchThreadID)
{
    if (params.shape != kShapeTriangles) {
        pbr_roundPass(gid.x, true);
        return;
    }
    uint triIdx = gid.x;
    if (triIdx >= params.numPrimitives)
        return;

    PBRTriangle r;
    if (!pbr_setupTriangle(triIdx, r))
        return;

    for (int py = int(r.t.minY); py <= int(r.t.maxY); py++) {
        for (int px = int(r.t.minX); px <= int(r.t.maxX); px++) {
            float3 w = barycentric(r.t, px, py);
            if (!covered(w))
                continue;
            PBRSource       source = { pbr_triangleColor(r, w) };
            FragmentContext f      = pbr_fragment(r, w, px, py, interpolateDepth(r.t, w));
            SurfaceSample   s;
            float           depth;
            if (!pbr_fragmentDepth(source, f, s, depth))
                continue;
            uint pixIdx = uint(py)*params.width + uint(px);
            depthBufI[pixIdx].min(depthToU32(depth));
        }
    }
}

[shader("compute")]
[numthreads(256, 1, 1)]
void pbr_main(uint3 gid : SV_DispatchThreadID)
{
    if (params.shape != kShapeTriangles) {
        pbr_roundPass(gid.x, false);
        return;
    }
    uint triIdx = gid.x;
    if (triIdx >= params.numPrimitives)
        return;

    PBRTriangle r;
    if (!pbr_setupTriangle(triIdx, r))
        return;

    for (int py = int(r.t.minY); py <= int(r.t.maxY); py++) {
        for (int px = int(r.t.minX); px <= int(r.t.maxX); px++) {
            float3 w = barycentric(r.t, px, py);
            if (!covered(w))
                continue;
            PBRSource       source = { pbr_triangleColor(r, w) };
            FragmentContext f      = pbr_fragment(r, w, px, py, interpolateDepth(r.t, w));
            SurfaceSample   s;
            float           depth;
            if (!pbr_fragmentDepth(source, f, s, depth))
                continue;
            uint pixIdx = uint(py)*params.width + uint(px);
            if (depthToU32(depth) > depthBufI[pixIdx].load() + kDepthTolerance)
                continue;
            float3 albedo = f.diffuseColor;
            if (!surfaceShade(shading, hookBlock.hooks, source, f, s))
                continue;
            colorBuf[pixIdx] = f.color;
            storeAux(Aux(), params.auxMask, pixIdx, f.primitiveId, params.drawId, s.normal, albedo);
        }
    }
}

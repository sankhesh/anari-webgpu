// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

import anari_raster_common;

struct ClearUniforms
{
    float4 bgColor;
    uint   width;
    uint   height;
    uint   auxMask;
    uint   keepColor;
};

[vk::binding(0, 0)] RWStructuredBuffer<float4> colorBuf;
[vk::binding(1, 0)] RWStructuredBuffer<float>  depthBuf;
[vk::binding(2, 0)] ConstantBuffer<ClearUniforms> params;
[vk::binding(3, 0)] RWStructuredBuffer<uint>   auxBuf;

struct Aux : IAuxBuffer
{
    void store(uint i, uint value) { auxBuf[i] = value; }
};

[shader("compute")]
[numthreads(256, 1, 1)]
void main(uint3 gid : SV_DispatchThreadID)
{
    uint idx = gid.x;
    if (idx >= params.width * params.height)
        return;

    if (params.keepColor == 0u)
        colorBuf[idx] = params.bgColor;
    depthBuf[idx] = 1.f;
    storeAux(Aux(), params.auxMask, idx, kNoId, kNoId, float3(0.f), float3(0.f));
}

[shader("compute")]
[numthreads(256, 1, 1)]
void resolve_main(uint3 gid : SV_DispatchThreadID)
{
    uint n   = params.width * params.height;
    uint idx = gid.x;
    if (idx >= n)
        return;

    float4 front  = colorBuf[idx + n];
    float4 behind = colorBuf[idx];
    colorBuf[idx] = float4(front.rgb + front.a * behind.rgb, 1.f - front.a + front.a * behind.a);
    depthBuf[idx] = min(depthBuf[idx], depthBuf[idx + n]);
}

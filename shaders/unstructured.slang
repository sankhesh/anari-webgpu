// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

// A volume over an unstructured field. Each ray walks the tetrahedra of the mesh from face to
// face, and a hierarchy over the boundary faces finds where it enters. spatial_field/TetMesh.h
// describes the three arrays, and TetMesh::march is the same walk on the CPU.

import anari_raster_common;
import slangkit_volume;

static const uint  kNone       = 0xffffffffu;
static const uint  kNoFace     = 4u;
static const uint  kStackSize  = 32u;
static const uint  kStallLimit = 4u;
static const float kOpaque     = 0.999f;
static const float kFar        = 3.0e38f;

struct MeshUniforms
{
    float4x4 inverseViewProjection;
    float4x4 viewProjection;
    float4x4 worldToObject;
    float4   eye;
    float4   lower;
    float4   upper;
    float    valueMin;
    float    valueScale;
    float    unitDistance;
    float    bins;
    uint     width;
    uint     height;
    uint     orthographic;
    uint     cellValues;
    uint     vertexCount;
    uint     nodeCount;
    uint     maxSteps;
    uint     auxMask;
    uint     drawId;
    uint     pad0;
    uint     pad1;
    uint     pad2;
};

[vk::binding(0, 0)] RWStructuredBuffer<float4>   colorBuf;
[vk::binding(1, 0)] RWStructuredBuffer<uint>     depthBuf;
[vk::binding(2, 0)] ConstantBuffer<MeshUniforms> params;
[vk::binding(3, 0)] StructuredBuffer<float4>     vertices;
[vk::binding(4, 0)] StructuredBuffer<uint4>      tets;
[vk::binding(5, 0)] RWStructuredBuffer<uint>     auxBuf;
[vk::binding(6, 0)] StructuredBuffer<uint4>      shell;
[vk::binding(7, 0)] StructuredBuffer<float4>     integral;
[vk::binding(8, 0)] StructuredBuffer<uint>       surfaceDepth;

struct Aux : IAuxBuffer
{
    void store(uint i, uint value) { auxBuf[i] = value; }
};

struct Crossing
{
    float tIn;
    float tOut;
    uint  faceIn;
    uint  faceOut;
    float base;
    float slope;
};

// Where the ray leaves and enters a tetrahedron, looking at every face but skip, and the value
// along the ray as base + slope * t.
Crossing crossTet(uint tet, float3 origin, float3 direction, uint skip)
{
    uint4  corner = tets[tet * 2u];
    float4 v[4];
    v[0] = vertices[corner.x];
    v[1] = vertices[corner.y];
    v[2] = vertices[corner.z];
    v[3] = vertices[corner.w];
    float3 p = v[0].xyz;
    float3 a = v[1].xyz - p;
    float3 b = v[2].xyz - p;
    float3 c = v[3].xyz - p;
    float3 g[4];
    g[1] = cross(b, c);
    g[2] = cross(c, a);
    g[3] = cross(a, b);
    g[0] = float3(0.f) - g[1] - g[2] - g[3];
    float volume = dot(a, g[1]);

    Crossing r;
    r.tIn     = -kFar;
    r.tOut    = kFar;
    r.faceIn  = kNoFace;
    r.faceOut = kNoFace;
    float base  = 0.f;
    float slope = 0.f;
    for (uint k = 0u; k < 4u; k++) {
        float distance = dot(g[k], (k == 0u ? v[1].xyz : p) - origin);
        float rate     = dot(g[k], direction);
        base  -= distance * v[k].w;
        slope += rate * v[k].w;
        if (k == skip || rate == 0.f)
            continue;
        float t = distance / rate;
        if (rate < 0.f && t < r.tOut) {
            r.tOut    = t;
            r.faceOut = k;
        }
        if (rate > 0.f && t > r.tIn) {
            r.tIn    = t;
            r.faceIn = k;
        }
    }
    if (params.cellValues != 0u) {
        r.base  = vertices[params.vertexCount + tet / 4u][tet % 4u];
        r.slope = 0.f;
    } else {
        r.base  = base / volume;
        r.slope = slope / volume;
    }
    return r;
}

uint4 neighborsOf(uint tet) { return tets[tet * 2u + 1u]; }

// The face of a tetrahedron with these neighbors that other is behind.
uint faceToward(uint4 neighbors, uint other)
{
    uint face = kNoFace;
    for (uint k = 0u; k < 4u; k++)
        if (neighbors[k] == other)
            face = k;
    return face;
}

struct Hit
{
    float t;
    uint  tet;
    uint  face;
    bool  front;
};

float enterNode(uint node, float3 origin, float3 inverse, float tMin, float tMax)
{
    float3 lo    = asfloat(shell[node * 2u].xyz);
    float3 hi    = asfloat(shell[node * 2u + 1u].xyz);
    float3 t0    = (lo - origin) * inverse;
    float3 t1    = (hi - origin) * inverse;
    float3 tn    = min(t0, t1);
    float3 tf    = max(t0, t1);
    float  tNear = max(max(tn.x, tn.y), max(tn.z, tMin));
    float  tFar  = min(min(tf.x, tf.y), min(tf.z, tMax));
    return tNear <= tFar ? tNear : kFar;
}

// The nearest boundary face the ray meets from tMin on that is not a face of skipTet. Of two
// faces within tie of each other, one that the ray leaves the mesh through is the nearer: where
// the ray leaves one cell and enters another at the same place, it is still inside the first.
Hit traceShell(float3 origin, float3 direction, float tMin, float tMax, float tie, uint skipTet)
{
    Hit best;
    best.t     = tMax;
    best.tet   = kNone;
    best.face  = 0u;
    best.front = false;

    float3 safe    = float3(abs(direction.x) > 1e-20f ? direction.x : (direction.x < 0.f ? -1e-20f : 1e-20f),
                            abs(direction.y) > 1e-20f ? direction.y : (direction.y < 0.f ? -1e-20f : 1e-20f),
                            abs(direction.z) > 1e-20f ? direction.z : (direction.z < 0.f ? -1e-20f : 1e-20f));
    float3 inverse = 1.f / safe;

    uint stack[kStackSize];
    uint top = 0u;
    if (enterNode(0u, origin, inverse, tMin, best.t + tie) < kFar) {
        stack[0] = 0u;
        top      = 1u;
    }
    while (top > 0u) {
        top--;
        uint node  = stack[top];
        uint first = shell[node * 2u].w;
        uint count = shell[node * 2u + 1u].w;
        if (count == 0u) {
            float tLeft     = enterNode(first, origin, inverse, tMin, best.t + tie);
            float tRight    = enterNode(first + 1u, origin, inverse, tMin, best.t + tie);
            bool  leftFirst = tLeft <= tRight;
            if (max(tLeft, tRight) < kFar && top < kStackSize) {
                stack[top] = leftFirst ? first + 1u : first;
                top++;
            }
            if (min(tLeft, tRight) < kFar && top < kStackSize) {
                stack[top] = leftFirst ? first : first + 1u;
                top++;
            }
            continue;
        }
        for (uint i = first; i < first + count; i++) {
            uint4 triangle = shell[params.nodeCount * 2u + i];
            if (triangle.w / 4u == skipTet)
                continue;
            float3 p   = vertices[triangle.x].xyz;
            float3 e1  = vertices[triangle.y].xyz - p;
            float3 e2  = vertices[triangle.z].xyz - p;
            float3 h   = cross(direction, e2);
            float  det = dot(e1, h);
            if (det == 0.f)
                continue;
            float3 s = origin - p;
            float  u = dot(s, h) / det;
            float3 q = cross(s, e1);
            float  v = dot(direction, q) / det;
            float  t = dot(e2, q) / det;
            if (u < -1e-6f || v < -1e-6f || u + v > 1.f + 1e-6f || t < tMin || t >= tMax)
                continue;
            bool  front = det > 0.f;
            float limit = best.t;
            if (best.tet != kNone && front != best.front)
                limit = front ? best.t - tie : best.t + tie;
            if (t >= limit)
                continue;
            best.t     = t;
            best.tet   = triangle.w / 4u;
            best.face  = triangle.w % 4u;
            best.front = front;
        }
    }
    return best;
}

// The transfer function as TransferFunction1DVolume::integralTable lays it out: the integral over
// the value range up to each of bins + 1 values, then the function at them.
float4 valueAt(float s)
{
    float x    = clamp(s, 0.f, 1.f) * params.bins;
    float i    = min(floor(x), params.bins - 1.f);
    uint  base = uint(params.bins) + 1u + uint(i);
    return lerp(integral[base], integral[base + 1u], x - i);
}

float4 integralAt(float s)
{
    float  x    = s * params.bins;
    float  i    = clamp(floor(x), 0.f, params.bins - 1.f);
    float  f    = x - i;
    uint   base = uint(params.bins) + 1u + uint(i);
    float4 v0   = integral[base];
    float4 v1   = integral[base + 1u];
    // Outside the range the function keeps the value of its end.
    if (f < 0.f)
        return integral[uint(i)] + v0 * (f / params.bins);
    if (f > 1.f)
        return integral[uint(i) + 1u] + v1 * ((f - 1.f) / params.bins);
    return integral[uint(i)] + (v0 * f + (v1 - v0) * (0.5f * f * f)) / params.bins;
}

// The mean over a span of values of the extinction times the color, and of the extinction.
float4 meanOver(float s0, float s1)
{
    if (abs(s1 - s0) * params.bins > 0.25f)
        return (integralAt(s1) - integralAt(s0)) / (s1 - s0);
    return valueAt(0.5f * (s0 + s1));
}

// Composites a stretch of the ray along which the value changes linearly. Returns false once
// nothing behind it can show.
bool addSegment(float t0, float t1, float value0, float value1, inout float4 result)
{
    float s0     = (value0 - params.valueMin) * params.valueScale;
    float s1     = (value1 - params.valueMin) * params.valueScale;
    float length = (t1 - t0) / params.unitDistance;
    float depth  = meanOver(s0, s1).w * length;
    if (!(depth > 0.f))
        return true;
    uint  pieces = uint(clamp(ceil(min(abs(s1 - s0) * 256.f, depth * 8.f)), 1.f, 32.f));
    float step   = (s1 - s0) / float(pieces);
    for (uint k = 0u; k < pieces; k++) {
        float4 m = meanOver(s0 + step * float(k), s0 + step * float(k + 1u));
        if (!(m.w > 0.f))
            continue;
        float a = 1.f - exp(-m.w * length / float(pieces));
        result += (1.f - result.a) * a * float4(m.rgb / m.w, 1.f);
        if (result.a >= kOpaque)
            return false;
    }
    return true;
}

[shader("compute")]
[numthreads(256, 1, 1)]
void mesh_main(uint3 gid : SV_DispatchThreadID)
{
    uint pix = gid.x;
    if (pix >= params.width * params.height)
        return;

    uint   px  = pix % params.width;
    uint   py  = pix / params.width;
    float2 ndc = float2((float(px) + 0.5f) / float(params.width) * 2.f - 1.f,
                        1.f - (float(py) + 0.5f) / float(params.height) * 2.f);

    float3 worldOrigin = params.orthographic != 0u
        ? unproject(params.inverseViewProjection, ndc, 0.f)
        : params.eye.xyz;
    float3 farPoint       = unproject(params.inverseViewProjection, ndc, 1.f);
    float3 worldDirection = normalize(farPoint - worldOrigin);
    float  tLimit         = distance(worldOrigin, farPoint);
    float  surface        = asfloat(surfaceDepth[pix]);
    if (surface < 1.f)
        tLimit = min(tLimit, dot(unproject(params.inverseViewProjection, ndc, surface) - worldOrigin,
                                 worldDirection));

    float3 origin    = mul(params.worldToObject, float4(worldOrigin, 1.f)).xyz;
    float3 direction = mul(params.worldToObject, float4(worldDirection, 0.f)).xyz;
    float3 center    = 0.5f * (params.lower.xyz + params.upper.xyz);
    float  epsilon   = 1e-5f * (length(params.upper.xyz - params.lower.xyz) + length(origin - center))
                     / length(direction);

    float4 result  = float4(0.f);
    uint   tet     = kNone;
    uint4  around  = uint4(kNone);
    uint   faceIn  = kNoFace;
    uint   lastTet = kNone;
    uint   stall   = 0u;
    float  t       = 0.f;
    float  tShell  = -kFar;
    float  tEntry  = 0.f;
    bool   entered = false;
    for (uint step = 0u; step < params.maxSteps; step++) {
        if (tet == kNone) {
            // Outside every tetrahedron the ray knows of. The nearest boundary face ahead tells
            // where it is: in front of the mesh if the face looks at the ray, and inside it
            // otherwise.
            float tMin = stall > kStallLimit ? t + epsilon : max(t - epsilon, 0.f);
            Hit   hit  = traceShell(origin, direction, tMin, tLimit, epsilon, lastTet);
            if (hit.tet == kNone)
                break;
            stall  = hit.t <= tShell + epsilon ? stall + 1u : 0u;
            tShell = hit.t;
            tet    = hit.tet;
            around = neighborsOf(tet);
            faceIn = hit.face;
            if (hit.front) {
                t = max(t, hit.t);
            } else {
                // Walk back to the tetrahedron that holds the point the ray has reached.
                uint faceOut = hit.face;
                for (; step < params.maxSteps; step++) {
                    Crossing c = crossTet(tet, origin, direction, faceOut);
                    faceIn = kNoFace;
                    if (c.faceIn == kNoFace || c.tIn <= t)
                        break;
                    uint next = around[c.faceIn];
                    if (next == kNone) {
                        faceIn = c.faceIn;
                        t      = c.tIn;
                        break;
                    }
                    around  = neighborsOf(next);
                    faceOut = faceToward(around, tet);
                    tet     = next;
                }
            }
            if (!entered)
                tEntry = t;
            entered = true;
            continue;
        }

        Crossing c    = crossTet(tet, origin, direction, faceIn);
        float    tOut = c.faceOut == kNoFace ? t : max(c.tOut, t);
        float    tEnd = min(tOut, tLimit);
        if (tEnd > t && !addSegment(t, tEnd, c.base + c.slope * t, c.base + c.slope * tEnd, result))
            break;
        if (tOut >= tLimit)
            break;
        uint next = c.faceOut == kNoFace ? kNone : around[c.faceOut];
        t = tOut;
        if (next == kNone) {
            lastTet = tet;
            tet     = kNone;
            continue;
        }
        around = neighborsOf(next);
        faceIn = faceToward(around, tet);
        tet    = next;
    }
    if (!entered)
        return;

    float4 entry = mul(params.viewProjection, float4(worldOrigin + tEntry * worldDirection, 1.f));
    uint   depth = asuint(clamp(entry.z / entry.w, 0.f, 1.f));
    if (depth < depthBuf[pix]) {
        depthBuf[pix] = depth;
        storeAux(Aux(), params.auxMask, pix, 0u, params.drawId, float3(0.f), float3(0.f));
    }

    if (result.a <= 0.f)
        return;
    float3 color  = min(result.rgb, float3(1.f));
    float  a      = min(result.a, 1.f);
    float4 behind = colorBuf[pix];
    colorBuf[pix] = float4(color + behind.rgb * (1.f - a), a + behind.a * (1.f - a));
}

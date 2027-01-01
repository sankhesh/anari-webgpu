// Copyright 2026 Kitware, Inc.
// SPDX-License-Identifier: Apache-2.0

module anari_raster_common;

import slangkit_intersect;

public uint depthToU32(float d)
{
    return asuint(clamp(d, 0.f, 1.f));
}

public float edgeFunction(float2 a, float2 b, float2 c)
{
    bool   swap = a.x > b.x || (a.x == b.x && a.y > b.y);
    float2 p    = swap ? b : a;
    float2 q    = swap ? a : b;
    float  e    = (c.x - p.x) * (q.y - p.y) - (c.y - p.y) * (q.x - p.x);
    return swap ? -e : e;
}

public static const uint kDepthTolerance = 256u;

public struct ScreenTriangle
{
    public float3 s0 = float3(0.f);
    public float3 s1 = float3(0.f);
    public float3 s2 = float3(0.f);
    public float3 ndc0 = float3(0.f);
    public float3 ndc1 = float3(0.f);
    public float3 ndc2 = float3(0.f);
    public float  area = 0.f;
    public float  minX = 0.f;
    public float  maxX = 0.f;
    public float  minY = 0.f;
    public float  maxY = 0.f;
};

public bool setupScreenTriangleClip(float4 c0, float4 c1, float4 c2,
                                    uint width, uint height, out ScreenTriangle t)
{
    t = ScreenTriangle();
    if (c0.w <= 0.f || c1.w <= 0.f || c2.w <= 0.f)
        return false;

    t.ndc0 = c0.xyz / c0.w;
    t.ndc1 = c1.xyz / c1.w;
    t.ndc2 = c2.xyz / c2.w;

    float W = float(width);
    float H = float(height);
    t.s0 = float3((t.ndc0.x*0.5f+0.5f)*W, (1.f-(t.ndc0.y*0.5f+0.5f))*H, t.ndc0.z);
    t.s1 = float3((t.ndc1.x*0.5f+0.5f)*W, (1.f-(t.ndc1.y*0.5f+0.5f))*H, t.ndc1.z);
    t.s2 = float3((t.ndc2.x*0.5f+0.5f)*W, (1.f-(t.ndc2.y*0.5f+0.5f))*H, t.ndc2.z);

    t.minX = max(0.f, min(min(t.s0.x, t.s1.x), t.s2.x));
    t.maxX = min(W-1.f, max(max(t.s0.x, t.s1.x), t.s2.x));
    t.minY = max(0.f, min(min(t.s0.y, t.s1.y), t.s2.y));
    t.maxY = min(H-1.f, max(max(t.s0.y, t.s1.y), t.s2.y));

    t.area = edgeFunction(t.s0.xy, t.s1.xy, t.s2.xy);
    return abs(t.area) >= 1e-6f;
}

public float3 barycentric(ScreenTriangle t, int px, int py)
{
    float2 p = float2(float(px)+0.5f, float(py)+0.5f);
    return float3(edgeFunction(t.s1.xy, t.s2.xy, p) / t.area,
                  edgeFunction(t.s2.xy, t.s0.xy, p) / t.area,
                  edgeFunction(t.s0.xy, t.s1.xy, p) / t.area);
}

public bool covered(float3 w) { return w.x >= 0.f && w.y >= 0.f && w.z >= 0.f; }

public float interpolateDepth(ScreenTriangle t, float3 w)
{
    return w.x*t.s0.z + w.y*t.s1.z + w.z*t.s2.z;
}

public struct ImageParams
{
    public float4x4 inTransform;
    public float4   inOffset;
    public float4x4 outTransform;
    public float4   outOffset;
    public uint     enabled;
    public uint     width;
    public uint     height;
    public uint     linearFilter;
    public uint     wrap1;
    public uint     wrap2;
    public uint     depth;
    public uint     wrap3;
};

public interface ITexels
{
    float4 texel(uint i);
}

int wrapIndex(int i, int size, uint mode)
{
    if (mode == 1u)
        return ((i % size) + size) % size;
    if (mode == 2u) {
        int x = abs(i + (i < 0 ? 1 : 0)) % (2 * size);
        return x >= size ? 2 * size - x - 1 : x;
    }
    return clamp(i, 0, size - 1);
}

float4 imageSlice<T : ITexels>(T texels, ImageParams p, int z, float lx, float ly)
{
    int    w  = int(p.width);
    int    h  = int(p.height);
    int    x0 = int(floor(lx));
    int    y0 = int(floor(ly));
    float  fx = lx - float(x0);
    float  fy = ly - float(y0);
    int    xl = wrapIndex(x0, w, p.wrap1);
    int    xu = wrapIndex(x0 + 1, w, p.wrap1);
    int    yl = wrapIndex(y0, h, p.wrap2);
    int    yu = wrapIndex(y0 + 1, h, p.wrap2);
    int    base = z * h;
    float4 v00 = texels.texel(uint((base + yl) * w + xl));
    float4 v01 = texels.texel(uint((base + yu) * w + xl));
    float4 v10 = texels.texel(uint((base + yl) * w + xu));
    float4 v11 = texels.texel(uint((base + yu) * w + xu));
    if (p.linearFilter != 0u)
        return lerp(lerp(v00, v01, fy), lerp(v10, v11, fy), fx);
    return fx < 0.5f ? (fy < 0.5f ? v00 : v01) : (fy < 0.5f ? v10 : v11);
}

public float4 sampleImage<T : ITexels>(T texels, ImageParams p, float4 attribute)
{
    float4 a  = mul(p.inTransform, attribute) + p.inOffset;
    float  x  = p.wrap1 == 1u ? a.x - floor(a.x) : a.x;
    float  y  = p.wrap2 == 1u ? a.y - floor(a.y) : a.y;
    float  z  = p.wrap3 == 1u ? a.z - floor(a.z) : a.z;
    float  lx = (x - 0.5f / float(p.width)) * float(p.width);
    float  ly = (y - 0.5f / float(p.height)) * float(p.height);
    float  lz = (z - 0.5f / float(p.depth)) * float(p.depth);
    int    d  = int(p.depth);
    int    z0 = int(floor(lz));
    float  fz = lz - float(z0);
    float4 v0 = imageSlice(texels, p, wrapIndex(z0, d, p.wrap3), lx, ly);
    float4 v;
    if (d == 1)
        v = v0;
    else {
        float4 v1 = imageSlice(texels, p, wrapIndex(z0 + 1, d, p.wrap3), lx, ly);
        v = p.linearFilter != 0u ? lerp(v0, v1, fz) : (fz < 0.5f ? v0 : v1);
    }
    return mul(p.outTransform, v) + p.outOffset;
}

public static const uint kMaxLights = 64u;

// Type 0 is directional, 1 a point, 2 a spot and 3 a small emitting area that faces 'direction'.
public struct SceneLight
{
    public float3 position;
    public uint   type;
    public float3 direction;
    public float  coneAngle;
    public float3 emission;
    public float  coneSoftAngle;
    public float  softening;
    public uint   sides;
    public float2 pad;
};

// Diffuse light from an environment, as spherical harmonics in the environment's frame.
public struct Environment
{
    public float4   coefficients[9];
    public float4x4 toLocal;

    public float3 radiance(float3 normal)
    {
        float3 n = normalize(mul(toLocal, float4(normal, 0.f)).xyz);
        float3 r = coefficients[0].rgb + coefficients[1].rgb * n.y + coefficients[2].rgb * n.z
                 + coefficients[3].rgb * n.x + coefficients[4].rgb * (n.x * n.y)
                 + coefficients[5].rgb * (n.y * n.z)
                 + coefficients[6].rgb * (3.f * n.z * n.z - 1.f)
                 + coefficients[7].rgb * (n.x * n.z)
                 + coefficients[8].rgb * (n.x * n.x - n.y * n.y);
        return max(r, float3(0.f));
    }
};

public struct SceneLights
{
    public SceneLight  lights[kMaxLights];
    public Environment environment;
};

public float3 lightIrradiance(SceneLight l, float3 position, out float3 L)
{
    if (l.type == 0u) {
        L = -l.direction;
        return l.emission;
    }
    float3 toLight = l.position - position;
    float  d2      = max(dot(toLight, toLight), 1e-8f);
    L = toLight * rsqrt(d2);
    if (l.type == 1u)
        return l.emission / d2;
    float c      = clamp(dot(-L, l.direction), -1.f, 1.f);
    float theta  = acos(c);
    float weight = l.coneAngle > l.coneSoftAngle
        ? 1.f - smoothstep(l.coneSoftAngle, l.coneAngle, theta)
        : (theta <= l.coneAngle ? 1.f : 0.f);
    if (l.type == 2u)
        return l.emission * (weight / d2);
    float facing = max(l.sides == 2u ? abs(c) : c, 0.f);
    return l.emission * (weight * facing / (d2 + l.softening));
}

public static const uint kAuxIds    = 1u;
public static const uint kAuxNormal = 2u;
public static const uint kAuxAlbedo = 4u;
public static const uint kNoId      = 0xffffffffu;

public struct AuxLayout
{
    public uint mask = 0u;

    public uint normal() { return (mask & kAuxIds) != 0u ? 2u : 0u; }
    public uint albedo() { return normal() + ((mask & kAuxNormal) != 0u ? 3u : 0u); }
    public uint stride() { return albedo() + ((mask & kAuxAlbedo) != 0u ? 3u : 0u); }
};

public interface IAuxBuffer
{
    void store(uint i, uint value);
}

public void storeAux<T : IAuxBuffer>(T buffer, uint mask, uint pixel, uint primitive, uint draw,
                                     float3 normal, float3 albedo)
{
    AuxLayout layout = { mask };
    uint      base   = pixel * layout.stride();
    if ((mask & kAuxIds) != 0u) {
        buffer.store(base, primitive);
        buffer.store(base + 1u, draw);
    }
    if ((mask & kAuxNormal) != 0u) {
        uint n = base + layout.normal();
        buffer.store(n, asuint(normal.x));
        buffer.store(n + 1u, asuint(normal.y));
        buffer.store(n + 2u, asuint(normal.z));
    }
    if ((mask & kAuxAlbedo) != 0u) {
        uint a = base + layout.albedo();
        buffer.store(a, asuint(albedo.x));
        buffer.store(a + 1u, asuint(albedo.y));
        buffer.store(a + 2u, asuint(albedo.z));
    }
}

public static const uint kShapeTriangles = 0u;
public static const uint kShapeSphere    = 1u;
public static const uint kShapeCylinder  = 2u;
public static const uint kShapeCone      = 3u;
public static const uint kShapeCurve     = 4u;

public struct RoundPrimitive
{
    public float3 p0   = float3(0.f);
    public float  r0   = 0.f;
    public float3 p1   = float3(0.f);
    public float  r1   = 0.f;
    public float4 c0   = float4(1.f);
    public float4 c1   = float4(1.f);
    public uint   caps = 0u;
};

public struct RoundHit
{
    public float3 position = float3(0.f);
    public float3 normal   = float3(0.f, 0.f, 1.f);
    public float  u        = 0.f;
    public float  depth    = 0.f;
    public bool   front    = true;
};

public bool roundBounds(RoundPrimitive p, float4x4 mvp, uint width, uint height,
                        out int4 box)
{
    float  W  = float(width);
    float  H  = float(height);
    float3 lo = min(p.p0 - p.r0, p.p1 - p.r1);
    float3 hi = max(p.p0 + p.r0, p.p1 + p.r1);
    float2 smin = float2(W, H);
    float2 smax = float2(-1.f, -1.f);
    bool   behind = false;
    for (uint i = 0u; i < 8u; i++) {
        float3 c = float3((i & 1u) != 0u ? hi.x : lo.x,
                          (i & 2u) != 0u ? hi.y : lo.y,
                          (i & 4u) != 0u ? hi.z : lo.z);
        float4 clip = mul(mvp, float4(c, 1.f));
        if (clip.w <= 1e-6f) {
            behind = true;
            continue;
        }
        float2 ndc = clip.xy / clip.w;
        float2 s   = float2((ndc.x*0.5f+0.5f)*W, (1.f-(ndc.y*0.5f+0.5f))*H);
        smin = min(smin, s);
        smax = max(smax, s);
    }
    if (behind) {
        smin = float2(0.f, 0.f);
        smax = float2(W, H);
    }
    box = int4(int(max(floor(smin.x), 0.f)), int(max(floor(smin.y), 0.f)),
               int(min(smax.x, W-1.f)), int(min(smax.y, H-1.f)));
    return box.x <= box.z && box.y <= box.w;
}

Hit roundIntersect(uint shape, RoundPrimitive p, Ray ray)
{
    Hit hit = Hit();
    if (shape == kShapeSphere)
        intersectSphere(ray, p.p0, p.r0, hit);
    else if (shape == kShapeCurve)
        intersectCurveSegment(ray, p.p0, p.r0, p.p1, p.r1, hit);
    else
        intersectCappedCone(ray, p.p0, p.r0, p.p1, p.r1, p.caps, hit);
    return hit;
}

// With 'exit' set, the hit is where the ray leaves the primitive.
public bool roundHit(uint shape, RoundPrimitive p, float4x4 clipToModel, float4x4 mvp,
                     uint width, uint height, int px, int py, bool exit, out RoundHit h)
{
    h = RoundHit();
    float2 size  = float2(float(width), float(height));
    float2 pixel = float2(float(px), float(py)) + 0.5f;
    Ray    ray   = unprojectRay(clipToModel, pixelToNdc(pixel, size));
    Hit    hit   = roundIntersect(shape, p, ray);
    if (!hit.found())
        return false;
    if (exit) {
        float start = hit.t + 1e-4f * max(p.r0, p.r1);
        ray.origin  = ray.at(start);
        ray.tMax    = ray.tMax - start;
        hit         = roundIntersect(shape, p, ray);
        if (!hit.found())
            return false;
    }
    h.position = ray.at(hit.t);
    h.normal   = hit.normal;
    h.u        = hit.u;
    h.front    = dot(hit.normal, ray.direction) < 0.f;
    float4 clip = mul(mvp, float4(h.position, 1.f));
    if (clip.w <= 0.f)
        return false;
    h.depth = clip.z / clip.w;
    return h.depth >= 0.f && h.depth <= 1.f;
}

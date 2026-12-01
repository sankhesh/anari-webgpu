// Copyright 2026 The anari-webgpu Authors
// SPDX-License-Identifier: Apache-2.0

module anari_raster_common;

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

public static const uint kMaxLights = 32u;

public struct SceneLight
{
    public float3 position;
    public uint   type;
    public float3 direction;
    public float  coneAngle;
    public float3 emission;
    public float  coneSoftAngle;
};

public struct SceneLights
{
    public SceneLight lights[kMaxLights];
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
    float weight = 1.f;
    if (l.type == 2u) {
        float theta = acos(clamp(dot(-L, l.direction), -1.f, 1.f));
        weight = l.coneAngle > l.coneSoftAngle
            ? 1.f - smoothstep(l.coneSoftAngle, l.coneAngle, theta)
            : (theta <= l.coneAngle ? 1.f : 0.f);
    }
    return l.emission * (weight / d2);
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

public void pixelRay(float4x4 clipToModel, uint width, uint height, int px, int py,
                     out float3 origin, out float3 dir, out float tFar)
{
    float2 ndc = float2((float(px)+0.5f)/float(width)*2.f-1.f,
                        1.f-(float(py)+0.5f)/float(height)*2.f);
    float4 a = mul(clipToModel, float4(ndc, 0.f, 1.f));
    float4 b = mul(clipToModel, float4(ndc, 1.f, 1.f));
    origin = a.xyz / a.w;
    float3 d = b.xyz / b.w - origin;
    tFar = length(d);
    dir  = d / tFar;
}

void intersectSphere(float3 o, float3 d, float3 c, float r, float u,
                     inout float tBest, inout float3 nBest, inout float uBest)
{
    float3 f    = o - c;
    float  b    = -dot(f, d);
    float3 l    = f + b*d;
    float  disc = r*r - dot(l, l);
    if (r <= 0.f || disc < 0.f)
        return;
    float q  = b + (b >= 0.f ? 1.f : -1.f) * sqrt(disc);
    float t0 = q != 0.f ? (dot(f, f) - r*r) / q : 0.f;
    float t1 = q;
    float t  = min(t0, t1) >= 0.f ? min(t0, t1) : max(t0, t1);
    if (t < 0.f || t >= tBest)
        return;
    tBest = t;
    nBest = (f + t*d) / r;
    uBest = u;
}

void intersectConeBody(float3 o, float3 d, float3 pa, float3 pb, float ra, float rb,
                       inout float tBest, inout float3 nBest, inout float uBest)
{
    float3 ba = pb - pa;
    float3 oa = o - pa;
    float  m0 = dot(ba, ba);
    if (m0 <= 0.f || max(ra, rb) <= 0.f)
        return;
    float m1 = dot(oa, ba);
    float m2 = dot(d, ba);
    float m3 = dot(d, oa);
    float m5 = dot(oa, oa);
    float rr = ra - rb;
    float hy = m0 + rr*rr;
    float k2 = m0*m0 - m2*m2*hy;
    float k1 = m0*m0*m3 - m1*m2*hy + m0*ra*rr*m2;
    float k0 = m0*m0*m5 - m1*m1*hy + m0*ra*(2.f*rr*m1 - m0*ra);
    float t0, t1;
    if (abs(k2) > 1e-6f * m0*m0) {
        float h = k1*k1 - k2*k0;
        if (h < 0.f)
            return;
        float sh = sqrt(h);
        t0 = (-k1 - sh) / k2;
        t1 = (-k1 + sh) / k2;
    } else if (abs(k1) > 0.f) {
        t0 = t1 = -0.5f * k0 / k1;
    } else {
        return;
    }
    for (uint i = 0u; i < 2u; i++) {
        float t = i == 0u ? t0 : t1;
        float y = m1 + t*m2;
        if (t < 0.f || t >= tBest || y < 0.f || y > m0)
            continue;
        tBest = t;
        nBest = normalize(m0*(m0*(oa + t*d) + rr*ba*ra) - ba*hy*y);
        uBest = y / m0;
    }
}

void intersectDisc(float3 o, float3 d, float3 c, float3 n, float r, float u,
                   inout float tBest, inout float3 nBest, inout float uBest)
{
    float denom = dot(d, n);
    if (r <= 0.f || denom == 0.f)
        return;
    float  t = dot(c - o, n) / denom;
    float3 x = o + t*d - c;
    if (t < 0.f || t >= tBest || dot(x, x) > r*r)
        return;
    tBest = t;
    nBest = n;
    uBest = u;
}

public bool roundHit(uint shape, RoundPrimitive p, float4x4 clipToModel, float4x4 mvp,
                     uint width, uint height, int px, int py, out RoundHit h)
{
    h = RoundHit();
    float3 o, d;
    float  tFar;
    pixelRay(clipToModel, width, height, px, py, o, d, tFar);
    float  t = tFar;
    float3 n = float3(0.f, 0.f, 1.f);
    float  u = 0.f;
    if (shape == kShapeSphere) {
        intersectSphere(o, d, p.p0, p.r0, 0.f, t, n, u);
    } else {
        intersectConeBody(o, d, p.p0, p.p1, p.r0, p.r1, t, n, u);
        if (shape == kShapeCurve) {
            intersectSphere(o, d, p.p0, p.r0, 0.f, t, n, u);
            intersectSphere(o, d, p.p1, p.r1, 1.f, t, n, u);
        } else {
            float3 axis = normalize(p.p1 - p.p0);
            if ((p.caps & 1u) != 0u)
                intersectDisc(o, d, p.p0, -axis, p.r0, 0.f, t, n, u);
            if ((p.caps & 2u) != 0u)
                intersectDisc(o, d, p.p1, axis, p.r1, 1.f, t, n, u);
        }
    }
    if (t >= tFar)
        return false;
    h.position = o + t*d;
    h.normal   = n;
    h.u        = u;
    h.front    = dot(n, d) < 0.f;
    float4 clip = mul(mvp, float4(h.position, 1.f));
    if (clip.w <= 0.f)
        return false;
    h.depth = clip.z / clip.w;
    return h.depth >= 0.f && h.depth <= 1.f;
}

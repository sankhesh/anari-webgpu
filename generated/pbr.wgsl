// Generated from shaders/pbr.slang with its default specializations
// by SlangKit (Slang 2026.13.1). Do not edit; regenerate with the
// anari_webgpu_update_wgsl target.

struct _MatrixStorage_float4x4_ColMajorstd140_0
{
    @align(16) data_0 : array<vec4<f32>, i32(4)>,
};

struct ImageParams_std140_0
{
    @align(16) inTransform_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) inOffset_0 : vec4<f32>,
    @align(16) outTransform_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) outOffset_0 : vec4<f32>,
    @align(16) enabled_0 : u32,
    @align(4) width_0 : u32,
    @align(8) height_0 : u32,
    @align(4) linearFilter_0 : u32,
    @align(16) wrap1_0 : u32,
    @align(4) wrap2_0 : u32,
    @align(8) depth_0 : u32,
    @align(4) wrap3_0 : u32,
};

struct PBRUniforms_std140_0
{
    @align(16) mvp_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) modelView_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) normalMatrix_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) projection_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) baseColor_0 : vec4<f32>,
    @align(16) emissive_0 : vec4<f32>,
    @align(16) metallicRoughness_0 : vec4<f32>,
    @align(16) ambientRadiance_0 : f32,
    @align(4) numLights_0 : u32,
    @align(8) parallel_0 : u32,
    @align(4) _pad0_0 : u32,
    @align(16) width_1 : u32,
    @align(4) height_1 : u32,
    @align(8) numTriangles_0 : u32,
    @align(4) hasNormals_0 : u32,
    @align(16) hasColors_0 : u32,
    @align(4) alphaMode_0 : u32,
    @align(8) alphaCutoff_0 : f32,
    @align(4) quads_0 : u32,
    @align(16) image_0 : ImageParams_std140_0,
};

@binding(2) @group(0) var<uniform> params_0 : PBRUniforms_std140_0;
@binding(6) @group(0) var<storage, read> indices_0 : array<u32>;

@binding(3) @group(0) var<storage, read> positions_0 : array<f32>;

@binding(4) @group(0) var<storage, read> normals_0 : array<f32>;

@binding(5) @group(0) var<storage, read> colors_0 : array<f32>;

@binding(1) @group(0) var<storage, read_write> depthBufI_0 : array<atomic<u32>>;

@binding(0) @group(0) var<storage, read_write> colorBuf_0 : array<vec4<f32>>;

@binding(7) @group(0) var<storage, read> texels_0 : array<vec4<f32>>;

struct SceneLight_std140_0
{
    @align(16) position_0 : vec3<f32>,
    @align(4) type_0 : u32,
    @align(16) direction_0 : vec3<f32>,
    @align(4) coneAngle_0 : f32,
    @align(16) emission_0 : vec3<f32>,
    @align(4) coneSoftAngle_0 : f32,
};

struct _Array_std140_SceneLight32_0
{
    @align(16) data_1 : array<SceneLight_std140_0, i32(32)>,
};

struct SceneLights_std140_0
{
    @align(16) lights_0 : _Array_std140_SceneLight32_0,
};

@binding(8) @group(0) var<uniform> sceneLights_0 : SceneLights_std140_0;
struct FragmentContext_0
{
     positionVC_0 : vec4<f32>,
     normalVC_0 : vec3<f32>,
     tangentVC_0 : vec3<f32>,
     uv_0 : vec2<f32>,
     ambientColor_0 : vec3<f32>,
     diffuseColor_0 : vec3<f32>,
     specularColor_0 : vec3<f32>,
     specularPower_0 : f32,
     opacity_0 : f32,
     color_0 : vec4<f32>,
     depth_1 : f32,
     ids_0 : vec4<u32>,
     fragCoord_0 : vec4<f32>,
     primitiveId_0 : u32,
     cellId_0 : u32,
     frontFacing_0 : bool,
};

fn IShaderHooks_outputx24defaultImpl_0( f_0 : ptr<function, FragmentContext_0>)
{
    return;
}

fn IShaderHooks_outputx24defaultImpl_1( f_1 : ptr<function, FragmentContext_0>)
{
    return;
}

fn IShaderHooks_litx24defaultImpl_0( f_2 : ptr<function, FragmentContext_0>)
{
    return;
}

fn IShaderHooks_normalx24defaultImpl_0( f_3 : ptr<function, FragmentContext_0>)
{
    return;
}

fn IShaderHooks_colorx24defaultImpl_0( f_4 : ptr<function, FragmentContext_0>)
{
    return;
}

fn IShaderHooks_clipx24defaultImpl_0( f_5 : ptr<function, FragmentContext_0>) -> bool
{
    return true;
}

struct VertexContext_0
{
     positionMC_0 : vec4<f32>,
     normalMC_0 : vec3<f32>,
     tangentMC_0 : vec3<f32>,
     uv_1 : vec2<f32>,
     color_1 : vec4<f32>,
     positionClip_0 : vec4<f32>,
     pointId_0 : u32,
     cellId_1 : u32,
     primitiveId_1 : u32,
     modelToClip_0 : mat4x4<f32>,
     normalModelToView_0 : mat3x3<f32>,
};

fn IShaderHooks_positionx24defaultImpl_0( v_0 : ptr<function, VertexContext_0>)
{
    return;
}

fn IShaderHooks_vertexx24defaultImpl_0( v_1 : ptr<function, VertexContext_0>)
{
    return;
}

struct VertexSample_0
{
     position_1 : vec3<f32>,
     normal_0 : vec3<f32>,
     tangent_0 : vec3<f32>,
     uv_2 : vec2<f32>,
     color_2 : vec4<f32>,
     pointId_1 : u32,
     cellId_2 : u32,
     primitiveId_2 : u32,
     modelToClip_1 : mat4x4<f32>,
};

struct ScreenTriangle_0
{
     s0_0 : vec3<f32>,
     s1_0 : vec3<f32>,
     s2_0 : vec3<f32>,
     ndc0_0 : vec3<f32>,
     ndc1_0 : vec3<f32>,
     ndc2_0 : vec3<f32>,
     area_0 : f32,
     minX_0 : f32,
     maxX_0 : f32,
     minY_0 : f32,
     maxY_0 : f32,
};

struct PBRTriangle_0
{
     v0_0 : VertexSample_0,
     v1_0 : VertexSample_0,
     v2_0 : VertexSample_0,
     t_0 : ScreenTriangle_0,
     opposite_0 : vec4<f32>,
     id_0 : u32,
};

struct PBRSource_0
{
     r_0 : PBRTriangle_0,
     w_0 : vec3<f32>,
};

struct CameraSample_0
{
     shadingToClip_0 : mat4x4<f32>,
     parallel_1 : bool,
};

struct HostMaterial_0
{
     baseColor_1 : vec3<f32>,
     opacity_1 : f32,
     metallic_0 : f32,
     roughness_0 : f32,
     emissive_1 : vec3<f32>,
     ambientColor_1 : vec3<f32>,
     specularColor_1 : vec3<f32>,
     specularPower_1 : f32,
};

struct SurfaceSample_0
{
     position_2 : vec3<f32>,
     normal_1 : vec3<f32>,
     tangent_1 : vec3<f32>,
     viewDir_0 : vec3<f32>,
     uv_3 : vec2<f32>,
     scalar_0 : f32,
     fragCoord_1 : vec4<f32>,
     primitiveId_3 : u32,
     cellId_3 : u32,
     frontFacing_1 : bool,
     userData_0 : vec4<u32>,
     camera_0 : CameraSample_0,
     host_0 : HostMaterial_0,
};

fn ISurfaceSource_depthx24defaultImpl_0( this_0 : PBRSource_0,  f_6 : FragmentContext_0,  s_0 : SurfaceSample_0) -> f32
{
    return f_6.depth_1;
}

fn rsqrt_0( x_0 : f32) -> f32
{
    return 1.0f / sqrt(x_0);
}

fn ISurfaceSource_geometryx24defaultImpl_0( this_1 : PBRSource_0,  f_7 : ptr<function, FragmentContext_0>)
{
    return;
}

fn GeometricNormal_normal_0( s_1 : SurfaceSample_0) -> vec3<f32>
{
    return s_1.normal_1;
}

struct MaterialSample_0
{
     baseColor_2 : vec3<f32>,
     opacity_2 : f32,
     metallic_1 : f32,
     roughness_1 : f32,
     emissive_2 : vec3<f32>,
     ambientColor_2 : vec3<f32>,
     specularColor_2 : vec3<f32>,
     specularPower_2 : f32,
};

fn MaterialSample_x24init_0( baseColor_3 : vec3<f32>,  opacity_3 : f32,  metallic_2 : f32,  roughness_2 : f32,  emissive_3 : vec3<f32>,  ambientColor_3 : vec3<f32>,  specularColor_3 : vec3<f32>,  specularPower_3 : f32) -> MaterialSample_0
{
    var _S1 : MaterialSample_0;
    _S1.baseColor_2 = baseColor_3;
    _S1.opacity_2 = opacity_3;
    _S1.metallic_1 = metallic_2;
    _S1.roughness_1 = roughness_2;
    _S1.emissive_2 = emissive_3;
    _S1.ambientColor_2 = ambientColor_3;
    _S1.specularColor_2 = specularColor_3;
    _S1.specularPower_2 = specularPower_3;
    return _S1;
}

fn HostDrivenMaterial_evaluate_0( s_2 : SurfaceSample_0) -> MaterialSample_0
{
    var _S2 : vec3<f32> = vec3<f32>(0.0f);
    var m_0 : MaterialSample_0 = MaterialSample_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S2, _S2, _S2, 1.0f);
    m_0.baseColor_2 = s_2.host_0.baseColor_1;
    m_0.opacity_2 = s_2.host_0.opacity_1;
    m_0.metallic_1 = s_2.host_0.metallic_0;
    m_0.roughness_1 = s_2.host_0.roughness_0;
    m_0.emissive_2 = s_2.host_0.emissive_1;
    m_0.ambientColor_2 = s_2.host_0.ambientColor_1;
    m_0.specularColor_2 = s_2.host_0.specularColor_1;
    m_0.specularPower_2 = s_2.host_0.specularPower_1;
    return m_0;
}

fn PBRSource_lightCount_0( this_2 : PBRSource_0,  s_3 : SurfaceSample_0) -> u32
{
    return params_0.numLights_0;
}

fn PBRSource_ambientRadiance_0( this_3 : PBRSource_0,  s_4 : SurfaceSample_0) -> vec3<f32>
{
    return vec3<f32>(params_0.ambientRadiance_0);
}

fn CookTorranceLighting_ambient_0( m_1 : MaterialSample_0,  s_5 : SurfaceSample_0,  ambientRadiance_1 : vec3<f32>) -> vec3<f32>
{
    return ambientRadiance_1 * m_1.baseColor_2;
}

fn LinearCookTorranceLighting_ambient_0( m_2 : MaterialSample_0,  s_6 : SurfaceSample_0,  ambientRadiance_2 : vec3<f32>) -> vec3<f32>
{
    return CookTorranceLighting_ambient_0(m_2, s_6, ambientRadiance_2);
}

struct LightSample_0
{
     direction_1 : vec3<f32>,
     irradiance_0 : vec3<f32>,
};

fn LightSample_x24init_0( direction_2 : vec3<f32>,  irradiance_1 : vec3<f32>) -> LightSample_0
{
    var _S3 : LightSample_0;
    _S3.direction_1 = direction_2;
    _S3.irradiance_0 = irradiance_1;
    return _S3;
}

fn lightIrradiance_0( l_0 : ptr<function, SceneLight_std140_0>,  position_3 : vec3<f32>,  L_0 : ptr<function, vec3<f32>>) -> vec3<f32>
{
    var _S4 : u32 = (*l_0).type_0;
    if(((*l_0).type_0) == u32(0))
    {
        (*L_0) = (vec3<f32>(0) - (*l_0).direction_0);
        return (*l_0).emission_0;
    }
    var toLight_0 : vec3<f32> = (*l_0).position_0 - position_3;
    var _S5 : f32 = max(dot(toLight_0, toLight_0), 9.99999993922529029e-09f);
    (*L_0) = toLight_0 * vec3<f32>(rsqrt_0(_S5));
    var weight_0 : f32;
    if(_S4 == u32(2))
    {
        var theta_0 : f32 = acos(clamp(dot((vec3<f32>(0) - (*L_0)), (*l_0).direction_0), -1.0f, 1.0f));
        var _S6 : f32 = (*l_0).coneAngle_0;
        var _S7 : f32 = (*l_0).coneSoftAngle_0;
        if(((*l_0).coneAngle_0) > ((*l_0).coneSoftAngle_0))
        {
            weight_0 = 1.0f - smoothstep(_S7, _S6, theta_0);
        }
        else
        {
            if(theta_0 <= _S6)
            {
                weight_0 = 1.0f;
            }
            else
            {
                weight_0 = 0.0f;
            }
        }
    }
    else
    {
        weight_0 = 1.0f;
    }
    return (*l_0).emission_0 * vec3<f32>((weight_0 / _S5));
}

fn PBRSource_light_0( this_4 : PBRSource_0,  i_0 : u32,  s_7 : SurfaceSample_0) -> LightSample_0
{
    var light_0 : LightSample_0 = LightSample_x24init_0(vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(3.14159274101257324f));
    var _S8 : SceneLight_std140_0 = sceneLights_0.lights_0.data_1[i_0];
    var _S9 : vec3<f32> = light_0.direction_1;
    var _S10 : vec3<f32> = lightIrradiance_0(&(_S8), s_7.position_2, &(_S9));
    light_0.direction_1 = _S9;
    light_0.irradiance_0 = _S10;
    return light_0;
}

fn CookTorranceLighting_D_GGX_0( NdotH_0 : f32,  alpha_0 : f32) -> f32
{
    var a2_0 : f32 = alpha_0 * alpha_0;
    var d_0 : f32 = NdotH_0 * NdotH_0 * (a2_0 - 1.0f) + 1.0f;
    return a2_0 / (3.14159274101257324f * d_0 * d_0 + 0.00009999999747379f);
}

fn CookTorranceLighting_G_SchlickGGX_0( NdotX_0 : f32,  roughness_3 : f32) -> f32
{
    var r_1 : f32 = roughness_3 + 1.0f;
    var k_0 : f32 = r_1 * r_1 / 8.0f;
    return NdotX_0 / (NdotX_0 * (1.0f - k_0) + k_0 + 0.00009999999747379f);
}

fn CookTorranceLighting_F_Schlick_0( cosTheta_0 : f32,  F0_0 : vec3<f32>) -> vec3<f32>
{
    var t_1 : f32 = clamp(1.0f - cosTheta_0, 0.0f, 1.0f);
    return F0_0 + (vec3<f32>(1.0f) - F0_0) * vec3<f32>((t_1 * t_1 * t_1 * t_1 * t_1));
}

fn CookTorranceLighting_direct_0( m_3 : MaterialSample_0,  s_8 : SurfaceSample_0,  light_1 : LightSample_0) -> vec3<f32>
{
    var H_0 : vec3<f32> = normalize(s_8.viewDir_0 + light_1.direction_1);
    var _S11 : f32 = max(dot(s_8.normal_1, light_1.direction_1), 0.0f);
    var _S12 : f32 = max(dot(s_8.normal_1, s_8.viewDir_0), 0.00009999999747379f);
    var _S13 : f32 = m_3.roughness_1;
    var F_0 : vec3<f32> = CookTorranceLighting_F_Schlick_0(max(dot(H_0, s_8.viewDir_0), 0.0f), mix(vec3<f32>(0.03999999910593033f), m_3.baseColor_2, vec3<f32>(m_3.metallic_1)));
    return ((vec3<f32>(1.0f) - F_0) * vec3<f32>((1.0f - m_3.metallic_1)) * m_3.baseColor_2 / vec3<f32>(3.14159274101257324f) + vec3<f32>((CookTorranceLighting_D_GGX_0(max(dot(s_8.normal_1, H_0), 0.0f), _S13 * _S13) * (CookTorranceLighting_G_SchlickGGX_0(_S12, m_3.roughness_1) * CookTorranceLighting_G_SchlickGGX_0(_S11, m_3.roughness_1)))) * F_0 / vec3<f32>((4.0f * _S12 * _S11 + 0.00009999999747379f))) * light_1.irradiance_0 * vec3<f32>(_S11);
}

fn LinearCookTorranceLighting_direct_0( m_4 : MaterialSample_0,  s_9 : SurfaceSample_0,  light_2 : LightSample_0) -> vec3<f32>
{
    return CookTorranceLighting_direct_0(m_4, s_9, light_2);
}

fn LinearCookTorranceLighting_resolve_0( radiance_0 : vec3<f32>,  m_5 : MaterialSample_0) -> vec3<f32>
{
    return radiance_0;
}

fn PBRSource_opacity_0( this_5 : PBRSource_0,  m_6 : MaterialSample_0,  color_3 : ptr<function, vec4<f32>>) -> bool
{
    if((params_0.alphaMode_0) == u32(2))
    {
        if((m_6.opacity_2) < (params_0.alphaCutoff_0))
        {
            return false;
        }
        (*color_3)[i32(3)] = 1.0f;
    }
    else
    {
        if((params_0.alphaMode_0) != u32(1))
        {
            (*color_3)[i32(3)] = 1.0f;
        }
    }
    return true;
}

fn StandardOutput_finish_0( color_4 : vec4<f32>,  m_7 : MaterialSample_0,  s_10 : SurfaceSample_0) -> vec4<f32>
{
    return color_4;
}

fn surfaceShade_0( source_0 : PBRSource_0,  f_8 : ptr<function, FragmentContext_0>,  s_11 : SurfaceSample_0) -> bool
{
    var _S14 : SurfaceSample_0 = s_11;
    _S14.normal_1 = GeometricNormal_normal_0(s_11);
    var _S15 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S14);
    var lights_1 : u32 = PBRSource_lightCount_0(source_0, _S14);
    if(lights_1 == u32(0))
    {
        (*f_8).color_0 = vec4<f32>(_S15.ambientColor_2 + _S15.baseColor_2, _S15.opacity_2);
    }
    else
    {
        var _S16 : vec3<f32> = LinearCookTorranceLighting_ambient_0(_S15, _S14, PBRSource_ambientRadiance_0(source_0, _S14));
        var i_1 : u32 = u32(0);
        var radiance_1 : vec3<f32> = _S16;
        for(;;)
        {
            if(i_1 < lights_1)
            {
            }
            else
            {
                break;
            }
            var radiance_2 : vec3<f32> = radiance_1 + LinearCookTorranceLighting_direct_0(_S15, _S14, PBRSource_light_0(source_0, i_1, _S14));
            i_1 = i_1 + u32(1);
            radiance_1 = radiance_2;
        }
        (*f_8).color_0 = vec4<f32>(LinearCookTorranceLighting_resolve_0(radiance_1, _S15) + _S15.emissive_2, _S15.opacity_2);
    }
    var _S17 : vec4<f32> = (*f_8).color_0;
    var opaque_0 : bool = PBRSource_opacity_0(source_0, _S15, &(_S17));
    (*f_8).color_0 = _S17;
    IShaderHooks_litx24defaultImpl_0(&((*f_8)));
    (*f_8).color_0 = StandardOutput_finish_0((*f_8).color_0, _S15, _S14);
    IShaderHooks_outputx24defaultImpl_1(&((*f_8)));
    return opaque_0;
}

fn outputDepth_0( f_9 : FragmentContext_0) -> f32
{
    var _S18 : FragmentContext_0 = f_9;
    IShaderHooks_outputx24defaultImpl_0(&(_S18));
    return _S18.depth_1;
}

fn wrapIndex_0( i_2 : i32,  size_0 : i32,  mode_0 : u32) -> i32
{
    if(mode_0 == u32(1))
    {
        var _S19 : i32 = i_2 % size_0;
        var _S20 : i32 = (_S19 + size_0) % size_0;
        return _S20;
    }
    if(mode_0 == u32(2))
    {
        var _S21 : i32;
        if(i_2 < i32(0))
        {
            _S21 = i32(1);
        }
        else
        {
            _S21 = i32(0);
        }
        var _S22 : i32 = i32(2) * size_0;
        var x_1 : i32 = abs(i_2 + _S21) % _S22;
        if(x_1 >= size_0)
        {
            _S21 = _S22 - x_1 - i32(1);
        }
        else
        {
            _S21 = x_1;
        }
        return _S21;
    }
    return clamp(i_2, i32(0), size_0 - i32(1));
}

fn PBRTexels_texel_0( i_3 : u32) -> vec4<f32>
{
    return texels_0[i_3];
}

fn imageSlice_0( _S23 : i32,  _S24 : f32,  _S25 : f32) -> vec4<f32>
{
    var w_1 : i32 = i32(params_0.image_0.width_0);
    var h_0 : i32 = i32(params_0.image_0.height_0);
    var x0_0 : i32 = i32(floor(_S24));
    var y0_0 : i32 = i32(floor(_S25));
    var fx_0 : f32 = _S24 - f32(x0_0);
    var fy_0 : f32 = _S25 - f32(y0_0);
    var _S26 : u32 = params_0.image_0.wrap1_0;
    var xl_0 : i32 = wrapIndex_0(x0_0, w_1, params_0.image_0.wrap1_0);
    var xu_0 : i32 = wrapIndex_0(x0_0 + i32(1), w_1, _S26);
    var _S27 : u32 = params_0.image_0.wrap2_0;
    var yl_0 : i32 = wrapIndex_0(y0_0, h_0, params_0.image_0.wrap2_0);
    var yu_0 : i32 = wrapIndex_0(y0_0 + i32(1), h_0, _S27);
    var base_0 : i32 = _S23 * h_0;
    var _S28 : i32 = (base_0 + yl_0) * w_1;
    var _S29 : vec4<f32> = PBRTexels_texel_0(u32(_S28 + xl_0));
    var _S30 : i32 = (base_0 + yu_0) * w_1;
    var _S31 : vec4<f32> = PBRTexels_texel_0(u32(_S30 + xl_0));
    var _S32 : vec4<f32> = PBRTexels_texel_0(u32(_S28 + xu_0));
    var _S33 : vec4<f32> = PBRTexels_texel_0(u32(_S30 + xu_0));
    if((params_0.image_0.linearFilter_0) != u32(0))
    {
        var _S34 : vec4<f32> = vec4<f32>(fy_0);
        return mix(mix(_S29, _S31, _S34), mix(_S32, _S33, _S34), vec4<f32>(fx_0));
    }
    var _S35 : vec4<f32>;
    if(fx_0 < 0.5f)
    {
        if(fy_0 < 0.5f)
        {
            _S35 = _S29;
        }
        else
        {
            _S35 = _S31;
        }
    }
    else
    {
        if(fy_0 < 0.5f)
        {
            _S35 = _S32;
        }
        else
        {
            _S35 = _S33;
        }
    }
    return _S35;
}

fn sampleImage_0( _S36 : vec4<f32>) -> vec4<f32>
{
    var a_0 : vec4<f32> = (((_S36) * (mat4x4<f32>(params_0.image_0.inTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.inOffset_0;
    var x_2 : f32;
    if((params_0.image_0.wrap1_0) == u32(1))
    {
        var _S37 : f32 = a_0.x;
        x_2 = _S37 - floor(_S37);
    }
    else
    {
        x_2 = a_0.x;
    }
    var y_0 : f32;
    if((params_0.image_0.wrap2_0) == u32(1))
    {
        var _S38 : f32 = a_0.y;
        y_0 = _S38 - floor(_S38);
    }
    else
    {
        y_0 = a_0.y;
    }
    var _S39 : u32 = params_0.image_0.wrap3_0;
    var z_0 : f32;
    if((params_0.image_0.wrap3_0) == u32(1))
    {
        var _S40 : f32 = a_0.z;
        z_0 = _S40 - floor(_S40);
    }
    else
    {
        z_0 = a_0.z;
    }
    var _S41 : f32 = f32(params_0.image_0.width_0);
    var lx_0 : f32 = (x_2 - 0.5f / _S41) * _S41;
    var _S42 : f32 = f32(params_0.image_0.height_0);
    var ly_0 : f32 = (y_0 - 0.5f / _S42) * _S42;
    var _S43 : f32 = f32(params_0.image_0.depth_0);
    var lz_0 : f32 = (z_0 - 0.5f / _S43) * _S43;
    var d_1 : i32 = i32(params_0.image_0.depth_0);
    var z0_0 : i32 = i32(floor(lz_0));
    var fz_0 : f32 = lz_0 - f32(z0_0);
    var _S44 : i32 = wrapIndex_0(z0_0, d_1, _S39);
    var _S45 : vec4<f32> = imageSlice_0(_S44, lx_0, ly_0);
    var v_2 : vec4<f32>;
    if(d_1 == i32(1))
    {
        v_2 = _S45;
    }
    else
    {
        var _S46 : i32 = wrapIndex_0(z0_0 + i32(1), d_1, _S39);
        var _S47 : vec4<f32> = imageSlice_0(_S46, lx_0, ly_0);
        if((params_0.image_0.linearFilter_0) != u32(0))
        {
            v_2 = mix(_S45, _S47, vec4<f32>(fz_0));
        }
        else
        {
            if(fz_0 < 0.5f)
            {
                v_2 = _S45;
            }
            else
            {
                v_2 = _S47;
            }
        }
    }
    return (((v_2) * (mat4x4<f32>(params_0.image_0.outTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.outOffset_0;
}

fn PBRSource_colors_0( this_6 : PBRSource_0,  f_10 : ptr<function, FragmentContext_0>)
{
    var baseRGB_0 : vec3<f32> = params_0.baseColor_0.xyz;
    var baseRGB_1 : vec3<f32>;
    if((params_0.hasColors_0) != u32(0))
    {
        var _S48 : f32 = this_6.w_0.y;
        var _S49 : f32 = this_6.w_0.z;
        var vc_0 : vec4<f32> = this_6.r_0.v0_0.color_2 * vec4<f32>(this_6.w_0.x) + this_6.r_0.v1_0.color_2 * vec4<f32>(_S48) + this_6.r_0.v2_0.color_2 * vec4<f32>(_S49);
        var vc_1 : vec4<f32>;
        if((params_0.quads_0) != u32(0))
        {
            vc_1 = vc_0 + vec4<f32>((_S48 * _S49)) * (this_6.r_0.v0_0.color_2 - this_6.r_0.v1_0.color_2 + this_6.r_0.opposite_0 - this_6.r_0.v2_0.color_2);
        }
        else
        {
            vc_1 = vc_0;
        }
        if((params_0.image_0.enabled_0) != u32(0))
        {
            var _S50 : vec4<f32> = sampleImage_0(vc_1);
            vc_1 = _S50;
        }
        baseRGB_1 = baseRGB_0 * vc_1.xyz;
    }
    else
    {
        baseRGB_1 = baseRGB_0;
    }
    (*f_10).diffuseColor_0 = baseRGB_1;
    (*f_10).opacity_0 = params_0.baseColor_0.w;
    return;
}

fn CameraSample_x24init_0( shadingToClip_1 : mat4x4<f32>,  parallel_2 : bool) -> CameraSample_0
{
    var _S51 : CameraSample_0;
    _S51.shadingToClip_0 = shadingToClip_1;
    _S51.parallel_1 = parallel_2;
    return _S51;
}

fn HostMaterial_x24init_0( baseColor_4 : vec3<f32>,  opacity_4 : f32,  metallic_3 : f32,  roughness_4 : f32,  emissive_4 : vec3<f32>,  ambientColor_4 : vec3<f32>,  specularColor_4 : vec3<f32>,  specularPower_4 : f32) -> HostMaterial_0
{
    var _S52 : HostMaterial_0;
    _S52.baseColor_1 = baseColor_4;
    _S52.opacity_1 = opacity_4;
    _S52.metallic_0 = metallic_3;
    _S52.roughness_0 = roughness_4;
    _S52.emissive_1 = emissive_4;
    _S52.ambientColor_1 = ambientColor_4;
    _S52.specularColor_1 = specularColor_4;
    _S52.specularPower_1 = specularPower_4;
    return _S52;
}

fn SurfaceSample_x24init_0( position_4 : vec3<f32>,  normal_2 : vec3<f32>,  tangent_2 : vec3<f32>,  viewDir_1 : vec3<f32>,  uv_4 : vec2<f32>,  scalar_1 : f32,  fragCoord_2 : vec4<f32>,  primitiveId_4 : u32,  cellId_4 : u32,  frontFacing_2 : bool,  userData_1 : vec4<u32>,  camera_1 : CameraSample_0,  host_1 : HostMaterial_0) -> SurfaceSample_0
{
    var _S53 : SurfaceSample_0;
    _S53.position_2 = position_4;
    _S53.normal_1 = normal_2;
    _S53.tangent_1 = tangent_2;
    _S53.viewDir_0 = viewDir_1;
    _S53.uv_3 = uv_4;
    _S53.scalar_0 = scalar_1;
    _S53.fragCoord_1 = fragCoord_2;
    _S53.primitiveId_3 = primitiveId_4;
    _S53.cellId_3 = cellId_4;
    _S53.frontFacing_1 = frontFacing_2;
    _S53.userData_0 = userData_1;
    _S53.camera_0 = camera_1;
    _S53.host_0 = host_1;
    return _S53;
}

fn surfaceSample_0( f_11 : FragmentContext_0) -> SurfaceSample_0
{
    var _S54 : vec3<f32> = vec3<f32>(0.0f);
    const _S55 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    var s_12 : SurfaceSample_0 = SurfaceSample_x24init_0(_S54, _S55, _S54, _S55, vec2<f32>(0.0f), 0.0f, vec4<f32>(0.0f), u32(0), u32(0), true, vec4<u32>(u32(0)), CameraSample_x24init_0(mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), false), HostMaterial_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S54, _S54, _S54, 1.0f));
    var _S56 : vec3<f32> = f_11.positionVC_0.xyz;
    s_12.position_2 = _S56;
    s_12.normal_1 = f_11.normalVC_0;
    s_12.tangent_1 = f_11.tangentVC_0;
    s_12.viewDir_0 = normalize((vec3<f32>(0) - _S56));
    s_12.uv_3 = f_11.uv_0;
    s_12.fragCoord_1 = f_11.fragCoord_0;
    s_12.primitiveId_3 = f_11.primitiveId_0;
    s_12.cellId_3 = f_11.cellId_0;
    s_12.frontFacing_1 = f_11.frontFacing_0;
    s_12.host_0.baseColor_1 = f_11.diffuseColor_0;
    s_12.host_0.ambientColor_1 = f_11.ambientColor_0;
    s_12.host_0.specularColor_1 = f_11.specularColor_0;
    s_12.host_0.specularPower_1 = f_11.specularPower_0;
    s_12.host_0.opacity_1 = f_11.opacity_0;
    return s_12;
}

fn PBRSource_sample_0( this_7 : PBRSource_0,  f_12 : FragmentContext_0) -> SurfaceSample_0
{
    var s_13 : SurfaceSample_0 = surfaceSample_0(f_12);
    s_13.position_2 = (((vec4<f32>(f_12.positionVC_0.xyz, 1.0f)) * (mat4x4<f32>(params_0.modelView_0.data_0[i32(0)][i32(0)], params_0.modelView_0.data_0[i32(1)][i32(0)], params_0.modelView_0.data_0[i32(2)][i32(0)], params_0.modelView_0.data_0[i32(3)][i32(0)], params_0.modelView_0.data_0[i32(0)][i32(1)], params_0.modelView_0.data_0[i32(1)][i32(1)], params_0.modelView_0.data_0[i32(2)][i32(1)], params_0.modelView_0.data_0[i32(3)][i32(1)], params_0.modelView_0.data_0[i32(0)][i32(2)], params_0.modelView_0.data_0[i32(1)][i32(2)], params_0.modelView_0.data_0[i32(2)][i32(2)], params_0.modelView_0.data_0[i32(3)][i32(2)], params_0.modelView_0.data_0[i32(0)][i32(3)], params_0.modelView_0.data_0[i32(1)][i32(3)], params_0.modelView_0.data_0[i32(2)][i32(3)], params_0.modelView_0.data_0[i32(3)][i32(3)])))).xyz;
    s_13.normal_1 = normalize((((vec4<f32>(f_12.normalVC_0, 0.0f)) * (mat4x4<f32>(params_0.normalMatrix_0.data_0[i32(0)][i32(0)], params_0.normalMatrix_0.data_0[i32(1)][i32(0)], params_0.normalMatrix_0.data_0[i32(2)][i32(0)], params_0.normalMatrix_0.data_0[i32(3)][i32(0)], params_0.normalMatrix_0.data_0[i32(0)][i32(1)], params_0.normalMatrix_0.data_0[i32(1)][i32(1)], params_0.normalMatrix_0.data_0[i32(2)][i32(1)], params_0.normalMatrix_0.data_0[i32(3)][i32(1)], params_0.normalMatrix_0.data_0[i32(0)][i32(2)], params_0.normalMatrix_0.data_0[i32(1)][i32(2)], params_0.normalMatrix_0.data_0[i32(2)][i32(2)], params_0.normalMatrix_0.data_0[i32(3)][i32(2)], params_0.normalMatrix_0.data_0[i32(0)][i32(3)], params_0.normalMatrix_0.data_0[i32(1)][i32(3)], params_0.normalMatrix_0.data_0[i32(2)][i32(3)], params_0.normalMatrix_0.data_0[i32(3)][i32(3)])))).xyz);
    var _S57 : vec3<f32>;
    if((params_0.parallel_0) != u32(0))
    {
        _S57 = vec3<f32>(0.0f, 0.0f, 1.0f);
    }
    else
    {
        _S57 = normalize((vec3<f32>(0) - s_13.position_2));
    }
    s_13.viewDir_0 = _S57;
    s_13.camera_0.shadingToClip_0 = mat4x4<f32>(params_0.projection_0.data_0[i32(0)][i32(0)], params_0.projection_0.data_0[i32(1)][i32(0)], params_0.projection_0.data_0[i32(2)][i32(0)], params_0.projection_0.data_0[i32(3)][i32(0)], params_0.projection_0.data_0[i32(0)][i32(1)], params_0.projection_0.data_0[i32(1)][i32(1)], params_0.projection_0.data_0[i32(2)][i32(1)], params_0.projection_0.data_0[i32(3)][i32(1)], params_0.projection_0.data_0[i32(0)][i32(2)], params_0.projection_0.data_0[i32(1)][i32(2)], params_0.projection_0.data_0[i32(2)][i32(2)], params_0.projection_0.data_0[i32(3)][i32(2)], params_0.projection_0.data_0[i32(0)][i32(3)], params_0.projection_0.data_0[i32(1)][i32(3)], params_0.projection_0.data_0[i32(2)][i32(3)], params_0.projection_0.data_0[i32(3)][i32(3)]);
    s_13.camera_0.parallel_1 = (params_0.parallel_0) != u32(0);
    s_13.host_0.metallic_0 = params_0.metallicRoughness_0.x;
    s_13.host_0.roughness_0 = params_0.metallicRoughness_0.y;
    s_13.host_0.emissive_1 = params_0.emissive_0.xyz * vec3<f32>(params_0.emissive_0.w);
    return s_13;
}

fn StandardOutput_keep_0( s_14 : SurfaceSample_0) -> bool
{
    return true;
}

fn StandardOutput_depth_0( depth_2 : f32,  s_15 : SurfaceSample_0) -> f32
{
    return depth_2;
}

fn surfaceCoverage_0( source_1 : PBRSource_0,  f_13 : ptr<function, FragmentContext_0>,  s_16 : ptr<function, SurfaceSample_0>) -> bool
{
    var _S58 : bool = IShaderHooks_clipx24defaultImpl_0(&((*f_13)));
    PBRSource_colors_0(source_1, &((*f_13)));
    IShaderHooks_colorx24defaultImpl_0(&((*f_13)));
    ISurfaceSource_geometryx24defaultImpl_0(source_1, &((*f_13)));
    IShaderHooks_normalx24defaultImpl_0(&((*f_13)));
    var _S59 : SurfaceSample_0 = PBRSource_sample_0(source_1, (*f_13));
    (*s_16) = _S59;
    var covered_0 : bool;
    if(!StandardOutput_keep_0(_S59))
    {
        covered_0 = false;
    }
    else
    {
        covered_0 = _S58;
    }
    (*f_13).depth_1 = StandardOutput_depth_0(ISurfaceSource_depthx24defaultImpl_0(source_1, (*f_13), (*s_16)), (*s_16));
    return covered_0;
}

fn projectVertex_0( c_0 : ptr<function, VertexContext_0>,  positionClip_1 : vec4<f32>) -> vec4<f32>
{
    (*c_0).positionClip_0 = positionClip_1;
    IShaderHooks_positionx24defaultImpl_0(&((*c_0)));
    return (*c_0).positionClip_0;
}

fn IdentityVertex_modify_0( v_3 : VertexSample_0) -> VertexSample_0
{
    return v_3;
}

fn VertexContext_x24init_0( positionMC_1 : vec4<f32>,  normalMC_1 : vec3<f32>,  tangentMC_1 : vec3<f32>,  uv_5 : vec2<f32>,  color_5 : vec4<f32>,  positionClip_2 : vec4<f32>,  pointId_2 : u32,  cellId_5 : u32,  primitiveId_5 : u32,  modelToClip_2 : mat4x4<f32>,  normalModelToView_1 : mat3x3<f32>) -> VertexContext_0
{
    var _S60 : VertexContext_0;
    _S60.positionMC_0 = positionMC_1;
    _S60.normalMC_0 = normalMC_1;
    _S60.tangentMC_0 = tangentMC_1;
    _S60.uv_1 = uv_5;
    _S60.color_1 = color_5;
    _S60.positionClip_0 = positionClip_2;
    _S60.pointId_0 = pointId_2;
    _S60.cellId_1 = cellId_5;
    _S60.primitiveId_1 = primitiveId_5;
    _S60.modelToClip_0 = modelToClip_2;
    _S60.normalModelToView_0 = normalModelToView_1;
    return _S60;
}

fn vertexContext_0( v_4 : VertexSample_0) -> VertexContext_0
{
    const _S61 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var c_1 : VertexContext_0 = VertexContext_x24init_0(_S61, vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(0.0f), vec2<f32>(0.0f), vec4<f32>(1.0f), _S61, u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), mat3x3<f32>(1.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    c_1.positionMC_0 = vec4<f32>(v_4.position_1, 1.0f);
    c_1.normalMC_0 = v_4.normal_0;
    c_1.tangentMC_0 = v_4.tangent_0;
    c_1.uv_1 = v_4.uv_2;
    c_1.color_1 = v_4.color_2;
    c_1.pointId_0 = v_4.pointId_1;
    c_1.cellId_1 = v_4.cellId_2;
    c_1.primitiveId_1 = v_4.primitiveId_2;
    c_1.modelToClip_0 = v_4.modelToClip_1;
    return c_1;
}

fn vertexSample_0( c_2 : VertexContext_0,  v_5 : VertexSample_0) -> VertexSample_0
{
    var _S62 : VertexSample_0 = v_5;
    _S62.position_1 = c_2.positionMC_0.xyz;
    _S62.normal_0 = c_2.normalMC_0;
    _S62.tangent_0 = c_2.tangentMC_0;
    _S62.uv_2 = c_2.uv_1;
    _S62.color_2 = c_2.color_1;
    return _S62;
}

fn shadeVertex_0( v_6 : VertexSample_0,  c_3 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S63 : VertexSample_0 = IdentityVertex_modify_0(v_6);
    (*c_3) = vertexContext_0(_S63);
    IShaderHooks_vertexx24defaultImpl_0(&((*c_3)));
    return vertexSample_0((*c_3), _S63);
}

fn VertexSample_x24init_0( position_5 : vec3<f32>,  normal_3 : vec3<f32>,  tangent_3 : vec3<f32>,  uv_6 : vec2<f32>,  color_6 : vec4<f32>,  pointId_3 : u32,  cellId_6 : u32,  primitiveId_6 : u32,  modelToClip_3 : mat4x4<f32>) -> VertexSample_0
{
    var _S64 : VertexSample_0;
    _S64.position_1 = position_5;
    _S64.normal_0 = normal_3;
    _S64.tangent_0 = tangent_3;
    _S64.uv_2 = uv_6;
    _S64.color_2 = color_6;
    _S64.pointId_1 = pointId_3;
    _S64.cellId_2 = cellId_6;
    _S64.primitiveId_2 = primitiveId_6;
    _S64.modelToClip_1 = modelToClip_3;
    return _S64;
}

fn ScreenTriangle_x24init_0( s0_1 : vec3<f32>,  s1_1 : vec3<f32>,  s2_1 : vec3<f32>,  ndc0_1 : vec3<f32>,  ndc1_1 : vec3<f32>,  ndc2_1 : vec3<f32>,  area_1 : f32,  minX_1 : f32,  maxX_1 : f32,  minY_1 : f32,  maxY_1 : f32) -> ScreenTriangle_0
{
    var _S65 : ScreenTriangle_0;
    _S65.s0_0 = s0_1;
    _S65.s1_0 = s1_1;
    _S65.s2_0 = s2_1;
    _S65.ndc0_0 = ndc0_1;
    _S65.ndc1_0 = ndc1_1;
    _S65.ndc2_0 = ndc2_1;
    _S65.area_0 = area_1;
    _S65.minX_0 = minX_1;
    _S65.maxX_0 = maxX_1;
    _S65.minY_0 = minY_1;
    _S65.maxY_0 = maxY_1;
    return _S65;
}

fn PBRTriangle_x24init_0( v0_1 : VertexSample_0,  v1_1 : VertexSample_0,  v2_1 : VertexSample_0,  t_2 : ScreenTriangle_0,  opposite_1 : vec4<f32>,  id_1 : u32) -> PBRTriangle_0
{
    var _S66 : PBRTriangle_0;
    _S66.v0_0 = v0_1;
    _S66.v1_0 = v1_1;
    _S66.v2_0 = v2_1;
    _S66.t_0 = t_2;
    _S66.opposite_0 = opposite_1;
    _S66.id_0 = id_1;
    return _S66;
}

fn pbr_primitiveOf_0( triIdx_0 : u32) -> u32
{
    var _S67 : u32;
    if((params_0.quads_0) != u32(0))
    {
        _S67 = (triIdx_0 >> (u32(1)));
    }
    else
    {
        _S67 = triIdx_0;
    }
    return _S67;
}

fn pbr_triangleIndices_0( triIdx_1 : u32) -> vec3<u32>
{
    var _S68 : u32 = triIdx_1 * u32(3);
    return vec3<u32>(indices_0[_S68], indices_0[_S68 + u32(1)], indices_0[_S68 + u32(2)]);
}

fn pbr_getPos_0( i_4 : u32) -> vec3<f32>
{
    var _S69 : u32 = i_4 * u32(3);
    return vec3<f32>(positions_0[_S69], positions_0[_S69 + u32(1)], positions_0[_S69 + u32(2)]);
}

fn pbr_getNorm_0( i_5 : u32) -> vec3<f32>
{
    var _S70 : u32 = i_5 * u32(3);
    return vec3<f32>(normals_0[_S70], normals_0[_S70 + u32(1)], normals_0[_S70 + u32(2)]);
}

fn pbr_getColor_0( i_6 : u32) -> vec4<f32>
{
    var _S71 : u32 = i_6 * u32(4);
    return vec4<f32>(colors_0[_S71], colors_0[_S71 + u32(1)], colors_0[_S71 + u32(2)], colors_0[_S71 + u32(3)]);
}

fn pbr_fetchVertex_0( triIdx_2 : u32,  idx_0 : u32,  c_4 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S72 : vec3<f32> = vec3<f32>(0.0f);
    var v_7 : VertexSample_0 = VertexSample_x24init_0(_S72, vec3<f32>(0.0f, 0.0f, 1.0f), _S72, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    v_7.position_1 = pbr_getPos_0(idx_0);
    if((params_0.hasNormals_0) != u32(0))
    {
        v_7.normal_0 = pbr_getNorm_0(idx_0);
    }
    if((params_0.hasColors_0) != u32(0))
    {
        var _S73 : u32;
        if((params_0.hasColors_0) == u32(2))
        {
            _S73 = triIdx_2;
        }
        else
        {
            _S73 = idx_0;
        }
        v_7.color_2 = pbr_getColor_0(_S73);
    }
    v_7.pointId_1 = idx_0;
    var _S74 : u32 = pbr_primitiveOf_0(triIdx_2);
    v_7.cellId_2 = _S74;
    v_7.primitiveId_2 = _S74;
    v_7.modelToClip_1 = mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]);
    var _S75 : VertexSample_0 = shadeVertex_0(v_7, &((*c_4)));
    return _S75;
}

fn edgeFunction_0( a_1 : vec2<f32>,  b_0 : vec2<f32>,  c_5 : vec2<f32>) -> f32
{
    var _S76 : f32 = a_1.x;
    var _S77 : f32 = b_0.x;
    var swap_0 : bool;
    if(_S76 > _S77)
    {
        swap_0 = true;
    }
    else
    {
        if(_S76 == _S77)
        {
            swap_0 = (a_1.y) > (b_0.y);
        }
        else
        {
            swap_0 = false;
        }
    }
    var p_0 : vec2<f32>;
    if(swap_0)
    {
        p_0 = b_0;
    }
    else
    {
        p_0 = a_1;
    }
    var q_0 : vec2<f32>;
    if(swap_0)
    {
        q_0 = a_1;
    }
    else
    {
        q_0 = b_0;
    }
    var _S78 : f32 = p_0.x;
    var _S79 : f32 = p_0.y;
    var e_0 : f32 = (c_5.x - _S78) * (q_0.y - _S79) - (c_5.y - _S79) * (q_0.x - _S78);
    var _S80 : f32;
    if(swap_0)
    {
        _S80 = - e_0;
    }
    else
    {
        _S80 = e_0;
    }
    return _S80;
}

fn setupScreenTriangleClip_0( c0_0 : vec4<f32>,  c1_0 : vec4<f32>,  c2_0 : vec4<f32>,  width_2 : u32,  height_2 : u32,  t_3 : ptr<function, ScreenTriangle_0>) -> bool
{
    var _S81 : vec3<f32> = vec3<f32>(0.0f);
    (*t_3) = ScreenTriangle_x24init_0(_S81, _S81, _S81, _S81, _S81, _S81, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    var _S82 : f32 = c0_0.w;
    var _S83 : bool;
    if(_S82 <= 0.0f)
    {
        _S83 = true;
    }
    else
    {
        _S83 = (c1_0.w) <= 0.0f;
    }
    if(_S83)
    {
        _S83 = true;
    }
    else
    {
        _S83 = (c2_0.w) <= 0.0f;
    }
    if(_S83)
    {
        return false;
    }
    var _S84 : vec3<f32> = c0_0.xyz / vec3<f32>(_S82);
    (*t_3).ndc0_0 = _S84;
    var _S85 : vec3<f32> = c1_0.xyz / vec3<f32>(c1_0.w);
    (*t_3).ndc1_0 = _S85;
    var _S86 : vec3<f32> = c2_0.xyz / vec3<f32>(c2_0.w);
    (*t_3).ndc2_0 = _S86;
    var W_0 : f32 = f32(width_2);
    var H_1 : f32 = f32(height_2);
    var _S87 : f32 = (_S84.x * 0.5f + 0.5f) * W_0;
    var _S88 : f32 = (1.0f - (_S84.y * 0.5f + 0.5f)) * H_1;
    (*t_3).s0_0 = vec3<f32>(_S87, _S88, _S84.z);
    var _S89 : f32 = (_S85.x * 0.5f + 0.5f) * W_0;
    var _S90 : f32 = (1.0f - (_S85.y * 0.5f + 0.5f)) * H_1;
    (*t_3).s1_0 = vec3<f32>(_S89, _S90, _S85.z);
    var _S91 : f32 = (_S86.x * 0.5f + 0.5f) * W_0;
    var _S92 : f32 = (1.0f - (_S86.y * 0.5f + 0.5f)) * H_1;
    (*t_3).s2_0 = vec3<f32>(_S91, _S92, _S86.z);
    (*t_3).minX_0 = max(0.0f, min(min(_S87, _S89), _S91));
    (*t_3).maxX_0 = min(W_0 - 1.0f, max(max(_S87, _S89), _S91));
    (*t_3).minY_0 = max(0.0f, min(min(_S88, _S90), _S92));
    (*t_3).maxY_0 = min(H_1 - 1.0f, max(max(_S88, _S90), _S92));
    var _S93 : f32 = edgeFunction_0(vec2<f32>(_S87, _S88), vec2<f32>(_S89, _S90), vec2<f32>(_S91, _S92));
    (*t_3).area_0 = _S93;
    return (abs(_S93)) >= 9.99999997475242708e-07f;
}

fn pbr_setupTriangle_0( triIdx_3 : u32,  r_2 : ptr<function, PBRTriangle_0>) -> bool
{
    var _S94 : vec3<f32> = vec3<f32>(0.0f);
    var _S95 : VertexSample_0 = VertexSample_x24init_0(_S94, vec3<f32>(0.0f, 0.0f, 1.0f), _S94, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    (*r_2) = PBRTriangle_x24init_0(_S95, _S95, _S95, ScreenTriangle_x24init_0(_S94, _S94, _S94, _S94, _S94, _S94, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f), vec4<f32>(0.0f), u32(0));
    (*r_2).id_0 = pbr_primitiveOf_0(triIdx_3);
    var i_7 : vec3<u32> = pbr_triangleIndices_0(triIdx_3);
    var c3_0 : VertexContext_0;
    var c0_1 : VertexContext_0;
    var _S96 : VertexSample_0 = pbr_fetchVertex_0(triIdx_3, i_7.x, &(c0_1));
    (*r_2).v0_0 = _S96;
    var c1_1 : VertexContext_0;
    var _S97 : VertexSample_0 = pbr_fetchVertex_0(triIdx_3, i_7.y, &(c1_1));
    (*r_2).v1_0 = _S97;
    var c2_1 : VertexContext_0;
    var _S98 : VertexSample_0 = pbr_fetchVertex_0(triIdx_3, i_7.z, &(c2_1));
    (*r_2).v2_0 = _S98;
    if((params_0.quads_0) != u32(0))
    {
        (*r_2).opposite_0 = pbr_fetchVertex_0(triIdx_3, indices_0[((triIdx_3 ^ (u32(1)))) * u32(3)], &(c3_0)).color_2;
    }
    var _S99 : vec4<f32> = projectVertex_0(&(c0_1), (((c0_1.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S100 : vec4<f32> = projectVertex_0(&(c1_1), (((c1_1.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S101 : vec4<f32> = projectVertex_0(&(c2_1), (((c2_1.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S102 : ScreenTriangle_0 = (*r_2).t_0;
    var _S103 : bool = setupScreenTriangleClip_0(_S99, _S100, _S101, params_0.width_1, params_0.height_1, &(_S102));
    (*r_2).t_0 = _S102;
    return _S103;
}

fn barycentric_0( t_4 : ScreenTriangle_0,  px_0 : i32,  py_0 : i32) -> vec3<f32>
{
    var p_1 : vec2<f32> = vec2<f32>(f32(px_0) + 0.5f, f32(py_0) + 0.5f);
    var _S104 : vec2<f32> = t_4.s1_0.xy;
    var _S105 : vec2<f32> = t_4.s2_0.xy;
    var _S106 : vec2<f32> = t_4.s0_0.xy;
    return vec3<f32>(edgeFunction_0(_S104, _S105, p_1) / t_4.area_0, edgeFunction_0(_S105, _S106, p_1) / t_4.area_0, edgeFunction_0(_S106, _S104, p_1) / t_4.area_0);
}

fn covered_1( w_2 : vec3<f32>) -> bool
{
    var _S107 : bool;
    if((w_2.x) >= 0.0f)
    {
        _S107 = (w_2.y) >= 0.0f;
    }
    else
    {
        _S107 = false;
    }
    if(_S107)
    {
        _S107 = (w_2.z) >= 0.0f;
    }
    else
    {
        _S107 = false;
    }
    return _S107;
}

fn PBRSource_x24init_0( r_3 : PBRTriangle_0,  w_3 : vec3<f32>) -> PBRSource_0
{
    var _S108 : PBRSource_0;
    _S108.r_0 = r_3;
    _S108.w_0 = w_3;
    return _S108;
}

fn interpolateDepth_0( t_5 : ScreenTriangle_0,  w_4 : vec3<f32>) -> f32
{
    return w_4.x * t_5.s0_0.z + w_4.y * t_5.s1_0.z + w_4.z * t_5.s2_0.z;
}

fn FragmentContext_x24init_0( positionVC_1 : vec4<f32>,  normalVC_1 : vec3<f32>,  tangentVC_1 : vec3<f32>,  uv_7 : vec2<f32>,  ambientColor_5 : vec3<f32>,  diffuseColor_1 : vec3<f32>,  specularColor_5 : vec3<f32>,  specularPower_5 : f32,  opacity_5 : f32,  color_7 : vec4<f32>,  depth_3 : f32,  ids_1 : vec4<u32>,  fragCoord_3 : vec4<f32>,  primitiveId_7 : u32,  cellId_7 : u32,  frontFacing_3 : bool) -> FragmentContext_0
{
    var _S109 : FragmentContext_0;
    _S109.positionVC_0 = positionVC_1;
    _S109.normalVC_0 = normalVC_1;
    _S109.tangentVC_0 = tangentVC_1;
    _S109.uv_0 = uv_7;
    _S109.ambientColor_0 = ambientColor_5;
    _S109.diffuseColor_0 = diffuseColor_1;
    _S109.specularColor_0 = specularColor_5;
    _S109.specularPower_0 = specularPower_5;
    _S109.opacity_0 = opacity_5;
    _S109.color_0 = color_7;
    _S109.depth_1 = depth_3;
    _S109.ids_0 = ids_1;
    _S109.fragCoord_0 = fragCoord_3;
    _S109.primitiveId_0 = primitiveId_7;
    _S109.cellId_0 = cellId_7;
    _S109.frontFacing_0 = frontFacing_3;
    return _S109;
}

fn pbr_fragment_0( r_4 : PBRTriangle_0,  w_5 : vec3<f32>,  px_1 : i32,  py_1 : i32,  depth_4 : f32) -> FragmentContext_0
{
    const _S110 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S111 : vec3<f32> = vec3<f32>(0.0f);
    var f_14 : FragmentContext_0 = FragmentContext_x24init_0(_S110, vec3<f32>(0.0f, 0.0f, 1.0f), _S111, vec2<f32>(0.0f), _S111, vec3<f32>(1.0f), _S111, 1.0f, 1.0f, _S110, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), true);
    var _S112 : f32 = w_5.x;
    var _S113 : vec3<f32> = vec3<f32>(_S112);
    var _S114 : f32 = w_5.y;
    var _S115 : vec3<f32> = vec3<f32>(_S114);
    var _S116 : f32 = w_5.z;
    var _S117 : vec3<f32> = vec3<f32>(_S116);
    f_14.positionVC_0 = vec4<f32>(r_4.v0_0.position_1 * _S113 + r_4.v1_0.position_1 * _S115 + r_4.v2_0.position_1 * _S117, 1.0f);
    if((params_0.hasNormals_0) != u32(0))
    {
        f_14.normalVC_0 = normalize(r_4.v0_0.normal_0 * _S113 + r_4.v1_0.normal_0 * _S115 + r_4.v2_0.normal_0 * _S117);
    }
    else
    {
        f_14.normalVC_0 = normalize(cross(r_4.v1_0.position_1 - r_4.v0_0.position_1, r_4.v2_0.position_1 - r_4.v0_0.position_1));
    }
    f_14.uv_0 = r_4.v0_0.uv_2 * vec2<f32>(_S112) + r_4.v1_0.uv_2 * vec2<f32>(_S114) + r_4.v2_0.uv_2 * vec2<f32>(_S116);
    f_14.fragCoord_0 = vec4<f32>(f32(px_1) + 0.5f, f32(py_1) + 0.5f, depth_4, 1.0f);
    f_14.depth_1 = depth_4;
    f_14.primitiveId_0 = r_4.id_0;
    f_14.cellId_0 = r_4.id_0;
    f_14.frontFacing_0 = (r_4.t_0.area_0) < 0.0f;
    return f_14;
}

fn pbr_fragmentDepth_0( source_2 : PBRSource_0,  f_15 : ptr<function, FragmentContext_0>,  s_17 : ptr<function, SurfaceSample_0>,  depth_5 : ptr<function, f32>) -> bool
{
    (*depth_5) = (*f_15).depth_1;
    var _S118 : bool = surfaceCoverage_0(source_2, &((*f_15)), &((*s_17)));
    if(!_S118)
    {
        return false;
    }
    (*depth_5) = outputDepth_0((*f_15));
    return true;
}

fn depthToU32_0( d_2 : f32) -> u32
{
    return (bitcast<u32>((clamp(d_2, 0.0f, 1.0f))));
}

@compute
@workgroup_size(256, 1, 1)
fn pbr_depth_main(@builtin(global_invocation_id) gid_0 : vec3<u32>)
{
    var triIdx_4 : u32 = gid_0.x;
    if(triIdx_4 >= (params_0.numTriangles_0))
    {
        return;
    }
    var r_5 : PBRTriangle_0;
    var _S119 : bool = pbr_setupTriangle_0(triIdx_4, &(r_5));
    if(!_S119)
    {
        return;
    }
    var py_2 : i32 = i32(r_5.t_0.minY_0);
    for(;;)
    {
        if(py_2 <= i32(r_5.t_0.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_2 : i32 = i32(r_5.t_0.minX_0);
        for(;;)
        {
            if(px_2 <= i32(r_5.t_0.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_6 : vec3<f32> = barycentric_0(r_5.t_0, px_2, py_2);
            if(!covered_1(w_6))
            {
                px_2 = px_2 + i32(1);
                continue;
            }
            var source_3 : PBRSource_0 = PBRSource_x24init_0(r_5, w_6);
            var f_16 : FragmentContext_0 = pbr_fragment_0(r_5, w_6, px_2, py_2, interpolateDepth_0(r_5.t_0, w_6));
            var s_18 : SurfaceSample_0;
            var depth_6 : f32;
            var _S120 : bool = pbr_fragmentDepth_0(source_3, &(f_16), &(s_18), &(depth_6));
            if(!_S120)
            {
                px_2 = px_2 + i32(1);
                continue;
            }
            var _S121 : u32 = atomicMin(&(depthBufI_0[u32(py_2) * params_0.width_1 + u32(px_2)]), depthToU32_0(depth_6));
            px_2 = px_2 + i32(1);
        }
        py_2 = py_2 + i32(1);
    }
    return;
}

@compute
@workgroup_size(256, 1, 1)
fn pbr_main(@builtin(global_invocation_id) gid_1 : vec3<u32>)
{
    var triIdx_5 : u32 = gid_1.x;
    if(triIdx_5 >= (params_0.numTriangles_0))
    {
        return;
    }
    var r_6 : PBRTriangle_0;
    var _S122 : bool = pbr_setupTriangle_0(triIdx_5, &(r_6));
    if(!_S122)
    {
        return;
    }
    var py_3 : i32 = i32(r_6.t_0.minY_0);
    for(;;)
    {
        if(py_3 <= i32(r_6.t_0.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_3 : i32 = i32(r_6.t_0.minX_0);
        for(;;)
        {
            if(px_3 <= i32(r_6.t_0.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_7 : vec3<f32> = barycentric_0(r_6.t_0, px_3, py_3);
            if(!covered_1(w_7))
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var source_4 : PBRSource_0 = PBRSource_x24init_0(r_6, w_7);
            var f_17 : FragmentContext_0 = pbr_fragment_0(r_6, w_7, px_3, py_3, interpolateDepth_0(r_6.t_0, w_7));
            var s_19 : SurfaceSample_0;
            var depth_7 : f32;
            var _S123 : bool = pbr_fragmentDepth_0(source_4, &(f_17), &(s_19), &(depth_7));
            if(!_S123)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var pixIdx_0 : u32 = u32(py_3) * params_0.width_1 + u32(px_3);
            var _S124 : u32 = depthToU32_0(depth_7);
            var _S125 : u32 = atomicLoad(&(depthBufI_0[pixIdx_0]));
            if(_S124 > (_S125 + u32(256)))
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var _S126 : bool = surfaceShade_0(source_4, &(f_17), s_19);
            if(!_S126)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            colorBuf_0[pixIdx_0] = f_17.color_0;
            px_3 = px_3 + i32(1);
        }
        py_3 = py_3 + i32(1);
    }
    return;
}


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
    @align(16) clipToModel_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) baseColor_0 : vec4<f32>,
    @align(16) emissive_0 : vec4<f32>,
    @align(16) metallicRoughness_0 : vec4<f32>,
    @align(16) ambientRadiance_0 : f32,
    @align(4) numLights_0 : u32,
    @align(8) parallel_0 : u32,
    @align(4) shape_0 : u32,
    @align(16) width_1 : u32,
    @align(4) height_1 : u32,
    @align(8) numPrimitives_0 : u32,
    @align(4) hasNormals_0 : u32,
    @align(16) hasColors_0 : u32,
    @align(4) alphaMode_0 : u32,
    @align(8) alphaCutoff_0 : f32,
    @align(4) quads_0 : u32,
    @align(16) image_0 : ImageParams_std140_0,
};

@binding(2) @group(0) var<uniform> params_0 : PBRUniforms_std140_0;
@binding(3) @group(0) var<storage, read> positions_0 : array<f32>;

@binding(5) @group(0) var<storage, read> colors_0 : array<f32>;

@binding(6) @group(0) var<storage, read> indices_0 : array<u32>;

@binding(1) @group(0) var<storage, read_write> depthBufI_0 : array<atomic<u32>>;

@binding(0) @group(0) var<storage, read_write> colorBuf_0 : array<vec4<f32>>;

@binding(4) @group(0) var<storage, read> normals_0 : array<f32>;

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

struct PBRSource_0
{
     color_2 : vec4<f32>,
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
     position_1 : vec3<f32>,
     normal_0 : vec3<f32>,
     tangent_0 : vec3<f32>,
     viewDir_0 : vec3<f32>,
     uv_2 : vec2<f32>,
     scalar_0 : f32,
     fragCoord_1 : vec4<f32>,
     primitiveId_2 : u32,
     cellId_2 : u32,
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

fn projectVertex_0( c_0 : ptr<function, VertexContext_0>,  positionClip_1 : vec4<f32>) -> vec4<f32>
{
    (*c_0).positionClip_0 = positionClip_1;
    IShaderHooks_positionx24defaultImpl_0(&((*c_0)));
    return (*c_0).positionClip_0;
}

struct VertexSample_0
{
     position_2 : vec3<f32>,
     normal_1 : vec3<f32>,
     tangent_1 : vec3<f32>,
     uv_3 : vec2<f32>,
     color_3 : vec4<f32>,
     pointId_1 : u32,
     cellId_3 : u32,
     primitiveId_3 : u32,
     modelToClip_1 : mat4x4<f32>,
};

fn IdentityVertex_modify_0( v_2 : VertexSample_0) -> VertexSample_0
{
    return v_2;
}

fn VertexContext_x24init_0( positionMC_1 : vec4<f32>,  normalMC_1 : vec3<f32>,  tangentMC_1 : vec3<f32>,  uv_4 : vec2<f32>,  color_4 : vec4<f32>,  positionClip_2 : vec4<f32>,  pointId_2 : u32,  cellId_4 : u32,  primitiveId_4 : u32,  modelToClip_2 : mat4x4<f32>,  normalModelToView_1 : mat3x3<f32>) -> VertexContext_0
{
    var _S1 : VertexContext_0;
    _S1.positionMC_0 = positionMC_1;
    _S1.normalMC_0 = normalMC_1;
    _S1.tangentMC_0 = tangentMC_1;
    _S1.uv_1 = uv_4;
    _S1.color_1 = color_4;
    _S1.positionClip_0 = positionClip_2;
    _S1.pointId_0 = pointId_2;
    _S1.cellId_1 = cellId_4;
    _S1.primitiveId_1 = primitiveId_4;
    _S1.modelToClip_0 = modelToClip_2;
    _S1.normalModelToView_0 = normalModelToView_1;
    return _S1;
}

fn vertexContext_0( v_3 : VertexSample_0) -> VertexContext_0
{
    const _S2 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var c_1 : VertexContext_0 = VertexContext_x24init_0(_S2, vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(0.0f), vec2<f32>(0.0f), vec4<f32>(1.0f), _S2, u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), mat3x3<f32>(1.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    c_1.positionMC_0 = vec4<f32>(v_3.position_2, 1.0f);
    c_1.normalMC_0 = v_3.normal_1;
    c_1.tangentMC_0 = v_3.tangent_1;
    c_1.uv_1 = v_3.uv_3;
    c_1.color_1 = v_3.color_3;
    c_1.pointId_0 = v_3.pointId_1;
    c_1.cellId_1 = v_3.cellId_3;
    c_1.primitiveId_1 = v_3.primitiveId_3;
    c_1.modelToClip_0 = v_3.modelToClip_1;
    return c_1;
}

fn vertexSample_0( c_2 : VertexContext_0,  v_4 : VertexSample_0) -> VertexSample_0
{
    var _S3 : VertexSample_0 = v_4;
    _S3.position_2 = c_2.positionMC_0.xyz;
    _S3.normal_1 = c_2.normalMC_0;
    _S3.tangent_1 = c_2.tangentMC_0;
    _S3.uv_3 = c_2.uv_1;
    _S3.color_3 = c_2.color_1;
    return _S3;
}

fn shadeVertex_0( v_5 : VertexSample_0,  c_3 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S4 : VertexSample_0 = IdentityVertex_modify_0(v_5);
    (*c_3) = vertexContext_0(_S4);
    IShaderHooks_vertexx24defaultImpl_0(&((*c_3)));
    return vertexSample_0((*c_3), _S4);
}

fn GeometricNormal_normal_0( s_1 : SurfaceSample_0) -> vec3<f32>
{
    return s_1.normal_0;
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
    var _S5 : MaterialSample_0;
    _S5.baseColor_2 = baseColor_3;
    _S5.opacity_2 = opacity_3;
    _S5.metallic_1 = metallic_2;
    _S5.roughness_1 = roughness_2;
    _S5.emissive_2 = emissive_3;
    _S5.ambientColor_2 = ambientColor_3;
    _S5.specularColor_2 = specularColor_3;
    _S5.specularPower_2 = specularPower_3;
    return _S5;
}

fn HostDrivenMaterial_evaluate_0( s_2 : SurfaceSample_0) -> MaterialSample_0
{
    var _S6 : vec3<f32> = vec3<f32>(0.0f);
    var m_0 : MaterialSample_0 = MaterialSample_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S6, _S6, _S6, 1.0f);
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
    var _S7 : LightSample_0;
    _S7.direction_1 = direction_2;
    _S7.irradiance_0 = irradiance_1;
    return _S7;
}

fn lightIrradiance_0( l_0 : ptr<function, SceneLight_std140_0>,  position_3 : vec3<f32>,  L_0 : ptr<function, vec3<f32>>) -> vec3<f32>
{
    var _S8 : u32 = (*l_0).type_0;
    if(((*l_0).type_0) == u32(0))
    {
        (*L_0) = (vec3<f32>(0) - (*l_0).direction_0);
        return (*l_0).emission_0;
    }
    var toLight_0 : vec3<f32> = (*l_0).position_0 - position_3;
    var _S9 : f32 = max(dot(toLight_0, toLight_0), 9.99999993922529029e-09f);
    (*L_0) = toLight_0 * vec3<f32>(rsqrt_0(_S9));
    var weight_0 : f32;
    if(_S8 == u32(2))
    {
        var theta_0 : f32 = acos(clamp(dot((vec3<f32>(0) - (*L_0)), (*l_0).direction_0), -1.0f, 1.0f));
        var _S10 : f32 = (*l_0).coneAngle_0;
        var _S11 : f32 = (*l_0).coneSoftAngle_0;
        if(((*l_0).coneAngle_0) > ((*l_0).coneSoftAngle_0))
        {
            weight_0 = 1.0f - smoothstep(_S11, _S10, theta_0);
        }
        else
        {
            if(theta_0 <= _S10)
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
    return (*l_0).emission_0 * vec3<f32>((weight_0 / _S9));
}

fn PBRSource_light_0( this_4 : PBRSource_0,  i_0 : u32,  s_7 : SurfaceSample_0) -> LightSample_0
{
    var light_0 : LightSample_0 = LightSample_x24init_0(vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(3.14159274101257324f));
    var _S12 : SceneLight_std140_0 = sceneLights_0.lights_0.data_1[i_0];
    var _S13 : vec3<f32> = light_0.direction_1;
    var _S14 : vec3<f32> = lightIrradiance_0(&(_S12), s_7.position_1, &(_S13));
    light_0.direction_1 = _S13;
    light_0.irradiance_0 = _S14;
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
    var r_0 : f32 = roughness_3 + 1.0f;
    var k_0 : f32 = r_0 * r_0 / 8.0f;
    return NdotX_0 / (NdotX_0 * (1.0f - k_0) + k_0 + 0.00009999999747379f);
}

fn CookTorranceLighting_F_Schlick_0( cosTheta_0 : f32,  F0_0 : vec3<f32>) -> vec3<f32>
{
    var t_0 : f32 = clamp(1.0f - cosTheta_0, 0.0f, 1.0f);
    return F0_0 + (vec3<f32>(1.0f) - F0_0) * vec3<f32>((t_0 * t_0 * t_0 * t_0 * t_0));
}

fn CookTorranceLighting_direct_0( m_3 : MaterialSample_0,  s_8 : SurfaceSample_0,  light_1 : LightSample_0) -> vec3<f32>
{
    var H_0 : vec3<f32> = normalize(s_8.viewDir_0 + light_1.direction_1);
    var _S15 : f32 = max(dot(s_8.normal_0, light_1.direction_1), 0.0f);
    var _S16 : f32 = max(dot(s_8.normal_0, s_8.viewDir_0), 0.00009999999747379f);
    var _S17 : f32 = m_3.roughness_1;
    var F_0 : vec3<f32> = CookTorranceLighting_F_Schlick_0(max(dot(H_0, s_8.viewDir_0), 0.0f), mix(vec3<f32>(0.03999999910593033f), m_3.baseColor_2, vec3<f32>(m_3.metallic_1)));
    return ((vec3<f32>(1.0f) - F_0) * vec3<f32>((1.0f - m_3.metallic_1)) * m_3.baseColor_2 / vec3<f32>(3.14159274101257324f) + vec3<f32>((CookTorranceLighting_D_GGX_0(max(dot(s_8.normal_0, H_0), 0.0f), _S17 * _S17) * (CookTorranceLighting_G_SchlickGGX_0(_S16, m_3.roughness_1) * CookTorranceLighting_G_SchlickGGX_0(_S15, m_3.roughness_1)))) * F_0 / vec3<f32>((4.0f * _S16 * _S15 + 0.00009999999747379f))) * light_1.irradiance_0 * vec3<f32>(_S15);
}

fn LinearCookTorranceLighting_direct_0( m_4 : MaterialSample_0,  s_9 : SurfaceSample_0,  light_2 : LightSample_0) -> vec3<f32>
{
    return CookTorranceLighting_direct_0(m_4, s_9, light_2);
}

fn LinearCookTorranceLighting_resolve_0( radiance_0 : vec3<f32>,  m_5 : MaterialSample_0) -> vec3<f32>
{
    return radiance_0;
}

fn PBRSource_opacity_0( this_5 : PBRSource_0,  m_6 : MaterialSample_0,  color_5 : ptr<function, vec4<f32>>) -> bool
{
    if((params_0.alphaMode_0) == u32(2))
    {
        if((m_6.opacity_2) < (params_0.alphaCutoff_0))
        {
            return false;
        }
        (*color_5)[i32(3)] = 1.0f;
    }
    else
    {
        if((params_0.alphaMode_0) != u32(1))
        {
            (*color_5)[i32(3)] = 1.0f;
        }
    }
    return true;
}

fn StandardOutput_finish_0( color_6 : vec4<f32>,  m_7 : MaterialSample_0,  s_10 : SurfaceSample_0) -> vec4<f32>
{
    return color_6;
}

fn surfaceShade_0( source_0 : PBRSource_0,  f_8 : ptr<function, FragmentContext_0>,  s_11 : SurfaceSample_0) -> bool
{
    var _S18 : SurfaceSample_0 = s_11;
    _S18.normal_0 = GeometricNormal_normal_0(s_11);
    var _S19 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S18);
    var lights_1 : u32 = PBRSource_lightCount_0(source_0, _S18);
    if(lights_1 == u32(0))
    {
        (*f_8).color_0 = vec4<f32>(_S19.ambientColor_2 + _S19.baseColor_2, _S19.opacity_2);
    }
    else
    {
        var _S20 : vec3<f32> = LinearCookTorranceLighting_ambient_0(_S19, _S18, PBRSource_ambientRadiance_0(source_0, _S18));
        var i_1 : u32 = u32(0);
        var radiance_1 : vec3<f32> = _S20;
        for(;;)
        {
            if(i_1 < lights_1)
            {
            }
            else
            {
                break;
            }
            var radiance_2 : vec3<f32> = radiance_1 + LinearCookTorranceLighting_direct_0(_S19, _S18, PBRSource_light_0(source_0, i_1, _S18));
            i_1 = i_1 + u32(1);
            radiance_1 = radiance_2;
        }
        (*f_8).color_0 = vec4<f32>(LinearCookTorranceLighting_resolve_0(radiance_1, _S19) + _S19.emissive_2, _S19.opacity_2);
    }
    var _S21 : vec4<f32> = (*f_8).color_0;
    var opaque_0 : bool = PBRSource_opacity_0(source_0, _S19, &(_S21));
    (*f_8).color_0 = _S21;
    IShaderHooks_litx24defaultImpl_0(&((*f_8)));
    (*f_8).color_0 = StandardOutput_finish_0((*f_8).color_0, _S19, _S18);
    IShaderHooks_outputx24defaultImpl_1(&((*f_8)));
    return opaque_0;
}

fn surfaceShade_1( source_1 : PBRSource_0,  f_9 : ptr<function, FragmentContext_0>,  s_12 : SurfaceSample_0) -> bool
{
    var _S22 : SurfaceSample_0 = s_12;
    _S22.normal_0 = GeometricNormal_normal_0(s_12);
    var _S23 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S22);
    var lights_2 : u32 = PBRSource_lightCount_0(source_1, _S22);
    if(lights_2 == u32(0))
    {
        (*f_9).color_0 = vec4<f32>(_S23.ambientColor_2 + _S23.baseColor_2, _S23.opacity_2);
    }
    else
    {
        var _S24 : vec3<f32> = LinearCookTorranceLighting_ambient_0(_S23, _S22, PBRSource_ambientRadiance_0(source_1, _S22));
        var i_2 : u32 = u32(0);
        var radiance_3 : vec3<f32> = _S24;
        for(;;)
        {
            if(i_2 < lights_2)
            {
            }
            else
            {
                break;
            }
            var radiance_4 : vec3<f32> = radiance_3 + LinearCookTorranceLighting_direct_0(_S23, _S22, PBRSource_light_0(source_1, i_2, _S22));
            i_2 = i_2 + u32(1);
            radiance_3 = radiance_4;
        }
        (*f_9).color_0 = vec4<f32>(LinearCookTorranceLighting_resolve_0(radiance_3, _S23) + _S23.emissive_2, _S23.opacity_2);
    }
    var _S25 : vec4<f32> = (*f_9).color_0;
    var opaque_1 : bool = PBRSource_opacity_0(source_1, _S23, &(_S25));
    (*f_9).color_0 = _S25;
    IShaderHooks_litx24defaultImpl_0(&((*f_9)));
    (*f_9).color_0 = StandardOutput_finish_0((*f_9).color_0, _S23, _S22);
    IShaderHooks_outputx24defaultImpl_1(&((*f_9)));
    return opaque_1;
}

fn outputDepth_0( f_10 : FragmentContext_0) -> f32
{
    var _S26 : FragmentContext_0 = f_10;
    IShaderHooks_outputx24defaultImpl_0(&(_S26));
    return _S26.depth_1;
}

fn wrapIndex_0( i_3 : i32,  size_0 : i32,  mode_0 : u32) -> i32
{
    if(mode_0 == u32(1))
    {
        var _S27 : i32 = i_3 % size_0;
        var _S28 : i32 = (_S27 + size_0) % size_0;
        return _S28;
    }
    if(mode_0 == u32(2))
    {
        var _S29 : i32;
        if(i_3 < i32(0))
        {
            _S29 = i32(1);
        }
        else
        {
            _S29 = i32(0);
        }
        var _S30 : i32 = i32(2) * size_0;
        var x_1 : i32 = abs(i_3 + _S29) % _S30;
        if(x_1 >= size_0)
        {
            _S29 = _S30 - x_1 - i32(1);
        }
        else
        {
            _S29 = x_1;
        }
        return _S29;
    }
    return clamp(i_3, i32(0), size_0 - i32(1));
}

fn PBRTexels_texel_0( i_4 : u32) -> vec4<f32>
{
    return texels_0[i_4];
}

fn imageSlice_0( _S31 : i32,  _S32 : f32,  _S33 : f32) -> vec4<f32>
{
    var w_0 : i32 = i32(params_0.image_0.width_0);
    var h_0 : i32 = i32(params_0.image_0.height_0);
    var x0_0 : i32 = i32(floor(_S32));
    var y0_0 : i32 = i32(floor(_S33));
    var fx_0 : f32 = _S32 - f32(x0_0);
    var fy_0 : f32 = _S33 - f32(y0_0);
    var _S34 : u32 = params_0.image_0.wrap1_0;
    var xl_0 : i32 = wrapIndex_0(x0_0, w_0, params_0.image_0.wrap1_0);
    var xu_0 : i32 = wrapIndex_0(x0_0 + i32(1), w_0, _S34);
    var _S35 : u32 = params_0.image_0.wrap2_0;
    var yl_0 : i32 = wrapIndex_0(y0_0, h_0, params_0.image_0.wrap2_0);
    var yu_0 : i32 = wrapIndex_0(y0_0 + i32(1), h_0, _S35);
    var base_0 : i32 = _S31 * h_0;
    var _S36 : i32 = (base_0 + yl_0) * w_0;
    var _S37 : vec4<f32> = PBRTexels_texel_0(u32(_S36 + xl_0));
    var _S38 : i32 = (base_0 + yu_0) * w_0;
    var _S39 : vec4<f32> = PBRTexels_texel_0(u32(_S38 + xl_0));
    var _S40 : vec4<f32> = PBRTexels_texel_0(u32(_S36 + xu_0));
    var _S41 : vec4<f32> = PBRTexels_texel_0(u32(_S38 + xu_0));
    if((params_0.image_0.linearFilter_0) != u32(0))
    {
        var _S42 : vec4<f32> = vec4<f32>(fy_0);
        return mix(mix(_S37, _S39, _S42), mix(_S40, _S41, _S42), vec4<f32>(fx_0));
    }
    var _S43 : vec4<f32>;
    if(fx_0 < 0.5f)
    {
        if(fy_0 < 0.5f)
        {
            _S43 = _S37;
        }
        else
        {
            _S43 = _S39;
        }
    }
    else
    {
        if(fy_0 < 0.5f)
        {
            _S43 = _S40;
        }
        else
        {
            _S43 = _S41;
        }
    }
    return _S43;
}

fn sampleImage_0( _S44 : vec4<f32>) -> vec4<f32>
{
    var a_0 : vec4<f32> = (((_S44) * (mat4x4<f32>(params_0.image_0.inTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.inOffset_0;
    var x_2 : f32;
    if((params_0.image_0.wrap1_0) == u32(1))
    {
        var _S45 : f32 = a_0.x;
        x_2 = _S45 - floor(_S45);
    }
    else
    {
        x_2 = a_0.x;
    }
    var y_0 : f32;
    if((params_0.image_0.wrap2_0) == u32(1))
    {
        var _S46 : f32 = a_0.y;
        y_0 = _S46 - floor(_S46);
    }
    else
    {
        y_0 = a_0.y;
    }
    var _S47 : u32 = params_0.image_0.wrap3_0;
    var z_0 : f32;
    if((params_0.image_0.wrap3_0) == u32(1))
    {
        var _S48 : f32 = a_0.z;
        z_0 = _S48 - floor(_S48);
    }
    else
    {
        z_0 = a_0.z;
    }
    var _S49 : f32 = f32(params_0.image_0.width_0);
    var lx_0 : f32 = (x_2 - 0.5f / _S49) * _S49;
    var _S50 : f32 = f32(params_0.image_0.height_0);
    var ly_0 : f32 = (y_0 - 0.5f / _S50) * _S50;
    var _S51 : f32 = f32(params_0.image_0.depth_0);
    var lz_0 : f32 = (z_0 - 0.5f / _S51) * _S51;
    var d_1 : i32 = i32(params_0.image_0.depth_0);
    var z0_0 : i32 = i32(floor(lz_0));
    var fz_0 : f32 = lz_0 - f32(z0_0);
    var _S52 : i32 = wrapIndex_0(z0_0, d_1, _S47);
    var _S53 : vec4<f32> = imageSlice_0(_S52, lx_0, ly_0);
    var v_6 : vec4<f32>;
    if(d_1 == i32(1))
    {
        v_6 = _S53;
    }
    else
    {
        var _S54 : i32 = wrapIndex_0(z0_0 + i32(1), d_1, _S47);
        var _S55 : vec4<f32> = imageSlice_0(_S54, lx_0, ly_0);
        if((params_0.image_0.linearFilter_0) != u32(0))
        {
            v_6 = mix(_S53, _S55, vec4<f32>(fz_0));
        }
        else
        {
            if(fz_0 < 0.5f)
            {
                v_6 = _S53;
            }
            else
            {
                v_6 = _S55;
            }
        }
    }
    return (((v_6) * (mat4x4<f32>(params_0.image_0.outTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.outOffset_0;
}

fn PBRSource_colors_0( this_6 : PBRSource_0,  f_11 : ptr<function, FragmentContext_0>)
{
    var baseRGB_0 : vec3<f32> = params_0.baseColor_0.xyz;
    var baseRGB_1 : vec3<f32>;
    if((params_0.hasColors_0) != u32(0))
    {
        var vc_0 : vec4<f32>;
        if((params_0.image_0.enabled_0) != u32(0))
        {
            var _S56 : vec4<f32> = sampleImage_0(this_6.color_2);
            vc_0 = _S56;
        }
        else
        {
            vc_0 = this_6.color_2;
        }
        baseRGB_1 = baseRGB_0 * vc_0.xyz;
    }
    else
    {
        baseRGB_1 = baseRGB_0;
    }
    (*f_11).diffuseColor_0 = baseRGB_1;
    (*f_11).opacity_0 = params_0.baseColor_0.w;
    return;
}

fn CameraSample_x24init_0( shadingToClip_1 : mat4x4<f32>,  parallel_2 : bool) -> CameraSample_0
{
    var _S57 : CameraSample_0;
    _S57.shadingToClip_0 = shadingToClip_1;
    _S57.parallel_1 = parallel_2;
    return _S57;
}

fn HostMaterial_x24init_0( baseColor_4 : vec3<f32>,  opacity_4 : f32,  metallic_3 : f32,  roughness_4 : f32,  emissive_4 : vec3<f32>,  ambientColor_4 : vec3<f32>,  specularColor_4 : vec3<f32>,  specularPower_4 : f32) -> HostMaterial_0
{
    var _S58 : HostMaterial_0;
    _S58.baseColor_1 = baseColor_4;
    _S58.opacity_1 = opacity_4;
    _S58.metallic_0 = metallic_3;
    _S58.roughness_0 = roughness_4;
    _S58.emissive_1 = emissive_4;
    _S58.ambientColor_1 = ambientColor_4;
    _S58.specularColor_1 = specularColor_4;
    _S58.specularPower_1 = specularPower_4;
    return _S58;
}

fn SurfaceSample_x24init_0( position_4 : vec3<f32>,  normal_2 : vec3<f32>,  tangent_2 : vec3<f32>,  viewDir_1 : vec3<f32>,  uv_5 : vec2<f32>,  scalar_1 : f32,  fragCoord_2 : vec4<f32>,  primitiveId_5 : u32,  cellId_5 : u32,  frontFacing_2 : bool,  userData_1 : vec4<u32>,  camera_1 : CameraSample_0,  host_1 : HostMaterial_0) -> SurfaceSample_0
{
    var _S59 : SurfaceSample_0;
    _S59.position_1 = position_4;
    _S59.normal_0 = normal_2;
    _S59.tangent_0 = tangent_2;
    _S59.viewDir_0 = viewDir_1;
    _S59.uv_2 = uv_5;
    _S59.scalar_0 = scalar_1;
    _S59.fragCoord_1 = fragCoord_2;
    _S59.primitiveId_2 = primitiveId_5;
    _S59.cellId_2 = cellId_5;
    _S59.frontFacing_1 = frontFacing_2;
    _S59.userData_0 = userData_1;
    _S59.camera_0 = camera_1;
    _S59.host_0 = host_1;
    return _S59;
}

fn surfaceSample_0( f_12 : FragmentContext_0) -> SurfaceSample_0
{
    var _S60 : vec3<f32> = vec3<f32>(0.0f);
    const _S61 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    var s_13 : SurfaceSample_0 = SurfaceSample_x24init_0(_S60, _S61, _S60, _S61, vec2<f32>(0.0f), 0.0f, vec4<f32>(0.0f), u32(0), u32(0), true, vec4<u32>(u32(0)), CameraSample_x24init_0(mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), false), HostMaterial_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S60, _S60, _S60, 1.0f));
    var _S62 : vec3<f32> = f_12.positionVC_0.xyz;
    s_13.position_1 = _S62;
    s_13.normal_0 = f_12.normalVC_0;
    s_13.tangent_0 = f_12.tangentVC_0;
    s_13.viewDir_0 = normalize((vec3<f32>(0) - _S62));
    s_13.uv_2 = f_12.uv_0;
    s_13.fragCoord_1 = f_12.fragCoord_0;
    s_13.primitiveId_2 = f_12.primitiveId_0;
    s_13.cellId_2 = f_12.cellId_0;
    s_13.frontFacing_1 = f_12.frontFacing_0;
    s_13.host_0.baseColor_1 = f_12.diffuseColor_0;
    s_13.host_0.ambientColor_1 = f_12.ambientColor_0;
    s_13.host_0.specularColor_1 = f_12.specularColor_0;
    s_13.host_0.specularPower_1 = f_12.specularPower_0;
    s_13.host_0.opacity_1 = f_12.opacity_0;
    return s_13;
}

fn PBRSource_sample_0( this_7 : PBRSource_0,  f_13 : FragmentContext_0) -> SurfaceSample_0
{
    var s_14 : SurfaceSample_0 = surfaceSample_0(f_13);
    s_14.position_1 = (((vec4<f32>(f_13.positionVC_0.xyz, 1.0f)) * (mat4x4<f32>(params_0.modelView_0.data_0[i32(0)][i32(0)], params_0.modelView_0.data_0[i32(1)][i32(0)], params_0.modelView_0.data_0[i32(2)][i32(0)], params_0.modelView_0.data_0[i32(3)][i32(0)], params_0.modelView_0.data_0[i32(0)][i32(1)], params_0.modelView_0.data_0[i32(1)][i32(1)], params_0.modelView_0.data_0[i32(2)][i32(1)], params_0.modelView_0.data_0[i32(3)][i32(1)], params_0.modelView_0.data_0[i32(0)][i32(2)], params_0.modelView_0.data_0[i32(1)][i32(2)], params_0.modelView_0.data_0[i32(2)][i32(2)], params_0.modelView_0.data_0[i32(3)][i32(2)], params_0.modelView_0.data_0[i32(0)][i32(3)], params_0.modelView_0.data_0[i32(1)][i32(3)], params_0.modelView_0.data_0[i32(2)][i32(3)], params_0.modelView_0.data_0[i32(3)][i32(3)])))).xyz;
    s_14.normal_0 = normalize((((vec4<f32>(f_13.normalVC_0, 0.0f)) * (mat4x4<f32>(params_0.normalMatrix_0.data_0[i32(0)][i32(0)], params_0.normalMatrix_0.data_0[i32(1)][i32(0)], params_0.normalMatrix_0.data_0[i32(2)][i32(0)], params_0.normalMatrix_0.data_0[i32(3)][i32(0)], params_0.normalMatrix_0.data_0[i32(0)][i32(1)], params_0.normalMatrix_0.data_0[i32(1)][i32(1)], params_0.normalMatrix_0.data_0[i32(2)][i32(1)], params_0.normalMatrix_0.data_0[i32(3)][i32(1)], params_0.normalMatrix_0.data_0[i32(0)][i32(2)], params_0.normalMatrix_0.data_0[i32(1)][i32(2)], params_0.normalMatrix_0.data_0[i32(2)][i32(2)], params_0.normalMatrix_0.data_0[i32(3)][i32(2)], params_0.normalMatrix_0.data_0[i32(0)][i32(3)], params_0.normalMatrix_0.data_0[i32(1)][i32(3)], params_0.normalMatrix_0.data_0[i32(2)][i32(3)], params_0.normalMatrix_0.data_0[i32(3)][i32(3)])))).xyz);
    var _S63 : vec3<f32>;
    if((params_0.parallel_0) != u32(0))
    {
        _S63 = vec3<f32>(0.0f, 0.0f, 1.0f);
    }
    else
    {
        _S63 = normalize((vec3<f32>(0) - s_14.position_1));
    }
    s_14.viewDir_0 = _S63;
    s_14.camera_0.shadingToClip_0 = mat4x4<f32>(params_0.projection_0.data_0[i32(0)][i32(0)], params_0.projection_0.data_0[i32(1)][i32(0)], params_0.projection_0.data_0[i32(2)][i32(0)], params_0.projection_0.data_0[i32(3)][i32(0)], params_0.projection_0.data_0[i32(0)][i32(1)], params_0.projection_0.data_0[i32(1)][i32(1)], params_0.projection_0.data_0[i32(2)][i32(1)], params_0.projection_0.data_0[i32(3)][i32(1)], params_0.projection_0.data_0[i32(0)][i32(2)], params_0.projection_0.data_0[i32(1)][i32(2)], params_0.projection_0.data_0[i32(2)][i32(2)], params_0.projection_0.data_0[i32(3)][i32(2)], params_0.projection_0.data_0[i32(0)][i32(3)], params_0.projection_0.data_0[i32(1)][i32(3)], params_0.projection_0.data_0[i32(2)][i32(3)], params_0.projection_0.data_0[i32(3)][i32(3)]);
    s_14.camera_0.parallel_1 = (params_0.parallel_0) != u32(0);
    s_14.host_0.metallic_0 = params_0.metallicRoughness_0.x;
    s_14.host_0.roughness_0 = params_0.metallicRoughness_0.y;
    s_14.host_0.emissive_1 = params_0.emissive_0.xyz * vec3<f32>(params_0.emissive_0.w);
    return s_14;
}

fn StandardOutput_keep_0( s_15 : SurfaceSample_0) -> bool
{
    return true;
}

fn StandardOutput_depth_0( depth_2 : f32,  s_16 : SurfaceSample_0) -> f32
{
    return depth_2;
}

fn surfaceCoverage_0( source_2 : PBRSource_0,  f_14 : ptr<function, FragmentContext_0>,  s_17 : ptr<function, SurfaceSample_0>) -> bool
{
    var _S64 : bool = IShaderHooks_clipx24defaultImpl_0(&((*f_14)));
    PBRSource_colors_0(source_2, &((*f_14)));
    IShaderHooks_colorx24defaultImpl_0(&((*f_14)));
    ISurfaceSource_geometryx24defaultImpl_0(source_2, &((*f_14)));
    IShaderHooks_normalx24defaultImpl_0(&((*f_14)));
    var _S65 : SurfaceSample_0 = PBRSource_sample_0(source_2, (*f_14));
    (*s_17) = _S65;
    var covered_0 : bool;
    if(!StandardOutput_keep_0(_S65))
    {
        covered_0 = false;
    }
    else
    {
        covered_0 = _S64;
    }
    (*f_14).depth_1 = StandardOutput_depth_0(ISurfaceSource_depthx24defaultImpl_0(source_2, (*f_14), (*s_17)), (*s_17));
    return covered_0;
}

struct RoundPrimitive_0
{
     p0_0 : vec3<f32>,
     r0_0 : f32,
     p1_0 : vec3<f32>,
     r1_0 : f32,
     c0_0 : vec4<f32>,
     c1_0 : vec4<f32>,
     caps_0 : u32,
};

fn RoundPrimitive_x24init_0( p0_1 : vec3<f32>,  r0_1 : f32,  p1_1 : vec3<f32>,  r1_1 : f32,  c0_1 : vec4<f32>,  c1_1 : vec4<f32>,  caps_1 : u32) -> RoundPrimitive_0
{
    var _S66 : RoundPrimitive_0;
    _S66.p0_0 = p0_1;
    _S66.r0_0 = r0_1;
    _S66.p1_0 = p1_1;
    _S66.r1_0 = r1_1;
    _S66.c0_0 = c0_1;
    _S66.c1_0 = c1_1;
    _S66.caps_0 = caps_1;
    return _S66;
}

fn pbr_getColor_0( i_5 : u32) -> vec4<f32>
{
    var _S67 : u32 = i_5 * u32(4);
    return vec4<f32>(colors_0[_S67], colors_0[_S67 + u32(1)], colors_0[_S67 + u32(2)], colors_0[_S67 + u32(3)]);
}

fn pbr_fetchRound_0( i_6 : u32) -> RoundPrimitive_0
{
    var _S68 : vec3<f32> = vec3<f32>(0.0f);
    var _S69 : vec4<f32> = vec4<f32>(1.0f);
    var p_0 : RoundPrimitive_0 = RoundPrimitive_x24init_0(_S68, 0.0f, _S68, 0.0f, _S69, _S69, u32(0));
    var _S70 : u32 = i_6 * u32(8);
    p_0.p0_0 = vec3<f32>(positions_0[_S70], positions_0[_S70 + u32(1)], positions_0[_S70 + u32(2)]);
    p_0.r0_0 = positions_0[_S70 + u32(3)];
    p_0.p1_0 = vec3<f32>(positions_0[_S70 + u32(4)], positions_0[_S70 + u32(5)], positions_0[_S70 + u32(6)]);
    p_0.r1_0 = positions_0[_S70 + u32(7)];
    if((params_0.hasColors_0) != u32(0))
    {
        var _S71 : u32 = i_6 * u32(2);
        p_0.c0_0 = pbr_getColor_0(_S71);
        p_0.c1_0 = pbr_getColor_0(_S71 + u32(1));
    }
    p_0.caps_0 = indices_0[i_6];
    return p_0;
}

fn roundBounds_0( p_1 : RoundPrimitive_0,  mvp_1 : mat4x4<f32>,  width_2 : u32,  height_2 : u32,  box_0 : ptr<function, vec4<i32>>) -> bool
{
    var W_0 : f32 = f32(width_2);
    var H_1 : f32 = f32(height_2);
    var _S72 : vec3<f32> = vec3<f32>(p_1.r0_0);
    var _S73 : vec3<f32> = vec3<f32>(p_1.r1_0);
    var _S74 : vec3<f32> = min(p_1.p0_0 - _S72, p_1.p1_0 - _S73);
    var _S75 : vec3<f32> = max(p_1.p0_0 + _S72, p_1.p1_0 + _S73);
    var _S76 : vec2<f32> = vec2<f32>(W_0, H_1);
    const _S77 : vec2<f32> = vec2<f32>(-1.0f, -1.0f);
    var smin_0 : vec2<f32> = _S76;
    var smax_0 : vec2<f32> = _S77;
    var behind_0 : bool = false;
    var i_7 : u32 = u32(0);
    for(;;)
    {
        if(i_7 < u32(8))
        {
        }
        else
        {
            break;
        }
        var _S78 : f32;
        if(((i_7 & (u32(1)))) != u32(0))
        {
            _S78 = _S75.x;
        }
        else
        {
            _S78 = _S74.x;
        }
        var _S79 : f32;
        if(((i_7 & (u32(2)))) != u32(0))
        {
            _S79 = _S75.y;
        }
        else
        {
            _S79 = _S74.y;
        }
        var _S80 : f32;
        if(((i_7 & (u32(4)))) != u32(0))
        {
            _S80 = _S75.z;
        }
        else
        {
            _S80 = _S74.z;
        }
        var clip_0 : vec4<f32> = (((vec4<f32>(vec3<f32>(_S78, _S79, _S80), 1.0f)) * (mvp_1)));
        var _S81 : f32 = clip_0.w;
        if(_S81 <= 9.99999997475242708e-07f)
        {
            behind_0 = true;
            i_7 = i_7 + u32(1);
            continue;
        }
        var ndc_0 : vec2<f32> = clip_0.xy / vec2<f32>(_S81);
        var s_18 : vec2<f32> = vec2<f32>((ndc_0.x * 0.5f + 0.5f) * W_0, (1.0f - (ndc_0.y * 0.5f + 0.5f)) * H_1);
        var _S82 : vec2<f32> = max(smax_0, s_18);
        smin_0 = min(smin_0, s_18);
        smax_0 = _S82;
        i_7 = i_7 + u32(1);
    }
    if(behind_0)
    {
        smin_0 = vec2<f32>(0.0f, 0.0f);
        smax_0 = _S76;
    }
    var _S83 : i32 = i32(max(floor(smin_0.x), 0.0f));
    var _S84 : i32 = i32(min(smax_0.x, W_0 - 1.0f));
    (*box_0) = vec4<i32>(_S83, i32(max(floor(smin_0.y), 0.0f)), _S84, i32(min(smax_0.y, H_1 - 1.0f)));
    if(_S83 <= _S84)
    {
        behind_0 = ((*box_0).y) <= ((*box_0).w);
    }
    else
    {
        behind_0 = false;
    }
    return behind_0;
}

struct RoundHit_0
{
     position_5 : vec3<f32>,
     normal_3 : vec3<f32>,
     u_0 : f32,
     depth_3 : f32,
     front_0 : bool,
};

fn RoundHit_x24init_0( position_6 : vec3<f32>,  normal_4 : vec3<f32>,  u_1 : f32,  depth_4 : f32,  front_1 : bool) -> RoundHit_0
{
    var _S85 : RoundHit_0;
    _S85.position_5 = position_6;
    _S85.normal_3 = normal_4;
    _S85.u_0 = u_1;
    _S85.depth_3 = depth_4;
    _S85.front_0 = front_1;
    return _S85;
}

fn pixelRay_0( clipToModel_1 : mat4x4<f32>,  width_3 : u32,  height_3 : u32,  px_0 : i32,  py_0 : i32,  origin_0 : ptr<function, vec3<f32>>,  dir_0 : ptr<function, vec3<f32>>,  tFar_0 : ptr<function, f32>)
{
    var ndc_1 : vec2<f32> = vec2<f32>((f32(px_0) + 0.5f) / f32(width_3) * 2.0f - 1.0f, 1.0f - (f32(py_0) + 0.5f) / f32(height_3) * 2.0f);
    var a_1 : vec4<f32> = (((vec4<f32>(ndc_1, 0.0f, 1.0f)) * (clipToModel_1)));
    var b_0 : vec4<f32> = (((vec4<f32>(ndc_1, 1.0f, 1.0f)) * (clipToModel_1)));
    var _S86 : vec3<f32> = a_1.xyz / vec3<f32>(a_1.w);
    (*origin_0) = _S86;
    var d_2 : vec3<f32> = b_0.xyz / vec3<f32>(b_0.w) - _S86;
    var _S87 : f32 = length(d_2);
    (*tFar_0) = _S87;
    (*dir_0) = d_2 / vec3<f32>(_S87);
    return;
}

fn intersectSphere_0( o_0 : vec3<f32>,  d_3 : vec3<f32>,  c_4 : vec3<f32>,  r_1 : f32,  u_2 : f32,  tBest_0 : ptr<function, f32>,  nBest_0 : ptr<function, vec3<f32>>,  uBest_0 : ptr<function, f32>)
{
    var f_15 : vec3<f32> = o_0 - c_4;
    var b_1 : f32 = - dot(f_15, d_3);
    var l_1 : vec3<f32> = f_15 + vec3<f32>(b_1) * d_3;
    var _S88 : f32 = r_1 * r_1;
    var disc_0 : f32 = _S88 - dot(l_1, l_1);
    var _S89 : bool;
    if(r_1 <= 0.0f)
    {
        _S89 = true;
    }
    else
    {
        _S89 = disc_0 < 0.0f;
    }
    if(_S89)
    {
        return;
    }
    var t0_0 : f32;
    if(b_1 >= 0.0f)
    {
        t0_0 = 1.0f;
    }
    else
    {
        t0_0 = -1.0f;
    }
    var q_0 : f32 = b_1 + t0_0 * sqrt(disc_0);
    if(q_0 != 0.0f)
    {
        t0_0 = (dot(f_15, f_15) - _S88) / q_0;
    }
    else
    {
        t0_0 = 0.0f;
    }
    var _S90 : f32 = min(t0_0, q_0);
    var t_1 : f32;
    if(_S90 >= 0.0f)
    {
        t_1 = _S90;
    }
    else
    {
        t_1 = max(t0_0, q_0);
    }
    if(t_1 < 0.0f)
    {
        _S89 = true;
    }
    else
    {
        _S89 = t_1 >= (*tBest_0);
    }
    if(_S89)
    {
        return;
    }
    (*tBest_0) = t_1;
    (*nBest_0) = (f_15 + vec3<f32>(t_1) * d_3) / vec3<f32>(r_1);
    (*uBest_0) = u_2;
    return;
}

fn intersectConeBody_0( o_1 : vec3<f32>,  d_4 : vec3<f32>,  pa_0 : vec3<f32>,  pb_0 : vec3<f32>,  ra_0 : f32,  rb_0 : f32,  tBest_1 : ptr<function, f32>,  nBest_1 : ptr<function, vec3<f32>>,  uBest_1 : ptr<function, f32>)
{
    var ba_0 : vec3<f32> = pb_0 - pa_0;
    var oa_0 : vec3<f32> = o_1 - pa_0;
    var m0_0 : f32 = dot(ba_0, ba_0);
    var _S91 : bool;
    if(m0_0 <= 0.0f)
    {
        _S91 = true;
    }
    else
    {
        _S91 = (max(ra_0, rb_0)) <= 0.0f;
    }
    if(_S91)
    {
        return;
    }
    var m1_0 : f32 = dot(oa_0, ba_0);
    var m2_0 : f32 = dot(d_4, ba_0);
    var rr_0 : f32 = ra_0 - rb_0;
    var hy_0 : f32 = m0_0 + rr_0 * rr_0;
    var _S92 : f32 = m0_0 * m0_0;
    var k2_0 : f32 = _S92 - m2_0 * m2_0 * hy_0;
    var _S93 : f32 = m0_0 * ra_0;
    var k1_0 : f32 = _S92 * dot(d_4, oa_0) - m1_0 * m2_0 * hy_0 + _S93 * rr_0 * m2_0;
    var k0_0 : f32 = _S92 * dot(oa_0, oa_0) - m1_0 * m1_0 * hy_0 + _S93 * (2.0f * rr_0 * m1_0 - _S93);
    var t0_1 : f32;
    var t1_0 : f32;
    if((abs(k2_0)) > (9.99999997475242708e-07f * m0_0 * m0_0))
    {
        var h_1 : f32 = k1_0 * k1_0 - k2_0 * k0_0;
        if(h_1 < 0.0f)
        {
            return;
        }
        var sh_0 : f32 = sqrt(h_1);
        var _S94 : f32 = - k1_0;
        var _S95 : f32 = (_S94 + sh_0) / k2_0;
        t0_1 = (_S94 - sh_0) / k2_0;
        t1_0 = _S95;
    }
    else
    {
        var _S96 : f32 = 0.0f;
        if((abs(k1_0)) > 0.0f)
        {
            _S96 = -0.5f * k0_0 / k1_0;
        }
        else
        {
            return;
        }
        t0_1 = _S96;
        t1_0 = _S96;
    }
    var i_8 : u32 = u32(0);
    for(;;)
    {
        if(i_8 < u32(2))
        {
        }
        else
        {
            break;
        }
        var t_2 : f32;
        if(i_8 == u32(0))
        {
            t_2 = t0_1;
        }
        else
        {
            t_2 = t1_0;
        }
        var y_1 : f32 = m1_0 + t_2 * m2_0;
        if(t_2 < 0.0f)
        {
            _S91 = true;
        }
        else
        {
            _S91 = t_2 >= (*tBest_1);
        }
        var _S97 : bool;
        if(_S91)
        {
            _S97 = true;
        }
        else
        {
            _S97 = y_1 < 0.0f;
        }
        var _S98 : bool;
        if(_S97)
        {
            _S98 = true;
        }
        else
        {
            _S98 = y_1 > m0_0;
        }
        if(_S98)
        {
            i_8 = i_8 + u32(1);
            continue;
        }
        (*tBest_1) = t_2;
        var _S99 : vec3<f32> = vec3<f32>(m0_0);
        (*nBest_1) = normalize(_S99 * (_S99 * (oa_0 + vec3<f32>(t_2) * d_4) + vec3<f32>(rr_0) * ba_0 * vec3<f32>(ra_0)) - ba_0 * vec3<f32>(hy_0) * vec3<f32>(y_1));
        (*uBest_1) = y_1 / m0_0;
        i_8 = i_8 + u32(1);
    }
    return;
}

fn intersectDisc_0( o_2 : vec3<f32>,  d_5 : vec3<f32>,  c_5 : vec3<f32>,  n_0 : vec3<f32>,  r_2 : f32,  u_3 : f32,  tBest_2 : ptr<function, f32>,  nBest_2 : ptr<function, vec3<f32>>,  uBest_2 : ptr<function, f32>)
{
    var denom_0 : f32 = dot(d_5, n_0);
    var _S100 : bool;
    if(r_2 <= 0.0f)
    {
        _S100 = true;
    }
    else
    {
        _S100 = denom_0 == 0.0f;
    }
    if(_S100)
    {
        return;
    }
    var t_3 : f32 = dot(c_5 - o_2, n_0) / denom_0;
    var x_3 : vec3<f32> = o_2 + vec3<f32>(t_3) * d_5 - c_5;
    if(t_3 < 0.0f)
    {
        _S100 = true;
    }
    else
    {
        _S100 = t_3 >= (*tBest_2);
    }
    if(_S100)
    {
        _S100 = true;
    }
    else
    {
        _S100 = (dot(x_3, x_3)) > (r_2 * r_2);
    }
    if(_S100)
    {
        return;
    }
    (*tBest_2) = t_3;
    (*nBest_2) = n_0;
    (*uBest_2) = u_3;
    return;
}

fn roundHit_0( shape_1 : u32,  p_2 : RoundPrimitive_0,  clipToModel_2 : mat4x4<f32>,  mvp_2 : mat4x4<f32>,  width_4 : u32,  height_4 : u32,  px_1 : i32,  py_1 : i32,  h_2 : ptr<function, RoundHit_0>) -> bool
{
    const _S101 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    (*h_2) = RoundHit_x24init_0(vec3<f32>(0.0f), _S101, 0.0f, 0.0f, true);
    var o_3 : vec3<f32>;
    var d_6 : vec3<f32>;
    var tFar_1 : f32;
    pixelRay_0(clipToModel_2, width_4, height_4, px_1, py_1, &(o_3), &(d_6), &(tFar_1));
    var t_4 : f32 = tFar_1;
    var n_1 : vec3<f32> = _S101;
    var u_4 : f32 = 0.0f;
    if(shape_1 == u32(1))
    {
        intersectSphere_0(o_3, d_6, p_2.p0_0, p_2.r0_0, 0.0f, &(t_4), &(n_1), &(u_4));
    }
    else
    {
        intersectConeBody_0(o_3, d_6, p_2.p0_0, p_2.p1_0, p_2.r0_0, p_2.r1_0, &(t_4), &(n_1), &(u_4));
        if(shape_1 == u32(4))
        {
            intersectSphere_0(o_3, d_6, p_2.p0_0, p_2.r0_0, 0.0f, &(t_4), &(n_1), &(u_4));
            intersectSphere_0(o_3, d_6, p_2.p1_0, p_2.r1_0, 1.0f, &(t_4), &(n_1), &(u_4));
        }
        else
        {
            var axis_0 : vec3<f32> = normalize(p_2.p1_0 - p_2.p0_0);
            if((((p_2.caps_0) & (u32(1)))) != u32(0))
            {
                intersectDisc_0(o_3, d_6, p_2.p0_0, (vec3<f32>(0) - axis_0), p_2.r0_0, 0.0f, &(t_4), &(n_1), &(u_4));
            }
            if((((p_2.caps_0) & (u32(2)))) != u32(0))
            {
                intersectDisc_0(o_3, d_6, p_2.p1_0, axis_0, p_2.r1_0, 1.0f, &(t_4), &(n_1), &(u_4));
            }
        }
    }
    if(t_4 >= tFar_1)
    {
        return false;
    }
    var _S102 : vec3<f32> = o_3 + vec3<f32>(t_4) * d_6;
    (*h_2).position_5 = _S102;
    (*h_2).normal_3 = n_1;
    (*h_2).u_0 = u_4;
    (*h_2).front_0 = (dot(n_1, d_6)) < 0.0f;
    var clip_1 : vec4<f32> = (((vec4<f32>(_S102, 1.0f)) * (mvp_2)));
    var _S103 : f32 = clip_1.w;
    if(_S103 <= 0.0f)
    {
        return false;
    }
    var _S104 : f32 = clip_1.z / _S103;
    (*h_2).depth_3 = _S104;
    var _S105 : bool;
    if(_S104 >= 0.0f)
    {
        _S105 = ((*h_2).depth_3) <= 1.0f;
    }
    else
    {
        _S105 = false;
    }
    return _S105;
}

fn PBRSource_x24init_0( color_7 : vec4<f32>) -> PBRSource_0
{
    var _S106 : PBRSource_0;
    _S106.color_2 = color_7;
    return _S106;
}

fn FragmentContext_x24init_0( positionVC_1 : vec4<f32>,  normalVC_1 : vec3<f32>,  tangentVC_1 : vec3<f32>,  uv_6 : vec2<f32>,  ambientColor_5 : vec3<f32>,  diffuseColor_1 : vec3<f32>,  specularColor_5 : vec3<f32>,  specularPower_5 : f32,  opacity_5 : f32,  color_8 : vec4<f32>,  depth_5 : f32,  ids_1 : vec4<u32>,  fragCoord_3 : vec4<f32>,  primitiveId_6 : u32,  cellId_6 : u32,  frontFacing_3 : bool) -> FragmentContext_0
{
    var _S107 : FragmentContext_0;
    _S107.positionVC_0 = positionVC_1;
    _S107.normalVC_0 = normalVC_1;
    _S107.tangentVC_0 = tangentVC_1;
    _S107.uv_0 = uv_6;
    _S107.ambientColor_0 = ambientColor_5;
    _S107.diffuseColor_0 = diffuseColor_1;
    _S107.specularColor_0 = specularColor_5;
    _S107.specularPower_0 = specularPower_5;
    _S107.opacity_0 = opacity_5;
    _S107.color_0 = color_8;
    _S107.depth_1 = depth_5;
    _S107.ids_0 = ids_1;
    _S107.fragCoord_0 = fragCoord_3;
    _S107.primitiveId_0 = primitiveId_6;
    _S107.cellId_0 = cellId_6;
    _S107.frontFacing_0 = frontFacing_3;
    return _S107;
}

fn pbr_roundFragment_0( h_3 : RoundHit_0,  id_0 : u32,  px_2 : i32,  py_2 : i32) -> FragmentContext_0
{
    const _S108 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S109 : vec3<f32> = vec3<f32>(0.0f);
    var f_16 : FragmentContext_0 = FragmentContext_x24init_0(_S108, vec3<f32>(0.0f, 0.0f, 1.0f), _S109, vec2<f32>(0.0f), _S109, vec3<f32>(1.0f), _S109, 1.0f, 1.0f, _S108, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), true);
    f_16.positionVC_0 = vec4<f32>(h_3.position_5, 1.0f);
    f_16.normalVC_0 = h_3.normal_3;
    f_16.uv_0 = vec2<f32>(h_3.u_0, 0.0f);
    f_16.fragCoord_0 = vec4<f32>(f32(px_2) + 0.5f, f32(py_2) + 0.5f, h_3.depth_3, 1.0f);
    f_16.depth_1 = h_3.depth_3;
    f_16.primitiveId_0 = id_0;
    f_16.cellId_0 = id_0;
    f_16.frontFacing_0 = h_3.front_0;
    return f_16;
}

fn pbr_fragmentDepth_0( source_3 : PBRSource_0,  f_17 : ptr<function, FragmentContext_0>,  s_19 : ptr<function, SurfaceSample_0>,  depth_6 : ptr<function, f32>) -> bool
{
    (*depth_6) = (*f_17).depth_1;
    var _S110 : bool = surfaceCoverage_0(source_3, &((*f_17)), &((*s_19)));
    if(!_S110)
    {
        return false;
    }
    (*depth_6) = outputDepth_0((*f_17));
    return true;
}

fn pbr_fragmentDepth_1( source_4 : PBRSource_0,  f_18 : ptr<function, FragmentContext_0>,  s_20 : ptr<function, SurfaceSample_0>,  depth_7 : ptr<function, f32>) -> bool
{
    (*depth_7) = (*f_18).depth_1;
    var _S111 : bool = surfaceCoverage_0(source_4, &((*f_18)), &((*s_20)));
    if(!_S111)
    {
        return false;
    }
    (*depth_7) = outputDepth_0((*f_18));
    return true;
}

fn depthToU32_0( d_7 : f32) -> u32
{
    return (bitcast<u32>((clamp(d_7, 0.0f, 1.0f))));
}

fn pbr_roundPass_0( idx_0 : u32,  depthPass_0 : bool)
{
    if(idx_0 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var p_3 : RoundPrimitive_0 = pbr_fetchRound_0(idx_0);
    var box_1 : vec4<i32>;
    var _S112 : bool = roundBounds_0(p_3, mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]), params_0.width_1, params_0.height_1, &(box_1));
    if(!_S112)
    {
        return;
    }
    var py_3 : i32 = box_1.y;
    for(;;)
    {
        if(py_3 <= (box_1.w))
        {
        }
        else
        {
            break;
        }
        var px_3 : i32 = box_1.x;
        for(;;)
        {
            if(px_3 <= (box_1.z))
            {
            }
            else
            {
                break;
            }
            var h_4 : RoundHit_0;
            var _S113 : bool = roundHit_0(params_0.shape_0, p_3, mat4x4<f32>(params_0.clipToModel_0.data_0[i32(0)][i32(0)], params_0.clipToModel_0.data_0[i32(1)][i32(0)], params_0.clipToModel_0.data_0[i32(2)][i32(0)], params_0.clipToModel_0.data_0[i32(3)][i32(0)], params_0.clipToModel_0.data_0[i32(0)][i32(1)], params_0.clipToModel_0.data_0[i32(1)][i32(1)], params_0.clipToModel_0.data_0[i32(2)][i32(1)], params_0.clipToModel_0.data_0[i32(3)][i32(1)], params_0.clipToModel_0.data_0[i32(0)][i32(2)], params_0.clipToModel_0.data_0[i32(1)][i32(2)], params_0.clipToModel_0.data_0[i32(2)][i32(2)], params_0.clipToModel_0.data_0[i32(3)][i32(2)], params_0.clipToModel_0.data_0[i32(0)][i32(3)], params_0.clipToModel_0.data_0[i32(1)][i32(3)], params_0.clipToModel_0.data_0[i32(2)][i32(3)], params_0.clipToModel_0.data_0[i32(3)][i32(3)]), mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]), params_0.width_1, params_0.height_1, px_3, py_3, &(h_4));
            if(!_S113)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var source_5 : PBRSource_0 = PBRSource_x24init_0(mix(p_3.c0_0, p_3.c1_0, vec4<f32>(h_4.u_0)));
            var f_19 : FragmentContext_0 = pbr_roundFragment_0(h_4, idx_0, px_3, py_3);
            var s_21 : SurfaceSample_0;
            var depth_8 : f32;
            var _S114 : bool = pbr_fragmentDepth_0(source_5, &(f_19), &(s_21), &(depth_8));
            if(!_S114)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var pixIdx_0 : u32 = u32(py_3) * params_0.width_1 + u32(px_3);
            if(depthPass_0)
            {
                var _S115 : u32 = atomicMin(&(depthBufI_0[pixIdx_0]), depthToU32_0(depth_8));
                px_3 = px_3 + i32(1);
                continue;
            }
            var _S116 : u32 = depthToU32_0(depth_8);
            var _S117 : u32 = atomicLoad(&(depthBufI_0[pixIdx_0]));
            if(_S116 > (_S117 + u32(256)))
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var _S118 : bool = surfaceShade_0(source_5, &(f_19), s_21);
            if(!_S118)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            colorBuf_0[pixIdx_0] = f_19.color_0;
            px_3 = px_3 + i32(1);
        }
        py_3 = py_3 + i32(1);
    }
    return;
}

fn VertexSample_x24init_0( position_7 : vec3<f32>,  normal_5 : vec3<f32>,  tangent_3 : vec3<f32>,  uv_7 : vec2<f32>,  color_9 : vec4<f32>,  pointId_3 : u32,  cellId_7 : u32,  primitiveId_7 : u32,  modelToClip_3 : mat4x4<f32>) -> VertexSample_0
{
    var _S119 : VertexSample_0;
    _S119.position_2 = position_7;
    _S119.normal_1 = normal_5;
    _S119.tangent_1 = tangent_3;
    _S119.uv_3 = uv_7;
    _S119.color_3 = color_9;
    _S119.pointId_1 = pointId_3;
    _S119.cellId_3 = cellId_7;
    _S119.primitiveId_3 = primitiveId_7;
    _S119.modelToClip_1 = modelToClip_3;
    return _S119;
}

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

fn ScreenTriangle_x24init_0( s0_1 : vec3<f32>,  s1_1 : vec3<f32>,  s2_1 : vec3<f32>,  ndc0_1 : vec3<f32>,  ndc1_1 : vec3<f32>,  ndc2_1 : vec3<f32>,  area_1 : f32,  minX_1 : f32,  maxX_1 : f32,  minY_1 : f32,  maxY_1 : f32) -> ScreenTriangle_0
{
    var _S120 : ScreenTriangle_0;
    _S120.s0_0 = s0_1;
    _S120.s1_0 = s1_1;
    _S120.s2_0 = s2_1;
    _S120.ndc0_0 = ndc0_1;
    _S120.ndc1_0 = ndc1_1;
    _S120.ndc2_0 = ndc2_1;
    _S120.area_0 = area_1;
    _S120.minX_0 = minX_1;
    _S120.maxX_0 = maxX_1;
    _S120.minY_0 = minY_1;
    _S120.maxY_0 = maxY_1;
    return _S120;
}

struct PBRTriangle_0
{
     v0_0 : VertexSample_0,
     v1_0 : VertexSample_0,
     v2_0 : VertexSample_0,
     t_5 : ScreenTriangle_0,
     opposite_0 : vec4<f32>,
     id_1 : u32,
};

fn PBRTriangle_x24init_0( v0_1 : VertexSample_0,  v1_1 : VertexSample_0,  v2_1 : VertexSample_0,  t_6 : ScreenTriangle_0,  opposite_1 : vec4<f32>,  id_2 : u32) -> PBRTriangle_0
{
    var _S121 : PBRTriangle_0;
    _S121.v0_0 = v0_1;
    _S121.v1_0 = v1_1;
    _S121.v2_0 = v2_1;
    _S121.t_5 = t_6;
    _S121.opposite_0 = opposite_1;
    _S121.id_1 = id_2;
    return _S121;
}

fn pbr_primitiveOf_0( triIdx_0 : u32) -> u32
{
    var _S122 : u32;
    if((params_0.quads_0) != u32(0))
    {
        _S122 = (triIdx_0 >> (u32(1)));
    }
    else
    {
        _S122 = triIdx_0;
    }
    return _S122;
}

fn pbr_triangleIndices_0( triIdx_1 : u32) -> vec3<u32>
{
    var _S123 : u32 = triIdx_1 * u32(3);
    return vec3<u32>(indices_0[_S123], indices_0[_S123 + u32(1)], indices_0[_S123 + u32(2)]);
}

fn pbr_getPos_0( i_9 : u32) -> vec3<f32>
{
    var _S124 : u32 = i_9 * u32(3);
    return vec3<f32>(positions_0[_S124], positions_0[_S124 + u32(1)], positions_0[_S124 + u32(2)]);
}

fn pbr_getNorm_0( i_10 : u32) -> vec3<f32>
{
    var _S125 : u32 = i_10 * u32(3);
    return vec3<f32>(normals_0[_S125], normals_0[_S125 + u32(1)], normals_0[_S125 + u32(2)]);
}

fn pbr_fetchVertex_0( triIdx_2 : u32,  idx_1 : u32,  c_6 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S126 : vec3<f32> = vec3<f32>(0.0f);
    var v_7 : VertexSample_0 = VertexSample_x24init_0(_S126, vec3<f32>(0.0f, 0.0f, 1.0f), _S126, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    v_7.position_2 = pbr_getPos_0(idx_1);
    if((params_0.hasNormals_0) != u32(0))
    {
        v_7.normal_1 = pbr_getNorm_0(idx_1);
    }
    if((params_0.hasColors_0) != u32(0))
    {
        var _S127 : u32;
        if((params_0.hasColors_0) == u32(2))
        {
            _S127 = triIdx_2;
        }
        else
        {
            _S127 = idx_1;
        }
        v_7.color_3 = pbr_getColor_0(_S127);
    }
    v_7.pointId_1 = idx_1;
    var _S128 : u32 = pbr_primitiveOf_0(triIdx_2);
    v_7.cellId_3 = _S128;
    v_7.primitiveId_3 = _S128;
    v_7.modelToClip_1 = mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]);
    var _S129 : VertexSample_0 = shadeVertex_0(v_7, &((*c_6)));
    return _S129;
}

fn edgeFunction_0( a_2 : vec2<f32>,  b_2 : vec2<f32>,  c_7 : vec2<f32>) -> f32
{
    var _S130 : f32 = a_2.x;
    var _S131 : f32 = b_2.x;
    var swap_0 : bool;
    if(_S130 > _S131)
    {
        swap_0 = true;
    }
    else
    {
        if(_S130 == _S131)
        {
            swap_0 = (a_2.y) > (b_2.y);
        }
        else
        {
            swap_0 = false;
        }
    }
    var p_4 : vec2<f32>;
    if(swap_0)
    {
        p_4 = b_2;
    }
    else
    {
        p_4 = a_2;
    }
    var q_1 : vec2<f32>;
    if(swap_0)
    {
        q_1 = a_2;
    }
    else
    {
        q_1 = b_2;
    }
    var _S132 : f32 = p_4.x;
    var _S133 : f32 = p_4.y;
    var e_0 : f32 = (c_7.x - _S132) * (q_1.y - _S133) - (c_7.y - _S133) * (q_1.x - _S132);
    var _S134 : f32;
    if(swap_0)
    {
        _S134 = - e_0;
    }
    else
    {
        _S134 = e_0;
    }
    return _S134;
}

fn setupScreenTriangleClip_0( c0_2 : vec4<f32>,  c1_2 : vec4<f32>,  c2_0 : vec4<f32>,  width_5 : u32,  height_5 : u32,  t_7 : ptr<function, ScreenTriangle_0>) -> bool
{
    var _S135 : vec3<f32> = vec3<f32>(0.0f);
    (*t_7) = ScreenTriangle_x24init_0(_S135, _S135, _S135, _S135, _S135, _S135, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    var _S136 : f32 = c0_2.w;
    var _S137 : bool;
    if(_S136 <= 0.0f)
    {
        _S137 = true;
    }
    else
    {
        _S137 = (c1_2.w) <= 0.0f;
    }
    if(_S137)
    {
        _S137 = true;
    }
    else
    {
        _S137 = (c2_0.w) <= 0.0f;
    }
    if(_S137)
    {
        return false;
    }
    var _S138 : vec3<f32> = c0_2.xyz / vec3<f32>(_S136);
    (*t_7).ndc0_0 = _S138;
    var _S139 : vec3<f32> = c1_2.xyz / vec3<f32>(c1_2.w);
    (*t_7).ndc1_0 = _S139;
    var _S140 : vec3<f32> = c2_0.xyz / vec3<f32>(c2_0.w);
    (*t_7).ndc2_0 = _S140;
    var W_1 : f32 = f32(width_5);
    var H_2 : f32 = f32(height_5);
    var _S141 : f32 = (_S138.x * 0.5f + 0.5f) * W_1;
    var _S142 : f32 = (1.0f - (_S138.y * 0.5f + 0.5f)) * H_2;
    (*t_7).s0_0 = vec3<f32>(_S141, _S142, _S138.z);
    var _S143 : f32 = (_S139.x * 0.5f + 0.5f) * W_1;
    var _S144 : f32 = (1.0f - (_S139.y * 0.5f + 0.5f)) * H_2;
    (*t_7).s1_0 = vec3<f32>(_S143, _S144, _S139.z);
    var _S145 : f32 = (_S140.x * 0.5f + 0.5f) * W_1;
    var _S146 : f32 = (1.0f - (_S140.y * 0.5f + 0.5f)) * H_2;
    (*t_7).s2_0 = vec3<f32>(_S145, _S146, _S140.z);
    (*t_7).minX_0 = max(0.0f, min(min(_S141, _S143), _S145));
    (*t_7).maxX_0 = min(W_1 - 1.0f, max(max(_S141, _S143), _S145));
    (*t_7).minY_0 = max(0.0f, min(min(_S142, _S144), _S146));
    (*t_7).maxY_0 = min(H_2 - 1.0f, max(max(_S142, _S144), _S146));
    var _S147 : f32 = edgeFunction_0(vec2<f32>(_S141, _S142), vec2<f32>(_S143, _S144), vec2<f32>(_S145, _S146));
    (*t_7).area_0 = _S147;
    return (abs(_S147)) >= 9.99999997475242708e-07f;
}

fn pbr_setupTriangle_0( triIdx_3 : u32,  r_3 : ptr<function, PBRTriangle_0>) -> bool
{
    var _S148 : vec3<f32> = vec3<f32>(0.0f);
    var _S149 : VertexSample_0 = VertexSample_x24init_0(_S148, vec3<f32>(0.0f, 0.0f, 1.0f), _S148, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    (*r_3) = PBRTriangle_x24init_0(_S149, _S149, _S149, ScreenTriangle_x24init_0(_S148, _S148, _S148, _S148, _S148, _S148, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f), vec4<f32>(0.0f), u32(0));
    (*r_3).id_1 = pbr_primitiveOf_0(triIdx_3);
    var i_11 : vec3<u32> = pbr_triangleIndices_0(triIdx_3);
    var c3_0 : VertexContext_0;
    var c0_3 : VertexContext_0;
    var _S150 : VertexSample_0 = pbr_fetchVertex_0(triIdx_3, i_11.x, &(c0_3));
    (*r_3).v0_0 = _S150;
    var c1_3 : VertexContext_0;
    var _S151 : VertexSample_0 = pbr_fetchVertex_0(triIdx_3, i_11.y, &(c1_3));
    (*r_3).v1_0 = _S151;
    var c2_1 : VertexContext_0;
    var _S152 : VertexSample_0 = pbr_fetchVertex_0(triIdx_3, i_11.z, &(c2_1));
    (*r_3).v2_0 = _S152;
    if((params_0.quads_0) != u32(0))
    {
        (*r_3).opposite_0 = pbr_fetchVertex_0(triIdx_3, indices_0[((triIdx_3 ^ (u32(1)))) * u32(3)], &(c3_0)).color_3;
    }
    var _S153 : vec4<f32> = projectVertex_0(&(c0_3), (((c0_3.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S154 : vec4<f32> = projectVertex_0(&(c1_3), (((c1_3.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S155 : vec4<f32> = projectVertex_0(&(c2_1), (((c2_1.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S156 : ScreenTriangle_0 = (*r_3).t_5;
    var _S157 : bool = setupScreenTriangleClip_0(_S153, _S154, _S155, params_0.width_1, params_0.height_1, &(_S156));
    (*r_3).t_5 = _S156;
    return _S157;
}

fn barycentric_0( t_8 : ScreenTriangle_0,  px_4 : i32,  py_4 : i32) -> vec3<f32>
{
    var p_5 : vec2<f32> = vec2<f32>(f32(px_4) + 0.5f, f32(py_4) + 0.5f);
    var _S158 : vec2<f32> = t_8.s1_0.xy;
    var _S159 : vec2<f32> = t_8.s2_0.xy;
    var _S160 : vec2<f32> = t_8.s0_0.xy;
    return vec3<f32>(edgeFunction_0(_S158, _S159, p_5) / t_8.area_0, edgeFunction_0(_S159, _S160, p_5) / t_8.area_0, edgeFunction_0(_S160, _S158, p_5) / t_8.area_0);
}

fn covered_1( w_1 : vec3<f32>) -> bool
{
    var _S161 : bool;
    if((w_1.x) >= 0.0f)
    {
        _S161 = (w_1.y) >= 0.0f;
    }
    else
    {
        _S161 = false;
    }
    if(_S161)
    {
        _S161 = (w_1.z) >= 0.0f;
    }
    else
    {
        _S161 = false;
    }
    return _S161;
}

fn pbr_triangleColor_0( r_4 : PBRTriangle_0,  w_2 : vec3<f32>) -> vec4<f32>
{
    var _S162 : f32 = w_2.y;
    var _S163 : f32 = w_2.z;
    var vc_1 : vec4<f32> = r_4.v0_0.color_3 * vec4<f32>(w_2.x) + r_4.v1_0.color_3 * vec4<f32>(_S162) + r_4.v2_0.color_3 * vec4<f32>(_S163);
    var vc_2 : vec4<f32>;
    if((params_0.quads_0) != u32(0))
    {
        vc_2 = vc_1 + vec4<f32>((_S162 * _S163)) * (r_4.v0_0.color_3 - r_4.v1_0.color_3 + r_4.opposite_0 - r_4.v2_0.color_3);
    }
    else
    {
        vc_2 = vc_1;
    }
    return vc_2;
}

fn interpolateDepth_0( t_9 : ScreenTriangle_0,  w_3 : vec3<f32>) -> f32
{
    return w_3.x * t_9.s0_0.z + w_3.y * t_9.s1_0.z + w_3.z * t_9.s2_0.z;
}

fn pbr_fragment_0( r_5 : PBRTriangle_0,  w_4 : vec3<f32>,  px_5 : i32,  py_5 : i32,  depth_9 : f32) -> FragmentContext_0
{
    const _S164 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S165 : vec3<f32> = vec3<f32>(0.0f);
    var f_20 : FragmentContext_0 = FragmentContext_x24init_0(_S164, vec3<f32>(0.0f, 0.0f, 1.0f), _S165, vec2<f32>(0.0f), _S165, vec3<f32>(1.0f), _S165, 1.0f, 1.0f, _S164, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), true);
    var _S166 : f32 = w_4.x;
    var _S167 : vec3<f32> = vec3<f32>(_S166);
    var _S168 : f32 = w_4.y;
    var _S169 : vec3<f32> = vec3<f32>(_S168);
    var _S170 : f32 = w_4.z;
    var _S171 : vec3<f32> = vec3<f32>(_S170);
    f_20.positionVC_0 = vec4<f32>(r_5.v0_0.position_2 * _S167 + r_5.v1_0.position_2 * _S169 + r_5.v2_0.position_2 * _S171, 1.0f);
    if((params_0.hasNormals_0) != u32(0))
    {
        f_20.normalVC_0 = normalize(r_5.v0_0.normal_1 * _S167 + r_5.v1_0.normal_1 * _S169 + r_5.v2_0.normal_1 * _S171);
    }
    else
    {
        f_20.normalVC_0 = normalize(cross(r_5.v1_0.position_2 - r_5.v0_0.position_2, r_5.v2_0.position_2 - r_5.v0_0.position_2));
    }
    f_20.uv_0 = r_5.v0_0.uv_3 * vec2<f32>(_S166) + r_5.v1_0.uv_3 * vec2<f32>(_S168) + r_5.v2_0.uv_3 * vec2<f32>(_S170);
    f_20.fragCoord_0 = vec4<f32>(f32(px_5) + 0.5f, f32(py_5) + 0.5f, depth_9, 1.0f);
    f_20.depth_1 = depth_9;
    f_20.primitiveId_0 = r_5.id_1;
    f_20.cellId_0 = r_5.id_1;
    f_20.frontFacing_0 = (r_5.t_5.area_0) < 0.0f;
    return f_20;
}

@compute
@workgroup_size(256, 1, 1)
fn pbr_depth_main(@builtin(global_invocation_id) gid_0 : vec3<u32>)
{
    if((params_0.shape_0) != u32(0))
    {
        pbr_roundPass_0(gid_0.x, true);
        return;
    }
    var triIdx_4 : u32 = gid_0.x;
    if(triIdx_4 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var r_6 : PBRTriangle_0;
    var _S172 : bool = pbr_setupTriangle_0(triIdx_4, &(r_6));
    if(!_S172)
    {
        return;
    }
    var py_6 : i32 = i32(r_6.t_5.minY_0);
    for(;;)
    {
        if(py_6 <= i32(r_6.t_5.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_6 : i32 = i32(r_6.t_5.minX_0);
        for(;;)
        {
            if(px_6 <= i32(r_6.t_5.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_5 : vec3<f32> = barycentric_0(r_6.t_5, px_6, py_6);
            if(!covered_1(w_5))
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var source_6 : PBRSource_0 = PBRSource_x24init_0(pbr_triangleColor_0(r_6, w_5));
            var f_21 : FragmentContext_0 = pbr_fragment_0(r_6, w_5, px_6, py_6, interpolateDepth_0(r_6.t_5, w_5));
            var s_22 : SurfaceSample_0;
            var depth_10 : f32;
            var _S173 : bool = pbr_fragmentDepth_1(source_6, &(f_21), &(s_22), &(depth_10));
            if(!_S173)
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var _S174 : u32 = atomicMin(&(depthBufI_0[u32(py_6) * params_0.width_1 + u32(px_6)]), depthToU32_0(depth_10));
            px_6 = px_6 + i32(1);
        }
        py_6 = py_6 + i32(1);
    }
    return;
}

@compute
@workgroup_size(256, 1, 1)
fn pbr_main(@builtin(global_invocation_id) gid_1 : vec3<u32>)
{
    if((params_0.shape_0) != u32(0))
    {
        pbr_roundPass_0(gid_1.x, false);
        return;
    }
    var triIdx_5 : u32 = gid_1.x;
    if(triIdx_5 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var r_7 : PBRTriangle_0;
    var _S175 : bool = pbr_setupTriangle_0(triIdx_5, &(r_7));
    if(!_S175)
    {
        return;
    }
    var py_7 : i32 = i32(r_7.t_5.minY_0);
    for(;;)
    {
        if(py_7 <= i32(r_7.t_5.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_7 : i32 = i32(r_7.t_5.minX_0);
        for(;;)
        {
            if(px_7 <= i32(r_7.t_5.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_6 : vec3<f32> = barycentric_0(r_7.t_5, px_7, py_7);
            if(!covered_1(w_6))
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            var source_7 : PBRSource_0 = PBRSource_x24init_0(pbr_triangleColor_0(r_7, w_6));
            var f_22 : FragmentContext_0 = pbr_fragment_0(r_7, w_6, px_7, py_7, interpolateDepth_0(r_7.t_5, w_6));
            var s_23 : SurfaceSample_0;
            var depth_11 : f32;
            var _S176 : bool = pbr_fragmentDepth_1(source_7, &(f_22), &(s_23), &(depth_11));
            if(!_S176)
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            var pixIdx_1 : u32 = u32(py_7) * params_0.width_1 + u32(px_7);
            var _S177 : u32 = depthToU32_0(depth_11);
            var _S178 : u32 = atomicLoad(&(depthBufI_0[pixIdx_1]));
            if(_S177 > (_S178 + u32(256)))
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            var _S179 : bool = surfaceShade_1(source_7, &(f_22), s_23);
            if(!_S179)
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            colorBuf_0[pixIdx_1] = f_22.color_0;
            px_7 = px_7 + i32(1);
        }
        py_7 = py_7 + i32(1);
    }
    return;
}


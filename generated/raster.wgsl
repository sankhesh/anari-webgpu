// Generated from shaders/raster.slang with its default specializations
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

struct RasterUniforms_std140_0
{
    @align(16) mvp_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) modelView_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) normalMatrix_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) projection_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) clipToModel_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) materialColor_0 : vec4<f32>,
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

@binding(2) @group(0) var<uniform> params_0 : RasterUniforms_std140_0;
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

struct RasterSource_0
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
     baseColor_0 : vec3<f32>,
     opacity_1 : f32,
     metallic_0 : f32,
     roughness_0 : f32,
     emissive_0 : vec3<f32>,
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

fn ISurfaceSource_depthx24defaultImpl_0( this_0 : RasterSource_0,  f_6 : FragmentContext_0,  s_0 : SurfaceSample_0) -> f32
{
    return f_6.depth_1;
}

fn rsqrt_0( x_0 : f32) -> f32
{
    return 1.0f / sqrt(x_0);
}

fn ISurfaceSource_geometryx24defaultImpl_0( this_1 : RasterSource_0,  f_7 : ptr<function, FragmentContext_0>)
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
     baseColor_1 : vec3<f32>,
     opacity_2 : f32,
     metallic_1 : f32,
     roughness_1 : f32,
     emissive_1 : vec3<f32>,
     ambientColor_2 : vec3<f32>,
     specularColor_2 : vec3<f32>,
     specularPower_2 : f32,
};

fn MaterialSample_x24init_0( baseColor_2 : vec3<f32>,  opacity_3 : f32,  metallic_2 : f32,  roughness_2 : f32,  emissive_2 : vec3<f32>,  ambientColor_3 : vec3<f32>,  specularColor_3 : vec3<f32>,  specularPower_3 : f32) -> MaterialSample_0
{
    var _S5 : MaterialSample_0;
    _S5.baseColor_1 = baseColor_2;
    _S5.opacity_2 = opacity_3;
    _S5.metallic_1 = metallic_2;
    _S5.roughness_1 = roughness_2;
    _S5.emissive_1 = emissive_2;
    _S5.ambientColor_2 = ambientColor_3;
    _S5.specularColor_2 = specularColor_3;
    _S5.specularPower_2 = specularPower_3;
    return _S5;
}

fn HostDrivenMaterial_evaluate_0( s_2 : SurfaceSample_0) -> MaterialSample_0
{
    var _S6 : vec3<f32> = vec3<f32>(0.0f);
    var m_0 : MaterialSample_0 = MaterialSample_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S6, _S6, _S6, 1.0f);
    m_0.baseColor_1 = s_2.host_0.baseColor_0;
    m_0.opacity_2 = s_2.host_0.opacity_1;
    m_0.metallic_1 = s_2.host_0.metallic_0;
    m_0.roughness_1 = s_2.host_0.roughness_0;
    m_0.emissive_1 = s_2.host_0.emissive_0;
    m_0.ambientColor_2 = s_2.host_0.ambientColor_1;
    m_0.specularColor_2 = s_2.host_0.specularColor_1;
    m_0.specularPower_2 = s_2.host_0.specularPower_1;
    return m_0;
}

fn RasterSource_lightCount_0( this_2 : RasterSource_0,  s_3 : SurfaceSample_0) -> u32
{
    return params_0.numLights_0;
}

fn RasterSource_ambientRadiance_0( this_3 : RasterSource_0,  s_4 : SurfaceSample_0) -> vec3<f32>
{
    return vec3<f32>(params_0.ambientRadiance_0);
}

fn LambertLighting_ambient_0( m_1 : MaterialSample_0,  s_5 : SurfaceSample_0,  ambientRadiance_1 : vec3<f32>) -> vec3<f32>
{
    return m_1.baseColor_1 * ambientRadiance_1;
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

fn RasterSource_light_0( this_4 : RasterSource_0,  i_0 : u32,  s_6 : SurfaceSample_0) -> LightSample_0
{
    var light_0 : LightSample_0 = LightSample_x24init_0(vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(3.14159274101257324f));
    var _S12 : SceneLight_std140_0 = sceneLights_0.lights_0.data_1[i_0];
    var _S13 : vec3<f32> = light_0.direction_1;
    var _S14 : vec3<f32> = lightIrradiance_0(&(_S12), s_6.position_1, &(_S13));
    light_0.direction_1 = _S13;
    light_0.irradiance_0 = _S14;
    return light_0;
}

fn LambertLighting_direct_0( m_2 : MaterialSample_0,  s_7 : SurfaceSample_0,  light_1 : LightSample_0) -> vec3<f32>
{
    return m_2.baseColor_1 / vec3<f32>(3.14159274101257324f) * light_1.irradiance_0 * vec3<f32>(max(dot(s_7.normal_0, light_1.direction_1), 0.0f));
}

fn LambertLighting_resolve_0( radiance_0 : vec3<f32>,  m_3 : MaterialSample_0) -> vec3<f32>
{
    return min(radiance_0, m_3.baseColor_1);
}

fn RasterSource_opacity_0( this_5 : RasterSource_0,  m_4 : MaterialSample_0,  color_5 : ptr<function, vec4<f32>>) -> bool
{
    if((params_0.alphaMode_0) == u32(2))
    {
        if((m_4.opacity_2) < (params_0.alphaCutoff_0))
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

fn StandardOutput_finish_0( color_6 : vec4<f32>,  m_5 : MaterialSample_0,  s_8 : SurfaceSample_0) -> vec4<f32>
{
    return color_6;
}

fn surfaceShade_0( source_0 : RasterSource_0,  f_8 : ptr<function, FragmentContext_0>,  s_9 : SurfaceSample_0) -> bool
{
    var _S15 : SurfaceSample_0 = s_9;
    _S15.normal_0 = GeometricNormal_normal_0(s_9);
    var _S16 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S15);
    var lights_1 : u32 = RasterSource_lightCount_0(source_0, _S15);
    if(lights_1 == u32(0))
    {
        (*f_8).color_0 = vec4<f32>(_S16.ambientColor_2 + _S16.baseColor_1, _S16.opacity_2);
    }
    else
    {
        var _S17 : vec3<f32> = LambertLighting_ambient_0(_S16, _S15, RasterSource_ambientRadiance_0(source_0, _S15));
        var i_1 : u32 = u32(0);
        var radiance_1 : vec3<f32> = _S17;
        for(;;)
        {
            if(i_1 < lights_1)
            {
            }
            else
            {
                break;
            }
            var radiance_2 : vec3<f32> = radiance_1 + LambertLighting_direct_0(_S16, _S15, RasterSource_light_0(source_0, i_1, _S15));
            i_1 = i_1 + u32(1);
            radiance_1 = radiance_2;
        }
        (*f_8).color_0 = vec4<f32>(LambertLighting_resolve_0(radiance_1, _S16) + _S16.emissive_1, _S16.opacity_2);
    }
    var _S18 : vec4<f32> = (*f_8).color_0;
    var opaque_0 : bool = RasterSource_opacity_0(source_0, _S16, &(_S18));
    (*f_8).color_0 = _S18;
    IShaderHooks_litx24defaultImpl_0(&((*f_8)));
    (*f_8).color_0 = StandardOutput_finish_0((*f_8).color_0, _S16, _S15);
    IShaderHooks_outputx24defaultImpl_1(&((*f_8)));
    return opaque_0;
}

fn surfaceShade_1( source_1 : RasterSource_0,  f_9 : ptr<function, FragmentContext_0>,  s_10 : SurfaceSample_0) -> bool
{
    var _S19 : SurfaceSample_0 = s_10;
    _S19.normal_0 = GeometricNormal_normal_0(s_10);
    var _S20 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S19);
    var lights_2 : u32 = RasterSource_lightCount_0(source_1, _S19);
    if(lights_2 == u32(0))
    {
        (*f_9).color_0 = vec4<f32>(_S20.ambientColor_2 + _S20.baseColor_1, _S20.opacity_2);
    }
    else
    {
        var _S21 : vec3<f32> = LambertLighting_ambient_0(_S20, _S19, RasterSource_ambientRadiance_0(source_1, _S19));
        var i_2 : u32 = u32(0);
        var radiance_3 : vec3<f32> = _S21;
        for(;;)
        {
            if(i_2 < lights_2)
            {
            }
            else
            {
                break;
            }
            var radiance_4 : vec3<f32> = radiance_3 + LambertLighting_direct_0(_S20, _S19, RasterSource_light_0(source_1, i_2, _S19));
            i_2 = i_2 + u32(1);
            radiance_3 = radiance_4;
        }
        (*f_9).color_0 = vec4<f32>(LambertLighting_resolve_0(radiance_3, _S20) + _S20.emissive_1, _S20.opacity_2);
    }
    var _S22 : vec4<f32> = (*f_9).color_0;
    var opaque_1 : bool = RasterSource_opacity_0(source_1, _S20, &(_S22));
    (*f_9).color_0 = _S22;
    IShaderHooks_litx24defaultImpl_0(&((*f_9)));
    (*f_9).color_0 = StandardOutput_finish_0((*f_9).color_0, _S20, _S19);
    IShaderHooks_outputx24defaultImpl_1(&((*f_9)));
    return opaque_1;
}

fn outputDepth_0( f_10 : FragmentContext_0) -> f32
{
    var _S23 : FragmentContext_0 = f_10;
    IShaderHooks_outputx24defaultImpl_0(&(_S23));
    return _S23.depth_1;
}

fn wrapIndex_0( i_3 : i32,  size_0 : i32,  mode_0 : u32) -> i32
{
    if(mode_0 == u32(1))
    {
        var _S24 : i32 = i_3 % size_0;
        var _S25 : i32 = (_S24 + size_0) % size_0;
        return _S25;
    }
    if(mode_0 == u32(2))
    {
        var _S26 : i32;
        if(i_3 < i32(0))
        {
            _S26 = i32(1);
        }
        else
        {
            _S26 = i32(0);
        }
        var _S27 : i32 = i32(2) * size_0;
        var x_1 : i32 = abs(i_3 + _S26) % _S27;
        if(x_1 >= size_0)
        {
            _S26 = _S27 - x_1 - i32(1);
        }
        else
        {
            _S26 = x_1;
        }
        return _S26;
    }
    return clamp(i_3, i32(0), size_0 - i32(1));
}

fn Texels_texel_0( i_4 : u32) -> vec4<f32>
{
    return texels_0[i_4];
}

fn imageSlice_0( _S28 : i32,  _S29 : f32,  _S30 : f32) -> vec4<f32>
{
    var w_0 : i32 = i32(params_0.image_0.width_0);
    var h_0 : i32 = i32(params_0.image_0.height_0);
    var x0_0 : i32 = i32(floor(_S29));
    var y0_0 : i32 = i32(floor(_S30));
    var fx_0 : f32 = _S29 - f32(x0_0);
    var fy_0 : f32 = _S30 - f32(y0_0);
    var _S31 : u32 = params_0.image_0.wrap1_0;
    var xl_0 : i32 = wrapIndex_0(x0_0, w_0, params_0.image_0.wrap1_0);
    var xu_0 : i32 = wrapIndex_0(x0_0 + i32(1), w_0, _S31);
    var _S32 : u32 = params_0.image_0.wrap2_0;
    var yl_0 : i32 = wrapIndex_0(y0_0, h_0, params_0.image_0.wrap2_0);
    var yu_0 : i32 = wrapIndex_0(y0_0 + i32(1), h_0, _S32);
    var base_0 : i32 = _S28 * h_0;
    var _S33 : i32 = (base_0 + yl_0) * w_0;
    var _S34 : vec4<f32> = Texels_texel_0(u32(_S33 + xl_0));
    var _S35 : i32 = (base_0 + yu_0) * w_0;
    var _S36 : vec4<f32> = Texels_texel_0(u32(_S35 + xl_0));
    var _S37 : vec4<f32> = Texels_texel_0(u32(_S33 + xu_0));
    var _S38 : vec4<f32> = Texels_texel_0(u32(_S35 + xu_0));
    if((params_0.image_0.linearFilter_0) != u32(0))
    {
        var _S39 : vec4<f32> = vec4<f32>(fy_0);
        return mix(mix(_S34, _S36, _S39), mix(_S37, _S38, _S39), vec4<f32>(fx_0));
    }
    var _S40 : vec4<f32>;
    if(fx_0 < 0.5f)
    {
        if(fy_0 < 0.5f)
        {
            _S40 = _S34;
        }
        else
        {
            _S40 = _S36;
        }
    }
    else
    {
        if(fy_0 < 0.5f)
        {
            _S40 = _S37;
        }
        else
        {
            _S40 = _S38;
        }
    }
    return _S40;
}

fn sampleImage_0( _S41 : vec4<f32>) -> vec4<f32>
{
    var a_0 : vec4<f32> = (((_S41) * (mat4x4<f32>(params_0.image_0.inTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.inOffset_0;
    var x_2 : f32;
    if((params_0.image_0.wrap1_0) == u32(1))
    {
        var _S42 : f32 = a_0.x;
        x_2 = _S42 - floor(_S42);
    }
    else
    {
        x_2 = a_0.x;
    }
    var y_0 : f32;
    if((params_0.image_0.wrap2_0) == u32(1))
    {
        var _S43 : f32 = a_0.y;
        y_0 = _S43 - floor(_S43);
    }
    else
    {
        y_0 = a_0.y;
    }
    var _S44 : u32 = params_0.image_0.wrap3_0;
    var z_0 : f32;
    if((params_0.image_0.wrap3_0) == u32(1))
    {
        var _S45 : f32 = a_0.z;
        z_0 = _S45 - floor(_S45);
    }
    else
    {
        z_0 = a_0.z;
    }
    var _S46 : f32 = f32(params_0.image_0.width_0);
    var lx_0 : f32 = (x_2 - 0.5f / _S46) * _S46;
    var _S47 : f32 = f32(params_0.image_0.height_0);
    var ly_0 : f32 = (y_0 - 0.5f / _S47) * _S47;
    var _S48 : f32 = f32(params_0.image_0.depth_0);
    var lz_0 : f32 = (z_0 - 0.5f / _S48) * _S48;
    var d_0 : i32 = i32(params_0.image_0.depth_0);
    var z0_0 : i32 = i32(floor(lz_0));
    var fz_0 : f32 = lz_0 - f32(z0_0);
    var _S49 : i32 = wrapIndex_0(z0_0, d_0, _S44);
    var _S50 : vec4<f32> = imageSlice_0(_S49, lx_0, ly_0);
    var v_6 : vec4<f32>;
    if(d_0 == i32(1))
    {
        v_6 = _S50;
    }
    else
    {
        var _S51 : i32 = wrapIndex_0(z0_0 + i32(1), d_0, _S44);
        var _S52 : vec4<f32> = imageSlice_0(_S51, lx_0, ly_0);
        if((params_0.image_0.linearFilter_0) != u32(0))
        {
            v_6 = mix(_S50, _S52, vec4<f32>(fz_0));
        }
        else
        {
            if(fz_0 < 0.5f)
            {
                v_6 = _S50;
            }
            else
            {
                v_6 = _S52;
            }
        }
    }
    return (((v_6) * (mat4x4<f32>(params_0.image_0.outTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.outOffset_0;
}

fn RasterSource_colors_0( this_6 : RasterSource_0,  f_11 : ptr<function, FragmentContext_0>)
{
    var color_7 : vec4<f32>;
    if((params_0.image_0.enabled_0) != u32(0))
    {
        var _S53 : vec4<f32> = sampleImage_0(this_6.color_2);
        color_7 = _S53;
    }
    else
    {
        color_7 = this_6.color_2;
    }
    var color_8 : vec4<f32> = color_7 * params_0.materialColor_0;
    (*f_11).diffuseColor_0 = color_8.xyz;
    (*f_11).opacity_0 = color_8.w;
    return;
}

fn CameraSample_x24init_0( shadingToClip_1 : mat4x4<f32>,  parallel_2 : bool) -> CameraSample_0
{
    var _S54 : CameraSample_0;
    _S54.shadingToClip_0 = shadingToClip_1;
    _S54.parallel_1 = parallel_2;
    return _S54;
}

fn HostMaterial_x24init_0( baseColor_3 : vec3<f32>,  opacity_4 : f32,  metallic_3 : f32,  roughness_3 : f32,  emissive_3 : vec3<f32>,  ambientColor_4 : vec3<f32>,  specularColor_4 : vec3<f32>,  specularPower_4 : f32) -> HostMaterial_0
{
    var _S55 : HostMaterial_0;
    _S55.baseColor_0 = baseColor_3;
    _S55.opacity_1 = opacity_4;
    _S55.metallic_0 = metallic_3;
    _S55.roughness_0 = roughness_3;
    _S55.emissive_0 = emissive_3;
    _S55.ambientColor_1 = ambientColor_4;
    _S55.specularColor_1 = specularColor_4;
    _S55.specularPower_1 = specularPower_4;
    return _S55;
}

fn SurfaceSample_x24init_0( position_4 : vec3<f32>,  normal_2 : vec3<f32>,  tangent_2 : vec3<f32>,  viewDir_1 : vec3<f32>,  uv_5 : vec2<f32>,  scalar_1 : f32,  fragCoord_2 : vec4<f32>,  primitiveId_5 : u32,  cellId_5 : u32,  frontFacing_2 : bool,  userData_1 : vec4<u32>,  camera_1 : CameraSample_0,  host_1 : HostMaterial_0) -> SurfaceSample_0
{
    var _S56 : SurfaceSample_0;
    _S56.position_1 = position_4;
    _S56.normal_0 = normal_2;
    _S56.tangent_0 = tangent_2;
    _S56.viewDir_0 = viewDir_1;
    _S56.uv_2 = uv_5;
    _S56.scalar_0 = scalar_1;
    _S56.fragCoord_1 = fragCoord_2;
    _S56.primitiveId_2 = primitiveId_5;
    _S56.cellId_2 = cellId_5;
    _S56.frontFacing_1 = frontFacing_2;
    _S56.userData_0 = userData_1;
    _S56.camera_0 = camera_1;
    _S56.host_0 = host_1;
    return _S56;
}

fn surfaceSample_0( f_12 : FragmentContext_0) -> SurfaceSample_0
{
    var _S57 : vec3<f32> = vec3<f32>(0.0f);
    const _S58 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    var s_11 : SurfaceSample_0 = SurfaceSample_x24init_0(_S57, _S58, _S57, _S58, vec2<f32>(0.0f), 0.0f, vec4<f32>(0.0f), u32(0), u32(0), true, vec4<u32>(u32(0)), CameraSample_x24init_0(mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), false), HostMaterial_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S57, _S57, _S57, 1.0f));
    var _S59 : vec3<f32> = f_12.positionVC_0.xyz;
    s_11.position_1 = _S59;
    s_11.normal_0 = f_12.normalVC_0;
    s_11.tangent_0 = f_12.tangentVC_0;
    s_11.viewDir_0 = normalize((vec3<f32>(0) - _S59));
    s_11.uv_2 = f_12.uv_0;
    s_11.fragCoord_1 = f_12.fragCoord_0;
    s_11.primitiveId_2 = f_12.primitiveId_0;
    s_11.cellId_2 = f_12.cellId_0;
    s_11.frontFacing_1 = f_12.frontFacing_0;
    s_11.host_0.baseColor_0 = f_12.diffuseColor_0;
    s_11.host_0.ambientColor_1 = f_12.ambientColor_0;
    s_11.host_0.specularColor_1 = f_12.specularColor_0;
    s_11.host_0.specularPower_1 = f_12.specularPower_0;
    s_11.host_0.opacity_1 = f_12.opacity_0;
    return s_11;
}

fn RasterSource_sample_0( this_7 : RasterSource_0,  f_13 : FragmentContext_0) -> SurfaceSample_0
{
    var s_12 : SurfaceSample_0 = surfaceSample_0(f_13);
    s_12.position_1 = (((vec4<f32>(f_13.positionVC_0.xyz, 1.0f)) * (mat4x4<f32>(params_0.modelView_0.data_0[i32(0)][i32(0)], params_0.modelView_0.data_0[i32(1)][i32(0)], params_0.modelView_0.data_0[i32(2)][i32(0)], params_0.modelView_0.data_0[i32(3)][i32(0)], params_0.modelView_0.data_0[i32(0)][i32(1)], params_0.modelView_0.data_0[i32(1)][i32(1)], params_0.modelView_0.data_0[i32(2)][i32(1)], params_0.modelView_0.data_0[i32(3)][i32(1)], params_0.modelView_0.data_0[i32(0)][i32(2)], params_0.modelView_0.data_0[i32(1)][i32(2)], params_0.modelView_0.data_0[i32(2)][i32(2)], params_0.modelView_0.data_0[i32(3)][i32(2)], params_0.modelView_0.data_0[i32(0)][i32(3)], params_0.modelView_0.data_0[i32(1)][i32(3)], params_0.modelView_0.data_0[i32(2)][i32(3)], params_0.modelView_0.data_0[i32(3)][i32(3)])))).xyz;
    s_12.normal_0 = normalize((((vec4<f32>(f_13.normalVC_0, 0.0f)) * (mat4x4<f32>(params_0.normalMatrix_0.data_0[i32(0)][i32(0)], params_0.normalMatrix_0.data_0[i32(1)][i32(0)], params_0.normalMatrix_0.data_0[i32(2)][i32(0)], params_0.normalMatrix_0.data_0[i32(3)][i32(0)], params_0.normalMatrix_0.data_0[i32(0)][i32(1)], params_0.normalMatrix_0.data_0[i32(1)][i32(1)], params_0.normalMatrix_0.data_0[i32(2)][i32(1)], params_0.normalMatrix_0.data_0[i32(3)][i32(1)], params_0.normalMatrix_0.data_0[i32(0)][i32(2)], params_0.normalMatrix_0.data_0[i32(1)][i32(2)], params_0.normalMatrix_0.data_0[i32(2)][i32(2)], params_0.normalMatrix_0.data_0[i32(3)][i32(2)], params_0.normalMatrix_0.data_0[i32(0)][i32(3)], params_0.normalMatrix_0.data_0[i32(1)][i32(3)], params_0.normalMatrix_0.data_0[i32(2)][i32(3)], params_0.normalMatrix_0.data_0[i32(3)][i32(3)])))).xyz);
    var _S60 : vec3<f32>;
    if((params_0.parallel_0) != u32(0))
    {
        _S60 = vec3<f32>(0.0f, 0.0f, 1.0f);
    }
    else
    {
        _S60 = normalize((vec3<f32>(0) - s_12.position_1));
    }
    s_12.viewDir_0 = _S60;
    s_12.camera_0.shadingToClip_0 = mat4x4<f32>(params_0.projection_0.data_0[i32(0)][i32(0)], params_0.projection_0.data_0[i32(1)][i32(0)], params_0.projection_0.data_0[i32(2)][i32(0)], params_0.projection_0.data_0[i32(3)][i32(0)], params_0.projection_0.data_0[i32(0)][i32(1)], params_0.projection_0.data_0[i32(1)][i32(1)], params_0.projection_0.data_0[i32(2)][i32(1)], params_0.projection_0.data_0[i32(3)][i32(1)], params_0.projection_0.data_0[i32(0)][i32(2)], params_0.projection_0.data_0[i32(1)][i32(2)], params_0.projection_0.data_0[i32(2)][i32(2)], params_0.projection_0.data_0[i32(3)][i32(2)], params_0.projection_0.data_0[i32(0)][i32(3)], params_0.projection_0.data_0[i32(1)][i32(3)], params_0.projection_0.data_0[i32(2)][i32(3)], params_0.projection_0.data_0[i32(3)][i32(3)]);
    s_12.camera_0.parallel_1 = (params_0.parallel_0) != u32(0);
    return s_12;
}

fn StandardOutput_keep_0( s_13 : SurfaceSample_0) -> bool
{
    return true;
}

fn StandardOutput_depth_0( depth_2 : f32,  s_14 : SurfaceSample_0) -> f32
{
    return depth_2;
}

fn surfaceCoverage_0( source_2 : RasterSource_0,  f_14 : ptr<function, FragmentContext_0>,  s_15 : ptr<function, SurfaceSample_0>) -> bool
{
    var _S61 : bool = IShaderHooks_clipx24defaultImpl_0(&((*f_14)));
    RasterSource_colors_0(source_2, &((*f_14)));
    IShaderHooks_colorx24defaultImpl_0(&((*f_14)));
    ISurfaceSource_geometryx24defaultImpl_0(source_2, &((*f_14)));
    IShaderHooks_normalx24defaultImpl_0(&((*f_14)));
    var _S62 : SurfaceSample_0 = RasterSource_sample_0(source_2, (*f_14));
    (*s_15) = _S62;
    var covered_0 : bool;
    if(!StandardOutput_keep_0(_S62))
    {
        covered_0 = false;
    }
    else
    {
        covered_0 = _S61;
    }
    (*f_14).depth_1 = StandardOutput_depth_0(ISurfaceSource_depthx24defaultImpl_0(source_2, (*f_14), (*s_15)), (*s_15));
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
    var _S63 : RoundPrimitive_0;
    _S63.p0_0 = p0_1;
    _S63.r0_0 = r0_1;
    _S63.p1_0 = p1_1;
    _S63.r1_0 = r1_1;
    _S63.c0_0 = c0_1;
    _S63.c1_0 = c1_1;
    _S63.caps_0 = caps_1;
    return _S63;
}

fn getColor_0( i_5 : u32) -> vec4<f32>
{
    var _S64 : u32 = i_5 * u32(4);
    return vec4<f32>(colors_0[_S64], colors_0[_S64 + u32(1)], colors_0[_S64 + u32(2)], colors_0[_S64 + u32(3)]);
}

fn fetchRound_0( i_6 : u32) -> RoundPrimitive_0
{
    var _S65 : vec3<f32> = vec3<f32>(0.0f);
    var _S66 : vec4<f32> = vec4<f32>(1.0f);
    var p_0 : RoundPrimitive_0 = RoundPrimitive_x24init_0(_S65, 0.0f, _S65, 0.0f, _S66, _S66, u32(0));
    var _S67 : u32 = i_6 * u32(8);
    p_0.p0_0 = vec3<f32>(positions_0[_S67], positions_0[_S67 + u32(1)], positions_0[_S67 + u32(2)]);
    p_0.r0_0 = positions_0[_S67 + u32(3)];
    p_0.p1_0 = vec3<f32>(positions_0[_S67 + u32(4)], positions_0[_S67 + u32(5)], positions_0[_S67 + u32(6)]);
    p_0.r1_0 = positions_0[_S67 + u32(7)];
    if((params_0.hasColors_0) != u32(0))
    {
        var _S68 : u32 = i_6 * u32(2);
        p_0.c0_0 = getColor_0(_S68);
        p_0.c1_0 = getColor_0(_S68 + u32(1));
    }
    p_0.caps_0 = indices_0[i_6];
    return p_0;
}

fn roundBounds_0( p_1 : RoundPrimitive_0,  mvp_1 : mat4x4<f32>,  width_2 : u32,  height_2 : u32,  box_0 : ptr<function, vec4<i32>>) -> bool
{
    var W_0 : f32 = f32(width_2);
    var H_0 : f32 = f32(height_2);
    var _S69 : vec3<f32> = vec3<f32>(p_1.r0_0);
    var _S70 : vec3<f32> = vec3<f32>(p_1.r1_0);
    var _S71 : vec3<f32> = min(p_1.p0_0 - _S69, p_1.p1_0 - _S70);
    var _S72 : vec3<f32> = max(p_1.p0_0 + _S69, p_1.p1_0 + _S70);
    var _S73 : vec2<f32> = vec2<f32>(W_0, H_0);
    const _S74 : vec2<f32> = vec2<f32>(-1.0f, -1.0f);
    var smin_0 : vec2<f32> = _S73;
    var smax_0 : vec2<f32> = _S74;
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
        var _S75 : f32;
        if(((i_7 & (u32(1)))) != u32(0))
        {
            _S75 = _S72.x;
        }
        else
        {
            _S75 = _S71.x;
        }
        var _S76 : f32;
        if(((i_7 & (u32(2)))) != u32(0))
        {
            _S76 = _S72.y;
        }
        else
        {
            _S76 = _S71.y;
        }
        var _S77 : f32;
        if(((i_7 & (u32(4)))) != u32(0))
        {
            _S77 = _S72.z;
        }
        else
        {
            _S77 = _S71.z;
        }
        var clip_0 : vec4<f32> = (((vec4<f32>(vec3<f32>(_S75, _S76, _S77), 1.0f)) * (mvp_1)));
        var _S78 : f32 = clip_0.w;
        if(_S78 <= 9.99999997475242708e-07f)
        {
            behind_0 = true;
            i_7 = i_7 + u32(1);
            continue;
        }
        var ndc_0 : vec2<f32> = clip_0.xy / vec2<f32>(_S78);
        var s_16 : vec2<f32> = vec2<f32>((ndc_0.x * 0.5f + 0.5f) * W_0, (1.0f - (ndc_0.y * 0.5f + 0.5f)) * H_0);
        var _S79 : vec2<f32> = max(smax_0, s_16);
        smin_0 = min(smin_0, s_16);
        smax_0 = _S79;
        i_7 = i_7 + u32(1);
    }
    if(behind_0)
    {
        smin_0 = vec2<f32>(0.0f, 0.0f);
        smax_0 = _S73;
    }
    var _S80 : i32 = i32(max(floor(smin_0.x), 0.0f));
    var _S81 : i32 = i32(min(smax_0.x, W_0 - 1.0f));
    (*box_0) = vec4<i32>(_S80, i32(max(floor(smin_0.y), 0.0f)), _S81, i32(min(smax_0.y, H_0 - 1.0f)));
    if(_S80 <= _S81)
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
    var _S82 : RoundHit_0;
    _S82.position_5 = position_6;
    _S82.normal_3 = normal_4;
    _S82.u_0 = u_1;
    _S82.depth_3 = depth_4;
    _S82.front_0 = front_1;
    return _S82;
}

fn pixelRay_0( clipToModel_1 : mat4x4<f32>,  width_3 : u32,  height_3 : u32,  px_0 : i32,  py_0 : i32,  origin_0 : ptr<function, vec3<f32>>,  dir_0 : ptr<function, vec3<f32>>,  tFar_0 : ptr<function, f32>)
{
    var ndc_1 : vec2<f32> = vec2<f32>((f32(px_0) + 0.5f) / f32(width_3) * 2.0f - 1.0f, 1.0f - (f32(py_0) + 0.5f) / f32(height_3) * 2.0f);
    var a_1 : vec4<f32> = (((vec4<f32>(ndc_1, 0.0f, 1.0f)) * (clipToModel_1)));
    var b_0 : vec4<f32> = (((vec4<f32>(ndc_1, 1.0f, 1.0f)) * (clipToModel_1)));
    var _S83 : vec3<f32> = a_1.xyz / vec3<f32>(a_1.w);
    (*origin_0) = _S83;
    var d_1 : vec3<f32> = b_0.xyz / vec3<f32>(b_0.w) - _S83;
    var _S84 : f32 = length(d_1);
    (*tFar_0) = _S84;
    (*dir_0) = d_1 / vec3<f32>(_S84);
    return;
}

fn intersectSphere_0( o_0 : vec3<f32>,  d_2 : vec3<f32>,  c_4 : vec3<f32>,  r_0 : f32,  u_2 : f32,  tBest_0 : ptr<function, f32>,  nBest_0 : ptr<function, vec3<f32>>,  uBest_0 : ptr<function, f32>)
{
    var f_15 : vec3<f32> = o_0 - c_4;
    var b_1 : f32 = - dot(f_15, d_2);
    var l_1 : vec3<f32> = f_15 + vec3<f32>(b_1) * d_2;
    var _S85 : f32 = r_0 * r_0;
    var disc_0 : f32 = _S85 - dot(l_1, l_1);
    var _S86 : bool;
    if(r_0 <= 0.0f)
    {
        _S86 = true;
    }
    else
    {
        _S86 = disc_0 < 0.0f;
    }
    if(_S86)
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
        t0_0 = (dot(f_15, f_15) - _S85) / q_0;
    }
    else
    {
        t0_0 = 0.0f;
    }
    var _S87 : f32 = min(t0_0, q_0);
    var t_0 : f32;
    if(_S87 >= 0.0f)
    {
        t_0 = _S87;
    }
    else
    {
        t_0 = max(t0_0, q_0);
    }
    if(t_0 < 0.0f)
    {
        _S86 = true;
    }
    else
    {
        _S86 = t_0 >= (*tBest_0);
    }
    if(_S86)
    {
        return;
    }
    (*tBest_0) = t_0;
    (*nBest_0) = (f_15 + vec3<f32>(t_0) * d_2) / vec3<f32>(r_0);
    (*uBest_0) = u_2;
    return;
}

fn intersectConeBody_0( o_1 : vec3<f32>,  d_3 : vec3<f32>,  pa_0 : vec3<f32>,  pb_0 : vec3<f32>,  ra_0 : f32,  rb_0 : f32,  tBest_1 : ptr<function, f32>,  nBest_1 : ptr<function, vec3<f32>>,  uBest_1 : ptr<function, f32>)
{
    var ba_0 : vec3<f32> = pb_0 - pa_0;
    var oa_0 : vec3<f32> = o_1 - pa_0;
    var m0_0 : f32 = dot(ba_0, ba_0);
    var _S88 : bool;
    if(m0_0 <= 0.0f)
    {
        _S88 = true;
    }
    else
    {
        _S88 = (max(ra_0, rb_0)) <= 0.0f;
    }
    if(_S88)
    {
        return;
    }
    var m1_0 : f32 = dot(oa_0, ba_0);
    var m2_0 : f32 = dot(d_3, ba_0);
    var rr_0 : f32 = ra_0 - rb_0;
    var hy_0 : f32 = m0_0 + rr_0 * rr_0;
    var _S89 : f32 = m0_0 * m0_0;
    var k2_0 : f32 = _S89 - m2_0 * m2_0 * hy_0;
    var _S90 : f32 = m0_0 * ra_0;
    var k1_0 : f32 = _S89 * dot(d_3, oa_0) - m1_0 * m2_0 * hy_0 + _S90 * rr_0 * m2_0;
    var k0_0 : f32 = _S89 * dot(oa_0, oa_0) - m1_0 * m1_0 * hy_0 + _S90 * (2.0f * rr_0 * m1_0 - _S90);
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
        var _S91 : f32 = - k1_0;
        var _S92 : f32 = (_S91 + sh_0) / k2_0;
        t0_1 = (_S91 - sh_0) / k2_0;
        t1_0 = _S92;
    }
    else
    {
        var _S93 : f32 = 0.0f;
        if((abs(k1_0)) > 0.0f)
        {
            _S93 = -0.5f * k0_0 / k1_0;
        }
        else
        {
            return;
        }
        t0_1 = _S93;
        t1_0 = _S93;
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
        var t_1 : f32;
        if(i_8 == u32(0))
        {
            t_1 = t0_1;
        }
        else
        {
            t_1 = t1_0;
        }
        var y_1 : f32 = m1_0 + t_1 * m2_0;
        if(t_1 < 0.0f)
        {
            _S88 = true;
        }
        else
        {
            _S88 = t_1 >= (*tBest_1);
        }
        var _S94 : bool;
        if(_S88)
        {
            _S94 = true;
        }
        else
        {
            _S94 = y_1 < 0.0f;
        }
        var _S95 : bool;
        if(_S94)
        {
            _S95 = true;
        }
        else
        {
            _S95 = y_1 > m0_0;
        }
        if(_S95)
        {
            i_8 = i_8 + u32(1);
            continue;
        }
        (*tBest_1) = t_1;
        var _S96 : vec3<f32> = vec3<f32>(m0_0);
        (*nBest_1) = normalize(_S96 * (_S96 * (oa_0 + vec3<f32>(t_1) * d_3) + vec3<f32>(rr_0) * ba_0 * vec3<f32>(ra_0)) - ba_0 * vec3<f32>(hy_0) * vec3<f32>(y_1));
        (*uBest_1) = y_1 / m0_0;
        i_8 = i_8 + u32(1);
    }
    return;
}

fn intersectDisc_0( o_2 : vec3<f32>,  d_4 : vec3<f32>,  c_5 : vec3<f32>,  n_0 : vec3<f32>,  r_1 : f32,  u_3 : f32,  tBest_2 : ptr<function, f32>,  nBest_2 : ptr<function, vec3<f32>>,  uBest_2 : ptr<function, f32>)
{
    var denom_0 : f32 = dot(d_4, n_0);
    var _S97 : bool;
    if(r_1 <= 0.0f)
    {
        _S97 = true;
    }
    else
    {
        _S97 = denom_0 == 0.0f;
    }
    if(_S97)
    {
        return;
    }
    var t_2 : f32 = dot(c_5 - o_2, n_0) / denom_0;
    var x_3 : vec3<f32> = o_2 + vec3<f32>(t_2) * d_4 - c_5;
    if(t_2 < 0.0f)
    {
        _S97 = true;
    }
    else
    {
        _S97 = t_2 >= (*tBest_2);
    }
    if(_S97)
    {
        _S97 = true;
    }
    else
    {
        _S97 = (dot(x_3, x_3)) > (r_1 * r_1);
    }
    if(_S97)
    {
        return;
    }
    (*tBest_2) = t_2;
    (*nBest_2) = n_0;
    (*uBest_2) = u_3;
    return;
}

fn roundHit_0( shape_1 : u32,  p_2 : RoundPrimitive_0,  clipToModel_2 : mat4x4<f32>,  mvp_2 : mat4x4<f32>,  width_4 : u32,  height_4 : u32,  px_1 : i32,  py_1 : i32,  h_2 : ptr<function, RoundHit_0>) -> bool
{
    const _S98 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    (*h_2) = RoundHit_x24init_0(vec3<f32>(0.0f), _S98, 0.0f, 0.0f, true);
    var o_3 : vec3<f32>;
    var d_5 : vec3<f32>;
    var tFar_1 : f32;
    pixelRay_0(clipToModel_2, width_4, height_4, px_1, py_1, &(o_3), &(d_5), &(tFar_1));
    var t_3 : f32 = tFar_1;
    var n_1 : vec3<f32> = _S98;
    var u_4 : f32 = 0.0f;
    if(shape_1 == u32(1))
    {
        intersectSphere_0(o_3, d_5, p_2.p0_0, p_2.r0_0, 0.0f, &(t_3), &(n_1), &(u_4));
    }
    else
    {
        intersectConeBody_0(o_3, d_5, p_2.p0_0, p_2.p1_0, p_2.r0_0, p_2.r1_0, &(t_3), &(n_1), &(u_4));
        if(shape_1 == u32(4))
        {
            intersectSphere_0(o_3, d_5, p_2.p0_0, p_2.r0_0, 0.0f, &(t_3), &(n_1), &(u_4));
            intersectSphere_0(o_3, d_5, p_2.p1_0, p_2.r1_0, 1.0f, &(t_3), &(n_1), &(u_4));
        }
        else
        {
            var axis_0 : vec3<f32> = normalize(p_2.p1_0 - p_2.p0_0);
            if((((p_2.caps_0) & (u32(1)))) != u32(0))
            {
                intersectDisc_0(o_3, d_5, p_2.p0_0, (vec3<f32>(0) - axis_0), p_2.r0_0, 0.0f, &(t_3), &(n_1), &(u_4));
            }
            if((((p_2.caps_0) & (u32(2)))) != u32(0))
            {
                intersectDisc_0(o_3, d_5, p_2.p1_0, axis_0, p_2.r1_0, 1.0f, &(t_3), &(n_1), &(u_4));
            }
        }
    }
    if(t_3 >= tFar_1)
    {
        return false;
    }
    var _S99 : vec3<f32> = o_3 + vec3<f32>(t_3) * d_5;
    (*h_2).position_5 = _S99;
    (*h_2).normal_3 = n_1;
    (*h_2).u_0 = u_4;
    (*h_2).front_0 = (dot(n_1, d_5)) < 0.0f;
    var clip_1 : vec4<f32> = (((vec4<f32>(_S99, 1.0f)) * (mvp_2)));
    var _S100 : f32 = clip_1.w;
    if(_S100 <= 0.0f)
    {
        return false;
    }
    var _S101 : f32 = clip_1.z / _S100;
    (*h_2).depth_3 = _S101;
    var _S102 : bool;
    if(_S101 >= 0.0f)
    {
        _S102 = ((*h_2).depth_3) <= 1.0f;
    }
    else
    {
        _S102 = false;
    }
    return _S102;
}

fn RasterSource_x24init_0( color_9 : vec4<f32>) -> RasterSource_0
{
    var _S103 : RasterSource_0;
    _S103.color_2 = color_9;
    return _S103;
}

fn FragmentContext_x24init_0( positionVC_1 : vec4<f32>,  normalVC_1 : vec3<f32>,  tangentVC_1 : vec3<f32>,  uv_6 : vec2<f32>,  ambientColor_5 : vec3<f32>,  diffuseColor_1 : vec3<f32>,  specularColor_5 : vec3<f32>,  specularPower_5 : f32,  opacity_5 : f32,  color_10 : vec4<f32>,  depth_5 : f32,  ids_1 : vec4<u32>,  fragCoord_3 : vec4<f32>,  primitiveId_6 : u32,  cellId_6 : u32,  frontFacing_3 : bool) -> FragmentContext_0
{
    var _S104 : FragmentContext_0;
    _S104.positionVC_0 = positionVC_1;
    _S104.normalVC_0 = normalVC_1;
    _S104.tangentVC_0 = tangentVC_1;
    _S104.uv_0 = uv_6;
    _S104.ambientColor_0 = ambientColor_5;
    _S104.diffuseColor_0 = diffuseColor_1;
    _S104.specularColor_0 = specularColor_5;
    _S104.specularPower_0 = specularPower_5;
    _S104.opacity_0 = opacity_5;
    _S104.color_0 = color_10;
    _S104.depth_1 = depth_5;
    _S104.ids_0 = ids_1;
    _S104.fragCoord_0 = fragCoord_3;
    _S104.primitiveId_0 = primitiveId_6;
    _S104.cellId_0 = cellId_6;
    _S104.frontFacing_0 = frontFacing_3;
    return _S104;
}

fn roundFragment_0( h_3 : RoundHit_0,  id_0 : u32,  px_2 : i32,  py_2 : i32) -> FragmentContext_0
{
    const _S105 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S106 : vec3<f32> = vec3<f32>(0.0f);
    var f_16 : FragmentContext_0 = FragmentContext_x24init_0(_S105, vec3<f32>(0.0f, 0.0f, 1.0f), _S106, vec2<f32>(0.0f), _S106, vec3<f32>(1.0f), _S106, 1.0f, 1.0f, _S105, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), true);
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

fn fragmentDepth_0( source_3 : RasterSource_0,  f_17 : ptr<function, FragmentContext_0>,  s_17 : ptr<function, SurfaceSample_0>,  depth_6 : ptr<function, f32>) -> bool
{
    (*depth_6) = (*f_17).depth_1;
    var _S107 : bool = surfaceCoverage_0(source_3, &((*f_17)), &((*s_17)));
    if(!_S107)
    {
        return false;
    }
    (*depth_6) = outputDepth_0((*f_17));
    return true;
}

fn fragmentDepth_1( source_4 : RasterSource_0,  f_18 : ptr<function, FragmentContext_0>,  s_18 : ptr<function, SurfaceSample_0>,  depth_7 : ptr<function, f32>) -> bool
{
    (*depth_7) = (*f_18).depth_1;
    var _S108 : bool = surfaceCoverage_0(source_4, &((*f_18)), &((*s_18)));
    if(!_S108)
    {
        return false;
    }
    (*depth_7) = outputDepth_0((*f_18));
    return true;
}

fn depthToU32_0( d_6 : f32) -> u32
{
    return (bitcast<u32>((clamp(d_6, 0.0f, 1.0f))));
}

fn roundPass_0( idx_0 : u32,  depthPass_0 : bool)
{
    if(idx_0 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var p_3 : RoundPrimitive_0 = fetchRound_0(idx_0);
    var box_1 : vec4<i32>;
    var _S109 : bool = roundBounds_0(p_3, mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]), params_0.width_1, params_0.height_1, &(box_1));
    if(!_S109)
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
            var _S110 : bool = roundHit_0(params_0.shape_0, p_3, mat4x4<f32>(params_0.clipToModel_0.data_0[i32(0)][i32(0)], params_0.clipToModel_0.data_0[i32(1)][i32(0)], params_0.clipToModel_0.data_0[i32(2)][i32(0)], params_0.clipToModel_0.data_0[i32(3)][i32(0)], params_0.clipToModel_0.data_0[i32(0)][i32(1)], params_0.clipToModel_0.data_0[i32(1)][i32(1)], params_0.clipToModel_0.data_0[i32(2)][i32(1)], params_0.clipToModel_0.data_0[i32(3)][i32(1)], params_0.clipToModel_0.data_0[i32(0)][i32(2)], params_0.clipToModel_0.data_0[i32(1)][i32(2)], params_0.clipToModel_0.data_0[i32(2)][i32(2)], params_0.clipToModel_0.data_0[i32(3)][i32(2)], params_0.clipToModel_0.data_0[i32(0)][i32(3)], params_0.clipToModel_0.data_0[i32(1)][i32(3)], params_0.clipToModel_0.data_0[i32(2)][i32(3)], params_0.clipToModel_0.data_0[i32(3)][i32(3)]), mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]), params_0.width_1, params_0.height_1, px_3, py_3, &(h_4));
            if(!_S110)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var source_5 : RasterSource_0 = RasterSource_x24init_0(mix(p_3.c0_0, p_3.c1_0, vec4<f32>(h_4.u_0)));
            var f_19 : FragmentContext_0 = roundFragment_0(h_4, idx_0, px_3, py_3);
            var s_19 : SurfaceSample_0;
            var depth_8 : f32;
            var _S111 : bool = fragmentDepth_0(source_5, &(f_19), &(s_19), &(depth_8));
            if(!_S111)
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var pixIdx_0 : u32 = u32(py_3) * params_0.width_1 + u32(px_3);
            if(depthPass_0)
            {
                var _S112 : u32 = atomicMin(&(depthBufI_0[pixIdx_0]), depthToU32_0(depth_8));
                px_3 = px_3 + i32(1);
                continue;
            }
            var _S113 : u32 = depthToU32_0(depth_8);
            var _S114 : u32 = atomicLoad(&(depthBufI_0[pixIdx_0]));
            if(_S113 > (_S114 + u32(256)))
            {
                px_3 = px_3 + i32(1);
                continue;
            }
            var _S115 : bool = surfaceShade_0(source_5, &(f_19), s_19);
            if(!_S115)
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

fn VertexSample_x24init_0( position_7 : vec3<f32>,  normal_5 : vec3<f32>,  tangent_3 : vec3<f32>,  uv_7 : vec2<f32>,  color_11 : vec4<f32>,  pointId_3 : u32,  cellId_7 : u32,  primitiveId_7 : u32,  modelToClip_3 : mat4x4<f32>) -> VertexSample_0
{
    var _S116 : VertexSample_0;
    _S116.position_2 = position_7;
    _S116.normal_1 = normal_5;
    _S116.tangent_1 = tangent_3;
    _S116.uv_3 = uv_7;
    _S116.color_3 = color_11;
    _S116.pointId_1 = pointId_3;
    _S116.cellId_3 = cellId_7;
    _S116.primitiveId_3 = primitiveId_7;
    _S116.modelToClip_1 = modelToClip_3;
    return _S116;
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
    var _S117 : ScreenTriangle_0;
    _S117.s0_0 = s0_1;
    _S117.s1_0 = s1_1;
    _S117.s2_0 = s2_1;
    _S117.ndc0_0 = ndc0_1;
    _S117.ndc1_0 = ndc1_1;
    _S117.ndc2_0 = ndc2_1;
    _S117.area_0 = area_1;
    _S117.minX_0 = minX_1;
    _S117.maxX_0 = maxX_1;
    _S117.minY_0 = minY_1;
    _S117.maxY_0 = maxY_1;
    return _S117;
}

struct Triangle_0
{
     v0_0 : VertexSample_0,
     v1_0 : VertexSample_0,
     v2_0 : VertexSample_0,
     t_4 : ScreenTriangle_0,
     faceNormal_0 : vec3<f32>,
     opposite_0 : vec4<f32>,
     id_1 : u32,
};

fn Triangle_x24init_0( v0_1 : VertexSample_0,  v1_1 : VertexSample_0,  v2_1 : VertexSample_0,  t_5 : ScreenTriangle_0,  faceNormal_1 : vec3<f32>,  opposite_1 : vec4<f32>,  id_2 : u32) -> Triangle_0
{
    var _S118 : Triangle_0;
    _S118.v0_0 = v0_1;
    _S118.v1_0 = v1_1;
    _S118.v2_0 = v2_1;
    _S118.t_4 = t_5;
    _S118.faceNormal_0 = faceNormal_1;
    _S118.opposite_0 = opposite_1;
    _S118.id_1 = id_2;
    return _S118;
}

fn primitiveOf_0( triIdx_0 : u32) -> u32
{
    var _S119 : u32;
    if((params_0.quads_0) != u32(0))
    {
        _S119 = (triIdx_0 >> (u32(1)));
    }
    else
    {
        _S119 = triIdx_0;
    }
    return _S119;
}

fn triangleIndices_0( triIdx_1 : u32) -> vec3<u32>
{
    var _S120 : u32 = triIdx_1 * u32(3);
    return vec3<u32>(indices_0[_S120], indices_0[_S120 + u32(1)], indices_0[_S120 + u32(2)]);
}

fn getPosition_0( i_9 : u32) -> vec3<f32>
{
    var _S121 : u32 = i_9 * u32(3);
    return vec3<f32>(positions_0[_S121], positions_0[_S121 + u32(1)], positions_0[_S121 + u32(2)]);
}

fn getNormal_0( i_10 : u32) -> vec3<f32>
{
    var _S122 : u32 = i_10 * u32(3);
    return vec3<f32>(normals_0[_S122], normals_0[_S122 + u32(1)], normals_0[_S122 + u32(2)]);
}

fn fetchVertex_0( triIdx_2 : u32,  idx_1 : u32,  c_6 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S123 : vec3<f32> = vec3<f32>(0.0f);
    var v_7 : VertexSample_0 = VertexSample_x24init_0(_S123, vec3<f32>(0.0f, 0.0f, 1.0f), _S123, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    v_7.position_2 = getPosition_0(idx_1);
    if((params_0.hasNormals_0) != u32(0))
    {
        v_7.normal_1 = getNormal_0(idx_1);
    }
    if((params_0.hasColors_0) != u32(0))
    {
        var _S124 : u32;
        if((params_0.hasColors_0) == u32(2))
        {
            _S124 = triIdx_2;
        }
        else
        {
            _S124 = idx_1;
        }
        v_7.color_3 = getColor_0(_S124);
    }
    v_7.pointId_1 = idx_1;
    var _S125 : u32 = primitiveOf_0(triIdx_2);
    v_7.cellId_3 = _S125;
    v_7.primitiveId_3 = _S125;
    v_7.modelToClip_1 = mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]);
    var _S126 : VertexSample_0 = shadeVertex_0(v_7, &((*c_6)));
    return _S126;
}

fn edgeFunction_0( a_2 : vec2<f32>,  b_2 : vec2<f32>,  c_7 : vec2<f32>) -> f32
{
    var _S127 : f32 = a_2.x;
    var _S128 : f32 = b_2.x;
    var swap_0 : bool;
    if(_S127 > _S128)
    {
        swap_0 = true;
    }
    else
    {
        if(_S127 == _S128)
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
    var _S129 : f32 = p_4.x;
    var _S130 : f32 = p_4.y;
    var e_0 : f32 = (c_7.x - _S129) * (q_1.y - _S130) - (c_7.y - _S130) * (q_1.x - _S129);
    var _S131 : f32;
    if(swap_0)
    {
        _S131 = - e_0;
    }
    else
    {
        _S131 = e_0;
    }
    return _S131;
}

fn setupScreenTriangleClip_0( c0_2 : vec4<f32>,  c1_2 : vec4<f32>,  c2_0 : vec4<f32>,  width_5 : u32,  height_5 : u32,  t_6 : ptr<function, ScreenTriangle_0>) -> bool
{
    var _S132 : vec3<f32> = vec3<f32>(0.0f);
    (*t_6) = ScreenTriangle_x24init_0(_S132, _S132, _S132, _S132, _S132, _S132, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    var _S133 : f32 = c0_2.w;
    var _S134 : bool;
    if(_S133 <= 0.0f)
    {
        _S134 = true;
    }
    else
    {
        _S134 = (c1_2.w) <= 0.0f;
    }
    if(_S134)
    {
        _S134 = true;
    }
    else
    {
        _S134 = (c2_0.w) <= 0.0f;
    }
    if(_S134)
    {
        return false;
    }
    var _S135 : vec3<f32> = c0_2.xyz / vec3<f32>(_S133);
    (*t_6).ndc0_0 = _S135;
    var _S136 : vec3<f32> = c1_2.xyz / vec3<f32>(c1_2.w);
    (*t_6).ndc1_0 = _S136;
    var _S137 : vec3<f32> = c2_0.xyz / vec3<f32>(c2_0.w);
    (*t_6).ndc2_0 = _S137;
    var W_1 : f32 = f32(width_5);
    var H_1 : f32 = f32(height_5);
    var _S138 : f32 = (_S135.x * 0.5f + 0.5f) * W_1;
    var _S139 : f32 = (1.0f - (_S135.y * 0.5f + 0.5f)) * H_1;
    (*t_6).s0_0 = vec3<f32>(_S138, _S139, _S135.z);
    var _S140 : f32 = (_S136.x * 0.5f + 0.5f) * W_1;
    var _S141 : f32 = (1.0f - (_S136.y * 0.5f + 0.5f)) * H_1;
    (*t_6).s1_0 = vec3<f32>(_S140, _S141, _S136.z);
    var _S142 : f32 = (_S137.x * 0.5f + 0.5f) * W_1;
    var _S143 : f32 = (1.0f - (_S137.y * 0.5f + 0.5f)) * H_1;
    (*t_6).s2_0 = vec3<f32>(_S142, _S143, _S137.z);
    (*t_6).minX_0 = max(0.0f, min(min(_S138, _S140), _S142));
    (*t_6).maxX_0 = min(W_1 - 1.0f, max(max(_S138, _S140), _S142));
    (*t_6).minY_0 = max(0.0f, min(min(_S139, _S141), _S143));
    (*t_6).maxY_0 = min(H_1 - 1.0f, max(max(_S139, _S141), _S143));
    var _S144 : f32 = edgeFunction_0(vec2<f32>(_S138, _S139), vec2<f32>(_S140, _S141), vec2<f32>(_S142, _S143));
    (*t_6).area_0 = _S144;
    return (abs(_S144)) >= 9.99999997475242708e-07f;
}

fn setupTriangle_0( triIdx_3 : u32,  r_2 : ptr<function, Triangle_0>) -> bool
{
    var _S145 : vec3<f32> = vec3<f32>(0.0f);
    var _S146 : VertexSample_0 = VertexSample_x24init_0(_S145, vec3<f32>(0.0f, 0.0f, 1.0f), _S145, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    (*r_2) = Triangle_x24init_0(_S146, _S146, _S146, ScreenTriangle_x24init_0(_S145, _S145, _S145, _S145, _S145, _S145, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f), _S145, vec4<f32>(0.0f), u32(0));
    (*r_2).id_1 = primitiveOf_0(triIdx_3);
    var i_11 : vec3<u32> = triangleIndices_0(triIdx_3);
    var c3_0 : VertexContext_0;
    var c0_3 : VertexContext_0;
    var _S147 : VertexSample_0 = fetchVertex_0(triIdx_3, i_11.x, &(c0_3));
    (*r_2).v0_0 = _S147;
    var c1_3 : VertexContext_0;
    var _S148 : VertexSample_0 = fetchVertex_0(triIdx_3, i_11.y, &(c1_3));
    (*r_2).v1_0 = _S148;
    var c2_1 : VertexContext_0;
    var _S149 : VertexSample_0 = fetchVertex_0(triIdx_3, i_11.z, &(c2_1));
    (*r_2).v2_0 = _S149;
    if((params_0.quads_0) != u32(0))
    {
        (*r_2).opposite_0 = fetchVertex_0(triIdx_3, indices_0[((triIdx_3 ^ (u32(1)))) * u32(3)], &(c3_0)).color_3;
    }
    var _S150 : vec4<f32> = projectVertex_0(&(c0_3), (((c0_3.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S151 : vec4<f32> = projectVertex_0(&(c1_3), (((c1_3.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S152 : vec4<f32> = projectVertex_0(&(c2_1), (((c2_1.positionMC_0) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S153 : ScreenTriangle_0 = (*r_2).t_4;
    var _S154 : bool = setupScreenTriangleClip_0(_S150, _S151, _S152, params_0.width_1, params_0.height_1, &(_S153));
    (*r_2).t_4 = _S153;
    if(!_S154)
    {
        return false;
    }
    if((params_0.hasNormals_0) != u32(0))
    {
        (*r_2).faceNormal_0 = normalize(((*r_2).v0_0.normal_1 + (*r_2).v1_0.normal_1 + (*r_2).v2_0.normal_1) / vec3<f32>(3.0f));
    }
    else
    {
        (*r_2).faceNormal_0 = normalize(cross((*r_2).v1_0.position_2 - (*r_2).v0_0.position_2, (*r_2).v2_0.position_2 - (*r_2).v0_0.position_2));
    }
    return true;
}

fn barycentric_0( t_7 : ScreenTriangle_0,  px_4 : i32,  py_4 : i32) -> vec3<f32>
{
    var p_5 : vec2<f32> = vec2<f32>(f32(px_4) + 0.5f, f32(py_4) + 0.5f);
    var _S155 : vec2<f32> = t_7.s1_0.xy;
    var _S156 : vec2<f32> = t_7.s2_0.xy;
    var _S157 : vec2<f32> = t_7.s0_0.xy;
    return vec3<f32>(edgeFunction_0(_S155, _S156, p_5) / t_7.area_0, edgeFunction_0(_S156, _S157, p_5) / t_7.area_0, edgeFunction_0(_S157, _S155, p_5) / t_7.area_0);
}

fn covered_1( w_1 : vec3<f32>) -> bool
{
    var _S158 : bool;
    if((w_1.x) >= 0.0f)
    {
        _S158 = (w_1.y) >= 0.0f;
    }
    else
    {
        _S158 = false;
    }
    if(_S158)
    {
        _S158 = (w_1.z) >= 0.0f;
    }
    else
    {
        _S158 = false;
    }
    return _S158;
}

fn triangleColor_0( r_3 : Triangle_0,  w_2 : vec3<f32>) -> vec4<f32>
{
    var _S159 : f32 = w_2.y;
    var _S160 : f32 = w_2.z;
    var color_12 : vec4<f32> = r_3.v0_0.color_3 * vec4<f32>(w_2.x) + r_3.v1_0.color_3 * vec4<f32>(_S159) + r_3.v2_0.color_3 * vec4<f32>(_S160);
    var color_13 : vec4<f32>;
    if((params_0.quads_0) != u32(0))
    {
        color_13 = color_12 + vec4<f32>((_S159 * _S160)) * (r_3.v0_0.color_3 - r_3.v1_0.color_3 + r_3.opposite_0 - r_3.v2_0.color_3);
    }
    else
    {
        color_13 = color_12;
    }
    return color_13;
}

fn interpolateDepth_0( t_8 : ScreenTriangle_0,  w_3 : vec3<f32>) -> f32
{
    return w_3.x * t_8.s0_0.z + w_3.y * t_8.s1_0.z + w_3.z * t_8.s2_0.z;
}

fn rasterFragment_0( r_4 : Triangle_0,  w_4 : vec3<f32>,  px_5 : i32,  py_5 : i32,  depth_9 : f32) -> FragmentContext_0
{
    const _S161 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S162 : vec3<f32> = vec3<f32>(0.0f);
    var f_20 : FragmentContext_0 = FragmentContext_x24init_0(_S161, vec3<f32>(0.0f, 0.0f, 1.0f), _S162, vec2<f32>(0.0f), _S162, vec3<f32>(1.0f), _S162, 1.0f, 1.0f, _S161, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), true);
    var _S163 : f32 = w_4.x;
    var _S164 : f32 = w_4.y;
    var _S165 : f32 = w_4.z;
    f_20.positionVC_0 = vec4<f32>(r_4.v0_0.position_2 * vec3<f32>(_S163) + r_4.v1_0.position_2 * vec3<f32>(_S164) + r_4.v2_0.position_2 * vec3<f32>(_S165), 1.0f);
    f_20.normalVC_0 = r_4.faceNormal_0;
    f_20.uv_0 = r_4.v0_0.uv_3 * vec2<f32>(_S163) + r_4.v1_0.uv_3 * vec2<f32>(_S164) + r_4.v2_0.uv_3 * vec2<f32>(_S165);
    f_20.fragCoord_0 = vec4<f32>(f32(px_5) + 0.5f, f32(py_5) + 0.5f, depth_9, 1.0f);
    f_20.depth_1 = depth_9;
    f_20.primitiveId_0 = r_4.id_1;
    f_20.cellId_0 = r_4.id_1;
    f_20.frontFacing_0 = (r_4.t_4.area_0) < 0.0f;
    return f_20;
}

@compute
@workgroup_size(256, 1, 1)
fn depth_main(@builtin(global_invocation_id) gid_0 : vec3<u32>)
{
    if((params_0.shape_0) != u32(0))
    {
        roundPass_0(gid_0.x, true);
        return;
    }
    var triIdx_4 : u32 = gid_0.x;
    if(triIdx_4 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var r_5 : Triangle_0;
    var _S166 : bool = setupTriangle_0(triIdx_4, &(r_5));
    if(!_S166)
    {
        return;
    }
    var py_6 : i32 = i32(r_5.t_4.minY_0);
    for(;;)
    {
        if(py_6 <= i32(r_5.t_4.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_6 : i32 = i32(r_5.t_4.minX_0);
        for(;;)
        {
            if(px_6 <= i32(r_5.t_4.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_5 : vec3<f32> = barycentric_0(r_5.t_4, px_6, py_6);
            if(!covered_1(w_5))
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var source_6 : RasterSource_0 = RasterSource_x24init_0(triangleColor_0(r_5, w_5));
            var f_21 : FragmentContext_0 = rasterFragment_0(r_5, w_5, px_6, py_6, interpolateDepth_0(r_5.t_4, w_5));
            var s_20 : SurfaceSample_0;
            var depth_10 : f32;
            var _S167 : bool = fragmentDepth_1(source_6, &(f_21), &(s_20), &(depth_10));
            if(!_S167)
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var _S168 : u32 = atomicMin(&(depthBufI_0[u32(py_6) * params_0.width_1 + u32(px_6)]), depthToU32_0(depth_10));
            px_6 = px_6 + i32(1);
        }
        py_6 = py_6 + i32(1);
    }
    return;
}

@compute
@workgroup_size(256, 1, 1)
fn main(@builtin(global_invocation_id) gid_1 : vec3<u32>)
{
    if((params_0.shape_0) != u32(0))
    {
        roundPass_0(gid_1.x, false);
        return;
    }
    var triIdx_5 : u32 = gid_1.x;
    if(triIdx_5 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var r_6 : Triangle_0;
    var _S169 : bool = setupTriangle_0(triIdx_5, &(r_6));
    if(!_S169)
    {
        return;
    }
    var py_7 : i32 = i32(r_6.t_4.minY_0);
    for(;;)
    {
        if(py_7 <= i32(r_6.t_4.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_7 : i32 = i32(r_6.t_4.minX_0);
        for(;;)
        {
            if(px_7 <= i32(r_6.t_4.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_6 : vec3<f32> = barycentric_0(r_6.t_4, px_7, py_7);
            if(!covered_1(w_6))
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            var source_7 : RasterSource_0 = RasterSource_x24init_0(triangleColor_0(r_6, w_6));
            var f_22 : FragmentContext_0 = rasterFragment_0(r_6, w_6, px_7, py_7, interpolateDepth_0(r_6.t_4, w_6));
            var s_21 : SurfaceSample_0;
            var depth_11 : f32;
            var _S170 : bool = fragmentDepth_1(source_7, &(f_22), &(s_21), &(depth_11));
            if(!_S170)
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            var pixIdx_1 : u32 = u32(py_7) * params_0.width_1 + u32(px_7);
            var _S171 : u32 = depthToU32_0(depth_11);
            var _S172 : u32 = atomicLoad(&(depthBufI_0[pixIdx_1]));
            if(_S171 > (_S172 + u32(256)))
            {
                px_7 = px_7 + i32(1);
                continue;
            }
            var _S173 : bool = surfaceShade_1(source_7, &(f_22), s_21);
            if(!_S173)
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


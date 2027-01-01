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
    @align(16) auxMask_0 : u32,
    @align(4) drawId_0 : u32,
    @align(8) peelSlice_0 : u32,
    @align(4) peelPrevious_0 : u32,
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
    @align(16) softening_0 : f32,
    @align(4) sides_0 : u32,
    @align(8) pad_0 : vec2<f32>,
};

struct _Array_std140_SceneLight64_0
{
    @align(16) data_1 : array<SceneLight_std140_0, i32(64)>,
};

struct Environment_std140_0
{
    @align(16) coefficients_0 : array<vec4<f32>, i32(9)>,
    @align(16) toLocal_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
};

struct SceneLights_std140_0
{
    @align(16) lights_0 : _Array_std140_SceneLight64_0,
    @align(16) environment_0 : Environment_std140_0,
};

@binding(8) @group(0) var<uniform> sceneLights_0 : SceneLights_std140_0;
@binding(9) @group(0) var<storage, read_write> auxBuf_0 : array<u32>;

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
     instanceId_0 : u32,
     frontFacing_0 : bool,
     positionMC_0 : vec3<f32>,
     modelToClip_0 : mat4x4<f32>,
     viewport_0 : vec2<f32>,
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

struct ShadowContext_0
{
     positionVC_1 : vec4<f32>,
     normalVC_1 : vec3<f32>,
     lightDirection_0 : vec3<f32>,
     fragCoord_1 : vec4<f32>,
     lightIndex_0 : u32,
     mapped_0 : bool,
     shadowCoord_0 : vec3<f32>,
     visibility_0 : f32,
};

fn IShaderHooks_shadowx24defaultImpl_0( s_0 : ptr<function, ShadowContext_0>)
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
     positionMC_1 : vec4<f32>,
     normalMC_0 : vec3<f32>,
     tangentMC_0 : vec3<f32>,
     uv_1 : vec2<f32>,
     color_1 : vec4<f32>,
     positionClip_0 : vec4<f32>,
     pointId_0 : u32,
     cellId_1 : u32,
     primitiveId_1 : u32,
     instanceId_1 : u32,
     modelToClip_1 : mat4x4<f32>,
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
     fragCoord_2 : vec4<f32>,
     primitiveId_2 : u32,
     cellId_2 : u32,
     frontFacing_1 : bool,
     userData_0 : vec4<u32>,
     camera_0 : CameraSample_0,
     host_0 : HostMaterial_0,
};

fn ISurfaceSource_depthx24defaultImpl_0( this_0 : RasterSource_0,  f_6 : FragmentContext_0,  s_1 : SurfaceSample_0) -> f32
{
    return f_6.depth_1;
}

struct LightSample_0
{
     direction_1 : vec3<f32>,
     irradiance_0 : vec3<f32>,
};

fn ShadowContext_x24init_0( positionVC_2 : vec4<f32>,  normalVC_2 : vec3<f32>,  lightDirection_1 : vec3<f32>,  fragCoord_3 : vec4<f32>,  lightIndex_1 : u32,  mapped_1 : bool,  shadowCoord_1 : vec3<f32>,  visibility_1 : f32) -> ShadowContext_0
{
    var _S1 : ShadowContext_0;
    _S1.positionVC_1 = positionVC_2;
    _S1.normalVC_1 = normalVC_2;
    _S1.lightDirection_0 = lightDirection_1;
    _S1.fragCoord_1 = fragCoord_3;
    _S1.lightIndex_0 = lightIndex_1;
    _S1.mapped_0 = mapped_1;
    _S1.shadowCoord_0 = shadowCoord_1;
    _S1.visibility_0 = visibility_1;
    return _S1;
}

fn shadowContext_0( i_0 : u32,  s_2 : SurfaceSample_0,  light_0 : LightSample_0) -> ShadowContext_0
{
    const _S2 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    var c_0 : ShadowContext_0 = ShadowContext_x24init_0(vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f), _S2, _S2, vec4<f32>(0.0f), u32(0), false, vec3<f32>(0.0f), 1.0f);
    c_0.positionVC_1 = vec4<f32>(s_2.position_1, 1.0f);
    c_0.normalVC_1 = s_2.normal_0;
    c_0.lightDirection_0 = light_0.direction_1;
    c_0.fragCoord_1 = s_2.fragCoord_2;
    c_0.lightIndex_0 = i_0;
    return c_0;
}

fn ISurfaceSource_shadowx24defaultImpl_0( this_1 : RasterSource_0,  i_1 : u32,  s_3 : SurfaceSample_0,  light_1 : LightSample_0) -> ShadowContext_0
{
    return shadowContext_0(i_1, s_3, light_1);
}

fn rsqrt_0( x_0 : f32) -> f32
{
    return 1.0f / sqrt(x_0);
}

fn ISurfaceSource_geometryx24defaultImpl_0( this_2 : RasterSource_0,  f_7 : ptr<function, FragmentContext_0>)
{
    return;
}

fn projectVertex_0( c_1 : ptr<function, VertexContext_0>,  positionClip_1 : vec4<f32>) -> vec4<f32>
{
    (*c_1).positionClip_0 = positionClip_1;
    IShaderHooks_positionx24defaultImpl_0(&((*c_1)));
    return (*c_1).positionClip_0;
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
     modelToClip_2 : mat4x4<f32>,
};

fn IdentityVertex_modify_0( v_2 : VertexSample_0) -> VertexSample_0
{
    return v_2;
}

fn VertexContext_x24init_0( positionMC_2 : vec4<f32>,  normalMC_1 : vec3<f32>,  tangentMC_1 : vec3<f32>,  uv_4 : vec2<f32>,  color_4 : vec4<f32>,  positionClip_2 : vec4<f32>,  pointId_2 : u32,  cellId_4 : u32,  primitiveId_4 : u32,  instanceId_2 : u32,  modelToClip_3 : mat4x4<f32>,  normalModelToView_1 : mat3x3<f32>) -> VertexContext_0
{
    var _S3 : VertexContext_0;
    _S3.positionMC_1 = positionMC_2;
    _S3.normalMC_0 = normalMC_1;
    _S3.tangentMC_0 = tangentMC_1;
    _S3.uv_1 = uv_4;
    _S3.color_1 = color_4;
    _S3.positionClip_0 = positionClip_2;
    _S3.pointId_0 = pointId_2;
    _S3.cellId_1 = cellId_4;
    _S3.primitiveId_1 = primitiveId_4;
    _S3.instanceId_1 = instanceId_2;
    _S3.modelToClip_1 = modelToClip_3;
    _S3.normalModelToView_0 = normalModelToView_1;
    return _S3;
}

fn vertexContext_0( v_3 : VertexSample_0) -> VertexContext_0
{
    const _S4 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var c_2 : VertexContext_0 = VertexContext_x24init_0(_S4, vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(0.0f), vec2<f32>(0.0f), vec4<f32>(1.0f), _S4, u32(0), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), mat3x3<f32>(1.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    c_2.positionMC_1 = vec4<f32>(v_3.position_2, 1.0f);
    c_2.normalMC_0 = v_3.normal_1;
    c_2.tangentMC_0 = v_3.tangent_1;
    c_2.uv_1 = v_3.uv_3;
    c_2.color_1 = v_3.color_3;
    c_2.pointId_0 = v_3.pointId_1;
    c_2.cellId_1 = v_3.cellId_3;
    c_2.primitiveId_1 = v_3.primitiveId_3;
    c_2.modelToClip_1 = v_3.modelToClip_2;
    return c_2;
}

fn vertexSample_0( c_3 : VertexContext_0,  v_4 : VertexSample_0) -> VertexSample_0
{
    var _S5 : VertexSample_0 = v_4;
    _S5.position_2 = c_3.positionMC_1.xyz;
    _S5.normal_1 = c_3.normalMC_0;
    _S5.tangent_1 = c_3.tangentMC_0;
    _S5.uv_3 = c_3.uv_1;
    _S5.color_3 = c_3.color_1;
    return _S5;
}

fn shadeVertex_0( v_5 : VertexSample_0,  c_4 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S6 : VertexSample_0 = IdentityVertex_modify_0(v_5);
    (*c_4) = vertexContext_0(_S6);
    IShaderHooks_vertexx24defaultImpl_0(&((*c_4)));
    return vertexSample_0((*c_4), _S6);
}

struct AuxLayout_0
{
     mask_0 : u32,
};

fn AuxLayout_x24init_0( mask_1 : u32) -> AuxLayout_0
{
    var _S7 : AuxLayout_0;
    _S7.mask_0 = mask_1;
    return _S7;
}

fn AuxLayout_normal_0( this_3 : AuxLayout_0) -> u32
{
    var _S8 : u32;
    if((((this_3.mask_0) & (u32(1)))) != u32(0))
    {
        _S8 = u32(2);
    }
    else
    {
        _S8 = u32(0);
    }
    return _S8;
}

fn AuxLayout_albedo_0( this_4 : AuxLayout_0) -> u32
{
    var _S9 : u32 = AuxLayout_normal_0(this_4);
    var _S10 : u32;
    if((((this_4.mask_0) & (u32(2)))) != u32(0))
    {
        _S10 = u32(3);
    }
    else
    {
        _S10 = u32(0);
    }
    return _S9 + _S10;
}

fn AuxLayout_stride_0( this_5 : AuxLayout_0) -> u32
{
    var _S11 : u32 = AuxLayout_albedo_0(this_5);
    var _S12 : u32;
    if((((this_5.mask_0) & (u32(4)))) != u32(0))
    {
        _S12 = u32(3);
    }
    else
    {
        _S12 = u32(0);
    }
    return _S11 + _S12;
}

fn Aux_store_0( i_2 : u32,  value_0 : u32)
{
    auxBuf_0[i_2] = value_0;
    return;
}

fn storeAux_0( mask_2 : u32,  pixel_0 : u32,  primitive_0 : u32,  draw_0 : u32,  normal_2 : vec3<f32>,  albedo_0 : vec3<f32>)
{
    var layout_0 : AuxLayout_0 = AuxLayout_x24init_0(mask_2);
    var base_0 : u32 = pixel_0 * AuxLayout_stride_0(layout_0);
    if(((mask_2 & (u32(1)))) != u32(0))
    {
        Aux_store_0(base_0, primitive_0);
        Aux_store_0(base_0 + u32(1), draw_0);
    }
    if(((mask_2 & (u32(2)))) != u32(0))
    {
        var n_0 : u32 = base_0 + AuxLayout_normal_0(layout_0);
        Aux_store_0(n_0, (bitcast<u32>((normal_2.x))));
        Aux_store_0(n_0 + u32(1), (bitcast<u32>((normal_2.y))));
        Aux_store_0(n_0 + u32(2), (bitcast<u32>((normal_2.z))));
    }
    if(((mask_2 & (u32(4)))) != u32(0))
    {
        var a_0 : u32 = base_0 + AuxLayout_albedo_0(layout_0);
        Aux_store_0(a_0, (bitcast<u32>((albedo_0.x))));
        Aux_store_0(a_0 + u32(1), (bitcast<u32>((albedo_0.y))));
        Aux_store_0(a_0 + u32(2), (bitcast<u32>((albedo_0.z))));
    }
    return;
}

fn GeometricNormal_normal_0( s_4 : SurfaceSample_0) -> vec3<f32>
{
    return s_4.normal_0;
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
    var _S13 : MaterialSample_0;
    _S13.baseColor_1 = baseColor_2;
    _S13.opacity_2 = opacity_3;
    _S13.metallic_1 = metallic_2;
    _S13.roughness_1 = roughness_2;
    _S13.emissive_1 = emissive_2;
    _S13.ambientColor_2 = ambientColor_3;
    _S13.specularColor_2 = specularColor_3;
    _S13.specularPower_2 = specularPower_3;
    return _S13;
}

fn HostDrivenMaterial_evaluate_0( s_5 : SurfaceSample_0) -> MaterialSample_0
{
    var _S14 : vec3<f32> = vec3<f32>(0.0f);
    var m_0 : MaterialSample_0 = MaterialSample_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S14, _S14, _S14, 1.0f);
    m_0.baseColor_1 = s_5.host_0.baseColor_0;
    m_0.opacity_2 = s_5.host_0.opacity_1;
    m_0.metallic_1 = s_5.host_0.metallic_0;
    m_0.roughness_1 = s_5.host_0.roughness_0;
    m_0.emissive_1 = s_5.host_0.emissive_0;
    m_0.ambientColor_2 = s_5.host_0.ambientColor_1;
    m_0.specularColor_2 = s_5.host_0.specularColor_1;
    m_0.specularPower_2 = s_5.host_0.specularPower_1;
    return m_0;
}

fn RasterSource_lightCount_0( this_6 : RasterSource_0,  s_6 : SurfaceSample_0) -> u32
{
    return params_0.numLights_0;
}

fn Environment_radiance_0( _S15 : vec3<f32>) -> vec3<f32>
{
    var n_1 : vec3<f32> = normalize((((vec4<f32>(_S15, 0.0f)) * (mat4x4<f32>(sceneLights_0.environment_0.toLocal_0.data_0[i32(0)][i32(0)], sceneLights_0.environment_0.toLocal_0.data_0[i32(1)][i32(0)], sceneLights_0.environment_0.toLocal_0.data_0[i32(2)][i32(0)], sceneLights_0.environment_0.toLocal_0.data_0[i32(3)][i32(0)], sceneLights_0.environment_0.toLocal_0.data_0[i32(0)][i32(1)], sceneLights_0.environment_0.toLocal_0.data_0[i32(1)][i32(1)], sceneLights_0.environment_0.toLocal_0.data_0[i32(2)][i32(1)], sceneLights_0.environment_0.toLocal_0.data_0[i32(3)][i32(1)], sceneLights_0.environment_0.toLocal_0.data_0[i32(0)][i32(2)], sceneLights_0.environment_0.toLocal_0.data_0[i32(1)][i32(2)], sceneLights_0.environment_0.toLocal_0.data_0[i32(2)][i32(2)], sceneLights_0.environment_0.toLocal_0.data_0[i32(3)][i32(2)], sceneLights_0.environment_0.toLocal_0.data_0[i32(0)][i32(3)], sceneLights_0.environment_0.toLocal_0.data_0[i32(1)][i32(3)], sceneLights_0.environment_0.toLocal_0.data_0[i32(2)][i32(3)], sceneLights_0.environment_0.toLocal_0.data_0[i32(3)][i32(3)])))).xyz);
    var _S16 : f32 = n_1.y;
    var _S17 : f32 = n_1.z;
    var _S18 : f32 = n_1.x;
    return max(sceneLights_0.environment_0.coefficients_0[i32(0)].xyz + sceneLights_0.environment_0.coefficients_0[i32(1)].xyz * vec3<f32>(_S16) + sceneLights_0.environment_0.coefficients_0[i32(2)].xyz * vec3<f32>(_S17) + sceneLights_0.environment_0.coefficients_0[i32(3)].xyz * vec3<f32>(_S18) + sceneLights_0.environment_0.coefficients_0[i32(4)].xyz * vec3<f32>((_S18 * _S16)) + sceneLights_0.environment_0.coefficients_0[i32(5)].xyz * vec3<f32>((_S16 * _S17)) + sceneLights_0.environment_0.coefficients_0[i32(6)].xyz * vec3<f32>((3.0f * _S17 * _S17 - 1.0f)) + sceneLights_0.environment_0.coefficients_0[i32(7)].xyz * vec3<f32>((_S18 * _S17)) + sceneLights_0.environment_0.coefficients_0[i32(8)].xyz * vec3<f32>((_S18 * _S18 - _S16 * _S16)), vec3<f32>(0.0f));
}

fn RasterSource_ambientRadiance_0( this_7 : RasterSource_0,  s_7 : SurfaceSample_0) -> vec3<f32>
{
    return vec3<f32>(params_0.ambientRadiance_0) + Environment_radiance_0(s_7.normal_0);
}

fn LambertLighting_ambient_0( m_1 : MaterialSample_0,  s_8 : SurfaceSample_0,  ambientRadiance_1 : vec3<f32>) -> vec3<f32>
{
    return m_1.baseColor_1 * ambientRadiance_1;
}

fn LightSample_x24init_0( direction_2 : vec3<f32>,  irradiance_1 : vec3<f32>) -> LightSample_0
{
    var _S19 : LightSample_0;
    _S19.direction_1 = direction_2;
    _S19.irradiance_0 = irradiance_1;
    return _S19;
}

fn lightIrradiance_0( l_0 : ptr<function, SceneLight_std140_0>,  position_3 : vec3<f32>,  L_0 : ptr<function, vec3<f32>>) -> vec3<f32>
{
    var _S20 : u32 = (*l_0).type_0;
    if(((*l_0).type_0) == u32(0))
    {
        (*L_0) = (vec3<f32>(0) - (*l_0).direction_0);
        return (*l_0).emission_0;
    }
    var toLight_0 : vec3<f32> = (*l_0).position_0 - position_3;
    var _S21 : f32 = max(dot(toLight_0, toLight_0), 9.99999993922529029e-09f);
    (*L_0) = toLight_0 * vec3<f32>(rsqrt_0(_S21));
    if(_S20 == u32(1))
    {
        return (*l_0).emission_0 / vec3<f32>(_S21);
    }
    var c_5 : f32 = clamp(dot((vec3<f32>(0) - (*L_0)), (*l_0).direction_0), -1.0f, 1.0f);
    var theta_0 : f32 = acos(c_5);
    var _S22 : f32 = (*l_0).coneAngle_0;
    var _S23 : f32 = (*l_0).coneSoftAngle_0;
    var weight_0 : f32;
    if(((*l_0).coneAngle_0) > ((*l_0).coneSoftAngle_0))
    {
        weight_0 = 1.0f - smoothstep(_S23, _S22, theta_0);
    }
    else
    {
        if(theta_0 <= _S22)
        {
            weight_0 = 1.0f;
        }
        else
        {
            weight_0 = 0.0f;
        }
    }
    if(_S20 == u32(2))
    {
        return (*l_0).emission_0 * vec3<f32>((weight_0 / _S21));
    }
    var _S24 : f32;
    if(((*l_0).sides_0) == u32(2))
    {
        _S24 = abs(c_5);
    }
    else
    {
        _S24 = c_5;
    }
    return (*l_0).emission_0 * vec3<f32>((weight_0 * max(_S24, 0.0f) / (_S21 + (*l_0).softening_0)));
}

fn RasterSource_light_0( this_8 : RasterSource_0,  i_3 : u32,  s_9 : SurfaceSample_0) -> LightSample_0
{
    var light_2 : LightSample_0 = LightSample_x24init_0(vec3<f32>(0.0f, 0.0f, 1.0f), vec3<f32>(3.14159274101257324f));
    var _S25 : SceneLight_std140_0 = sceneLights_0.lights_0.data_1[i_3];
    var _S26 : vec3<f32> = light_2.direction_1;
    var _S27 : vec3<f32> = lightIrradiance_0(&(_S25), s_9.position_1, &(_S26));
    light_2.direction_1 = _S26;
    light_2.irradiance_0 = _S27;
    return light_2;
}

fn LambertLighting_direct_0( m_2 : MaterialSample_0,  s_10 : SurfaceSample_0,  light_3 : LightSample_0) -> vec3<f32>
{
    return m_2.baseColor_1 / vec3<f32>(3.14159274101257324f) * light_3.irradiance_0 * vec3<f32>(max(dot(s_10.normal_0, light_3.direction_1), 0.0f));
}

fn LambertLighting_resolve_0( radiance_0 : vec3<f32>,  m_3 : MaterialSample_0) -> vec3<f32>
{
    return min(radiance_0, m_3.baseColor_1);
}

fn RasterSource_opacity_0( this_9 : RasterSource_0,  m_4 : MaterialSample_0,  color_5 : ptr<function, vec4<f32>>) -> bool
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

fn StandardOutput_finish_0( color_6 : vec4<f32>,  m_5 : MaterialSample_0,  s_11 : SurfaceSample_0) -> vec4<f32>
{
    return color_6;
}

fn surfaceShade_0( source_0 : RasterSource_0,  f_8 : ptr<function, FragmentContext_0>,  s_12 : SurfaceSample_0) -> bool
{
    var _S28 : SurfaceSample_0 = s_12;
    _S28.normal_0 = GeometricNormal_normal_0(s_12);
    var _S29 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S28);
    var lights_1 : u32 = RasterSource_lightCount_0(source_0, _S28);
    if(lights_1 == u32(0))
    {
        (*f_8).color_0 = vec4<f32>(_S29.ambientColor_2 + _S29.baseColor_1, _S29.opacity_2);
    }
    else
    {
        var _S30 : vec3<f32> = LambertLighting_ambient_0(_S29, _S28, RasterSource_ambientRadiance_0(source_0, _S28));
        var i_4 : u32 = u32(0);
        var radiance_1 : vec3<f32> = _S30;
        for(;;)
        {
            if(i_4 < lights_1)
            {
            }
            else
            {
                break;
            }
            var _S31 : LightSample_0 = RasterSource_light_0(source_0, i_4, _S28);
            var light_4 : LightSample_0 = _S31;
            var shadow_0 : ShadowContext_0 = ISurfaceSource_shadowx24defaultImpl_0(source_0, i_4, _S28, _S31);
            IShaderHooks_shadowx24defaultImpl_0(&(shadow_0));
            light_4.irradiance_0 = light_4.irradiance_0 * vec3<f32>(shadow_0.visibility_0);
            var radiance_2 : vec3<f32> = radiance_1 + LambertLighting_direct_0(_S29, _S28, light_4);
            i_4 = i_4 + u32(1);
            radiance_1 = radiance_2;
        }
        (*f_8).color_0 = vec4<f32>(LambertLighting_resolve_0(radiance_1, _S29) + _S29.emissive_1, _S29.opacity_2);
    }
    var _S32 : vec4<f32> = (*f_8).color_0;
    var opaque_0 : bool = RasterSource_opacity_0(source_0, _S29, &(_S32));
    (*f_8).color_0 = _S32;
    IShaderHooks_litx24defaultImpl_0(&((*f_8)));
    (*f_8).color_0 = StandardOutput_finish_0((*f_8).color_0, _S29, _S28);
    IShaderHooks_outputx24defaultImpl_1(&((*f_8)));
    return opaque_0;
}

fn surfaceShade_1( source_1 : RasterSource_0,  f_9 : ptr<function, FragmentContext_0>,  s_13 : SurfaceSample_0) -> bool
{
    var _S33 : SurfaceSample_0 = s_13;
    _S33.normal_0 = GeometricNormal_normal_0(s_13);
    var _S34 : MaterialSample_0 = HostDrivenMaterial_evaluate_0(_S33);
    var lights_2 : u32 = RasterSource_lightCount_0(source_1, _S33);
    if(lights_2 == u32(0))
    {
        (*f_9).color_0 = vec4<f32>(_S34.ambientColor_2 + _S34.baseColor_1, _S34.opacity_2);
    }
    else
    {
        var _S35 : vec3<f32> = LambertLighting_ambient_0(_S34, _S33, RasterSource_ambientRadiance_0(source_1, _S33));
        var i_5 : u32 = u32(0);
        var radiance_3 : vec3<f32> = _S35;
        for(;;)
        {
            if(i_5 < lights_2)
            {
            }
            else
            {
                break;
            }
            var _S36 : LightSample_0 = RasterSource_light_0(source_1, i_5, _S33);
            var light_5 : LightSample_0 = _S36;
            var shadow_1 : ShadowContext_0 = ISurfaceSource_shadowx24defaultImpl_0(source_1, i_5, _S33, _S36);
            IShaderHooks_shadowx24defaultImpl_0(&(shadow_1));
            light_5.irradiance_0 = light_5.irradiance_0 * vec3<f32>(shadow_1.visibility_0);
            var radiance_4 : vec3<f32> = radiance_3 + LambertLighting_direct_0(_S34, _S33, light_5);
            i_5 = i_5 + u32(1);
            radiance_3 = radiance_4;
        }
        (*f_9).color_0 = vec4<f32>(LambertLighting_resolve_0(radiance_3, _S34) + _S34.emissive_1, _S34.opacity_2);
    }
    var _S37 : vec4<f32> = (*f_9).color_0;
    var opaque_1 : bool = RasterSource_opacity_0(source_1, _S34, &(_S37));
    (*f_9).color_0 = _S37;
    IShaderHooks_litx24defaultImpl_0(&((*f_9)));
    (*f_9).color_0 = StandardOutput_finish_0((*f_9).color_0, _S34, _S33);
    IShaderHooks_outputx24defaultImpl_1(&((*f_9)));
    return opaque_1;
}

fn outputDepth_0( f_10 : FragmentContext_0) -> f32
{
    var _S38 : FragmentContext_0 = f_10;
    IShaderHooks_outputx24defaultImpl_0(&(_S38));
    return _S38.depth_1;
}

fn wrapIndex_0( i_6 : i32,  size_0 : i32,  mode_0 : u32) -> i32
{
    if(mode_0 == u32(1))
    {
        var _S39 : i32 = i_6 % size_0;
        var _S40 : i32 = (_S39 + size_0) % size_0;
        return _S40;
    }
    if(mode_0 == u32(2))
    {
        var _S41 : i32;
        if(i_6 < i32(0))
        {
            _S41 = i32(1);
        }
        else
        {
            _S41 = i32(0);
        }
        var _S42 : i32 = i32(2) * size_0;
        var x_1 : i32 = abs(i_6 + _S41) % _S42;
        if(x_1 >= size_0)
        {
            _S41 = _S42 - x_1 - i32(1);
        }
        else
        {
            _S41 = x_1;
        }
        return _S41;
    }
    return clamp(i_6, i32(0), size_0 - i32(1));
}

fn Texels_texel_0( i_7 : u32) -> vec4<f32>
{
    return texels_0[i_7];
}

fn imageSlice_0( _S43 : i32,  _S44 : f32,  _S45 : f32) -> vec4<f32>
{
    var w_0 : i32 = i32(params_0.image_0.width_0);
    var h_0 : i32 = i32(params_0.image_0.height_0);
    var x0_0 : i32 = i32(floor(_S44));
    var y0_0 : i32 = i32(floor(_S45));
    var fx_0 : f32 = _S44 - f32(x0_0);
    var fy_0 : f32 = _S45 - f32(y0_0);
    var _S46 : u32 = params_0.image_0.wrap1_0;
    var xl_0 : i32 = wrapIndex_0(x0_0, w_0, params_0.image_0.wrap1_0);
    var xu_0 : i32 = wrapIndex_0(x0_0 + i32(1), w_0, _S46);
    var _S47 : u32 = params_0.image_0.wrap2_0;
    var yl_0 : i32 = wrapIndex_0(y0_0, h_0, params_0.image_0.wrap2_0);
    var yu_0 : i32 = wrapIndex_0(y0_0 + i32(1), h_0, _S47);
    var base_1 : i32 = _S43 * h_0;
    var _S48 : i32 = (base_1 + yl_0) * w_0;
    var _S49 : vec4<f32> = Texels_texel_0(u32(_S48 + xl_0));
    var _S50 : i32 = (base_1 + yu_0) * w_0;
    var _S51 : vec4<f32> = Texels_texel_0(u32(_S50 + xl_0));
    var _S52 : vec4<f32> = Texels_texel_0(u32(_S48 + xu_0));
    var _S53 : vec4<f32> = Texels_texel_0(u32(_S50 + xu_0));
    if((params_0.image_0.linearFilter_0) != u32(0))
    {
        var _S54 : vec4<f32> = vec4<f32>(fy_0);
        return mix(mix(_S49, _S51, _S54), mix(_S52, _S53, _S54), vec4<f32>(fx_0));
    }
    var _S55 : vec4<f32>;
    if(fx_0 < 0.5f)
    {
        if(fy_0 < 0.5f)
        {
            _S55 = _S49;
        }
        else
        {
            _S55 = _S51;
        }
    }
    else
    {
        if(fy_0 < 0.5f)
        {
            _S55 = _S52;
        }
        else
        {
            _S55 = _S53;
        }
    }
    return _S55;
}

fn sampleImage_0( _S56 : vec4<f32>) -> vec4<f32>
{
    var a_1 : vec4<f32> = (((_S56) * (mat4x4<f32>(params_0.image_0.inTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.inTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.inTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.inOffset_0;
    var x_2 : f32;
    if((params_0.image_0.wrap1_0) == u32(1))
    {
        var _S57 : f32 = a_1.x;
        x_2 = _S57 - floor(_S57);
    }
    else
    {
        x_2 = a_1.x;
    }
    var y_0 : f32;
    if((params_0.image_0.wrap2_0) == u32(1))
    {
        var _S58 : f32 = a_1.y;
        y_0 = _S58 - floor(_S58);
    }
    else
    {
        y_0 = a_1.y;
    }
    var _S59 : u32 = params_0.image_0.wrap3_0;
    var z_0 : f32;
    if((params_0.image_0.wrap3_0) == u32(1))
    {
        var _S60 : f32 = a_1.z;
        z_0 = _S60 - floor(_S60);
    }
    else
    {
        z_0 = a_1.z;
    }
    var _S61 : f32 = f32(params_0.image_0.width_0);
    var lx_0 : f32 = (x_2 - 0.5f / _S61) * _S61;
    var _S62 : f32 = f32(params_0.image_0.height_0);
    var ly_0 : f32 = (y_0 - 0.5f / _S62) * _S62;
    var _S63 : f32 = f32(params_0.image_0.depth_0);
    var lz_0 : f32 = (z_0 - 0.5f / _S63) * _S63;
    var d_0 : i32 = i32(params_0.image_0.depth_0);
    var z0_0 : i32 = i32(floor(lz_0));
    var fz_0 : f32 = lz_0 - f32(z0_0);
    var _S64 : i32 = wrapIndex_0(z0_0, d_0, _S59);
    var _S65 : vec4<f32> = imageSlice_0(_S64, lx_0, ly_0);
    var v_6 : vec4<f32>;
    if(d_0 == i32(1))
    {
        v_6 = _S65;
    }
    else
    {
        var _S66 : i32 = wrapIndex_0(z0_0 + i32(1), d_0, _S59);
        var _S67 : vec4<f32> = imageSlice_0(_S66, lx_0, ly_0);
        if((params_0.image_0.linearFilter_0) != u32(0))
        {
            v_6 = mix(_S65, _S67, vec4<f32>(fz_0));
        }
        else
        {
            if(fz_0 < 0.5f)
            {
                v_6 = _S65;
            }
            else
            {
                v_6 = _S67;
            }
        }
    }
    return (((v_6) * (mat4x4<f32>(params_0.image_0.outTransform_0.data_0[i32(0)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(0)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(1)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(2)], params_0.image_0.outTransform_0.data_0[i32(0)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(1)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(2)][i32(3)], params_0.image_0.outTransform_0.data_0[i32(3)][i32(3)])))) + params_0.image_0.outOffset_0;
}

fn RasterSource_colors_0( this_10 : RasterSource_0,  f_11 : ptr<function, FragmentContext_0>)
{
    var color_7 : vec4<f32>;
    if((params_0.image_0.enabled_0) != u32(0))
    {
        var _S68 : vec4<f32> = sampleImage_0(this_10.color_2);
        color_7 = _S68;
    }
    else
    {
        color_7 = this_10.color_2;
    }
    var color_8 : vec4<f32> = color_7 * params_0.materialColor_0;
    (*f_11).diffuseColor_0 = color_8.xyz;
    (*f_11).opacity_0 = color_8.w;
    return;
}

fn CameraSample_x24init_0( shadingToClip_1 : mat4x4<f32>,  parallel_2 : bool) -> CameraSample_0
{
    var _S69 : CameraSample_0;
    _S69.shadingToClip_0 = shadingToClip_1;
    _S69.parallel_1 = parallel_2;
    return _S69;
}

fn HostMaterial_x24init_0( baseColor_3 : vec3<f32>,  opacity_4 : f32,  metallic_3 : f32,  roughness_3 : f32,  emissive_3 : vec3<f32>,  ambientColor_4 : vec3<f32>,  specularColor_4 : vec3<f32>,  specularPower_4 : f32) -> HostMaterial_0
{
    var _S70 : HostMaterial_0;
    _S70.baseColor_0 = baseColor_3;
    _S70.opacity_1 = opacity_4;
    _S70.metallic_0 = metallic_3;
    _S70.roughness_0 = roughness_3;
    _S70.emissive_0 = emissive_3;
    _S70.ambientColor_1 = ambientColor_4;
    _S70.specularColor_1 = specularColor_4;
    _S70.specularPower_1 = specularPower_4;
    return _S70;
}

fn SurfaceSample_x24init_0( position_4 : vec3<f32>,  normal_3 : vec3<f32>,  tangent_2 : vec3<f32>,  viewDir_1 : vec3<f32>,  uv_5 : vec2<f32>,  scalar_1 : f32,  fragCoord_4 : vec4<f32>,  primitiveId_5 : u32,  cellId_5 : u32,  frontFacing_2 : bool,  userData_1 : vec4<u32>,  camera_1 : CameraSample_0,  host_1 : HostMaterial_0) -> SurfaceSample_0
{
    var _S71 : SurfaceSample_0;
    _S71.position_1 = position_4;
    _S71.normal_0 = normal_3;
    _S71.tangent_0 = tangent_2;
    _S71.viewDir_0 = viewDir_1;
    _S71.uv_2 = uv_5;
    _S71.scalar_0 = scalar_1;
    _S71.fragCoord_2 = fragCoord_4;
    _S71.primitiveId_2 = primitiveId_5;
    _S71.cellId_2 = cellId_5;
    _S71.frontFacing_1 = frontFacing_2;
    _S71.userData_0 = userData_1;
    _S71.camera_0 = camera_1;
    _S71.host_0 = host_1;
    return _S71;
}

fn surfaceSample_0( f_12 : FragmentContext_0) -> SurfaceSample_0
{
    var _S72 : vec3<f32> = vec3<f32>(0.0f);
    const _S73 : vec3<f32> = vec3<f32>(0.0f, 0.0f, 1.0f);
    var s_14 : SurfaceSample_0 = SurfaceSample_x24init_0(_S72, _S73, _S72, _S73, vec2<f32>(0.0f), 0.0f, vec4<f32>(0.0f), u32(0), u32(0), true, vec4<u32>(u32(0)), CameraSample_x24init_0(mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), false), HostMaterial_x24init_0(vec3<f32>(1.0f), 1.0f, 0.0f, 1.0f, _S72, _S72, _S72, 1.0f));
    var _S74 : vec3<f32> = f_12.positionVC_0.xyz;
    s_14.position_1 = _S74;
    s_14.normal_0 = f_12.normalVC_0;
    s_14.tangent_0 = f_12.tangentVC_0;
    s_14.viewDir_0 = normalize((vec3<f32>(0) - _S74));
    s_14.uv_2 = f_12.uv_0;
    s_14.fragCoord_2 = f_12.fragCoord_0;
    s_14.primitiveId_2 = f_12.primitiveId_0;
    s_14.cellId_2 = f_12.cellId_0;
    s_14.frontFacing_1 = f_12.frontFacing_0;
    s_14.host_0.baseColor_0 = f_12.diffuseColor_0;
    s_14.host_0.ambientColor_1 = f_12.ambientColor_0;
    s_14.host_0.specularColor_1 = f_12.specularColor_0;
    s_14.host_0.specularPower_1 = f_12.specularPower_0;
    s_14.host_0.opacity_1 = f_12.opacity_0;
    return s_14;
}

fn RasterSource_sample_0( this_11 : RasterSource_0,  f_13 : FragmentContext_0) -> SurfaceSample_0
{
    var s_15 : SurfaceSample_0 = surfaceSample_0(f_13);
    s_15.position_1 = (((vec4<f32>(f_13.positionVC_0.xyz, 1.0f)) * (mat4x4<f32>(params_0.modelView_0.data_0[i32(0)][i32(0)], params_0.modelView_0.data_0[i32(1)][i32(0)], params_0.modelView_0.data_0[i32(2)][i32(0)], params_0.modelView_0.data_0[i32(3)][i32(0)], params_0.modelView_0.data_0[i32(0)][i32(1)], params_0.modelView_0.data_0[i32(1)][i32(1)], params_0.modelView_0.data_0[i32(2)][i32(1)], params_0.modelView_0.data_0[i32(3)][i32(1)], params_0.modelView_0.data_0[i32(0)][i32(2)], params_0.modelView_0.data_0[i32(1)][i32(2)], params_0.modelView_0.data_0[i32(2)][i32(2)], params_0.modelView_0.data_0[i32(3)][i32(2)], params_0.modelView_0.data_0[i32(0)][i32(3)], params_0.modelView_0.data_0[i32(1)][i32(3)], params_0.modelView_0.data_0[i32(2)][i32(3)], params_0.modelView_0.data_0[i32(3)][i32(3)])))).xyz;
    s_15.normal_0 = normalize((((vec4<f32>(f_13.normalVC_0, 0.0f)) * (mat4x4<f32>(params_0.normalMatrix_0.data_0[i32(0)][i32(0)], params_0.normalMatrix_0.data_0[i32(1)][i32(0)], params_0.normalMatrix_0.data_0[i32(2)][i32(0)], params_0.normalMatrix_0.data_0[i32(3)][i32(0)], params_0.normalMatrix_0.data_0[i32(0)][i32(1)], params_0.normalMatrix_0.data_0[i32(1)][i32(1)], params_0.normalMatrix_0.data_0[i32(2)][i32(1)], params_0.normalMatrix_0.data_0[i32(3)][i32(1)], params_0.normalMatrix_0.data_0[i32(0)][i32(2)], params_0.normalMatrix_0.data_0[i32(1)][i32(2)], params_0.normalMatrix_0.data_0[i32(2)][i32(2)], params_0.normalMatrix_0.data_0[i32(3)][i32(2)], params_0.normalMatrix_0.data_0[i32(0)][i32(3)], params_0.normalMatrix_0.data_0[i32(1)][i32(3)], params_0.normalMatrix_0.data_0[i32(2)][i32(3)], params_0.normalMatrix_0.data_0[i32(3)][i32(3)])))).xyz);
    var _S75 : vec3<f32>;
    if((params_0.parallel_0) != u32(0))
    {
        _S75 = vec3<f32>(0.0f, 0.0f, 1.0f);
    }
    else
    {
        _S75 = normalize((vec3<f32>(0) - s_15.position_1));
    }
    s_15.viewDir_0 = _S75;
    var _S76 : bool;
    if((params_0.hasNormals_0) == u32(2))
    {
        _S76 = (dot(s_15.normal_0, s_15.viewDir_0)) < 0.0f;
    }
    else
    {
        _S76 = false;
    }
    if(_S76)
    {
        s_15.normal_0 = (vec3<f32>(0) - s_15.normal_0);
    }
    s_15.camera_0.shadingToClip_0 = mat4x4<f32>(params_0.projection_0.data_0[i32(0)][i32(0)], params_0.projection_0.data_0[i32(1)][i32(0)], params_0.projection_0.data_0[i32(2)][i32(0)], params_0.projection_0.data_0[i32(3)][i32(0)], params_0.projection_0.data_0[i32(0)][i32(1)], params_0.projection_0.data_0[i32(1)][i32(1)], params_0.projection_0.data_0[i32(2)][i32(1)], params_0.projection_0.data_0[i32(3)][i32(1)], params_0.projection_0.data_0[i32(0)][i32(2)], params_0.projection_0.data_0[i32(1)][i32(2)], params_0.projection_0.data_0[i32(2)][i32(2)], params_0.projection_0.data_0[i32(3)][i32(2)], params_0.projection_0.data_0[i32(0)][i32(3)], params_0.projection_0.data_0[i32(1)][i32(3)], params_0.projection_0.data_0[i32(2)][i32(3)], params_0.projection_0.data_0[i32(3)][i32(3)]);
    s_15.camera_0.parallel_1 = (params_0.parallel_0) != u32(0);
    return s_15;
}

fn StandardOutput_keep_0( s_16 : SurfaceSample_0) -> bool
{
    return true;
}

fn StandardOutput_depth_0( depth_2 : f32,  s_17 : SurfaceSample_0) -> f32
{
    return depth_2;
}

fn surfaceCoverage_0( source_2 : RasterSource_0,  f_14 : ptr<function, FragmentContext_0>,  s_18 : ptr<function, SurfaceSample_0>) -> bool
{
    var _S77 : bool = IShaderHooks_clipx24defaultImpl_0(&((*f_14)));
    RasterSource_colors_0(source_2, &((*f_14)));
    IShaderHooks_colorx24defaultImpl_0(&((*f_14)));
    ISurfaceSource_geometryx24defaultImpl_0(source_2, &((*f_14)));
    IShaderHooks_normalx24defaultImpl_0(&((*f_14)));
    var _S78 : SurfaceSample_0 = RasterSource_sample_0(source_2, (*f_14));
    (*s_18) = _S78;
    var covered_0 : bool;
    if(!StandardOutput_keep_0(_S78))
    {
        covered_0 = false;
    }
    else
    {
        covered_0 = _S77;
    }
    (*f_14).depth_1 = StandardOutput_depth_0(ISurfaceSource_depthx24defaultImpl_0(source_2, (*f_14), (*s_18)), (*s_18));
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
    var _S79 : RoundPrimitive_0;
    _S79.p0_0 = p0_1;
    _S79.r0_0 = r0_1;
    _S79.p1_0 = p1_1;
    _S79.r1_0 = r1_1;
    _S79.c0_0 = c0_1;
    _S79.c1_0 = c1_1;
    _S79.caps_0 = caps_1;
    return _S79;
}

fn getColor_0( i_8 : u32) -> vec4<f32>
{
    var _S80 : u32 = i_8 * u32(4);
    return vec4<f32>(colors_0[_S80], colors_0[_S80 + u32(1)], colors_0[_S80 + u32(2)], colors_0[_S80 + u32(3)]);
}

fn fetchRound_0( i_9 : u32) -> RoundPrimitive_0
{
    var _S81 : vec3<f32> = vec3<f32>(0.0f);
    var _S82 : vec4<f32> = vec4<f32>(1.0f);
    var p_0 : RoundPrimitive_0 = RoundPrimitive_x24init_0(_S81, 0.0f, _S81, 0.0f, _S82, _S82, u32(0));
    var _S83 : u32 = i_9 * u32(8);
    p_0.p0_0 = vec3<f32>(positions_0[_S83], positions_0[_S83 + u32(1)], positions_0[_S83 + u32(2)]);
    p_0.r0_0 = positions_0[_S83 + u32(3)];
    p_0.p1_0 = vec3<f32>(positions_0[_S83 + u32(4)], positions_0[_S83 + u32(5)], positions_0[_S83 + u32(6)]);
    p_0.r1_0 = positions_0[_S83 + u32(7)];
    if((params_0.hasColors_0) != u32(0))
    {
        var _S84 : u32 = i_9 * u32(2);
        p_0.c0_0 = getColor_0(_S84);
        p_0.c1_0 = getColor_0(_S84 + u32(1));
    }
    p_0.caps_0 = indices_0[i_9];
    return p_0;
}

fn roundBounds_0( p_1 : RoundPrimitive_0,  mvp_1 : mat4x4<f32>,  width_2 : u32,  height_2 : u32,  box_0 : ptr<function, vec4<i32>>) -> bool
{
    var W_0 : f32 = f32(width_2);
    var H_0 : f32 = f32(height_2);
    var _S85 : vec3<f32> = vec3<f32>(p_1.r0_0);
    var _S86 : vec3<f32> = vec3<f32>(p_1.r1_0);
    var _S87 : vec3<f32> = min(p_1.p0_0 - _S85, p_1.p1_0 - _S86);
    var _S88 : vec3<f32> = max(p_1.p0_0 + _S85, p_1.p1_0 + _S86);
    var _S89 : vec2<f32> = vec2<f32>(W_0, H_0);
    const _S90 : vec2<f32> = vec2<f32>(-1.0f, -1.0f);
    var smin_0 : vec2<f32> = _S89;
    var smax_0 : vec2<f32> = _S90;
    var behind_0 : bool = false;
    var i_10 : u32 = u32(0);
    for(;;)
    {
        if(i_10 < u32(8))
        {
        }
        else
        {
            break;
        }
        var _S91 : f32;
        if(((i_10 & (u32(1)))) != u32(0))
        {
            _S91 = _S88.x;
        }
        else
        {
            _S91 = _S87.x;
        }
        var _S92 : f32;
        if(((i_10 & (u32(2)))) != u32(0))
        {
            _S92 = _S88.y;
        }
        else
        {
            _S92 = _S87.y;
        }
        var _S93 : f32;
        if(((i_10 & (u32(4)))) != u32(0))
        {
            _S93 = _S88.z;
        }
        else
        {
            _S93 = _S87.z;
        }
        var clip_0 : vec4<f32> = (((vec4<f32>(vec3<f32>(_S91, _S92, _S93), 1.0f)) * (mvp_1)));
        var _S94 : f32 = clip_0.w;
        if(_S94 <= 9.99999997475242708e-07f)
        {
            behind_0 = true;
            i_10 = i_10 + u32(1);
            continue;
        }
        var ndc_0 : vec2<f32> = clip_0.xy / vec2<f32>(_S94);
        var s_19 : vec2<f32> = vec2<f32>((ndc_0.x * 0.5f + 0.5f) * W_0, (1.0f - (ndc_0.y * 0.5f + 0.5f)) * H_0);
        var _S95 : vec2<f32> = max(smax_0, s_19);
        smin_0 = min(smin_0, s_19);
        smax_0 = _S95;
        i_10 = i_10 + u32(1);
    }
    if(behind_0)
    {
        smin_0 = vec2<f32>(0.0f, 0.0f);
        smax_0 = _S89;
    }
    var _S96 : i32 = i32(max(floor(smin_0.x), 0.0f));
    var _S97 : i32 = i32(min(smax_0.x, W_0 - 1.0f));
    (*box_0) = vec4<i32>(_S96, i32(max(floor(smin_0.y), 0.0f)), _S97, i32(min(smax_0.y, H_0 - 1.0f)));
    if(_S96 <= _S97)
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
     normal_4 : vec3<f32>,
     u_0 : f32,
     depth_3 : f32,
     front_0 : bool,
};

fn RoundHit_x24init_0( position_6 : vec3<f32>,  normal_5 : vec3<f32>,  u_1 : f32,  depth_4 : f32,  front_1 : bool) -> RoundHit_0
{
    var _S98 : RoundHit_0;
    _S98.position_5 = position_6;
    _S98.normal_4 = normal_5;
    _S98.u_0 = u_1;
    _S98.depth_3 = depth_4;
    _S98.front_0 = front_1;
    return _S98;
}

fn pixelToNdc_0( pixel_1 : vec2<f32>,  viewport_1 : vec2<f32>) -> vec2<f32>
{
    return vec2<f32>(pixel_1.x / viewport_1.x * 2.0f - 1.0f, 1.0f - pixel_1.y / viewport_1.y * 2.0f);
}

struct Ray_0
{
     origin_0 : vec3<f32>,
     direction_3 : vec3<f32>,
     tMax_0 : f32,
};

fn Ray_x24init_0( origin_1 : vec3<f32>,  direction_4 : vec3<f32>,  tMax_1 : f32) -> Ray_0
{
    var _S99 : Ray_0;
    _S99.origin_0 = origin_1;
    _S99.direction_3 = direction_4;
    _S99.tMax_0 = tMax_1;
    return _S99;
}

fn unprojectRay_0( clipToSpace_0 : mat4x4<f32>,  ndc_1 : vec2<f32>) -> Ray_0
{
    var a_2 : vec4<f32> = (((vec4<f32>(ndc_1, 0.0f, 1.0f)) * (clipToSpace_0)));
    var b_0 : vec4<f32> = (((vec4<f32>(ndc_1, 1.0f, 1.0f)) * (clipToSpace_0)));
    var ray_0 : Ray_0 = Ray_x24init_0(vec3<f32>(0.0f), vec3<f32>(0.0f, 0.0f, -1.0f), 3.39999995214436425e+38f);
    var _S100 : vec3<f32> = a_2.xyz / vec3<f32>(a_2.w);
    ray_0.origin_0 = _S100;
    var span_0 : vec3<f32> = b_0.xyz / vec3<f32>(b_0.w) - _S100;
    var _S101 : f32 = length(span_0);
    ray_0.tMax_0 = _S101;
    ray_0.direction_3 = span_0 / vec3<f32>(_S101);
    return ray_0;
}

struct Hit_0
{
     t_0 : f32,
     normal_6 : vec3<f32>,
     u_2 : f32,
};

fn Hit_x24init_0( t_1 : f32,  normal_7 : vec3<f32>,  u_3 : f32) -> Hit_0
{
    var _S102 : Hit_0;
    _S102.t_0 = t_1;
    _S102.normal_6 = normal_7;
    _S102.u_2 = u_3;
    return _S102;
}

fn closer_0( ray_1 : Ray_0,  hit_0 : Hit_0,  t_2 : f32) -> bool
{
    var _S103 : bool;
    if(t_2 >= 0.0f)
    {
        _S103 = t_2 < (min(ray_1.tMax_0, hit_0.t_0));
    }
    else
    {
        _S103 = false;
    }
    return _S103;
}

fn intersectSphere_0( ray_2 : Ray_0,  center_0 : vec3<f32>,  radius_0 : f32,  hit_1 : ptr<function, Hit_0>) -> bool
{
    var f_15 : vec3<f32> = ray_2.origin_0 - center_0;
    var b_1 : f32 = - dot(f_15, ray_2.direction_3);
    var l_1 : vec3<f32> = f_15 + vec3<f32>(b_1) * ray_2.direction_3;
    var _S104 : f32 = radius_0 * radius_0;
    var disc_0 : f32 = _S104 - dot(l_1, l_1);
    var _S105 : bool;
    if(radius_0 <= 0.0f)
    {
        _S105 = true;
    }
    else
    {
        _S105 = disc_0 < 0.0f;
    }
    if(_S105)
    {
        return false;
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
        t0_0 = (dot(f_15, f_15) - _S104) / q_0;
    }
    else
    {
        t0_0 = 0.0f;
    }
    var _S106 : f32 = min(t0_0, q_0);
    var t_3 : f32;
    if(_S106 >= 0.0f)
    {
        t_3 = _S106;
    }
    else
    {
        t_3 = max(t0_0, q_0);
    }
    if(!closer_0(ray_2, (*hit_1), t_3))
    {
        return false;
    }
    (*hit_1).t_0 = t_3;
    (*hit_1).normal_6 = (f_15 + vec3<f32>(t_3) * ray_2.direction_3) / vec3<f32>(radius_0);
    (*hit_1).u_2 = 0.0f;
    return true;
}

fn intersectSphere_1( ray_3 : Ray_0,  center_1 : vec3<f32>,  radius_1 : f32,  hit_2 : ptr<function, Hit_0>) -> bool
{
    var f_16 : vec3<f32> = ray_3.origin_0 - center_1;
    var b_2 : f32 = - dot(f_16, ray_3.direction_3);
    var l_2 : vec3<f32> = f_16 + vec3<f32>(b_2) * ray_3.direction_3;
    var _S107 : f32 = radius_1 * radius_1;
    var disc_1 : f32 = _S107 - dot(l_2, l_2);
    var _S108 : bool;
    if(radius_1 <= 0.0f)
    {
        _S108 = true;
    }
    else
    {
        _S108 = disc_1 < 0.0f;
    }
    if(_S108)
    {
        return false;
    }
    var t0_1 : f32;
    if(b_2 >= 0.0f)
    {
        t0_1 = 1.0f;
    }
    else
    {
        t0_1 = -1.0f;
    }
    var q_1 : f32 = b_2 + t0_1 * sqrt(disc_1);
    if(q_1 != 0.0f)
    {
        t0_1 = (dot(f_16, f_16) - _S107) / q_1;
    }
    else
    {
        t0_1 = 0.0f;
    }
    var _S109 : f32 = min(t0_1, q_1);
    var t_4 : f32;
    if(_S109 >= 0.0f)
    {
        t_4 = _S109;
    }
    else
    {
        t_4 = max(t0_1, q_1);
    }
    if(!closer_0(ray_3, (*hit_2), t_4))
    {
        return false;
    }
    (*hit_2).t_0 = t_4;
    (*hit_2).normal_6 = (f_16 + vec3<f32>(t_4) * ray_3.direction_3) / vec3<f32>(radius_1);
    (*hit_2).u_2 = 0.0f;
    return true;
}

fn intersectCone_0( ray_4 : Ray_0,  p0_2 : vec3<f32>,  r0_2 : f32,  p1_2 : vec3<f32>,  r1_2 : f32,  hit_3 : ptr<function, Hit_0>) -> bool
{
    var ba_0 : vec3<f32> = p1_2 - p0_2;
    var oa_0 : vec3<f32> = ray_4.origin_0 - p0_2;
    var m0_0 : f32 = dot(ba_0, ba_0);
    var found_0 : bool;
    if(m0_0 <= 0.0f)
    {
        found_0 = true;
    }
    else
    {
        found_0 = (max(r0_2, r1_2)) <= 0.0f;
    }
    if(found_0)
    {
        return false;
    }
    var m1_0 : f32 = dot(oa_0, ba_0);
    var m2_0 : f32 = dot(ray_4.direction_3, ba_0);
    var rr_0 : f32 = r0_2 - r1_2;
    var hy_0 : f32 = m0_0 + rr_0 * rr_0;
    var _S110 : f32 = m0_0 * m0_0;
    var k2_0 : f32 = _S110 - m2_0 * m2_0 * hy_0;
    var _S111 : f32 = m0_0 * r0_2;
    var k1_0 : f32 = _S110 * dot(ray_4.direction_3, oa_0) - m1_0 * m2_0 * hy_0 + _S111 * rr_0 * m2_0;
    var k0_0 : f32 = _S110 * dot(oa_0, oa_0) - m1_0 * m1_0 * hy_0 + _S111 * (2.0f * rr_0 * m1_0 - _S111);
    var t0_2 : f32;
    var t1_0 : f32;
    if((abs(k2_0)) > (9.99999997475242708e-07f * m0_0 * m0_0))
    {
        var h_1 : f32 = k1_0 * k1_0 - k2_0 * k0_0;
        if(h_1 < 0.0f)
        {
            return false;
        }
        var sh_0 : f32 = sqrt(h_1);
        var _S112 : f32 = - k1_0;
        var _S113 : f32 = (_S112 + sh_0) / k2_0;
        t0_2 = (_S112 - sh_0) / k2_0;
        t1_0 = _S113;
    }
    else
    {
        var _S114 : f32 = 0.0f;
        if((abs(k1_0)) > 0.0f)
        {
            _S114 = -0.5f * k0_0 / k1_0;
        }
        else
        {
            return false;
        }
        t0_2 = _S114;
        t1_0 = _S114;
    }
    found_0 = false;
    var i_11 : u32 = u32(0);
    for(;;)
    {
        if(i_11 < u32(2))
        {
        }
        else
        {
            break;
        }
        var t_5 : f32;
        if(i_11 == u32(0))
        {
            t_5 = t0_2;
        }
        else
        {
            t_5 = t1_0;
        }
        var y_1 : f32 = m1_0 + t_5 * m2_0;
        var _S115 : bool;
        if(!closer_0(ray_4, (*hit_3), t_5))
        {
            _S115 = true;
        }
        else
        {
            _S115 = y_1 < 0.0f;
        }
        var _S116 : bool;
        if(_S115)
        {
            _S116 = true;
        }
        else
        {
            _S116 = y_1 > m0_0;
        }
        if(_S116)
        {
            i_11 = i_11 + u32(1);
            continue;
        }
        (*hit_3).t_0 = t_5;
        var _S117 : vec3<f32> = vec3<f32>(m0_0);
        (*hit_3).normal_6 = normalize(_S117 * (_S117 * (oa_0 + vec3<f32>(t_5) * ray_4.direction_3) + vec3<f32>(rr_0) * ba_0 * vec3<f32>(r0_2)) - ba_0 * vec3<f32>(hy_0) * vec3<f32>(y_1));
        (*hit_3).u_2 = y_1 / m0_0;
        found_0 = true;
        i_11 = i_11 + u32(1);
    }
    return found_0;
}

fn intersectCurveSegment_0( ray_5 : Ray_0,  p0_3 : vec3<f32>,  r0_3 : f32,  p1_3 : vec3<f32>,  r1_3 : f32,  hit_4 : ptr<function, Hit_0>) -> bool
{
    var _S118 : bool = intersectCone_0(ray_5, p0_3, r0_3, p1_3, r1_3, &((*hit_4)));
    var _S119 : bool = intersectSphere_1(ray_5, p0_3, r0_3, &((*hit_4)));
    var found_1 : bool;
    if(_S119)
    {
        found_1 = true;
    }
    else
    {
        found_1 = _S118;
    }
    var _S120 : bool = intersectSphere_1(ray_5, p1_3, r1_3, &((*hit_4)));
    if(_S120)
    {
        (*hit_4).u_2 = 1.0f;
        found_1 = true;
    }
    return found_1;
}

fn Ray_at_0( this_12 : Ray_0,  t_6 : f32) -> vec3<f32>
{
    return this_12.origin_0 + vec3<f32>(t_6) * this_12.direction_3;
}

fn intersectDisc_0( ray_6 : Ray_0,  center_2 : vec3<f32>,  normal_8 : vec3<f32>,  radius_2 : f32,  hit_5 : ptr<function, Hit_0>) -> bool
{
    var denom_0 : f32 = dot(ray_6.direction_3, normal_8);
    var _S121 : bool;
    if(radius_2 <= 0.0f)
    {
        _S121 = true;
    }
    else
    {
        _S121 = denom_0 == 0.0f;
    }
    if(_S121)
    {
        return false;
    }
    var t_7 : f32 = dot(center_2 - ray_6.origin_0, normal_8) / denom_0;
    var x_3 : vec3<f32> = Ray_at_0(ray_6, t_7) - center_2;
    if(!closer_0(ray_6, (*hit_5), t_7))
    {
        _S121 = true;
    }
    else
    {
        _S121 = (dot(x_3, x_3)) > (radius_2 * radius_2);
    }
    if(_S121)
    {
        return false;
    }
    (*hit_5).t_0 = t_7;
    (*hit_5).normal_6 = normal_8;
    (*hit_5).u_2 = 0.0f;
    return true;
}

fn intersectCappedCone_0( ray_7 : Ray_0,  p0_4 : vec3<f32>,  r0_4 : f32,  p1_4 : vec3<f32>,  r1_4 : f32,  caps_2 : u32,  hit_6 : ptr<function, Hit_0>) -> bool
{
    var found_2 : bool = intersectCone_0(ray_7, p0_4, r0_4, p1_4, r1_4, &((*hit_6)));
    var ba_1 : vec3<f32> = p1_4 - p0_4;
    if((dot(ba_1, ba_1)) <= 0.0f)
    {
        return found_2;
    }
    var axis_0 : vec3<f32> = normalize(ba_1);
    var found_3 : bool;
    if(((caps_2 & (u32(1)))) != u32(0))
    {
        var _S122 : bool = intersectDisc_0(ray_7, p0_4, (vec3<f32>(0) - axis_0), r0_4, &((*hit_6)));
        found_3 = _S122;
    }
    else
    {
        found_3 = false;
    }
    if(found_3)
    {
        found_3 = true;
    }
    else
    {
        found_3 = found_2;
    }
    var _S123 : bool;
    if(((caps_2 & (u32(2)))) != u32(0))
    {
        var _S124 : bool = intersectDisc_0(ray_7, p1_4, axis_0, r1_4, &((*hit_6)));
        _S123 = _S124;
    }
    else
    {
        _S123 = false;
    }
    if(_S123)
    {
        (*hit_6).u_2 = 1.0f;
        found_3 = true;
    }
    return found_3;
}

fn roundIntersect_0( shape_1 : u32,  p_2 : RoundPrimitive_0,  ray_8 : Ray_0) -> Hit_0
{
    var hit_7 : Hit_0 = Hit_x24init_0(3.39999995214436425e+38f, vec3<f32>(0.0f, 0.0f, 1.0f), 0.0f);
    if(shape_1 == u32(1))
    {
        var _S125 : bool = intersectSphere_0(ray_8, p_2.p0_0, p_2.r0_0, &(hit_7));
    }
    else
    {
        if(shape_1 == u32(4))
        {
            var _S126 : bool = intersectCurveSegment_0(ray_8, p_2.p0_0, p_2.r0_0, p_2.p1_0, p_2.r1_0, &(hit_7));
        }
        else
        {
            var _S127 : bool = intersectCappedCone_0(ray_8, p_2.p0_0, p_2.r0_0, p_2.p1_0, p_2.r1_0, p_2.caps_0, &(hit_7));
        }
    }
    return hit_7;
}

fn Hit_found_0( this_13 : Hit_0) -> bool
{
    return (this_13.t_0) < 3.39999995214436425e+38f;
}

fn roundHit_0( shape_2 : u32,  p_3 : RoundPrimitive_0,  clipToModel_1 : mat4x4<f32>,  mvp_2 : mat4x4<f32>,  width_3 : u32,  height_3 : u32,  px_0 : i32,  py_0 : i32,  exit_0 : bool,  h_2 : ptr<function, RoundHit_0>) -> bool
{
    (*h_2) = RoundHit_x24init_0(vec3<f32>(0.0f), vec3<f32>(0.0f, 0.0f, 1.0f), 0.0f, 0.0f, true);
    var _S128 : Ray_0 = unprojectRay_0(clipToModel_1, pixelToNdc_0(vec2<f32>(f32(px_0), f32(py_0)) + vec2<f32>(0.5f), vec2<f32>(f32(width_3), f32(height_3))));
    var ray_9 : Ray_0 = _S128;
    var hit_8 : Hit_0 = roundIntersect_0(shape_2, p_3, _S128);
    if(!Hit_found_0(hit_8))
    {
        return false;
    }
    var hit_9 : Hit_0;
    if(exit_0)
    {
        var start_0 : f32 = hit_8.t_0 + 0.00009999999747379f * max(p_3.r0_0, p_3.r1_0);
        ray_9.origin_0 = Ray_at_0(ray_9, start_0);
        ray_9.tMax_0 = ray_9.tMax_0 - start_0;
        var hit_10 : Hit_0 = roundIntersect_0(shape_2, p_3, ray_9);
        if(!Hit_found_0(hit_10))
        {
            return false;
        }
        hit_9 = hit_10;
    }
    else
    {
        hit_9 = hit_8;
    }
    var _S129 : vec3<f32> = Ray_at_0(ray_9, hit_9.t_0);
    (*h_2).position_5 = _S129;
    (*h_2).normal_4 = hit_9.normal_6;
    (*h_2).u_0 = hit_9.u_2;
    (*h_2).front_0 = (dot(hit_9.normal_6, ray_9.direction_3)) < 0.0f;
    var clip_1 : vec4<f32> = (((vec4<f32>(_S129, 1.0f)) * (mvp_2)));
    var _S130 : f32 = clip_1.w;
    if(_S130 <= 0.0f)
    {
        return false;
    }
    var _S131 : f32 = clip_1.z / _S130;
    (*h_2).depth_3 = _S131;
    var _S132 : bool;
    if(_S131 >= 0.0f)
    {
        _S132 = ((*h_2).depth_3) <= 1.0f;
    }
    else
    {
        _S132 = false;
    }
    return _S132;
}

fn RasterSource_x24init_0( color_9 : vec4<f32>) -> RasterSource_0
{
    var _S133 : RasterSource_0;
    _S133.color_2 = color_9;
    return _S133;
}

fn FragmentContext_x24init_0( positionVC_3 : vec4<f32>,  normalVC_3 : vec3<f32>,  tangentVC_1 : vec3<f32>,  uv_6 : vec2<f32>,  ambientColor_5 : vec3<f32>,  diffuseColor_1 : vec3<f32>,  specularColor_5 : vec3<f32>,  specularPower_5 : f32,  opacity_5 : f32,  color_10 : vec4<f32>,  depth_5 : f32,  ids_1 : vec4<u32>,  fragCoord_5 : vec4<f32>,  primitiveId_6 : u32,  cellId_6 : u32,  instanceId_3 : u32,  frontFacing_3 : bool,  positionMC_3 : vec3<f32>,  modelToClip_4 : mat4x4<f32>,  viewport_2 : vec2<f32>) -> FragmentContext_0
{
    var _S134 : FragmentContext_0;
    _S134.positionVC_0 = positionVC_3;
    _S134.normalVC_0 = normalVC_3;
    _S134.tangentVC_0 = tangentVC_1;
    _S134.uv_0 = uv_6;
    _S134.ambientColor_0 = ambientColor_5;
    _S134.diffuseColor_0 = diffuseColor_1;
    _S134.specularColor_0 = specularColor_5;
    _S134.specularPower_0 = specularPower_5;
    _S134.opacity_0 = opacity_5;
    _S134.color_0 = color_10;
    _S134.depth_1 = depth_5;
    _S134.ids_0 = ids_1;
    _S134.fragCoord_0 = fragCoord_5;
    _S134.primitiveId_0 = primitiveId_6;
    _S134.cellId_0 = cellId_6;
    _S134.instanceId_0 = instanceId_3;
    _S134.frontFacing_0 = frontFacing_3;
    _S134.positionMC_0 = positionMC_3;
    _S134.modelToClip_0 = modelToClip_4;
    _S134.viewport_0 = viewport_2;
    return _S134;
}

fn roundFragment_0( h_3 : RoundHit_0,  id_0 : u32,  px_1 : i32,  py_1 : i32) -> FragmentContext_0
{
    const _S135 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S136 : vec3<f32> = vec3<f32>(0.0f);
    var f_17 : FragmentContext_0 = FragmentContext_x24init_0(_S135, vec3<f32>(0.0f, 0.0f, 1.0f), _S136, vec2<f32>(0.0f), _S136, vec3<f32>(1.0f), _S136, 1.0f, 1.0f, _S135, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), u32(0), true, _S136, mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), vec2<f32>(1.0f));
    f_17.positionVC_0 = vec4<f32>(h_3.position_5, 1.0f);
    f_17.normalVC_0 = h_3.normal_4;
    f_17.uv_0 = vec2<f32>(h_3.u_0, 0.0f);
    f_17.fragCoord_0 = vec4<f32>(f32(px_1) + 0.5f, f32(py_1) + 0.5f, h_3.depth_3, 1.0f);
    f_17.depth_1 = h_3.depth_3;
    f_17.primitiveId_0 = id_0;
    f_17.cellId_0 = id_0;
    f_17.frontFacing_0 = h_3.front_0;
    return f_17;
}

fn fragmentDepth_0( source_3 : RasterSource_0,  f_18 : ptr<function, FragmentContext_0>,  s_20 : ptr<function, SurfaceSample_0>,  depth_6 : ptr<function, f32>) -> bool
{
    (*depth_6) = (*f_18).depth_1;
    var _S137 : bool = surfaceCoverage_0(source_3, &((*f_18)), &((*s_20)));
    if(!_S137)
    {
        return false;
    }
    (*depth_6) = outputDepth_0((*f_18));
    return true;
}

fn fragmentDepth_1( source_4 : RasterSource_0,  f_19 : ptr<function, FragmentContext_0>,  s_21 : ptr<function, SurfaceSample_0>,  depth_7 : ptr<function, f32>) -> bool
{
    (*depth_7) = (*f_19).depth_1;
    var _S138 : bool = surfaceCoverage_0(source_4, &((*f_19)), &((*s_21)));
    if(!_S138)
    {
        return false;
    }
    (*depth_7) = outputDepth_0((*f_19));
    return true;
}

fn depthToU32_0( d_1 : f32) -> u32
{
    return (bitcast<u32>((clamp(d_1, 0.0f, 1.0f))));
}

fn peelVisible_0( pixIdx_0 : u32,  d_2 : u32) -> bool
{
    var n_2 : u32 = params_0.width_1 * params_0.height_1;
    var _S139 : u32 = d_2 + u32(256);
    var _S140 : u32 = atomicLoad(&(depthBufI_0[pixIdx_0]));
    if(_S139 >= _S140)
    {
        return false;
    }
    var _S141 : bool;
    if((params_0.peelPrevious_0) == u32(0))
    {
        _S141 = true;
    }
    else
    {
        var _S142 : u32 = atomicLoad(&(depthBufI_0[pixIdx_0 + params_0.peelPrevious_0 * n_2]));
        _S141 = d_2 > (_S142 + u32(256));
    }
    return _S141;
}

fn writeDepth_0( pixIdx_1 : u32,  depth_8 : f32)
{
    var d_3 : u32 = depthToU32_0(depth_8);
    if((params_0.peelSlice_0) == u32(0))
    {
        var _S143 : u32 = atomicMin(&(depthBufI_0[pixIdx_1]), d_3);
    }
    else
    {
        var _S144 : bool = peelVisible_0(pixIdx_1, d_3);
        if(_S144)
        {
            var _S145 : u32 = atomicMin(&(depthBufI_0[pixIdx_1 + params_0.peelSlice_0 * params_0.width_1 * params_0.height_1]), d_3);
        }
    }
    return;
}

fn depthMatches_0( pixIdx_2 : u32,  depth_9 : f32) -> bool
{
    var d_4 : u32 = depthToU32_0(depth_9);
    var _S146 : bool;
    if((params_0.peelSlice_0) != u32(0))
    {
        var _S147 : bool = peelVisible_0(pixIdx_2, d_4);
        _S146 = !_S147;
    }
    else
    {
        _S146 = false;
    }
    if(_S146)
    {
        return false;
    }
    var _S148 : u32 = atomicLoad(&(depthBufI_0[pixIdx_2 + params_0.peelSlice_0 * params_0.width_1 * params_0.height_1]));
    return d_4 <= (_S148 + u32(256));
}

fn writeColor_0( pixIdx_3 : u32,  f_20 : FragmentContext_0,  s_22 : SurfaceSample_0,  albedo_1 : vec3<f32>)
{
    if((params_0.peelSlice_0) == u32(0))
    {
        colorBuf_0[pixIdx_3] = f_20.color_0;
        storeAux_0(params_0.auxMask_0, pixIdx_3, f_20.primitiveId_0, params_0.drawId_0, s_22.normal_0, albedo_1);
        return;
    }
    var at_0 : u32 = pixIdx_3 + params_0.width_1 * params_0.height_1;
    var _S149 : f32 = colorBuf_0[at_0].w;
    var _S150 : f32 = f_20.color_0.w;
    colorBuf_0[at_0] = vec4<f32>(colorBuf_0[at_0].xyz + vec3<f32>((_S149 * _S150)) * f_20.color_0.xyz, _S149 * (1.0f - _S150));
    if((params_0.peelSlice_0) == u32(1))
    {
        storeAux_0(params_0.auxMask_0, pixIdx_3, f_20.primitiveId_0, params_0.drawId_0, s_22.normal_0, albedo_1);
    }
    return;
}

fn roundPass_0( idx_0 : u32,  depthPass_0 : bool)
{
    if(idx_0 >= (params_0.numPrimitives_0))
    {
        return;
    }
    var p_4 : RoundPrimitive_0 = fetchRound_0(idx_0);
    var box_1 : vec4<i32>;
    var _S151 : bool = roundBounds_0(p_4, mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]), params_0.width_1, params_0.height_1, &(box_1));
    if(!_S151)
    {
        return;
    }
    var py_2 : i32 = box_1.y;
    for(;;)
    {
        if(py_2 <= (box_1.w))
        {
        }
        else
        {
            break;
        }
        var px_2 : i32 = box_1.x;
        for(;;)
        {
            if(px_2 <= (box_1.z))
            {
            }
            else
            {
                break;
            }
            var side_0 : u32 = u32(0);
            for(;;)
            {
                var _S152 : u32;
                if((params_0.peelSlice_0) != u32(0))
                {
                    _S152 = u32(2);
                }
                else
                {
                    _S152 = u32(1);
                }
                if(side_0 < _S152)
                {
                }
                else
                {
                    break;
                }
                var h_4 : RoundHit_0;
                var _S153 : bool = roundHit_0(params_0.shape_0, p_4, mat4x4<f32>(params_0.clipToModel_0.data_0[i32(0)][i32(0)], params_0.clipToModel_0.data_0[i32(1)][i32(0)], params_0.clipToModel_0.data_0[i32(2)][i32(0)], params_0.clipToModel_0.data_0[i32(3)][i32(0)], params_0.clipToModel_0.data_0[i32(0)][i32(1)], params_0.clipToModel_0.data_0[i32(1)][i32(1)], params_0.clipToModel_0.data_0[i32(2)][i32(1)], params_0.clipToModel_0.data_0[i32(3)][i32(1)], params_0.clipToModel_0.data_0[i32(0)][i32(2)], params_0.clipToModel_0.data_0[i32(1)][i32(2)], params_0.clipToModel_0.data_0[i32(2)][i32(2)], params_0.clipToModel_0.data_0[i32(3)][i32(2)], params_0.clipToModel_0.data_0[i32(0)][i32(3)], params_0.clipToModel_0.data_0[i32(1)][i32(3)], params_0.clipToModel_0.data_0[i32(2)][i32(3)], params_0.clipToModel_0.data_0[i32(3)][i32(3)]), mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]), params_0.width_1, params_0.height_1, px_2, py_2, side_0 == u32(1), &(h_4));
                if(!_S153)
                {
                    break;
                }
                var source_5 : RasterSource_0 = RasterSource_x24init_0(mix(p_4.c0_0, p_4.c1_0, vec4<f32>(h_4.u_0)));
                var f_21 : FragmentContext_0 = roundFragment_0(h_4, idx_0, px_2, py_2);
                var s_23 : SurfaceSample_0;
                var depth_10 : f32;
                var _S154 : bool = fragmentDepth_0(source_5, &(f_21), &(s_23), &(depth_10));
                if(!_S154)
                {
                    side_0 = side_0 + u32(1);
                    continue;
                }
                var pixIdx_4 : u32 = u32(py_2) * params_0.width_1 + u32(px_2);
                if(depthPass_0)
                {
                    writeDepth_0(pixIdx_4, depth_10);
                    side_0 = side_0 + u32(1);
                    continue;
                }
                var _S155 : bool = depthMatches_0(pixIdx_4, depth_10);
                if(!_S155)
                {
                    side_0 = side_0 + u32(1);
                    continue;
                }
                var albedo_2 : vec3<f32> = f_21.diffuseColor_0;
                var _S156 : bool = surfaceShade_0(source_5, &(f_21), s_23);
                if(!_S156)
                {
                    side_0 = side_0 + u32(1);
                    continue;
                }
                writeColor_0(pixIdx_4, f_21, s_23, albedo_2);
                side_0 = side_0 + u32(1);
            }
            px_2 = px_2 + i32(1);
        }
        py_2 = py_2 + i32(1);
    }
    return;
}

fn VertexSample_x24init_0( position_7 : vec3<f32>,  normal_9 : vec3<f32>,  tangent_3 : vec3<f32>,  uv_7 : vec2<f32>,  color_11 : vec4<f32>,  pointId_3 : u32,  cellId_7 : u32,  primitiveId_7 : u32,  modelToClip_5 : mat4x4<f32>) -> VertexSample_0
{
    var _S157 : VertexSample_0;
    _S157.position_2 = position_7;
    _S157.normal_1 = normal_9;
    _S157.tangent_1 = tangent_3;
    _S157.uv_3 = uv_7;
    _S157.color_3 = color_11;
    _S157.pointId_1 = pointId_3;
    _S157.cellId_3 = cellId_7;
    _S157.primitiveId_3 = primitiveId_7;
    _S157.modelToClip_2 = modelToClip_5;
    return _S157;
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
    var _S158 : ScreenTriangle_0;
    _S158.s0_0 = s0_1;
    _S158.s1_0 = s1_1;
    _S158.s2_0 = s2_1;
    _S158.ndc0_0 = ndc0_1;
    _S158.ndc1_0 = ndc1_1;
    _S158.ndc2_0 = ndc2_1;
    _S158.area_0 = area_1;
    _S158.minX_0 = minX_1;
    _S158.maxX_0 = maxX_1;
    _S158.minY_0 = minY_1;
    _S158.maxY_0 = maxY_1;
    return _S158;
}

struct Triangle_0
{
     v0_0 : VertexSample_0,
     v1_0 : VertexSample_0,
     v2_0 : VertexSample_0,
     t_8 : ScreenTriangle_0,
     faceNormal_0 : vec3<f32>,
     opposite_0 : vec4<f32>,
     id_1 : u32,
};

fn Triangle_x24init_0( v0_1 : VertexSample_0,  v1_1 : VertexSample_0,  v2_1 : VertexSample_0,  t_9 : ScreenTriangle_0,  faceNormal_1 : vec3<f32>,  opposite_1 : vec4<f32>,  id_2 : u32) -> Triangle_0
{
    var _S159 : Triangle_0;
    _S159.v0_0 = v0_1;
    _S159.v1_0 = v1_1;
    _S159.v2_0 = v2_1;
    _S159.t_8 = t_9;
    _S159.faceNormal_0 = faceNormal_1;
    _S159.opposite_0 = opposite_1;
    _S159.id_1 = id_2;
    return _S159;
}

fn primitiveOf_0( triIdx_0 : u32) -> u32
{
    var _S160 : u32;
    if((params_0.quads_0) != u32(0))
    {
        _S160 = (triIdx_0 >> (u32(1)));
    }
    else
    {
        _S160 = triIdx_0;
    }
    return _S160;
}

fn triangleIndices_0( triIdx_1 : u32) -> vec3<u32>
{
    var _S161 : u32 = triIdx_1 * u32(3);
    return vec3<u32>(indices_0[_S161], indices_0[_S161 + u32(1)], indices_0[_S161 + u32(2)]);
}

fn getPosition_0( i_12 : u32) -> vec3<f32>
{
    var _S162 : u32 = i_12 * u32(3);
    return vec3<f32>(positions_0[_S162], positions_0[_S162 + u32(1)], positions_0[_S162 + u32(2)]);
}

fn getNormal_0( i_13 : u32) -> vec3<f32>
{
    var _S163 : u32 = i_13 * u32(3);
    return vec3<f32>(normals_0[_S163], normals_0[_S163 + u32(1)], normals_0[_S163 + u32(2)]);
}

fn fetchVertex_0( triIdx_2 : u32,  idx_1 : u32,  c_6 : ptr<function, VertexContext_0>) -> VertexSample_0
{
    var _S164 : vec3<f32> = vec3<f32>(0.0f);
    var v_7 : VertexSample_0 = VertexSample_x24init_0(_S164, vec3<f32>(0.0f, 0.0f, 1.0f), _S164, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    v_7.position_2 = getPosition_0(idx_1);
    if((params_0.hasNormals_0) != u32(0))
    {
        v_7.normal_1 = getNormal_0(idx_1);
    }
    if((params_0.hasColors_0) != u32(0))
    {
        var _S165 : u32;
        if((params_0.hasColors_0) == u32(2))
        {
            _S165 = triIdx_2;
        }
        else
        {
            _S165 = idx_1;
        }
        v_7.color_3 = getColor_0(_S165);
    }
    v_7.pointId_1 = idx_1;
    var _S166 : u32 = primitiveOf_0(triIdx_2);
    v_7.cellId_3 = _S166;
    v_7.primitiveId_3 = _S166;
    v_7.modelToClip_2 = mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)]);
    var _S167 : VertexSample_0 = shadeVertex_0(v_7, &((*c_6)));
    return _S167;
}

fn edgeFunction_0( a_3 : vec2<f32>,  b_3 : vec2<f32>,  c_7 : vec2<f32>) -> f32
{
    var _S168 : f32 = a_3.x;
    var _S169 : f32 = b_3.x;
    var swap_0 : bool;
    if(_S168 > _S169)
    {
        swap_0 = true;
    }
    else
    {
        if(_S168 == _S169)
        {
            swap_0 = (a_3.y) > (b_3.y);
        }
        else
        {
            swap_0 = false;
        }
    }
    var p_5 : vec2<f32>;
    if(swap_0)
    {
        p_5 = b_3;
    }
    else
    {
        p_5 = a_3;
    }
    var q_2 : vec2<f32>;
    if(swap_0)
    {
        q_2 = a_3;
    }
    else
    {
        q_2 = b_3;
    }
    var _S170 : f32 = p_5.x;
    var _S171 : f32 = p_5.y;
    var e_0 : f32 = (c_7.x - _S170) * (q_2.y - _S171) - (c_7.y - _S171) * (q_2.x - _S170);
    var _S172 : f32;
    if(swap_0)
    {
        _S172 = - e_0;
    }
    else
    {
        _S172 = e_0;
    }
    return _S172;
}

fn setupScreenTriangleClip_0( c0_2 : vec4<f32>,  c1_2 : vec4<f32>,  c2_0 : vec4<f32>,  width_4 : u32,  height_4 : u32,  t_10 : ptr<function, ScreenTriangle_0>) -> bool
{
    var _S173 : vec3<f32> = vec3<f32>(0.0f);
    (*t_10) = ScreenTriangle_x24init_0(_S173, _S173, _S173, _S173, _S173, _S173, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    var _S174 : f32 = c0_2.w;
    var _S175 : bool;
    if(_S174 <= 0.0f)
    {
        _S175 = true;
    }
    else
    {
        _S175 = (c1_2.w) <= 0.0f;
    }
    if(_S175)
    {
        _S175 = true;
    }
    else
    {
        _S175 = (c2_0.w) <= 0.0f;
    }
    if(_S175)
    {
        return false;
    }
    var _S176 : vec3<f32> = c0_2.xyz / vec3<f32>(_S174);
    (*t_10).ndc0_0 = _S176;
    var _S177 : vec3<f32> = c1_2.xyz / vec3<f32>(c1_2.w);
    (*t_10).ndc1_0 = _S177;
    var _S178 : vec3<f32> = c2_0.xyz / vec3<f32>(c2_0.w);
    (*t_10).ndc2_0 = _S178;
    var W_1 : f32 = f32(width_4);
    var H_1 : f32 = f32(height_4);
    var _S179 : f32 = (_S176.x * 0.5f + 0.5f) * W_1;
    var _S180 : f32 = (1.0f - (_S176.y * 0.5f + 0.5f)) * H_1;
    (*t_10).s0_0 = vec3<f32>(_S179, _S180, _S176.z);
    var _S181 : f32 = (_S177.x * 0.5f + 0.5f) * W_1;
    var _S182 : f32 = (1.0f - (_S177.y * 0.5f + 0.5f)) * H_1;
    (*t_10).s1_0 = vec3<f32>(_S181, _S182, _S177.z);
    var _S183 : f32 = (_S178.x * 0.5f + 0.5f) * W_1;
    var _S184 : f32 = (1.0f - (_S178.y * 0.5f + 0.5f)) * H_1;
    (*t_10).s2_0 = vec3<f32>(_S183, _S184, _S178.z);
    (*t_10).minX_0 = max(0.0f, min(min(_S179, _S181), _S183));
    (*t_10).maxX_0 = min(W_1 - 1.0f, max(max(_S179, _S181), _S183));
    (*t_10).minY_0 = max(0.0f, min(min(_S180, _S182), _S184));
    (*t_10).maxY_0 = min(H_1 - 1.0f, max(max(_S180, _S182), _S184));
    var _S185 : f32 = edgeFunction_0(vec2<f32>(_S179, _S180), vec2<f32>(_S181, _S182), vec2<f32>(_S183, _S184));
    (*t_10).area_0 = _S185;
    return (abs(_S185)) >= 9.99999997475242708e-07f;
}

fn setupTriangle_0( triIdx_3 : u32,  r_0 : ptr<function, Triangle_0>) -> bool
{
    var _S186 : vec3<f32> = vec3<f32>(0.0f);
    var _S187 : VertexSample_0 = VertexSample_x24init_0(_S186, vec3<f32>(0.0f, 0.0f, 1.0f), _S186, vec2<f32>(0.0f), vec4<f32>(1.0f), u32(0), u32(0), u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    (*r_0) = Triangle_x24init_0(_S187, _S187, _S187, ScreenTriangle_x24init_0(_S186, _S186, _S186, _S186, _S186, _S186, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f), _S186, vec4<f32>(0.0f), u32(0));
    (*r_0).id_1 = primitiveOf_0(triIdx_3);
    var i_14 : vec3<u32> = triangleIndices_0(triIdx_3);
    var c3_0 : VertexContext_0;
    var c0_3 : VertexContext_0;
    var _S188 : VertexSample_0 = fetchVertex_0(triIdx_3, i_14.x, &(c0_3));
    (*r_0).v0_0 = _S188;
    var c1_3 : VertexContext_0;
    var _S189 : VertexSample_0 = fetchVertex_0(triIdx_3, i_14.y, &(c1_3));
    (*r_0).v1_0 = _S189;
    var c2_1 : VertexContext_0;
    var _S190 : VertexSample_0 = fetchVertex_0(triIdx_3, i_14.z, &(c2_1));
    (*r_0).v2_0 = _S190;
    if((params_0.quads_0) != u32(0))
    {
        (*r_0).opposite_0 = fetchVertex_0(triIdx_3, indices_0[((triIdx_3 ^ (u32(1)))) * u32(3)], &(c3_0)).color_3;
    }
    var _S191 : vec4<f32> = projectVertex_0(&(c0_3), (((c0_3.positionMC_1) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S192 : vec4<f32> = projectVertex_0(&(c1_3), (((c1_3.positionMC_1) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S193 : vec4<f32> = projectVertex_0(&(c2_1), (((c2_1.positionMC_1) * (mat4x4<f32>(params_0.mvp_0.data_0[i32(0)][i32(0)], params_0.mvp_0.data_0[i32(1)][i32(0)], params_0.mvp_0.data_0[i32(2)][i32(0)], params_0.mvp_0.data_0[i32(3)][i32(0)], params_0.mvp_0.data_0[i32(0)][i32(1)], params_0.mvp_0.data_0[i32(1)][i32(1)], params_0.mvp_0.data_0[i32(2)][i32(1)], params_0.mvp_0.data_0[i32(3)][i32(1)], params_0.mvp_0.data_0[i32(0)][i32(2)], params_0.mvp_0.data_0[i32(1)][i32(2)], params_0.mvp_0.data_0[i32(2)][i32(2)], params_0.mvp_0.data_0[i32(3)][i32(2)], params_0.mvp_0.data_0[i32(0)][i32(3)], params_0.mvp_0.data_0[i32(1)][i32(3)], params_0.mvp_0.data_0[i32(2)][i32(3)], params_0.mvp_0.data_0[i32(3)][i32(3)])))));
    var _S194 : ScreenTriangle_0 = (*r_0).t_8;
    var _S195 : bool = setupScreenTriangleClip_0(_S191, _S192, _S193, params_0.width_1, params_0.height_1, &(_S194));
    (*r_0).t_8 = _S194;
    if(!_S195)
    {
        return false;
    }
    if((params_0.hasNormals_0) == u32(0))
    {
        (*r_0).faceNormal_0 = normalize(cross((*r_0).v1_0.position_2 - (*r_0).v0_0.position_2, (*r_0).v2_0.position_2 - (*r_0).v0_0.position_2));
    }
    return true;
}

fn barycentric_0( t_11 : ScreenTriangle_0,  px_3 : i32,  py_3 : i32) -> vec3<f32>
{
    var p_6 : vec2<f32> = vec2<f32>(f32(px_3) + 0.5f, f32(py_3) + 0.5f);
    var _S196 : vec2<f32> = t_11.s1_0.xy;
    var _S197 : vec2<f32> = t_11.s2_0.xy;
    var _S198 : vec2<f32> = t_11.s0_0.xy;
    return vec3<f32>(edgeFunction_0(_S196, _S197, p_6) / t_11.area_0, edgeFunction_0(_S197, _S198, p_6) / t_11.area_0, edgeFunction_0(_S198, _S196, p_6) / t_11.area_0);
}

fn covered_1( w_1 : vec3<f32>) -> bool
{
    var _S199 : bool;
    if((w_1.x) >= 0.0f)
    {
        _S199 = (w_1.y) >= 0.0f;
    }
    else
    {
        _S199 = false;
    }
    if(_S199)
    {
        _S199 = (w_1.z) >= 0.0f;
    }
    else
    {
        _S199 = false;
    }
    return _S199;
}

fn triangleColor_0( r_1 : Triangle_0,  w_2 : vec3<f32>) -> vec4<f32>
{
    var _S200 : f32 = w_2.y;
    var _S201 : f32 = w_2.z;
    var color_12 : vec4<f32> = r_1.v0_0.color_3 * vec4<f32>(w_2.x) + r_1.v1_0.color_3 * vec4<f32>(_S200) + r_1.v2_0.color_3 * vec4<f32>(_S201);
    var color_13 : vec4<f32>;
    if((params_0.quads_0) != u32(0))
    {
        color_13 = color_12 + vec4<f32>((_S200 * _S201)) * (r_1.v0_0.color_3 - r_1.v1_0.color_3 + r_1.opposite_0 - r_1.v2_0.color_3);
    }
    else
    {
        color_13 = color_12;
    }
    return color_13;
}

fn interpolateDepth_0( t_12 : ScreenTriangle_0,  w_3 : vec3<f32>) -> f32
{
    return w_3.x * t_12.s0_0.z + w_3.y * t_12.s1_0.z + w_3.z * t_12.s2_0.z;
}

fn rasterFragment_0( r_2 : Triangle_0,  w_4 : vec3<f32>,  px_4 : i32,  py_4 : i32,  depth_11 : f32) -> FragmentContext_0
{
    const _S202 : vec4<f32> = vec4<f32>(0.0f, 0.0f, 0.0f, 1.0f);
    var _S203 : vec3<f32> = vec3<f32>(0.0f);
    var f_22 : FragmentContext_0 = FragmentContext_x24init_0(_S202, vec3<f32>(0.0f, 0.0f, 1.0f), _S203, vec2<f32>(0.0f), _S203, vec3<f32>(1.0f), _S203, 1.0f, 1.0f, _S202, 0.0f, vec4<u32>(u32(0)), vec4<f32>(0.0f), u32(0), u32(0), u32(0), true, _S203, mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f), vec2<f32>(1.0f));
    var _S204 : f32 = w_4.x;
    var _S205 : vec3<f32> = vec3<f32>(_S204);
    var _S206 : f32 = w_4.y;
    var _S207 : vec3<f32> = vec3<f32>(_S206);
    var _S208 : f32 = w_4.z;
    var _S209 : vec3<f32> = vec3<f32>(_S208);
    f_22.positionVC_0 = vec4<f32>(r_2.v0_0.position_2 * _S205 + r_2.v1_0.position_2 * _S207 + r_2.v2_0.position_2 * _S209, 1.0f);
    var _S210 : vec3<f32>;
    if((params_0.hasNormals_0) != u32(0))
    {
        _S210 = normalize(r_2.v0_0.normal_1 * _S205 + r_2.v1_0.normal_1 * _S207 + r_2.v2_0.normal_1 * _S209);
    }
    else
    {
        _S210 = r_2.faceNormal_0;
    }
    f_22.normalVC_0 = _S210;
    f_22.uv_0 = r_2.v0_0.uv_3 * vec2<f32>(_S204) + r_2.v1_0.uv_3 * vec2<f32>(_S206) + r_2.v2_0.uv_3 * vec2<f32>(_S208);
    f_22.fragCoord_0 = vec4<f32>(f32(px_4) + 0.5f, f32(py_4) + 0.5f, depth_11, 1.0f);
    f_22.depth_1 = depth_11;
    f_22.primitiveId_0 = r_2.id_1;
    f_22.cellId_0 = r_2.id_1;
    f_22.frontFacing_0 = (r_2.t_8.area_0) < 0.0f;
    return f_22;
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
    var r_3 : Triangle_0;
    var _S211 : bool = setupTriangle_0(triIdx_4, &(r_3));
    if(!_S211)
    {
        return;
    }
    var py_5 : i32 = i32(r_3.t_8.minY_0);
    for(;;)
    {
        if(py_5 <= i32(r_3.t_8.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_5 : i32 = i32(r_3.t_8.minX_0);
        for(;;)
        {
            if(px_5 <= i32(r_3.t_8.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_5 : vec3<f32> = barycentric_0(r_3.t_8, px_5, py_5);
            if(!covered_1(w_5))
            {
                px_5 = px_5 + i32(1);
                continue;
            }
            var source_6 : RasterSource_0 = RasterSource_x24init_0(triangleColor_0(r_3, w_5));
            var f_23 : FragmentContext_0 = rasterFragment_0(r_3, w_5, px_5, py_5, interpolateDepth_0(r_3.t_8, w_5));
            var s_24 : SurfaceSample_0;
            var depth_12 : f32;
            var _S212 : bool = fragmentDepth_1(source_6, &(f_23), &(s_24), &(depth_12));
            if(!_S212)
            {
                px_5 = px_5 + i32(1);
                continue;
            }
            writeDepth_0(u32(py_5) * params_0.width_1 + u32(px_5), depth_12);
            px_5 = px_5 + i32(1);
        }
        py_5 = py_5 + i32(1);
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
    var r_4 : Triangle_0;
    var _S213 : bool = setupTriangle_0(triIdx_5, &(r_4));
    if(!_S213)
    {
        return;
    }
    var py_6 : i32 = i32(r_4.t_8.minY_0);
    for(;;)
    {
        if(py_6 <= i32(r_4.t_8.maxY_0))
        {
        }
        else
        {
            break;
        }
        var px_6 : i32 = i32(r_4.t_8.minX_0);
        for(;;)
        {
            if(px_6 <= i32(r_4.t_8.maxX_0))
            {
            }
            else
            {
                break;
            }
            var w_6 : vec3<f32> = barycentric_0(r_4.t_8, px_6, py_6);
            if(!covered_1(w_6))
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var source_7 : RasterSource_0 = RasterSource_x24init_0(triangleColor_0(r_4, w_6));
            var f_24 : FragmentContext_0 = rasterFragment_0(r_4, w_6, px_6, py_6, interpolateDepth_0(r_4.t_8, w_6));
            var s_25 : SurfaceSample_0;
            var depth_13 : f32;
            var _S214 : bool = fragmentDepth_1(source_7, &(f_24), &(s_25), &(depth_13));
            if(!_S214)
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var pixIdx_5 : u32 = u32(py_6) * params_0.width_1 + u32(px_6);
            var _S215 : bool = depthMatches_0(pixIdx_5, depth_13);
            if(!_S215)
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            var albedo_3 : vec3<f32> = f_24.diffuseColor_0;
            var _S216 : bool = surfaceShade_1(source_7, &(f_24), s_25);
            if(!_S216)
            {
                px_6 = px_6 + i32(1);
                continue;
            }
            writeColor_0(pixIdx_5, f_24, s_25, albedo_3);
            px_6 = px_6 + i32(1);
        }
        py_6 = py_6 + i32(1);
    }
    return;
}


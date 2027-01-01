// Generated from shaders/volume.slang with its default specializations
// by SlangKit (Slang 2026.13.1). Do not edit; regenerate with the
// anari_webgpu_update_wgsl target.

struct _MatrixStorage_float4x4_ColMajorstd140_0
{
    @align(16) data_0 : array<vec4<f32>, i32(4)>,
};

struct VolumeUniforms_std140_0
{
    @align(16) inverseViewProjection_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) viewProjection_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) worldToTexture_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) dims_0 : vec4<f32>,
    @align(16) spacing_0 : vec4<f32>,
    @align(16) cellDims_0 : vec4<f32>,
    @align(16) eye_0 : vec4<f32>,
    @align(16) valueMin_0 : f32,
    @align(4) valueScale_0 : f32,
    @align(8) baseStep_0 : f32,
    @align(4) unitDistance_0 : f32,
    @align(16) width_0 : u32,
    @align(4) height_0 : u32,
    @align(8) colorCount_0 : u32,
    @align(4) opacityCount_0 : u32,
    @align(16) maxSteps_0 : u32,
    @align(4) nearest_0 : u32,
    @align(8) orthographic_0 : u32,
    @align(4) cellCount_0 : u32,
    @align(16) auxMask_0 : u32,
    @align(4) drawId_0 : u32,
    @align(8) auxPad_0 : vec2<u32>,
};

@binding(2) @group(0) var<uniform> params_0 : VolumeUniforms_std140_0;
@binding(7) @group(0) var<storage, read> cellRanges_0 : array<vec2<f32>>;

@binding(10) @group(0) var<storage, read_write> classified_0 : array<vec2<f32>>;

@binding(8) @group(0) var<storage, read> surfaceDepth_0 : array<u32>;

@binding(1) @group(0) var<storage, read_write> depthBuf_0 : array<u32>;

@binding(0) @group(0) var<storage, read_write> colorBuf_0 : array<vec4<f32>>;

@binding(3) @group(0) var<storage, read> voxels_0 : array<f32>;

@binding(4) @group(0) var<storage, read> tables_0 : array<f32>;

@binding(5) @group(0) var<storage, read_write> auxBuf_0 : array<u32>;

@binding(6) @group(0) var<storage, read> cells_0 : array<vec2<f32>>;

@binding(9) @group(0) var<storage, read> extremeTable_0 : array<vec2<f32>>;

struct VolumeGrid_0
{
     dims_1 : vec3<f32>,
     spacing_1 : vec3<f32>,
     cellData_0 : bool,
};

fn VolumeGrid_x24init_0( dims_2 : vec3<f32>,  spacing_2 : vec3<f32>,  cellData_1 : bool) -> VolumeGrid_0
{
    var _S1 : VolumeGrid_0;
    _S1.dims_1 = dims_2;
    _S1.spacing_1 = spacing_2;
    _S1.cellData_0 = cellData_1;
    return _S1;
}

fn FieldSampler_grid_0() -> VolumeGrid_0
{
    var _S2 : vec3<f32> = vec3<f32>(1.0f);
    var g_0 : VolumeGrid_0 = VolumeGrid_x24init_0(_S2, _S2, false);
    g_0.dims_1 = params_0.dims_0.xyz;
    g_0.spacing_1 = params_0.spacing_0.xyz;
    return g_0;
}

fn VolumeGrid_extent_0( this_0 : VolumeGrid_0) -> vec3<f32>
{
    var _S3 : vec3<f32>;
    if(this_0.cellData_0)
    {
        _S3 = this_0.dims_1;
    }
    else
    {
        _S3 = max(this_0.dims_1 - vec3<f32>(1.0f), vec3<f32>(1.0f));
    }
    return _S3;
}

fn VolumeGrid_sampleStep_0( this_1 : VolumeGrid_0) -> vec3<f32>
{
    return vec3<f32>(1.0f) / VolumeGrid_extent_0(this_1);
}

fn VolumeGrid_voxelOf_0( this_2 : VolumeGrid_0,  texCoord_0 : vec3<f32>) -> vec3<f32>
{
    var _S4 : vec3<f32> = vec3<f32>(0.0f);
    var _S5 : vec3<f32> = vec3<f32>(1.0f);
    var clamped_0 : vec3<f32> = clamp(texCoord_0, _S4, _S5);
    if(this_2.cellData_0)
    {
        return clamp(clamped_0 * this_2.dims_1 - vec3<f32>(0.5f), _S4, max(this_2.dims_1 - vec3<f32>(1.0f), _S4));
    }
    return clamped_0 * max(this_2.dims_1 - vec3<f32>(1.0f), _S5);
}

fn FieldSampler_locate_0( texCoord_1 : vec3<f32>) -> vec3<f32>
{
    return VolumeGrid_voxelOf_0(FieldSampler_grid_0(), texCoord_1);
}

fn voxel_0( i_0 : vec3<u32>) -> f32
{
    var _S6 : vec3<u32> = vec3<u32>(params_0.dims_0.xyz);
    return voxels_0[(i_0.z * _S6.y + i_0.y) * _S6.x + i_0.x];
}

fn FieldSampler_sample_0( v_0 : vec3<f32>) -> vec4<f32>
{
    var _S7 : vec3<u32> = vec3<u32>(u32(1));
    var last_0 : vec3<u32> = vec3<u32>(params_0.dims_0.xyz) - _S7;
    var _S8 : vec3<f32> = clamp(v_0, vec3<f32>(0.0f), vec3<f32>(last_0));
    if((params_0.nearest_0) != u32(0))
    {
        return vec4<f32>(voxel_0(min(vec3<u32>(round(_S8)), last_0)), 0.0f, 0.0f, 0.0f);
    }
    var i0_0 : vec3<u32> = min(vec3<u32>(_S8), last_0);
    var i1_0 : vec3<u32> = min(i0_0 + _S7, last_0);
    var f_0 : vec3<f32> = _S8 - vec3<f32>(i0_0);
    var _S9 : u32 = i1_0.x;
    var _S10 : u32 = i0_0.y;
    var _S11 : u32 = i0_0.z;
    var _S12 : f32 = f_0.x;
    var _S13 : u32 = i0_0.x;
    var _S14 : u32 = i1_0.y;
    var _S15 : u32 = i1_0.z;
    var _S16 : f32 = f_0.y;
    return vec4<f32>(mix(mix(mix(voxel_0(i0_0), voxel_0(vec3<u32>(_S9, _S10, _S11)), _S12), mix(voxel_0(vec3<u32>(_S13, _S14, _S11)), voxel_0(vec3<u32>(_S9, _S14, _S11)), _S12), _S16), mix(mix(voxel_0(vec3<u32>(_S13, _S10, _S15)), voxel_0(vec3<u32>(_S9, _S10, _S15)), _S12), mix(voxel_0(vec3<u32>(_S13, _S14, _S15)), voxel_0(i1_0), _S12), _S16), f_0.z), 0.0f, 0.0f, 0.0f);
}

fn IVolumeSampler_sampleNearx24defaultImpl_0( c_0 : vec3<f32>,  texCoord_2 : vec3<f32>) -> vec4<f32>
{
    return FieldSampler_sample_0(FieldSampler_locate_0(texCoord_2));
}

fn centralDifferences_0( c_1 : vec3<f32>,  texCoord_3 : vec3<f32>,  component_0 : u32) -> vec3<f32>
{
    var step_0 : vec3<f32> = VolumeGrid_sampleStep_0(FieldSampler_grid_0());
    var dx_0 : vec3<f32> = vec3<f32>(step_0.x, 0.0f, 0.0f);
    var dy_0 : vec3<f32> = vec3<f32>(0.0f, step_0.y, 0.0f);
    var dz_0 : vec3<f32> = vec3<f32>(0.0f, 0.0f, step_0.z);
    return vec3<f32>(IVolumeSampler_sampleNearx24defaultImpl_0(c_1, texCoord_3 + dx_0)[component_0] - IVolumeSampler_sampleNearx24defaultImpl_0(c_1, texCoord_3 - dx_0)[component_0], IVolumeSampler_sampleNearx24defaultImpl_0(c_1, texCoord_3 + dy_0)[component_0] - IVolumeSampler_sampleNearx24defaultImpl_0(c_1, texCoord_3 - dy_0)[component_0], IVolumeSampler_sampleNearx24defaultImpl_0(c_1, texCoord_3 + dz_0)[component_0] - IVolumeSampler_sampleNearx24defaultImpl_0(c_1, texCoord_3 - dz_0)[component_0]);
}

fn FieldTransfer_normalize_0( component_1 : u32,  value_0 : f32) -> f32
{
    if(value_0 < -1.00000001504746622e+30f)
    {
        return -1.0f;
    }
    return clamp((value_0 - params_0.valueMin_0) * params_0.valueScale_0, 0.0f, 1.0f);
}

fn opacityEntry_0( i_1 : u32) -> f32
{
    return tables_0[params_0.colorCount_0 * u32(4) + i_1];
}

fn opacityAt_0( t_0 : f32) -> f32
{
    var last_1 : u32 = params_0.opacityCount_0 - u32(1);
    var position_0 : f32 = t_0 * f32(last_1);
    var _S17 : u32 = min(u32(position_0), last_1);
    return mix(opacityEntry_0(_S17), opacityEntry_0(min(_S17 + u32(1), last_1)), position_0 - f32(_S17));
}

fn colorEntry_0( i_2 : u32) -> vec4<f32>
{
    var _S18 : u32 = i_2 * u32(4);
    return vec4<f32>(tables_0[_S18], tables_0[_S18 + u32(1)], tables_0[_S18 + u32(2)], tables_0[_S18 + u32(3)]);
}

fn colorAt_0( t_1 : f32) -> vec4<f32>
{
    var last_2 : u32 = params_0.colorCount_0 - u32(1);
    var position_1 : f32 = t_1 * f32(last_2);
    var _S19 : u32 = min(u32(position_1), last_2);
    return mix(colorEntry_0(_S19), colorEntry_0(min(_S19 + u32(1), last_2)), vec4<f32>((position_1 - f32(_S19))));
}

fn FieldTransfer_opacity_0( component_2 : u32,  normalized_0 : f32) -> f32
{
    if(normalized_0 < 0.0f)
    {
        return 0.0f;
    }
    return opacityAt_0(normalized_0) * colorAt_0(normalized_0).w;
}

fn opacityNear_0( c_2 : vec3<f32>,  texCoord_4 : vec3<f32>,  component_3 : u32) -> f32
{
    return FieldTransfer_opacity_0(component_3, FieldTransfer_normalize_0(component_3, IVolumeSampler_sampleNearx24defaultImpl_0(c_2, texCoord_4)[component_3]));
}

fn IVolumeHooks_isoValueCountx24defaultImpl_0() -> u32
{
    return u32(0);
}

fn IVolumeHooks_isoValuex24defaultImpl_0( i_3 : u32) -> f32
{
    return 0.0f;
}

fn isoBoundary_0( index_0 : i32) -> f32
{
    if(index_0 <= i32(0))
    {
        return -3.39999995214436425e+38f;
    }
    if(index_0 > i32(IVolumeHooks_isoValueCountx24defaultImpl_0()))
    {
        return 3.39999995214436425e+38f;
    }
    return IVolumeHooks_isoValuex24defaultImpl_0(u32(index_0 - i32(1)));
}

fn isoIntervalOf_0( value_1 : f32) -> i32
{
    var index_1 : i32 = i32(0);
    var i_4 : u32 = u32(0);
    for(;;)
    {
        if(i_4 < (IVolumeHooks_isoValueCountx24defaultImpl_0()))
        {
        }
        else
        {
            break;
        }
        if(value_1 >= (IVolumeHooks_isoValuex24defaultImpl_0(i_4)))
        {
            index_1 = i32(i_4) + i32(1);
        }
        i_4 = i_4 + u32(1);
    }
    return index_1;
}

fn cellCanMove_0( component_4 : u32,  range_0 : vec2<f32>,  maximum_0 : bool,  value_2 : f32,  bound_0 : f32) -> bool
{
    var _S20 : f32 = range_0.x;
    var _S21 : f32 = range_0.y;
    if(_S20 > _S21)
    {
        return true;
    }
    var _S22 : bool;
    if(maximum_0)
    {
        var _S23 : f32 = FieldTransfer_normalize_0(component_4, _S21);
        if(_S23 > value_2)
        {
            _S22 = _S23 >= bound_0;
        }
        else
        {
            _S22 = false;
        }
        return _S22;
    }
    var _S24 : f32 = FieldTransfer_normalize_0(component_4, _S20);
    if(_S24 < value_2)
    {
        _S22 = _S24 <= bound_0;
    }
    else
    {
        _S22 = false;
    }
    return _S22;
}

fn opacityGradient_0( c_3 : vec3<f32>,  texCoord_5 : vec3<f32>,  component_5 : u32) -> vec3<f32>
{
    var step_1 : vec3<f32> = VolumeGrid_sampleStep_0(FieldSampler_grid_0());
    var dx_1 : vec3<f32> = vec3<f32>(step_1.x, 0.0f, 0.0f);
    var dy_1 : vec3<f32> = vec3<f32>(0.0f, step_1.y, 0.0f);
    var dz_1 : vec3<f32> = vec3<f32>(0.0f, 0.0f, step_1.z);
    return vec3<f32>(opacityNear_0(c_3, texCoord_5 + dx_1, component_5) - opacityNear_0(c_3, texCoord_5 - dx_1, component_5), opacityNear_0(c_3, texCoord_5 + dy_1, component_5) - opacityNear_0(c_3, texCoord_5 - dy_1, component_5), opacityNear_0(c_3, texCoord_5 + dz_1, component_5) - opacityNear_0(c_3, texCoord_5 - dz_1, component_5));
}

struct VolumeSample_0
{
     volume_0 : u32,
     texCoord_6 : vec3<f32>,
     position_2 : vec3<f32>,
     t_2 : f32,
     step_2 : f32,
     component_6 : u32,
     values_0 : vec4<f32>,
     normalized_1 : f32,
     gradient_0 : vec3<f32>,
     color_0 : vec3<f32>,
     opacity_0 : f32,
};

fn IVolumeShaderHooks_opacityx24defaultImpl_0( s_0 : ptr<function, VolumeSample_0>)
{
    return;
}

fn FieldTransfer_color_0( component_7 : u32,  normalized_2 : f32) -> vec3<f32>
{
    return colorAt_0(max(normalized_2, 0.0f)).xyz;
}

fn IVolumeHooks_shadesx24defaultImpl_0() -> bool
{
    return false;
}

fn IVolumeSampler_gradientx24defaultImpl_0( c_4 : vec3<f32>,  texCoord_7 : vec3<f32>,  component_8 : u32) -> vec3<f32>
{
    return centralDifferences_0(c_4, texCoord_7, component_8);
}

fn IVolumeShaderHooks_colorx24defaultImpl_0( s_1 : ptr<function, VolumeSample_0>)
{
    return;
}

fn IVolumeHooks_shadex24defaultImpl_0( color_1 : vec3<f32>,  texCoord_8 : vec3<f32>,  gradient_1 : vec3<f32>) -> vec3<f32>
{
    return color_1;
}

fn IVolumeHooks_shadeSamplex24defaultImpl_0( s_2 : VolumeSample_0,  normal_0 : vec3<f32>) -> vec3<f32>
{
    return IVolumeHooks_shadex24defaultImpl_0(s_2.color_0, s_2.texCoord_6, normal_0);
}

fn IVolumeShaderHooks_litx24defaultImpl_0( s_3 : ptr<function, VolumeSample_0>)
{
    return;
}

fn classifyAt_0( s_4 : VolumeSample_0,  c_5 : vec3<f32>,  normalized_3 : f32,  normalFromOpacity_0 : bool) -> vec4<f32>
{
    var _S25 : VolumeSample_0 = s_4;
    var _S26 : f32 = clamp(normalized_3, 0.0f, 1.0f);
    _S25.normalized_1 = _S26;
    _S25.opacity_0 = FieldTransfer_opacity_0(_S25.component_6, _S26);
    IVolumeShaderHooks_opacityx24defaultImpl_0(&(_S25));
    var opacity_1 : f32 = _S25.opacity_0;
    _S25.color_0 = FieldTransfer_color_0(_S25.component_6, _S25.normalized_1);
    if((_S25.opacity_0) > 0.0f)
    {
        var _S27 : bool = IVolumeHooks_shadesx24defaultImpl_0();
        var _S28 : vec3<f32> = vec3<f32>(0.0f);
        var _S29 : bool;
        if(_S27)
        {
            _S29 = normalFromOpacity_0;
        }
        else
        {
            _S29 = false;
        }
        var normal_1 : vec3<f32>;
        if(_S29)
        {
            normal_1 = opacityGradient_0(c_5, _S25.texCoord_6, _S25.component_6);
        }
        else
        {
            if(_S27)
            {
                var _S30 : vec3<f32> = IVolumeSampler_gradientx24defaultImpl_0(c_5, _S25.texCoord_6, _S25.component_6);
                _S25.gradient_0 = _S30;
                normal_1 = _S30;
            }
            else
            {
                normal_1 = _S28;
            }
        }
        IVolumeShaderHooks_colorx24defaultImpl_0(&(_S25));
        if(_S27)
        {
            _S25.color_0 = IVolumeHooks_shadeSamplex24defaultImpl_0(_S25, normal_1);
        }
        IVolumeShaderHooks_litx24defaultImpl_0(&(_S25));
    }
    return vec4<f32>(_S25.color_0, opacity_1);
}

struct VolumeRay_0
{
     origin_0 : vec3<f32>,
     direction_0 : vec3<f32>,
     tNear_0 : f32,
     tFar_0 : f32,
};

fn FieldCells_cellSize_0() -> f32
{
    return params_0.cellDims_0.w;
}

fn IVolumeHooks_hidesx24defaultImpl_0() -> bool
{
    return false;
}

fn IVolumeSampler_blockSizex24defaultImpl_0() -> f32
{
    return 0.0f;
}

fn VolumeGrid_shift_0( this_3 : VolumeGrid_0) -> vec3<f32>
{
    var _S31 : vec3<f32>;
    if(this_3.cellData_0)
    {
        _S31 = vec3<f32>(0.5f);
    }
    else
    {
        _S31 = vec3<f32>(0.0f);
    }
    return _S31;
}

fn blockExit_0( g_1 : VolumeGrid_0,  origin_1 : vec3<f32>,  direction_1 : vec3<f32>,  t_3 : f32,  size_0 : f32) -> f32
{
    var extent_0 : vec3<f32> = VolumeGrid_extent_0(g_1);
    var shift_0 : vec3<f32> = VolumeGrid_shift_0(g_1);
    var _S32 : vec3<f32> = vec3<f32>(size_0);
    var block_0 : vec3<f32> = floor(((origin_1 + vec3<f32>(t_3) * direction_1) * extent_0 - shift_0) / _S32);
    var _S33 : vec3<f32> = vec3<f32>(1.0f);
    var inverse_0 : vec3<f32> = _S33 / direction_1;
    var tMax_0 : vec3<f32> = max(((block_0 * _S32 + shift_0) / extent_0 - origin_1) * inverse_0, (((block_0 + _S33) * _S32 + shift_0) / extent_0 - origin_1) * inverse_0);
    return max(min(min(tMax_0.x, tMax_0.y), tMax_0.z) - t_3, 0.0f);
}

fn FieldCells_index_0( voxel_1 : vec3<f32>) -> u32
{
    var cell_0 : vec3<f32> = clamp(floor(voxel_1 / vec3<f32>(params_0.cellDims_0.w)), vec3<f32>(0.0f), params_0.cellDims_0.xyz - vec3<f32>(1.0f));
    return u32((cell_0.z * params_0.cellDims_0.y + cell_0.y) * params_0.cellDims_0.x + cell_0.x);
}

fn FieldCells_range_0( voxel_2 : vec3<f32>) -> vec2<f32>
{
    return cellRanges_0[FieldCells_index_0(voxel_2)];
}

fn IVolumeSampler_presentx24defaultImpl_0( c_6 : vec3<f32>) -> bool
{
    return true;
}

fn projectionBound_0( ray_0 : VolumeRay_0,  component_9 : u32,  maximum_1 : bool,  tFrom_0 : f32,  tTo_0 : f32,  reach_0 : f32,  start_0 : f32) -> f32
{
    var _S34 : VolumeGrid_0 = FieldSampler_grid_0();
    var _S35 : f32 = FieldCells_cellSize_0();
    var _S36 : bool;
    if(_S35 <= 0.0f)
    {
        _S36 = true;
    }
    else
    {
        _S36 = IVolumeHooks_hidesx24defaultImpl_0();
    }
    if(_S36)
    {
        _S36 = true;
    }
    else
    {
        _S36 = _S34.cellData_0;
    }
    if(_S36)
    {
        return start_0;
    }
    var _S37 : f32 = IVolumeSampler_blockSizex24defaultImpl_0();
    if(_S37 > 0.0f)
    {
        _S36 = ((((_S37)) % ((_S35)))) != 0.0f;
    }
    else
    {
        _S36 = false;
    }
    if(_S36)
    {
        return start_0;
    }
    var t_4 : f32 = tFrom_0;
    var bound_1 : f32 = start_0;
    var visited_0 : u32 = u32(0);
    for(;;)
    {
        if(visited_0 < u32(1024))
        {
            _S36 = t_4 < tTo_0;
        }
        else
        {
            _S36 = false;
        }
        if(_S36)
        {
        }
        else
        {
            break;
        }
        var _S38 : f32 = min(t_4 + blockExit_0(_S34, ray_0.origin_0, ray_0.direction_0, t_4, _S35), tTo_0);
        if((_S38 - t_4) >= reach_0)
        {
            var texCoord_9 : vec3<f32> = ray_0.origin_0 + vec3<f32>((0.5f * (t_4 + _S38))) * ray_0.direction_0;
            var _S39 : vec2<f32> = FieldCells_range_0(VolumeGrid_voxelOf_0(_S34, texCoord_9));
            var _S40 : f32;
            if(maximum_1)
            {
                _S40 = _S39.x;
            }
            else
            {
                _S40 = _S39.y;
            }
            var _S41 : f32 = FieldTransfer_normalize_0(component_9, _S40);
            var _S42 : bool;
            var _S43 : bool;
            if((_S39.x) <= (_S39.y))
            {
                if(maximum_1)
                {
                    _S42 = _S41 > bound_1;
                }
                else
                {
                    _S42 = false;
                }
                if(_S42)
                {
                    _S43 = true;
                }
                else
                {
                    if(!maximum_1)
                    {
                        _S43 = _S41 < bound_1;
                    }
                    else
                    {
                        _S43 = false;
                    }
                }
                _S42 = _S43;
            }
            else
            {
                _S42 = false;
            }
            if(_S42)
            {
                _S43 = IVolumeSampler_presentx24defaultImpl_0(FieldSampler_locate_0(texCoord_9));
            }
            else
            {
                _S43 = false;
            }
            var bound_2 : f32;
            if(_S43)
            {
                bound_2 = _S41;
            }
            else
            {
                bound_2 = bound_1;
            }
            bound_1 = bound_2;
        }
        var _S44 : f32 = _S38 + max(9.99999997475242708e-07f, abs(_S38) * 0.00000999999974738f);
        var _S45 : u32 = visited_0 + u32(1);
        t_4 = _S44;
        visited_0 = _S45;
    }
    return bound_1;
}

struct VolumeResult_0
{
     color_2 : vec4<f32>,
     covered_0 : bool,
     hit_0 : bool,
     tHit_0 : f32,
     texCoordHit_0 : vec3<f32>,
     visible_0 : bool,
     tVisible_0 : f32,
     texCoordVisible_0 : vec3<f32>,
};

struct VolumeMarch_0
{
     blendMode_0 : u32,
     component_10 : u32,
     baseStep_1 : f32,
     unitDistance_1 : f32,
     maxOpacity_0 : f32,
     maxSteps_1 : u32,
     jitter_0 : f32,
     adaptive_0 : bool,
     minStepFactor_0 : f32,
     maxStepFactor_0 : f32,
     skipEmpty_0 : bool,
     emptyThreshold_0 : f32,
     normalFromOpacity_1 : bool,
     averageMinimum_0 : f32,
     averageMaximum_0 : f32,
     opaqueAlpha_0 : f32,
     volume_1 : u32,
     textureToWorld_0 : mat4x4<f32>,
};

fn VolumeResult_x24init_0( color_3 : vec4<f32>,  covered_1 : bool,  hit_1 : bool,  tHit_1 : f32,  texCoordHit_1 : vec3<f32>,  visible_1 : bool,  tVisible_1 : f32,  texCoordVisible_1 : vec3<f32>) -> VolumeResult_0
{
    var _S46 : VolumeResult_0;
    _S46.color_2 = color_3;
    _S46.covered_0 = covered_1;
    _S46.hit_0 = hit_1;
    _S46.tHit_0 = tHit_1;
    _S46.texCoordHit_0 = texCoordHit_1;
    _S46.visible_0 = visible_1;
    _S46.tVisible_0 = tVisible_1;
    _S46.texCoordVisible_0 = texCoordVisible_1;
    return _S46;
}

fn ITransferFunction_hasGradientOpacityx24defaultImpl_0() -> bool
{
    return false;
}

fn FieldCells_cell_0( voxel_3 : vec3<f32>) -> vec2<f32>
{
    return cells_0[FieldCells_index_0(voxel_3)];
}

fn adaptiveStep_0( baseStep_2 : f32,  detail_0 : f32,  minStepFactor_1 : f32,  maxStepFactor_1 : f32) -> f32
{
    return baseStep_2 * mix(maxStepFactor_1, minStepFactor_1, detail_0);
}

fn advancePast_0( t_5 : f32,  skipTo_0 : f32,  pace_0 : f32,  coarsest_0 : f32) -> f32
{
    if(pace_0 < 3.39999995214436425e+38f)
    {
        var _S47 : f32 = max(pace_0, coarsest_0);
        return t_5 + _S47 * max(1.0f, ceil((skipTo_0 - t_5) / _S47));
    }
    return max(skipTo_0, t_5 + max(9.99999997475242708e-07f, abs(t_5) * 0.00000999999974738f));
}

fn IVolumeHooks_hiddenx24defaultImpl_0( texCoord_10 : vec3<f32>) -> bool
{
    return false;
}

fn VolumeSample_x24init_0( volume_2 : u32,  texCoord_11 : vec3<f32>,  position_3 : vec3<f32>,  t_6 : f32,  step_3 : f32,  component_11 : u32,  values_1 : vec4<f32>,  normalized_4 : f32,  gradient_2 : vec3<f32>,  color_4 : vec3<f32>,  opacity_2 : f32) -> VolumeSample_0
{
    var _S48 : VolumeSample_0;
    _S48.volume_0 = volume_2;
    _S48.texCoord_6 = texCoord_11;
    _S48.position_2 = position_3;
    _S48.t_2 = t_6;
    _S48.step_2 = step_3;
    _S48.component_6 = component_11;
    _S48.values_0 = values_1;
    _S48.normalized_1 = normalized_4;
    _S48.gradient_0 = gradient_2;
    _S48.color_0 = color_4;
    _S48.opacity_0 = opacity_2;
    return _S48;
}

fn volumeSample_0( ray_1 : VolumeRay_0,  m_0 : VolumeMarch_0,  t_7 : f32,  step_4 : f32) -> VolumeSample_0
{
    var _S49 : vec3<f32> = vec3<f32>(0.0f);
    var s_5 : VolumeSample_0 = VolumeSample_x24init_0(u32(0), _S49, _S49, 0.0f, 0.0f, u32(0), vec4<f32>(0.0f), 0.0f, _S49, _S49, 0.0f);
    s_5.volume_0 = m_0.volume_1;
    var _S50 : vec3<f32> = ray_1.origin_0 + vec3<f32>(t_7) * ray_1.direction_0;
    s_5.texCoord_6 = _S50;
    s_5.position_2 = (((vec4<f32>(_S50, 1.0f)) * (m_0.textureToWorld_0))).xyz;
    s_5.t_2 = t_7;
    s_5.step_2 = step_4;
    s_5.component_6 = m_0.component_10;
    return s_5;
}

fn IVolumeShaderHooks_clipx24defaultImpl_0( s_6 : VolumeSample_0) -> bool
{
    return true;
}

fn compositeFrontToBack_0( color_5 : ptr<function, vec3<f32>>,  alpha_0 : ptr<function, f32>,  sampleColor_0 : vec3<f32>,  opacity_3 : f32)
{
    var _S51 : f32 = (1.0f - (*alpha_0)) * opacity_3;
    (*color_5) = (*color_5) + vec3<f32>(_S51) * sampleColor_0;
    (*alpha_0) = (*alpha_0) + _S51;
    return;
}

fn IVolumeShaderHooks_opacityx24defaultImpl_1( s_7 : ptr<function, VolumeSample_0>)
{
    return;
}

fn correctOpacity_0( opacity_4 : f32,  step_5 : f32,  unitDistance_2 : f32,  maxOpacity_1 : f32) -> f32
{
    var _S52 : f32 = min(opacity_4, maxOpacity_1);
    var _S53 : f32;
    if(_S52 >= 1.0f)
    {
        _S53 = 1.0f;
    }
    else
    {
        _S53 = 1.0f - pow(1.0f - _S52, step_5 / unitDistance_2);
    }
    return _S53;
}

fn gradientMagnitude_0( gradient_3 : vec3<f32>,  spacing_3 : vec3<f32>) -> f32
{
    return length(gradient_3 / (spacing_3 * vec3<f32>(2.0f) / vec3<f32>(((spacing_3.x + spacing_3.y + spacing_3.z) / 3.0f))));
}

fn ITransferFunction_gradientOpacityx24defaultImpl_0( component_12 : u32,  magnitude_0 : f32) -> f32
{
    return 1.0f;
}

fn IVolumeShaderHooks_colorx24defaultImpl_1( s_8 : ptr<function, VolumeSample_0>)
{
    return;
}

fn IVolumeShaderHooks_litx24defaultImpl_1( s_9 : ptr<function, VolumeSample_0>)
{
    return;
}

fn marchSamples_0( ray_2 : VolumeRay_0,  m_1 : VolumeMarch_0) -> VolumeResult_0
{
    var value_3 : f32;
    var _S54 : vec3<f32> = vec3<f32>(0.0f);
    var r_0 : VolumeResult_0 = VolumeResult_x24init_0(vec4<f32>(0.0f), false, false, 0.0f, _S54, false, 0.0f, _S54);
    if((ray_2.tNear_0) >= (ray_2.tFar_0))
    {
        return r_0;
    }
    var _S55 : VolumeGrid_0 = FieldSampler_grid_0();
    var compositing_0 : bool = (m_1.blendMode_0) == u32(0);
    var isosurface_0 : bool = (m_1.blendMode_0) == u32(5);
    var maximum_2 : bool = (m_1.blendMode_0) == u32(1);
    var minimum_0 : bool = (m_1.blendMode_0) == u32(2);
    var _S56 : f32 = FieldCells_cellSize_0();
    var useCells_0 : bool = _S56 > 0.0f;
    var adaptive_1 : bool;
    if(m_1.adaptive_0)
    {
        adaptive_1 = useCells_0;
    }
    else
    {
        adaptive_1 = false;
    }
    var _S57 : bool;
    if(compositing_0)
    {
        _S57 = m_1.skipEmpty_0;
    }
    else
    {
        _S57 = false;
    }
    if(_S57)
    {
        _S57 = useCells_0;
    }
    else
    {
        _S57 = false;
    }
    var _S58 : bool = !adaptive_1;
    var skipSettled_0 : bool;
    if(_S58)
    {
        skipSettled_0 = m_1.skipEmpty_0;
    }
    else
    {
        skipSettled_0 = false;
    }
    if(skipSettled_0)
    {
        skipSettled_0 = useCells_0;
    }
    else
    {
        skipSettled_0 = false;
    }
    if(skipSettled_0)
    {
        if(maximum_2)
        {
            skipSettled_0 = true;
        }
        else
        {
            skipSettled_0 = minimum_0;
        }
    }
    else
    {
        skipSettled_0 = false;
    }
    var _S59 : bool = IVolumeHooks_shadesx24defaultImpl_0();
    var _S60 : bool = ITransferFunction_hasGradientOpacityx24defaultImpl_0();
    var coarsest_1 : f32 = (ray_2.tFar_0 - ray_2.tNear_0) / f32(max(m_1.maxSteps_1, u32(2)) - u32(1));
    var color_6 : vec3<f32> = _S54;
    var alpha_1 : f32 = 0.0f;
    var value_4 : f32;
    if(minimum_0)
    {
        value_4 = 3.39999995214436425e+38f;
    }
    else
    {
        value_4 = -3.39999995214436425e+38f;
    }
    var bound_3 : f32;
    if(skipSettled_0)
    {
        bound_3 = projectionBound_0(ray_2, m_1.component_10, maximum_2, ray_2.tNear_0, ray_2.tFar_0, 2.0f * max(coarsest_1, m_1.baseStep_1), value_4);
    }
    else
    {
        bound_3 = value_4;
    }
    var _S61 : f32 = ray_2.tNear_0 + m_1.jitter_0;
    var isoSeen_0 : bool = false;
    var isoInterval_0 : i32 = i32(0);
    var t_8 : f32 = _S61;
    var steps_0 : u32 = u32(0);
    var count_0 : f32 = 0.0f;
    for(;;)
    {
        var _S62 : bool;
        if(t_8 < (ray_2.tFar_0))
        {
            _S62 = steps_0 < (m_1.maxSteps_1);
        }
        else
        {
            _S62 = false;
        }
        if(_S62)
        {
        }
        else
        {
            break;
        }
        var _S63 : u32 = steps_0 + u32(1);
        var texCoord_12 : vec3<f32> = ray_2.origin_0 + vec3<f32>(t_8) * ray_2.direction_0;
        var voxel_4 : vec3<f32> = VolumeGrid_voxelOf_0(_S55, texCoord_12);
        var _S64 : vec3<f32> = FieldSampler_locate_0(texCoord_12);
        var crossed_0 : bool;
        var skipTo_1 : f32;
        var pace_1 : f32;
        var step_6 : f32;
        if(!IVolumeSampler_presentx24defaultImpl_0(_S64))
        {
            var _S65 : f32 = t_8 + blockExit_0(_S55, ray_2.origin_0, ray_2.direction_0, t_8, IVolumeSampler_blockSizex24defaultImpl_0());
            if(_S58)
            {
                pace_1 = m_1.baseStep_1;
            }
            else
            {
                pace_1 = 3.39999995214436425e+38f;
            }
            skipTo_1 = _S65;
            step_6 = m_1.baseStep_1;
        }
        else
        {
            if(adaptive_1)
            {
                crossed_0 = true;
            }
            else
            {
                crossed_0 = _S57;
            }
            var _S66 : bool;
            if(crossed_0)
            {
                var _S67 : vec2<f32> = FieldCells_cell_0(voxel_4);
                if(_S57)
                {
                    _S66 = (_S67.x) <= (m_1.emptyThreshold_0);
                }
                else
                {
                    _S66 = false;
                }
                if(_S66)
                {
                    var _S68 : f32 = t_8 + blockExit_0(_S55, ray_2.origin_0, ray_2.direction_0, t_8, _S56);
                    if(_S58)
                    {
                        pace_1 = m_1.baseStep_1;
                    }
                    else
                    {
                        pace_1 = 3.39999995214436425e+38f;
                    }
                    skipTo_1 = _S68;
                    step_6 = m_1.baseStep_1;
                }
                else
                {
                    if(adaptive_1)
                    {
                        skipTo_1 = adaptiveStep_0(m_1.baseStep_1, _S67.y, m_1.minStepFactor_0, m_1.maxStepFactor_0);
                    }
                    else
                    {
                        skipTo_1 = m_1.baseStep_1;
                    }
                    var _S69 : f32 = skipTo_1;
                    skipTo_1 = 3.39999995214436425e+38f;
                    pace_1 = 3.39999995214436425e+38f;
                    step_6 = _S69;
                }
            }
            else
            {
                if(skipSettled_0)
                {
                    _S66 = !cellCanMove_0(m_1.component_10, FieldCells_range_0(voxel_4), maximum_2, value_4, bound_3);
                }
                else
                {
                    _S66 = false;
                }
                if(_S66)
                {
                    skipTo_1 = t_8 + blockExit_0(_S55, ray_2.origin_0, ray_2.direction_0, t_8, _S56);
                    pace_1 = m_1.baseStep_1;
                }
                else
                {
                    skipTo_1 = 3.39999995214436425e+38f;
                    pace_1 = 3.39999995214436425e+38f;
                }
                step_6 = m_1.baseStep_1;
            }
        }
        if(skipTo_1 < 3.39999995214436425e+38f)
        {
            t_8 = advancePast_0(t_8, skipTo_1, pace_1, coarsest_1);
            steps_0 = _S63;
            continue;
        }
        var _S70 : f32 = max(step_6, coarsest_1);
        if(IVolumeHooks_hiddenx24defaultImpl_0(texCoord_12))
        {
            t_8 = t_8 + _S70;
            steps_0 = _S63;
            continue;
        }
        var _S71 : VolumeSample_0 = volumeSample_0(ray_2, m_1, t_8, _S70);
        var s_10 : VolumeSample_0 = _S71;
        if(!IVolumeShaderHooks_clipx24defaultImpl_0(_S71))
        {
            var t_9 : f32 = t_8 + _S70;
            isoSeen_0 = false;
            t_8 = t_9;
            steps_0 = _S63;
            continue;
        }
        var _S72 : vec4<f32> = FieldSampler_sample_0(_S64);
        var _S73 : f32 = FieldTransfer_normalize_0(m_1.component_10, _S72[m_1.component_10]);
        s_10.values_0 = _S72;
        s_10.normalized_1 = _S73;
        var crossing_0 : f32;
        if(isosurface_0)
        {
            if(!isoSeen_0)
            {
                var _S74 : i32 = isoIntervalOf_0(_S72[m_1.component_10]);
                isoSeen_0 = true;
                isoInterval_0 = _S74;
            }
            else
            {
                var interval_0 : i32 = clamp(isoInterval_0, i32(0), i32(IVolumeHooks_isoValueCountx24defaultImpl_0()));
                var _S75 : f32 = isoBoundary_0(interval_0);
                var _S76 : bool = (_S72[m_1.component_10]) < _S75;
                var interval_1 : i32;
                if(_S76)
                {
                    var interval_2 : i32 = interval_0 - i32(1);
                    value_3 = _S75;
                    interval_1 = interval_2;
                }
                else
                {
                    value_3 = 0.0f;
                    interval_1 = interval_0;
                }
                var _S77 : i32 = interval_1 + i32(1);
                var _S78 : f32 = isoBoundary_0(_S77);
                var interval_3 : i32;
                if((_S72[m_1.component_10]) > _S78)
                {
                    crossed_0 = true;
                    crossing_0 = _S78;
                    interval_3 = _S77;
                }
                else
                {
                    crossed_0 = _S76;
                    crossing_0 = value_3;
                    interval_3 = interval_1;
                }
                if(crossed_0)
                {
                    var _S79 : vec4<f32> = classifyAt_0(s_10, _S64, FieldTransfer_normalize_0(m_1.component_10, crossing_0), m_1.normalFromOpacity_1);
                    compositeFrontToBack_0(&(color_6), &(alpha_1), _S79.xyz, _S79.w);
                }
                isoInterval_0 = interval_3;
            }
            t_8 = t_8 + _S70;
            steps_0 = _S63;
            continue;
        }
        if(!compositing_0)
        {
            if(maximum_2)
            {
                value_3 = max(value_4, _S73);
                crossing_0 = count_0;
            }
            else
            {
                if(minimum_0)
                {
                    value_3 = min(value_4, _S73);
                    crossing_0 = count_0;
                }
                else
                {
                    if((m_1.blendMode_0) != u32(3))
                    {
                        crossed_0 = true;
                    }
                    else
                    {
                        if((_S72[m_1.component_10]) >= (m_1.averageMinimum_0))
                        {
                            crossed_0 = (_S72[m_1.component_10]) <= (m_1.averageMaximum_0);
                        }
                        else
                        {
                            crossed_0 = false;
                        }
                    }
                    if(crossed_0)
                    {
                        if(count_0 == 0.0f)
                        {
                            value_3 = 0.0f;
                        }
                        else
                        {
                            value_3 = value_4;
                        }
                        var count_1 : f32 = count_0 + 1.0f;
                        value_3 = value_3 + FieldTransfer_opacity_0(m_1.component_10, _S73) * _S73;
                        crossing_0 = count_1;
                    }
                    else
                    {
                        value_3 = value_4;
                        crossing_0 = count_0;
                    }
                }
            }
            t_8 = t_8 + _S70;
            steps_0 = _S63;
            value_4 = value_3;
            count_0 = crossing_0;
            continue;
        }
        s_10.opacity_0 = FieldTransfer_opacity_0(m_1.component_10, _S73);
        IVolumeShaderHooks_opacityx24defaultImpl_1(&(s_10));
        var opacity_5 : f32 = s_10.opacity_0;
        var gradient_4 : vec3<f32>;
        if((s_10.opacity_0) > 0.0f)
        {
            if(_S59)
            {
                crossed_0 = true;
            }
            else
            {
                crossed_0 = _S60;
            }
            if(crossed_0)
            {
                gradient_4 = IVolumeSampler_gradientx24defaultImpl_0(_S64, texCoord_12, m_1.component_10);
            }
            else
            {
                gradient_4 = _S54;
            }
            var opacity_6 : f32 = correctOpacity_0(opacity_5, _S70, m_1.unitDistance_1, m_1.maxOpacity_0);
            if(_S60)
            {
                value_3 = opacity_6 * ITransferFunction_gradientOpacityx24defaultImpl_0(m_1.component_10, gradientMagnitude_0(gradient_4, _S55.spacing_1));
            }
            else
            {
                value_3 = opacity_6;
            }
            value_3 = clamp(value_3, 0.0f, 1.0f);
        }
        else
        {
            gradient_4 = _S54;
            value_3 = opacity_5;
        }
        if(value_3 > 0.0f)
        {
            s_10.gradient_0 = gradient_4;
            s_10.opacity_0 = value_3;
            s_10.color_0 = FieldTransfer_color_0(m_1.component_10, _S73);
            IVolumeShaderHooks_colorx24defaultImpl_1(&(s_10));
            if(_S59)
            {
                var normal_2 : vec3<f32>;
                if(m_1.normalFromOpacity_1)
                {
                    normal_2 = opacityGradient_0(_S64, texCoord_12, m_1.component_10);
                }
                else
                {
                    normal_2 = gradient_4;
                }
                s_10.color_0 = IVolumeHooks_shadeSamplex24defaultImpl_0(s_10, normal_2);
            }
            IVolumeShaderHooks_litx24defaultImpl_1(&(s_10));
            var sampleColor_1 : vec3<f32> = s_10.color_0;
            if(!r_0.hit_0)
            {
                r_0.hit_0 = true;
                r_0.tHit_0 = t_8;
                r_0.texCoordHit_0 = texCoord_12;
            }
            compositeFrontToBack_0(&(color_6), &(alpha_1), sampleColor_1, value_3);
            if(!r_0.visible_0)
            {
                crossed_0 = alpha_1 > 0.0117647061124444f;
            }
            else
            {
                crossed_0 = false;
            }
            if(crossed_0)
            {
                r_0.visible_0 = true;
                r_0.tVisible_0 = t_8;
                r_0.texCoordVisible_0 = texCoord_12;
            }
            if(alpha_1 >= (m_1.opaqueAlpha_0))
            {
                break;
            }
        }
        t_8 = t_8 + _S70;
        steps_0 = _S63;
    }
    if(maximum_2)
    {
        adaptive_1 = true;
    }
    else
    {
        adaptive_1 = minimum_0;
    }
    if(adaptive_1)
    {
        if(value_4 <= -3.39999995214436425e+38f)
        {
            adaptive_1 = true;
        }
        else
        {
            adaptive_1 = value_4 >= 3.39999995214436425e+38f;
        }
        if(adaptive_1)
        {
            return r_0;
        }
        var v_1 : f32 = clamp(value_4, 0.0f, 1.0f);
        var _S80 : f32 = FieldTransfer_opacity_0(m_1.component_10, v_1);
        r_0.color_2 = vec4<f32>(FieldTransfer_color_0(m_1.component_10, v_1) * vec3<f32>(_S80), _S80);
        r_0.covered_0 = true;
        return r_0;
    }
    if(!compositing_0)
    {
        adaptive_1 = !isosurface_0;
    }
    else
    {
        adaptive_1 = false;
    }
    if(adaptive_1)
    {
        if(count_0 == 0.0f)
        {
            return r_0;
        }
        if((m_1.blendMode_0) == u32(3))
        {
            value_3 = value_4 / count_0;
        }
        else
        {
            value_3 = value_4;
        }
        r_0.color_2 = vec4<f32>(vec3<f32>(clamp(value_3, 0.0f, 1.0f)), 1.0f);
        r_0.covered_0 = true;
        return r_0;
    }
    r_0.color_2 = vec4<f32>(min(color_6, vec3<f32>(1.0f)), min(alpha_1, 1.0f));
    if(alpha_1 > 0.0f)
    {
        adaptive_1 = true;
    }
    else
    {
        adaptive_1 = r_0.hit_0;
    }
    r_0.covered_0 = adaptive_1;
    return r_0;
}

fn IVolumeShaderHooks_outputx24defaultImpl_0( r_1 : ptr<function, VolumeResult_0>)
{
    return;
}

fn marchVolume_0( ray_3 : VolumeRay_0,  m_2 : VolumeMarch_0) -> VolumeResult_0
{
    var r_2 : VolumeResult_0 = marchSamples_0(ray_3, m_2);
    if(r_2.covered_0)
    {
        IVolumeShaderHooks_outputx24defaultImpl_0(&(r_2));
    }
    return r_2;
}

struct AuxLayout_0
{
     mask_0 : u32,
};

fn AuxLayout_x24init_0( mask_1 : u32) -> AuxLayout_0
{
    var _S81 : AuxLayout_0;
    _S81.mask_0 = mask_1;
    return _S81;
}

fn AuxLayout_normal_0( this_4 : AuxLayout_0) -> u32
{
    var _S82 : u32;
    if((((this_4.mask_0) & (u32(1)))) != u32(0))
    {
        _S82 = u32(2);
    }
    else
    {
        _S82 = u32(0);
    }
    return _S82;
}

fn AuxLayout_albedo_0( this_5 : AuxLayout_0) -> u32
{
    var _S83 : u32 = AuxLayout_normal_0(this_5);
    var _S84 : u32;
    if((((this_5.mask_0) & (u32(2)))) != u32(0))
    {
        _S84 = u32(3);
    }
    else
    {
        _S84 = u32(0);
    }
    return _S83 + _S84;
}

fn AuxLayout_stride_0( this_6 : AuxLayout_0) -> u32
{
    var _S85 : u32 = AuxLayout_albedo_0(this_6);
    var _S86 : u32;
    if((((this_6.mask_0) & (u32(4)))) != u32(0))
    {
        _S86 = u32(3);
    }
    else
    {
        _S86 = u32(0);
    }
    return _S85 + _S86;
}

fn Aux_store_0( i_5 : u32,  value_5 : u32)
{
    auxBuf_0[i_5] = value_5;
    return;
}

fn storeAux_0( mask_2 : u32,  pixel_0 : u32,  primitive_0 : u32,  draw_0 : u32,  normal_3 : vec3<f32>,  albedo_0 : vec3<f32>)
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
        Aux_store_0(n_0, (bitcast<u32>((normal_3.x))));
        Aux_store_0(n_0 + u32(1), (bitcast<u32>((normal_3.y))));
        Aux_store_0(n_0 + u32(2), (bitcast<u32>((normal_3.z))));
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

fn marchVolume_1( ray_4 : VolumeRay_0,  m_3 : VolumeMarch_0) -> VolumeResult_0
{
    return marchVolume_0(ray_4, m_3);
}

fn firstbithigh_0( value_6 : u32) -> u32
{
    var _S87 : u32 = firstLeadingBit(value_6);
    return _S87;
}

fn ExtremesTable_extremes_0( function_0 : u32,  level_0 : u32,  entry_0 : u32) -> vec2<f32>
{
    return extremeTable_0[level_0 * u32(1024) + entry_0];
}

fn classifyCell_0( function_1 : u32,  tableSize_0 : u32,  range_1 : vec2<f32>,  rangeMin_0 : f32,  rangeScale_0 : f32) -> vec2<f32>
{
    var low_0 : f32 = clamp((range_1.x - rangeMin_0) * rangeScale_0, 0.0f, 1.0f);
    var high_0 : f32 = clamp((range_1.y - rangeMin_0) * rangeScale_0, 0.0f, 1.0f);
    var lastEntry_0 : u32 = tableSize_0 - u32(1);
    var _S88 : f32 = f32(tableSize_0);
    var _S89 : u32 = min(u32(floor(max(low_0 * _S88 - 0.5f, 0.0f))), lastEntry_0);
    var last_3 : u32 = clamp(u32(ceil(max(high_0 * _S88 - 0.5f, 0.0f))), _S89, lastEntry_0);
    var level_1 : u32 = firstbithigh_0(last_3 - _S89 + u32(1));
    var _S90 : vec2<f32> = ExtremesTable_extremes_0(function_1, level_1, _S89);
    var _S91 : vec2<f32> = ExtremesTable_extremes_0(function_1, level_1, last_3 + u32(1) - ((u32(1) << (level_1))));
    var _S92 : f32 = max(_S90.y, _S91.y);
    return vec2<f32>(_S92, clamp(4.0f * max(high_0 - low_0, _S92 - min(_S90.x, _S91.x)), 0.0f, 1.0f));
}

@compute
@workgroup_size(64, 1, 1)
fn vol_classify(@builtin(global_invocation_id) gid_0 : vec3<u32>)
{
    var i_6 : u32 = gid_0.y * u32(65536) + gid_0.x;
    if(i_6 >= (params_0.cellCount_0))
    {
        return;
    }
    var range_2 : vec2<f32> = cellRanges_0[i_6];
    var _S93 : vec2<f32>;
    if((range_2.x) > (range_2.y))
    {
        _S93 = vec2<f32>(0.0f);
    }
    else
    {
        if((params_0.valueScale_0) < 0.0f)
        {
            _S93 = range_2.yx;
        }
        else
        {
            _S93 = range_2;
        }
        _S93 = classifyCell_0(u32(0), u32(1024), _S93, params_0.valueMin_0, params_0.valueScale_0);
    }
    classified_0[i_6] = _S93;
    return;
}

fn unproject_0( inverseViewProjection_1 : mat4x4<f32>,  ndc_0 : vec2<f32>,  depth_0 : f32) -> vec3<f32>
{
    var p_0 : vec4<f32> = (((vec4<f32>(ndc_0, depth_0, 1.0f)) * (inverseViewProjection_1)));
    return p_0.xyz / vec3<f32>(p_0.w);
}

fn VolumeRay_x24init_0( origin_2 : vec3<f32>,  direction_2 : vec3<f32>,  tNear_1 : f32,  tFar_1 : f32) -> VolumeRay_0
{
    var _S94 : VolumeRay_0;
    _S94.origin_0 = origin_2;
    _S94.direction_0 = direction_2;
    _S94.tNear_0 = tNear_1;
    _S94.tFar_0 = tFar_1;
    return _S94;
}

fn intersectUnitBox_0( origin_3 : vec3<f32>,  direction_3 : vec3<f32>) -> vec2<f32>
{
    var inverse_1 : vec3<f32> = vec3<f32>(1.0f) / direction_3;
    var t0_0 : vec3<f32> = (vec3<f32>(0.0f) - origin_3) * inverse_1;
    var t1_0 : vec3<f32> = (vec3<f32>(1.0f) - origin_3) * inverse_1;
    var tMin_0 : vec3<f32> = min(t0_0, t1_0);
    var tMax_1 : vec3<f32> = max(t0_0, t1_0);
    return vec2<f32>(max(max(tMin_0.x, tMin_0.y), tMin_0.z), min(min(tMax_1.x, tMax_1.y), tMax_1.z));
}

fn volumeRay_0( worldToTexture_1 : mat4x4<f32>,  origin_4 : vec3<f32>,  direction_4 : vec3<f32>,  tLimit_0 : f32) -> VolumeRay_0
{
    var r_3 : VolumeRay_0 = VolumeRay_x24init_0(vec3<f32>(0.0f), vec3<f32>(0.0f, 0.0f, 1.0f), 0.0f, 0.0f);
    var _S95 : vec3<f32> = (((vec4<f32>(origin_4, 1.0f)) * (worldToTexture_1))).xyz;
    r_3.origin_0 = _S95;
    var _S96 : vec3<f32> = (((vec4<f32>(direction_4, 0.0f)) * (worldToTexture_1))).xyz;
    r_3.direction_0 = _S96;
    var span_0 : vec2<f32> = intersectUnitBox_0(_S95, _S96);
    r_3.tNear_0 = max(span_0.x, 0.0f);
    r_3.tFar_0 = min(span_0.y, tLimit_0);
    return r_3;
}

fn VolumeMarch_x24init_0( blendMode_1 : u32,  component_13 : u32,  baseStep_3 : f32,  unitDistance_3 : f32,  maxOpacity_2 : f32,  maxSteps_2 : u32,  jitter_1 : f32,  adaptive_2 : bool,  minStepFactor_2 : f32,  maxStepFactor_2 : f32,  skipEmpty_1 : bool,  emptyThreshold_1 : f32,  normalFromOpacity_2 : bool,  averageMinimum_1 : f32,  averageMaximum_1 : f32,  opaqueAlpha_1 : f32,  volume_3 : u32,  textureToWorld_1 : mat4x4<f32>) -> VolumeMarch_0
{
    var _S97 : VolumeMarch_0;
    _S97.blendMode_0 = blendMode_1;
    _S97.component_10 = component_13;
    _S97.baseStep_1 = baseStep_3;
    _S97.unitDistance_1 = unitDistance_3;
    _S97.maxOpacity_0 = maxOpacity_2;
    _S97.maxSteps_1 = maxSteps_2;
    _S97.jitter_0 = jitter_1;
    _S97.adaptive_0 = adaptive_2;
    _S97.minStepFactor_0 = minStepFactor_2;
    _S97.maxStepFactor_0 = maxStepFactor_2;
    _S97.skipEmpty_0 = skipEmpty_1;
    _S97.emptyThreshold_0 = emptyThreshold_1;
    _S97.normalFromOpacity_1 = normalFromOpacity_2;
    _S97.averageMinimum_0 = averageMinimum_1;
    _S97.averageMaximum_0 = averageMaximum_1;
    _S97.opaqueAlpha_0 = opaqueAlpha_1;
    _S97.volume_1 = volume_3;
    _S97.textureToWorld_0 = textureToWorld_1;
    return _S97;
}

@compute
@workgroup_size(256, 1, 1)
fn vol_main(@builtin(global_invocation_id) gid_1 : vec3<u32>)
{
    var pix_0 : u32 = gid_1.x;
    if(pix_0 >= (params_0.width_0 * params_0.height_0))
    {
        return;
    }
    var px_0 : u32 = pix_0 % params_0.width_0;
    var py_0 : u32 = pix_0 / params_0.width_0;
    var ndc_1 : vec2<f32> = vec2<f32>((f32(px_0) + 0.5f) / f32(params_0.width_0) * 2.0f - 1.0f, 1.0f - (f32(py_0) + 0.5f) / f32(params_0.height_0) * 2.0f);
    var origin_5 : vec3<f32>;
    if((params_0.orthographic_0) != u32(0))
    {
        origin_5 = unproject_0(mat4x4<f32>(params_0.inverseViewProjection_0.data_0[i32(0)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(3)]), ndc_1, 0.0f);
    }
    else
    {
        origin_5 = params_0.eye_0.xyz;
    }
    var farPoint_0 : vec3<f32> = unproject_0(mat4x4<f32>(params_0.inverseViewProjection_0.data_0[i32(0)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(3)]), ndc_1, 1.0f);
    var direction_5 : vec3<f32> = normalize(farPoint_0 - origin_5);
    var tLimit_1 : f32 = distance(origin_5, farPoint_0);
    var surface_0 : f32 = (bitcast<f32>((surfaceDepth_0[pix_0])));
    var tLimit_2 : f32;
    if(surface_0 < 1.0f)
    {
        tLimit_2 = min(tLimit_1, dot(unproject_0(mat4x4<f32>(params_0.inverseViewProjection_0.data_0[i32(0)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(3)]), ndc_1, surface_0) - origin_5, direction_5));
    }
    else
    {
        tLimit_2 = tLimit_1;
    }
    var ray_5 : VolumeRay_0 = volumeRay_0(mat4x4<f32>(params_0.worldToTexture_0.data_0[i32(0)][i32(0)], params_0.worldToTexture_0.data_0[i32(1)][i32(0)], params_0.worldToTexture_0.data_0[i32(2)][i32(0)], params_0.worldToTexture_0.data_0[i32(3)][i32(0)], params_0.worldToTexture_0.data_0[i32(0)][i32(1)], params_0.worldToTexture_0.data_0[i32(1)][i32(1)], params_0.worldToTexture_0.data_0[i32(2)][i32(1)], params_0.worldToTexture_0.data_0[i32(3)][i32(1)], params_0.worldToTexture_0.data_0[i32(0)][i32(2)], params_0.worldToTexture_0.data_0[i32(1)][i32(2)], params_0.worldToTexture_0.data_0[i32(2)][i32(2)], params_0.worldToTexture_0.data_0[i32(3)][i32(2)], params_0.worldToTexture_0.data_0[i32(0)][i32(3)], params_0.worldToTexture_0.data_0[i32(1)][i32(3)], params_0.worldToTexture_0.data_0[i32(2)][i32(3)], params_0.worldToTexture_0.data_0[i32(3)][i32(3)]), origin_5, direction_5, tLimit_2);
    if((ray_5.tNear_0) >= (ray_5.tFar_0))
    {
        return;
    }
    var m_4 : VolumeMarch_0 = VolumeMarch_x24init_0(u32(0), u32(0), 1.0f, 1.0f, 1.0f, u32(1024), 0.0f, false, 1.0f, 1.0f, false, 0.0f, false, -3.39999995214436425e+38f, 3.39999995214436425e+38f, 0.99000000953674316f, u32(0), mat4x4<f32>(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f));
    m_4.baseStep_1 = params_0.baseStep_0;
    m_4.unitDistance_1 = params_0.unitDistance_0;
    m_4.maxSteps_1 = params_0.maxSteps_0;
    m_4.skipEmpty_0 = true;
    m_4.jitter_0 = 0.5f * params_0.baseStep_0;
    var _S98 : VolumeResult_0 = marchVolume_1(ray_5, m_4);
    var entry_1 : vec4<f32> = (((vec4<f32>(origin_5 + vec3<f32>(ray_5.tNear_0) * direction_5, 1.0f)) * (mat4x4<f32>(params_0.viewProjection_0.data_0[i32(0)][i32(0)], params_0.viewProjection_0.data_0[i32(1)][i32(0)], params_0.viewProjection_0.data_0[i32(2)][i32(0)], params_0.viewProjection_0.data_0[i32(3)][i32(0)], params_0.viewProjection_0.data_0[i32(0)][i32(1)], params_0.viewProjection_0.data_0[i32(1)][i32(1)], params_0.viewProjection_0.data_0[i32(2)][i32(1)], params_0.viewProjection_0.data_0[i32(3)][i32(1)], params_0.viewProjection_0.data_0[i32(0)][i32(2)], params_0.viewProjection_0.data_0[i32(1)][i32(2)], params_0.viewProjection_0.data_0[i32(2)][i32(2)], params_0.viewProjection_0.data_0[i32(3)][i32(2)], params_0.viewProjection_0.data_0[i32(0)][i32(3)], params_0.viewProjection_0.data_0[i32(1)][i32(3)], params_0.viewProjection_0.data_0[i32(2)][i32(3)], params_0.viewProjection_0.data_0[i32(3)][i32(3)]))));
    var depth_1 : u32 = (bitcast<u32>((clamp(entry_1.z / entry_1.w, 0.0f, 1.0f))));
    if(depth_1 < depthBuf_0[pix_0])
    {
        depthBuf_0[pix_0] = depth_1;
        var _S99 : vec3<f32> = vec3<f32>(0.0f);
        storeAux_0(params_0.auxMask_0, pix_0, u32(0), params_0.drawId_0, _S99, _S99);
    }
    if(!_S98.covered_0)
    {
        return;
    }
    var a_1 : f32 = _S98.color_2.w;
    var _S100 : f32 = 1.0f - a_1;
    colorBuf_0[pix_0] = vec4<f32>(_S98.color_2.xyz + colorBuf_0[pix_0].xyz * vec3<f32>(_S100), a_1 + colorBuf_0[pix_0].w * _S100);
    return;
}


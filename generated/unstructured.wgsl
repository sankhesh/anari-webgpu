// Generated from shaders/unstructured.slang with its default specializations
// by SlangKit (Slang 2026.13.1). Do not edit; regenerate with the
// anari_webgpu_update_wgsl target.

struct _MatrixStorage_float4x4_ColMajorstd140_0
{
    @align(16) data_0 : array<vec4<f32>, i32(4)>,
};

struct MeshUniforms_std140_0
{
    @align(16) inverseViewProjection_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) viewProjection_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) worldToObject_0 : _MatrixStorage_float4x4_ColMajorstd140_0,
    @align(16) eye_0 : vec4<f32>,
    @align(16) lower_0 : vec4<f32>,
    @align(16) upper_0 : vec4<f32>,
    @align(16) valueMin_0 : f32,
    @align(4) valueScale_0 : f32,
    @align(8) unitDistance_0 : f32,
    @align(4) bins_0 : f32,
    @align(16) width_0 : u32,
    @align(4) height_0 : u32,
    @align(8) orthographic_0 : u32,
    @align(4) cellValues_0 : u32,
    @align(16) vertexCount_0 : u32,
    @align(4) nodeCount_0 : u32,
    @align(8) maxSteps_0 : u32,
    @align(4) auxMask_0 : u32,
    @align(16) drawId_0 : u32,
    @align(4) pad0_0 : u32,
    @align(8) pad1_0 : u32,
    @align(4) pad2_0 : u32,
};

@binding(2) @group(0) var<uniform> params_0 : MeshUniforms_std140_0;
@binding(8) @group(0) var<storage, read> surfaceDepth_0 : array<u32>;

@binding(6) @group(0) var<storage, read> shell_0 : array<vec4<u32>>;

@binding(3) @group(0) var<storage, read> vertices_0 : array<vec4<f32>>;

@binding(4) @group(0) var<storage, read> tets_0 : array<vec4<u32>>;

@binding(7) @group(0) var<storage, read> integral_0 : array<vec4<f32>>;

@binding(1) @group(0) var<storage, read_write> depthBuf_0 : array<u32>;

@binding(0) @group(0) var<storage, read_write> colorBuf_0 : array<vec4<f32>>;

@binding(5) @group(0) var<storage, read_write> auxBuf_0 : array<u32>;

struct AuxLayout_0
{
     mask_0 : u32,
};

fn AuxLayout_x24init_0( mask_1 : u32) -> AuxLayout_0
{
    var _S1 : AuxLayout_0;
    _S1.mask_0 = mask_1;
    return _S1;
}

fn AuxLayout_normal_0( this_0 : AuxLayout_0) -> u32
{
    var _S2 : u32;
    if((((this_0.mask_0) & (u32(1)))) != u32(0))
    {
        _S2 = u32(2);
    }
    else
    {
        _S2 = u32(0);
    }
    return _S2;
}

fn AuxLayout_albedo_0( this_1 : AuxLayout_0) -> u32
{
    var _S3 : u32 = AuxLayout_normal_0(this_1);
    var _S4 : u32;
    if((((this_1.mask_0) & (u32(2)))) != u32(0))
    {
        _S4 = u32(3);
    }
    else
    {
        _S4 = u32(0);
    }
    return _S3 + _S4;
}

fn AuxLayout_stride_0( this_2 : AuxLayout_0) -> u32
{
    var _S5 : u32 = AuxLayout_albedo_0(this_2);
    var _S6 : u32;
    if((((this_2.mask_0) & (u32(4)))) != u32(0))
    {
        _S6 = u32(3);
    }
    else
    {
        _S6 = u32(0);
    }
    return _S5 + _S6;
}

fn Aux_store_0( i_0 : u32,  value_0 : u32)
{
    auxBuf_0[i_0] = value_0;
    return;
}

fn storeAux_0( mask_2 : u32,  pixel_0 : u32,  primitive_0 : u32,  draw_0 : u32,  normal_0 : vec3<f32>,  albedo_0 : vec3<f32>)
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
        Aux_store_0(n_0, (bitcast<u32>((normal_0.x))));
        Aux_store_0(n_0 + u32(1), (bitcast<u32>((normal_0.y))));
        Aux_store_0(n_0 + u32(2), (bitcast<u32>((normal_0.z))));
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

fn unproject_0( inverseViewProjection_1 : mat4x4<f32>,  ndc_0 : vec2<f32>,  depth_0 : f32) -> vec3<f32>
{
    var p_0 : vec4<f32> = (((vec4<f32>(ndc_0, depth_0, 1.0f)) * (inverseViewProjection_1)));
    return p_0.xyz / vec3<f32>(p_0.w);
}

fn enterNode_0( node_0 : u32,  origin_0 : vec3<f32>,  inverse_0 : vec3<f32>,  tMin_0 : f32,  tMax_0 : f32) -> f32
{
    var _S7 : u32 = node_0 * u32(2);
    var t0_0 : vec3<f32> = ((bitcast<vec3<f32>>((shell_0[_S7].xyz))) - origin_0) * inverse_0;
    var t1_0 : vec3<f32> = ((bitcast<vec3<f32>>((shell_0[_S7 + u32(1)].xyz))) - origin_0) * inverse_0;
    var tn_0 : vec3<f32> = min(t0_0, t1_0);
    var tf_0 : vec3<f32> = max(t0_0, t1_0);
    var _S8 : f32 = max(max(tn_0.x, tn_0.y), max(tn_0.z, tMin_0));
    var _S9 : f32;
    if(_S8 <= (min(min(tf_0.x, tf_0.y), min(tf_0.z, tMax_0))))
    {
        _S9 = _S8;
    }
    else
    {
        _S9 = 3.00000000549775576e+38f;
    }
    return _S9;
}

struct Hit_0
{
     t_0 : f32,
     tet_0 : u32,
     face_0 : u32,
     front_0 : bool,
};

fn traceShell_0( origin_1 : vec3<f32>,  direction_0 : vec3<f32>,  tMin_1 : f32,  tMax_1 : f32,  tie_0 : f32,  skipTet_0 : u32) -> Hit_0
{
    var best_0 : Hit_0;
    best_0.t_0 = tMax_1;
    best_0.tet_0 = u32(4294967295);
    best_0.face_0 = u32(0);
    best_0.front_0 = false;
    var _S10 : f32 = direction_0.x;
    var limit_0 : f32;
    if((abs(_S10)) > 9.99999968265522539e-21f)
    {
        limit_0 = _S10;
    }
    else
    {
        if(_S10 < 0.0f)
        {
            limit_0 = -9.99999968265522539e-21f;
        }
        else
        {
            limit_0 = 9.99999968265522539e-21f;
        }
    }
    var _S11 : f32 = direction_0.y;
    var _S12 : f32;
    if((abs(_S11)) > 9.99999968265522539e-21f)
    {
        _S12 = _S11;
    }
    else
    {
        if(_S11 < 0.0f)
        {
            _S12 = -9.99999968265522539e-21f;
        }
        else
        {
            _S12 = 9.99999968265522539e-21f;
        }
    }
    var _S13 : f32 = direction_0.z;
    var _S14 : f32;
    if((abs(_S13)) > 9.99999968265522539e-21f)
    {
        _S14 = _S13;
    }
    else
    {
        if(_S13 < 0.0f)
        {
            _S14 = -9.99999968265522539e-21f;
        }
        else
        {
            _S14 = 9.99999968265522539e-21f;
        }
    }
    var inverse_1 : vec3<f32> = vec3<f32>(1.0f) / vec3<f32>(limit_0, _S12, _S14);
    var stack_0 : array<u32, i32(32)>;
    var top_0 : u32;
    if((enterNode_0(u32(0), origin_1, inverse_1, tMin_1, best_0.t_0 + tie_0)) < 3.00000000549775576e+38f)
    {
        stack_0[i32(0)] = u32(0);
        top_0 = u32(1);
    }
    else
    {
        top_0 = u32(0);
    }
    for(;;)
    {
        if(top_0 > u32(0))
        {
        }
        else
        {
            break;
        }
        var top_1 : u32 = top_0 - u32(1);
        var _S15 : u32 = stack_0[top_1] * u32(2);
        var first_0 : u32 = shell_0[_S15].w;
        var count_0 : u32 = shell_0[_S15 + u32(1)].w;
        var top_2 : u32;
        var _S16 : bool;
        var _S17 : bool;
        if(count_0 == u32(0))
        {
            var tLeft_0 : f32 = enterNode_0(first_0, origin_1, inverse_1, tMin_1, best_0.t_0 + tie_0);
            var _S18 : u32 = first_0 + u32(1);
            var tRight_0 : f32 = enterNode_0(_S18, origin_1, inverse_1, tMin_1, best_0.t_0 + tie_0);
            var leftFirst_0 : bool = tLeft_0 <= tRight_0;
            if((max(tLeft_0, tRight_0)) < 3.00000000549775576e+38f)
            {
                _S16 = top_1 < u32(32);
            }
            else
            {
                _S16 = false;
            }
            if(_S16)
            {
                if(leftFirst_0)
                {
                    top_2 = _S18;
                }
                else
                {
                    top_2 = first_0;
                }
                stack_0[top_1] = top_2;
                top_2 = top_1 + u32(1);
            }
            else
            {
                top_2 = top_1;
            }
            if((min(tLeft_0, tRight_0)) < 3.00000000549775576e+38f)
            {
                _S17 = top_2 < u32(32);
            }
            else
            {
                _S17 = false;
            }
            if(_S17)
            {
                var _S19 : u32;
                if(leftFirst_0)
                {
                    _S19 = first_0;
                }
                else
                {
                    _S19 = _S18;
                }
                stack_0[top_2] = _S19;
                top_0 = top_2 + u32(1);
            }
            else
            {
                top_0 = top_2;
            }
            continue;
        }
        top_2 = first_0;
        for(;;)
        {
            if(top_2 < (first_0 + count_0))
            {
            }
            else
            {
                break;
            }
            var triangle_0 : vec4<u32> = shell_0[params_0.nodeCount_0 * u32(2) + top_2];
            var _S20 : u32 = triangle_0.w;
            if((_S20 / u32(4)) == skipTet_0)
            {
                top_2 = top_2 + u32(1);
                continue;
            }
            var p_1 : vec3<f32> = vertices_0[triangle_0.x].xyz;
            var e1_0 : vec3<f32> = vertices_0[triangle_0.y].xyz - p_1;
            var e2_0 : vec3<f32> = vertices_0[triangle_0.z].xyz - p_1;
            var h_0 : vec3<f32> = cross(direction_0, e2_0);
            var det_0 : f32 = dot(e1_0, h_0);
            if(det_0 == 0.0f)
            {
                top_2 = top_2 + u32(1);
                continue;
            }
            var s_0 : vec3<f32> = origin_1 - p_1;
            var u_0 : f32 = dot(s_0, h_0) / det_0;
            var q_0 : vec3<f32> = cross(s_0, e1_0);
            var v_0 : f32 = dot(direction_0, q_0) / det_0;
            var t_1 : f32 = dot(e2_0, q_0) / det_0;
            if(u_0 < -9.99999997475242708e-07f)
            {
                _S16 = true;
            }
            else
            {
                _S16 = v_0 < -9.99999997475242708e-07f;
            }
            if(_S16)
            {
                _S17 = true;
            }
            else
            {
                _S17 = (u_0 + v_0) > 1.00000095367431641f;
            }
            var _S21 : bool;
            if(_S17)
            {
                _S21 = true;
            }
            else
            {
                _S21 = t_1 < tMin_1;
            }
            var _S22 : bool;
            if(_S21)
            {
                _S22 = true;
            }
            else
            {
                _S22 = t_1 >= tMax_1;
            }
            if(_S22)
            {
                top_2 = top_2 + u32(1);
                continue;
            }
            var front_1 : bool = det_0 > 0.0f;
            var _S23 : f32 = best_0.t_0;
            var _S24 : bool;
            if((best_0.tet_0) != u32(4294967295))
            {
                _S24 = front_1 != (best_0.front_0);
            }
            else
            {
                _S24 = false;
            }
            if(_S24)
            {
                if(front_1)
                {
                    limit_0 = best_0.t_0 - tie_0;
                }
                else
                {
                    limit_0 = best_0.t_0 + tie_0;
                }
            }
            else
            {
                limit_0 = _S23;
            }
            if(t_1 >= limit_0)
            {
                top_2 = top_2 + u32(1);
                continue;
            }
            best_0.t_0 = t_1;
            best_0.tet_0 = _S20 / u32(4);
            best_0.face_0 = _S20 % u32(4);
            best_0.front_0 = front_1;
            top_2 = top_2 + u32(1);
        }
        top_0 = top_1;
    }
    return best_0;
}

fn neighborsOf_0( tet_1 : u32) -> vec4<u32>
{
    return tets_0[tet_1 * u32(2) + u32(1)];
}

struct Crossing_0
{
     tIn_0 : f32,
     tOut_0 : f32,
     faceIn_0 : u32,
     faceOut_0 : u32,
     base_1 : f32,
     slope_0 : f32,
};

fn crossTet_0( tet_2 : u32,  origin_2 : vec3<f32>,  direction_1 : vec3<f32>,  skip_0 : u32) -> Crossing_0
{
    var corner_0 : vec4<u32> = tets_0[tet_2 * u32(2)];
    var v_1 : array<vec4<f32>, i32(4)>;
    var _S25 : vec4<f32> = vertices_0[corner_0.x];
    v_1[i32(0)] = _S25;
    var _S26 : vec4<f32> = vertices_0[corner_0.y];
    v_1[i32(1)] = _S26;
    var _S27 : vec4<f32> = vertices_0[corner_0.z];
    v_1[i32(2)] = _S27;
    var _S28 : vec4<f32> = vertices_0[corner_0.w];
    v_1[i32(3)] = _S28;
    var p_2 : vec3<f32> = _S25.xyz;
    var a_1 : vec3<f32> = _S26.xyz - p_2;
    var b_0 : vec3<f32> = _S27.xyz - p_2;
    var c_0 : vec3<f32> = _S28.xyz - p_2;
    var g_0 : array<vec3<f32>, i32(4)>;
    var _S29 : vec3<f32> = cross(b_0, c_0);
    g_0[i32(1)] = _S29;
    var _S30 : vec3<f32> = cross(c_0, a_1);
    g_0[i32(2)] = _S30;
    var _S31 : vec3<f32> = cross(a_1, b_0);
    g_0[i32(3)] = _S31;
    g_0[i32(0)] = vec3<f32>(0.0f) - _S29 - _S30 - _S31;
    var volume_0 : f32 = dot(a_1, _S29);
    var r_0 : Crossing_0;
    r_0.tIn_0 = -3.00000000549775576e+38f;
    r_0.tOut_0 = 3.00000000549775576e+38f;
    r_0.faceIn_0 = u32(4);
    r_0.faceOut_0 = u32(4);
    var k_0 : u32 = u32(0);
    var base_2 : f32 = 0.0f;
    var slope_1 : f32 = 0.0f;
    for(;;)
    {
        if(k_0 < u32(4))
        {
        }
        else
        {
            break;
        }
        var _S32 : vec3<f32> = g_0[k_0];
        var _S33 : vec3<f32>;
        if(k_0 == u32(0))
        {
            _S33 = v_1[i32(1)].xyz;
        }
        else
        {
            _S33 = p_2;
        }
        var distance_0 : f32 = dot(_S32, _S33 - origin_2);
        var rate_0 : f32 = dot(g_0[k_0], direction_1);
        var base_3 : f32 = base_2 - distance_0 * v_1[k_0].w;
        var slope_2 : f32 = slope_1 + rate_0 * v_1[k_0].w;
        var _S34 : bool;
        if(k_0 == skip_0)
        {
            _S34 = true;
        }
        else
        {
            _S34 = rate_0 == 0.0f;
        }
        if(_S34)
        {
            k_0 = k_0 + u32(1);
            base_2 = base_3;
            slope_1 = slope_2;
            continue;
        }
        var t_2 : f32 = distance_0 / rate_0;
        var _S35 : bool;
        if(rate_0 < 0.0f)
        {
            _S35 = t_2 < (r_0.tOut_0);
        }
        else
        {
            _S35 = false;
        }
        if(_S35)
        {
            r_0.tOut_0 = t_2;
            r_0.faceOut_0 = k_0;
        }
        var _S36 : bool;
        if(rate_0 > 0.0f)
        {
            _S36 = t_2 > (r_0.tIn_0);
        }
        else
        {
            _S36 = false;
        }
        if(_S36)
        {
            r_0.tIn_0 = t_2;
            r_0.faceIn_0 = k_0;
        }
        k_0 = k_0 + u32(1);
        base_2 = base_3;
        slope_1 = slope_2;
    }
    if((params_0.cellValues_0) != u32(0))
    {
        r_0.base_1 = vertices_0[params_0.vertexCount_0 + tet_2 / u32(4)][tet_2 % u32(4)];
        r_0.slope_0 = 0.0f;
    }
    else
    {
        r_0.base_1 = base_2 / volume_0;
        r_0.slope_0 = slope_1 / volume_0;
    }
    return r_0;
}

fn faceToward_0( neighbors_0 : vec4<u32>,  other_0 : u32) -> u32
{
    var face_1 : u32 = u32(4);
    var k_1 : u32 = u32(0);
    for(;;)
    {
        if(k_1 < u32(4))
        {
        }
        else
        {
            break;
        }
        if((neighbors_0[k_1]) == other_0)
        {
            face_1 = k_1;
        }
        k_1 = k_1 + u32(1);
    }
    return face_1;
}

fn integralAt_0( s_1 : f32) -> vec4<f32>
{
    var x_0 : f32 = s_1 * params_0.bins_0;
    var i_1 : f32 = clamp(floor(x_0), 0.0f, params_0.bins_0 - 1.0f);
    var f_0 : f32 = x_0 - i_1;
    var _S37 : u32 = u32(i_1);
    var base_4 : u32 = u32(params_0.bins_0) + u32(1) + _S37;
    var v0_0 : vec4<f32> = integral_0[base_4];
    var v1_0 : vec4<f32> = integral_0[base_4 + u32(1)];
    if(f_0 < 0.0f)
    {
        return integral_0[_S37] + v0_0 * vec4<f32>((f_0 / params_0.bins_0));
    }
    if(f_0 > 1.0f)
    {
        return integral_0[_S37 + u32(1)] + v1_0 * vec4<f32>(((f_0 - 1.0f) / params_0.bins_0));
    }
    return integral_0[_S37] + (v0_0 * vec4<f32>(f_0) + (v1_0 - v0_0) * vec4<f32>((0.5f * f_0 * f_0))) / vec4<f32>(params_0.bins_0);
}

fn valueAt_0( s_2 : f32) -> vec4<f32>
{
    var x_1 : f32 = clamp(s_2, 0.0f, 1.0f) * params_0.bins_0;
    var _S38 : f32 = min(floor(x_1), params_0.bins_0 - 1.0f);
    var base_5 : u32 = u32(params_0.bins_0) + u32(1) + u32(_S38);
    return mix(integral_0[base_5], integral_0[base_5 + u32(1)], vec4<f32>((x_1 - _S38)));
}

fn meanOver_0( s0_0 : f32,  s1_0 : f32) -> vec4<f32>
{
    var _S39 : f32 = s1_0 - s0_0;
    if((abs(_S39) * params_0.bins_0) > 0.25f)
    {
        return (integralAt_0(s1_0) - integralAt_0(s0_0)) / vec4<f32>(_S39);
    }
    return valueAt_0(0.5f * (s0_0 + s1_0));
}

fn addSegment_0( t0_1 : f32,  t1_1 : f32,  value0_0 : f32,  value1_0 : f32,  result_0 : ptr<function, vec4<f32>>) -> bool
{
    var s0_1 : f32 = (value0_0 - params_0.valueMin_0) * params_0.valueScale_0;
    var s1_1 : f32 = (value1_0 - params_0.valueMin_0) * params_0.valueScale_0;
    var length_0 : f32 = (t1_1 - t0_1) / params_0.unitDistance_0;
    var depth_1 : f32 = meanOver_0(s0_1, s1_1).w * length_0;
    if(!(depth_1 > 0.0f))
    {
        return true;
    }
    var _S40 : f32 = s1_1 - s0_1;
    var pieces_0 : u32 = u32(clamp(ceil(min(abs(_S40) * 256.0f, depth_1 * 8.0f)), 1.0f, 32.0f));
    var _S41 : f32 = f32(pieces_0);
    var _S42 : f32 = _S40 / _S41;
    var k_2 : u32 = u32(0);
    for(;;)
    {
        if(k_2 < pieces_0)
        {
        }
        else
        {
            break;
        }
        var _S43 : u32 = k_2 + u32(1);
        var m_0 : vec4<f32> = meanOver_0(s0_1 + _S42 * f32(k_2), s0_1 + _S42 * f32(_S43));
        var _S44 : f32 = m_0.w;
        if(!(_S44 > 0.0f))
        {
            k_2 = _S43;
            continue;
        }
        var _S45 : vec4<f32> = (*result_0) + vec4<f32>(((1.0f - (*result_0).w) * (1.0f - exp(- _S44 * length_0 / _S41)))) * vec4<f32>(m_0.xyz / vec3<f32>(_S44), 1.0f);
        (*result_0) = _S45;
        if((_S45.w) >= 0.99900001287460327f)
        {
            return false;
        }
        k_2 = _S43;
    }
    return true;
}

@compute
@workgroup_size(256, 1, 1)
fn mesh_main(@builtin(global_invocation_id) gid_0 : vec3<u32>)
{
    var faceIn_1 : u32;
    var pix_0 : u32 = gid_0.x;
    if(pix_0 >= (params_0.width_0 * params_0.height_0))
    {
        return;
    }
    var px_0 : u32 = pix_0 % params_0.width_0;
    var py_0 : u32 = pix_0 / params_0.width_0;
    var ndc_1 : vec2<f32> = vec2<f32>((f32(px_0) + 0.5f) / f32(params_0.width_0) * 2.0f - 1.0f, 1.0f - (f32(py_0) + 0.5f) / f32(params_0.height_0) * 2.0f);
    var worldOrigin_0 : vec3<f32>;
    if((params_0.orthographic_0) != u32(0))
    {
        worldOrigin_0 = unproject_0(mat4x4<f32>(params_0.inverseViewProjection_0.data_0[i32(0)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(3)]), ndc_1, 0.0f);
    }
    else
    {
        worldOrigin_0 = params_0.eye_0.xyz;
    }
    var farPoint_0 : vec3<f32> = unproject_0(mat4x4<f32>(params_0.inverseViewProjection_0.data_0[i32(0)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(3)]), ndc_1, 1.0f);
    var worldDirection_0 : vec3<f32> = normalize(farPoint_0 - worldOrigin_0);
    var tLimit_0 : f32 = distance(worldOrigin_0, farPoint_0);
    var surface_0 : f32 = (bitcast<f32>((surfaceDepth_0[pix_0])));
    var tLimit_1 : f32;
    if(surface_0 < 1.0f)
    {
        tLimit_1 = min(tLimit_0, dot(unproject_0(mat4x4<f32>(params_0.inverseViewProjection_0.data_0[i32(0)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(0)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(1)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(2)], params_0.inverseViewProjection_0.data_0[i32(0)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(1)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(2)][i32(3)], params_0.inverseViewProjection_0.data_0[i32(3)][i32(3)]), ndc_1, surface_0) - worldOrigin_0, worldDirection_0));
    }
    else
    {
        tLimit_1 = tLimit_0;
    }
    var origin_3 : vec3<f32> = (((vec4<f32>(worldOrigin_0, 1.0f)) * (mat4x4<f32>(params_0.worldToObject_0.data_0[i32(0)][i32(0)], params_0.worldToObject_0.data_0[i32(1)][i32(0)], params_0.worldToObject_0.data_0[i32(2)][i32(0)], params_0.worldToObject_0.data_0[i32(3)][i32(0)], params_0.worldToObject_0.data_0[i32(0)][i32(1)], params_0.worldToObject_0.data_0[i32(1)][i32(1)], params_0.worldToObject_0.data_0[i32(2)][i32(1)], params_0.worldToObject_0.data_0[i32(3)][i32(1)], params_0.worldToObject_0.data_0[i32(0)][i32(2)], params_0.worldToObject_0.data_0[i32(1)][i32(2)], params_0.worldToObject_0.data_0[i32(2)][i32(2)], params_0.worldToObject_0.data_0[i32(3)][i32(2)], params_0.worldToObject_0.data_0[i32(0)][i32(3)], params_0.worldToObject_0.data_0[i32(1)][i32(3)], params_0.worldToObject_0.data_0[i32(2)][i32(3)], params_0.worldToObject_0.data_0[i32(3)][i32(3)])))).xyz;
    var direction_2 : vec3<f32> = (((vec4<f32>(worldDirection_0, 0.0f)) * (mat4x4<f32>(params_0.worldToObject_0.data_0[i32(0)][i32(0)], params_0.worldToObject_0.data_0[i32(1)][i32(0)], params_0.worldToObject_0.data_0[i32(2)][i32(0)], params_0.worldToObject_0.data_0[i32(3)][i32(0)], params_0.worldToObject_0.data_0[i32(0)][i32(1)], params_0.worldToObject_0.data_0[i32(1)][i32(1)], params_0.worldToObject_0.data_0[i32(2)][i32(1)], params_0.worldToObject_0.data_0[i32(3)][i32(1)], params_0.worldToObject_0.data_0[i32(0)][i32(2)], params_0.worldToObject_0.data_0[i32(1)][i32(2)], params_0.worldToObject_0.data_0[i32(2)][i32(2)], params_0.worldToObject_0.data_0[i32(3)][i32(2)], params_0.worldToObject_0.data_0[i32(0)][i32(3)], params_0.worldToObject_0.data_0[i32(1)][i32(3)], params_0.worldToObject_0.data_0[i32(2)][i32(3)], params_0.worldToObject_0.data_0[i32(3)][i32(3)])))).xyz;
    var _S46 : f32 = 0.00000999999974738f * (length(params_0.upper_0.xyz - params_0.lower_0.xyz) + length(origin_3 - vec3<f32>(0.5f) * (params_0.lower_0.xyz + params_0.upper_0.xyz))) / length(direction_2);
    var result_1 : vec4<f32> = vec4<f32>(0.0f);
    var _S47 : vec4<u32> = vec4<u32>(u32(4294967295));
    var tet_3 : u32 = u32(4294967295);
    var stall_0 : u32 = u32(0);
    var t_3 : f32 = 0.0f;
    var lastTet_0 : u32 = u32(4294967295);
    var tShell_0 : f32 = -3.00000000549775576e+38f;
    var entered_0 : bool = false;
    var faceIn_2 : u32 = u32(4);
    var around_0 : vec4<u32> = _S47;
    var tEntry_0 : f32 = 0.0f;
    var step_0 : u32 = u32(0);
    for(;;)
    {
        if(step_0 < (params_0.maxSteps_0))
        {
        }
        else
        {
            break;
        }
        var tMin_2 : f32;
        var t_4 : f32;
        var next_0 : u32;
        var tet_4 : u32;
        var faceIn_3 : u32;
        var step_1 : u32;
        var _S48 : bool;
        var around_1 : vec4<u32>;
        if(tet_3 == u32(4294967295))
        {
            if(stall_0 > u32(4))
            {
                tMin_2 = t_3 + _S46;
            }
            else
            {
                tMin_2 = max(t_3 - _S46, 0.0f);
            }
            var hit_0 : Hit_0 = traceShell_0(origin_3, direction_2, tMin_2, tLimit_1, _S46, lastTet_0);
            if((hit_0.tet_0) == u32(4294967295))
            {
                break;
            }
            if((hit_0.t_0) <= (tShell_0 + _S46))
            {
                next_0 = stall_0 + u32(1);
            }
            else
            {
                next_0 = u32(0);
            }
            var _S49 : vec4<u32> = neighborsOf_0(hit_0.tet_0);
            if(hit_0.front_0)
            {
                t_4 = max(t_3, hit_0.t_0);
                tet_4 = hit_0.tet_0;
                faceIn_3 = hit_0.face_0;
                around_1 = _S49;
                step_1 = step_0;
            }
            else
            {
                tet_4 = hit_0.tet_0;
                var faceOut_1 : u32 = hit_0.face_0;
                around_1 = _S49;
                faceIn_3 = hit_0.face_0;
                step_1 = step_0;
                for(;;)
                {
                    if(step_1 < (params_0.maxSteps_0))
                    {
                    }
                    else
                    {
                        t_4 = t_3;
                        faceIn_1 = faceIn_3;
                        break;
                    }
                    var c_1 : Crossing_0 = crossTet_0(tet_4, origin_3, direction_2, faceOut_1);
                    if((c_1.faceIn_0) == u32(4))
                    {
                        _S48 = true;
                    }
                    else
                    {
                        _S48 = (c_1.tIn_0) <= t_3;
                    }
                    if(_S48)
                    {
                        t_4 = t_3;
                        faceIn_1 = u32(4);
                        break;
                    }
                    var _S50 : vec4<u32> = around_1;
                    if((around_1[c_1.faceIn_0]) == u32(4294967295))
                    {
                        t_4 = c_1.tIn_0;
                        faceIn_1 = c_1.faceIn_0;
                        break;
                    }
                    var around_2 : vec4<u32> = neighborsOf_0(_S50[c_1.faceIn_0]);
                    var _S51 : u32 = faceToward_0(around_2, tet_4);
                    var _S52 : u32 = step_1 + u32(1);
                    tet_4 = _S50[c_1.faceIn_0];
                    faceOut_1 = _S51;
                    around_1 = around_2;
                    faceIn_3 = u32(4);
                    step_1 = _S52;
                }
                faceIn_3 = faceIn_1;
            }
            var tEntry_1 : f32;
            if(!entered_0)
            {
                tEntry_1 = t_4;
            }
            else
            {
                tEntry_1 = tEntry_0;
            }
            stall_0 = next_0;
            tShell_0 = hit_0.t_0;
            entered_0 = true;
            tEntry_0 = tEntry_1;
            var _S53 : u32 = step_1 + u32(1);
            tet_3 = tet_4;
            t_3 = t_4;
            faceIn_2 = faceIn_3;
            around_0 = around_1;
            step_0 = _S53;
            continue;
        }
        var c_2 : Crossing_0 = crossTet_0(tet_3, origin_3, direction_2, faceIn_2);
        var _S54 : bool = (c_2.faceOut_0) == u32(4);
        if(_S54)
        {
            tMin_2 = t_3;
        }
        else
        {
            tMin_2 = max(c_2.tOut_0, t_3);
        }
        var _S55 : f32 = min(tMin_2, tLimit_1);
        if(_S55 > t_3)
        {
            var _S56 : bool = addSegment_0(t_3, _S55, c_2.base_1 + c_2.slope_0 * t_3, c_2.base_1 + c_2.slope_0 * _S55, &(result_1));
            _S48 = !_S56;
        }
        else
        {
            _S48 = false;
        }
        if(_S48)
        {
            break;
        }
        if(tMin_2 >= tLimit_1)
        {
            break;
        }
        if(_S54)
        {
            next_0 = u32(4294967295);
        }
        else
        {
            next_0 = around_0[c_2.faceOut_0];
        }
        if(next_0 == u32(4294967295))
        {
            tet_4 = u32(4294967295);
            t_4 = tMin_2;
            lastTet_0 = tet_3;
            faceIn_3 = faceIn_2;
            around_1 = around_0;
            step_1 = step_0;
            var _S53 : u32 = step_1 + u32(1);
            tet_3 = tet_4;
            t_3 = t_4;
            faceIn_2 = faceIn_3;
            around_0 = around_1;
            step_0 = _S53;
            continue;
        }
        var around_3 : vec4<u32> = neighborsOf_0(next_0);
        var _S57 : u32 = faceToward_0(around_3, tet_3);
        tet_4 = next_0;
        t_4 = tMin_2;
        faceIn_3 = _S57;
        around_1 = around_3;
        step_1 = step_0;
        var _S53 : u32 = step_1 + u32(1);
        tet_3 = tet_4;
        t_3 = t_4;
        faceIn_2 = faceIn_3;
        around_0 = around_1;
        step_0 = _S53;
    }
    if(!entered_0)
    {
        return;
    }
    var entry_0 : vec4<f32> = (((vec4<f32>(worldOrigin_0 + vec3<f32>(tEntry_0) * worldDirection_0, 1.0f)) * (mat4x4<f32>(params_0.viewProjection_0.data_0[i32(0)][i32(0)], params_0.viewProjection_0.data_0[i32(1)][i32(0)], params_0.viewProjection_0.data_0[i32(2)][i32(0)], params_0.viewProjection_0.data_0[i32(3)][i32(0)], params_0.viewProjection_0.data_0[i32(0)][i32(1)], params_0.viewProjection_0.data_0[i32(1)][i32(1)], params_0.viewProjection_0.data_0[i32(2)][i32(1)], params_0.viewProjection_0.data_0[i32(3)][i32(1)], params_0.viewProjection_0.data_0[i32(0)][i32(2)], params_0.viewProjection_0.data_0[i32(1)][i32(2)], params_0.viewProjection_0.data_0[i32(2)][i32(2)], params_0.viewProjection_0.data_0[i32(3)][i32(2)], params_0.viewProjection_0.data_0[i32(0)][i32(3)], params_0.viewProjection_0.data_0[i32(1)][i32(3)], params_0.viewProjection_0.data_0[i32(2)][i32(3)], params_0.viewProjection_0.data_0[i32(3)][i32(3)]))));
    var depth_2 : u32 = (bitcast<u32>((clamp(entry_0.z / entry_0.w, 0.0f, 1.0f))));
    if(depth_2 < depthBuf_0[pix_0])
    {
        depthBuf_0[pix_0] = depth_2;
        var _S58 : vec3<f32> = vec3<f32>(0.0f);
        storeAux_0(params_0.auxMask_0, pix_0, u32(0), params_0.drawId_0, _S58, _S58);
    }
    if((result_1.w) <= 0.0f)
    {
        return;
    }
    var _S59 : f32 = min(result_1.w, 1.0f);
    var _S60 : f32 = 1.0f - _S59;
    colorBuf_0[pix_0] = vec4<f32>(min(result_1.xyz, vec3<f32>(1.0f)) + colorBuf_0[pix_0].xyz * vec3<f32>(_S60), _S59 + colorBuf_0[pix_0].w * _S60);
    return;
}


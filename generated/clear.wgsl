// Generated from shaders/clear.slang with its default specializations
// by SlangKit (Slang 2026.13.1). Do not edit; regenerate with the
// anari_webgpu_update_wgsl target.

struct ClearUniforms_std140_0
{
    @align(16) bgColor_0 : vec4<f32>,
    @align(16) width_0 : u32,
    @align(4) height_0 : u32,
    @align(8) auxMask_0 : u32,
    @align(4) keepColor_0 : u32,
};

@binding(2) @group(0) var<uniform> params_0 : ClearUniforms_std140_0;
@binding(0) @group(0) var<storage, read_write> colorBuf_0 : array<vec4<f32>>;

@binding(1) @group(0) var<storage, read_write> depthBuf_0 : array<f32>;

@binding(3) @group(0) var<storage, read_write> auxBuf_0 : array<u32>;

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

@compute
@workgroup_size(256, 1, 1)
fn main(@builtin(global_invocation_id) gid_0 : vec3<u32>)
{
    var idx_0 : u32 = gid_0.x;
    if(idx_0 >= (params_0.width_0 * params_0.height_0))
    {
        return;
    }
    if((params_0.keepColor_0) == u32(0))
    {
        colorBuf_0[idx_0] = params_0.bgColor_0;
    }
    depthBuf_0[idx_0] = 1.0f;
    var _S7 : vec3<f32> = vec3<f32>(0.0f);
    storeAux_0(params_0.auxMask_0, idx_0, u32(4294967295), u32(4294967295), _S7, _S7);
    return;
}

@compute
@workgroup_size(256, 1, 1)
fn resolve_main(@builtin(global_invocation_id) gid_1 : vec3<u32>)
{
    var n_1 : u32 = params_0.width_0 * params_0.height_0;
    var idx_1 : u32 = gid_1.x;
    if(idx_1 >= n_1)
    {
        return;
    }
    var _S8 : u32 = idx_1 + n_1;
    var _S9 : f32 = colorBuf_0[_S8].w;
    colorBuf_0[idx_1] = vec4<f32>(colorBuf_0[_S8].xyz + vec3<f32>(_S9) * colorBuf_0[idx_1].xyz, 1.0f - _S9 + _S9 * colorBuf_0[idx_1].w);
    depthBuf_0[idx_1] = min(depthBuf_0[idx_1], depthBuf_0[_S8]);
    return;
}


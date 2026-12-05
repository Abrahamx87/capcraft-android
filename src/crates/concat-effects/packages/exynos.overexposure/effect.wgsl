// Overexposure: from the GL Transitions collection (https://gl-transitions.com),
// author Ben Zhang, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 0.6f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var from_: vec4<f32>;
    var to: vec4<f32>;
    var from_m: f32;
    var to_m: f32;

    uv_1 = uv;
    let _e8 = uv_1;
    let _e9 = gl_from(_e8);
    from_ = _e9;
    let _e11 = uv_1;
    let _e12 = gl_to(_e11);
    to = _e12;
    let _e15 = gl_progress;
    let _e17 = gl_progress;
    from_m = ((1f - _e15) + (sin((x_PI * _e17)) * x_strength));
    let _e23 = gl_progress;
    let _e24 = gl_progress;
    to_m = (_e23 + (sin((x_PI * _e24)) * x_strength));
    let _e30 = from_;
    let _e32 = from_;
    let _e35 = from_m;
    let _e37 = to;
    let _e39 = to;
    let _e42 = to_m;
    let _e45 = from_;
    let _e47 = from_;
    let _e50 = from_m;
    let _e52 = to;
    let _e54 = to;
    let _e57 = to_m;
    let _e60 = from_;
    let _e62 = from_;
    let _e65 = from_m;
    let _e67 = to;
    let _e69 = to;
    let _e72 = to_m;
    let _e75 = from_;
    let _e77 = to;
    let _e79 = gl_progress;
    return vec4<f32>((((_e30.x * _e32.w) * _e35) + ((_e37.x * _e39.w) * _e42)), (((_e45.y * _e47.w) * _e50) + ((_e52.y * _e54.w) * _e57)), (((_e60.z * _e62.w) * _e65) + ((_e67.z * _e69.w) * _e72)), mix(_e75.w, _e77.w, _e79));
}

// The pictures and the cut, in GL Transitions' convention: y up, the cut's
// progress and the layer's aspect as globals.
fn gl_from(u: vec2<f32>) -> vec4<f32> { return from_at(vec2<f32>(u.x, 1.0 - u.y)); }
fn gl_to(u: vec2<f32>) -> vec4<f32> { return to_at(vec2<f32>(u.x, 1.0 - u.y)); }

fn transition(uv: vec2<f32>, progress: f32) -> vec4<f32> {
    gl_progress = progress;
    gl_ratio = frame.size.x / frame.size.y;
    return gl_transition(vec2<f32>(uv.x, 1.0 - uv.y));
}

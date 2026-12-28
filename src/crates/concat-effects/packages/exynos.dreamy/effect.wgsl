// Dreamy: from the GL Transitions collection (https://gl-transitions.com),
// author mikolalysenko, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;

var<private> progress_2: f32;
var<private> gl_ratio: f32;



fn x_offset(gl_progress: f32, x: f32, theta: f32) -> vec2<f32> {
    var progress_1: f32;
    var x_1: f32;
    var theta_1: f32;
    var phase: f32;
    var shifty: f32;

    progress_1 = gl_progress;
    x_1 = x;
    theta_1 = theta;
    let _e10 = progress_1;
    let _e11 = progress_1;
    let _e13 = progress_1;
    let _e15 = theta_1;
    phase = (((_e10 * _e11) + _e13) + _e15);
    let _e19 = progress_1;
    let _e22 = progress_1;
    let _e23 = x_1;
    shifty = ((0.03f * _e19) * cos((10f * (_e22 + _e23))));
    let _e30 = shifty;
    return vec2<f32>(0f, _e30);
}

fn gl_transition(p: vec2<f32>) -> vec4<f32> {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e6 = p_1;
    let _e7 = progress_2;
    let _e8 = p_1;
    let _e11 = x_offset(_e7, _e8.x, 0f);
    let _e13 = gl_from((_e6 + _e11));
    let _e14 = p_1;
    let _e16 = progress_2;
    let _e18 = p_1;
    let _e21 = x_offset((1f - _e16), _e18.x, 3.14f);
    let _e23 = gl_to((_e14 + _e21));
    let _e24 = progress_2;
    return mix(_e13, _e23, vec4(_e24));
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

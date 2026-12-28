// Cross Warp: from the GL Transitions collection (https://gl-transitions.com),
// author Eke Péter <peterekepeter@gmail.com>, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(p: vec2<f32>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var x: f32;

    p_1 = p;
    let _e6 = gl_progress;
    x = _e6;
    let _e10 = x;
    let _e13 = p_1;
    x = smoothstep(0f, 1f, (((_e10 * 2f) + _e13.x) - 1f));
    let _e19 = p_1;
    let _e24 = x;
    let _e30 = gl_from((((_e19 - vec2(0.5f)) * (1f - _e24)) + vec2(0.5f)));
    let _e31 = p_1;
    let _e35 = x;
    let _e40 = gl_to((((_e31 - vec2(0.5f)) * _e35) + vec2(0.5f)));
    let _e41 = x;
    return mix(_e30, _e40, vec4(_e41));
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

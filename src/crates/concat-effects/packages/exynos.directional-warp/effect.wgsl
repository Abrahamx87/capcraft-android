// Directional Warp: from the GL Transitions collection (https://gl-transitions.com),
// author pschroen, licence MIT. Ported from GLSL to WGSL.
const x_smoothness: f32 = 0.1f;
const x_direction: vec2<f32> = vec2<f32>(-1f, 1f);
const x_center: vec2<f32> = vec2<f32>(0.5f, 0.5f);

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var v: vec2<f32> = vec2<f32>(-0.70710677f, 0.70710677f);
    var d: f32;
    var m: f32;

    uv_1 = uv;
    let _e17 = v;
    let _e18 = v;
    let _e21 = v;
    v = (_e17 / vec2((abs(_e18.x) + abs(_e21.y))));
    let _e27 = v;
    let _e33 = v;
    d = ((_e27.x * 0.5f) + (_e33.y * 0.5f));
    let _e45 = v;
    let _e47 = uv_1;
    let _e50 = v;
    let _e52 = uv_1;
    let _e56 = d;
    let _e59 = gl_progress;
    m = (1f - smoothstep(-0.1f, 0f, (((_e45.x * _e47.x) + (_e50.y * _e52.y)) - ((_e56 - 0.5f) + (_e59 * 1.1f)))));
    let _e69 = uv_1;
    let _e74 = m;
    let _e80 = gl_from((((_e69 - vec2(0.5f)) * (1f - _e74)) + vec2(0.5f)));
    let _e81 = uv_1;
    let _e85 = m;
    let _e90 = gl_to((((_e81 - vec2(0.5f)) * _e85) + vec2(0.5f)));
    let _e91 = m;
    return mix(_e80, _e90, vec4(_e91));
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

// Ripple: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_amplitude: f32 = 100f;
const x_speed: f32 = 50f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var dir: vec2<f32>;
    var dist: f32;
    var offset: vec2<f32>;

    uv_1 = uv;
    let _e8 = uv_1;
    dir = (_e8 - vec2(0.5f));
    let _e13 = dir;
    dist = length(_e13);
    let _e16 = dir;
    let _e17 = gl_progress;
    let _e18 = dist;
    let _e21 = gl_progress;
    let _e31 = gl_progress;
    offset = (((_e16 * (sin((((_e17 * _e18) * x_amplitude) - (_e21 * x_speed))) + 0.5f)) / vec2(30f)) * _e31);
    let _e34 = uv_1;
    let _e35 = offset;
    let _e37 = gl_from((_e34 + _e35));
    let _e38 = uv_1;
    let _e39 = gl_to(_e38);
    let _e42 = gl_progress;
    return mix(_e37, _e39, vec4(smoothstep(0.2f, 1f, _e42)));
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

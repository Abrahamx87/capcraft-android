// Simple Zoom: from the GL Transitions collection (https://gl-transitions.com),
// author 0gust1, licence MIT. Ported from GLSL to WGSL.
const x_zoom_quickness: f32 = 0.8f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_zoom(uv: vec2<f32>, amount: f32) -> vec2<f32> {
    var uv_1: vec2<f32>;
    var amount_1: f32;

    uv_1 = uv;
    amount_1 = amount;
    let _e10 = uv_1;
    let _e15 = amount_1;
    return (vec2(0.5f) + ((_e10 - vec2(0.5f)) * (1f - _e15)));
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var nQuick: f32 = 0.8f;

    uv_3 = uv_2;
    let _e12 = uv_3;
    let _e14 = nQuick;
    let _e15 = gl_progress;
    let _e17 = x_zoom(_e12, smoothstep(0f, _e14, _e15));
    let _e18 = gl_from(_e17);
    let _e19 = uv_3;
    let _e20 = gl_to(_e19);
    let _e21 = nQuick;
    let _e25 = gl_progress;
    return mix(_e18, _e20, vec4(smoothstep((_e21 - 0.2f), 1f, _e25)));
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

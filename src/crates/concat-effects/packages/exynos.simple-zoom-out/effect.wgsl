// Simple Zoom Out: from the GL Transitions collection (https://gl-transitions.com),
// author Tianshuo, licence MIT. Ported from GLSL to WGSL.
const x_zoom_quickness: f32 = 0.8f;
const x_fade: bool = true;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_zoom(uv: vec2<f32>, amount: f32) -> vec2<f32> {
    var uv_1: vec2<f32>;
    var amount_1: f32;

    uv_1 = uv;
    amount_1 = amount;
    let _e11 = uv_1;
    let _e16 = amount_1;
    return (vec2(0.5f) + ((_e11 - vec2(0.5f)) * (1f - _e16)));
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var nQuick: f32 = 0.8f;
    var local: f32;
    var local_1: f32;

    uv_3 = uv_2;
    let _e13 = uv_3;
    let _e14 = gl_from(_e13);
    let _e15 = uv_3;
    let _e18 = nQuick;
    let _e21 = gl_progress;
    let _e24 = x_zoom(_e15, (1f - smoothstep((1f - _e18), 1f, _e21)));
    let _e25 = gl_to(_e24);
    if x_fade {
        let _e27 = nQuick;
        let _e30 = gl_progress;
        local_1 = smoothstep((1f - _e27), 1f, _e30);
    } else {
        let _e32 = gl_progress;
        let _e34 = nQuick;
        if (_e32 < (1f - _e34)) {
            local = 0f;
        } else {
            local = 1f;
        }
        let _e40 = local;
        local_1 = _e40;
    }
    let _e42 = local_1;
    return mix(_e14, _e25, vec4(_e42));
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

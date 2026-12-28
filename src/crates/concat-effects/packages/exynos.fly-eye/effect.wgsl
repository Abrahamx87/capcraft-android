// Fly Eye: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_size: f32 = 0.04f;
const x_zoom: f32 = 50f;
const x_colorSeparation: f32 = 0.3f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(p: vec2<f32>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var inv: f32;
    var disp: vec2<f32>;
    var texTo: vec4<f32>;
    var fromCenter: vec4<f32>;
    var texFrom: vec4<f32>;

    p_1 = p;
    let _e10 = gl_progress;
    inv = (1f - _e10);
    let _e13 = p_1;
    let _e17 = p_1;
    disp = (x_size * vec2<f32>(cos((x_zoom * _e13.x)), sin((x_zoom * _e17.y))));
    let _e24 = p_1;
    let _e25 = inv;
    let _e26 = disp;
    let _e29 = gl_to((_e24 + (_e25 * _e26)));
    texTo = _e29;
    let _e31 = p_1;
    let _e32 = gl_progress;
    let _e33 = disp;
    let _e36 = gl_from((_e31 + (_e32 * _e33)));
    fromCenter = _e36;
    let _e38 = p_1;
    let _e39 = gl_progress;
    let _e40 = disp;
    let _e47 = gl_from((_e38 + ((_e39 * _e40) * 0.7f)));
    let _e49 = fromCenter;
    let _e51 = p_1;
    let _e52 = gl_progress;
    let _e53 = disp;
    let _e60 = gl_from((_e51 + ((_e52 * _e53) * 1.3f)));
    let _e62 = fromCenter;
    texFrom = vec4<f32>(_e47.x, _e49.y, _e60.z, _e62.w);
    let _e66 = texTo;
    let _e67 = gl_progress;
    let _e69 = texFrom;
    let _e70 = inv;
    return ((_e66 * _e67) + (_e69 * _e70));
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

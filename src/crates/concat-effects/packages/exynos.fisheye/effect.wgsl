// Fisheye: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 0.8f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var h: f32;
    var k: f32;
    var aspect: vec2<f32>;
    var c: vec2<f32>;
    var r: f32;
    var q: vec2<f32>;

    uv_1 = uv;
    let _e11 = gl_progress;
    h = smoothstep(0f, 1f, (1f - abs(((2f * _e11) - 1f))));
    let _e25 = h;
    k = (1f - pow(0.19999999f, _e25));
    let _e29 = gl_ratio;
    aspect = vec2<f32>(_e29, 1f);
    let _e33 = uv_1;
    let _e37 = aspect;
    c = ((_e33 - vec2(0.5f)) * _e37);
    let _e40 = c;
    let _e43 = aspect;
    r = (length(_e40) / length((0.5f * _e43)));
    let _e49 = uv_1;
    let _e54 = k;
    let _e56 = k;
    let _e57 = r;
    let _e59 = r;
    q = (vec2(0.5f) + ((_e49 - vec2(0.5f)) * ((1f - _e54) + ((_e56 * _e57) * _e59))));
    let _e66 = q;
    let _e67 = gl_from(_e66);
    let _e68 = q;
    let _e69 = gl_to(_e68);
    let _e72 = gl_progress;
    return mix(_e67, _e69, vec4(smoothstep(0.38f, 0.62f, _e72)));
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

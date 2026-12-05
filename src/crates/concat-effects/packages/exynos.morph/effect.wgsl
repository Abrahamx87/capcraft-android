// Morph: from the GL Transitions collection (https://gl-transitions.com),
// author paniq, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 0.1f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(p: vec2<f32>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var ca: vec4<f32>;
    var cb: vec4<f32>;
    var oa: vec2<f32>;
    var ob: vec2<f32>;
    var oc: vec2<f32>;
    var w0_: f32;
    var w1_: f32;

    p_1 = p;
    let _e7 = p_1;
    let _e8 = gl_from(_e7);
    ca = _e8;
    let _e10 = p_1;
    let _e11 = gl_to(_e10);
    cb = _e11;
    let _e13 = ca;
    let _e15 = ca;
    oa = ((((_e13.xy + vec2(_e15.z)) * 0.5f) * 2f) - vec2(1f));
    let _e27 = cb;
    let _e29 = cb;
    ob = ((((_e27.xy + vec2(_e29.z)) * 0.5f) * 2f) - vec2(1f));
    let _e41 = oa;
    let _e42 = ob;
    oc = (mix(_e41, _e42, vec2(0.5f)) * x_strength);
    let _e48 = gl_progress;
    w0_ = _e48;
    let _e51 = w0_;
    w1_ = (1f - _e51);
    let _e54 = p_1;
    let _e55 = oc;
    let _e56 = w0_;
    let _e59 = gl_from((_e54 + (_e55 * _e56)));
    let _e60 = p_1;
    let _e61 = oc;
    let _e62 = w1_;
    let _e65 = gl_to((_e60 - (_e61 * _e62)));
    let _e66 = gl_progress;
    return mix(_e59, _e65, vec4(_e66));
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

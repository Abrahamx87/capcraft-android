// Color Phase: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_fromStep: vec4<f32> = vec4<f32>(0f, 0.2f, 0.4f, 0f);
const x_toStep: vec4<f32> = vec4<f32>(0.6f, 0.8f, 1f, 1f);

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var a: vec4<f32>;
    var b: vec4<f32>;

    uv_1 = uv;
    let _e8 = uv_1;
    let _e9 = gl_from(_e8);
    a = _e9;
    let _e11 = uv_1;
    let _e12 = gl_to(_e11);
    b = _e12;
    let _e14 = a;
    let _e15 = b;
    let _e16 = gl_progress;
    return mix(_e14, _e15, smoothstep(x_fromStep, x_toStep, vec4(_e16)));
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

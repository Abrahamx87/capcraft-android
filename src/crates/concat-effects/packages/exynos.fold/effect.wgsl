// Fold: from the GL Transitions collection (https://gl-transitions.com),
// author nwoeanhinnogaehr, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;

    uv_1 = uv;
    let _e6 = gl_progress;
    let _e9 = uv_1;
    let _e11 = gl_progress;
    if ((_e6 == 0f) || (_e9.x > _e11)) {
        let _e14 = uv_1;
        let _e15 = gl_progress;
        let _e20 = gl_progress;
        let _e25 = gl_from(((_e14 - vec2<f32>(_e15, 0f)) / vec2<f32>((1f - _e20), 1f)));
        return _e25;
    }
    let _e26 = uv_1;
    let _e27 = gl_progress;
    let _e31 = gl_to((_e26 / vec2<f32>(_e27, 1f)));
    return _e31;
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

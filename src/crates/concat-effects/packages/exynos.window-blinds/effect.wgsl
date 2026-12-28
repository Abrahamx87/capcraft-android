// Window Blinds: from the GL Transitions collection (https://gl-transitions.com),
// author Fabien Benetou, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var t: f32;

    uv_1 = uv;
    let _e6 = gl_progress;
    t = _e6;
    let _e8 = uv_1;
    let _e12 = gl_progress;
    let _e14 = floor(((_e8.y * 100f) * _e12));
    if ((_e14 - (floor((_e14 / 2f)) * 2f)) == 0f) {
        let _e22 = t;
        t = (_e22 * 1.5f);
    }
    let _e27 = uv_1;
    let _e28 = gl_from(_e27);
    let _e29 = uv_1;
    let _e30 = gl_to(_e29);
    let _e31 = t;
    let _e32 = gl_progress;
    let _e35 = gl_progress;
    return mix(_e28, _e30, vec4(mix(_e31, _e32, smoothstep(0.8f, 1f, _e35))));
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

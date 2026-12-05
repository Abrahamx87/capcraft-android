// Clock Wipe: from the GL Transitions collection (https://gl-transitions.com),
// author Fernando Kuteken, licence MIT. Ported from GLSL to WGSL.
const x_startingAngle: f32 = 90f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var offset: f32 = 1.5707964f;
    var angle: f32;
    var normalizedAngle: f32;

    uv_1 = uv;
    let _e13 = uv_1;
    let _e17 = uv_1;
    let _e22 = offset;
    angle = (atan2((_e13.y - 0.5f), (_e17.x - 0.5f)) + _e22);
    let _e25 = angle;
    normalizedAngle = ((_e25 + 3.1415927f) / 6.2831855f);
    let _e33 = normalizedAngle;
    let _e34 = normalizedAngle;
    normalizedAngle = (_e33 - floor(_e34));
    let _e37 = uv_1;
    let _e38 = gl_from(_e37);
    let _e39 = uv_1;
    let _e40 = gl_to(_e39);
    let _e41 = normalizedAngle;
    let _e42 = gl_progress;
    return mix(_e38, _e40, vec4(step(_e41, _e42)));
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

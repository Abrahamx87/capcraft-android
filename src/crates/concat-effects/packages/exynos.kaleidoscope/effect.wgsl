// Kaleidoscope: from the GL Transitions collection (https://gl-transitions.com),
// author nwoeanhinnogaehr, licence MIT. Ported from GLSL to WGSL.
const x_speed: f32 = 1f;
const x_angle: f32 = 1f;
const x_power: f32 = 1.5f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: vec2<f32>;
    var q: vec2<f32>;
    var t: f32;
    var i: i32 = 0i;

    uv_1 = uv;
    let _e9 = uv_1;
    p = (_e9.xy / vec2(1f));
    let _e16 = p;
    q = _e16;
    let _e18 = gl_progress;
    t = (pow(_e18, x_power) * x_speed);
    let _e22 = p;
    p = (_e22 - vec2(0.5f));
    loop {
        let _e28 = i;
        if !((_e28 < 7i)) {
            break;
        }
        {
            let _e35 = t;
            let _e37 = p;
            let _e40 = t;
            let _e42 = p;
            let _e46 = t;
            let _e48 = p;
            let _e51 = t;
            let _e53 = p;
            p = vec2<f32>(((sin(_e35) * _e37.x) + (cos(_e40) * _e42.y)), ((sin(_e46) * _e48.y) - (cos(_e51) * _e53.x)));
            let _e58 = t;
            t = (_e58 + x_angle);
            let _e60 = p;
            let _e62 = vec2(2f);
            p = abs(((_e60 - (floor((_e60 / _e62)) * _e62)) - vec2(1f)));
        }
        continuing {
            let _e32 = i;
            i = (_e32 + 1i);
        }
    }
    let _e71 = p;
    let _e73 = vec2(1f);
    let _e79 = q;
    let _e80 = gl_from(_e79);
    let _e81 = q;
    let _e82 = gl_to(_e81);
    let _e83 = gl_progress;
    let _e86 = p;
    let _e87 = gl_from(_e86);
    let _e88 = p;
    let _e89 = gl_to(_e88);
    let _e90 = gl_progress;
    let _e95 = gl_progress;
    return mix(mix(_e80, _e82, vec4(_e83)), mix(_e87, _e89, vec4(_e90)), vec4((1f - (2f * abs((_e95 - 0.5f))))));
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

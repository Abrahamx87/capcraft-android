// Swirl: from the GL Transitions collection (https://gl-transitions.com),
// author Sergey Kosarevsky, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 1f;
const x_radius: f32 = 0.9f;
const x_center: vec2<f32> = vec2<f32>(0.5f, 0.5f);
const x_PI: f32 = 3.1415927f;
const x_TAU: f32 = 6.2831855f;
const x_ZOOM: f32 = 0.12f;
const x_BLUR: f32 = 0.05f;
const x_TAPS: i32 = 12i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirrored(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;
    var m: vec2<f32>;

    v_1 = v;
    let _e14 = v_1;
    let _e16 = vec2(2f);
    m = (_e14 - (floor((_e14 / _e16)) * _e16));
    let _e22 = m;
    let _e24 = m;
    let _e28 = m;
    return mix(_e22, (vec2(2f) - _e24), step(vec2(1f), _e28));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var s: f32;
    var amount: f32;
    var speed: f32;
    var reveal: f32;
    var aspect: vec2<f32>;
    var d: vec2<f32>;
    var x: f32;
    var falloff: f32;
    var twist: f32;
    var angle: f32;
    var spread: f32;
    var col: vec4<f32> = vec4(0f);
    var total: f32 = 0f;
    var i: i32 = 0i;
    var k: f32;
    var w: f32;
    var a: f32;
    var c: f32;
    var sn: f32;
    var q: vec2<f32>;

    uv_1 = uv;
    let _e14 = gl_progress;
    s = sin((x_PI * _e14));
    let _e18 = s;
    let _e19 = s;
    amount = (_e18 * _e19);
    let _e22 = gl_progress;
    speed = (x_PI * sin((x_TAU * _e22)));
    let _e29 = gl_progress;
    reveal = smoothstep(0.3f, 0.7f, _e29);
    let _e32 = gl_ratio;
    aspect = vec2<f32>(_e32, 1f);
    let _e36 = uv_1;
    let _e38 = aspect;
    d = ((_e36 - x_center) * _e38);
    let _e41 = d;
    x = clamp((length(_e41) / 0.9f), 0f, 1f);
    let _e52 = x;
    let _e55 = x;
    falloff = ((1f - _e52) * (1f - _e55));
    let _e62 = falloff;
    twist = (6.2831855f * _e62);
    let _e65 = twist;
    let _e66 = amount;
    angle = (_e65 * _e66);
    let _e69 = twist;
    let _e70 = speed;
    spread = clamp(((_e69 * _e70) * x_BLUR), -1.2f, 1.2f);
    let _e78 = d;
    let _e80 = amount;
    let _e82 = falloff;
    d = (_e78 * (1f - ((x_ZOOM * _e80) * _e82)));
    loop {
        let _e93 = i;
        if !((_e93 < x_TAPS)) {
            break;
        }
        {
            let _e99 = i;
            k = ((f32(_e99) / 11f) - 0.5f);
            let _e110 = k;
            w = (1f - abs(_e110));
            let _e114 = angle;
            let _e115 = spread;
            let _e116 = k;
            a = (_e114 + (_e115 * _e116));
            let _e120 = a;
            c = cos(_e120);
            let _e123 = a;
            sn = sin(_e123);
            let _e126 = c;
            let _e127 = d;
            let _e130 = sn;
            let _e131 = d;
            let _e135 = sn;
            let _e136 = d;
            let _e139 = c;
            let _e140 = d;
            let _e145 = aspect;
            let _e148 = x_mirrored((x_center + (vec2<f32>(((_e126 * _e127.x) - (_e130 * _e131.y)), ((_e135 * _e136.x) + (_e139 * _e140.y))) / _e145)));
            q = _e148;
            let _e150 = col;
            let _e151 = q;
            let _e152 = gl_from(_e151);
            let _e153 = q;
            let _e154 = gl_to(_e153);
            let _e155 = reveal;
            let _e158 = w;
            col = (_e150 + (mix(_e152, _e154, vec4(_e155)) * _e158));
            let _e161 = total;
            let _e162 = w;
            total = (_e161 + _e162);
        }
        continuing {
            let _e96 = i;
            i = (_e96 + 1i);
        }
    }
    let _e164 = col;
    let _e165 = total;
    return (_e164 / vec4(_e165));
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

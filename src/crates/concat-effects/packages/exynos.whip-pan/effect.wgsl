// Whip Pan: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(-1f, 0f);
const x_blur: f32 = 0.4f;
const x_SAMPLES: i32 = 24i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_strip(q: vec2<f32>, d: vec2<f32>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var d_1: vec2<f32>;
    var qt: vec2<f32>;

    q_1 = q;
    d_1 = d;
    let _e11 = q_1;
    let _e12 = d_1;
    qt = (_e11 + _e12);
    let _e15 = q_1;
    let _e19 = d_1;
    let _e23 = d_1;
    let _e24 = d_1;
    if (dot((_e15 - vec2(0.5f)), -(_e19)) < (0.5f * dot(_e23, _e24))) {
        {
            let _e28 = q_1;
            let _e34 = gl_from(clamp(_e28, vec2(0f), vec2(1f)));
            return _e34;
        }
    }
    let _e35 = qt;
    let _e41 = gl_to(clamp(_e35, vec2(0f), vec2(1f)));
    return _e41;
}

fn x_rand(co: vec2<f32>) -> f32 {
    var co_1: vec2<f32>;

    co_1 = co;
    let _e9 = co_1;
    return fract((sin(dot(_e9, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var d_2: vec2<f32> = vec2<f32>(-1f, 0f);
    var p: f32;
    var h: f32;
    var e: f32;
    var local: f32;
    var pos: f32;
    var len: f32;
    var q_2: vec2<f32>;
    var jitter: f32;
    var color: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var i: i32 = 0i;
    var t: f32;
    var c: vec4<f32>;

    uv_1 = uv;
    let _e17 = gl_progress;
    p = _e17;
    let _e21 = p;
    h = (1f - abs(((2f * _e21) - 1f)));
    let _e29 = h;
    let _e33 = h;
    let _e35 = h;
    e = ((0.5f * _e29) * (0.1f + ((0.9f * _e33) * _e35)));
    let _e40 = p;
    if (_e40 < 0.5f) {
        let _e43 = e;
        local = _e43;
    } else {
        let _e45 = e;
        local = (1f - _e45);
    }
    let _e48 = local;
    pos = _e48;
    let _e50 = h;
    let _e54 = h;
    let _e56 = h;
    len = (((x_blur * _e50) * (0.1f + ((2.7f * _e54) * _e56))) / 2.8f);
    let _e63 = uv_1;
    let _e64 = d_2;
    let _e65 = pos;
    q_2 = (_e63 - (_e64 * _e65));
    let _e69 = uv_1;
    let _e70 = x_rand(_e69);
    jitter = _e70;
    loop {
        let _e79 = i;
        if !((_e79 < x_SAMPLES)) {
            break;
        }
        {
            let _e85 = i;
            let _e87 = jitter;
            t = (((f32(_e85) + _e87) / 24f) - 0.5f);
            let _e95 = q_2;
            let _e96 = d_2;
            let _e97 = t;
            let _e99 = len;
            let _e102 = d_2;
            let _e103 = x_strip((_e95 + ((_e96 * _e97) * _e99)), _e102);
            c = _e103;
            let _e105 = color;
            let _e106 = c;
            let _e108 = c;
            color = (_e105 + (_e106.xyz * _e108.w));
            let _e112 = alpha;
            let _e113 = c;
            alpha = (_e112 + _e113.w);
        }
        continuing {
            let _e82 = i;
            i = (_e82 + 1i);
        }
    }
    let _e116 = color;
    let _e117 = alpha;
    let _e121 = (_e116 / vec3(max(_e117, 0.00001f)));
    let _e122 = alpha;
    return vec4<f32>(_e121.x, _e121.y, _e121.z, (_e122 / 24f));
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

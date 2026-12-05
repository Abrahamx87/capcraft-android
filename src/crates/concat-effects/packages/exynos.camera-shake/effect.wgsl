// Camera Shake: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 0.5f;
const x_jolts: f32 = 12f;
const x_blur: f32 = 0.5f;
const x_split: f32 = 0.5f;
const x_TAPS: i32 = 10i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e11 = v_1;
    v3_ = fract((vec3<f32>(_e11.xyx) * 0.1031f));
    let _e18 = v3_;
    let _e19 = v3_;
    let _e20 = v3_;
    v3_ = (_e18 + vec3(dot(_e19, (_e20.yzx + vec3(33.33f)))));
    let _e28 = v3_;
    let _e30 = v3_;
    let _e33 = v3_;
    return fract(((_e28.x + _e30.y) * _e33.z));
}

fn x_mirror(v_2: vec2<f32>) -> vec2<f32> {
    var v_3: vec2<f32>;

    v_3 = v_2;
    let _e13 = v_3;
    let _e15 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e13 - (floor((_e13 / _e15)) * _e15)))));
}

fn x_jolt(k: f32) -> vec3<f32> {
    var k_1: f32;
    var a: f32;
    var m: f32;

    k_1 = k;
    let _e12 = k_1;
    let _e15 = k_1;
    let _e18 = x_hash12_(vec2<f32>(_e15, 11f));
    a = ((2.4f * _e12) + (1.2f * _e18));
    let _e24 = k_1;
    let _e27 = x_hash12_(vec2<f32>(_e24, 23f));
    m = (0.55f + (0.45f * _e27));
    let _e31 = m;
    let _e32 = a;
    let _e35 = m;
    let _e36 = a;
    let _e40 = k_1;
    let _e43 = x_hash12_(vec2<f32>(_e40, 37f));
    return vec3<f32>((_e31 * cos(_e32)), (_e35 * sin(_e36)), ((2f * _e43) - 1f));
}

fn x_envelope(t: f32) -> f32 {
    var t_1: f32;
    var h: f32;

    t_1 = t;
    let _e14 = t_1;
    h = clamp((1.6f * (1f - abs(((2f * _e14) - 1f)))), 0f, 1f);
    let _e25 = h;
    let _e26 = h;
    let _e30 = h;
    return ((_e25 * _e26) * (3f - (2f * _e30)));
}

fn x_shot(uv: vec2<f32>, t_2: f32, incoming: bool) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var t_3: f32;
    var incoming_1: bool;
    var env: f32;
    var s: f32;
    var k_2: f32;
    var g: f32;
    var e: f32;
    var j: vec3<f32>;
    var omax: f32;
    var rmax: f32;
    var off: vec2<f32>;
    var roll: f32;
    var zoom: f32;
    var q: vec2<f32>;
    var p: vec2<f32>;
    var local: vec4<f32>;
    var c: vec4<f32>;

    uv_1 = uv;
    t_3 = t_2;
    incoming_1 = incoming;
    let _e15 = t_3;
    let _e16 = x_envelope(_e15);
    env = _e16;
    let _e18 = t_3;
    s = ((_e18 - 0.5f) * x_jolts);
    let _e23 = s;
    k_2 = floor(_e23);
    let _e27 = s;
    let _e28 = k_2;
    g = (1f - (_e27 - _e28));
    let _e33 = g;
    let _e34 = g;
    let _e36 = g;
    e = (1f - ((_e33 * _e34) * _e36));
    let _e40 = k_2;
    let _e41 = x_jolt(_e40);
    let _e42 = k_2;
    let _e45 = x_jolt((_e42 + 1f));
    let _e46 = e;
    let _e49 = env;
    j = (mix(_e41, _e45, vec3(_e46)) * _e49);
    let _e55 = env;
    omax = (0.07f * _e55);
    let _e61 = env;
    rmax = (0.035f * _e61);
    let _e64 = j;
    let _e66 = omax;
    off = (_e64.xy * _e66);
    let _e69 = j;
    let _e71 = rmax;
    roll = (_e69.z * _e71);
    let _e74 = rmax;
    let _e76 = rmax;
    let _e78 = gl_ratio;
    let _e80 = gl_ratio;
    let _e87 = omax;
    zoom = ((cos(_e74) + (sin(_e76) * max(_e78, (1f / _e80)))) / (1f - (2f * _e87)));
    let _e92 = uv_1;
    let _e96 = gl_ratio;
    q = ((_e92 - vec2(0.5f)) * vec2<f32>(_e96, 1f));
    let _e101 = roll;
    let _e103 = roll;
    let _e105 = roll;
    let _e108 = roll;
    let _e113 = q;
    let _e115 = zoom;
    q = ((mat2x2<f32>(vec2<f32>(cos(_e101), sin(_e103)), vec2<f32>(-(sin(_e105)), cos(_e108))) * _e113) / vec2(_e115));
    let _e118 = q;
    let _e119 = gl_ratio;
    let _e126 = off;
    let _e128 = x_mirror((((_e118 / vec2<f32>(_e119, 1f)) + vec2(0.5f)) + _e126));
    p = _e128;
    let _e130 = incoming_1;
    if _e130 {
        let _e131 = p;
        let _e132 = gl_to(_e131);
        local = _e132;
    } else {
        let _e133 = p;
        let _e134 = gl_from(_e133);
        local = _e134;
    }
    let _e136 = local;
    c = _e136;
    let _e138 = c;
    let _e140 = c;
    let _e142 = (_e138.xyz * _e140.w);
    let _e143 = c;
    return vec4<f32>(_e142.x, _e142.y, _e142.z, _e143.w);
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var open: f32;
    var shutter: f32;
    var lag: f32;
    var sumR: vec2<f32> = vec2(0f);
    var sumG: vec2<f32> = vec2(0f);
    var sumB: vec2<f32> = vec2(0f);
    var wsum: f32 = 0f;
    var i: i32 = 0i;
    var u_4: f32;
    var t_4: f32;
    var w: f32;
    var incoming_2: bool;
    var r: vec4<f32>;
    var c_1: vec4<f32>;
    var b: vec4<f32>;
    var alpha: f32;
    var color: vec3<f32>;

    uv_3 = uv_2;
    let _e11 = gl_progress;
    let _e12 = x_envelope(_e11);
    open = _e12;
    let _e19 = open;
    shutter = (0.033333335f * _e19);
    let _e27 = open;
    lag = (0.008333334f * _e27);
    loop {
        let _e43 = i;
        if !((_e43 < x_TAPS)) {
            break;
        }
        {
            let _e49 = i;
            u_4 = (((f32(_e49) + 0.5f) / 10f) - 0.5f);
            let _e59 = gl_progress;
            let _e60 = u_4;
            let _e61 = shutter;
            t_4 = (_e59 + (_e60 * _e61));
            let _e67 = u_4;
            w = (1f - (1.4f * abs(_e67)));
            let _e72 = t_4;
            incoming_2 = (_e72 >= 0.5f);
            let _e76 = uv_3;
            let _e77 = t_4;
            let _e78 = lag;
            let _e80 = incoming_2;
            let _e81 = x_shot(_e76, (_e77 + _e78), _e80);
            r = _e81;
            let _e83 = uv_3;
            let _e84 = t_4;
            let _e85 = incoming_2;
            let _e86 = x_shot(_e83, _e84, _e85);
            c_1 = _e86;
            let _e88 = uv_3;
            let _e89 = t_4;
            let _e90 = lag;
            let _e92 = incoming_2;
            let _e93 = x_shot(_e88, (_e89 - _e90), _e92);
            b = _e93;
            let _e95 = sumR;
            let _e96 = w;
            let _e97 = r;
            sumR = (_e95 + (_e96 * _e97.xw));
            let _e101 = sumG;
            let _e102 = w;
            let _e103 = c_1;
            sumG = (_e101 + (_e102 * _e103.yw));
            let _e107 = sumB;
            let _e108 = w;
            let _e109 = b;
            sumB = (_e107 + (_e108 * _e109.zw));
            let _e113 = wsum;
            let _e114 = w;
            wsum = (_e113 + _e114);
        }
        continuing {
            let _e46 = i;
            i = (_e46 + 1i);
        }
    }
    let _e116 = sumR;
    let _e118 = sumG;
    let _e121 = sumB;
    let _e125 = wsum;
    alpha = (((_e116.y + _e118.y) + _e121.y) / (3f * _e125));
    let _e129 = alpha;
    if (_e129 <= 0f) {
        return vec4(0f);
    }
    let _e134 = sumR;
    let _e136 = sumR;
    let _e141 = sumG;
    let _e143 = sumG;
    let _e148 = sumB;
    let _e150 = sumB;
    color = vec3<f32>((_e134.x / max(_e136.y, 0.00001f)), (_e141.x / max(_e143.y, 0.00001f)), (_e148.x / max(_e150.y, 0.00001f)));
    let _e157 = color;
    let _e158 = alpha;
    return vec4<f32>(_e157.x, _e157.y, _e157.z, _e158);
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

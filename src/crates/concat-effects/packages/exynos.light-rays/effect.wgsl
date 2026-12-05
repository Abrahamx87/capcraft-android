// Light Rays: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_center: vec2<f32> = vec2<f32>(0.5f, 0.6f);
const x_drift: f32 = 0.15f;
const x_reach: f32 = 0.6f;
const x_threshold: f32 = 0.65f;
const x_intensity: f32 = 1.5f;
const x_tint: vec3<f32> = vec3<f32>(1f, 0.82f, 0.55f);
const x_TAPS: i32 = 20i;
const x_SHAFTS: f32 = 23f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e15 = v_1;
    v3_ = fract((vec3<f32>(_e15.xyx) * 0.1031f));
    let _e22 = v3_;
    let _e23 = v3_;
    let _e24 = v3_;
    v3_ = (_e22 + vec3(dot(_e23, (_e24.yzx + vec3(33.33f)))));
    let _e32 = v3_;
    let _e34 = v3_;
    let _e37 = v3_;
    return fract(((_e32.x + _e34.y) * _e37.z));
}

fn x_shaftNoise(t: f32, n: f32, seed: f32) -> f32 {
    var t_1: f32;
    var n_1: f32;
    var seed_1: f32;
    var x: f32;
    var i: f32;
    var f: f32;
    var a: f32;
    var b: f32;

    t_1 = t;
    n_1 = n;
    seed_1 = seed;
    let _e19 = t_1;
    let _e20 = n_1;
    x = (_e19 * _e20);
    let _e23 = x;
    i = floor(_e23);
    let _e26 = x;
    let _e27 = i;
    f = (_e26 - _e27);
    let _e30 = i;
    let _e31 = n_1;
    let _e36 = seed_1;
    let _e38 = x_hash12_(vec2<f32>((_e30 - (floor((_e30 / _e31)) * _e31)), _e36));
    a = _e38;
    let _e40 = i;
    let _e42 = (_e40 + 1f);
    let _e43 = n_1;
    let _e48 = seed_1;
    let _e50 = x_hash12_(vec2<f32>((_e42 - (floor((_e42 / _e43)) * _e43)), _e48));
    b = _e50;
    let _e52 = a;
    let _e53 = b;
    let _e54 = f;
    let _e55 = f;
    let _e59 = f;
    return mix(_e52, _e53, ((_e54 * _e55) * (3f - (2f * _e59))));
}

fn x_mirror(v_2: vec2<f32>) -> vec2<f32> {
    var v_3: vec2<f32>;

    v_3 = v_2;
    let _e17 = v_3;
    let _e19 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e17 - (floor((_e17 / _e19)) * _e19)))));
}

fn x_glow(c: vec4<f32>, knee: f32) -> vec3<f32> {
    var c_1: vec4<f32>;
    var knee_1: f32;
    var lum: f32;

    c_1 = c;
    knee_1 = knee;
    let _e17 = c_1;
    lum = dot(_e17.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e25 = c_1;
    let _e27 = c_1;
    let _e30 = knee_1;
    let _e31 = knee_1;
    let _e34 = lum;
    return ((_e25.xyz * _e27.w) * smoothstep(_e30, (_e31 + 0.2f), _e34));
}

fn x_light(st: vec2<f32>, knee_2: f32, m: f32) -> vec3<f32> {
    var st_1: vec2<f32>;
    var knee_3: f32;
    var m_1: f32;

    st_1 = st;
    knee_3 = knee_2;
    m_1 = m;
    let _e19 = m_1;
    if (_e19 <= 0f) {
        let _e22 = st_1;
        let _e23 = gl_from(_e22);
        let _e24 = knee_3;
        let _e25 = x_glow(_e23, _e24);
        return _e25;
    }
    let _e26 = m_1;
    if (_e26 >= 1f) {
        let _e29 = st_1;
        let _e30 = gl_to(_e29);
        let _e31 = knee_3;
        let _e32 = x_glow(_e30, _e31);
        return _e32;
    }
    let _e33 = st_1;
    let _e34 = gl_from(_e33);
    let _e35 = knee_3;
    let _e36 = x_glow(_e34, _e35);
    let _e37 = st_1;
    let _e38 = gl_to(_e37);
    let _e39 = knee_3;
    let _e40 = x_glow(_e38, _e39);
    let _e41 = m_1;
    return mix(_e36, _e40, vec3(_e41));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var local: f32;
    var amount: f32;
    var peak: f32;
    var m_2: f32;
    var fromColor: vec4<f32>;
    var toColor: vec4<f32>;
    var local_1: vec4<f32>;
    var origin: vec2<f32>;
    var len: f32;
    var knee_4: f32;
    var jitter: f32;
    var rays: vec3<f32> = vec3(0f);
    var total: f32 = 0f;
    var i_1: i32 = 0i;
    var s: f32;
    var w: f32;
    var hue: vec3<f32>;
    var d: vec2<f32>;
    var local_2: f32;
    var turn: f32;
    var shafts: f32;
    var c_2: vec4<f32>;
    var base: vec3<f32>;

    uv_1 = uv;
    let _e15 = gl_progress;
    p = _e15;
    let _e17 = p;
    if (_e17 < 0.5f) {
        let _e22 = p;
        local = smoothstep(0f, 0.5f, _e22);
    } else {
        let _e27 = p;
        local = (1f - smoothstep(0.5f, 1f, _e27));
    }
    let _e31 = local;
    amount = _e31;
    let _e33 = amount;
    let _e34 = amount;
    let _e36 = amount;
    peak = ((_e33 * _e34) * _e36);
    let _e41 = p;
    m_2 = smoothstep(0.46f, 0.54f, _e41);
    let _e44 = uv_1;
    let _e45 = gl_from(_e44);
    fromColor = _e45;
    let _e47 = uv_1;
    let _e48 = gl_to(_e47);
    toColor = _e48;
    let _e50 = amount;
    if (_e50 <= 0f) {
        let _e53 = m_2;
        if (_e53 < 0.5f) {
            let _e56 = fromColor;
            local_1 = _e56;
        } else {
            let _e57 = toColor;
            local_1 = _e57;
        }
        let _e59 = local_1;
        return _e59;
    }
    let _e60 = p;
    origin = (x_center + vec2<f32>((x_drift * (_e60 - 0.5f)), 0f));
    let _e68 = amount;
    len = (x_reach * _e68);
    let _e74 = peak;
    knee_4 = mix(x_threshold, 0.48749998f, _e74);
    let _e77 = uv_1;
    let _e78 = gl_ratio;
    let _e85 = x_hash12_(floor(((_e77 * vec2<f32>(_e78, 1f)) * 997f)));
    jitter = _e85;
    loop {
        let _e94 = i_1;
        if !((_e94 < x_TAPS)) {
            break;
        }
        {
            let _e100 = i_1;
            let _e102 = jitter;
            s = ((f32(_e100) + _e102) / 20f);
            let _e110 = s;
            w = exp((-2f * _e110));
            let _e118 = s;
            hue = mix(vec3(1f), x_tint, vec3(smoothstep(0f, 0.6f, _e118)));
            let _e123 = rays;
            let _e124 = w;
            let _e125 = hue;
            let _e127 = uv_1;
            let _e128 = origin;
            let _e129 = s;
            let _e130 = len;
            let _e134 = x_mirror(mix(_e127, _e128, vec2((_e129 * _e130))));
            let _e135 = knee_4;
            let _e136 = m_2;
            let _e137 = x_light(_e134, _e135, _e136);
            rays = (_e123 + ((_e124 * _e125) * _e137));
            let _e140 = total;
            let _e141 = w;
            total = (_e140 + _e141);
        }
        continuing {
            let _e97 = i_1;
            i_1 = (_e97 + 1i);
        }
    }
    let _e143 = uv_1;
    let _e144 = origin;
    let _e146 = gl_ratio;
    d = ((_e143 - _e144) * vec2<f32>(_e146, 1f));
    let _e151 = d;
    if (length(_e151) > 0.000001f) {
        let _e155 = d;
        let _e157 = d;
        local_2 = ((atan2(_e155.y, _e157.x) / 6.2831855f) + 0.5f);
    } else {
        local_2 = 0f;
    }
    let _e168 = local_2;
    turn = _e168;
    let _e171 = turn;
    let _e173 = p;
    let _e178 = x_shaftNoise(fract((_e171 + (0.03f * _e173))), x_SHAFTS, 1f);
    let _e181 = turn;
    let _e183 = p;
    let _e193 = x_shaftNoise(fract((_e181 - (0.05f * _e183))), 47f, 7f);
    shafts = ((0.6f * _e178) + (0.4f * _e193));
    let _e197 = rays;
    let _e203 = shafts;
    let _e208 = d;
    rays = (_e197 * mix(1f, mix(0.2f, 1.6f, smoothstep(0.15f, 0.85f, _e203)), smoothstep(0f, 0.3f, length(_e208))));
    let _e213 = rays;
    let _e214 = amount;
    let _e218 = peak;
    let _e222 = total;
    rays = (_e213 * (((x_intensity * _e214) * (1f + (3f * _e218))) / _e222));
    let _e227 = rays;
    rays = (0.9f * (vec3(1f) - exp(-(_e227))));
    let _e233 = fromColor;
    let _e235 = fromColor;
    let _e237 = (_e233.xyz * _e235.w);
    let _e238 = fromColor;
    let _e244 = toColor;
    let _e246 = toColor;
    let _e248 = (_e244.xyz * _e246.w);
    let _e249 = toColor;
    let _e255 = m_2;
    c_2 = mix(vec4<f32>(_e237.x, _e237.y, _e237.z, _e238.w), vec4<f32>(_e248.x, _e248.y, _e248.z, _e249.w), vec4(_e255));
    let _e259 = c_2;
    if (_e259.w <= 0f) {
        return vec4(0f);
    }
    let _e265 = c_2;
    let _e267 = c_2;
    let _e273 = peak;
    base = min(((_e265.xyz / vec3(_e267.w)) * (1f + (0.2f * _e273))), vec3(1f));
    let _e281 = base;
    let _e282 = rays;
    let _e284 = base;
    let _e285 = rays;
    let _e287 = ((_e281 + _e282) - (_e284 * _e285));
    let _e288 = c_2;
    return vec4<f32>(_e287.x, _e287.y, _e287.z, _e288.w);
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

// Light Streaks: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_reach: f32 = 0.6f;
const x_threshold: f32 = 0.7f;
const x_intensity: f32 = 1.5f;
const x_tint: vec3<f32> = vec3<f32>(0.45f, 0.7f, 1f);
const x_blur: f32 = 0.1f;
const x_vertical: bool = false;
const x_BLUR_TAPS: i32 = 6i;
const x_STREAK_TAPS: i32 = 11i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e14 = v_1;
    v3_ = fract((vec3<f32>(_e14.xyx) * 0.1031f));
    let _e21 = v3_;
    let _e22 = v3_;
    let _e23 = v3_;
    v3_ = (_e21 + vec3(dot(_e22, (_e23.yzx + vec3(33.33f)))));
    let _e31 = v3_;
    let _e33 = v3_;
    let _e36 = v3_;
    return fract(((_e31.x + _e33.y) * _e36.z));
}

fn x_mirror(v_2: vec2<f32>) -> vec2<f32> {
    var v_3: vec2<f32>;

    v_3 = v_2;
    let _e16 = v_3;
    let _e18 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e16 - (floor((_e16 / _e18)) * _e18)))));
}

fn x_frame(st: vec2<f32>, m: f32) -> vec4<f32> {
    var st_1: vec2<f32>;
    var m_1: f32;

    st_1 = st;
    m_1 = m;
    let _e16 = m_1;
    if (_e16 <= 0f) {
        let _e19 = st_1;
        let _e20 = gl_from(_e19);
        return _e20;
    }
    let _e21 = m_1;
    if (_e21 >= 1f) {
        let _e24 = st_1;
        let _e25 = gl_to(_e24);
        return _e25;
    }
    let _e26 = st_1;
    let _e27 = gl_from(_e26);
    let _e28 = st_1;
    let _e29 = gl_to(_e28);
    let _e30 = m_1;
    return mix(_e27, _e29, vec4(_e30));
}

fn x_glow(c: vec4<f32>, knee: f32) -> vec3<f32> {
    var c_1: vec4<f32>;
    var knee_1: f32;
    var lum: f32;

    c_1 = c;
    knee_1 = knee;
    let _e16 = c_1;
    lum = dot(_e16.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e24 = c_1;
    let _e26 = c_1;
    let _e29 = knee_1;
    let _e30 = knee_1;
    let _e33 = lum;
    return ((_e24.xyz * _e26.w) * smoothstep(_e29, (_e30 + 0.2f), _e33));
}

fn x_light(st_2: vec2<f32>, m_2: f32, incoming: bool) -> vec4<f32> {
    var st_3: vec2<f32>;
    var m_3: f32;
    var incoming_1: bool;
    var local: vec4<f32>;

    st_3 = st_2;
    m_3 = m_2;
    incoming_1 = incoming;
    let _e18 = m_3;
    if (_e18 <= 0f) {
        let _e21 = st_3;
        let _e22 = gl_from(_e21);
        return _e22;
    }
    let _e23 = m_3;
    if (_e23 >= 1f) {
        let _e26 = st_3;
        let _e27 = gl_to(_e26);
        return _e27;
    }
    let _e28 = incoming_1;
    if _e28 {
        let _e29 = st_3;
        let _e30 = gl_to(_e29);
        local = _e30;
    } else {
        let _e31 = st_3;
        let _e32 = gl_from(_e31);
        local = _e32;
    }
    let _e34 = local;
    return _e34;
}

fn x_lightWeight(m_4: f32, incoming_2: bool) -> f32 {
    var m_5: f32;
    var incoming_3: bool;
    var local_1: f32;

    m_5 = m_4;
    incoming_3 = incoming_2;
    let _e16 = m_5;
    let _e19 = m_5;
    if ((_e16 <= 0f) || (_e19 >= 1f)) {
        return 1f;
    }
    let _e24 = incoming_3;
    if _e24 {
        let _e26 = m_5;
        local_1 = (2f * _e26);
    } else {
        let _e30 = m_5;
        local_1 = (2f * (1f - _e30));
    }
    let _e34 = local_1;
    return _e34;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var local_2: f32;
    var amount: f32;
    var peak: f32;
    var m_6: f32;
    var local_3: vec2<f32>;
    var axis: vec2<f32>;
    var jitter: f32;
    var smear: f32;
    var base: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var total: f32 = 0f;
    var i: i32 = 0i;
    var t: f32;
    var w: f32;
    var incoming_4: bool;
    var c_2: vec4<f32>;
    var falloff: f32;
    var knee_2: f32;
    var streak: vec3<f32>;
    var weights: f32 = 1f;
    var k: i32 = 1i;
    var d: f32;
    var span: f32;
    var hue: vec3<f32>;
    var w_1: f32;
    var incoming_5: bool;
    var ahead: vec4<f32>;
    var behind: vec4<f32>;
    var color: vec3<f32>;
    var a: f32;

    uv_1 = uv;
    let _e14 = gl_progress;
    p = _e14;
    let _e16 = p;
    if (_e16 < 0.5f) {
        let _e21 = p;
        local_2 = smoothstep(0f, 0.5f, _e21);
    } else {
        let _e25 = p;
        local_2 = pow((2f - (2f * _e25)), 3f);
    }
    let _e31 = local_2;
    amount = _e31;
    let _e33 = amount;
    let _e34 = amount;
    let _e36 = amount;
    peak = ((_e33 * _e34) * _e36);
    let _e41 = p;
    m_6 = smoothstep(0.44f, 0.56f, _e41);
    if x_vertical {
        local_3 = vec2<f32>(0f, 1f);
    } else {
        local_3 = vec2<f32>(1f, 0f);
    }
    let _e51 = local_3;
    axis = _e51;
    let _e53 = uv_1;
    let _e54 = gl_ratio;
    let _e61 = x_hash12_(floor(((_e53 * vec2<f32>(_e54, 1f)) * 997f)));
    jitter = (_e61 - 0.5f);
    let _e65 = amount;
    smear = (x_blur * _e65);
    loop {
        let _e77 = i;
        if !((_e77 < x_BLUR_TAPS)) {
            break;
        }
        {
            let _e83 = i;
            let _e87 = jitter;
            t = ((((f32(_e83) + 0.5f) + _e87) / 6f) - 0.5f);
            let _e96 = t;
            w = (1f - abs(_e96));
            let _e100 = total;
            let _e101 = w;
            total = (_e100 + _e101);
            let _e103 = i;
            let _e104 = f32(_e103);
            incoming_4 = ((_e104 - (floor((_e104 / 2f)) * 2f)) > 0.5f);
            let _e113 = w;
            let _e114 = m_6;
            let _e115 = incoming_4;
            let _e116 = x_lightWeight(_e114, _e115);
            w = (_e113 * _e116);
            let _e118 = uv_1;
            let _e119 = axis;
            let _e120 = t;
            let _e122 = smear;
            let _e125 = x_mirror((_e118 + ((_e119 * _e120) * _e122)));
            let _e126 = m_6;
            let _e127 = incoming_4;
            let _e128 = x_light(_e125, _e126, _e127);
            c_2 = _e128;
            let _e130 = base;
            let _e131 = w;
            let _e132 = c_2;
            let _e135 = c_2;
            base = (_e130 + ((_e131 * _e132.xyz) * _e135.w));
            let _e139 = alpha;
            let _e140 = w;
            let _e141 = c_2;
            alpha = (_e139 + (_e140 * _e141.w));
        }
        continuing {
            let _e80 = i;
            i = (_e80 + 1i);
        }
    }
    let _e145 = base;
    let _e146 = total;
    base = (_e145 / vec3(_e146));
    let _e149 = alpha;
    let _e150 = total;
    alpha = (_e149 / _e150);
    let _e155 = amount;
    falloff = (0.15f * _e155);
    let _e161 = peak;
    knee_2 = mix(x_threshold, 0.56f, _e161);
    let _e164 = uv_1;
    let _e165 = m_6;
    let _e166 = x_frame(_e164, _e165);
    let _e167 = knee_2;
    let _e168 = x_glow(_e166, _e167);
    streak = _e168;
    loop {
        let _e174 = k;
        if !((_e174 <= x_STREAK_TAPS)) {
            break;
        }
        {
            let _e181 = k;
            let _e184 = jitter;
            d = (exp((0.14f * (f32(_e181) + (0.8f * _e184)))) - 1f);
            let _e193 = d;
            span = (0.14f * (_e193 + 1f));
            let _e202 = d;
            hue = mix(vec3(1f), x_tint, vec3(smoothstep(0f, 0.8f, _e202)));
            let _e207 = hue;
            let _e208 = d;
            hue = (_e207 * exp((-(_e208) * vec3<f32>(0.6f, 0.2f, -0.15f))));
            let _e218 = d;
            let _e221 = span;
            w_1 = ((exp(-(_e218)) * _e221) * 4f);
            let _e226 = k;
            let _e227 = f32(_e226);
            incoming_5 = ((_e227 - (floor((_e227 / 2f)) * 2f)) > 0.5f);
            let _e236 = uv_1;
            let _e237 = axis;
            let _e238 = d;
            let _e240 = falloff;
            let _e243 = x_mirror((_e236 + ((_e237 * _e238) * _e240)));
            let _e244 = m_6;
            let _e245 = incoming_5;
            let _e246 = x_light(_e243, _e244, _e245);
            ahead = _e246;
            let _e248 = uv_1;
            let _e249 = axis;
            let _e250 = d;
            let _e252 = falloff;
            let _e255 = x_mirror((_e248 - ((_e249 * _e250) * _e252)));
            let _e256 = m_6;
            let _e257 = incoming_5;
            let _e259 = x_light(_e255, _e256, !(_e257));
            behind = _e259;
            let _e261 = streak;
            let _e262 = w_1;
            let _e263 = hue;
            let _e265 = ahead;
            let _e266 = knee_2;
            let _e267 = x_glow(_e265, _e266);
            let _e268 = m_6;
            let _e269 = incoming_5;
            let _e270 = x_lightWeight(_e268, _e269);
            let _e272 = behind;
            let _e273 = knee_2;
            let _e274 = x_glow(_e272, _e273);
            let _e275 = m_6;
            let _e276 = incoming_5;
            let _e278 = x_lightWeight(_e275, !(_e276));
            streak = (_e261 + ((_e262 * _e263) * ((_e267 * _e270) + (_e274 * _e278))));
            let _e283 = weights;
            let _e285 = w_1;
            weights = (_e283 + (2f * _e285));
        }
        continuing {
            let _e177 = k;
            k = (_e177 + 1i);
        }
    }
    let _e288 = streak;
    let _e289 = amount;
    let _e293 = peak;
    let _e299 = weights;
    streak = (_e288 * ((((x_intensity * _e289) * (0.6f + (2.4f * _e293))) * 2f) / _e299));
    let _e304 = streak;
    streak = (0.85f * (vec3(1f) - exp(-(_e304))));
    let _e310 = base;
    let _e313 = peak;
    let _e317 = alpha;
    base = min((_e310 * (1f + (0.2f * _e313))), vec3(_e317));
    let _e320 = base;
    let _e321 = streak;
    let _e323 = base;
    let _e324 = streak;
    color = ((_e320 + _e321) - (_e323 * _e324));
    let _e328 = alpha;
    let _e329 = streak;
    let _e331 = streak;
    let _e333 = streak;
    let _e338 = alpha;
    a = (_e328 + (max(_e329.x, max(_e331.y, _e333.z)) * (1f - _e338)));
    let _e343 = color;
    let _e344 = a;
    let _e353 = clamp((_e343 / vec3(max(_e344, 0.00001f))), vec3(0f), vec3(1f));
    let _e354 = a;
    return vec4<f32>(_e353.x, _e353.y, _e353.z, _e354);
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

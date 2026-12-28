// Centrifuge: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_separation: f32 = 0.85f;
const x_spin: f32 = 0.3f;
const x_twist: f32 = 1.5f;
const x_TAPS: i32 = 16i;
const x_SOFT: f32 = 0.1f;
const x_TAU: f32 = 6.2831855f;
const x_BLUR: i32 = 6i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e15 = v_1;
    let _e17 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e15 - (floor((_e15 / _e17)) * _e17)))));
}

fn x_toUv(r: f32, a: f32) -> vec2<f32> {
    var r_1: f32;
    var a_1: f32;

    r_1 = r;
    a_1 = a;
    let _e15 = a_1;
    let _e17 = a_1;
    let _e20 = r_1;
    let _e22 = gl_ratio;
    let _e29 = x_mirror((((vec2<f32>(cos(_e15), sin(_e17)) * _e20) / vec2<f32>(_e22, 1f)) + vec2(0.5f)));
    return _e29;
}

fn x_luma(c: vec3<f32>) -> f32 {
    var c_1: vec3<f32>;

    c_1 = c;
    let _e13 = c_1;
    return dot(_e13, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn x_letGo(l: f32, range: vec2<f32>, r0_: f32, rmax: f32) -> f32 {
    var l_1: f32;
    var range_1: vec2<f32>;
    var r0_1: f32;
    var rmax_1: f32;
    var tone: f32;
    var o: f32;

    l_1 = l;
    range_1 = range;
    r0_1 = r0_;
    rmax_1 = rmax;
    let _e19 = l_1;
    let _e20 = range_1;
    let _e23 = range_1;
    let _e25 = range_1;
    tone = clamp(((_e19 - _e20.x) / max((_e23.y - _e25.x), 0.05f)), 0f, 1f);
    let _e36 = tone;
    let _e42 = r0_1;
    let _e43 = rmax_1;
    o = ((mix(0.5f, _e36, x_separation) * 0.8f) + (0.2f * (1f - min((_e42 / _e43), 1f))));
    let _e52 = o;
    return (x_SOFT + (0.84f * _e52));
}

fn x_flight(t: f32, rmax_2: f32, p: f32) -> f32 {
    var t_1: f32;
    var rmax_3: f32;
    var p_1: f32;
    var s: f32;

    t_1 = t;
    rmax_3 = rmax_2;
    p_1 = p;
    let _e17 = p_1;
    let _e18 = t_1;
    s = max((_e17 - _e18), 0f);
    let _e24 = rmax_3;
    let _e26 = s;
    let _e28 = s;
    return (((24f * _e24) * _e26) * _e28);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var q: vec2<f32>;
    var r_2: f32;
    var a_2: f32;
    var rmax_4: f32;
    var s0_: f32;
    var s1_: f32;
    var s2_: f32;
    var s3_: f32;
    var s4_: f32;
    var range_2: vec2<f32>;
    var at: vec2<f32>;
    var smear: f32;
    var here: vec4<f32> = vec4(0f);
    var k: i32 = 0i;
    var o_1: vec2<f32>;
    var l_2: f32;
    var t_2: f32;
    var stay: f32;
    var reach: f32;
    var streak: vec4<f32> = vec4(0f);
    var wsum: f32 = 0f;
    var gap: f32;
    var i: i32 = 0i;
    var d: f32;
    var r0_2: f32;
    var c_2: vec4<f32>;
    var f: f32;
    var tail: f32;
    var w: f32;
    var local: vec4<f32>;
    var flung: vec4<f32>;
    var under: vec4<f32>;

    uv_1 = uv;
    let _e13 = gl_progress;
    p_2 = _e13;
    let _e15 = uv_1;
    let _e19 = gl_ratio;
    q = ((_e15 - vec2(0.5f)) * vec2<f32>(_e19, 1f));
    let _e24 = q;
    r_2 = length(_e24);
    let _e27 = q;
    let _e29 = q;
    let _e35 = p_2;
    let _e37 = p_2;
    a_2 = (atan2(_e27.y, _e29.x) - ((1.8849558f * _e35) * _e37));
    let _e42 = gl_ratio;
    rmax_4 = (0.5f * length(vec2<f32>(_e42, 1f)));
    let _e50 = gl_from(vec2(0.5f));
    let _e52 = x_luma(_e50.xyz);
    s0_ = _e52;
    let _e57 = gl_from(vec2<f32>(0.25f, 0.25f));
    let _e59 = x_luma(_e57.xyz);
    s1_ = _e59;
    let _e64 = gl_from(vec2<f32>(0.75f, 0.25f));
    let _e66 = x_luma(_e64.xyz);
    s2_ = _e66;
    let _e71 = gl_from(vec2<f32>(0.25f, 0.75f));
    let _e73 = x_luma(_e71.xyz);
    s3_ = _e73;
    let _e78 = gl_from(vec2<f32>(0.75f, 0.75f));
    let _e80 = x_luma(_e78.xyz);
    s4_ = _e80;
    let _e82 = s0_;
    let _e83 = s1_;
    let _e85 = s2_;
    let _e86 = s3_;
    let _e89 = s4_;
    let _e91 = s0_;
    let _e92 = s1_;
    let _e94 = s2_;
    let _e95 = s3_;
    let _e98 = s4_;
    range_2 = vec2<f32>(min(min(min(_e82, _e83), min(_e85, _e86)), _e89), max(max(max(_e91, _e92), max(_e94, _e95)), _e98));
    let _e102 = r_2;
    let _e103 = a_2;
    let _e104 = x_toUv(_e102, _e103);
    at = _e104;
    let _e111 = p_2;
    smear = (0.15079646f * _e111);
    loop {
        let _e119 = k;
        if !((_e119 < x_BLUR)) {
            break;
        }
        {
            let _e125 = here;
            let _e126 = r_2;
            let _e127 = a_2;
            let _e128 = k;
            let _e137 = smear;
            let _e140 = x_toUv(_e126, (_e127 + (((f32(_e128) / 5f) - 0.5f) * _e137)));
            let _e141 = gl_from(_e140);
            here = (_e125 + _e141);
        }
        continuing {
            let _e122 = k;
            k = (_e122 + 1i);
        }
    }
    let _e143 = here;
    here = (_e143 / vec4(6f));
    let _e150 = gl_ratio;
    o_1 = (vec2(0.05f) / vec2<f32>(_e150, 1f));
    let _e156 = here;
    let _e158 = x_luma(_e156.xyz);
    let _e161 = at;
    let _e162 = o_1;
    let _e164 = x_mirror((_e161 + _e162));
    let _e165 = gl_from(_e164);
    let _e167 = at;
    let _e168 = o_1;
    let _e170 = x_mirror((_e167 - _e168));
    let _e171 = gl_from(_e170);
    let _e174 = at;
    let _e175 = o_1;
    let _e177 = o_1;
    let _e182 = x_mirror((_e174 + vec2<f32>(_e175.x, -(_e177.y))));
    let _e183 = gl_from(_e182);
    let _e186 = at;
    let _e187 = o_1;
    let _e189 = o_1;
    let _e194 = x_mirror((_e186 - vec2<f32>(_e187.x, -(_e189.y))));
    let _e195 = gl_from(_e194);
    let _e198 = x_luma((((_e165.xyz + _e171.xyz) + _e183.xyz) + _e195.xyz));
    l_2 = ((0.2f * _e158) + (0.2f * _e198));
    let _e202 = l_2;
    let _e203 = range_2;
    let _e204 = r_2;
    let _e205 = rmax_4;
    let _e206 = x_letGo(_e202, _e203, _e204, _e205);
    t_2 = _e206;
    let _e209 = t_2;
    let _e211 = t_2;
    let _e213 = p_2;
    stay = (1f - smoothstep((_e209 - x_SOFT), (_e211 + x_SOFT), _e213));
    let _e218 = rmax_4;
    let _e219 = p_2;
    let _e220 = x_flight(0f, _e218, _e219);
    let _e222 = rmax_4;
    reach = min(_e220, (0.32f * _e222));
    let _e231 = reach;
    gap = max((_e231 / 16f), 0.001f);
    loop {
        let _e240 = i;
        if !((_e240 < x_TAPS)) {
            break;
        }
        {
            let _e246 = i;
            let _e253 = reach;
            d = (((f32(_e246) + 1f) / 16f) * _e253);
            let _e256 = r_2;
            let _e257 = d;
            r0_2 = (_e256 - _e257);
            let _e260 = r0_2;
            if (_e260 < 0f) {
                break;
            }
            let _e263 = r0_2;
            let _e264 = a_2;
            let _e265 = d;
            let _e267 = r0_2;
            let _e272 = i;
            let _e273 = f32(_e272);
            let _e281 = smear;
            let _e284 = x_toUv(_e263, ((_e264 + ((x_twist * _e265) / (_e267 + 0.3f))) + (((_e273 - (floor((_e273 / 2f)) * 2f)) - 0.5f) * _e281)));
            let _e285 = gl_from(_e284);
            c_2 = _e285;
            let _e287 = c_2;
            let _e289 = x_luma(_e287.xyz);
            let _e290 = range_2;
            let _e291 = r0_2;
            let _e292 = rmax_4;
            let _e293 = x_letGo(_e289, _e290, _e291, _e292);
            let _e295 = rmax_4;
            let _e296 = p_2;
            let _e297 = x_flight((_e293 - x_SOFT), _e295, _e296);
            f = _e297;
            let _e300 = f;
            let _e303 = gap;
            tail = ((0.7f * _e300) + (2f * _e303));
            let _e307 = f;
            let _e308 = tail;
            let _e310 = f;
            let _e312 = tail;
            let _e315 = d;
            let _e318 = f;
            let _e319 = gap;
            let _e321 = f;
            let _e322 = gap;
            let _e324 = d;
            w = (smoothstep((_e307 - _e308), (_e310 - (0.4f * _e312)), _e315) * (1f - smoothstep((_e318 - _e319), (_e321 + _e322), _e324)));
            let _e329 = w;
            let _e331 = gap;
            let _e332 = f;
            let _e336 = gap;
            let _e338 = r0_2;
            let _e343 = rmax_4;
            let _e346 = rmax_4;
            let _e348 = f;
            w = (_e329 * ((smoothstep(0f, _e331, _e332) * smoothstep(0f, (2f * _e336), _e338)) * (1f - smoothstep((0.03f * _e343), (0.3f * _e346), _e348))));
            let _e353 = streak;
            let _e354 = c_2;
            let _e355 = w;
            streak = (_e353 + (_e354 * _e355));
            let _e358 = wsum;
            let _e359 = w;
            wsum = (_e358 + _e359);
        }
        continuing {
            let _e243 = i;
            i = (_e243 + 1i);
        }
    }
    let _e361 = wsum;
    if (_e361 > 0f) {
        let _e364 = streak;
        let _e365 = wsum;
        local = (_e364 / vec4(_e365));
    } else {
        local = vec4(0f);
    }
    let _e371 = local;
    flung = _e371;
    let _e373 = uv_1;
    let _e374 = gl_to(_e373);
    let _e375 = flung;
    let _e376 = wsum;
    under = mix(_e374, _e375, vec4(min(_e376, 1f)));
    let _e382 = under;
    let _e383 = here;
    let _e384 = stay;
    return mix(_e382, _e383, vec4(_e384));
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

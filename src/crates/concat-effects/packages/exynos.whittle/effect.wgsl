// Whittle: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_cuts: i32 = 5i;
const x_score: vec4<f32> = vec4<f32>(1f, 0.97f, 0.9f, 0.85f);
const x_shadow: vec4<f32> = vec4<f32>(0f, 0f, 0f, 0.45f);
const x_AA: f32 = 0.0018f;
const x_SCORE_TIME: f32 = 0.075f;
const x_LIFT: f32 = 0.025f;
const x_GAP: f32 = 0.012f;
const x_SHADOW_OFFSET: vec2<f32> = vec2<f32>(0.014f, -0.022f);
const x_SHADOW_BLUR: f32 = 0.03f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_normalOf(k: f32) -> vec2<f32> {
    var k_1: f32;
    var a: f32;

    k_1 = k;
    let _e15 = k_1;
    a = ((_e15 * 2.39996f) + 0.7f);
    let _e21 = a;
    let _e23 = a;
    return vec2<f32>(cos(_e21), sin(_e23));
}

fn x_offsetOf(k_2: f32, n: f32, r: f32) -> f32 {
    var k_3: f32;
    var n_1: f32;
    var r_1: f32;

    k_3 = k_2;
    n_1 = n;
    r_1 = r;
    let _e20 = r_1;
    let _e25 = k_3;
    let _e26 = n_1;
    let _e34 = k_3;
    return (((0.42f * _e20) * (0.35f + (0.65f * (1f - (_e25 / _e26))))) * (0.8f + (0.2f * fract((_e34 * 0.618f)))));
}

fn x_boxDistance(q: vec2<f32>) -> f32 {
    var q_1: vec2<f32>;
    var d: vec2<f32>;

    q_1 = q;
    let _e15 = q_1;
    let _e18 = gl_ratio;
    d = (abs(_e15) - (0.5f * vec2<f32>(_e18, 1f)));
    let _e24 = d;
    let _e29 = d;
    let _e31 = d;
    return (length(max(_e24, vec2(0f))) + min(max(_e29.x, _e31.y), 0f));
}

fn x_pieceDistance(q_2: vec2<f32>, k_4: i32, nc: i32, n_2: f32, r_2: f32) -> f32 {
    var q_3: vec2<f32>;
    var k_5: i32;
    var nc_1: i32;
    var n_3: f32;
    var r_3: f32;
    var sd: f32;
    var m: i32 = 0i;
    var fm: f32;

    q_3 = q_2;
    k_5 = k_4;
    nc_1 = nc;
    n_3 = n_2;
    r_3 = r_2;
    let _e23 = q_3;
    let _e24 = x_boxDistance(_e23);
    sd = _e24;
    loop {
        let _e28 = m;
        if !((_e28 < 6i)) {
            break;
        }
        {
            let _e35 = m;
            let _e36 = k_5;
            if (_e35 >= _e36) {
                break;
            }
            let _e38 = m;
            fm = f32(_e38);
            let _e41 = sd;
            let _e42 = q_3;
            let _e43 = fm;
            let _e44 = x_normalOf(_e43);
            let _e46 = fm;
            let _e47 = n_3;
            let _e48 = r_3;
            let _e49 = x_offsetOf(_e46, _e47, _e48);
            sd = max(_e41, (dot(_e42, _e44) - _e49));
        }
        continuing {
            let _e32 = m;
            m = (_e32 + 1i);
        }
    }
    let _e52 = k_5;
    let _e53 = nc_1;
    if (_e52 < _e53) {
        let _e55 = sd;
        let _e56 = k_5;
        let _e58 = n_3;
        let _e59 = r_3;
        let _e60 = x_offsetOf(f32(_e56), _e58, _e59);
        let _e61 = q_3;
        let _e62 = k_5;
        let _e64 = x_normalOf(f32(_e62));
        sd = max(_e55, (_e60 - dot(_e61, _e64)));
    }
    let _e68 = sd;
    return _e68;
}

fn x_slideDir(k_6: f32, nk: vec2<f32>) -> vec2<f32> {
    var k_7: f32;
    var nk_1: vec2<f32>;
    var local: f32;

    k_7 = k_6;
    nk_1 = nk;
    let _e17 = nk_1;
    let _e20 = nk_1;
    let _e23 = k_7;
    if ((_e23 - (floor((_e23 / 2f)) * 2f)) < 0.5f) {
        local = 1f;
    } else {
        local = -1f;
    }
    let _e35 = local;
    return (vec2<f32>(-(_e17.y), _e20.x) * _e35);
}

fn x_startOf(k_8: f32, n_4: f32) -> f32 {
    var k_9: f32;
    var n_5: f32;

    k_9 = k_8;
    n_5 = n_4;
    let _e18 = k_9;
    let _e21 = n_5;
    return (0.08f + ((_e18 * 0.92f) / (_e21 + 2.2f)));
}

fn x_slideOf(k_10: f32, n_6: f32) -> f32 {
    var k_11: f32;
    var n_7: f32;

    k_11 = k_10;
    n_7 = n_6;
    let _e17 = gl_progress;
    let _e18 = k_11;
    let _e19 = n_7;
    let _e20 = x_startOf(_e18, _e19);
    let _e22 = n_7;
    return clamp((((_e17 - _e20) * (_e22 + 2.2f)) / 2.0240002f), 0f, 1f);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var P: vec2<f32>;
    var nc_2: i32 = 5i;
    var n_8: f32;
    var r_4: f32;
    var travel: f32;
    var c: vec4<f32>;
    var k_12: i32 = 6i;
    var fk: f32;
    var last: bool;
    var local_1: f32;
    var nk_2: vec2<f32>;
    var dk: vec2<f32>;
    var g: f32;
    var lift: f32;
    var local_2: vec2<f32>;
    var shift: vec2<f32>;
    var scale: f32;
    var Q: vec2<f32>;
    var S: vec2<f32>;
    var blur: f32;
    var sh: f32;
    var cover: f32;
    var col: vec4<f32>;
    var m_1: i32;
    var fm_1: f32;
    var nm: vec2<f32>;
    var dm: vec2<f32>;
    var run: f32;
    var head: f32;
    var behind: f32;
    var drawn: f32;
    var e: f32;
    var line: f32;
    var tip: f32;

    uv_1 = uv;
    let _e15 = uv_1;
    let _e19 = gl_ratio;
    P = ((_e15 - vec2(0.5f)) * vec2<f32>(_e19, 1f));
    let _e31 = nc_2;
    n_8 = f32(_e31);
    let _e34 = gl_ratio;
    let _e38 = gl_ratio;
    r_4 = (min(_e34, 1f) + (0.25f * abs((_e38 - 1f))));
    let _e45 = gl_ratio;
    travel = (length(vec2<f32>(_e45, 1f)) + 0.1f);
    let _e52 = uv_1;
    let _e53 = gl_to(_e52);
    c = _e53;
    loop {
        let _e57 = k_12;
        if !((_e57 >= 0i)) {
            break;
        }
        {
            let _e64 = k_12;
            let _e65 = nc_2;
            if (_e64 > _e65) {
                continue;
            }
            let _e67 = k_12;
            fk = f32(_e67);
            let _e70 = k_12;
            let _e71 = nc_2;
            last = (_e70 == _e71);
            let _e74 = last;
            if _e74 {
                let _e75 = fk;
                local_1 = (_e75 - 1f);
            } else {
                let _e78 = fk;
                local_1 = _e78;
            }
            let _e80 = local_1;
            let _e81 = x_normalOf(_e80);
            nk_2 = _e81;
            let _e83 = fk;
            let _e84 = nk_2;
            let _e85 = x_slideDir(_e83, _e84);
            dk = _e85;
            let _e87 = fk;
            let _e88 = n_8;
            let _e89 = x_slideOf(_e87, _e88);
            g = _e89;
            let _e91 = g;
            if (_e91 >= 1f) {
                continue;
            }
            let _e96 = g;
            lift = smoothstep(0f, 0.35f, _e96);
            let _e99 = dk;
            let _e100 = travel;
            let _e102 = g;
            let _e104 = g;
            let _e106 = g;
            let _e108 = last;
            if _e108 {
                local_2 = vec2(0f);
            } else {
                let _e111 = nk_2;
                let _e113 = lift;
                local_2 = ((_e111 * x_GAP) * _e113);
            }
            let _e116 = local_2;
            shift = (((((_e99 * _e100) * _e102) * _e104) * _e106) + _e116);
            let _e120 = lift;
            let _e123 = g;
            scale = (1f + ((x_LIFT * _e120) * (1f - _e123)));
            let _e128 = P;
            let _e129 = shift;
            let _e131 = scale;
            Q = ((_e128 - _e129) / vec2(_e131));
            let _e135 = P;
            let _e136 = shift;
            let _e138 = lift;
            let _e141 = scale;
            S = (((_e135 - _e136) - (x_SHADOW_OFFSET * _e138)) / vec2(_e141));
            let _e145 = lift;
            if (_e145 > 0f) {
                {
                    let _e149 = lift;
                    blur = (x_SHADOW_BLUR * (0.3f + _e149));
                    let _e153 = lift;
                    let _e155 = blur;
                    let _e157 = blur;
                    let _e158 = S;
                    let _e159 = k_12;
                    let _e160 = nc_2;
                    let _e161 = n_8;
                    let _e162 = r_4;
                    let _e163 = x_pieceDistance(_e158, _e159, _e160, _e161, _e162);
                    sh = (_e153 * (1f - smoothstep(-(_e155), _e157, _e163)));
                    let _e168 = c;
                    let _e170 = c;
                    let _e183 = sh;
                    let _e186 = mix(_e170.xyz, vec3<f32>(0f, 0f, 0f), vec3((0.45f * _e183)));
                    c.x = _e186.x;
                    c.y = _e186.y;
                    c.z = _e186.z;
                }
            }
            let _e194 = Q;
            let _e195 = k_12;
            let _e196 = nc_2;
            let _e197 = n_8;
            let _e198 = r_4;
            let _e199 = x_pieceDistance(_e194, _e195, _e196, _e197, _e198);
            cover = clamp((0.5f - ((_e199 - x_AA) / x_AA)), 0f, 1f);
            let _e207 = cover;
            if (_e207 <= 0f) {
                continue;
            }
            let _e210 = Q;
            let _e211 = gl_ratio;
            let _e223 = gl_from(clamp(((_e210 / vec2<f32>(_e211, 1f)) + vec2(0.5f)), vec2(0f), vec2(1f)));
            col = _e223;
            m_1 = 0i;
            loop {
                let _e227 = m_1;
                if !((_e227 < 6i)) {
                    break;
                }
                {
                    let _e234 = m_1;
                    let _e235 = k_12;
                    let _e237 = m_1;
                    let _e238 = nc_2;
                    if ((_e234 > _e235) || (_e237 >= _e238)) {
                        break;
                    }
                    let _e241 = m_1;
                    fm_1 = f32(_e241);
                    let _e244 = fm_1;
                    let _e245 = x_normalOf(_e244);
                    nm = _e245;
                    let _e247 = fm_1;
                    let _e248 = nm;
                    let _e249 = x_slideDir(_e247, _e248);
                    dm = _e249;
                    let _e251 = gl_progress;
                    let _e252 = fm_1;
                    let _e253 = n_8;
                    let _e254 = x_startOf(_e252, _e253);
                    run = clamp((((_e251 - _e254) + x_SCORE_TIME) / x_SCORE_TIME), 0f, 1f);
                    let _e265 = run;
                    let _e268 = dm;
                    let _e270 = gl_ratio;
                    head = (mix(-1f, 1f, _e265) * ((0.5f * dot(abs(_e268), vec2<f32>(_e270, 1f))) + 0.02f));
                    let _e279 = head;
                    let _e280 = Q;
                    let _e281 = dm;
                    behind = (_e279 - dot(_e280, _e281));
                    let _e286 = behind;
                    let _e295 = fm_1;
                    let _e296 = n_8;
                    let _e297 = x_slideOf(_e295, _e296);
                    drawn = (clamp((0.5f + (_e286 / x_AA)), 0f, 1f) * (1f - smoothstep(0f, 0.25f, _e297)));
                    let _e302 = Q;
                    let _e303 = nm;
                    let _e305 = fm_1;
                    let _e306 = n_8;
                    let _e307 = r_4;
                    let _e308 = x_offsetOf(_e305, _e306, _e307);
                    e = abs((dot(_e302, _e303) - _e308));
                    let _e312 = e;
                    let _e318 = e;
                    line = (exp((-(_e312) / 0.0016f)) + (0.3f * exp((-(_e318) / 0.008f))));
                    let _e326 = behind;
                    let _e327 = e;
                    let _e334 = run;
                    let _e341 = run;
                    tip = ((exp((-(length(vec2<f32>(_e326, _e327))) / 0.012f)) * min((_e334 * 20f), 1f)) * (1f - _e341));
                    let _e345 = col;
                    let _e347 = col;
                    let _e360 = drawn;
                    let _e362 = line;
                    let _e365 = behind;
                    let _e375 = tip;
                    let _e382 = mix(_e347.xyz, vec3<f32>(1f, 0.97f, 0.9f), vec3(clamp(((0.85f * _e360) * ((_e362 * (0.6f + (0.4f * exp((-(max(_e365, 0f)) * 3f))))) + _e375)), 0f, 1f)));
                    col.x = _e382.x;
                    col.y = _e382.y;
                    col.z = _e382.z;
                }
                continuing {
                    let _e231 = m_1;
                    m_1 = (_e231 + 1i);
                }
            }
            let _e389 = c;
            let _e390 = col;
            let _e391 = cover;
            c = mix(_e389, _e390, vec4(_e391));
        }
        continuing {
            let _e61 = k_12;
            k_12 = (_e61 - 1i);
        }
    }
    let _e394 = c;
    return _e394;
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

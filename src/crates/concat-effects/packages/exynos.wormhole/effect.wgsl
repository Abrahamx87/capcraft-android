// Wormhole: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_swirl: f32 = 0.5f;
const x_ring: f32 = 0.6f;
const x_PI: f32 = 3.1415927f;
const x_STEPS: i32 = 16i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirrored(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e12 = v_1;
    let _e14 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e12 - (floor((_e12 / _e14)) * _e14)))));
}

fn x_skyRadius(th: f32) -> f32 {
    var th_1: f32;
    var k: f32;
    var local: f32;

    th_1 = th;
    let _e11 = th_1;
    k = (1.2f * max((_e11 - 1.4f), 0f));
    let _e18 = th_1;
    if (_e18 < 1.4f) {
        let _e22 = th_1;
        local = tan((0.5f * _e22));
    } else {
        let _e28 = k;
        let _e31 = k;
        local = (0.8422884f + ((0.7f * _e28) / (1f + _e31)));
    }
    let _e36 = local;
    return _e36;
}

fn x_trace(rs: f32, dir: vec2<f32>, A: f32, field: f32) -> vec4<f32> {
    var rs_1: f32;
    var dir_1: vec2<f32>;
    var A_1: f32;
    var field_1: f32;
    var asp: vec2<f32>;
    var b: f32;
    var l0_: f32;
    var al: f32;
    var L: f32;
    var m2_: f32;
    var through: bool;
    var crit: bool;
    var x0_: f32 = 0f;
    var x1_: f32 = 1f;
    var psi: f32;
    var local_1: f32;
    var local_2: f32;
    var w: f32;
    var phi: f32 = 0f;
    var i: i32 = 0i;
    var x: f32;
    var s: f32;
    var h: f32;
    var l: f32;
    var local_3: f32;
    var local_4: f32;
    var other: bool;
    var local_5: f32;
    var th_2: f32;
    var bend: f32;
    var a: f32;
    var e: vec2<f32>;
    var q: vec2<f32>;
    var k_1: vec2<f32>;
    var st: vec2<f32>;
    var local_6: vec4<f32>;
    var c: vec4<f32>;
    var off: f32;
    var edge: f32;
    var local_7: f32;

    rs_1 = rs;
    dir_1 = dir;
    A_1 = A;
    field_1 = field;
    let _e16 = gl_ratio;
    asp = vec2<f32>(_e16, 1f);
    let _e20 = A_1;
    b = max(sin(_e20), 0f);
    let _e25 = A_1;
    l0_ = cos(_e25);
    let _e29 = rs_1;
    let _e31 = field_1;
    al = (2f * atan((_e29 / (2f * _e31))));
    let _e37 = al;
    L = sin(_e37);
    let _e40 = L;
    let _e41 = b;
    let _e43 = L;
    let _e44 = b;
    m2_ = ((_e40 - _e41) * (_e43 + _e44));
    let _e48 = m2_;
    through = (_e48 < 0f);
    let _e52 = l0_;
    let _e55 = m2_;
    let _e58 = b;
    let _e60 = b;
    crit = ((_e52 < 0f) && (abs(_e55) < ((0.3f * _e58) * _e60)));
    let _e69 = crit;
    if !(_e69) {
        {
            let _e71 = through;
            if _e71 {
                {
                    x0_ = -1.5707964f;
                    let _e76 = l0_;
                    let _e77 = m2_;
                    x1_ = atan2(_e76, sqrt(-(_e77)));
                }
            } else {
                {
                    let _e81 = m2_;
                    let _e83 = l0_;
                    psi = asin(clamp((sqrt(_e81) / max(abs(_e83), 0.0001f)), 0f, 1f));
                    let _e93 = l0_;
                    if (_e93 > 0f) {
                        let _e96 = psi;
                        local_1 = _e96;
                    } else {
                        local_1 = 0f;
                    }
                    let _e99 = local_1;
                    x0_ = _e99;
                    let _e100 = l0_;
                    if (_e100 > 0f) {
                        local_2 = x_PI;
                    } else {
                        let _e103 = psi;
                        local_2 = _e103;
                    }
                    let _e105 = local_2;
                    x1_ = _e105;
                }
            }
        }
    }
    let _e106 = x1_;
    let _e107 = x0_;
    w = ((_e106 - _e107) / 16f);
    loop {
        let _e117 = i;
        if !((_e117 < x_STEPS)) {
            break;
        }
        {
            let _e123 = x0_;
            let _e124 = i;
            let _e128 = w;
            x = (_e123 + ((f32(_e124) + 0.5f) * _e128));
            let _e132 = x;
            s = sin(_e132);
            let _e136 = x;
            h = (1f - _e136);
            let _e139 = x;
            let _e140 = l0_;
            let _e141 = h;
            l = (_e139 - (_e140 * _e141));
            let _e145 = phi;
            let _e146 = crit;
            if _e146 {
                let _e147 = L;
                let _e148 = l;
                let _e149 = l;
                let _e151 = b;
                let _e152 = b;
                let _e154 = h;
                let _e156 = h;
                let _e159 = l;
                let _e160 = l;
                let _e162 = m2_;
                let _e163 = h;
                let _e165 = h;
                local_4 = (_e147 / sqrt(max((((_e148 * _e149) + (((_e151 * _e152) * _e154) * _e156)) * ((_e159 * _e160) - ((_e162 * _e163) * _e165))), 0.000000001f)));
            } else {
                let _e173 = L;
                let _e174 = through;
                if _e174 {
                    let _e175 = b;
                    let _e176 = b;
                    let _e178 = L;
                    let _e179 = L;
                    let _e181 = s;
                    let _e183 = s;
                    local_3 = ((_e175 * _e176) - (((_e178 * _e179) * _e181) * _e183));
                } else {
                    let _e186 = m2_;
                    let _e187 = b;
                    let _e188 = b;
                    let _e190 = s;
                    let _e192 = s;
                    local_3 = (_e186 + (((_e187 * _e188) * _e190) * _e192));
                }
                let _e196 = local_3;
                let _e198 = b;
                let _e200 = b;
                local_4 = (_e173 / sqrt(max(_e196, (((0.02f * _e198) * _e200) + 0.000000001f))));
            }
            let _e208 = local_4;
            phi = (_e145 + _e208);
        }
        continuing {
            let _e120 = i;
            i = (_e120 + 1i);
        }
    }
    let _e210 = phi;
    let _e211 = w;
    phi = (_e210 * _e211);
    let _e213 = through;
    let _e214 = l0_;
    other = (_e213 || (_e214 < 0f));
    let _e219 = other;
    if _e219 {
        let _e220 = phi;
        local_5 = _e220;
    } else {
        let _e221 = phi;
        local_5 = (x_PI - _e221);
    }
    let _e224 = local_5;
    th_2 = _e224;
    let _e226 = th_2;
    let _e227 = al;
    bend = (_e226 - _e227);
    let _e233 = bend;
    let _e236 = bend;
    a = ((1f * _e233) / (1f + abs(_e236)));
    let _e241 = a;
    let _e243 = a;
    let _e245 = a;
    let _e248 = a;
    let _e253 = dir_1;
    e = (mat2x2<f32>(vec2<f32>(cos(_e241), sin(_e243)), vec2<f32>(-(sin(_e245)), cos(_e248))) * _e253);
    let _e256 = e;
    let _e257 = th_2;
    let _e260 = th_2;
    let _e262 = x_skyRadius(abs(_e260));
    let _e266 = field_1;
    q = ((((_e256 * sign(_e257)) * _e262) * 2f) * _e266);
    let _e269 = other;
    if _e269 {
        {
            let _e271 = asp;
            let _e277 = A_1;
            k_1 = ((vec2(1.8f) / _e271) * (1f - smoothstep(0.7f, 2.7f, _e277)));
            let _e282 = q;
            let _e284 = q;
            let _e285 = q;
            let _e287 = k_1;
            let _e289 = k_1;
            q = (_e282 / sqrt((vec2(1f) + (((_e284 * _e285) * _e287) * _e289))));
        }
    }
    let _e296 = q;
    let _e297 = asp;
    let _e301 = x_mirrored((vec2(0.5f) + (_e296 / _e297)));
    st = _e301;
    let _e303 = other;
    if _e303 {
        let _e304 = st;
        let _e305 = gl_to(_e304);
        local_6 = _e305;
    } else {
        let _e306 = st;
        let _e307 = gl_from(_e306);
        local_6 = _e307;
    }
    let _e309 = local_6;
    c = _e309;
    let _e311 = L;
    let _e312 = b;
    let _e316 = b;
    off = ((_e311 - _e312) / (0.03f + (0.1f * _e316)));
    let _e323 = b;
    let _e327 = l0_;
    edge = (smoothstep(0f, 0.12f, _e323) * smoothstep(0f, 0.3f, _e327));
    let _e331 = c;
    let _e333 = c;
    let _e337 = edge;
    let _e339 = off;
    let _e346 = through;
    if _e346 {
        local_7 = 1f;
    } else {
        local_7 = 0.6f;
    }
    let _e350 = local_7;
    let _e353 = (_e333.xyz * (1f - (((0.35f * _e337) * exp((-(abs(_e339)) * 0.6f))) * _e350)));
    c.x = _e353.x;
    c.y = _e353.y;
    c.z = _e353.z;
    let _e360 = c;
    let _e362 = c;
    let _e364 = edge;
    let _e368 = c;
    let _e374 = off;
    let _e376 = off;
    let _e385 = min((_e362.xyz + (((x_ring * _e364) * (vec3(0.25f) + (0.75f * _e368.xyz))) * exp(((-(_e374) * _e376) * 5f)))), vec3(1f));
    c.x = _e385.x;
    c.y = _e385.y;
    c.z = _e385.z;
    let _e392 = c;
    let _e394 = c;
    let _e396 = (_e392.xyz * _e394.w);
    let _e397 = c;
    return vec4<f32>(_e396.x, _e396.y, _e396.z, _e397.w);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var A_2: f32;
    var asp_1: vec2<f32>;
    var field_2: f32;
    var d: vec2<f32>;
    var rs_2: f32;
    var local_8: vec2<f32>;
    var dir_2: vec2<f32>;
    var rim: f32;
    var dr: f32;
    var c_1: vec4<f32>;
    var local_9: vec2<f32>;
    var local_10: vec4<f32>;

    uv_1 = uv;
    let _e10 = gl_progress;
    p = _e10;
    let _e12 = p;
    let _e14 = p;
    let _e17 = p;
    A_2 = (((x_PI * _e12) * _e14) * (2f - _e17));
    let _e21 = gl_ratio;
    asp_1 = vec2<f32>(_e21, 1f);
    let _e26 = asp_1;
    field_2 = (0.3f * length(_e26));
    let _e30 = uv_1;
    let _e34 = asp_1;
    d = ((_e30 - vec2(0.5f)) * _e34);
    let _e37 = d;
    rs_2 = max(length(_e37), 0.0001f);
    let _e42 = d;
    if (length(_e42) > 0.00001f) {
        let _e46 = d;
        local_8 = normalize(_e46);
    } else {
        local_8 = vec2<f32>(1f, 0f);
    }
    let _e52 = local_8;
    dir_2 = _e52;
    let _e55 = field_2;
    let _e58 = A_2;
    rim = ((2f * _e55) * tan((0.5f * min(_e58, 1.6f))));
    let _e66 = rs_2;
    let _e67 = rim;
    let _e73 = rim;
    let _e81 = A_2;
    let _e87 = A_2;
    dr = (((0.0014f * exp((-(abs((_e66 - _e67))) / (0.02f + (0.06f * _e73))))) * smoothstep(0f, 0.15f, _e81)) * (1f - smoothstep(1.4f, 1.6f, _e87)));
    let _e92 = rs_2;
    let _e93 = dir_2;
    let _e94 = A_2;
    let _e95 = field_2;
    let _e96 = x_trace(_e92, _e93, _e94, _e95);
    c_1 = _e96;
    let _e98 = dr;
    if (_e98 > 0.0001f) {
        {
            let _e101 = c_1;
            let _e102 = rs_2;
            let _e103 = dr;
            let _e108 = rs_2;
            let _e109 = dr;
            if (_e108 < _e109) {
                let _e111 = dir_2;
                local_9 = -(_e111);
            } else {
                let _e113 = dir_2;
                local_9 = _e113;
            }
            let _e115 = local_9;
            let _e116 = A_2;
            let _e117 = field_2;
            let _e118 = x_trace(max(abs((_e102 - _e103)), 0.0001f), _e115, _e116, _e117);
            let _e119 = rs_2;
            let _e120 = dr;
            let _e122 = dir_2;
            let _e123 = A_2;
            let _e124 = field_2;
            let _e125 = x_trace((_e119 + _e120), _e122, _e123, _e124);
            c_1 = (_e101 + (_e118 + _e125));
            let _e128 = c_1;
            c_1 = (_e128 / vec4(3f));
        }
    }
    let _e132 = c_1;
    if (_e132.w > 0f) {
        let _e136 = c_1;
        let _e138 = c_1;
        let _e141 = (_e136.xyz / vec3(_e138.w));
        let _e142 = c_1;
        local_10 = vec4<f32>(_e141.x, _e141.y, _e141.z, _e142.w);
    } else {
        local_10 = vec4(0f);
    }
    let _e151 = local_10;
    return _e151;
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

// Ring Spin: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_rings: i32 = 6i;
const x_square: bool = false;
const x_turns: i32 = 1i;
const x_stagger: f32 = 0.5f;
const x_blur: f32 = 0.6f;
const x_settle: f32 = 0.5f;
const x_PI: f32 = 3.1415927f;
const x_SETTLE: f32 = 0.2f;
const x_GAP: f32 = 0.0035f;
const x_RIM: f32 = 0.012f;
const x_EDGE: f32 = 0.0015f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirrorUV(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e19 = v_1;
    let _e21 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e19 - (floor((_e19 / _e21)) * _e21)))));
}

fn x_rotate(v_2: vec2<f32>, a: f32) -> vec2<f32> {
    var v_3: vec2<f32>;
    var a_1: f32;
    var c: f32;
    var s: f32;

    v_3 = v_2;
    a_1 = a;
    let _e19 = a_1;
    c = cos(_e19);
    let _e22 = a_1;
    s = sin(_e22);
    let _e25 = c;
    let _e26 = v_3;
    let _e29 = s;
    let _e30 = v_3;
    let _e34 = c;
    let _e35 = v_3;
    let _e38 = s;
    let _e39 = v_3;
    return vec2<f32>(((_e25 * _e26.x) + (_e29 * _e30.y)), ((_e34 * _e35.y) - (_e38 * _e39.x)));
}

fn x_ringDelay(n: f32) -> f32 {
    var n_1: f32;
    var m: f32;

    n_1 = n;
    let _e17 = n_1;
    m = max((_e17 - 1f), 1f);
    let _e27 = m;
    let _e32 = m;
    return min((0.5f / _e27), (0.7f / (1f + (0.7f * _e32))));
}

fn x_ringTime(i: f32, n_2: f32) -> f32 {
    var i_1: f32;
    var n_3: f32;
    var d: f32;
    var local: f32;

    i_1 = i;
    n_3 = n_2;
    let _e19 = n_3;
    let _e20 = x_ringDelay(_e19);
    d = _e20;
    let _e22 = gl_progress;
    if (_e22 >= 1f) {
        local = 1f;
    } else {
        let _e26 = gl_progress;
        let _e27 = d;
        let _e28 = i_1;
        let _e32 = d;
        let _e33 = n_3;
        local = clamp(((_e26 - (_e27 * _e28)) / (1f - (_e32 * (_e33 - 1f)))), 0f, 1f);
    }
    let _e43 = local;
    return _e43;
}

fn x_activity(i_2: f32, n_4: f32) -> f32 {
    var i_3: f32;
    var n_5: f32;
    var t: f32;

    i_3 = i_2;
    n_5 = n_4;
    let _e19 = i_3;
    let _e20 = n_5;
    let _e21 = x_ringTime(_e19, _e20);
    t = _e21;
    let _e25 = t;
    let _e30 = t;
    return (smoothstep(0f, 0.08f, _e25) * (1f - smoothstep(0.88f, 1f, _e30)));
}

fn x_spin(t_1: f32, total: f32) -> f32 {
    var t_2: f32;
    var total_1: f32;
    var amp: f32;
    var stopT: f32 = 0.8f;
    var v1_: f32;
    var u_4: f32;
    var b: f32;

    t_2 = t_1;
    total_1 = total;
    let _e22 = total_1;
    amp = (0.05f * sign(_e22));
    let _e30 = amp;
    let _e32 = stopT;
    let _e34 = total_1;
    v1_ = (((_e30 * x_PI) * _e32) / (_e34 * x_SETTLE));
    let _e38 = t_2;
    let _e39 = stopT;
    u_4 = clamp((_e38 / _e39), 0f, 1f);
    let _e45 = t_2;
    let _e46 = stopT;
    b = clamp(((_e45 - _e46) / x_SETTLE), 0f, 1f);
    let _e53 = total_1;
    let _e54 = u_4;
    let _e55 = u_4;
    let _e59 = u_4;
    let _e63 = v1_;
    let _e64 = u_4;
    let _e65 = u_4;
    let _e67 = u_4;
    let _e69 = u_4;
    let _e70 = u_4;
    let _e76 = amp;
    let _e77 = b;
    let _e82 = b;
    let _e86 = b;
    return ((_e53 * (((_e54 * _e55) * (3f - (2f * _e59))) + (_e63 * (((_e64 * _e65) * _e67) - (_e69 * _e70))))) + (((_e76 * sin((x_PI * _e77))) * (1f - _e82)) * (1f - _e86)));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var aspect: vec2<f32>;
    var c_1: vec2<f32>;
    var local_1: f32;
    var r: f32;
    var n_6: f32 = 6f;
    var local_2: f32;
    var w: f32;
    var f: f32;
    var i_4: f32;
    var t_3: f32;
    var col: vec4<f32>;
    var local_3: f32;
    var total_2: f32;
    var a_2: f32;
    var u_5: f32;
    var omega: f32;
    var span: f32;
    var m_1: f32;
    var ws: f32 = 0f;
    var k: i32 = 0i;
    var x: f32;
    var q: vec2<f32>;
    var s_1: vec4<f32>;
    var bj: f32;
    var local_4: f32;
    var act: f32;
    var d_1: f32;
    var local_5: vec2<f32>;
    var local_6: vec2<f32>;
    var nr: vec2<f32>;
    var light: f32;
    var local_7: vec3<f32>;

    uv_1 = uv;
    let _e17 = gl_ratio;
    aspect = vec2<f32>(_e17, 1f);
    let _e21 = uv_1;
    let _e25 = aspect;
    c_1 = ((_e21 - vec2(0.5f)) * _e25);
    if x_square {
        let _e28 = c_1;
        let _e31 = c_1;
        local_1 = max(abs(_e28.x), abs(_e31.y));
    } else {
        let _e35 = c_1;
        local_1 = length(_e35);
    }
    let _e38 = local_1;
    r = _e38;
    if x_square {
        let _e47 = gl_ratio;
        local_2 = (0.5f * max(_e47, 1f));
    } else {
        let _e52 = aspect;
        local_2 = length((0.5f * _e52));
    }
    let _e56 = local_2;
    let _e57 = n_6;
    w = (_e56 / _e57);
    let _e60 = r;
    let _e61 = w;
    f = (_e60 / _e61);
    let _e64 = f;
    let _e66 = n_6;
    i_4 = min(floor(_e64), (_e66 - 1f));
    let _e71 = i_4;
    let _e72 = n_6;
    let _e73 = x_ringTime(_e71, _e72);
    t_3 = _e73;
    let _e76 = t_3;
    if (_e76 <= 0f) {
        let _e79 = uv_1;
        let _e80 = gl_from(_e79);
        col = _e80;
    } else {
        let _e81 = t_3;
        if (_e81 >= 1f) {
            let _e84 = uv_1;
            let _e85 = gl_to(_e84);
            col = _e85;
        } else {
            {
                let _e94 = i_4;
                if ((_e94 - (floor((_e94 / 2f)) * 2f)) < 0.5f) {
                    local_3 = 1f;
                } else {
                    local_3 = -1f;
                }
                let _e106 = local_3;
                total_2 = (6.2831855f * _e106);
                let _e109 = t_3;
                let _e110 = total_2;
                let _e111 = x_spin(_e109, _e110);
                a_2 = _e111;
                let _e113 = t_3;
                u_5 = min((_e113 / 0.8f), 1f);
                let _e121 = total_2;
                let _e125 = u_5;
                let _e128 = u_5;
                let _e135 = n_6;
                let _e136 = x_ringDelay(_e135);
                let _e137 = n_6;
                omega = ((((abs(_e121) * 6f) * _e125) * (1f - _e128)) / (0.8f * (1f - (_e136 * (_e137 - 1f)))));
                let _e145 = omega;
                let _e149 = r;
                span = (x_blur * min((_e145 * 0.015f), (0.1f / max(_e149, 0.01f))));
                let _e158 = t_3;
                m_1 = smoothstep(0.3f, 0.5f, _e158);
                col = vec4(0f);
                loop {
                    let _e167 = k;
                    if !((_e167 < 8i)) {
                        break;
                    }
                    {
                        let _e174 = k;
                        x = ((f32(_e174) / 7f) - 0.5f);
                        let _e181 = c_1;
                        let _e182 = a_2;
                        let _e183 = span;
                        let _e184 = x;
                        let _e187 = x_rotate(_e181, (_e182 + (_e183 * _e184)));
                        let _e188 = aspect;
                        let _e193 = x_mirrorUV(((_e187 / _e188) + vec2(0.5f)));
                        q = _e193;
                        let _e195 = q;
                        let _e196 = gl_from(_e195);
                        let _e197 = q;
                        let _e198 = gl_to(_e197);
                        let _e199 = m_1;
                        s_1 = mix(_e196, _e198, vec4(_e199));
                        let _e203 = col;
                        let _e205 = x;
                        let _e208 = s_1;
                        col = (_e203 + ((1f - abs(_e205)) * _e208));
                        let _e211 = ws;
                        let _e213 = x;
                        ws = (_e211 + (1f - abs(_e213)));
                    }
                    continuing {
                        let _e171 = k;
                        k = (_e171 + 1i);
                    }
                }
                let _e217 = col;
                let _e218 = ws;
                col = (_e217 / vec4(_e218));
            }
        }
    }
    let _e221 = f;
    let _e226 = n_6;
    bj = clamp(floor((_e221 + 0.5f)), 1f, max((_e226 - 1f), 1f));
    let _e233 = n_6;
    if (_e233 > 1.5f) {
        let _e236 = bj;
        let _e239 = n_6;
        let _e240 = x_activity((_e236 - 1f), _e239);
        let _e241 = bj;
        let _e242 = n_6;
        let _e243 = x_activity(_e241, _e242);
        local_4 = max(_e240, _e243);
    } else {
        local_4 = 0f;
    }
    let _e247 = local_4;
    act = _e247;
    let _e249 = f;
    let _e250 = bj;
    let _e252 = w;
    d_1 = ((_e249 - _e250) * _e252);
    if x_square {
        let _e255 = c_1;
        let _e258 = c_1;
        if (abs(_e255.x) > abs(_e258.y)) {
            let _e262 = c_1;
            local_5 = vec2<f32>(sign(_e262.x), 0f);
        } else {
            let _e268 = c_1;
            local_5 = vec2<f32>(0f, sign(_e268.y));
        }
        let _e273 = local_5;
        local_6 = _e273;
    } else {
        let _e274 = c_1;
        let _e275 = r;
        local_6 = (_e274 / vec2(max(_e275, 0.0001f)));
    }
    let _e281 = local_6;
    nr = _e281;
    let _e283 = d_1;
    let _e286 = nr;
    let _e297 = d_1;
    let _e302 = act;
    light = (((-(sign(_e283)) * dot(_e286, vec2<f32>(-0.6f, 0.8f))) * (1f - smoothstep(x_GAP, 0.0155f, abs(_e297)))) * _e302);
    let _e305 = col;
    let _e307 = light;
    if (_e307 > 0f) {
        let _e310 = col;
        let _e312 = col;
        let _e316 = light;
        local_7 = mix(_e310.xyz, vec3(_e312.w), vec3((0.35f * _e316)));
    } else {
        let _e320 = col;
        let _e324 = light;
        local_7 = (_e320.xyz * (1f + (0.45f * _e324)));
    }
    let _e329 = local_7;
    col.x = _e329.x;
    col.y = _e329.y;
    col.z = _e329.z;
    let _e336 = col;
    let _e338 = col;
    let _e342 = act;
    let _e351 = d_1;
    let _e357 = (_e338.xyz * (1f - ((0.85f * _e342) * (1f - smoothstep(0.002f, 0.005f, abs(_e351))))));
    col.x = _e357.x;
    col.y = _e357.y;
    col.z = _e357.z;
    let _e364 = col;
    return _e364;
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

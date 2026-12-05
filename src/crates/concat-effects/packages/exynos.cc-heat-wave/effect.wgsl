// HeatWave: original transition written for Exynos (AGPL-3.0-or-later).
// Rippling heat haze with a warm tint.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;
var<private> gm: f32;



fn x_hs(n: f32) -> f32 {
    var n_1: f32;

    n_1 = n;
    let _e6 = n_1;
    return fract((sin((_e6 * 12.9898f)) * 43758.547f));
}

fn x_hs2_(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e6 = p_1;
    return fract((sin(dot(_e6, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn x_smp(u_4: vec2<f32>) -> vec4<f32> {
    var u_5: vec2<f32>;

    u_5 = u_4;
    let _e9 = u_5;
    let _e11 = vec2(2f);
    u_5 = (vec2(1f) - abs((vec2(1f) - (_e9 - (floor((_e9 / _e11)) * _e11)))));
    let _e21 = gm;
    if (_e21 <= 0f) {
        let _e24 = u_5;
        let _e25 = gl_from(_e24);
        return _e25;
    }
    let _e26 = gm;
    if (_e26 >= 1f) {
        let _e29 = u_5;
        let _e30 = gl_to(_e29);
        return _e30;
    }
    let _e31 = u_5;
    let _e32 = gl_from(_e31);
    let _e33 = u_5;
    let _e34 = gl_to(_e33);
    let _e35 = gm;
    return mix(_e32, _e34, vec4(_e35));
}

fn x_tapf(q: vec2<f32>, e: f32) -> vec4<f32> {
    var q_1: vec2<f32>;
    var e_1: f32;

    q_1 = q;
    e_1 = e;
    let _e9 = q_1;
    let _e10 = x_smp(_e9);
    return _e10;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var et: f32;
    var e_2: f32;
    var c: vec2<f32> = vec2<f32>(0.5f, 0.5f);
    var u_6: vec2<f32>;
    var acc: vec4<f32> = vec4(0f);
    var ws: f32 = 0f;
    var i: i32 = 0i;
    var k: f32;
    var q_2: vec2<f32>;
    var a: f32;
    var s: vec4<f32>;
    var w: f32;
    var col: vec4<f32>;
    var fe: f32;

    uv_1 = uv;
    let _e7 = gl_progress;
    p_2 = _e7;
    let _e11 = p_2;
    et = (1f - abs(((2f * _e11) - 1f)));
    let _e18 = et;
    e_2 = pow(max(_e18, 0f), 1f);
    let _e26 = p_2;
    gm = smoothstep(0.46f, 0.54f, _e26);
    let _e32 = uv_1;
    u_6 = _e32;
    let _e34 = u_6;
    let _e36 = e_2;
    let _e38 = u_6;
    let _e42 = p_2;
    let _e47 = u_6;
    let _e51 = p_2;
    u_6 = (_e34 + ((0.02f * _e36) * vec2<f32>(sin(((_e38.y * 28f) + (_e42 * 30f))), cos(((_e47.x * 22f) + (_e51 * 26f))))));
    loop {
        let _e66 = i;
        if !((_e66 < 12i)) {
            break;
        }
        {
            let _e73 = i;
            let _e75 = uv_1;
            let _e78 = p_2;
            let _e81 = x_hs2_(((_e75 * 733f) + vec2(_e78)));
            k = ((f32(_e73) + _e81) / 12f);
            let _e86 = u_6;
            q_2 = _e86;
            {
                let _e88 = i;
                a = (f32(_e88) * 2.39996f);
                let _e93 = q_2;
                let _e94 = a;
                let _e96 = gl_ratio;
                let _e98 = a;
                let _e103 = e_2;
                let _e105 = k;
                q_2 = (_e93 + (((vec2<f32>((cos(_e94) / _e96), sin(_e98)) * 0.02f) * _e103) * sqrt(_e105)));
            }
            let _e109 = q_2;
            let _e110 = e_2;
            let _e111 = x_tapf(_e109, _e110);
            s = _e111;
            w = 1f;
            let _e115 = acc;
            let _e116 = s;
            let _e117 = w;
            acc = (_e115 + (_e116 * _e117));
            let _e120 = ws;
            let _e121 = w;
            ws = (_e120 + _e121);
        }
        continuing {
            let _e70 = i;
            i = (_e70 + 1i);
        }
    }
    let _e123 = acc;
    let _e124 = ws;
    col = (_e123 / vec4(_e124));
    let _e128 = col;
    let _e130 = col;
    let _e132 = col;
    let _e142 = e_2;
    let _e145 = mix(_e130.xyz, ((_e132.xyz * vec3<f32>(1f, 0.72f, 0.38f)) * 1.7f), vec3((0.7f * _e142)));
    col.x = _e145.x;
    col.y = _e145.y;
    col.z = _e145.z;
    let _e152 = e_2;
    fe = pow(_e152, 2f);
    let _e156 = col;
    let _e158 = col;
    let _e164 = fe;
    let _e171 = mix(_e158.xyz, vec3<f32>(1f, 0.6f, 0.3f), vec3(clamp((_e164 * 0.5f), 0f, 1f)));
    col.x = _e171.x;
    col.y = _e171.y;
    col.z = _e171.z;
    let _e178 = col;
    let _e184 = clamp(_e178.xyz, vec3(0f), vec3(1f));
    let _e185 = col;
    return vec4<f32>(_e184.x, _e184.y, _e184.z, _e185.w);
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

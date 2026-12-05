// PullOutBlur: original transition written for Exynos (AGPL-3.0-or-later).
// Pulls back through a blur.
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

    uv_1 = uv;
    let _e7 = gl_progress;
    p_2 = _e7;
    let _e11 = p_2;
    et = (1f - abs(((2f * _e11) - 1f)));
    let _e18 = et;
    e_2 = pow(max(_e18, 0f), 1f);
    let _e26 = p_2;
    gm = smoothstep(0.38f, 0.62f, _e26);
    let _e32 = uv_1;
    u_6 = _e32;
    let _e34 = c;
    let _e35 = u_6;
    let _e36 = c;
    let _e41 = e_2;
    u_6 = (_e34 + ((_e35 - _e36) / vec2((1f + (-0.35f * _e41)))));
    loop {
        let _e54 = i;
        if !((_e54 < 12i)) {
            break;
        }
        {
            let _e61 = i;
            let _e63 = uv_1;
            let _e66 = p_2;
            let _e69 = x_hs2_(((_e63 * 733f) + vec2(_e66)));
            k = ((f32(_e61) + _e69) / 12f);
            let _e74 = u_6;
            q_2 = _e74;
            let _e76 = c;
            let _e77 = q_2;
            let _e78 = c;
            let _e82 = e_2;
            let _e84 = k;
            q_2 = (_e76 + ((_e77 - _e78) * (1f - ((0.2f * _e82) * _e84))));
            {
                let _e89 = i;
                a = (f32(_e89) * 2.39996f);
                let _e94 = q_2;
                let _e95 = a;
                let _e97 = gl_ratio;
                let _e99 = a;
                let _e104 = e_2;
                let _e106 = k;
                q_2 = (_e94 + (((vec2<f32>((cos(_e95) / _e97), sin(_e99)) * 0.02f) * _e104) * sqrt(_e106)));
            }
            let _e110 = q_2;
            let _e111 = e_2;
            let _e112 = x_tapf(_e110, _e111);
            s = _e112;
            w = 1f;
            let _e116 = acc;
            let _e117 = s;
            let _e118 = w;
            acc = (_e116 + (_e117 * _e118));
            let _e121 = ws;
            let _e122 = w;
            ws = (_e121 + _e122);
        }
        continuing {
            let _e58 = i;
            i = (_e58 + 1i);
        }
    }
    let _e124 = acc;
    let _e125 = ws;
    col = (_e124 / vec4(_e125));
    let _e129 = col;
    let _e135 = clamp(_e129.xyz, vec3(0f), vec3(1f));
    let _e136 = col;
    return vec4<f32>(_e135.x, _e135.y, _e135.z, _e136.w);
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

// SwiftBlow: original transition written for Exynos (AGPL-3.0-or-later).
// Quick whip pan to the left.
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
    let _e7 = u_5;
    u_5 = clamp(_e7, vec2(0f), vec2(1f));
    let _e13 = gm;
    if (_e13 <= 0f) {
        let _e16 = u_5;
        let _e17 = gl_from(_e16);
        return _e17;
    }
    let _e18 = gm;
    if (_e18 >= 1f) {
        let _e21 = u_5;
        let _e22 = gl_to(_e21);
        return _e22;
    }
    let _e23 = u_5;
    let _e24 = gl_from(_e23);
    let _e25 = u_5;
    let _e26 = gl_to(_e25);
    let _e27 = gm;
    return mix(_e24, _e26, vec4(_e27));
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
    var st: f32;
    var local: f32;
    var acc: vec4<f32> = vec4(0f);
    var ws: f32 = 0f;
    var i: i32 = 0i;
    var k: f32;
    var q_2: vec2<f32>;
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
    {
        let _e34 = p_2;
        st = floor((_e34 * 30f));
        let _e39 = u_6;
        let _e40 = st;
        let _e41 = x_hs(_e40);
        let _e42 = st;
        let _e45 = x_hs((_e42 + 3.7f));
        let _e54 = e_2;
        u_6 = (_e39 + ((((vec2<f32>(_e41, _e45) - vec2(0.5f)) * 2f) * 0.004f) * _e54));
    }
    let _e57 = u_6;
    let _e61 = e_2;
    let _e63 = p_2;
    if (_e63 < 0.5f) {
        local = 1f;
    } else {
        local = -1f;
    }
    let _e70 = local;
    u_6 = (_e57 + ((vec2<f32>(0.3f, 0f) * _e61) * _e70));
    loop {
        let _e80 = i;
        if !((_e80 < 10i)) {
            break;
        }
        {
            let _e87 = i;
            let _e89 = uv_1;
            let _e92 = p_2;
            let _e95 = x_hs2_(((_e89 * 733f) + vec2(_e92)));
            k = ((f32(_e87) + _e95) / 10f);
            let _e100 = u_6;
            q_2 = _e100;
            let _e102 = q_2;
            let _e113 = e_2;
            let _e115 = k;
            q_2 = (_e102 + ((vec2<f32>(0.25f, 0f) * _e113) * (_e115 - 0.5f)));
            let _e120 = q_2;
            let _e121 = e_2;
            let _e122 = x_tapf(_e120, _e121);
            s = _e122;
            w = 1f;
            let _e126 = acc;
            let _e127 = s;
            let _e128 = w;
            acc = (_e126 + (_e127 * _e128));
            let _e131 = ws;
            let _e132 = w;
            ws = (_e131 + _e132);
        }
        continuing {
            let _e84 = i;
            i = (_e84 + 1i);
        }
    }
    let _e134 = acc;
    let _e135 = ws;
    col = (_e134 / vec4(_e135));
    let _e139 = col;
    let _e145 = clamp(_e139.xyz, vec3(0f), vec3(1f));
    let _e146 = col;
    return vec4<f32>(_e145.x, _e145.y, _e145.z, _e146.w);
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

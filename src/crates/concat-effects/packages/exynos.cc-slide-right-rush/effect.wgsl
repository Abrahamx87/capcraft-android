// SlideRightRush: original transition written for Exynos (AGPL-3.0-or-later).
// Whip pan to the right.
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
    var local: f32;
    var acc: vec4<f32> = vec4(0f);
    var ws: f32 = 0f;
    var i: i32 = 0i;
    var k: f32;
    var q_2: vec2<f32>;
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
    let _e39 = e_2;
    let _e41 = p_2;
    if (_e41 < 0.5f) {
        local = 1f;
    } else {
        local = -1f;
    }
    let _e48 = local;
    u_6 = (_e34 + ((vec2<f32>(-0.28f, 0f) * _e39) * _e48));
    loop {
        let _e58 = i;
        if !((_e58 < 14i)) {
            break;
        }
        {
            let _e65 = i;
            k = (f32(_e65) / 13f);
            let _e70 = u_6;
            q_2 = _e70;
            let _e72 = q_2;
            let _e83 = e_2;
            let _e85 = k;
            q_2 = (_e72 + ((vec2<f32>(0.2f, 0f) * _e83) * (_e85 - 0.5f)));
            let _e90 = q_2;
            let _e91 = e_2;
            let _e92 = x_tapf(_e90, _e91);
            s = _e92;
            w = 1f;
            let _e96 = acc;
            let _e97 = s;
            let _e98 = w;
            acc = (_e96 + (_e97 * _e98));
            let _e101 = ws;
            let _e102 = w;
            ws = (_e101 + _e102);
        }
        continuing {
            let _e62 = i;
            i = (_e62 + 1i);
        }
    }
    let _e104 = acc;
    let _e105 = ws;
    col = (_e104 / vec4(_e105));
    let _e109 = e_2;
    fe = pow(_e109, 3f);
    let _e113 = col;
    let _e115 = col;
    let _e121 = fe;
    let _e128 = mix(_e115.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e121 * 0.2f), 0f, 1f)));
    col.x = _e128.x;
    col.y = _e128.y;
    col.z = _e128.z;
    let _e135 = col;
    let _e141 = clamp(_e135.xyz, vec3(0f), vec3(1f));
    let _e142 = col;
    return vec4<f32>(_e141.x, _e141.y, _e141.z, _e142.w);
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

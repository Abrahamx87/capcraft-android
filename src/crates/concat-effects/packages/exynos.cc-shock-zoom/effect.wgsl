// ShockZoom: original transition written for Exynos (AGPL-3.0-or-later).
// Violent push-in with shake and colour split.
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
    var sd: vec2<f32>;

    q_1 = q;
    e_1 = e;
    let _e19 = e_1;
    sd = (vec2<f32>(0.01f, 0f) * _e19);
    let _e22 = q_1;
    let _e23 = sd;
    let _e25 = x_smp((_e22 + _e23));
    let _e27 = q_1;
    let _e28 = x_smp(_e27);
    let _e30 = q_1;
    let _e31 = sd;
    let _e33 = x_smp((_e30 - _e31));
    let _e35 = q_1;
    let _e36 = x_smp(_e35);
    return vec4<f32>(_e25.x, _e28.y, _e33.z, _e36.w);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var et: f32;
    var e_2: f32;
    var c: vec2<f32> = vec2<f32>(0.5f, 0.5f);
    var u_6: vec2<f32>;
    var st: f32;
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
    let _e34 = c;
    let _e35 = u_6;
    let _e36 = c;
    let _e40 = e_2;
    u_6 = (_e34 + ((_e35 - _e36) / vec2((1f + (0.5f * _e40)))));
    {
        let _e46 = p_2;
        st = floor((_e46 * 30f));
        let _e51 = u_6;
        let _e52 = st;
        let _e53 = x_hs(_e52);
        let _e54 = st;
        let _e57 = x_hs((_e54 + 3.7f));
        let _e66 = e_2;
        u_6 = (_e51 + ((((vec2<f32>(_e53, _e57) - vec2(0.5f)) * 2f) * 0.02f) * _e66));
    }
    loop {
        let _e76 = i;
        if !((_e76 < 8i)) {
            break;
        }
        {
            let _e83 = i;
            k = (f32(_e83) / 7f);
            let _e88 = u_6;
            q_2 = _e88;
            let _e90 = c;
            let _e91 = q_2;
            let _e92 = c;
            let _e96 = e_2;
            let _e98 = k;
            q_2 = (_e90 + ((_e91 - _e92) * (1f - ((0.35f * _e96) * _e98))));
            let _e103 = q_2;
            let _e104 = e_2;
            let _e105 = x_tapf(_e103, _e104);
            s = _e105;
            w = 1f;
            let _e109 = acc;
            let _e110 = s;
            let _e111 = w;
            acc = (_e109 + (_e110 * _e111));
            let _e114 = ws;
            let _e115 = w;
            ws = (_e114 + _e115);
        }
        continuing {
            let _e80 = i;
            i = (_e80 + 1i);
        }
    }
    let _e117 = acc;
    let _e118 = ws;
    col = (_e117 / vec4(_e118));
    let _e122 = e_2;
    fe = pow(_e122, 4f);
    let _e126 = col;
    let _e128 = col;
    let _e134 = fe;
    let _e141 = mix(_e128.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e134 * 0.6f), 0f, 1f)));
    col.x = _e141.x;
    col.y = _e141.y;
    col.z = _e141.z;
    let _e148 = col;
    let _e154 = clamp(_e148.xyz, vec3(0f), vec3(1f));
    let _e155 = col;
    return vec4<f32>(_e154.x, _e154.y, _e154.z, _e155.w);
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

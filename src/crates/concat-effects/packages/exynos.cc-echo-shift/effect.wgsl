// EchoShift: original transition written for Exynos (AGPL-3.0-or-later).
// Echoes that drift sideways.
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
    var col: vec4<f32>;
    var eo: vec2<f32>;
    var g1_: vec4<f32>;
    var g2_: vec4<f32>;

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
    let _e40 = e_2;
    u_6 = (_e34 + ((_e35 - _e36) / vec2((1f + (0.04f * _e40)))));
    let _e46 = u_6;
    let _e47 = e_2;
    let _e48 = x_tapf(_e46, _e47);
    col = _e48;
    {
        let _e53 = e_2;
        eo = (vec2<f32>(0.03f, 0f) * _e53);
        let _e56 = c;
        let _e57 = u_6;
        let _e58 = c;
        let _e64 = e_2;
        let _e69 = eo;
        let _e71 = x_smp(((_e56 + ((_e57 - _e58) * (1f + (0.06f * _e64)))) + _e69));
        g1_ = _e71;
        let _e73 = c;
        let _e74 = u_6;
        let _e75 = c;
        let _e81 = e_2;
        let _e86 = eo;
        let _e88 = x_smp(((_e73 + ((_e74 - _e75) * (1f - (0.05f * _e81)))) - _e86));
        g2_ = _e88;
        let _e90 = col;
        let _e92 = col;
        let _e95 = g1_;
        let _e97 = g2_;
        let _e102 = col;
        let _e109 = e_2;
        let _e115 = mix(_e92.xyz, ((0.5f * (_e95.xyz + _e97.xyz)) + (0.25f * _e102.xyz)), vec3(clamp((0.7f * _e109), 0f, 1f)));
        col.x = _e115.x;
        col.y = _e115.y;
        col.z = _e115.z;
    }
    let _e122 = col;
    let _e128 = clamp(_e122.xyz, vec3(0f), vec3(1f));
    let _e129 = col;
    return vec4<f32>(_e128.x, _e128.y, _e128.z, _e129.w);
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

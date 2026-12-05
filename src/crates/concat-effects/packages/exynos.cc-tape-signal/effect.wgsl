// TapeSignal: original transition written for Exynos (AGPL-3.0-or-later).
// Worn tape with scan lines.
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
    var row: f32;
    var jt: f32;
    var tear: f32;
    var col: vec4<f32>;
    var l: f32;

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
        let _e34 = u_6;
        row = floor((_e34.y * 90f));
        let _e40 = p_2;
        jt = floor((_e40 * 30f));
        let _e46 = row;
        let _e49 = jt;
        let _e51 = x_hs2_(vec2<f32>((_e46 * 0.37f), _e49));
        tear = step(0.93f, _e51);
        let _e55 = u_6;
        let _e57 = row;
        let _e58 = jt;
        let _e60 = x_hs2_(vec2<f32>(_e57, _e58));
        let _e65 = e_2;
        let _e69 = tear;
        u_6.x = (_e55.x + ((((_e60 - 0.5f) * 0.05f) * _e65) * (0.3f + (3f * _e69))));
    }
    let _e74 = u_6;
    let _e75 = e_2;
    let _e76 = x_tapf(_e74, _e75);
    col = _e76;
    {
        let _e78 = col;
        l = dot(_e78.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e86 = col;
        let _e88 = col;
        let _e90 = l;
        let _e93 = e_2;
        let _e96 = mix(_e88.xyz, vec3(_e90), vec3((0.2f * _e93)));
        col.x = _e96.x;
        col.y = _e96.y;
        col.z = _e96.z;
    }
    let _e103 = col;
    let _e105 = col;
    let _e109 = e_2;
    let _e114 = uv_1;
    let _e122 = (_e105.xyz * (1f - (((1f * _e109) * 0.2f) * step(0.5f, fract((_e114.y * 180f))))));
    col.x = _e122.x;
    col.y = _e122.y;
    col.z = _e122.z;
    let _e129 = col;
    let _e131 = col;
    let _e133 = uv_1;
    let _e138 = p_2;
    let _e143 = x_hs2_(((_e133 * vec2<f32>(960f, 540f)) + vec2((_e138 * 100f))));
    let _e148 = e_2;
    let _e151 = (_e131.xyz + vec3((((_e143 - 0.5f) * 0.25f) * _e148)));
    col.x = _e151.x;
    col.y = _e151.y;
    col.z = _e151.z;
    let _e158 = col;
    let _e164 = clamp(_e158.xyz, vec3(0f), vec3(1f));
    let _e165 = col;
    return vec4<f32>(_e164.x, _e164.y, _e164.z, _e165.w);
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

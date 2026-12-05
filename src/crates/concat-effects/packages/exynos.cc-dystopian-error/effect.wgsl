// DystopianError: original transition written for Exynos (AGPL-3.0-or-later).
// Cold green error glitch.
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
    sd = (vec2<f32>(0.03f, 0f) * _e19);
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
        u_6.x = (_e55.x + ((((_e60 - 0.5f) * 0.06f) * _e65) * (0.3f + (3f * _e69))));
    }
    let _e74 = u_6;
    let _e75 = e_2;
    let _e76 = x_tapf(_e74, _e75);
    col = _e76;
    let _e78 = col;
    let _e80 = col;
    let _e82 = col;
    let _e92 = e_2;
    let _e95 = mix(_e80.xyz, ((_e82.xyz * vec3<f32>(0.3f, 1f, 0.7f)) * 1.7f), vec3((0.5f * _e92)));
    col.x = _e95.x;
    col.y = _e95.y;
    col.z = _e95.z;
    {
        let _e102 = col;
        l = dot(_e102.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e110 = col;
        let _e112 = col;
        let _e114 = l;
        let _e117 = e_2;
        let _e120 = mix(_e112.xyz, vec3(_e114), vec3((0.6f * _e117)));
        col.x = _e120.x;
        col.y = _e120.y;
        col.z = _e120.z;
    }
    let _e127 = col;
    let _e133 = clamp(_e127.xyz, vec3(0f), vec3(1f));
    let _e134 = col;
    return vec4<f32>(_e133.x, _e133.y, _e133.z, _e134.w);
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

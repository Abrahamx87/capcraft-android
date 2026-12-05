// FlashBW: original transition written for Exynos (AGPL-3.0-or-later).
// Black-and-white inverted flash.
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
    var l: f32;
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
    let _e35 = e_2;
    let _e36 = x_tapf(_e34, _e35);
    col = _e36;
    {
        let _e38 = col;
        l = dot(_e38.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e46 = col;
        let _e48 = col;
        let _e50 = l;
        let _e53 = e_2;
        let _e56 = mix(_e48.xyz, vec3(_e50), vec3((1f * _e53)));
        col.x = _e56.x;
        col.y = _e56.y;
        col.z = _e56.z;
    }
    let _e63 = col;
    let _e65 = col;
    let _e69 = col;
    let _e75 = e_2;
    let _e79 = mix(_e65.xyz, (vec3(1f) - _e69.xyz), vec3((0.6f * smoothstep(0.3f, 0.9f, _e75))));
    col.x = _e79.x;
    col.y = _e79.y;
    col.z = _e79.z;
    let _e86 = e_2;
    fe = pow(_e86, 4f);
    let _e90 = col;
    let _e92 = col;
    let _e98 = fe;
    let _e105 = mix(_e92.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e98 * 0.8f), 0f, 1f)));
    col.x = _e105.x;
    col.y = _e105.y;
    col.z = _e105.z;
    let _e112 = col;
    let _e118 = clamp(_e112.xyz, vec3(0f), vec3(1f));
    let _e119 = col;
    return vec4<f32>(_e118.x, _e118.y, _e118.z, _e119.w);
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

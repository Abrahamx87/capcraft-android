// DistortChange: original transition written for Exynos (AGPL-3.0-or-later).
// Wobble with digital tearing.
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
    sd = (vec2<f32>(0.02f, 0f) * _e19);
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
    let _e34 = u_6;
    let _e36 = e_2;
    let _e38 = u_6;
    let _e42 = p_2;
    let _e47 = u_6;
    let _e51 = p_2;
    u_6 = (_e34 + ((0.02f * _e36) * vec2<f32>(sin(((_e38.y * 28f) + (_e42 * 30f))), cos(((_e47.x * 22f) + (_e51 * 26f))))));
    {
        let _e59 = u_6;
        row = floor((_e59.y * 90f));
        let _e65 = p_2;
        jt = floor((_e65 * 30f));
        let _e71 = row;
        let _e74 = jt;
        let _e76 = x_hs2_(vec2<f32>((_e71 * 0.37f), _e74));
        tear = step(0.93f, _e76);
        let _e80 = u_6;
        let _e82 = row;
        let _e83 = jt;
        let _e85 = x_hs2_(vec2<f32>(_e82, _e83));
        let _e90 = e_2;
        let _e94 = tear;
        u_6.x = (_e80.x + ((((_e85 - 0.5f) * 0.03f) * _e90) * (0.3f + (3f * _e94))));
    }
    let _e99 = u_6;
    let _e100 = e_2;
    let _e101 = x_tapf(_e99, _e100);
    col = _e101;
    let _e103 = col;
    let _e109 = clamp(_e103.xyz, vec3(0f), vec3(1f));
    let _e110 = col;
    return vec4<f32>(_e109.x, _e109.y, _e109.z, _e110.w);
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

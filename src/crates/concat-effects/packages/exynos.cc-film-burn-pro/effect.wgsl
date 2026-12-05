// FilmBurnPro: original transition written for Exynos (AGPL-3.0-or-later).
// Orange film burn with grain.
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
    var st: f32;
    var col: vec4<f32>;
    var fe: f32;
    var d: vec2<f32>;
    var l: f32;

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
    let _e58 = e_2;
    let _e59 = x_tapf(_e57, _e58);
    col = _e59;
    let _e61 = e_2;
    fe = pow(_e61, 2f);
    let _e65 = col;
    let _e67 = col;
    let _e73 = fe;
    let _e80 = mix(_e67.xyz, vec3<f32>(1f, 0.6f, 0.25f), vec3(clamp((_e73 * 0.55f), 0f, 1f)));
    col.x = _e80.x;
    col.y = _e80.y;
    col.z = _e80.z;
    {
        let _e87 = uv_1;
        let _e92 = gl_ratio;
        d = ((_e87 - vec2<f32>(0.85f, 0.1f)) * vec2<f32>(_e92, 1f));
        let _e97 = d;
        let _e98 = d;
        let _e104 = e_2;
        l = (exp((-(dot(_e97, _e98)) * 1.6f)) * pow(_e104, 1.6f));
        let _e109 = l;
        let _e112 = uv_1;
        let _e116 = p_2;
        l = (_e109 * (0.8f + (0.2f * sin(((_e112.y * 9f) + (_e116 * 7f))))));
        let _e124 = col;
        let _e126 = col;
        let _e132 = l;
        let _e136 = (_e126.xyz + ((vec3<f32>(1f, 0.5f, 0.2f) * _e132) * 1.6f));
        col.x = _e136.x;
        col.y = _e136.y;
        col.z = _e136.z;
    }
    let _e143 = col;
    let _e145 = col;
    let _e147 = uv_1;
    let _e152 = p_2;
    let _e157 = x_hs2_(((_e147 * vec2<f32>(960f, 540f)) + vec2((_e152 * 100f))));
    let _e162 = e_2;
    let _e165 = (_e145.xyz + vec3((((_e157 - 0.5f) * 0.25f) * _e162)));
    col.x = _e165.x;
    col.y = _e165.y;
    col.z = _e165.z;
    let _e172 = col;
    let _e178 = clamp(_e172.xyz, vec3(0f), vec3(1f));
    let _e179 = col;
    return vec4<f32>(_e178.x, _e178.y, _e178.z, _e179.w);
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

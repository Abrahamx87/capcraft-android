// RetroCinema: original transition written for Exynos (AGPL-3.0-or-later).
// Sepia film look with grain and a gate shake.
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
    var l: f32;
    var d: vec2<f32>;
    var l_1: f32;
    var d_1: vec2<f32>;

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
        u_6 = (_e39 + ((((vec2<f32>(_e41, _e45) - vec2(0.5f)) * 2f) * 0.005f) * _e54));
    }
    let _e57 = u_6;
    let _e58 = e_2;
    let _e59 = x_tapf(_e57, _e58);
    col = _e59;
    let _e61 = col;
    let _e63 = col;
    let _e65 = col;
    let _e75 = e_2;
    let _e78 = mix(_e63.xyz, ((_e65.xyz * vec3<f32>(1f, 0.8f, 0.55f)) * 1.7f), vec3((0.9f * _e75)));
    col.x = _e78.x;
    col.y = _e78.y;
    col.z = _e78.z;
    {
        let _e85 = col;
        l = dot(_e85.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e93 = col;
        let _e95 = col;
        let _e97 = l;
        let _e100 = e_2;
        let _e103 = mix(_e95.xyz, vec3(_e97), vec3((0.3f * _e100)));
        col.x = _e103.x;
        col.y = _e103.y;
        col.z = _e103.z;
    }
    {
        let _e110 = uv_1;
        let _e115 = gl_ratio;
        d = ((_e110 - vec2<f32>(0.9f, 0.2f)) * vec2<f32>(_e115, 1f));
        let _e120 = d;
        let _e121 = d;
        let _e127 = e_2;
        l_1 = (exp((-(dot(_e120, _e121)) * 2f)) * pow(_e127, 2f));
        let _e132 = l_1;
        let _e135 = uv_1;
        let _e139 = p_2;
        l_1 = (_e132 * (0.8f + (0.2f * sin(((_e135.y * 9f) + (_e139 * 7f))))));
        let _e147 = col;
        let _e149 = col;
        let _e155 = l_1;
        let _e159 = (_e149.xyz + ((vec3<f32>(1f, 0.72f, 0.38f) * _e155) * 0.5f));
        col.x = _e159.x;
        col.y = _e159.y;
        col.z = _e159.z;
    }
    {
        let _e166 = uv_1;
        d_1 = (_e166 - vec2(0.5f));
        let _e171 = col;
        let _e173 = col;
        let _e177 = e_2;
        let _e179 = d_1;
        let _e180 = d_1;
        let _e186 = (_e173.xyz * (1f - (((1f * _e177) * dot(_e179, _e180)) * 3f)));
        col.x = _e186.x;
        col.y = _e186.y;
        col.z = _e186.z;
    }
    let _e193 = col;
    let _e195 = col;
    let _e197 = uv_1;
    let _e202 = p_2;
    let _e207 = x_hs2_(((_e197 * vec2<f32>(960f, 540f)) + vec2((_e202 * 100f))));
    let _e212 = e_2;
    let _e215 = (_e195.xyz + vec3((((_e207 - 0.5f) * 0.3f) * _e212)));
    col.x = _e215.x;
    col.y = _e215.y;
    col.z = _e215.z;
    let _e222 = col;
    let _e228 = clamp(_e222.xyz, vec3(0f), vec3(1f));
    let _e229 = col;
    return vec4<f32>(_e228.x, _e228.y, _e228.z, _e229.w);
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

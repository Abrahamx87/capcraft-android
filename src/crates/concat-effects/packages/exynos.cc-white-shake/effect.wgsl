// WhiteShake: original transition written for Exynos (AGPL-3.0-or-later).
// Shake with a white flash.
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
    {
        let _e34 = p_2;
        st = floor((_e34 * 30f));
        let _e39 = u_6;
        let _e40 = st;
        let _e41 = x_hs(_e40);
        let _e42 = st;
        let _e45 = x_hs((_e42 + 3.7f));
        let _e54 = e_2;
        u_6 = (_e39 + ((((vec2<f32>(_e41, _e45) - vec2(0.5f)) * 2f) * 0.03f) * _e54));
    }
    loop {
        let _e64 = i;
        if !((_e64 < 14i)) {
            break;
        }
        {
            let _e71 = i;
            k = (f32(_e71) / 13f);
            let _e76 = u_6;
            q_2 = _e76;
            let _e78 = q_2;
            let _e89 = e_2;
            let _e91 = k;
            q_2 = (_e78 + ((vec2<f32>(0.055263657f, 0.023365099f) * _e89) * (_e91 - 0.5f)));
            let _e96 = q_2;
            let _e97 = e_2;
            let _e98 = x_tapf(_e96, _e97);
            s = _e98;
            w = 1f;
            let _e102 = acc;
            let _e103 = s;
            let _e104 = w;
            acc = (_e102 + (_e103 * _e104));
            let _e107 = ws;
            let _e108 = w;
            ws = (_e107 + _e108);
        }
        continuing {
            let _e68 = i;
            i = (_e68 + 1i);
        }
    }
    let _e110 = acc;
    let _e111 = ws;
    col = (_e110 / vec4(_e111));
    let _e115 = e_2;
    fe = pow(_e115, 3f);
    let _e119 = col;
    let _e121 = col;
    let _e127 = fe;
    let _e134 = mix(_e121.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e127 * 0.8f), 0f, 1f)));
    col.x = _e134.x;
    col.y = _e134.y;
    col.z = _e134.z;
    let _e141 = col;
    let _e147 = clamp(_e141.xyz, vec3(0f), vec3(1f));
    let _e148 = col;
    return vec4<f32>(_e147.x, _e147.y, _e147.z, _e148.w);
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

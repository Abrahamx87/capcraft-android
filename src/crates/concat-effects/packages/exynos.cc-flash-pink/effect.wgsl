// FlashPink: original transition written for Exynos (AGPL-3.0-or-later).
// Pink flash with a slight colour split.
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
    var acc: vec4<f32> = vec4(0f);
    var ws: f32 = 0f;
    var i: i32 = 0i;
    var k: f32;
    var q_2: vec2<f32>;
    var a: f32;
    var s: vec4<f32>;
    var w: f32;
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
    loop {
        let _e41 = i;
        if !((_e41 < 6i)) {
            break;
        }
        {
            let _e48 = i;
            let _e50 = uv_1;
            let _e53 = p_2;
            let _e56 = x_hs2_(((_e50 * 733f) + vec2(_e53)));
            k = ((f32(_e48) + _e56) / 6f);
            let _e61 = u_6;
            q_2 = _e61;
            {
                let _e63 = i;
                a = (f32(_e63) * 2.39996f);
                let _e68 = q_2;
                let _e69 = a;
                let _e71 = gl_ratio;
                let _e73 = a;
                let _e78 = e_2;
                let _e80 = k;
                q_2 = (_e68 + (((vec2<f32>((cos(_e69) / _e71), sin(_e73)) * 0.015f) * _e78) * sqrt(_e80)));
            }
            let _e84 = q_2;
            let _e85 = e_2;
            let _e86 = x_tapf(_e84, _e85);
            s = _e86;
            w = 1f;
            let _e90 = acc;
            let _e91 = s;
            let _e92 = w;
            acc = (_e90 + (_e91 * _e92));
            let _e95 = ws;
            let _e96 = w;
            ws = (_e95 + _e96);
        }
        continuing {
            let _e45 = i;
            i = (_e45 + 1i);
        }
    }
    let _e98 = acc;
    let _e99 = ws;
    col = (_e98 / vec4(_e99));
    let _e103 = e_2;
    fe = pow(_e103, 2.5f);
    let _e107 = col;
    let _e109 = col;
    let _e115 = fe;
    let _e122 = mix(_e109.xyz, vec3<f32>(1f, 0.55f, 0.8f), vec3(clamp((_e115 * 0.85f), 0f, 1f)));
    col.x = _e122.x;
    col.y = _e122.y;
    col.z = _e122.z;
    {
        let _e129 = uv_1;
        let _e134 = gl_ratio;
        d = ((_e129 - vec2<f32>(0f, 1f)) * vec2<f32>(_e134, 1f));
        let _e139 = d;
        let _e140 = d;
        let _e146 = e_2;
        l = (exp((-(dot(_e139, _e140)) * 2.5f)) * pow(_e146, 2f));
        let _e151 = l;
        let _e154 = uv_1;
        let _e158 = p_2;
        l = (_e151 * (0.8f + (0.2f * sin(((_e154.y * 9f) + (_e158 * 7f))))));
        let _e166 = col;
        let _e168 = col;
        let _e174 = l;
        let _e178 = (_e168.xyz + ((vec3<f32>(1f, 0.55f, 0.8f) * _e174) * 0.6f));
        col.x = _e178.x;
        col.y = _e178.y;
        col.z = _e178.z;
    }
    let _e185 = col;
    let _e191 = clamp(_e185.xyz, vec3(0f), vec3(1f));
    let _e192 = col;
    return vec4<f32>(_e191.x, _e191.y, _e191.z, _e192.w);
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

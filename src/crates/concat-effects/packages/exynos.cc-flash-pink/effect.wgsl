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
        if !((_e41 < 8i)) {
            break;
        }
        {
            let _e48 = i;
            k = (f32(_e48) / 7f);
            let _e53 = u_6;
            q_2 = _e53;
            {
                let _e55 = i;
                a = (f32(_e55) * 2.39996f);
                let _e60 = q_2;
                let _e61 = a;
                let _e63 = gl_ratio;
                let _e65 = a;
                let _e70 = e_2;
                let _e72 = k;
                q_2 = (_e60 + (((vec2<f32>((cos(_e61) / _e63), sin(_e65)) * 0.015f) * _e70) * sqrt(_e72)));
            }
            let _e76 = q_2;
            let _e77 = e_2;
            let _e78 = x_tapf(_e76, _e77);
            s = _e78;
            w = 1f;
            let _e82 = acc;
            let _e83 = s;
            let _e84 = w;
            acc = (_e82 + (_e83 * _e84));
            let _e87 = ws;
            let _e88 = w;
            ws = (_e87 + _e88);
        }
        continuing {
            let _e45 = i;
            i = (_e45 + 1i);
        }
    }
    let _e90 = acc;
    let _e91 = ws;
    col = (_e90 / vec4(_e91));
    let _e95 = e_2;
    fe = pow(_e95, 2.5f);
    let _e99 = col;
    let _e101 = col;
    let _e107 = fe;
    let _e114 = mix(_e101.xyz, vec3<f32>(1f, 0.55f, 0.8f), vec3(clamp((_e107 * 0.85f), 0f, 1f)));
    col.x = _e114.x;
    col.y = _e114.y;
    col.z = _e114.z;
    {
        let _e121 = uv_1;
        let _e126 = gl_ratio;
        d = ((_e121 - vec2<f32>(0f, 1f)) * vec2<f32>(_e126, 1f));
        let _e131 = d;
        let _e132 = d;
        let _e138 = e_2;
        l = (exp((-(dot(_e131, _e132)) * 2.5f)) * pow(_e138, 2f));
        let _e143 = l;
        let _e146 = uv_1;
        let _e150 = p_2;
        l = (_e143 * (0.8f + (0.2f * sin(((_e146.y * 9f) + (_e150 * 7f))))));
        let _e158 = col;
        let _e160 = col;
        let _e166 = l;
        let _e170 = (_e160.xyz + ((vec3<f32>(1f, 0.55f, 0.8f) * _e166) * 0.6f));
        col.x = _e170.x;
        col.y = _e170.y;
        col.z = _e170.z;
    }
    let _e177 = col;
    let _e183 = clamp(_e177.xyz, vec3(0f), vec3(1f));
    let _e184 = col;
    return vec4<f32>(_e183.x, _e183.y, _e183.z, _e184.w);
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

// FlashDark: original transition written for Exynos (AGPL-3.0-or-later).
// Dips through black with a desaturated blur.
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
    var acc: vec4<f32> = vec4(0f);
    var ws: f32 = 0f;
    var i: i32 = 0i;
    var k: f32;
    var q_2: vec2<f32>;
    var a: f32;
    var s: vec4<f32>;
    var w: f32;
    var col: vec4<f32>;
    var l: f32;
    var d: vec2<f32>;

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
        if !((_e41 < 12i)) {
            break;
        }
        {
            let _e48 = i;
            let _e50 = uv_1;
            let _e53 = p_2;
            let _e56 = x_hs2_(((_e50 * 733f) + vec2(_e53)));
            k = ((f32(_e48) + _e56) / 12f);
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
                q_2 = (_e68 + (((vec2<f32>((cos(_e69) / _e71), sin(_e73)) * 0.03f) * _e78) * sqrt(_e80)));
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
    {
        let _e103 = col;
        l = dot(_e103.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e111 = col;
        let _e113 = col;
        let _e115 = l;
        let _e118 = e_2;
        let _e121 = mix(_e113.xyz, vec3(_e115), vec3((0.6f * _e118)));
        col.x = _e121.x;
        col.y = _e121.y;
        col.z = _e121.z;
    }
    let _e128 = col;
    let _e130 = col;
    let _e134 = e_2;
    let _e139 = (_e130.xyz * (1f - (1f * pow(_e134, 2.5f))));
    col.x = _e139.x;
    col.y = _e139.y;
    col.z = _e139.z;
    {
        let _e146 = uv_1;
        d = (_e146 - vec2(0.5f));
        let _e151 = col;
        let _e153 = col;
        let _e157 = e_2;
        let _e159 = d;
        let _e160 = d;
        let _e166 = (_e153.xyz * (1f - (((0.8f * _e157) * dot(_e159, _e160)) * 3f)));
        col.x = _e166.x;
        col.y = _e166.y;
        col.z = _e166.z;
    }
    let _e173 = col;
    let _e179 = clamp(_e173.xyz, vec3(0f), vec3(1f));
    let _e180 = col;
    return vec4<f32>(_e179.x, _e179.y, _e179.z, _e180.w);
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

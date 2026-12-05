// BrightGlow: original transition written for Exynos (AGPL-3.0-or-later).
// Bokeh bloom with streaks.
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
    var st: vec3<f32> = vec3(0f);
    var i_1: i32 = 1i;
    var o: f32;
    var wt: f32;
    var a_1: vec3<f32>;
    var b: vec3<f32>;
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
    loop {
        let _e41 = i;
        if !((_e41 < 16i)) {
            break;
        }
        {
            let _e48 = i;
            k = (f32(_e48) / 15f);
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
                q_2 = (_e60 + (((vec2<f32>((cos(_e61) / _e63), sin(_e65)) * 0.05f) * _e70) * sqrt(_e72)));
            }
            let _e76 = q_2;
            let _e77 = e_2;
            let _e78 = x_tapf(_e76, _e77);
            s = _e78;
            w = 1f;
            let _e82 = w;
            let _e84 = s;
            let _e92 = e_2;
            w = (_e82 + ((3f * pow(dot(_e84.xyz, vec3(0.3333f)), 4f)) * _e92));
            let _e95 = acc;
            let _e96 = s;
            let _e97 = w;
            acc = (_e95 + (_e96 * _e97));
            let _e100 = ws;
            let _e101 = w;
            ws = (_e100 + _e101);
        }
        continuing {
            let _e45 = i;
            i = (_e45 + 1i);
        }
    }
    let _e103 = acc;
    let _e104 = ws;
    col = (_e103 / vec4(_e104));
    {
        loop {
            let _e113 = i_1;
            if !((_e113 <= 8i)) {
                break;
            }
            {
                let _e120 = i_1;
                o = ((f32(_e120) / 8f) * 0.38f);
                let _e128 = i_1;
                wt = (1f - (f32(_e128) / 9f));
                let _e134 = uv_1;
                let _e136 = o;
                let _e138 = uv_1;
                let _e141 = x_smp(vec2<f32>((_e134.x + _e136), _e138.y));
                a_1 = _e141.xyz;
                let _e144 = uv_1;
                let _e146 = o;
                let _e148 = uv_1;
                let _e151 = x_smp(vec2<f32>((_e144.x - _e146), _e148.y));
                b = _e151.xyz;
                let _e154 = st;
                let _e155 = a_1;
                let _e162 = b;
                let _e170 = wt;
                st = (_e154 + ((max((_e155 - vec3(0.55f)), vec3(0f)) + max((_e162 - vec3(0.55f)), vec3(0f))) * _e170));
            }
            continuing {
                let _e117 = i_1;
                i_1 = (_e117 + 1i);
            }
        }
        let _e173 = col;
        let _e175 = col;
        let _e177 = st;
        let _e185 = e_2;
        let _e187 = (_e175.xyz + (((_e177 * vec3<f32>(1f, 1f, 1f)) * 0.28f) * _e185));
        col.x = _e187.x;
        col.y = _e187.y;
        col.z = _e187.z;
    }
    let _e194 = e_2;
    fe = pow(_e194, 2f);
    let _e198 = col;
    let _e200 = col;
    let _e206 = fe;
    let _e213 = mix(_e200.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e206 * 0.7f), 0f, 1f)));
    col.x = _e213.x;
    col.y = _e213.y;
    col.z = _e213.z;
    let _e220 = col;
    let _e226 = clamp(_e220.xyz, vec3(0f), vec3(1f));
    let _e227 = col;
    return vec4<f32>(_e226.x, _e226.y, _e226.z, _e227.w);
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

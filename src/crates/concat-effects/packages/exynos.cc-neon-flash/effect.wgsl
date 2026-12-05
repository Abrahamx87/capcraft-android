// NeonFlash: original transition written for Exynos (AGPL-3.0-or-later).
// Magenta neon flash with colour split.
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
    sd = (vec2<f32>(0.015f, 0f) * _e19);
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
    var col: vec4<f32>;
    var st: vec3<f32> = vec3(0f);
    var i: i32 = 1i;
    var o: f32;
    var wt: f32;
    var a: vec3<f32>;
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
    let _e34 = u_6;
    let _e35 = e_2;
    let _e36 = x_tapf(_e34, _e35);
    col = _e36;
    {
        loop {
            let _e43 = i;
            if !((_e43 <= 8i)) {
                break;
            }
            {
                let _e50 = i;
                o = ((f32(_e50) / 8f) * 0.38f);
                let _e58 = i;
                wt = (1f - (f32(_e58) / 9f));
                let _e64 = uv_1;
                let _e66 = o;
                let _e68 = uv_1;
                let _e71 = x_smp(vec2<f32>((_e64.x + _e66), _e68.y));
                a = _e71.xyz;
                let _e74 = uv_1;
                let _e76 = o;
                let _e78 = uv_1;
                let _e81 = x_smp(vec2<f32>((_e74.x - _e76), _e78.y));
                b = _e81.xyz;
                let _e84 = st;
                let _e85 = a;
                let _e92 = b;
                let _e100 = wt;
                st = (_e84 + ((max((_e85 - vec3(0.55f)), vec3(0f)) + max((_e92 - vec3(0.55f)), vec3(0f))) * _e100));
            }
            continuing {
                let _e47 = i;
                i = (_e47 + 1i);
            }
        }
        let _e103 = col;
        let _e105 = col;
        let _e107 = st;
        let _e115 = e_2;
        let _e117 = (_e105.xyz + (((_e107 * vec3<f32>(1f, 0.3f, 0.7f)) * 0.28f) * _e115));
        col.x = _e117.x;
        col.y = _e117.y;
        col.z = _e117.z;
    }
    let _e124 = col;
    let _e126 = col;
    let _e128 = col;
    let _e138 = e_2;
    let _e141 = mix(_e126.xyz, ((_e128.xyz * vec3<f32>(1f, 0.3f, 0.7f)) * 1.7f), vec3((0.6f * _e138)));
    col.x = _e141.x;
    col.y = _e141.y;
    col.z = _e141.z;
    let _e148 = e_2;
    fe = pow(_e148, 2.5f);
    let _e152 = col;
    let _e154 = col;
    let _e160 = fe;
    let _e167 = mix(_e154.xyz, vec3<f32>(1f, 0.3f, 0.7f), vec3(clamp((_e160 * 0.6f), 0f, 1f)));
    col.x = _e167.x;
    col.y = _e167.y;
    col.z = _e167.z;
    let _e174 = col;
    let _e180 = clamp(_e174.xyz, vec3(0f), vec3(1f));
    let _e181 = col;
    return vec4<f32>(_e180.x, _e180.y, _e180.z, _e181.w);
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

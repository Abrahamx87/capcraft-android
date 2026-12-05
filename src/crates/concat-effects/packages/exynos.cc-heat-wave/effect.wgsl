// HeatWave: original transition written for Exynos (AGPL-3.0-or-later).
// Rippling heat haze with a warm tint.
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
    let _e36 = e_2;
    let _e38 = u_6;
    let _e42 = p_2;
    let _e47 = u_6;
    let _e51 = p_2;
    u_6 = (_e34 + ((0.02f * _e36) * vec2<f32>(sin(((_e38.y * 28f) + (_e42 * 30f))), cos(((_e47.x * 22f) + (_e51 * 26f))))));
    loop {
        let _e66 = i;
        if !((_e66 < 16i)) {
            break;
        }
        {
            let _e73 = i;
            k = (f32(_e73) / 15f);
            let _e78 = u_6;
            q_2 = _e78;
            {
                let _e80 = i;
                a = (f32(_e80) * 2.39996f);
                let _e85 = q_2;
                let _e86 = a;
                let _e88 = gl_ratio;
                let _e90 = a;
                let _e95 = e_2;
                let _e97 = k;
                q_2 = (_e85 + (((vec2<f32>((cos(_e86) / _e88), sin(_e90)) * 0.02f) * _e95) * sqrt(_e97)));
            }
            let _e101 = q_2;
            let _e102 = e_2;
            let _e103 = x_tapf(_e101, _e102);
            s = _e103;
            w = 1f;
            let _e107 = acc;
            let _e108 = s;
            let _e109 = w;
            acc = (_e107 + (_e108 * _e109));
            let _e112 = ws;
            let _e113 = w;
            ws = (_e112 + _e113);
        }
        continuing {
            let _e70 = i;
            i = (_e70 + 1i);
        }
    }
    let _e115 = acc;
    let _e116 = ws;
    col = (_e115 / vec4(_e116));
    let _e120 = col;
    let _e122 = col;
    let _e124 = col;
    let _e134 = e_2;
    let _e137 = mix(_e122.xyz, ((_e124.xyz * vec3<f32>(1f, 0.72f, 0.38f)) * 1.7f), vec3((0.7f * _e134)));
    col.x = _e137.x;
    col.y = _e137.y;
    col.z = _e137.z;
    let _e144 = e_2;
    fe = pow(_e144, 2f);
    let _e148 = col;
    let _e150 = col;
    let _e156 = fe;
    let _e163 = mix(_e150.xyz, vec3<f32>(1f, 0.6f, 0.3f), vec3(clamp((_e156 * 0.5f), 0f, 1f)));
    col.x = _e163.x;
    col.y = _e163.y;
    col.z = _e163.z;
    let _e170 = col;
    let _e176 = clamp(_e170.xyz, vec3(0f), vec3(1f));
    let _e177 = col;
    return vec4<f32>(_e176.x, _e176.y, _e176.z, _e177.w);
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

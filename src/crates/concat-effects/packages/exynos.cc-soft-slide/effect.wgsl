// SoftSlide: original transition written for Exynos (AGPL-3.0-or-later).
// Gentle slide with a soft flash.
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
    let _e7 = u_5;
    u_5 = clamp(_e7, vec2(0f), vec2(1f));
    let _e13 = gm;
    if (_e13 <= 0f) {
        let _e16 = u_5;
        let _e17 = gl_from(_e16);
        return _e17;
    }
    let _e18 = gm;
    if (_e18 >= 1f) {
        let _e21 = u_5;
        let _e22 = gl_to(_e21);
        return _e22;
    }
    let _e23 = u_5;
    let _e24 = gl_from(_e23);
    let _e25 = u_5;
    let _e26 = gl_to(_e25);
    let _e27 = gm;
    return mix(_e24, _e26, vec4(_e27));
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
    var local: f32;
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
    let _e38 = e_2;
    let _e40 = p_2;
    if (_e40 < 0.5f) {
        local = 1f;
    } else {
        local = -1f;
    }
    let _e47 = local;
    u_6 = (_e34 + ((vec2<f32>(0.25f, 0f) * _e38) * _e47));
    loop {
        let _e57 = i;
        if !((_e57 < 12i)) {
            break;
        }
        {
            let _e64 = i;
            let _e66 = uv_1;
            let _e69 = p_2;
            let _e72 = x_hs2_(((_e66 * 733f) + vec2(_e69)));
            k = ((f32(_e64) + _e72) / 12f);
            let _e77 = u_6;
            q_2 = _e77;
            {
                let _e79 = i;
                a = (f32(_e79) * 2.39996f);
                let _e84 = q_2;
                let _e85 = a;
                let _e87 = gl_ratio;
                let _e89 = a;
                let _e94 = e_2;
                let _e96 = k;
                q_2 = (_e84 + (((vec2<f32>((cos(_e85) / _e87), sin(_e89)) * 0.02f) * _e94) * sqrt(_e96)));
            }
            let _e100 = q_2;
            let _e101 = e_2;
            let _e102 = x_tapf(_e100, _e101);
            s = _e102;
            w = 1f;
            let _e106 = acc;
            let _e107 = s;
            let _e108 = w;
            acc = (_e106 + (_e107 * _e108));
            let _e111 = ws;
            let _e112 = w;
            ws = (_e111 + _e112);
        }
        continuing {
            let _e61 = i;
            i = (_e61 + 1i);
        }
    }
    let _e114 = acc;
    let _e115 = ws;
    col = (_e114 / vec4(_e115));
    let _e119 = e_2;
    fe = pow(_e119, 2f);
    let _e123 = col;
    let _e125 = col;
    let _e131 = fe;
    let _e138 = mix(_e125.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e131 * 0.25f), 0f, 1f)));
    col.x = _e138.x;
    col.y = _e138.y;
    col.z = _e138.z;
    let _e145 = col;
    let _e151 = clamp(_e145.xyz, vec3(0f), vec3(1f));
    let _e152 = col;
    return vec4<f32>(_e151.x, _e151.y, _e151.z, _e152.w);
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

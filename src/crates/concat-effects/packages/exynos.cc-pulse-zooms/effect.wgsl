// PulseZooms: original transition written for Exynos (AGPL-3.0-or-later).
// Pulsing zoom beats around the cut.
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
    var zz: f32;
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
        let _e35 = e_2;
        let _e39 = p_2;
        zz = ((0.3f * _e35) * (0.6f + (0.4f * cos((_e39 * 18.85f)))));
        let _e47 = c;
        let _e48 = u_6;
        let _e49 = c;
        let _e52 = zz;
        u_6 = (_e47 + ((_e48 - _e49) / vec2((1f + _e52))));
    }
    loop {
        let _e64 = i;
        if !((_e64 < 10i)) {
            break;
        }
        {
            let _e71 = i;
            let _e73 = uv_1;
            let _e76 = p_2;
            let _e79 = x_hs2_(((_e73 * 733f) + vec2(_e76)));
            k = ((f32(_e71) + _e79) / 10f);
            let _e84 = u_6;
            q_2 = _e84;
            let _e86 = c;
            let _e87 = q_2;
            let _e88 = c;
            let _e92 = e_2;
            let _e94 = k;
            q_2 = (_e86 + ((_e87 - _e88) * (1f - ((0.15f * _e92) * _e94))));
            let _e99 = q_2;
            let _e100 = e_2;
            let _e101 = x_tapf(_e99, _e100);
            s = _e101;
            w = 1f;
            let _e105 = acc;
            let _e106 = s;
            let _e107 = w;
            acc = (_e105 + (_e106 * _e107));
            let _e110 = ws;
            let _e111 = w;
            ws = (_e110 + _e111);
        }
        continuing {
            let _e68 = i;
            i = (_e68 + 1i);
        }
    }
    let _e113 = acc;
    let _e114 = ws;
    col = (_e113 / vec4(_e114));
    let _e118 = e_2;
    fe = pow(_e118, 3f);
    let _e122 = col;
    let _e124 = col;
    let _e130 = fe;
    let _e137 = mix(_e124.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e130 * 0.4f), 0f, 1f)));
    col.x = _e137.x;
    col.y = _e137.y;
    col.z = _e137.z;
    let _e144 = col;
    let _e150 = clamp(_e144.xyz, vec3(0f), vec3(1f));
    let _e151 = col;
    return vec4<f32>(_e150.x, _e150.y, _e150.z, _e151.w);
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

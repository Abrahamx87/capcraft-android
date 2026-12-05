// CameraGlare: original transition written for Exynos (AGPL-3.0-or-later).
// Camera-flash glare from a corner.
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
    var s: vec4<f32>;
    var w: f32;
    var col: vec4<f32>;
    var st: vec3<f32> = vec3(0f);
    var i_1: i32 = 1i;
    var o: f32;
    var wt: f32;
    var a: vec3<f32>;
    var b: vec3<f32>;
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
        if !((_e41 < 14i)) {
            break;
        }
        {
            let _e48 = i;
            k = (f32(_e48) / 13f);
            let _e53 = u_6;
            q_2 = _e53;
            let _e55 = c;
            let _e56 = q_2;
            let _e57 = c;
            let _e61 = e_2;
            let _e63 = k;
            q_2 = (_e55 + ((_e56 - _e57) * (1f - ((0.06f * _e61) * _e63))));
            let _e68 = q_2;
            let _e69 = e_2;
            let _e70 = x_tapf(_e68, _e69);
            s = _e70;
            w = 1f;
            let _e74 = acc;
            let _e75 = s;
            let _e76 = w;
            acc = (_e74 + (_e75 * _e76));
            let _e79 = ws;
            let _e80 = w;
            ws = (_e79 + _e80);
        }
        continuing {
            let _e45 = i;
            i = (_e45 + 1i);
        }
    }
    let _e82 = acc;
    let _e83 = ws;
    col = (_e82 / vec4(_e83));
    {
        loop {
            let _e92 = i_1;
            if !((_e92 <= 8i)) {
                break;
            }
            {
                let _e99 = i_1;
                o = ((f32(_e99) / 8f) * 0.38f);
                let _e107 = i_1;
                wt = (1f - (f32(_e107) / 9f));
                let _e113 = uv_1;
                let _e115 = o;
                let _e117 = uv_1;
                let _e120 = x_smp(vec2<f32>((_e113.x + _e115), _e117.y));
                a = _e120.xyz;
                let _e123 = uv_1;
                let _e125 = o;
                let _e127 = uv_1;
                let _e130 = x_smp(vec2<f32>((_e123.x - _e125), _e127.y));
                b = _e130.xyz;
                let _e133 = st;
                let _e134 = a;
                let _e141 = b;
                let _e149 = wt;
                st = (_e133 + ((max((_e134 - vec3(0.55f)), vec3(0f)) + max((_e141 - vec3(0.55f)), vec3(0f))) * _e149));
            }
            continuing {
                let _e96 = i_1;
                i_1 = (_e96 + 1i);
            }
        }
        let _e152 = col;
        let _e154 = col;
        let _e156 = st;
        let _e164 = e_2;
        let _e166 = (_e154.xyz + (((_e156 * vec3<f32>(1f, 1f, 1f)) * 0.21f) * _e164));
        col.x = _e166.x;
        col.y = _e166.y;
        col.z = _e166.z;
    }
    let _e173 = e_2;
    fe = pow(_e173, 3.5f);
    let _e177 = col;
    let _e179 = col;
    let _e185 = fe;
    let _e192 = mix(_e179.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e185 * 0.75f), 0f, 1f)));
    col.x = _e192.x;
    col.y = _e192.y;
    col.z = _e192.z;
    let _e199 = col;
    let _e201 = col;
    let _e205 = e_2;
    let _e210 = (_e201.xyz * (1f + (0.25f * pow(_e205, 2f))));
    col.x = _e210.x;
    col.y = _e210.y;
    col.z = _e210.z;
    {
        let _e217 = uv_1;
        let _e222 = gl_ratio;
        d = ((_e217 - vec2<f32>(1f, 0f)) * vec2<f32>(_e222, 1f));
        let _e227 = d;
        let _e228 = d;
        let _e234 = e_2;
        l = (exp((-(dot(_e227, _e228)) * 2f)) * pow(_e234, 2f));
        let _e239 = l;
        let _e242 = uv_1;
        let _e246 = p_2;
        l = (_e239 * (0.8f + (0.2f * sin(((_e242.y * 9f) + (_e246 * 7f))))));
        let _e254 = col;
        let _e256 = col;
        let _e262 = l;
        let _e266 = (_e256.xyz + ((vec3<f32>(1f, 1f, 1f) * _e262) * 0.9f));
        col.x = _e266.x;
        col.y = _e266.y;
        col.z = _e266.z;
    }
    let _e273 = col;
    let _e279 = clamp(_e273.xyz, vec3(0f), vec3(1f));
    let _e280 = col;
    return vec4<f32>(_e279.x, _e279.y, _e279.z, _e280.w);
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

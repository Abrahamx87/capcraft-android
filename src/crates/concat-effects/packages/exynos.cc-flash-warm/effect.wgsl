// FlashWarm: original transition written for Exynos (AGPL-3.0-or-later).
// Warm orange flash with a soft light leak.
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
    let _e34 = c;
    let _e35 = u_6;
    let _e36 = c;
    let _e40 = e_2;
    u_6 = (_e34 + ((_e35 - _e36) / vec2((1f + (0.1f * _e40)))));
    loop {
        let _e53 = i;
        if !((_e53 < 16i)) {
            break;
        }
        {
            let _e60 = i;
            k = (f32(_e60) / 15f);
            let _e65 = u_6;
            q_2 = _e65;
            {
                let _e67 = i;
                a = (f32(_e67) * 2.39996f);
                let _e72 = q_2;
                let _e73 = a;
                let _e75 = gl_ratio;
                let _e77 = a;
                let _e82 = e_2;
                let _e84 = k;
                q_2 = (_e72 + (((vec2<f32>((cos(_e73) / _e75), sin(_e77)) * 0.02f) * _e82) * sqrt(_e84)));
            }
            let _e88 = q_2;
            let _e89 = e_2;
            let _e90 = x_tapf(_e88, _e89);
            s = _e90;
            w = 1f;
            let _e94 = acc;
            let _e95 = s;
            let _e96 = w;
            acc = (_e94 + (_e95 * _e96));
            let _e99 = ws;
            let _e100 = w;
            ws = (_e99 + _e100);
        }
        continuing {
            let _e57 = i;
            i = (_e57 + 1i);
        }
    }
    let _e102 = acc;
    let _e103 = ws;
    col = (_e102 / vec4(_e103));
    let _e107 = e_2;
    fe = pow(_e107, 2.5f);
    let _e111 = col;
    let _e113 = col;
    let _e119 = fe;
    let _e126 = mix(_e113.xyz, vec3<f32>(1f, 0.72f, 0.38f), vec3(clamp((_e119 * 0.9f), 0f, 1f)));
    col.x = _e126.x;
    col.y = _e126.y;
    col.z = _e126.z;
    {
        let _e133 = uv_1;
        let _e138 = gl_ratio;
        d = ((_e133 - vec2<f32>(1f, 0f)) * vec2<f32>(_e138, 1f));
        let _e143 = d;
        let _e144 = d;
        let _e150 = e_2;
        l = (exp((-(dot(_e143, _e144)) * 2.2f)) * pow(_e150, 2f));
        let _e155 = l;
        let _e158 = uv_1;
        let _e162 = p_2;
        l = (_e155 * (0.8f + (0.2f * sin(((_e158.y * 9f) + (_e162 * 7f))))));
        let _e170 = col;
        let _e172 = col;
        let _e178 = l;
        let _e182 = (_e172.xyz + ((vec3<f32>(1f, 0.5f, 0.2f) * _e178) * 0.7f));
        col.x = _e182.x;
        col.y = _e182.y;
        col.z = _e182.z;
    }
    let _e189 = col;
    let _e195 = clamp(_e189.xyz, vec3(0f), vec3(1f));
    let _e196 = col;
    return vec4<f32>(_e195.x, _e195.y, _e195.z, _e196.w);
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

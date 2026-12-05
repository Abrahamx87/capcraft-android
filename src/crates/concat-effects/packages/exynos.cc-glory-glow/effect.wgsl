// GloryGlow: original transition written for Exynos (AGPL-3.0-or-later).
// Golden glow with bokeh highlights and streaks.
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
    let _e34 = c;
    let _e35 = u_6;
    let _e36 = c;
    let _e40 = e_2;
    u_6 = (_e34 + ((_e35 - _e36) / vec2((1f + (0.06f * _e40)))));
    loop {
        let _e53 = i;
        if !((_e53 < 12i)) {
            break;
        }
        {
            let _e60 = i;
            let _e62 = uv_1;
            let _e65 = p_2;
            let _e68 = x_hs2_(((_e62 * 733f) + vec2(_e65)));
            k = ((f32(_e60) + _e68) / 12f);
            let _e73 = u_6;
            q_2 = _e73;
            {
                let _e75 = i;
                a = (f32(_e75) * 2.39996f);
                let _e80 = q_2;
                let _e81 = a;
                let _e83 = gl_ratio;
                let _e85 = a;
                let _e90 = e_2;
                let _e92 = k;
                q_2 = (_e80 + (((vec2<f32>((cos(_e81) / _e83), sin(_e85)) * 0.04f) * _e90) * sqrt(_e92)));
            }
            let _e96 = q_2;
            let _e97 = e_2;
            let _e98 = x_tapf(_e96, _e97);
            s = _e98;
            w = 1f;
            let _e102 = w;
            let _e104 = s;
            let _e112 = e_2;
            w = (_e102 + ((3f * pow(dot(_e104.xyz, vec3(0.3333f)), 4f)) * _e112));
            let _e115 = acc;
            let _e116 = s;
            let _e117 = w;
            acc = (_e115 + (_e116 * _e117));
            let _e120 = ws;
            let _e121 = w;
            ws = (_e120 + _e121);
        }
        continuing {
            let _e57 = i;
            i = (_e57 + 1i);
        }
    }
    let _e123 = acc;
    let _e124 = ws;
    col = (_e123 / vec4(_e124));
    {
        loop {
            let _e133 = i_1;
            if !((_e133 <= 5i)) {
                break;
            }
            {
                let _e140 = i_1;
                o = ((f32(_e140) / 5f) * 0.38f);
                let _e148 = i_1;
                wt = (1f - (f32(_e148) / 6f));
                let _e154 = uv_1;
                let _e156 = o;
                let _e158 = uv_1;
                let _e161 = x_smp(vec2<f32>((_e154.x + _e156), _e158.y));
                a_1 = _e161.xyz;
                let _e164 = uv_1;
                let _e166 = o;
                let _e168 = uv_1;
                let _e171 = x_smp(vec2<f32>((_e164.x - _e166), _e168.y));
                b = _e171.xyz;
                let _e174 = st;
                let _e175 = a_1;
                let _e182 = b;
                let _e190 = wt;
                st = (_e174 + ((max((_e175 - vec3(0.55f)), vec3(0f)) + max((_e182 - vec3(0.55f)), vec3(0f))) * _e190));
            }
            continuing {
                let _e137 = i_1;
                i_1 = (_e137 + 1i);
            }
        }
        let _e193 = col;
        let _e195 = col;
        let _e197 = st;
        let _e205 = e_2;
        let _e207 = (_e195.xyz + (((_e197 * vec3<f32>(1f, 0.85f, 0.5f)) * 0.42f) * _e205));
        col.x = _e207.x;
        col.y = _e207.y;
        col.z = _e207.z;
    }
    let _e214 = e_2;
    fe = pow(_e214, 2f);
    let _e218 = col;
    let _e220 = col;
    let _e226 = fe;
    let _e233 = mix(_e220.xyz, vec3<f32>(1f, 0.85f, 0.5f), vec3(clamp((_e226 * 0.7f), 0f, 1f)));
    col.x = _e233.x;
    col.y = _e233.y;
    col.z = _e233.z;
    let _e240 = col;
    let _e246 = clamp(_e240.xyz, vec3(0f), vec3(1f));
    let _e247 = col;
    return vec4<f32>(_e246.x, _e246.y, _e246.z, _e247.w);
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

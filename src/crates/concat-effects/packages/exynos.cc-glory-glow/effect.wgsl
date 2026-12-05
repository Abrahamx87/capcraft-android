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
                q_2 = (_e72 + (((vec2<f32>((cos(_e73) / _e75), sin(_e77)) * 0.04f) * _e82) * sqrt(_e84)));
            }
            let _e88 = q_2;
            let _e89 = e_2;
            let _e90 = x_tapf(_e88, _e89);
            s = _e90;
            w = 1f;
            let _e94 = w;
            let _e96 = s;
            let _e104 = e_2;
            w = (_e94 + ((3f * pow(dot(_e96.xyz, vec3(0.3333f)), 4f)) * _e104));
            let _e107 = acc;
            let _e108 = s;
            let _e109 = w;
            acc = (_e107 + (_e108 * _e109));
            let _e112 = ws;
            let _e113 = w;
            ws = (_e112 + _e113);
        }
        continuing {
            let _e57 = i;
            i = (_e57 + 1i);
        }
    }
    let _e115 = acc;
    let _e116 = ws;
    col = (_e115 / vec4(_e116));
    {
        loop {
            let _e125 = i_1;
            if !((_e125 <= 8i)) {
                break;
            }
            {
                let _e132 = i_1;
                o = ((f32(_e132) / 8f) * 0.38f);
                let _e140 = i_1;
                wt = (1f - (f32(_e140) / 9f));
                let _e146 = uv_1;
                let _e148 = o;
                let _e150 = uv_1;
                let _e153 = x_smp(vec2<f32>((_e146.x + _e148), _e150.y));
                a_1 = _e153.xyz;
                let _e156 = uv_1;
                let _e158 = o;
                let _e160 = uv_1;
                let _e163 = x_smp(vec2<f32>((_e156.x - _e158), _e160.y));
                b = _e163.xyz;
                let _e166 = st;
                let _e167 = a_1;
                let _e174 = b;
                let _e182 = wt;
                st = (_e166 + ((max((_e167 - vec3(0.55f)), vec3(0f)) + max((_e174 - vec3(0.55f)), vec3(0f))) * _e182));
            }
            continuing {
                let _e129 = i_1;
                i_1 = (_e129 + 1i);
            }
        }
        let _e185 = col;
        let _e187 = col;
        let _e189 = st;
        let _e197 = e_2;
        let _e199 = (_e187.xyz + (((_e189 * vec3<f32>(1f, 0.85f, 0.5f)) * 0.42f) * _e197));
        col.x = _e199.x;
        col.y = _e199.y;
        col.z = _e199.z;
    }
    let _e206 = e_2;
    fe = pow(_e206, 2f);
    let _e210 = col;
    let _e212 = col;
    let _e218 = fe;
    let _e225 = mix(_e212.xyz, vec3<f32>(1f, 0.85f, 0.5f), vec3(clamp((_e218 * 0.7f), 0f, 1f)));
    col.x = _e225.x;
    col.y = _e225.y;
    col.z = _e225.z;
    let _e232 = col;
    let _e238 = clamp(_e232.xyz, vec3(0f), vec3(1f));
    let _e239 = col;
    return vec4<f32>(_e238.x, _e238.y, _e238.z, _e239.w);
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

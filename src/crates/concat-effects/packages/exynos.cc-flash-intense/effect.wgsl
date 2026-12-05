// FlashIntense: original transition written for Exynos (AGPL-3.0-or-later).
// Blown-out flash with zoom blur and horizontal streaks.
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
    u_6 = (_e34 + ((_e35 - _e36) / vec2((1f + (0.15f * _e40)))));
    loop {
        let _e53 = i;
        if !((_e53 < 10i)) {
            break;
        }
        {
            let _e60 = i;
            let _e62 = uv_1;
            let _e65 = p_2;
            let _e68 = x_hs2_(((_e62 * 733f) + vec2(_e65)));
            k = ((f32(_e60) + _e68) / 10f);
            let _e73 = u_6;
            q_2 = _e73;
            let _e75 = c;
            let _e76 = q_2;
            let _e77 = c;
            let _e81 = e_2;
            let _e83 = k;
            q_2 = (_e75 + ((_e76 - _e77) * (1f - ((0.15f * _e81) * _e83))));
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
    {
        loop {
            let _e112 = i_1;
            if !((_e112 <= 5i)) {
                break;
            }
            {
                let _e119 = i_1;
                o = ((f32(_e119) / 5f) * 0.38f);
                let _e127 = i_1;
                wt = (1f - (f32(_e127) / 6f));
                let _e133 = uv_1;
                let _e135 = o;
                let _e137 = uv_1;
                let _e140 = x_smp(vec2<f32>((_e133.x + _e135), _e137.y));
                a = _e140.xyz;
                let _e143 = uv_1;
                let _e145 = o;
                let _e147 = uv_1;
                let _e150 = x_smp(vec2<f32>((_e143.x - _e145), _e147.y));
                b = _e150.xyz;
                let _e153 = st;
                let _e154 = a;
                let _e161 = b;
                let _e169 = wt;
                st = (_e153 + ((max((_e154 - vec3(0.55f)), vec3(0f)) + max((_e161 - vec3(0.55f)), vec3(0f))) * _e169));
            }
            continuing {
                let _e116 = i_1;
                i_1 = (_e116 + 1i);
            }
        }
        let _e172 = col;
        let _e174 = col;
        let _e176 = st;
        let _e184 = e_2;
        let _e186 = (_e174.xyz + (((_e176 * vec3<f32>(1f, 1f, 1f)) * 0.35f) * _e184));
        col.x = _e186.x;
        col.y = _e186.y;
        col.z = _e186.z;
    }
    let _e193 = e_2;
    fe = pow(_e193, 5f);
    let _e197 = col;
    let _e199 = col;
    let _e205 = fe;
    let _e212 = mix(_e199.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e205 * 1f), 0f, 1f)));
    col.x = _e212.x;
    col.y = _e212.y;
    col.z = _e212.z;
    let _e219 = col;
    let _e221 = col;
    let _e225 = e_2;
    let _e230 = (_e221.xyz * (1f + (0.35f * pow(_e225, 2f))));
    col.x = _e230.x;
    col.y = _e230.y;
    col.z = _e230.z;
    let _e237 = col;
    let _e243 = clamp(_e237.xyz, vec3(0f), vec3(1f));
    let _e244 = col;
    return vec4<f32>(_e243.x, _e243.y, _e243.z, _e244.w);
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

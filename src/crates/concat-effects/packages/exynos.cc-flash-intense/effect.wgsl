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
        if !((_e53 < 14i)) {
            break;
        }
        {
            let _e60 = i;
            k = (f32(_e60) / 13f);
            let _e65 = u_6;
            q_2 = _e65;
            let _e67 = c;
            let _e68 = q_2;
            let _e69 = c;
            let _e73 = e_2;
            let _e75 = k;
            q_2 = (_e67 + ((_e68 - _e69) * (1f - ((0.15f * _e73) * _e75))));
            let _e80 = q_2;
            let _e81 = e_2;
            let _e82 = x_tapf(_e80, _e81);
            s = _e82;
            w = 1f;
            let _e86 = acc;
            let _e87 = s;
            let _e88 = w;
            acc = (_e86 + (_e87 * _e88));
            let _e91 = ws;
            let _e92 = w;
            ws = (_e91 + _e92);
        }
        continuing {
            let _e57 = i;
            i = (_e57 + 1i);
        }
    }
    let _e94 = acc;
    let _e95 = ws;
    col = (_e94 / vec4(_e95));
    {
        loop {
            let _e104 = i_1;
            if !((_e104 <= 8i)) {
                break;
            }
            {
                let _e111 = i_1;
                o = ((f32(_e111) / 8f) * 0.38f);
                let _e119 = i_1;
                wt = (1f - (f32(_e119) / 9f));
                let _e125 = uv_1;
                let _e127 = o;
                let _e129 = uv_1;
                let _e132 = x_smp(vec2<f32>((_e125.x + _e127), _e129.y));
                a = _e132.xyz;
                let _e135 = uv_1;
                let _e137 = o;
                let _e139 = uv_1;
                let _e142 = x_smp(vec2<f32>((_e135.x - _e137), _e139.y));
                b = _e142.xyz;
                let _e145 = st;
                let _e146 = a;
                let _e153 = b;
                let _e161 = wt;
                st = (_e145 + ((max((_e146 - vec3(0.55f)), vec3(0f)) + max((_e153 - vec3(0.55f)), vec3(0f))) * _e161));
            }
            continuing {
                let _e108 = i_1;
                i_1 = (_e108 + 1i);
            }
        }
        let _e164 = col;
        let _e166 = col;
        let _e168 = st;
        let _e176 = e_2;
        let _e178 = (_e166.xyz + (((_e168 * vec3<f32>(1f, 1f, 1f)) * 0.35f) * _e176));
        col.x = _e178.x;
        col.y = _e178.y;
        col.z = _e178.z;
    }
    let _e185 = e_2;
    fe = pow(_e185, 5f);
    let _e189 = col;
    let _e191 = col;
    let _e197 = fe;
    let _e204 = mix(_e191.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e197 * 1f), 0f, 1f)));
    col.x = _e204.x;
    col.y = _e204.y;
    col.z = _e204.z;
    let _e211 = col;
    let _e213 = col;
    let _e217 = e_2;
    let _e222 = (_e213.xyz * (1f + (0.35f * pow(_e217, 2f))));
    col.x = _e222.x;
    col.y = _e222.y;
    col.z = _e222.z;
    let _e229 = col;
    let _e235 = clamp(_e229.xyz, vec3(0f), vec3(1f));
    let _e236 = col;
    return vec4<f32>(_e235.x, _e235.y, _e235.z, _e236.w);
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

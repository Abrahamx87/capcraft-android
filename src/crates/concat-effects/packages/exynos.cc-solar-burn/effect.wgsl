// SolarBurn: original transition written for Exynos (AGPL-3.0-or-later).
// Hot sunlight washing over the frame.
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
    loop {
        let _e41 = i;
        if !((_e41 < 12i)) {
            break;
        }
        {
            let _e48 = i;
            let _e50 = uv_1;
            let _e53 = p_2;
            let _e56 = x_hs2_(((_e50 * 733f) + vec2(_e53)));
            k = ((f32(_e48) + _e56) / 12f);
            let _e61 = u_6;
            q_2 = _e61;
            {
                let _e63 = i;
                a = (f32(_e63) * 2.39996f);
                let _e68 = q_2;
                let _e69 = a;
                let _e71 = gl_ratio;
                let _e73 = a;
                let _e78 = e_2;
                let _e80 = k;
                q_2 = (_e68 + (((vec2<f32>((cos(_e69) / _e71), sin(_e73)) * 0.04f) * _e78) * sqrt(_e80)));
            }
            let _e84 = q_2;
            let _e85 = e_2;
            let _e86 = x_tapf(_e84, _e85);
            s = _e86;
            w = 1f;
            let _e90 = acc;
            let _e91 = s;
            let _e92 = w;
            acc = (_e90 + (_e91 * _e92));
            let _e95 = ws;
            let _e96 = w;
            ws = (_e95 + _e96);
        }
        continuing {
            let _e45 = i;
            i = (_e45 + 1i);
        }
    }
    let _e98 = acc;
    let _e99 = ws;
    col = (_e98 / vec4(_e99));
    {
        loop {
            let _e108 = i_1;
            if !((_e108 <= 5i)) {
                break;
            }
            {
                let _e115 = i_1;
                o = ((f32(_e115) / 5f) * 0.38f);
                let _e123 = i_1;
                wt = (1f - (f32(_e123) / 6f));
                let _e129 = uv_1;
                let _e131 = o;
                let _e133 = uv_1;
                let _e136 = x_smp(vec2<f32>((_e129.x + _e131), _e133.y));
                a_1 = _e136.xyz;
                let _e139 = uv_1;
                let _e141 = o;
                let _e143 = uv_1;
                let _e146 = x_smp(vec2<f32>((_e139.x - _e141), _e143.y));
                b = _e146.xyz;
                let _e149 = st;
                let _e150 = a_1;
                let _e157 = b;
                let _e165 = wt;
                st = (_e149 + ((max((_e150 - vec3(0.55f)), vec3(0f)) + max((_e157 - vec3(0.55f)), vec3(0f))) * _e165));
            }
            continuing {
                let _e112 = i_1;
                i_1 = (_e112 + 1i);
            }
        }
        let _e168 = col;
        let _e170 = col;
        let _e172 = st;
        let _e180 = e_2;
        let _e182 = (_e170.xyz + (((_e172 * vec3<f32>(1f, 0.85f, 0.55f)) * 0.35f) * _e180));
        col.x = _e182.x;
        col.y = _e182.y;
        col.z = _e182.z;
    }
    let _e189 = e_2;
    fe = pow(_e189, 2.5f);
    let _e193 = col;
    let _e195 = col;
    let _e201 = fe;
    let _e208 = mix(_e195.xyz, vec3<f32>(1f, 0.85f, 0.55f), vec3(clamp((_e201 * 0.8f), 0f, 1f)));
    col.x = _e208.x;
    col.y = _e208.y;
    col.z = _e208.z;
    let _e215 = col;
    let _e217 = col;
    let _e221 = e_2;
    let _e226 = (_e217.xyz * (1f + (0.3f * pow(_e221, 2f))));
    col.x = _e226.x;
    col.y = _e226.y;
    col.z = _e226.z;
    let _e233 = col;
    let _e239 = clamp(_e233.xyz, vec3(0f), vec3(1f));
    let _e240 = col;
    return vec4<f32>(_e239.x, _e239.y, _e239.z, _e240.w);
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

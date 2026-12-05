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
        if !((_e41 < 10i)) {
            break;
        }
        {
            let _e48 = i;
            let _e50 = uv_1;
            let _e53 = p_2;
            let _e56 = x_hs2_(((_e50 * 733f) + vec2(_e53)));
            k = ((f32(_e48) + _e56) / 10f);
            let _e61 = u_6;
            q_2 = _e61;
            let _e63 = c;
            let _e64 = q_2;
            let _e65 = c;
            let _e69 = e_2;
            let _e71 = k;
            q_2 = (_e63 + ((_e64 - _e65) * (1f - ((0.06f * _e69) * _e71))));
            let _e76 = q_2;
            let _e77 = e_2;
            let _e78 = x_tapf(_e76, _e77);
            s = _e78;
            w = 1f;
            let _e82 = acc;
            let _e83 = s;
            let _e84 = w;
            acc = (_e82 + (_e83 * _e84));
            let _e87 = ws;
            let _e88 = w;
            ws = (_e87 + _e88);
        }
        continuing {
            let _e45 = i;
            i = (_e45 + 1i);
        }
    }
    let _e90 = acc;
    let _e91 = ws;
    col = (_e90 / vec4(_e91));
    {
        loop {
            let _e100 = i_1;
            if !((_e100 <= 5i)) {
                break;
            }
            {
                let _e107 = i_1;
                o = ((f32(_e107) / 5f) * 0.38f);
                let _e115 = i_1;
                wt = (1f - (f32(_e115) / 6f));
                let _e121 = uv_1;
                let _e123 = o;
                let _e125 = uv_1;
                let _e128 = x_smp(vec2<f32>((_e121.x + _e123), _e125.y));
                a = _e128.xyz;
                let _e131 = uv_1;
                let _e133 = o;
                let _e135 = uv_1;
                let _e138 = x_smp(vec2<f32>((_e131.x - _e133), _e135.y));
                b = _e138.xyz;
                let _e141 = st;
                let _e142 = a;
                let _e149 = b;
                let _e157 = wt;
                st = (_e141 + ((max((_e142 - vec3(0.55f)), vec3(0f)) + max((_e149 - vec3(0.55f)), vec3(0f))) * _e157));
            }
            continuing {
                let _e104 = i_1;
                i_1 = (_e104 + 1i);
            }
        }
        let _e160 = col;
        let _e162 = col;
        let _e164 = st;
        let _e172 = e_2;
        let _e174 = (_e162.xyz + (((_e164 * vec3<f32>(1f, 1f, 1f)) * 0.21f) * _e172));
        col.x = _e174.x;
        col.y = _e174.y;
        col.z = _e174.z;
    }
    let _e181 = e_2;
    fe = pow(_e181, 3.5f);
    let _e185 = col;
    let _e187 = col;
    let _e193 = fe;
    let _e200 = mix(_e187.xyz, vec3<f32>(1f, 1f, 1f), vec3(clamp((_e193 * 0.75f), 0f, 1f)));
    col.x = _e200.x;
    col.y = _e200.y;
    col.z = _e200.z;
    let _e207 = col;
    let _e209 = col;
    let _e213 = e_2;
    let _e218 = (_e209.xyz * (1f + (0.25f * pow(_e213, 2f))));
    col.x = _e218.x;
    col.y = _e218.y;
    col.z = _e218.z;
    {
        let _e225 = uv_1;
        let _e230 = gl_ratio;
        d = ((_e225 - vec2<f32>(1f, 0f)) * vec2<f32>(_e230, 1f));
        let _e235 = d;
        let _e236 = d;
        let _e242 = e_2;
        l = (exp((-(dot(_e235, _e236)) * 2f)) * pow(_e242, 2f));
        let _e247 = l;
        let _e250 = uv_1;
        let _e254 = p_2;
        l = (_e247 * (0.8f + (0.2f * sin(((_e250.y * 9f) + (_e254 * 7f))))));
        let _e262 = col;
        let _e264 = col;
        let _e270 = l;
        let _e274 = (_e264.xyz + ((vec3<f32>(1f, 1f, 1f) * _e270) * 0.9f));
        col.x = _e274.x;
        col.y = _e274.y;
        col.z = _e274.z;
    }
    let _e281 = col;
    let _e287 = clamp(_e281.xyz, vec3(0f), vec3(1f));
    let _e288 = col;
    return vec4<f32>(_e287.x, _e287.y, _e287.z, _e288.w);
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

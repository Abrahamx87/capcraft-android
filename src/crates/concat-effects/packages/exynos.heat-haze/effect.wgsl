// Heat Haze: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 0.04f;
const x_scale: f32 = 6f;
const x_speed: f32 = 2f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e11 = v_1;
    let _e13 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e11 - (floor((_e11 / _e13)) * _e13)))));
}

fn x_hash12_(v_2: vec2<f32>) -> f32 {
    var v_3: vec2<f32>;
    var v3_: vec3<f32>;

    v_3 = v_2;
    let _e9 = v_3;
    v3_ = fract((vec3<f32>(_e9.xyx) * 0.1031f));
    let _e16 = v3_;
    let _e17 = v3_;
    let _e18 = v3_;
    v3_ = (_e16 + vec3(dot(_e17, (_e18.yzx + vec3(33.33f)))));
    let _e26 = v3_;
    let _e28 = v3_;
    let _e31 = v3_;
    return fract(((_e26.x + _e28.y) * _e31.z));
}

fn x_vnoise(v_4: vec2<f32>) -> f32 {
    var v_5: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;

    v_5 = v_4;
    let _e9 = v_5;
    i = floor(_e9);
    let _e12 = v_5;
    f = fract(_e12);
    let _e15 = f;
    let _e16 = f;
    let _e20 = f;
    f = ((_e15 * _e16) * (vec2(3f) - (2f * _e20)));
    let _e25 = i;
    let _e26 = x_hash12_(_e25);
    let _e27 = i;
    let _e32 = x_hash12_((_e27 + vec2<f32>(1f, 0f)));
    let _e33 = f;
    let _e36 = i;
    let _e41 = x_hash12_((_e36 + vec2<f32>(0f, 1f)));
    let _e42 = i;
    let _e47 = x_hash12_((_e42 + vec2<f32>(1f, 1f)));
    let _e48 = f;
    let _e51 = f;
    return mix(mix(_e26, _e32, _e33.x), mix(_e41, _e47, _e48.x), _e51.y);
}

fn x_fbm(v_6: vec2<f32>) -> f32 {
    var v_7: vec2<f32>;
    var sum: f32 = 0f;
    var amp: f32 = 0.5f;
    var i_1: i32 = 0i;

    v_7 = v_6;
    loop {
        let _e15 = i_1;
        if !((_e15 < 4i)) {
            break;
        }
        {
            let _e22 = sum;
            let _e23 = amp;
            let _e24 = v_7;
            let _e25 = x_vnoise(_e24);
            sum = (_e22 + (_e23 * _e25));
            let _e36 = v_7;
            v_7 = ((mat2x2<f32>(vec2<f32>(1.6f, 1.2f), vec2<f32>(-1.2f, 1.6f)) * _e36) + vec2(5.3f));
            let _e41 = amp;
            amp = (_e41 * 0.5f);
        }
        continuing {
            let _e19 = i_1;
            i_1 = (_e19 + 1i);
        }
    }
    let _e44 = sum;
    return (((_e44 / 0.9375f) - 0.5f) * 3f);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var x_PI: f32 = 3.1415927f;
    var p: f32;
    var amount: f32;
    var t: f32;
    var q: vec2<f32>;
    var w: vec2<f32>;
    var offset: vec2<f32>;
    var ground: f32;
    var d: vec2<f32>;
    var m: f32;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var c: vec4<f32>;
    var local: vec4<f32>;

    uv_1 = uv;
    let _e11 = gl_progress;
    p = _e11;
    let _e13 = x_PI;
    let _e14 = p;
    amount = sin((_e13 * _e14));
    let _e18 = p;
    t = (_e18 * x_speed);
    let _e21 = uv_1;
    let _e23 = gl_ratio;
    let _e25 = uv_1;
    q = (vec2<f32>((_e21.x * _e23), (_e25.y * 2.5f)) * x_scale);
    let _e33 = q;
    let _e35 = t;
    q.y = (_e33.y - (_e35 * x_scale));
    let _e38 = q;
    let _e42 = t;
    let _e45 = x_fbm(((_e38 * 0.35f) + vec2<f32>(0f, _e42)));
    let _e46 = q;
    let _e50 = t;
    let _e54 = x_fbm(((_e46 * 0.35f) + vec2<f32>(7.1f, -(_e50))));
    w = vec2<f32>(_e45, _e54);
    let _e57 = q;
    let _e59 = w;
    q = (_e57 + (1.5f * _e59));
    let _e62 = q;
    let _e63 = x_fbm(_e62);
    let _e65 = q;
    let _e70 = x_fbm((_e65 + vec2<f32>(3.7f, 1.9f)));
    offset = vec2<f32>(_e63, (0.5f * _e70));
    let _e76 = uv_1;
    ground = mix(1f, 0.3f, _e76.y);
    let _e80 = offset;
    let _e81 = amount;
    let _e83 = ground;
    let _e86 = gl_ratio;
    offset = (_e80 * (((x_strength * _e81) * _e83) * vec2<f32>((1f / _e86), 1f)));
    let _e92 = uv_1;
    let _e93 = offset;
    let _e95 = x_mirror((_e92 + _e93));
    d = _e95;
    let _e99 = p;
    m = smoothstep(0.3f, 0.7f, _e99);
    let _e102 = m;
    if (_e102 <= 0f) {
        let _e105 = d;
        let _e106 = gl_from(_e105);
        return _e106;
    }
    let _e107 = m;
    if (_e107 >= 1f) {
        let _e110 = d;
        let _e111 = gl_to(_e110);
        return _e111;
    }
    let _e112 = d;
    let _e113 = gl_from(_e112);
    a = _e113;
    let _e115 = d;
    let _e116 = gl_to(_e115);
    b = _e116;
    let _e118 = a;
    let _e120 = a;
    let _e122 = (_e118.xyz * _e120.w);
    let _e123 = a;
    let _e129 = b;
    let _e131 = b;
    let _e133 = (_e129.xyz * _e131.w);
    let _e134 = b;
    let _e140 = m;
    c = mix(vec4<f32>(_e122.x, _e122.y, _e122.z, _e123.w), vec4<f32>(_e133.x, _e133.y, _e133.z, _e134.w), vec4(_e140));
    let _e144 = c;
    if (_e144.w > 0f) {
        let _e148 = c;
        let _e150 = c;
        let _e153 = (_e148.xyz / vec3(_e150.w));
        let _e154 = c;
        local = vec4<f32>(_e153.x, _e153.y, _e153.z, _e154.w);
    } else {
        local = vec4(0f);
    }
    let _e163 = local;
    return _e163;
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

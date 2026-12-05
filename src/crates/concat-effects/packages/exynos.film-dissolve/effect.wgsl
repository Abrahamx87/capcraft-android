// Film Dissolve: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_overlap: f32 = 0.25f;
const x_smoothness: f32 = 0.5f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_toLinear(c: vec3<f32>) -> vec3<f32> {
    var c_1: vec3<f32>;
    var lo: vec3<f32>;
    var hi: vec3<f32>;

    c_1 = c;
    let _e8 = c_1;
    lo = (_e8 / vec3(12.92f));
    let _e13 = c_1;
    hi = pow(((_e13 + vec3(0.055f)) / vec3(1.055f)), vec3(2.4f));
    let _e24 = lo;
    let _e25 = hi;
    let _e26 = c_1;
    return mix(_e24, _e25, select(vec3(0f), vec3(1f), (_e26 > vec3(0.04045f))));
}

fn x_toSrgb(c_2: vec3<f32>) -> vec3<f32> {
    var c_3: vec3<f32>;
    var lo_1: vec3<f32>;
    var hi_1: vec3<f32>;

    c_3 = c_2;
    let _e8 = c_3;
    lo_1 = (_e8 * 12.92f);
    let _e13 = c_3;
    hi_1 = ((1.055f * pow(_e13, vec3(0.41666666f))) - vec3(0.055f));
    let _e24 = lo_1;
    let _e25 = hi_1;
    let _e26 = c_3;
    return mix(_e24, _e25, select(vec3(0f), vec3(1f), (_e26 > vec3(0.0031308f))));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var t: f32;
    var la: vec3<f32>;
    var lb: vec3<f32>;
    var base: vec3<f32>;
    var alpha: f32;
    var extra: f32;
    var excess: vec3<f32>;
    var room: vec3<f32>;
    var color: vec3<f32>;

    uv_1 = uv;
    let _e8 = uv_1;
    let _e9 = gl_from(_e8);
    a = _e9;
    let _e11 = uv_1;
    let _e12 = gl_to(_e11);
    b = _e12;
    let _e14 = gl_progress;
    let _e17 = gl_progress;
    t = mix(_e14, smoothstep(0f, 1f, _e17), x_smoothness);
    let _e21 = a;
    let _e28 = x_toLinear(clamp(_e21.xyz, vec3(0f), vec3(1f)));
    let _e29 = a;
    la = (_e28 * _e29.w);
    let _e33 = b;
    let _e40 = x_toLinear(clamp(_e33.xyz, vec3(0f), vec3(1f)));
    let _e41 = b;
    lb = (_e40 * _e41.w);
    let _e45 = la;
    let _e46 = lb;
    let _e47 = t;
    base = mix(_e45, _e46, vec3(_e47));
    let _e51 = a;
    let _e53 = b;
    let _e55 = t;
    alpha = mix(_e51.w, _e53.w, _e55);
    let _e58 = t;
    let _e60 = t;
    extra = (x_overlap * min(_e58, (1f - _e60)));
    let _e65 = extra;
    let _e66 = la;
    let _e67 = lb;
    excess = (_e65 * (_e66 + _e67));
    let _e71 = alpha;
    let _e73 = base;
    room = max((vec3(_e71) - _e73), vec3(0.00001f));
    let _e79 = base;
    let _e80 = room;
    let _e82 = excess;
    let _e84 = room;
    color = (_e79 + (_e80 * (vec3(1f) - exp((-(_e82) / _e84)))));
    let _e92 = alpha;
    if (_e92 <= 0f) {
        return vec4(0f);
    }
    let _e97 = color;
    let _e98 = alpha;
    let _e106 = x_toSrgb(clamp((_e97 / vec3(_e98)), vec3(0f), vec3(1f)));
    let _e107 = alpha;
    return vec4<f32>(_e106.x, _e106.y, _e106.z, _e107);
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

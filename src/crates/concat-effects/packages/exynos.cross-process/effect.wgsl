// Cross Process: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 1f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_curves(c: vec3<f32>, k: f32) -> vec3<f32> {
    var c_1: vec3<f32>;
    var k_1: f32;
    var s: vec3<f32>;
    var x: vec3<f32>;

    c_1 = c;
    k_1 = k;
    let _e9 = c_1;
    let _e10 = c_1;
    let _e14 = c_1;
    s = ((_e9 * _e10) * (vec3(3f) - (2f * _e14)));
    let _e20 = c_1;
    let _e22 = s;
    let _e26 = k_1;
    let _e28 = c_1;
    let _e30 = s;
    let _e36 = k_1;
    let _e38 = c_1;
    let _e42 = c_1;
    let _e46 = k_1;
    x = vec3<f32>(mix(_e20.x, (_e22.x * 1.08f), _e26), mix(_e28.y, ((_e30.y * 1.05f) + 0.02f), _e36), mix(_e38.z, (0.22f + (0.55f * _e42.z)), _e46));
    let _e50 = x;
    return clamp(_e50, vec3(0f), vec3(1f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var look: f32;
    var tone: vec3<f32>;
    var order: vec3<f32>;
    var t: vec3<f32>;
    var w: vec3<f32>;
    var c_2: vec3<f32>;

    uv_1 = uv;
    let _e7 = gl_progress;
    p = _e7;
    let _e9 = uv_1;
    let _e10 = gl_from(_e9);
    a = _e10;
    let _e12 = uv_1;
    let _e13 = gl_to(_e12);
    b = _e13;
    let _e17 = p;
    let _e23 = p;
    look = ((x_strength * smoothstep(0f, 0.22f, _e17)) * (1f - smoothstep(0.78f, 1f, _e23)));
    let _e29 = a;
    let _e31 = b;
    tone = (0.5f * (_e29.xyz + _e31.xyz));
    let _e37 = tone;
    let _e42 = tone;
    let _e49 = tone;
    order = clamp((((vec3<f32>((1f - _e37.x), (0.5f + (0.5f * abs((_e42.y - 0.5f)))), _e49.z) - vec3(0.5f)) * 1.8f) + vec3(0.5f)), vec3(0f), vec3(1f));
    let _e66 = p;
    let _e74 = order;
    t = (((vec3(_e66) * 2.6f) - vec3(0.25f)) - (1.4f * _e74));
    let _e80 = t;
    w = smoothstep(vec3(0f), vec3(0.3f), (_e80 + vec3<f32>(-0.075f, 0f, 0.075f)));
    let _e104 = a;
    let _e106 = b;
    let _e108 = w;
    c_2 = mix(_e104.xyz, _e106.xyz, _e108);
    let _e111 = c_2;
    let _e112 = look;
    let _e113 = x_curves(_e111, _e112);
    let _e114 = a;
    let _e116 = b;
    let _e118 = w;
    return vec4<f32>(_e113.x, _e113.y, _e113.z, mix(_e114.w, _e116.w, _e118.y));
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

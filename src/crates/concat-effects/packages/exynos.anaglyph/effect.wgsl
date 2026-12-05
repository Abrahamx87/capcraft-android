// Anaglyph: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_depth: f32 = 0.035f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_luma(c: vec3<f32>) -> f32 {
    var c_1: vec3<f32>;

    c_1 = c;
    let _e7 = c_1;
    return dot(_e7, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var look: f32;
    var d: f32;
    var l: vec2<f32>;
    var r: vec2<f32>;
    var sl: f32;
    var sr: f32;
    var L: vec4<f32>;
    var R: vec4<f32>;
    var red: f32;
    var cyan: vec3<f32>;

    uv_1 = uv;
    let _e7 = gl_progress;
    p = _e7;
    let _e11 = p;
    let _e16 = p;
    look = (smoothstep(0f, 0.28f, _e11) * (1f - smoothstep(0.72f, 1f, _e16)));
    let _e21 = look;
    let _e25 = uv_1;
    let _e30 = gl_ratio;
    d = (((x_depth * _e21) * (1.35f - (0.9f * _e25.y))) / _e30);
    let _e35 = uv_1;
    let _e36 = d;
    l = (vec2(1f) - abs((vec2(1f) - abs((_e35 + vec2<f32>(_e36, 0f))))));
    let _e49 = uv_1;
    let _e50 = d;
    r = (vec2(1f) - abs((vec2(1f) - abs((_e49 - vec2<f32>(_e50, 0f))))));
    let _e63 = p;
    sl = smoothstep(0.42f, 0.68f, _e63);
    let _e68 = p;
    sr = smoothstep(0.3f, 0.56f, _e68);
    let _e71 = l;
    let _e72 = gl_from(_e71);
    let _e73 = l;
    let _e74 = gl_to(_e73);
    let _e75 = sl;
    L = mix(_e72, _e74, vec4(_e75));
    let _e79 = r;
    let _e80 = gl_from(_e79);
    let _e81 = r;
    let _e82 = gl_to(_e81);
    let _e83 = sr;
    R = mix(_e80, _e82, vec4(_e83));
    let _e87 = L;
    let _e90 = L;
    let _e92 = x_luma(_e90.xyz);
    let _e95 = look;
    red = mix(_e87.x, (1.1f * _e92), (0.9f * _e95));
    let _e99 = R;
    let _e101 = R;
    let _e103 = x_luma(_e101.xyz);
    let _e111 = look;
    cyan = mix(_e99.xyz, (vec3(_e103) * vec3<f32>(0f, 1f, 1.05f)), vec3((0.85f * _e111)));
    let _e116 = red;
    let _e117 = cyan;
    let _e119 = cyan;
    let _e121 = L;
    let _e123 = R;
    return vec4<f32>(_e116, _e117.y, _e119.z, mix(_e121.w, _e123.w, 0.5f));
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

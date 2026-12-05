// Tv Lost Signal: from the GL Transitions collection (https://gl-transitions.com),
// author mernking (gitlab.com/Godswork), licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e6 = p_1;
    return fract((sin(dot(_e6, vec2<f32>(127.1f, 311.7f))) * 43758.547f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var strength: f32;
    var tv: vec2<f32>;
    var fromColor: vec4<f32>;
    var toColor: vec4<f32>;
    var color: vec4<f32>;
    var lineY: f32;
    var noise: f32;
    var line: f32;
    var drift: f32;
    var shiftedFrom: vec4<f32>;
    var shiftedTo: vec4<f32>;
    var lineColor: vec4<f32>;
    var scan: f32;

    uv_1 = uv;
    let _e6 = gl_progress;
    p_2 = _e6;
    let _e8 = p_2;
    strength = sin((_e8 * 3.1415927f));
    let _e13 = uv_1;
    tv = _e13;
    let _e15 = tv;
    let _e16 = gl_from(_e15);
    fromColor = _e16;
    let _e18 = tv;
    let _e19 = gl_to(_e18);
    toColor = _e19;
    let _e21 = fromColor;
    let _e22 = toColor;
    let _e23 = p_2;
    color = mix(_e21, _e22, vec4(_e23));
    let _e27 = tv;
    lineY = floor((_e27.y * 120f));
    let _e33 = lineY;
    let _e34 = p_2;
    let _e38 = x_hash(vec2<f32>(_e33, (_e34 * 20f)));
    noise = _e38;
    let _e41 = noise;
    line = step(0.92f, _e41);
    let _e44 = tv;
    let _e48 = p_2;
    let _e55 = strength;
    drift = ((sin(((_e44.y * 30f) + (_e48 * 10f))) * 0.02f) * _e55);
    let _e58 = tv;
    let _e59 = drift;
    let _e63 = gl_from((_e58 + vec2<f32>(_e59, 0f)));
    shiftedFrom = _e63;
    let _e65 = tv;
    let _e66 = drift;
    let _e70 = gl_to((_e65 + vec2<f32>(_e66, 0f)));
    shiftedTo = _e70;
    let _e72 = shiftedFrom;
    let _e73 = shiftedTo;
    let _e74 = p_2;
    lineColor = mix(_e72, _e73, vec4(_e74));
    let _e78 = color;
    let _e79 = lineColor;
    let _e80 = line;
    let _e81 = strength;
    color = mix(_e78, _e79, vec4((_e80 * _e81)));
    let _e85 = tv;
    scan = (sin((_e85.y * 900f)) * 0.03f);
    let _e93 = color;
    let _e95 = color;
    let _e97 = scan;
    let _e98 = strength;
    let _e101 = (_e95.xyz - vec3((_e97 * _e98)));
    color.x = _e101.x;
    color.y = _e101.y;
    color.z = _e101.z;
    let _e108 = color;
    return _e108;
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

// Glitch Memories: from the GL Transitions collection (https://gl-transitions.com),
// author Gunnar Roth, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(p: vec2<f32>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var block: vec2<f32>;
    var uv_noise: vec2<f32>;
    var dist: vec2<f32>;
    var red: vec2<f32>;
    var green: vec2<f32>;
    var blue: vec2<f32>;
    var center: vec4<f32>;

    p_1 = p;
    let _e6 = p_1;
    block = floor((_e6.xy / vec2(16f)));
    let _e14 = block;
    uv_noise = (_e14 / vec2(64f));
    let _e20 = uv_noise;
    let _e21 = gl_progress;
    uv_noise = (_e20 + (floor((vec2(_e21) * vec2<f32>(1200f, 3500f))) / vec2(64f)));
    let _e33 = uv_noise;
    let _e41 = gl_progress;
    let _e46 = gl_progress;
    dist = ((((fract(_e33) - vec2(0.5f)) * 0.3f) * (1f - _e41)) * smoothstep(0f, 0.05f, _e46));
    let _e50 = p_1;
    let _e51 = dist;
    red = (_e50 + (_e51 * 0.2f));
    let _e56 = p_1;
    let _e57 = dist;
    green = (_e56 + (_e57 * 0.3f));
    let _e62 = p_1;
    let _e63 = dist;
    blue = (_e62 + (_e63 * 0.5f));
    let _e68 = green;
    let _e69 = gl_from(_e68);
    let _e70 = green;
    let _e71 = gl_to(_e70);
    let _e72 = gl_progress;
    center = mix(_e69, _e71, vec4(_e72));
    let _e76 = red;
    let _e77 = gl_from(_e76);
    let _e78 = red;
    let _e79 = gl_to(_e78);
    let _e80 = gl_progress;
    let _e84 = center;
    let _e86 = blue;
    let _e87 = gl_from(_e86);
    let _e88 = blue;
    let _e89 = gl_to(_e88);
    let _e90 = gl_progress;
    let _e94 = center;
    return vec4<f32>(mix(_e77, _e79, vec4(_e80)).x, _e84.y, mix(_e87, _e89, vec4(_e90)).z, _e94.w);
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

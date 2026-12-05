// Dreamy Zoom: from the GL Transitions collection (https://gl-transitions.com),
// author Zeh Fernando, licence MIT. Ported from GLSL to WGSL.
const x_rotation: f32 = 6f;
const x_scale: f32 = 1.2f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var local: f32;
    var phase: f32;
    var local_1: f32;
    var angleOffset: f32;
    var local_2: f32;
    var newScale: f32;
    var center: vec2<f32> = vec2<f32>(0f, 0f);
    var assumedCenter: vec2<f32> = vec2<f32>(0.5f, 0.5f);
    var p: vec2<f32>;
    var angle: f32;
    var dist: f32;
    var local_3: vec4<f32>;
    var c: vec4<f32>;
    var local_4: f32;

    uv_1 = uv;
    let _e8 = gl_progress;
    if (_e8 < 0.5f) {
        let _e11 = gl_progress;
        local = (_e11 * 2f);
    } else {
        let _e14 = gl_progress;
        local = ((_e14 - 0.5f) * 2f);
    }
    let _e20 = local;
    phase = _e20;
    let _e22 = gl_progress;
    if (_e22 < 0.5f) {
        let _e29 = phase;
        local_1 = mix(0f, 0.23561946f, _e29);
    } else {
        let _e36 = phase;
        local_1 = mix(-0.23561946f, 0f, _e36);
    }
    let _e39 = local_1;
    angleOffset = _e39;
    let _e41 = gl_progress;
    if (_e41 < 0.5f) {
        let _e45 = phase;
        local_2 = mix(1f, x_scale, _e45);
    } else {
        let _e48 = phase;
        local_2 = mix(x_scale, 1f, _e48);
    }
    let _e51 = local_2;
    newScale = _e51;
    let _e63 = uv_1;
    let _e69 = newScale;
    let _e72 = gl_ratio;
    p = (((_e63.xy - vec2<f32>(0.5f, 0.5f)) / vec2(_e69)) * vec2<f32>(_e72, 1f));
    let _e77 = p;
    let _e79 = p;
    let _e82 = angleOffset;
    angle = (atan2(_e77.y, _e79.x) + _e82);
    let _e85 = center;
    let _e86 = p;
    dist = distance(_e85, _e86);
    let _e90 = angle;
    let _e92 = dist;
    let _e94 = gl_ratio;
    p.x = (((cos(_e90) * _e92) / _e94) + 0.5f);
    let _e99 = angle;
    let _e101 = dist;
    p.y = ((sin(_e99) * _e101) + 0.5f);
    let _e105 = gl_progress;
    if (_e105 < 0.5f) {
        let _e108 = p;
        let _e109 = gl_from(_e108);
        local_3 = _e109;
    } else {
        let _e110 = p;
        let _e111 = gl_to(_e110);
        local_3 = _e111;
    }
    let _e113 = local_3;
    c = _e113;
    let _e115 = c;
    let _e117 = gl_progress;
    if (_e117 < 0.5f) {
        let _e122 = phase;
        local_4 = mix(0f, 1f, _e122);
    } else {
        let _e126 = phase;
        local_4 = mix(1f, 0f, _e126);
    }
    let _e129 = local_4;
    let _e131 = (_e115.xyz + vec3(_e129));
    let _e132 = c;
    return vec4<f32>(_e131.x, _e131.y, _e131.z, _e132.w);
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

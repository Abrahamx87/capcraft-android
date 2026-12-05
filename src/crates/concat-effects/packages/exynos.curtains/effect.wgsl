// Curtains: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_folds: f32 = 7f;
const x_shading: f32 = 0.7f;
const x_bunch: f32 = 0.12f;
const x_sway: f32 = 0.4f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var lag: f32;
    var p: f32;
    var open: f32;
    var edge: f32;
    var w: f32;
    var x: f32;
    var to: vec4<f32>;
    var shadow: f32;
    var t: f32;
    var n: f32;
    var a: f32;
    var f: f32;
    var gather: f32;
    var s: f32;
    var local: f32;
    var c: vec4<f32>;
    var local_1: f32;
    var slope: f32;
    var diffuse: f32;
    var crease: f32;
    var light: f32;

    uv_1 = uv;
    let _e12 = uv_1;
    lag = (x_sway * (1f - _e12.y));
    let _e17 = gl_progress;
    let _e19 = lag;
    let _e21 = gl_progress;
    p = (_e17 * (1f - (_e19 * (1f - _e21))));
    let _e27 = p;
    let _e28 = p;
    let _e29 = p;
    let _e33 = p;
    open = mix(_e27, ((_e28 * _e29) * (3f - (2f * _e33))), 0.75f);
    let _e42 = open;
    let _e44 = open;
    edge = ((-0.12f * _e42) * _e44);
    let _e48 = open;
    w = mix(0.5f, x_bunch, _e48);
    let _e51 = uv_1;
    let _e54 = uv_1;
    let _e58 = edge;
    x = (min(_e51.x, (1f - _e54.x)) - _e58);
    let _e61 = x;
    let _e62 = w;
    if (_e61 >= _e62) {
        {
            let _e64 = uv_1;
            let _e65 = gl_to(_e64);
            to = _e65;
            let _e68 = w;
            let _e69 = x;
            let _e75 = edge;
            let _e76 = w;
            shadow = ((0.4f * exp(((_e68 - _e69) * 25f))) * clamp(((_e75 + _e76) * 20f), 0f, 1f));
            let _e85 = to;
            let _e88 = shadow;
            let _e89 = open;
            let _e92 = (_e85.xyz * (1f - (_e88 * _e89)));
            let _e93 = to;
            return vec4<f32>(_e92.x, _e92.y, _e92.z, _e93.w);
        }
    }
    let _e99 = x;
    let _e100 = w;
    t = (_e99 / _e100);
    let _e104 = gl_ratio;
    n = max(1f, floor(((x_folds * min(_e104, 1f)) + 0.5f)));
    let _e116 = n;
    let _e118 = t;
    a = ((6.2831855f * _e116) * _e118);
    let _e123 = open;
    let _e126 = open;
    let _e130 = open;
    f = (1f - (((1f - _e123) * (1f - _e126)) * (1f - _e130)));
    let _e136 = f;
    gather = (0.92f * _e136);
    let _e140 = t;
    let _e141 = gather;
    let _e142 = a;
    let _e148 = n;
    s = (0.5f * (_e140 + ((_e141 * sin(_e142)) / (6.2831855f * _e148))));
    let _e154 = uv_1;
    if (_e154.x < 0.5f) {
        let _e158 = s;
        local = _e158;
    } else {
        let _e160 = s;
        local = (1f - _e160);
    }
    let _e163 = local;
    let _e164 = uv_1;
    let _e167 = gl_from(vec2<f32>(_e163, _e164.y));
    c = _e167;
    let _e170 = gather;
    let _e172 = a;
    let _e175 = uv_1;
    if (_e175.x < 0.5f) {
        local_1 = 1f;
    } else {
        local_1 = -1f;
    }
    let _e183 = local_1;
    slope = (((3f * _e170) * cos(_e172)) * _e183);
    let _e188 = slope;
    let _e193 = slope;
    let _e194 = slope;
    diffuse = ((1f + (0.5f * _e188)) / sqrt((1.25f * (1f + (_e193 * _e194)))));
    let _e203 = a;
    crease = (0.5f + (0.5f * sin(_e203)));
    let _e209 = diffuse;
    let _e212 = crease;
    let _e214 = crease;
    let _e218 = f;
    light = mix(1f, (_e209 * (1f - ((0.6f * _e212) * _e214))), (x_shading * _e218));
    let _e222 = c;
    let _e224 = light;
    let _e225 = (_e222.xyz * _e224);
    let _e226 = c;
    return vec4<f32>(_e225.x, _e225.y, _e225.z, _e226.w);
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

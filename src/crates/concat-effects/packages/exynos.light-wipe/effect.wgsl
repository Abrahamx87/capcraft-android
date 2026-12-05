// Light Wipe: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(1f, -0.35f);
const x_width: f32 = 0.04f;
const x_intensity: f32 = 1.2f;
const x_color: vec3<f32> = vec3<f32>(1f, 0.86f, 0.66f);
const x_TAPS: i32 = 12i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e13 = v_1;
    let _e15 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e13 - (floor((_e13 / _e15)) * _e15)))));
}

fn x_ease(t: f32) -> f32 {
    var t_1: f32;

    t_1 = t;
    let _e12 = t_1;
    let _e13 = t_1;
    let _e14 = t_1;
    let _e18 = t_1;
    return (0.5f * (_e12 + ((_e13 * _e14) * (3f - (2f * _e18)))));
}

fn x_frame(st: vec2<f32>, m: f32) -> vec4<f32> {
    var st_1: vec2<f32>;
    var m_1: f32;

    st_1 = st;
    m_1 = m;
    let _e13 = st_1;
    let _e14 = gl_from(_e13);
    let _e15 = st_1;
    let _e16 = gl_to(_e15);
    let _e17 = m_1;
    return mix(_e14, _e16, vec4(_e17));
}

fn x_highlight(c: vec4<f32>) -> vec3<f32> {
    var c_1: vec4<f32>;
    var lum: f32;

    c_1 = c;
    let _e11 = c_1;
    lum = dot(_e11.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e19 = c_1;
    let _e21 = c_1;
    let _e26 = lum;
    return ((_e19.xyz * _e21.w) * smoothstep(0.45f, 1f, _e26));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var local: vec2<f32>;
    var dir: vec2<f32>;
    var p: vec2<f32>;
    var e: f32;
    var w: f32 = 0.04f;
    var s: f32;
    var margin: f32;
    var pos: f32;
    var d: f32;
    var m_2: f32;
    var env: f32;
    var core: f32;
    var g: f32;
    var glint: f32;
    var halo: f32;
    var band: f32;
    var glow: f32;
    var c_2: vec4<f32>;
    var bloom: vec3<f32> = vec3(0f);
    var spread: f32;
    var i: i32 = 0i;
    var t_2: f32;
    var st_2: vec2<f32>;
    var dq: f32;
    var hue: vec3<f32>;
    var lum_1: f32;
    var light: vec3<f32>;
    var rgb: vec3<f32>;

    uv_1 = uv;
    if true {
        local = vec2<f32>(0.9438583f, -0.3303504f);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e29 = local;
    dir = _e29;
    let _e31 = uv_1;
    let _e35 = gl_ratio;
    p = ((_e31 - vec2(0.5f)) * vec2<f32>(_e35, 1f));
    let _e41 = dir;
    let _e44 = gl_ratio;
    let _e46 = dir;
    e = (0.5f * ((abs(_e41.x) * _e44) + abs(_e46.y)));
    let _e57 = w;
    s = (0.35f * _e57);
    let _e60 = s;
    let _e62 = w;
    margin = (_e60 + (2f * _e62));
    let _e66 = e;
    let _e68 = margin;
    let _e71 = e;
    let _e72 = margin;
    let _e75 = gl_progress;
    let _e76 = x_ease(_e75);
    pos = ((-(_e66) - _e68) + ((2f * (_e71 + _e72)) * _e76));
    let _e80 = p;
    let _e81 = dir;
    let _e83 = pos;
    d = (dot(_e80, _e81) - _e83);
    let _e87 = s;
    let _e89 = s;
    let _e90 = d;
    m_2 = (1f - smoothstep(-(_e87), _e89, _e90));
    let _e96 = gl_progress;
    let _e101 = gl_progress;
    env = (smoothstep(0f, 0.2f, _e96) * (1f - smoothstep(0.8f, 1f, _e101)));
    let _e106 = d;
    let _e108 = d;
    let _e110 = w;
    let _e111 = w;
    core = exp(((-(_e106) * _e108) / (_e110 * _e111)));
    let _e116 = d;
    let _e118 = w;
    let _e122 = w;
    g = ((_e116 + (2.2f * _e118)) / (0.3f * _e122));
    let _e127 = g;
    let _e129 = g;
    glint = (0.45f * exp((-(_e127) * _e129)));
    let _e135 = d;
    let _e139 = w;
    halo = (0.35f * exp((-(abs(_e135)) / (5f * _e139))));
    let _e145 = core;
    let _e146 = glint;
    let _e148 = halo;
    let _e150 = env;
    band = ((((_e145 + _e146) + _e148) * _e150) * x_intensity);
    let _e154 = core;
    let _e155 = glint;
    let _e157 = env;
    glow = (((_e154 + _e155) * _e157) * x_intensity);
    let _e161 = uv_1;
    let _e162 = m_2;
    let _e163 = x_frame(_e161, _e162);
    c_2 = _e163;
    let _e169 = w;
    spread = min((3f * _e169), 0.12f);
    loop {
        let _e176 = i;
        if !((_e176 < x_TAPS)) {
            break;
        }
        {
            let _e182 = i;
            t_2 = ((((f32(_e182) + 0.5f) / 12f) * 2f) - 1f);
            let _e194 = p;
            let _e195 = dir;
            let _e196 = t_2;
            let _e197 = spread;
            let _e201 = gl_ratio;
            let _e208 = x_mirror((((_e194 + (_e195 * (_e196 * _e197))) / vec2<f32>(_e201, 1f)) + vec2(0.5f)));
            st_2 = _e208;
            let _e210 = st_2;
            let _e214 = gl_ratio;
            let _e218 = dir;
            let _e220 = pos;
            dq = (dot(((_e210 - vec2(0.5f)) * vec2<f32>(_e214, 1f)), _e218) - _e220);
            let _e223 = bloom;
            let _e225 = t_2;
            let _e228 = st_2;
            let _e230 = s;
            let _e232 = s;
            let _e233 = dq;
            let _e236 = x_frame(_e228, (1f - smoothstep(-(_e230), _e232, _e233)));
            let _e237 = x_highlight(_e236);
            bloom = (_e223 + ((1f - abs(_e225)) * _e237));
        }
        continuing {
            let _e179 = i;
            i = (_e179 + 1i);
        }
    }
    let _e240 = bloom;
    bloom = (_e240 / vec3(6f));
    let _e249 = core;
    let _e250 = core;
    hue = mix(x_color, vec3(1f), vec3((_e249 * _e250)));
    let _e255 = c_2;
    lum_1 = dot(_e255.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e263 = hue;
    let _e264 = band;
    let _e268 = lum_1;
    let _e272 = hue;
    let _e273 = bloom;
    let _e275 = glow;
    let _e280 = hue;
    let _e281 = core;
    let _e283 = env;
    light = ((((_e263 * _e264) * (0.3f + (0.9f * _e268))) + (((_e272 * _e273) * _e275) * 4f)) + ((((_e280 * _e281) * _e283) * x_intensity) * 1.6f));
    let _e292 = c_2;
    let _e296 = light;
    rgb = (vec3(1f) - ((vec3(1f) - _e292.xyz) * exp(-(_e296))));
    let _e303 = rgb;
    let _e304 = c_2;
    return vec4<f32>(_e303.x, _e303.y, _e303.z, _e304.w);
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

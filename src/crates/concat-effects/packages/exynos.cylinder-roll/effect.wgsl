// Cylinder Roll: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_curvature: f32 = 0.8f;
const x_blur: f32 = 0.5f;
const x_shading: f32 = 0.6f;
const x_chroma: f32 = 0.5f;
const x_downward: bool = false;
const x_SAMPLES: i32 = 24i;
const x_MAX_ANGLE: f32 = 1.1f;
const x_DIST: f32 = 2.6f;
const x_ARC: f32 = 0.12f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(c: vec2<f32>) -> f32 {
    var c_1: vec2<f32>;
    var q: vec2<f32>;

    c_1 = c;
    let _e15 = c_1;
    q = fract((_e15 * vec2<f32>(0.1031f, 0.103f)));
    let _e22 = q;
    let _e23 = q;
    let _e24 = q;
    q = (_e22 + vec2(dot(_e23, (_e24.yx + vec2(33.33f)))));
    let _e32 = q;
    let _e34 = q;
    let _e37 = q;
    return fract(((_e32.x + _e34.y) * _e37.x));
}

fn x_fold(v: f32) -> f32 {
    var v_1: f32;

    v_1 = v;
    let _e17 = v_1;
    return (1f - abs((1f - (_e17 - (floor((_e17 / 2f)) * 2f)))));
}

fn x_strip(x: f32, v_2: f32) -> vec4<f32> {
    var x_1: f32;
    var v_3: f32;
    var local: bool;
    var local_1: f32;

    x_1 = x;
    v_3 = v_2;
    if x_downward {
        let _e17 = v_3;
        local = (_e17 > 1f);
    } else {
        let _e20 = v_3;
        local = (_e20 < 0f);
    }
    let _e24 = local;
    if _e24 {
        {
            let _e25 = x_1;
            if x_downward {
                let _e26 = v_3;
                local_1 = (_e26 - 1f);
            } else {
                let _e29 = v_3;
                local_1 = (_e29 + 1f);
            }
            let _e33 = local_1;
            let _e34 = x_fold(_e33);
            let _e36 = gl_to(vec2<f32>(_e25, _e34));
            return _e36;
        }
    }
    let _e37 = x_1;
    let _e38 = v_3;
    let _e39 = x_fold(_e38);
    let _e41 = gl_from(vec2<f32>(_e37, _e39));
    return _e41;
}

fn x_angleAt(c_2: f32) -> f32 {
    var c_3: f32;

    c_3 = c_2;
    let _e15 = c_3;
    c_3 = clamp(_e15, -0.40833336f, 0.40833336f);
    let _e34 = c_3;
    let _e37 = c_3;
    let _e38 = c_3;
    let _e44 = c_3;
    return (asin(((_e34 * x_DIST) / sqrt((1f + (_e37 * _e38))))) - atan(_e44));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var h: f32;
    var e: f32;
    var local_2: f32;
    var roll: f32;
    var h3_: f32;
    var peak: f32;
    var local_3: f32;
    var bend: f32;
    var phi: f32;
    var arcK: f32;
    var edgeY: f32;
    var n: vec2<f32>;
    var xr: f32;
    var yn: f32;
    var theta: f32;
    var thetaCorner: f32;
    var width: f32;
    var zoom: f32;
    var x_2: f32;
    var facing: f32;
    var light: f32;
    var local_4: f32;
    var v_4: f32;
    var len: f32;
    var split: f32;
    var jitter: f32;
    var color: vec3<f32> = vec3(0f);
    var weight: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var i: i32 = 0i;
    var t: f32;
    var img: vec4<f32>;
    var w: vec3<f32>;

    uv_1 = uv;
    let _e15 = gl_progress;
    p = _e15;
    let _e19 = p;
    h = (1f - abs(((2f * _e19) - 1f)));
    let _e27 = h;
    let _e31 = h;
    let _e33 = h;
    e = ((0.5f * _e27) * (0.1f + ((0.9f * _e31) * _e33)));
    let _e38 = p;
    if (_e38 < 0.5f) {
        let _e41 = e;
        local_2 = _e41;
    } else {
        let _e43 = e;
        local_2 = (1f - _e43);
    }
    let _e46 = local_2;
    roll = _e46;
    let _e48 = h;
    let _e49 = h;
    let _e51 = h;
    h3_ = ((_e48 * _e49) * _e51);
    let _e54 = h3_;
    let _e55 = h3_;
    peak = (_e54 * _e55);
    let _e58 = p;
    if (_e58 < 0.5f) {
        let _e61 = h;
        let _e63 = h;
        local_3 = (_e61 * (2f - _e63));
    } else {
        let _e66 = h;
        let _e67 = h;
        let _e71 = h;
        local_3 = ((_e66 * _e67) * (3f - (2f * _e71)));
    }
    let _e76 = local_3;
    bend = (x_curvature * _e76);
    let _e79 = bend;
    phi = ((x_MAX_ANGLE * _e79) + 0.0001f);
    let _e84 = bend;
    arcK = (x_ARC * _e84);
    let _e87 = phi;
    let _e89 = phi;
    edgeY = (sin(_e87) / (x_DIST - cos(_e89)));
    let _e95 = uv_1;
    n = ((2f * _e95) - vec2(1f));
    let _e101 = n;
    let _e103 = gl_ratio;
    xr = (_e101.x * _e103);
    let _e106 = n;
    let _e109 = arcK;
    let _e110 = xr;
    let _e112 = xr;
    yn = (_e106.y * (1f + ((_e109 * _e110) * _e112)));
    let _e117 = yn;
    let _e118 = edgeY;
    let _e120 = x_angleAt((_e117 * _e118));
    theta = _e120;
    let _e123 = arcK;
    let _e124 = gl_ratio;
    let _e126 = gl_ratio;
    let _e129 = edgeY;
    let _e131 = x_angleAt(((1f + ((_e123 * _e124) * _e126)) * _e129));
    thetaCorner = _e131;
    let _e136 = theta;
    width = (1.5999999f / (x_DIST - cos(_e136)));
    let _e141 = thetaCorner;
    zoom = ((x_DIST - cos(_e141)) / 1.5999999f);
    let _e151 = n;
    let _e154 = zoom;
    let _e155 = width;
    x_2 = (0.5f + ((0.5f * _e151.x) / (_e154 * _e155)));
    let _e160 = theta;
    let _e173 = theta;
    facing = (((x_DIST * cos(_e160)) - 1f) / sqrt((7.7599993f - (5.2f * cos(_e173)))));
    let _e181 = facing;
    light = mix(1f, clamp(_e181, 0f, 1f), x_shading);
    let _e188 = theta;
    let _e189 = phi;
    if x_downward {
        let _e194 = roll;
        local_4 = _e194;
    } else {
        let _e195 = roll;
        local_4 = -(_e195);
    }
    let _e198 = local_4;
    v_4 = ((0.5f * ((_e188 / _e189) + 1f)) + _e198);
    let _e204 = peak;
    len = (0.25f * _e204);
    let _e207 = peak;
    split = (x_chroma * _e207);
    let _e210 = uv_1;
    let _e213 = x_hash((_e210 * 1000f));
    jitter = _e213;
    loop {
        let _e225 = i;
        if !((_e225 < x_SAMPLES)) {
            break;
        }
        {
            let _e231 = i;
            let _e233 = jitter;
            t = (((f32(_e231) + _e233) / 24f) - 0.5f);
            let _e241 = x_2;
            let _e242 = v_4;
            let _e243 = t;
            let _e244 = len;
            let _e247 = x_strip(_e241, (_e242 + (_e243 * _e244)));
            img = _e247;
            let _e251 = split;
            let _e253 = t;
            let _e261 = split;
            let _e263 = t;
            w = vec3<f32>(max((1f - ((4f * _e251) * _e253)), 0f), 1f, max((1f + ((4f * _e261) * _e263)), 0f));
            let _e270 = color;
            let _e271 = img;
            let _e273 = img;
            let _e276 = w;
            color = (_e270 + ((_e271.xyz * _e273.w) * _e276));
            let _e279 = weight;
            let _e280 = img;
            let _e282 = w;
            weight = (_e279 + (_e280.w * _e282));
            let _e285 = alpha;
            let _e286 = img;
            alpha = (_e285 + _e286.w);
        }
        continuing {
            let _e228 = i;
            i = (_e228 + 1i);
        }
    }
    let _e289 = color;
    let _e290 = weight;
    color = (_e289 / max(_e290, vec3(0.00001f)));
    let _e295 = color;
    let _e296 = light;
    let _e297 = (_e295 * _e296);
    let _e298 = alpha;
    return vec4<f32>(_e297.x, _e297.y, _e297.z, (_e298 / 24f));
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

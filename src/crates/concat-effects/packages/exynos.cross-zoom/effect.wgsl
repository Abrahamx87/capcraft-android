// Cross Zoom: from the GL Transitions collection (https://gl-transitions.com),
// author rectalogic, licence MIT. Ported from GLSL to WGSL.
const x_strength_1: f32 = 0.4f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_Linear_ease(begin: f32, change: f32, duration: f32, time: f32) -> f32 {
    var begin_1: f32;
    var change_1: f32;
    var duration_1: f32;
    var time_1: f32;

    begin_1 = begin;
    change_1 = change;
    duration_1 = duration;
    time_1 = time;
    let _e14 = change_1;
    let _e15 = time_1;
    let _e17 = duration_1;
    let _e19 = begin_1;
    return (((_e14 * _e15) / _e17) + _e19);
}

fn x_Exponential_easeInOut(begin_2: f32, change_2: f32, duration_2: f32, time_2: f32) -> f32 {
    var begin_3: f32;
    var change_3: f32;
    var duration_3: f32;
    var time_3: f32;

    begin_3 = begin_2;
    change_3 = change_2;
    duration_3 = duration_2;
    time_3 = time_2;
    let _e14 = time_3;
    if (_e14 == 0f) {
        let _e17 = begin_3;
        return _e17;
    } else {
        let _e18 = time_3;
        let _e19 = duration_3;
        if (_e18 == _e19) {
            let _e21 = begin_3;
            let _e22 = change_3;
            return (_e21 + _e22);
        }
    }
    let _e24 = time_3;
    let _e25 = duration_3;
    time_3 = (_e24 / (_e25 / 2f));
    let _e29 = time_3;
    if (_e29 < 1f) {
        let _e32 = change_3;
        let _e37 = time_3;
        let _e43 = begin_3;
        return (((_e32 / 2f) * pow(2f, (10f * (_e37 - 1f)))) + _e43);
    }
    let _e45 = change_3;
    let _e51 = time_3;
    let _e60 = begin_3;
    return (((_e45 / 2f) * (-(pow(2f, (-10f * (_e51 - 1f)))) + 2f)) + _e60);
}

fn x_Sinusoidal_easeInOut(begin_4: f32, change_4: f32, duration_4: f32, time_4: f32) -> f32 {
    var begin_5: f32;
    var change_5: f32;
    var duration_5: f32;
    var time_5: f32;

    begin_5 = begin_4;
    change_5 = change_4;
    duration_5 = duration_4;
    time_5 = time_4;
    let _e14 = change_5;
    let _e18 = time_5;
    let _e20 = duration_5;
    let _e26 = begin_5;
    return (((-(_e14) / 2f) * (cos(((x_PI * _e18) / _e20)) - 1f)) + _e26);
}

fn x_rand(co: vec2<f32>) -> f32 {
    var co_1: vec2<f32>;

    co_1 = co;
    let _e8 = co_1;
    return fract((sin(dot(_e8.xy, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn x_crossFade(uv: vec2<f32>, dissolve: f32) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var dissolve_1: f32;

    uv_1 = uv;
    dissolve_1 = dissolve;
    let _e10 = uv_1;
    let _e11 = gl_from(_e10);
    let _e12 = uv_1;
    let _e13 = gl_to(_e12);
    let _e14 = dissolve_1;
    return mix(_e11, _e13, vec4(_e14));
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var texCoord: vec2<f32>;
    var center: vec2<f32>;
    var dissolve_2: f32;
    var x_strength: f32;
    var color: vec4<f32> = vec4(0f);
    var total: f32 = 0f;
    var toCenter: vec2<f32>;
    var offset: f32;
    var t: f32 = 0f;
    var percent: f32;
    var weight: f32;

    uv_3 = uv_2;
    let _e8 = uv_3;
    texCoord = (_e8.xy / vec2(1f));
    let _e18 = gl_progress;
    let _e19 = x_Linear_ease(0.25f, 0.5f, 1f, _e18);
    center = vec2<f32>(_e19, 0.5f);
    let _e26 = gl_progress;
    let _e27 = x_Exponential_easeInOut(0f, 1f, 1f, _e26);
    dissolve_2 = _e27;
    let _e31 = gl_progress;
    let _e32 = x_Sinusoidal_easeInOut(0f, x_strength_1, 0.5f, _e31);
    x_strength = _e32;
    let _e39 = center;
    let _e40 = texCoord;
    toCenter = (_e39 - _e40);
    let _e43 = uv_3;
    let _e44 = x_rand(_e43);
    offset = _e44;
    loop {
        let _e48 = t;
        if !((_e48 <= 40f)) {
            break;
        }
        {
            let _e55 = t;
            let _e56 = offset;
            percent = ((_e55 + _e56) / 40f);
            let _e62 = percent;
            let _e63 = percent;
            let _e64 = percent;
            weight = (4f * (_e62 - (_e63 * _e64)));
            let _e69 = color;
            let _e70 = texCoord;
            let _e71 = toCenter;
            let _e72 = percent;
            let _e74 = x_strength;
            let _e77 = dissolve_2;
            let _e78 = x_crossFade((_e70 + ((_e71 * _e72) * _e74)), _e77);
            let _e79 = weight;
            color = (_e69 + (_e78 * _e79));
            let _e82 = total;
            let _e83 = weight;
            total = (_e82 + _e83);
        }
        continuing {
            let _e52 = t;
            t = (_e52 + 1f);
        }
    }
    let _e85 = color;
    let _e86 = total;
    return (_e85 / vec4(_e86));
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

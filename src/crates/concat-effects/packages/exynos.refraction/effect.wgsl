// Refraction: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 0.15f;
const x_scale: f32 = 2.5f;
const x_dispersion: f32 = 0.5f;
const x_brightness: f32 = 1f;
const x_TAPS: i32 = 7i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_surface(q: vec2<f32>, t: f32) -> f32 {
    var q_1: vec2<f32>;
    var t_1: f32;
    var h: f32;

    q_1 = q;
    t_1 = t;
    let _e13 = q_1;
    let _e16 = q_1;
    let _e20 = t_1;
    let _e25 = q_1;
    let _e29 = t_1;
    q_1 = (_e13 + (0.45f * vec2<f32>(sin(((1.3f * _e16.y) + (0.9f * _e20))), sin(((1.1f * _e25.x) - (1.2f * _e29))))));
    let _e36 = q_1;
    let _e39 = t_1;
    let _e44 = q_1;
    let _e48 = t_1;
    h = (sin((_e36.x + (0.6f * _e39))) * sin(((1.2f * _e44.y) - (0.8f * _e48))));
    let _e54 = h;
    let _e56 = q_1;
    let _e63 = t_1;
    h = (_e54 + (0.5f * sin((dot(_e56, vec2<f32>(1.6f, -1.2f)) + (1.4f * _e63)))));
    let _e69 = h;
    let _e71 = q_1;
    let _e78 = t_1;
    let _e83 = q_1;
    h = (_e69 + (0.3f * sin(((dot(_e71, vec2<f32>(-1.1f, 2.9f)) - (1.9f * _e78)) + (1.7f * sin((0.9f * _e83.x)))))));
    let _e92 = h;
    let _e94 = q_1;
    let _e100 = t_1;
    h = (_e92 + (0.15f * sin((dot(_e94, vec2<f32>(4.3f, 3.1f)) + (2.6f * _e100)))));
    let _e106 = h;
    return _e106;
}

fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e11 = v_1;
    v3_ = fract((vec3<f32>(_e11.xyx) * 0.1031f));
    let _e18 = v3_;
    let _e19 = v3_;
    let _e20 = v3_;
    v3_ = (_e18 + vec3(dot(_e19, (_e20.yzx + vec3(33.33f)))));
    let _e28 = v3_;
    let _e30 = v3_;
    let _e33 = v3_;
    return fract(((_e28.x + _e30.y) * _e33.z));
}

fn x_mirror(v_2: vec2<f32>) -> vec2<f32> {
    var v_3: vec2<f32>;

    v_3 = v_2;
    let _e13 = v_3;
    let _e15 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e13 - (floor((_e13 / _e15)) * _e15)))));
}

fn x_spectrum(w: f32) -> vec3<f32> {
    var w_1: f32;
    var c: vec3<f32>;

    w_1 = w;
    let _e14 = w_1;
    let _e20 = w_1;
    let _e26 = w_1;
    let _e36 = w_1;
    c = vec3<f32>(((1f - smoothstep(0f, 0.55f, _e14)) + (0.35f * smoothstep(0.75f, 1f, _e20))), (1f - (abs(((2f * _e26) - 1f)) * 1.2f)), smoothstep(0.45f, 1f, _e36));
    let _e40 = c;
    return clamp(_e40, vec3(0f), vec3(1f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var h_1: f32;
    var amount: f32;
    var q_2: vec2<f32>;
    var t_2: f32;
    var e: f32 = 0.01f;
    var slope: vec2<f32>;
    var offset: vec2<f32>;
    var wave: f32;
    var m: f32;
    var color: vec3<f32> = vec3(0f);
    var weights: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var jitter: f32;
    var i: i32 = 0i;
    var w_2: f32;
    var wj: f32;
    var st: vec2<f32>;
    var c_1: vec4<f32>;
    var s: vec3<f32>;
    var flare: f32;

    uv_1 = uv;
    let _e11 = gl_progress;
    p = _e11;
    let _e15 = p;
    h_1 = (1f - abs(((2f * _e15) - 1f)));
    let _e22 = h_1;
    let _e23 = h_1;
    let _e26 = h_1;
    amount = ((_e22 * _e23) * (2f - _e26));
    let _e30 = uv_1;
    let _e34 = gl_ratio;
    q_2 = (((_e30 - vec2(0.5f)) * vec2<f32>(_e34, 1f)) * x_scale);
    let _e41 = p;
    t_2 = (3f * _e41);
    let _e46 = q_2;
    let _e47 = e;
    let _e51 = t_2;
    let _e52 = x_surface((_e46 + vec2<f32>(_e47, 0f)), _e51);
    let _e53 = q_2;
    let _e54 = e;
    let _e58 = t_2;
    let _e59 = x_surface((_e53 - vec2<f32>(_e54, 0f)), _e58);
    let _e61 = q_2;
    let _e63 = e;
    let _e66 = t_2;
    let _e67 = x_surface((_e61 + vec2<f32>(0f, _e63)), _e66);
    let _e68 = q_2;
    let _e70 = e;
    let _e73 = t_2;
    let _e74 = x_surface((_e68 - vec2<f32>(0f, _e70)), _e73);
    let _e78 = e;
    slope = (vec2<f32>((_e52 - _e59), (_e67 - _e74)) / vec2((2f * _e78)));
    let _e83 = slope;
    let _e85 = amount;
    offset = (((_e83 * x_strength) * _e85) / vec2(2.5f));
    let _e92 = q_2;
    let _e93 = t_2;
    let _e94 = x_surface(_e92, _e93);
    wave = clamp((0.5f * _e94), -1f, 1f);
    let _e104 = p;
    let _e108 = wave;
    m = smoothstep(-0.015f, 0.015f, ((_e104 - 0.5f) + (0.1f * _e108)));
    let _e121 = uv_1;
    let _e122 = gl_ratio;
    let _e128 = x_hash12_(((_e121 * vec2<f32>(_e122, 1f)) * 1000f));
    jitter = (_e128 - 0.5f);
    loop {
        let _e134 = i;
        if !((_e134 < x_TAPS)) {
            break;
        }
        {
            let _e140 = i;
            w_2 = (f32(_e140) / 6f);
            let _e148 = i;
            let _e150 = jitter;
            wj = ((f32(_e148) + _e150) / 6f);
            let _e158 = uv_1;
            let _e159 = offset;
            let _e161 = wj;
            let _e170 = x_mirror((_e158 + (_e159 * (1f + ((x_dispersion * (_e161 - 0.5f)) * 1.6f)))));
            st = _e170;
            let _e172 = st;
            let _e173 = gl_from(_e172);
            let _e174 = st;
            let _e175 = gl_to(_e174);
            let _e176 = m;
            c_1 = mix(_e173, _e175, vec4(_e176));
            let _e180 = w_2;
            let _e181 = x_spectrum(_e180);
            s = _e181;
            let _e183 = color;
            let _e184 = s;
            let _e185 = c_1;
            let _e188 = c_1;
            color = (_e183 + ((_e184 * _e185.xyz) * _e188.w));
            let _e192 = weights;
            let _e193 = s;
            weights = (_e192 + _e193);
            let _e195 = alpha;
            let _e196 = c_1;
            alpha = (_e195 + _e196.w);
        }
        continuing {
            let _e137 = i;
            i = (_e137 + 1i);
        }
    }
    let _e199 = alpha;
    alpha = (_e199 / 7f);
    let _e203 = color;
    let _e204 = weights;
    let _e206 = alpha;
    color = ((_e203 / _e204) / vec3(max(_e206, 0.00001f)));
    let _e214 = h_1;
    flare = (2f * pow(_e214, 8f));
    let _e219 = color;
    let _e221 = flare;
    let _e225 = flare;
    let _e226 = color;
    color = ((_e219 * (1f + _e221)) / (vec3(1f) + (_e225 * _e226)));
    let _e231 = color;
    let _e233 = flare;
    let _e235 = color;
    color = (_e231 + vec3(((0.1f * _e233) * dot(_e235, vec3(0.3333f)))));
    let _e242 = color;
    let _e247 = clamp(_e242, vec3(0f), vec3(1f));
    let _e248 = alpha;
    return vec4<f32>(_e247.x, _e247.y, _e247.z, _e248);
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

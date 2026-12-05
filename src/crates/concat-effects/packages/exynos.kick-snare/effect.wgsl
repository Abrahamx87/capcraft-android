// Kick Snare: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_punch: f32 = 0.16f;
const x_spread: f32 = 0.07f;
const x_TAPS: i32 = 14i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e11 = v_1;
    let _e13 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e11 - (floor((_e11 / _e13)) * _e13)))));
}

fn x_pm(c: vec4<f32>) -> vec4<f32> {
    var c_1: vec4<f32>;

    c_1 = c;
    let _e9 = c_1;
    let _e11 = c_1;
    let _e13 = (_e9.xyz * _e11.w);
    let _e14 = c_1;
    return vec4<f32>(_e13.x, _e13.y, _e13.z, _e14.w);
}

fn x_beat(t: f32) -> f32 {
    var t_1: f32;
    var local: f32;

    t_1 = t;
    let _e9 = t_1;
    if (_e9 < 0f) {
        local = 0f;
    } else {
        let _e13 = t_1;
        let _e17 = t_1;
        local = ((_e13 * 22.2f) * exp((1f - (_e17 * 22f))));
    }
    let _e24 = local;
    return _e24;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: vec2<f32>;
    var low: f32;
    var high: f32;
    var kick: f32;
    var snare: f32;
    var split: f32;
    var pl: vec2<f32>;
    var ph: vec2<f32>;
    var r: vec2<f32>;
    var jit: f32;
    var gain: f32;
    var base: vec4<f32> = vec4(0f);
    var i: i32 = 0i;
    var f: f32;
    var a: f32;
    var d: vec2<f32>;
    var turn: f32;
    var l: f32;
    var h: f32;
    var local_1: vec4<f32>;

    uv_1 = uv;
    let _e9 = uv_1;
    p = (_e9 - vec2(0.5f));
    let _e16 = gl_progress;
    low = smoothstep(0.2f, 0.28f, _e16);
    let _e21 = gl_progress;
    high = smoothstep(0.6f, 0.68f, _e21);
    let _e24 = gl_progress;
    let _e27 = x_beat((_e24 - 0.2f));
    kick = _e27;
    let _e29 = gl_progress;
    let _e32 = x_beat((_e29 - 0.6f));
    let _e36 = gl_progress;
    snare = (_e32 * (1f - smoothstep(0.8f, 1f, _e36)));
    let _e43 = gl_progress;
    let _e48 = gl_progress;
    split = (smoothstep(0.02f, 0.24f, _e43) * (1f - smoothstep(0.6f, 0.95f, _e48)));
    let _e53 = p;
    let _e55 = kick;
    pl = ((_e53 * (1f - (x_punch * _e55))) + vec2(0.5f));
    let _e63 = p;
    let _e66 = split;
    let _e69 = snare;
    ph = ((_e63 * ((1f - (0.1f * _e66)) - (x_punch * _e69))) + vec2(0.5f));
    let _e77 = split;
    let _e79 = gl_ratio;
    r = (vec2((x_spread * _e77)) / vec2<f32>(_e79, 1f));
    let _e86 = uv_1;
    let _e87 = gl_ratio;
    jit = fract((52.982918f * fract(dot(floor((((_e86 * vec2<f32>(_e87, 1f)) * 1080f) + vec2(0.283f))), vec2<f32>(0.06711056f, 0.00583715f)))));
    let _e107 = split;
    gain = (1f + (0.6f * _e107));
    loop {
        let _e116 = i;
        if !((_e116 < x_TAPS)) {
            break;
        }
        {
            let _e122 = i;
            f = f32(_e122);
            let _e125 = f;
            let _e129 = jit;
            a = ((_e125 * 2.4f) + (0.9f * _e129));
            let _e133 = f;
            let _e134 = jit;
            let _e140 = a;
            let _e142 = a;
            let _e146 = r;
            d = ((sqrt(((_e133 + _e134) / 14f)) * vec2<f32>(cos(_e140), sin(_e142))) * _e146);
            let _e149 = f;
            let _e151 = (_e149 * 5f);
            turn = (_e151 - (floor((_e151 / 14f)) * 14f));
            let _e159 = low;
            let _e163 = turn;
            l = clamp(((_e159 * 14f) - _e163), 0f, 1f);
            let _e169 = high;
            let _e173 = turn;
            let _e178 = gain;
            h = (clamp(((_e169 * 14f) - _e173), 0f, 1f) * _e178);
            let _e181 = l;
            if (_e181 < 1f) {
                let _e184 = base;
                let _e186 = l;
                let _e188 = pl;
                let _e189 = d;
                let _e191 = x_mirror((_e188 + _e189));
                let _e192 = gl_from(_e191);
                let _e193 = x_pm(_e192);
                base = (_e184 + ((1f - _e186) * _e193));
            }
            let _e196 = l;
            if (_e196 > 0f) {
                let _e199 = base;
                let _e200 = l;
                let _e201 = pl;
                let _e202 = d;
                let _e204 = x_mirror((_e201 + _e202));
                let _e205 = gl_to(_e204);
                let _e206 = x_pm(_e205);
                base = (_e199 + (_e200 * _e206));
            }
            let _e209 = h;
            let _e210 = gain;
            if (_e209 < _e210) {
                let _e212 = base;
                let _e213 = gain;
                let _e214 = h;
                let _e216 = ph;
                let _e217 = d;
                let _e219 = x_mirror((_e216 + _e217));
                let _e220 = gl_from(_e219);
                let _e221 = x_pm(_e220);
                base = (_e212 - ((_e213 - _e214) * _e221));
            }
            let _e224 = h;
            if (_e224 > 0f) {
                let _e227 = base;
                let _e228 = h;
                let _e229 = ph;
                let _e230 = d;
                let _e232 = x_mirror((_e229 + _e230));
                let _e233 = gl_to(_e232);
                let _e234 = x_pm(_e233);
                base = (_e227 - (_e228 * _e234));
            }
        }
        continuing {
            let _e119 = i;
            i = (_e119 + 1i);
        }
    }
    let _e237 = base;
    base = (_e237 / vec4(14f));
    let _e242 = base;
    let _e243 = gain;
    let _e244 = ph;
    let _e245 = x_mirror(_e244);
    let _e246 = gl_from(_e245);
    let _e247 = x_pm(_e246);
    let _e248 = ph;
    let _e249 = x_mirror(_e248);
    let _e250 = gl_to(_e249);
    let _e251 = x_pm(_e250);
    let _e252 = high;
    base = (_e242 + (_e243 * mix(_e247, _e251, vec4(_e252))));
    let _e257 = base;
    let _e259 = base;
    let _e263 = kick;
    let _e264 = snare;
    let _e268 = (_e259.xyz * (1f + (0.3f * (_e263 + _e264))));
    base.x = _e268.x;
    base.y = _e268.y;
    base.z = _e268.z;
    let _e275 = base;
    base = clamp(_e275, vec4(0f), vec4(1f));
    let _e281 = base;
    if (_e281.w > 0f) {
        let _e285 = base;
        let _e287 = base;
        let _e293 = min((_e285.xyz / vec3(_e287.w)), vec3(1f));
        let _e294 = base;
        local_1 = vec4<f32>(_e293.x, _e293.y, _e293.z, _e294.w);
    } else {
        local_1 = vec4(0f);
    }
    let _e303 = local_1;
    return _e303;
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

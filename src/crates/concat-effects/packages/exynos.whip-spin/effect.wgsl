// Whip Spin: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_turns: f32 = 1f;
const x_blur: f32 = 0.5f;
const x_chroma: f32 = 0.6f;
const x_zoom: f32 = 0.25f;
const x_PI: f32 = 3.1415927f;
const x_SAMPLES: i32 = 24i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e12 = p_1;
    p3_ = fract((vec3<f32>(_e12.xyx) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e22 = p3_;
    let _e23 = p3_;
    let _e24 = p3_;
    p3_ = (_e22 + vec3(dot(_e23, (_e24.yzx + vec3(33.33f)))));
    let _e32 = p3_;
    let _e34 = p3_;
    let _e37 = p3_;
    return fract(((_e32.x + _e34.y) * _e37.z));
}

fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;
    var m: vec2<f32>;

    v_1 = v;
    let _e12 = v_1;
    let _e14 = vec2(2f);
    m = (_e12 - (floor((_e12 / _e14)) * _e14));
    let _e20 = m;
    let _e22 = m;
    let _e26 = m;
    return mix(_e20, (vec2(2f) - _e22), step(vec2(1f), _e26));
}

fn x_rollAngle(t: f32) -> f32 {
    var t_1: f32;
    var halfTurn: f32 = 3.1415927f;
    var x: f32;
    var x_1: f32;

    t_1 = t;
    let _e16 = t_1;
    if (_e16 < 0.5f) {
        {
            let _e20 = t_1;
            x = (2f * _e20);
            let _e23 = halfTurn;
            let _e24 = x;
            let _e26 = x;
            let _e28 = x;
            return (((_e23 * _e24) * _e26) * _e28);
        }
    }
    let _e32 = t_1;
    x_1 = (2f - (2f * _e32));
    let _e36 = halfTurn;
    let _e38 = x_1;
    let _e40 = x_1;
    let _e42 = x_1;
    return (((-(_e36) * _e38) * _e40) * _e42);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var h: f32;
    var shutter: f32;
    var scale: f32;
    var q: vec2<f32>;
    var jitter: f32;
    var color: vec3<f32> = vec3(0f);
    var weight: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var i: i32 = 0i;
    var s: f32;
    var t_2: f32;
    var a: f32;
    var c: f32;
    var sn: f32;
    var r: vec2<f32>;
    var suv: vec2<f32>;
    var local: vec4<f32>;
    var col: vec4<f32>;
    var w: vec3<f32>;

    uv_1 = uv;
    let _e12 = gl_progress;
    p_2 = _e12;
    let _e16 = p_2;
    h = (1f - abs(((2f * _e16) - 1f)));
    let _e26 = h;
    shutter = (0.05f * _e26);
    let _e30 = h;
    let _e32 = h;
    let _e34 = h;
    scale = (1f + (((x_zoom * _e30) * _e32) * _e34));
    let _e38 = uv_1;
    let _e42 = gl_ratio;
    q = ((_e38 - vec2(0.5f)) * vec2<f32>(_e42, 1f));
    let _e47 = uv_1;
    let _e48 = gl_ratio;
    let _e54 = x_hash(((_e47 * vec2<f32>(_e48, 1f)) * 731f));
    jitter = _e54;
    loop {
        let _e66 = i;
        if !((_e66 < x_SAMPLES)) {
            break;
        }
        {
            let _e72 = i;
            let _e74 = jitter;
            s = (((f32(_e72) + _e74) / 24f) - 0.5f);
            let _e82 = p_2;
            let _e83 = s;
            let _e84 = shutter;
            t_2 = clamp((_e82 + (_e83 * _e84)), 0f, 1f);
            let _e91 = t_2;
            let _e92 = x_rollAngle(_e91);
            a = _e92;
            let _e94 = a;
            c = cos(_e94);
            let _e97 = a;
            sn = sin(_e97);
            let _e100 = c;
            let _e101 = q;
            let _e104 = sn;
            let _e105 = q;
            let _e109 = sn;
            let _e111 = q;
            let _e114 = c;
            let _e115 = q;
            let _e120 = scale;
            r = (vec2<f32>(((_e100 * _e101.x) + (_e104 * _e105.y)), ((-(_e109) * _e111.x) + (_e114 * _e115.y))) / vec2(_e120));
            let _e124 = r;
            let _e125 = gl_ratio;
            let _e132 = x_mirror(((_e124 / vec2<f32>(_e125, 1f)) + vec2(0.5f)));
            suv = _e132;
            let _e134 = t_2;
            if (_e134 < 0.5f) {
                let _e137 = suv;
                let _e138 = gl_from(_e137);
                local = _e138;
            } else {
                let _e139 = suv;
                let _e140 = gl_to(_e139);
                local = _e140;
            }
            let _e142 = local;
            col = _e142;
            let _e148 = s;
            let _e156 = s;
            w = max(vec3<f32>((1f - (2.4f * _e148)), 1f, (1f + (2.4f * _e156))), vec3(0f));
            let _e164 = color;
            let _e165 = col;
            let _e167 = col;
            let _e170 = w;
            color = (_e164 + ((_e165.xyz * _e167.w) * _e170));
            let _e173 = weight;
            let _e174 = col;
            let _e176 = w;
            weight = (_e173 + (_e174.w * _e176));
            let _e179 = alpha;
            let _e180 = col;
            alpha = (_e179 + _e180.w);
        }
        continuing {
            let _e69 = i;
            i = (_e69 + 1i);
        }
    }
    let _e183 = color;
    let _e184 = weight;
    let _e188 = (_e183 / max(_e184, vec3(0.00001f)));
    let _e189 = alpha;
    return vec4<f32>(_e188.x, _e188.y, _e188.z, (_e189 / 24f));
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

// Whip Tilt: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_down: bool = false;
const x_blur: f32 = 0.5f;
const x_chroma: f32 = 0.5f;
const x_perspective: f32 = 0.7f;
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

fn x_tilt(t: f32) -> f32 {
    var t_1: f32;
    var h: f32;
    var e: f32;
    var local: f32;

    t_1 = t;
    let _e14 = t_1;
    h = (1f - abs(((2f * _e14) - 1f)));
    let _e22 = h;
    let _e24 = h;
    let _e26 = h;
    let _e28 = h;
    e = ((((0.5f * _e22) * _e24) * _e26) * _e28);
    let _e31 = t_1;
    if (_e31 < 0.5f) {
        let _e34 = e;
        local = _e34;
    } else {
        let _e36 = e;
        local = (1f - _e36);
    }
    let _e39 = local;
    return _e39;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var h_1: f32;
    var shutter: f32;
    var halfFov: f32;
    var dist: f32;
    var q: vec2<f32>;
    var jitter: f32;
    var color: vec3<f32> = vec3(0f);
    var weight: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var i: i32 = 0i;
    var s: f32;
    var t_2: f32;
    var a: f32;
    var r: vec2<f32>;
    var c0_: f32;
    var s0_: f32;
    var d0_: vec2<f32>;
    var b: f32;
    var c1_: f32;
    var s1_: f32;
    var d1_: vec2<f32>;
    var incoming: bool;
    var local_1: vec2<f32>;
    var d: vec2<f32>;
    var hit: vec2<f32>;
    var suv: vec2<f32>;
    var local_2: vec4<f32>;
    var col: vec4<f32>;
    var w: vec3<f32>;

    uv_1 = uv;
    let _e12 = gl_progress;
    p_2 = _e12;
    let _e16 = p_2;
    h_1 = (1f - abs(((2f * _e16) - 1f)));
    let _e26 = h_1;
    let _e28 = h_1;
    shutter = ((0.125f * _e26) * _e28);
    halfFov = ((mix(15f, 45f, x_perspective) * x_PI) / 180f);
    let _e40 = halfFov;
    dist = (0.5f / tan(_e40));
    let _e44 = uv_1;
    let _e48 = gl_ratio;
    q = ((_e44 - vec2(0.5f)) * vec2<f32>(_e48, 1f));
    if x_down {
        let _e54 = q;
        q.y = -(_e54.y);
    }
    let _e57 = uv_1;
    let _e58 = gl_ratio;
    let _e64 = x_hash(((_e57 * vec2<f32>(_e58, 1f)) * 731f));
    jitter = _e64;
    loop {
        let _e76 = i;
        if !((_e76 < x_SAMPLES)) {
            break;
        }
        {
            let _e82 = i;
            let _e84 = jitter;
            s = (((f32(_e82) + _e84) / 24f) - 0.5f);
            let _e92 = p_2;
            let _e93 = s;
            let _e94 = shutter;
            t_2 = clamp((_e92 + (_e93 * _e94)), 0f, 1f);
            let _e102 = halfFov;
            let _e104 = t_2;
            let _e105 = x_tilt(_e104);
            a = ((2f * _e102) * _e105);
            let _e108 = q;
            let _e109 = halfFov;
            let _e112 = halfFov;
            let _e113 = a;
            r = ((_e108 * cos(_e109)) / vec2(cos((_e112 - _e113))));
            let _e119 = a;
            c0_ = cos(_e119);
            let _e122 = a;
            s0_ = sin(_e122);
            let _e125 = r;
            let _e127 = c0_;
            let _e129 = dist;
            let _e130 = s0_;
            let _e133 = dist;
            let _e134 = c0_;
            let _e136 = r;
            let _e138 = s0_;
            d0_ = vec2<f32>(((_e125.y * _e127) + (_e129 * _e130)), ((_e133 * _e134) - (_e136.y * _e138)));
            let _e143 = a;
            let _e145 = halfFov;
            b = (_e143 - (2f * _e145));
            let _e149 = b;
            c1_ = cos(_e149);
            let _e152 = b;
            s1_ = sin(_e152);
            let _e155 = r;
            let _e157 = c1_;
            let _e159 = dist;
            let _e160 = s1_;
            let _e163 = dist;
            let _e164 = c1_;
            let _e166 = r;
            let _e168 = s1_;
            d1_ = vec2<f32>(((_e155.y * _e157) + (_e159 * _e160)), ((_e163 * _e164) - (_e166.y * _e168)));
            let _e173 = d1_;
            let _e175 = d0_;
            incoming = (_e173.y > _e175.y);
            let _e179 = incoming;
            if _e179 {
                let _e180 = d1_;
                local_1 = _e180;
            } else {
                let _e181 = d0_;
                local_1 = _e181;
            }
            let _e183 = local_1;
            d = _e183;
            let _e185 = dist;
            let _e186 = d;
            let _e189 = r;
            let _e191 = d;
            hit = ((_e185 / _e186.y) * vec2<f32>(_e189.x, _e191.x));
            if x_down {
                let _e197 = hit;
                hit.y = -(_e197.y);
            }
            let _e200 = hit;
            let _e201 = gl_ratio;
            let _e208 = x_mirror(((_e200 / vec2<f32>(_e201, 1f)) + vec2(0.5f)));
            suv = _e208;
            let _e210 = incoming;
            if _e210 {
                let _e211 = suv;
                let _e212 = gl_to(_e211);
                local_2 = _e212;
            } else {
                let _e213 = suv;
                let _e214 = gl_from(_e213);
                local_2 = _e214;
            }
            let _e216 = local_2;
            col = _e216;
            let _e222 = s;
            let _e230 = s;
            w = max(vec3<f32>((1f - (2f * _e222)), 1f, (1f + (2f * _e230))), vec3(0f));
            let _e238 = color;
            let _e239 = col;
            let _e241 = col;
            let _e244 = w;
            color = (_e238 + ((_e239.xyz * _e241.w) * _e244));
            let _e247 = weight;
            let _e248 = col;
            let _e250 = w;
            weight = (_e247 + (_e248.w * _e250));
            let _e253 = alpha;
            let _e254 = col;
            alpha = (_e253 + _e254.w);
        }
        continuing {
            let _e79 = i;
            i = (_e79 + 1i);
        }
    }
    let _e257 = color;
    let _e258 = weight;
    let _e262 = (_e257 / max(_e258, vec3(0.00001f)));
    let _e263 = alpha;
    return vec4<f32>(_e262.x, _e262.y, _e262.z, (_e263 / 24f));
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

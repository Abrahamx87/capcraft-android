// Lens Push: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(-1f, 0f);
const x_strength: f32 = 0.7f;
const x_fringe: f32 = 0.5f;
const x_blur: f32 = 0.35f;
const x_SAMPLES: i32 = 24i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e11 = p_1;
    p3_ = fract((vec3<f32>(_e11.xyx) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e21 = p3_;
    let _e22 = p3_;
    let _e23 = p3_;
    p3_ = (_e21 + vec3(dot(_e22, (_e23.yzx + vec3(33.33f)))));
    let _e31 = p3_;
    let _e33 = p3_;
    let _e36 = p3_;
    return fract(((_e31.x + _e33.y) * _e36.z));
}

fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e13 = v_1;
    let _e15 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e13 - (floor((_e13 / _e15)) * _e15)))));
}

fn x_strip(q: vec2<f32>, d: vec2<f32>) -> vec4<f32> {
    var q_1: vec2<f32>;
    var d_1: vec2<f32>;

    q_1 = q;
    d_1 = d;
    let _e13 = q_1;
    let _e17 = q_1;
    let _e22 = q_1;
    let _e27 = q_1;
    if ((((_e13.x >= 0f) && (_e17.x <= 1f)) && (_e22.y >= 0f)) && (_e27.y <= 1f)) {
        {
            let _e32 = q_1;
            let _e33 = gl_from(_e32);
            return _e33;
        }
    }
    let _e34 = q_1;
    let _e35 = d_1;
    let _e37 = x_mirror((_e34 + _e35));
    let _e38 = gl_to(_e37);
    return _e38;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var ad: vec2<f32> = vec2<f32>(1f, 0f);
    var d_2: vec2<f32>;
    var p_2: f32;
    var pos: f32;
    var speed: f32;
    var len: f32;
    var h: f32;
    var hs: f32;
    var k: f32;
    var ca: f32;
    var aspect: vec2<f32>;
    var r: f32;
    var r2_: f32;
    var jitter: f32;
    var col: vec3<f32> = vec3(0f);
    var wsum: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var i: i32 = 0i;
    var t: f32;
    var w: vec3<f32>;
    var q_2: vec2<f32>;
    var b: f32;
    var c: vec4<f32>;

    uv_1 = uv;
    let _e27 = ad;
    let _e29 = ad;
    let _e33 = ad;
    d_2 = (vec2<f32>(-1f, 0f) * step(vec2((0.4142f * max(_e27.x, _e29.y))), _e33));
    let _e38 = d_2;
    let _e39 = d_2;
    if (dot(_e38, _e39) == 0f) {
        d_2 = vec2<f32>(-1f, 0f);
    }
    let _e47 = gl_progress;
    p_2 = _e47;
    let _e49 = p_2;
    let _e50 = p_2;
    let _e52 = p_2;
    let _e54 = p_2;
    let _e55 = p_2;
    pos = (((_e49 * _e50) * _e52) * ((_e54 * ((_e55 * 6f) - 15f)) + 10f));
    let _e66 = p_2;
    let _e68 = p_2;
    let _e71 = p_2;
    let _e75 = p_2;
    speed = (((((30f * _e66) * _e68) * (1f - _e71)) * (1f - _e75)) / 1.875f);
    let _e87 = speed;
    len = (0.0875f * _e87);
    let _e92 = p_2;
    h = (1f - abs(((2f * _e92) - 1f)));
    let _e99 = h;
    let _e100 = h;
    let _e104 = h;
    hs = ((_e99 * _e100) * (3f - (2f * _e104)));
    let _e115 = hs;
    k = (0.525f * _e115);
    let _e124 = hs;
    ca = (0.03f * _e124);
    let _e127 = gl_ratio;
    aspect = vec2<f32>(_e127, 1f);
    let _e131 = uv_1;
    let _e135 = aspect;
    let _e139 = aspect;
    r = (length(((_e131 - vec2(0.5f)) * _e135)) / length((0.5f * _e139)));
    let _e144 = r;
    let _e145 = r;
    r2_ = (_e144 * _e145);
    let _e148 = uv_1;
    let _e149 = aspect;
    let _e153 = x_hash(((_e148 * _e149) * 731f));
    jitter = _e153;
    loop {
        let _e165 = i;
        if !((_e165 < x_SAMPLES)) {
            break;
        }
        {
            let _e171 = i;
            t = ((f32(_e171) + 0.5f) / 24f);
            let _e179 = t;
            let _e182 = t;
            let _e189 = t;
            w = vec3<f32>(_e179, (1f - abs(((2f * _e182) - 1f))), (1f - _e189));
            let _e194 = uv_1;
            let _e199 = k;
            let _e201 = k;
            let _e202 = r2_;
            let _e207 = ca;
            let _e209 = t;
            let _e212 = r2_;
            q_2 = (vec2(0.5f) + (((_e194 - vec2(0.5f)) * ((1f - _e199) + (_e201 * _e202))) * (1f - ((_e207 * (1f - _e209)) * _e212))));
            let _e219 = i;
            let _e223 = jitter;
            b = (fract((((f32(_e219) * 7f) + _e223) / 24f)) - 0.5f);
            let _e232 = q_2;
            let _e233 = d_2;
            let _e234 = pos;
            let _e235 = len;
            let _e236 = b;
            let _e244 = d_2;
            let _e245 = x_strip((_e232 - (_e233 * clamp((_e234 + (_e235 * _e236)), 0f, 1f))), _e244);
            c = _e245;
            let _e247 = col;
            let _e248 = w;
            let _e249 = c;
            let _e252 = c;
            col = (_e247 + ((_e248 * _e249.xyz) * _e252.w));
            let _e256 = wsum;
            let _e257 = w;
            let _e258 = c;
            wsum = (_e256 + (_e257 * _e258.w));
            let _e262 = alpha;
            let _e263 = c;
            alpha = (_e262 + _e263.w);
        }
        continuing {
            let _e168 = i;
            i = (_e168 + 1i);
        }
    }
    let _e266 = col;
    let _e267 = wsum;
    col = (_e266 / max(_e267, vec3(0.00001f)));
    let _e272 = col;
    let _e275 = k;
    let _e277 = r2_;
    col = (_e272 * (1f - ((0.45f * _e275) * _e277)));
    let _e281 = col;
    let _e282 = alpha;
    return vec4<f32>(_e281.x, _e281.y, _e281.z, (_e282 / 24f));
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

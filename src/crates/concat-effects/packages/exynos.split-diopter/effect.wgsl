// Split Diopter: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_blurStrength: f32 = 0.026f;
const x_seamWidth: f32 = 0.06f;
const x_angle: f32 = 0.12f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_bokehFrom(uv: vec2<f32>, radius: f32) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var radius_1: f32;
    var acc: vec4<f32>;
    var aspect: vec2<f32>;
    var i: i32 = 0i;
    var a: f32;
    var r: f32;
    var offset: vec2<f32>;

    uv_1 = uv;
    radius_1 = radius;
    let _e12 = uv_1;
    let _e13 = gl_from(_e12);
    acc = _e13;
    let _e16 = gl_ratio;
    aspect = vec2<f32>((1f / _e16), 1f);
    loop {
        let _e23 = i;
        if !((_e23 < 8i)) {
            break;
        }
        {
            let _e30 = i;
            a = (f32(_e30) * 2.3999631f);
            let _e35 = i;
            let _e42 = radius_1;
            r = (sqrt(((f32(_e35) + 1f) / 8f)) * _e42);
            let _e45 = a;
            let _e47 = a;
            let _e50 = r;
            let _e52 = aspect;
            offset = ((vec2<f32>(cos(_e45), sin(_e47)) * _e50) * _e52);
            let _e55 = acc;
            let _e56 = uv_1;
            let _e57 = offset;
            let _e64 = gl_from(clamp((_e56 + _e57), vec2(0f), vec2(1f)));
            acc = (_e55 + _e64);
        }
        continuing {
            let _e27 = i;
            i = (_e27 + 1i);
        }
    }
    let _e66 = acc;
    return (_e66 / vec4(9f));
}

fn x_bokehTo(uv_2: vec2<f32>, radius_2: f32) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var radius_3: f32;
    var acc_1: vec4<f32>;
    var aspect_1: vec2<f32>;
    var i_1: i32 = 0i;
    var a_1: f32;
    var r_1: f32;
    var offset_1: vec2<f32>;

    uv_3 = uv_2;
    radius_3 = radius_2;
    let _e12 = uv_3;
    let _e13 = gl_to(_e12);
    acc_1 = _e13;
    let _e16 = gl_ratio;
    aspect_1 = vec2<f32>((1f / _e16), 1f);
    loop {
        let _e23 = i_1;
        if !((_e23 < 8i)) {
            break;
        }
        {
            let _e30 = i_1;
            a_1 = (f32(_e30) * 2.3999631f);
            let _e35 = i_1;
            let _e42 = radius_3;
            r_1 = (sqrt(((f32(_e35) + 1f) / 8f)) * _e42);
            let _e45 = a_1;
            let _e47 = a_1;
            let _e50 = r_1;
            let _e52 = aspect_1;
            offset_1 = ((vec2<f32>(cos(_e45), sin(_e47)) * _e50) * _e52);
            let _e55 = acc_1;
            let _e56 = uv_3;
            let _e57 = offset_1;
            let _e64 = gl_to(clamp((_e56 + _e57), vec2(0f), vec2(1f)));
            acc_1 = (_e55 + _e64);
        }
        continuing {
            let _e27 = i_1;
            i_1 = (_e27 + 1i);
        }
    }
    let _e66 = acc_1;
    return (_e66 / vec4(9f));
}

fn gl_transition(uv_4: vec2<f32>) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var env: f32;
    var dir: vec2<f32> = vec2<f32>(0.99280864f, 0.119712204f);
    var proj: f32;
    var margin: f32 = 0.31f;
    var seamPos: f32;
    var d: f32;
    var sNorm: f32;
    var seamBand: f32;
    var refractShift: vec2<f32>;
    var refractedUV: vec2<f32>;
    var fromBlur: f32;
    var toBlur: f32;
    var fromCol: vec4<f32>;
    var toCol: vec4<f32>;
    var chromaOffset: vec2<f32>;
    var toR: f32;
    var toB: f32;
    var sideMix: f32;
    var result: vec4<f32>;
    var hNorm: f32;
    var shNorm: f32;
    var glassHighlight: f32;
    var glassShadow: f32;

    uv_5 = uv_4;
    let _e10 = gl_progress;
    env = sin((_e10 * x_PI));
    let _e20 = uv_5;
    let _e24 = dir;
    proj = (dot((_e20 - vec2(0.5f)), _e24) + 0.5f);
    let _e33 = margin;
    let _e36 = margin;
    let _e38 = gl_progress;
    seamPos = mix(-(_e33), (1f + _e36), _e38);
    let _e41 = proj;
    let _e42 = seamPos;
    d = (_e41 - _e42);
    let _e45 = d;
    sNorm = (_e45 / 0.044999998f);
    let _e53 = sNorm;
    let _e55 = sNorm;
    seamBand = exp((-(_e53) * _e55));
    let _e59 = dir;
    let _e60 = d;
    let _e66 = seamBand;
    let _e70 = env;
    refractShift = ((((_e59 * (_e60 / 0.06f)) * _e66) * 0.018f) * _e70);
    let _e73 = uv_5;
    let _e74 = refractShift;
    refractedUV = clamp((_e73 + _e74), vec2(0f), vec2(1f));
    let _e84 = gl_progress;
    let _e94 = d;
    fromBlur = ((x_blurStrength * smoothstep(0f, 0.28f, _e84)) * (0.45f + (0.55f * smoothstep(-0.06f, 0.14999999f, _e94))));
    let _e103 = env;
    let _e105 = seamBand;
    toBlur = ((0.0169f * _e103) * _e105);
    let _e108 = refractedUV;
    let _e109 = fromBlur;
    let _e110 = x_bokehFrom(_e108, _e109);
    fromCol = _e110;
    let _e112 = refractedUV;
    let _e113 = toBlur;
    let _e114 = x_bokehTo(_e112, _e113);
    toCol = _e114;
    let _e116 = dir;
    let _e117 = seamBand;
    let _e121 = env;
    chromaOffset = (((_e116 * _e117) * 0.005f) * _e121);
    let _e124 = refractedUV;
    let _e125 = chromaOffset;
    let _e132 = gl_to(clamp((_e124 + _e125), vec2(0f), vec2(1f)));
    toR = _e132.x;
    let _e135 = refractedUV;
    let _e136 = chromaOffset;
    let _e143 = gl_to(clamp((_e135 - _e136), vec2(0f), vec2(1f)));
    toB = _e143.z;
    let _e147 = toCol;
    let _e149 = toR;
    let _e150 = seamBand;
    let _e153 = env;
    toCol.x = mix(_e147.x, _e149, ((_e150 * 0.55f) * _e153));
    let _e157 = toCol;
    let _e159 = toB;
    let _e160 = seamBand;
    let _e163 = env;
    toCol.z = mix(_e157.z, _e159, ((_e160 * 0.55f) * _e163));
    let _e168 = d;
    sideMix = smoothstep(x_seamWidth, -0.06f, _e168);
    let _e171 = fromCol;
    let _e172 = toCol;
    let _e173 = sideMix;
    result = mix(_e171, _e172, vec4(_e173));
    let _e177 = d;
    hNorm = ((_e177 - 0.0072f) / 0.0168f);
    let _e189 = d;
    shNorm = ((_e189 + 0.0108f) / 0.021f);
    let _e201 = hNorm;
    let _e203 = hNorm;
    let _e208 = env;
    glassHighlight = ((exp((-(_e201) * _e203)) * 0.16f) * _e208);
    let _e211 = shNorm;
    let _e213 = shNorm;
    let _e218 = env;
    glassShadow = ((exp((-(_e211) * _e213)) * 0.1f) * _e218);
    let _e221 = result;
    let _e223 = result;
    let _e226 = glassShadow;
    let _e233 = glassHighlight;
    let _e235 = result;
    let _e238 = ((_e223.xyz * (1f - _e226)) + ((vec3<f32>(0.96f, 0.98f, 1f) * _e233) * _e235.w));
    result.x = _e238.x;
    result.y = _e238.y;
    result.z = _e238.z;
    let _e245 = result;
    return _e245;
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

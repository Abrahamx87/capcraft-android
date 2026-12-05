// Slit Scan: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_ribbonWidth: f32 = 0.24f;
const x_slitGlow: f32 = 0.75f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var pad: f32 = 0.06f;
    var slitX: f32;
    var trailX: f32;
    var inRibbon: f32;
    var aheadMask: f32;
    var behindMask: f32;
    var ribbonMask: f32;
    var scanWave: f32;
    var fromSampleX: f32;
    var toSampleX: f32;
    var fromCol: vec4<f32>;
    var toCol: vec4<f32>;
    var chromaShift: f32;
    var fromR: f32;
    var fromB: f32;
    var ribbonMix: f32;
    var ribbonCol: vec4<f32>;
    var result: vec4<f32>;
    var bDist: f32;
    var hDist: f32;
    var beam: f32;
    var halo: f32;
    var glowEnv: f32;
    var slitLight: vec3<f32>;

    uv_1 = uv;
    let _e11 = pad;
    let _e16 = pad;
    let _e18 = gl_progress;
    slitX = mix(-(_e11), (1.24f + _e16), _e18);
    let _e21 = slitX;
    trailX = (_e21 - x_ribbonWidth);
    let _e24 = uv_1;
    let _e26 = trailX;
    inRibbon = clamp(((_e24.x - _e26) / 0.24f), 0f, 1f);
    let _e36 = slitX;
    let _e39 = slitX;
    let _e42 = uv_1;
    aheadMask = smoothstep((_e36 - 0.004f), (_e39 + 0.004f), _e42.x);
    let _e46 = trailX;
    let _e49 = trailX;
    let _e52 = uv_1;
    behindMask = smoothstep((_e46 + 0.004f), (_e49 - 0.004f), _e52.x);
    let _e57 = aheadMask;
    let _e59 = behindMask;
    ribbonMask = clamp(((1f - _e57) - _e59), 0f, 1f);
    let _e65 = uv_1;
    let _e69 = gl_progress;
    let _e76 = ribbonMask;
    scanWave = ((sin(((_e65.y * 28f) + (_e69 * 10f))) * 0.004f) * _e76);
    let _e79 = uv_1;
    let _e81 = slitX;
    let _e82 = scanWave;
    let _e87 = ribbonMask;
    fromSampleX = mix(_e79.x, clamp((_e81 + _e82), 0f, 1f), (_e87 * 0.92f));
    let _e92 = uv_1;
    let _e94 = trailX;
    let _e95 = scanWave;
    let _e100 = ribbonMask;
    toSampleX = mix(_e92.x, clamp((_e94 - _e95), 0f, 1f), (_e100 * 0.85f));
    let _e105 = fromSampleX;
    let _e106 = uv_1;
    let _e109 = gl_from(vec2<f32>(_e105, _e106.y));
    fromCol = _e109;
    let _e111 = toSampleX;
    let _e112 = uv_1;
    let _e115 = gl_to(vec2<f32>(_e111, _e112.y));
    toCol = _e115;
    let _e118 = ribbonMask;
    let _e120 = inRibbon;
    chromaShift = ((0.006f * _e118) * sin((_e120 * x_PI)));
    let _e125 = fromSampleX;
    let _e126 = chromaShift;
    let _e131 = uv_1;
    let _e134 = gl_from(vec2<f32>(clamp((_e125 + _e126), 0f, 1f), _e131.y));
    fromR = _e134.x;
    let _e137 = fromSampleX;
    let _e138 = chromaShift;
    let _e143 = uv_1;
    let _e146 = gl_from(vec2<f32>(clamp((_e137 - _e138), 0f, 1f), _e143.y));
    fromB = _e146.z;
    let _e150 = fromCol;
    let _e152 = fromR;
    fromCol.x = mix(_e150.x, _e152, 0.65f);
    let _e156 = fromCol;
    let _e158 = fromB;
    fromCol.z = mix(_e156.z, _e158, 0.65f);
    let _e163 = inRibbon;
    ribbonMix = smoothstep(0.72f, 0.12f, _e163);
    let _e166 = fromCol;
    let _e167 = toCol;
    let _e168 = ribbonMix;
    ribbonCol = mix(_e166, _e167, vec4(_e168));
    let _e172 = fromCol;
    let _e173 = aheadMask;
    let _e175 = toCol;
    let _e176 = behindMask;
    let _e179 = ribbonCol;
    let _e180 = ribbonMask;
    result = (((_e172 * _e173) + (_e175 * _e176)) + (_e179 * _e180));
    let _e184 = uv_1;
    let _e186 = slitX;
    bDist = ((_e184.x - _e186) / 0.014f);
    let _e191 = uv_1;
    let _e193 = slitX;
    hDist = ((_e191.x - _e193) / 0.055f);
    let _e198 = bDist;
    let _e200 = bDist;
    beam = exp((-(_e198) * _e200));
    let _e204 = hDist;
    let _e206 = hDist;
    halo = (exp((-(_e204) * _e206)) * 0.35f);
    let _e214 = gl_progress;
    let _e218 = gl_progress;
    glowEnv = (smoothstep(0f, 0.05f, _e214) * smoothstep(1f, 0.95f, _e218));
    let _e226 = beam;
    let _e227 = halo;
    let _e231 = glowEnv;
    slitLight = (((vec3<f32>(1f, 0.96f, 0.88f) * (_e226 + _e227)) * x_slitGlow) * _e231);
    let _e234 = result;
    let _e236 = result;
    let _e238 = slitLight;
    let _e239 = result;
    let _e242 = (_e236.xyz + (_e238 * _e239.w));
    result.x = _e242.x;
    result.y = _e242.y;
    result.z = _e242.z;
    let _e249 = result;
    return _e249;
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

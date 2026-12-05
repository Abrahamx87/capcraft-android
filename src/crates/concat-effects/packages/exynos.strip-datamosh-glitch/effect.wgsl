// Strip Datamosh Glitch: from the GL Transitions collection (https://gl-transitions.com),
// author bread, licence MIT. Ported from GLSL to WGSL.
const x_strength: f32 = 1f;
const x_horizontalBars: f32 = 42f;
const x_verticalSlits: f32 = 18f;
const x_tear: f32 = 0.18f;
const x_chroma: f32 = 0.032f;
const x_residue: f32 = 0.62f;
const x_noiseAmount: f32 = 0.16f;
const x_scanAmount: f32 = 0.13f;
const x_flashAmount: f32 = 0.2f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(n: f32) -> f32 {
    var n_1: f32;

    n_1 = n;
    let _e16 = n_1;
    return fract((sin(_e16) * 43758.547f));
}

fn x_hash_1(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e16 = p_1;
    return fract((sin(dot(_e16, vec2<f32>(127.1f, 311.7f))) * 43758.547f));
}

fn x_sat(v: f32) -> f32 {
    var v_1: f32;

    v_1 = v;
    let _e16 = v_1;
    return clamp(_e16, 0f, 1f);
}

fn x_burst() -> f32 {
    let _e15 = gl_progress;
    return (pow(max(0f, sin((_e15 * x_PI))), 0.42f) * x_strength);
}

fn x_safeUv(uv: vec2<f32>) -> vec2<f32> {
    var uv_1: vec2<f32>;

    uv_1 = uv;
    let _e16 = uv_1;
    return clamp(_e16, vec2(0f), vec2(1f));
}

fn x_stripeY(uv_2: vec2<f32>, density: f32, seed: f32, minWidth: f32, maxWidth: f32) -> f32 {
    var uv_3: vec2<f32>;
    var density_1: f32;
    var seed_1: f32;
    var minWidth_1: f32;
    var maxWidth_1: f32;
    var y: f32;
    var id: f32;
    var f: f32;
    var c: f32;
    var w: f32;

    uv_3 = uv_2;
    density_1 = density;
    seed_1 = seed;
    minWidth_1 = minWidth;
    maxWidth_1 = maxWidth;
    let _e24 = uv_3;
    let _e26 = density_1;
    let _e28 = seed_1;
    y = ((_e24.y * _e26) + (_e28 * 0.137f));
    let _e33 = y;
    id = floor(_e33);
    let _e36 = y;
    f = fract(_e36);
    let _e39 = id;
    let _e40 = seed_1;
    let _e42 = x_hash_1(vec2<f32>(_e39, _e40));
    c = _e42;
    let _e44 = minWidth_1;
    let _e45 = maxWidth_1;
    let _e46 = id;
    let _e49 = seed_1;
    let _e53 = x_hash_1(vec2<f32>((_e46 + 9.17f), (_e49 + 2.31f)));
    w = mix(_e44, _e45, _e53);
    let _e57 = w;
    let _e58 = w;
    let _e61 = f;
    let _e62 = c;
    return (1f - smoothstep(_e57, (_e58 + 0.018f), abs((_e61 - _e62))));
}

fn x_stripeX(uv_4: vec2<f32>, density_2: f32, seed_2: f32, minWidth_2: f32, maxWidth_2: f32) -> f32 {
    var uv_5: vec2<f32>;
    var density_3: f32;
    var seed_3: f32;
    var minWidth_3: f32;
    var maxWidth_3: f32;
    var x: f32;
    var id_1: f32;
    var f_1: f32;
    var c_1: f32;
    var w_1: f32;

    uv_5 = uv_4;
    density_3 = density_2;
    seed_3 = seed_2;
    minWidth_3 = minWidth_2;
    maxWidth_3 = maxWidth_2;
    let _e24 = uv_5;
    let _e26 = density_3;
    let _e28 = seed_3;
    x = ((_e24.x * _e26) + (_e28 * 0.091f));
    let _e33 = x;
    id_1 = floor(_e33);
    let _e36 = x;
    f_1 = fract(_e36);
    let _e39 = id_1;
    let _e40 = seed_3;
    let _e44 = x_hash_1(vec2<f32>(_e39, (_e40 + 41f)));
    c_1 = _e44;
    let _e46 = minWidth_3;
    let _e47 = maxWidth_3;
    let _e48 = id_1;
    let _e51 = seed_3;
    let _e55 = x_hash_1(vec2<f32>((_e48 + 4.7f), (_e51 + 8.9f)));
    w_1 = mix(_e46, _e47, _e55);
    let _e59 = w_1;
    let _e60 = w_1;
    let _e63 = f_1;
    let _e64 = c_1;
    return (1f - smoothstep(_e59, (_e60 + 0.012f), abs((_e63 - _e64))));
}

fn x_brokenGate(uv_6: vec2<f32>, row: f32, rnd: f32, frame: f32) -> f32 {
    var uv_7: vec2<f32>;
    var row_1: f32;
    var rnd_1: f32;
    var frame_1: f32;
    var segs: f32;
    var seg: f32;

    uv_7 = uv_6;
    row_1 = row;
    rnd_1 = rnd;
    frame_1 = frame;
    let _e24 = row_1;
    let _e25 = frame_1;
    let _e29 = x_hash_1(vec2<f32>(_e24, (_e25 + 44f)));
    segs = mix(1f, 9f, _e29);
    let _e32 = uv_7;
    let _e34 = segs;
    seg = floor((_e32.x * _e34));
    let _e39 = seg;
    let _e40 = row_1;
    let _e41 = frame_1;
    let _e45 = rnd_1;
    let _e48 = x_hash_1(vec2<f32>(_e39, ((_e40 + (_e41 * 3f)) + _e45)));
    return step(0.16f, _e48);
}

fn x_horizontalMask(uv_8: vec2<f32>, frame_2: f32) -> f32 {
    var uv_9: vec2<f32>;
    var frame_3: f32;
    var r1_: f32;
    var r2_: f32;
    var r3_: f32;
    var thick: f32;
    var mid: f32;
    var hair: f32;

    uv_9 = uv_8;
    frame_3 = frame_2;
    let _e18 = uv_9;
    let _e20 = frame_3;
    let _e21 = x_hash(_e20);
    r1_ = floor((((_e18.y + (_e21 * 0.031f)) * x_horizontalBars) * 0.38f));
    let _e30 = uv_9;
    let _e32 = frame_3;
    let _e35 = x_hash((_e32 + 2f));
    r2_ = floor(((_e30.y + (_e35 * 0.013f)) * x_horizontalBars));
    let _e42 = uv_9;
    let _e44 = frame_3;
    let _e47 = x_hash((_e44 + 7f));
    r3_ = floor((((_e42.y + (_e47 * 0.006f)) * x_horizontalBars) * 3.4f));
    let _e56 = uv_9;
    let _e60 = frame_3;
    let _e65 = x_stripeY(_e56, 15.96f, (_e60 + 1f), 0.035f, 0.22f);
    thick = _e65;
    let _e67 = uv_9;
    let _e68 = frame_3;
    let _e73 = x_stripeY(_e67, x_horizontalBars, (_e68 + 4f), 0.014f, 0.11f);
    mid = _e73;
    let _e75 = uv_9;
    let _e79 = frame_3;
    let _e84 = x_stripeY(_e75, 142.8f, (_e79 + 9f), 0.004f, 0.035f);
    hair = _e84;
    let _e86 = thick;
    let _e88 = r1_;
    let _e89 = frame_3;
    let _e93 = x_hash_1(vec2<f32>(_e88, (_e89 + 10f)));
    thick = (_e86 * step(0.42f, _e93));
    let _e96 = mid;
    let _e98 = r2_;
    let _e99 = frame_3;
    let _e103 = x_hash_1(vec2<f32>(_e98, (_e99 + 20f)));
    mid = (_e96 * step(0.48f, _e103));
    let _e106 = hair;
    let _e108 = r3_;
    let _e109 = frame_3;
    let _e113 = x_hash_1(vec2<f32>(_e108, (_e109 + 30f)));
    hair = (_e106 * step(0.62f, _e113));
    let _e116 = thick;
    let _e117 = uv_9;
    let _e118 = r1_;
    let _e119 = r1_;
    let _e120 = frame_3;
    let _e122 = x_hash_1(vec2<f32>(_e119, _e120));
    let _e123 = frame_3;
    let _e124 = x_brokenGate(_e117, _e118, _e122, _e123);
    thick = (_e116 * _e124);
    let _e126 = mid;
    let _e127 = uv_9;
    let _e128 = r2_;
    let _e129 = r2_;
    let _e130 = frame_3;
    let _e132 = x_hash_1(vec2<f32>(_e129, _e130));
    let _e133 = frame_3;
    let _e136 = x_brokenGate(_e127, _e128, _e132, (_e133 + 3f));
    mid = (_e126 * _e136);
    let _e138 = thick;
    let _e139 = mid;
    let _e140 = hair;
    let _e143 = x_sat(max(_e138, max(_e139, _e140)));
    return _e143;
}

fn x_verticalMask(uv_10: vec2<f32>, frame_4: f32) -> f32 {
    var uv_11: vec2<f32>;
    var frame_5: f32;
    var col: f32;
    var slit: f32;

    uv_11 = uv_10;
    frame_5 = frame_4;
    let _e18 = uv_11;
    let _e20 = frame_5;
    let _e23 = x_hash((_e20 + 12f));
    col = floor(((_e18.x + (_e23 * 0.017f)) * x_verticalSlits));
    let _e30 = uv_11;
    let _e31 = frame_5;
    let _e36 = x_stripeX(_e30, x_verticalSlits, (_e31 + 13f), 0.01f, 0.075f);
    slit = _e36;
    let _e38 = slit;
    let _e40 = col;
    let _e41 = frame_5;
    let _e45 = x_hash_1(vec2<f32>(_e40, (_e41 + 19f)));
    slit = (_e38 * step(0.66f, _e45));
    let _e48 = slit;
    let _e49 = x_sat(_e48);
    return _e49;
}

fn x_chromaFrom(uv_12: vec2<f32>, s: vec2<f32>) -> vec4<f32> {
    var uv_13: vec2<f32>;
    var s_1: vec2<f32>;
    var center: vec4<f32>;

    uv_13 = uv_12;
    s_1 = s;
    let _e18 = uv_13;
    let _e19 = x_safeUv(_e18);
    uv_13 = _e19;
    let _e20 = uv_13;
    let _e21 = gl_from(_e20);
    center = _e21;
    let _e23 = uv_13;
    let _e24 = s_1;
    let _e26 = x_safeUv((_e23 + _e24));
    let _e27 = gl_from(_e26);
    let _e29 = center;
    let _e31 = uv_13;
    let _e32 = s_1;
    let _e34 = x_safeUv((_e31 - _e32));
    let _e35 = gl_from(_e34);
    let _e37 = center;
    return vec4<f32>(_e27.x, _e29.y, _e35.z, _e37.w);
}

fn x_chromaTo(uv_14: vec2<f32>, s_2: vec2<f32>) -> vec4<f32> {
    var uv_15: vec2<f32>;
    var s_3: vec2<f32>;
    var center_1: vec4<f32>;

    uv_15 = uv_14;
    s_3 = s_2;
    let _e18 = uv_15;
    let _e19 = x_safeUv(_e18);
    uv_15 = _e19;
    let _e20 = uv_15;
    let _e21 = gl_to(_e20);
    center_1 = _e21;
    let _e23 = uv_15;
    let _e24 = s_3;
    let _e26 = x_safeUv((_e23 - _e24));
    let _e27 = gl_to(_e26);
    let _e29 = center_1;
    let _e31 = uv_15;
    let _e32 = s_3;
    let _e34 = x_safeUv((_e31 + _e32));
    let _e35 = gl_to(_e34);
    let _e37 = center_1;
    return vec4<f32>(_e27.x, _e29.y, _e35.z, _e37.w);
}

fn x_distortUv(uv_16: vec2<f32>, dir: f32, b: f32, h: f32, v_2: f32, frame_6: f32) -> vec2<f32> {
    var uv_17: vec2<f32>;
    var dir_1: f32;
    var b_1: f32;
    var h_1: f32;
    var v_3: f32;
    var frame_7: f32;
    var row_2: f32;
    var col_1: f32;
    var rowRnd: f32;
    var colRnd: f32;
    var xTear: f32;
    var yDrag: f32;
    var micro: f32;

    uv_17 = uv_16;
    dir_1 = dir;
    b_1 = b;
    h_1 = h;
    v_3 = v_2;
    frame_7 = frame_6;
    let _e26 = uv_17;
    row_2 = floor((_e26.y * x_horizontalBars));
    let _e31 = uv_17;
    col_1 = floor((_e31.x * x_verticalSlits));
    let _e36 = row_2;
    let _e37 = frame_7;
    let _e39 = x_hash_1(vec2<f32>(_e36, _e37));
    rowRnd = _e39;
    let _e41 = col_1;
    let _e42 = frame_7;
    let _e46 = x_hash_1(vec2<f32>(_e41, (_e42 + 27f)));
    colRnd = _e46;
    let _e48 = rowRnd;
    let _e54 = b_1;
    let _e56 = h_1;
    xTear = (((((_e48 - 0.5f) * 2f) * x_tear) * _e54) * _e56);
    let _e59 = xTear;
    let _e60 = uv_17;
    let _e64 = gl_progress;
    let _e71 = b_1;
    xTear = (_e59 + ((sin(((_e60.y * 120f) + (_e64 * 95f))) * 0.006f) * _e71));
    let _e74 = colRnd;
    let _e79 = b_1;
    let _e81 = v_3;
    yDrag = ((((_e74 - 0.5f) * 0.13f) * _e79) * _e81);
    let _e84 = row_2;
    let _e85 = col_1;
    let _e86 = frame_7;
    let _e89 = x_hash_1(vec2<f32>(_e84, (_e85 + _e86)));
    let _e94 = b_1;
    let _e96 = h_1;
    let _e97 = v_3;
    micro = ((((_e89 - 0.5f) * 0.018f) * _e94) * max(_e96, _e97));
    let _e101 = uv_17;
    let _e102 = xTear;
    let _e103 = dir_1;
    let _e105 = micro;
    let _e107 = yDrag;
    return (_e101 + vec2<f32>(((_e102 * _e103) + _e105), _e107));
}

fn gl_transition(uv_18: vec2<f32>) -> vec4<f32> {
    var uv_19: vec2<f32>;
    var b_2: f32;
    var frame_8: f32;
    var h_2: f32;
    var v_4: f32;
    var glitch: f32;
    var row_3: f32;
    var rowRnd_1: f32;
    var bandDelay: f32;
    var reveal: f32;
    var split: vec2<f32>;
    var fromUv: vec2<f32>;
    var toUv: vec2<f32>;
    var color: vec4<f32>;
    var smearUv: vec2<f32>;
    var sliceReveal: f32;
    var sliceColor: vec4<f32>;
    var hairLine: f32;
    var scan: f32;
    var nCell: vec2<f32>;
    var n_2: f32;
    var luma: f32;
    var strobe: f32;

    uv_19 = uv_18;
    let _e16 = x_burst();
    b_2 = _e16;
    let _e18 = gl_progress;
    frame_8 = floor((_e18 * 30f));
    let _e23 = uv_19;
    let _e24 = frame_8;
    let _e25 = x_horizontalMask(_e23, _e24);
    h_2 = _e25;
    let _e27 = uv_19;
    let _e28 = frame_8;
    let _e29 = x_verticalMask(_e27, _e28);
    v_4 = _e29;
    let _e31 = h_2;
    let _e32 = v_4;
    let _e36 = x_sat(max(_e31, (_e32 * 0.75f)));
    glitch = _e36;
    let _e38 = uv_19;
    row_3 = floor((_e38.y * x_horizontalBars));
    let _e43 = row_3;
    let _e44 = frame_8;
    let _e48 = x_hash_1(vec2<f32>(_e43, (_e44 + 5f)));
    rowRnd_1 = _e48;
    let _e50 = rowRnd_1;
    let _e55 = h_2;
    bandDelay = (((_e50 - 0.5f) * 0.3f) * _e55);
    let _e60 = gl_progress;
    let _e61 = bandDelay;
    reveal = smoothstep(0.18f, 0.84f, (_e60 + _e61));
    let _e65 = b_2;
    let _e69 = glitch;
    let _e76 = b_2;
    let _e78 = v_4;
    split = vec2<f32>(((x_chroma * _e65) * (1f + (1.7f * _e69))), ((0.0070400005f * _e76) * _e78));
    let _e82 = uv_19;
    let _e84 = b_2;
    let _e85 = h_2;
    let _e86 = v_4;
    let _e87 = frame_8;
    let _e88 = x_distortUv(_e82, 1f, _e84, _e85, _e86, _e87);
    fromUv = _e88;
    let _e90 = uv_19;
    let _e93 = b_2;
    let _e94 = h_2;
    let _e95 = v_4;
    let _e96 = frame_8;
    let _e97 = x_distortUv(_e90, -1f, _e93, _e94, _e95, _e96);
    toUv = _e97;
    let _e99 = fromUv;
    let _e100 = split;
    let _e101 = x_chromaFrom(_e99, _e100);
    let _e102 = toUv;
    let _e103 = split;
    let _e104 = x_chromaTo(_e102, _e103);
    let _e105 = reveal;
    color = mix(_e101, _e104, vec4(_e105));
    let _e109 = uv_19;
    smearUv = _e109;
    let _e112 = smearUv;
    let _e114 = rowRnd_1;
    let _e119 = b_2;
    let _e121 = h_2;
    smearUv.x = (_e112.x + ((((_e114 - 0.5f) * 0.46f) * _e119) * _e121));
    let _e125 = smearUv;
    let _e127 = row_3;
    let _e128 = frame_8;
    let _e132 = x_hash_1(vec2<f32>(_e127, (_e128 + 31f)));
    let _e137 = b_2;
    let _e139 = h_2;
    smearUv.y = (_e125.y + ((((_e132 - 0.5f) * 0.045f) * _e137) * _e139));
    let _e144 = gl_progress;
    let _e145 = rowRnd_1;
    sliceReveal = smoothstep(0.28f, 0.78f, (_e144 + ((_e145 - 0.5f) * 0.22f)));
    let _e153 = smearUv;
    let _e154 = split;
    let _e157 = x_chromaFrom(_e153, (_e154 * 1.65f));
    let _e158 = smearUv;
    let _e159 = rowRnd_1;
    let _e164 = b_2;
    let _e169 = split;
    let _e172 = x_chromaTo((_e158 - vec2<f32>((((_e159 - 0.5f) * 0.18f) * _e164), 0f)), (_e169 * 1.65f));
    let _e173 = sliceReveal;
    sliceColor = mix(_e157, _e172, vec4(_e173));
    let _e177 = color;
    let _e178 = sliceColor;
    let _e179 = h_2;
    let _e180 = b_2;
    color = mix(_e177, _e178, vec4(((_e179 * _e180) * x_residue)));
    let _e185 = uv_19;
    let _e187 = frame_8;
    let _e192 = x_stripeY(_e185, 190f, (_e187 + 55f), 0.002f, 0.012f);
    hairLine = _e192;
    let _e194 = hairLine;
    let _e196 = uv_19;
    let _e201 = frame_8;
    let _e205 = x_hash_1(vec2<f32>(floor((_e196.y * 190f)), (_e201 + 56f)));
    hairLine = (_e194 * step(0.7f, _e205));
    let _e208 = color;
    let _e210 = color;
    let _e216 = hairLine;
    let _e218 = b_2;
    let _e222 = (_e210.xyz + (((vec3<f32>(0.72f, 0.9f, 1f) * _e216) * _e218) * 0.28f));
    color.x = _e222.x;
    color.y = _e222.y;
    color.z = _e222.z;
    let _e231 = uv_19;
    let _e235 = gl_progress;
    scan = (0.5f + (0.5f * sin(((_e231.y * 980f) + (_e235 * 130f)))));
    let _e243 = color;
    let _e245 = color;
    let _e248 = b_2;
    let _e250 = scan;
    let _e253 = (_e245.xyz * (1f - ((x_scanAmount * _e248) * _e250)));
    color.x = _e253.x;
    color.y = _e253.y;
    color.z = _e253.z;
    let _e260 = uv_19;
    let _e262 = gl_ratio;
    nCell = floor((_e260 * vec2<f32>((360f * _e262), 210f)));
    let _e269 = nCell;
    let _e270 = frame_8;
    let _e273 = frame_8;
    let _e278 = x_hash_1((_e269 + vec2<f32>((_e270 * 7f), (_e273 * 13f))));
    n_2 = _e278;
    let _e280 = color;
    let _e282 = color;
    let _e284 = n_2;
    let _e288 = b_2;
    let _e291 = glitch;
    let _e295 = (_e282.xyz + vec3(((((_e284 - 0.5f) * x_noiseAmount) * _e288) * (0.55f + _e291))));
    color.x = _e295.x;
    color.y = _e295.y;
    color.z = _e295.z;
    let _e302 = color;
    luma = dot(_e302.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e310 = color;
    let _e312 = color;
    let _e314 = luma;
    let _e317 = b_2;
    let _e319 = glitch;
    let _e322 = mix(_e312.xyz, vec3(_e314), vec3(((0.18f * _e317) * _e319)));
    color.x = _e322.x;
    color.y = _e322.y;
    color.z = _e322.z;
    let _e330 = frame_8;
    let _e333 = x_hash_1(vec2<f32>(_e330, 3.14f));
    let _e335 = b_2;
    strobe = (step(0.78f, _e333) * pow(_e335, 1.65f));
    let _e340 = color;
    let _e342 = color;
    let _e344 = strobe;
    let _e347 = (_e342.xyz + vec3((_e344 * x_flashAmount)));
    color.x = _e347.x;
    color.y = _e347.y;
    color.z = _e347.z;
    let _e354 = color;
    let _e360 = clamp(_e354.xyz, vec3(0f), vec3(1f));
    let _e361 = color;
    return vec4<f32>(_e360.x, _e360.y, _e360.z, _e361.w);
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

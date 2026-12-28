// Glitch Flicker: from the GL Transitions collection (https://gl-transitions.com),
// author bread, licence MIT. Ported from GLSL to WGSL.
const x_frameRate: f32 = 24f;
const x_rgbOffset: f32 = 0.014f;
const x_blockAmount: f32 = 0.72f;
const x_ghostAmount: f32 = 0.62f;
const x_redCyan: f32 = 0.58f;
const x_scanline: f32 = 0.075f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_sat(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e12 = x_1;
    return clamp(_e12, 0f, 1f);
}

fn x_hash12_(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e12 = p_1;
    p_1 = fract((_e12 * vec2<f32>(443.8975f, 397.2973f)));
    let _e18 = p_1;
    let _e19 = p_1;
    let _e20 = p_1;
    p_1 = (_e18 + vec2(dot(_e19, (_e20.yx + vec2(19.19f)))));
    let _e28 = p_1;
    let _e30 = p_1;
    return fract((_e28.x * _e30.y));
}

fn x_safeUv(uv: vec2<f32>) -> vec2<f32> {
    var uv_1: vec2<f32>;

    uv_1 = uv;
    let _e12 = uv_1;
    return clamp(_e12, vec2(0.001f), vec2(0.999f));
}

fn x_frameReveal(f: f32) -> f32 {
    var f_1: f32;

    f_1 = f;
    let _e12 = f_1;
    if (_e12 < 0.5f) {
        return 0f;
    }
    let _e16 = f_1;
    if (_e16 < 1.5f) {
        return 0.28f;
    }
    let _e20 = f_1;
    if (_e20 < 2.5f) {
        return 0.43f;
    }
    let _e24 = f_1;
    if (_e24 < 3.5f) {
        return 0.46f;
    }
    let _e28 = f_1;
    if (_e28 < 4.5f) {
        return 0.38f;
    }
    let _e32 = f_1;
    if (_e32 < 5.5f) {
        return 0.48f;
    }
    let _e36 = f_1;
    if (_e36 < 6.5f) {
        return 0.26f;
    }
    let _e40 = f_1;
    if (_e40 < 7.5f) {
        return 0.1f;
    }
    let _e44 = f_1;
    if (_e44 < 8.5f) {
        return 0f;
    }
    let _e48 = f_1;
    if (_e48 < 9.5f) {
        return 0f;
    }
    let _e52 = f_1;
    if (_e52 < 10.5f) {
        return 0.3f;
    }
    let _e56 = f_1;
    if (_e56 < 11.5f) {
        return 0.58f;
    }
    let _e60 = f_1;
    if (_e60 < 12.5f) {
        return 1f;
    }
    let _e64 = f_1;
    if (_e64 < 13.5f) {
        return 0.7f;
    }
    let _e68 = f_1;
    if (_e68 < 14.5f) {
        return 0.42f;
    }
    let _e72 = f_1;
    if (_e72 < 15.5f) {
        return 0.55f;
    }
    let _e76 = f_1;
    if (_e76 < 16.5f) {
        return 0.72f;
    }
    let _e80 = f_1;
    if (_e80 < 17.5f) {
        return 0.88f;
    }
    let _e84 = f_1;
    if (_e84 < 18.5f) {
        return 0.34f;
    }
    let _e88 = f_1;
    if (_e88 < 19.5f) {
        return 0.48f;
    }
    let _e92 = f_1;
    if (_e92 < 20.5f) {
        return 0.56f;
    }
    let _e96 = f_1;
    if (_e96 < 21.5f) {
        return 0.76f;
    }
    let _e100 = f_1;
    if (_e100 < 22.5f) {
        return 0.93f;
    }
    return 1f;
}

fn x_frameGlitch(f_2: f32) -> f32 {
    var f_3: f32;

    f_3 = f_2;
    let _e12 = f_3;
    if (_e12 < 0.5f) {
        return 0f;
    }
    let _e16 = f_3;
    if (_e16 < 6.5f) {
        return 0.92f;
    }
    let _e20 = f_3;
    if (_e20 < 10.5f) {
        return 0.38f;
    }
    let _e24 = f_3;
    if (_e24 < 11.5f) {
        return 0.78f;
    }
    let _e28 = f_3;
    if (_e28 < 12.5f) {
        return 0.12f;
    }
    let _e32 = f_3;
    if (_e32 < 17.5f) {
        return 0.74f;
    }
    let _e36 = f_3;
    if (_e36 < 22.5f) {
        return 0.88f;
    }
    let _e40 = f_3;
    if (_e40 < 23.5f) {
        return 0.28f;
    }
    return 0f;
}

fn x_chromaFrom(uv_2: vec2<f32>, amt: f32) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var amt_1: f32;
    var o: vec2<f32>;
    var center: vec4<f32>;

    uv_3 = uv_2;
    amt_1 = amt;
    let _e14 = amt_1;
    o = vec2<f32>(_e14, 0f);
    let _e18 = uv_3;
    let _e19 = x_safeUv(_e18);
    let _e20 = gl_from(_e19);
    center = _e20;
    let _e22 = uv_3;
    let _e23 = o;
    let _e25 = x_safeUv((_e22 + _e23));
    let _e26 = gl_from(_e25);
    let _e28 = center;
    let _e30 = uv_3;
    let _e31 = o;
    let _e33 = x_safeUv((_e30 - _e31));
    let _e34 = gl_from(_e33);
    let _e36 = center;
    return vec4<f32>(_e26.x, _e28.y, _e34.z, _e36.w);
}

fn x_chromaTo(uv_4: vec2<f32>, amt_2: f32) -> vec4<f32> {
    var uv_5: vec2<f32>;
    var amt_3: f32;
    var o_1: vec2<f32>;
    var center_1: vec4<f32>;

    uv_5 = uv_4;
    amt_3 = amt_2;
    let _e14 = amt_3;
    o_1 = vec2<f32>(_e14, 0f);
    let _e18 = uv_5;
    let _e19 = x_safeUv(_e18);
    let _e20 = gl_to(_e19);
    center_1 = _e20;
    let _e22 = uv_5;
    let _e23 = o_1;
    let _e25 = x_safeUv((_e22 - _e23));
    let _e26 = gl_to(_e25);
    let _e28 = center_1;
    let _e30 = uv_5;
    let _e31 = o_1;
    let _e33 = x_safeUv((_e30 + _e31));
    let _e34 = gl_to(_e33);
    let _e36 = center_1;
    return vec4<f32>(_e26.x, _e28.y, _e34.z, _e36.w);
}

fn x_blockMask(uv_6: vec2<f32>, f_4: f32) -> f32 {
    var uv_7: vec2<f32>;
    var f_5: f32;
    var big: vec2<f32>;
    var small: vec2<f32>;
    var wide: f32;
    var chunks: f32;
    var verticalCut: f32;

    uv_7 = uv_6;
    f_5 = f_4;
    let _e14 = uv_7;
    big = floor((_e14 * vec2<f32>(4f, 2f)));
    let _e21 = uv_7;
    small = floor((_e21 * vec2<f32>(8f, 4f)));
    let _e29 = big;
    let _e31 = f_5;
    let _e35 = x_hash12_(vec2<f32>(_e29.x, (_e31 * 1.37f)));
    wide = step(0.48f, _e35);
    let _e39 = small;
    let _e40 = f_5;
    let _e43 = f_5;
    let _e48 = x_hash12_((_e39 + vec2<f32>((_e40 * 2.11f), (_e43 * 0.73f))));
    chunks = step(0.56f, _e48);
    let _e54 = uv_7;
    let _e58 = f_5;
    let _e61 = x_hash12_(vec2<f32>(_e58, 4.7f));
    verticalCut = smoothstep(-0.035f, 0.035f, (_e54.x - mix(0.18f, 0.78f, _e61)));
    let _e66 = wide;
    let _e67 = chunks;
    let _e72 = verticalCut;
    let _e76 = x_sat(((mix(_e66, _e67, 0.38f) * 0.72f) + (_e72 * 0.28f)));
    return _e76;
}

fn gl_transition(uv_8: vec2<f32>) -> vec4<f32> {
    var uv_9: vec2<f32>;
    var f_6: f32;
    var step24_: f32;
    var reveal: f32;
    var glitch: f32;
    var rnd: f32;
    var jitter: vec2<f32>;
    var fromUv: vec2<f32>;
    var toUv: vec2<f32>;
    var block: f32;
    var localReveal: f32;
    var oldClip: vec4<f32>;
    var newClip: vec4<f32>;
    var color: vec4<f32>;
    var leftWash: f32;
    var cyanWash: f32;
    var redGhost: vec3<f32>;
    var cyanGhost: vec3<f32>;
    var oldReturn: f32;
    var lines: f32;
    var exposurePulse: f32;

    uv_9 = uv_8;
    let _e12 = gl_progress;
    f_6 = floor((_e12 * x_frameRate));
    let _e16 = f_6;
    step24_ = ((_e16 * 24f) / 24f);
    let _e24 = step24_;
    let _e25 = x_frameReveal(_e24);
    reveal = _e25;
    let _e27 = step24_;
    let _e28 = x_frameGlitch(_e27);
    let _e32 = gl_progress;
    glitch = (_e28 * (1f - smoothstep(0.96f, 1f, _e32)));
    let _e37 = f_6;
    let _e40 = x_hash12_(vec2<f32>(_e37, 9.13f));
    rnd = _e40;
    let _e42 = rnd;
    let _e47 = f_6;
    let _e50 = x_hash12_(vec2<f32>(_e47, 2.71f));
    let _e56 = glitch;
    jitter = (vec2<f32>(((_e42 - 0.5f) * 0.042f), ((_e50 - 0.5f) * 0.01f)) * _e56);
    let _e59 = uv_9;
    let _e60 = jitter;
    let _e62 = x_safeUv((_e59 + _e60));
    fromUv = _e62;
    let _e64 = uv_9;
    let _e65 = jitter;
    let _e69 = x_safeUv((_e64 - (_e65 * 0.55f)));
    toUv = _e69;
    let _e71 = uv_9;
    let _e72 = f_6;
    let _e73 = x_blockMask(_e71, _e72);
    block = _e73;
    let _e75 = reveal;
    let _e76 = block;
    let _e80 = glitch;
    let _e83 = f_6;
    let _e84 = uv_9;
    let _e90 = x_hash12_(vec2<f32>(_e83, floor((_e84.y * 9f))));
    let _e95 = glitch;
    let _e98 = x_sat(((_e75 + (((_e76 - 0.5f) * x_blockAmount) * _e80)) + (((_e90 - 0.5f) * 0.18f) * _e95)));
    localReveal = _e98;
    let _e102 = localReveal;
    localReveal = smoothstep(0.22f, 0.78f, _e102);
    let _e104 = fromUv;
    let _e105 = glitch;
    let _e107 = x_chromaFrom(_e104, (x_rgbOffset * _e105));
    oldClip = _e107;
    let _e109 = toUv;
    let _e110 = glitch;
    let _e112 = x_chromaTo(_e109, (x_rgbOffset * _e110));
    newClip = _e112;
    let _e114 = oldClip;
    let _e115 = newClip;
    let _e116 = localReveal;
    color = mix(_e114, _e115, vec4(_e116));
    let _e123 = uv_9;
    let _e127 = glitch;
    leftWash = ((1f - smoothstep(0.1f, 0.78f, _e123.x)) * _e127);
    let _e132 = uv_9;
    let _e138 = uv_9;
    let _e143 = glitch;
    cyanWash = ((smoothstep(0.08f, 0.62f, _e132.x) * (1f - smoothstep(0.86f, 1f, _e138.x))) * _e143);
    let _e146 = oldClip;
    redGhost = (_e146.xyz * vec3<f32>(1.34f, 0.42f, 0.38f));
    let _e154 = newClip;
    cyanGhost = (_e154.xyz * vec3<f32>(0.48f, 1.12f, 1.24f));
    let _e162 = color;
    let _e164 = color;
    let _e166 = redGhost;
    let _e167 = leftWash;
    let _e172 = mix(_e164.xyz, _e166, vec3(((_e167 * x_redCyan) * 0.42f)));
    color.x = _e172.x;
    color.y = _e172.y;
    color.z = _e172.z;
    let _e179 = color;
    let _e181 = color;
    let _e183 = cyanGhost;
    let _e184 = cyanWash;
    let _e189 = mix(_e181.xyz, _e183, vec3(((_e184 * x_redCyan) * 0.3f)));
    color.x = _e189.x;
    color.y = _e189.y;
    color.z = _e189.z;
    let _e196 = glitch;
    let _e200 = reveal;
    oldReturn = (_e196 * (1f - smoothstep(0.94f, 1f, _e200)));
    let _e205 = oldReturn;
    let _e209 = localReveal;
    oldReturn = (_e205 * (0.18f + (0.52f * (1f - (abs((_e209 - 0.5f)) * 2f)))));
    let _e219 = color;
    let _e221 = color;
    let _e223 = oldClip;
    let _e225 = oldReturn;
    let _e228 = mix(_e221.xyz, _e223.xyz, vec3((_e225 * x_ghostAmount)));
    color.x = _e228.x;
    color.y = _e228.y;
    color.z = _e228.z;
    let _e235 = uv_9;
    let _e237 = f_6;
    lines = sin(((_e235.y + (_e237 * 0.017f)) * 1080f));
    let _e245 = color;
    let _e247 = color;
    let _e249 = lines;
    let _e251 = glitch;
    let _e254 = (_e247.xyz + vec3(((_e249 * x_scanline) * _e251)));
    color.x = _e254.x;
    color.y = _e254.y;
    color.z = _e254.z;
    let _e261 = f_6;
    let _e264 = x_hash12_(vec2<f32>(_e261, 12.4f));
    let _e269 = glitch;
    exposurePulse = (((_e264 - 0.35f) * 0.1f) * _e269);
    let _e272 = color;
    let _e274 = color;
    let _e276 = exposurePulse;
    let _e278 = (_e274.xyz + vec3(_e276));
    color.x = _e278.x;
    color.y = _e278.y;
    color.z = _e278.z;
    let _e285 = color;
    let _e287 = x_sat(_e285.x);
    let _e288 = color;
    let _e290 = x_sat(_e288.y);
    let _e291 = color;
    let _e293 = x_sat(_e291.z);
    let _e294 = color;
    return vec4<f32>(_e287, _e290, _e293, _e294.w);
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

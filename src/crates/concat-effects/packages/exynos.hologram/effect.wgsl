// Hologram: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_tint: vec3<f32> = vec3<f32>(0.2f, 0.75f, 1f);
const x_background: vec4<f32> = vec4<f32>(0f, 0.02f, 0.05f, 1f);
const x_scanlines: f32 = 150f;
const x_jitter: f32 = 0.04f;
const x_flicker: f32 = 0.6f;
const x_PI: f32 = 3.1415927f;
const x_STEPS: f32 = 32f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;

    p_1 = p;
    let _e13 = p_1;
    p_1 = fract((_e13 * vec2<f32>(443.897f, 441.423f)));
    let _e19 = p_1;
    let _e20 = p_1;
    let _e21 = p_1;
    p_1 = (_e19 + vec2(dot(_e20, (_e21.yx + vec2(19.19f)))));
    let _e29 = p_1;
    let _e31 = p_1;
    let _e34 = p_1;
    return fract(((_e29.x + _e31.y) * _e34.x));
}

fn x_luma(c: vec3<f32>) -> f32 {
    var c_1: vec3<f32>;

    c_1 = c;
    let _e13 = c_1;
    return dot(_e13, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn x_premultiplied(c_2: vec4<f32>) -> vec4<f32> {
    var c_3: vec4<f32>;

    c_3 = c_2;
    let _e13 = c_3;
    let _e15 = c_3;
    let _e17 = (_e13.xyz * _e15.w);
    let _e18 = c_3;
    return vec4<f32>(_e17.x, _e17.y, _e17.z, _e18.w);
}

fn x_source(uv: vec2<f32>, m: f32) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var m_1: f32;
    var local: vec4<f32>;

    uv_1 = uv;
    m_1 = m;
    let _e15 = m_1;
    if (_e15 > 0.5f) {
        let _e18 = uv_1;
        let _e19 = gl_to(_e18);
        local = _e19;
    } else {
        let _e20 = uv_1;
        let _e21 = gl_from(_e20);
        local = _e21;
    }
    let _e23 = local;
    return _e23;
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var p_2: f32;
    var h: f32;
    var b: f32;
    var f: f32;
    var band: f32;
    var jump: f32;
    var offset: f32;
    var q: vec2<f32>;
    var m_2: f32;
    var c_4: vec4<f32>;
    var dx: vec2<f32>;
    var l: f32;
    var cr: vec4<f32>;
    var cb: vec4<f32>;
    var lr: f32;
    var lb: f32;
    var g: vec3<f32>;
    var holo: vec3<f32>;
    var roll: f32;
    var inside: f32;
    var lines: f32;
    var vis: f32;
    var gap: f32;
    var layer: vec4<f32>;
    var plain: vec4<f32>;
    var back: vec4<f32>;
    var holoColor: vec4<f32>;
    var o: vec4<f32>;
    var local_1: vec4<f32>;

    uv_3 = uv_2;
    let _e13 = gl_progress;
    p_2 = _e13;
    let _e17 = p_2;
    let _e22 = p_2;
    h = (smoothstep(0f, 0.3f, _e17) * (1f - smoothstep(0.7f, 1f, _e22)));
    let _e30 = p_2;
    b = smoothstep(0f, 1f, (1f - (abs((_e30 - 0.5f)) / 0.22f)));
    let _e39 = p_2;
    f = floor((_e39 * x_STEPS));
    let _e43 = uv_3;
    band = floor((_e43.y * 36f));
    let _e52 = b;
    let _e55 = h;
    let _e58 = band;
    let _e59 = f;
    let _e61 = x_hash(vec2<f32>(_e58, _e59));
    jump = step((1f - ((0.2f + (0.6f * _e52)) * _e55)), _e61);
    let _e64 = band;
    let _e65 = f;
    let _e69 = x_hash(vec2<f32>(_e64, (_e65 + 0.37f)));
    let _e75 = jump;
    let _e79 = b;
    offset = (((((_e69 - 0.5f) * 2f) * x_jitter) * _e75) * (0.3f + (0.7f * _e79)));
    let _e84 = offset;
    let _e85 = uv_3;
    let _e89 = f;
    let _e96 = h;
    offset = (_e84 + ((sin(((_e85.y * 23f) + (_e89 * 1.7f))) * 0.0015f) * _e96));
    let _e99 = uv_3;
    let _e100 = offset;
    q = (_e99 + vec2<f32>(_e100, 0f));
    let _e105 = uv_3;
    let _e112 = x_hash(vec2<f32>(floor((_e105.y * 24f)), 7f));
    let _e113 = p_2;
    m_2 = step(_e112, ((_e113 - 0.35f) / 0.3f));
    let _e120 = q;
    let _e126 = m_2;
    let _e127 = x_source(clamp(_e120, vec2(0f), vec2(1f)), _e126);
    c_4 = _e127;
    let _e131 = b;
    dx = vec2<f32>((0.003f + (0.01f * _e131)), 0f);
    let _e137 = c_4;
    let _e139 = x_luma(_e137.xyz);
    l = _e139;
    let _e141 = q;
    let _e142 = dx;
    let _e149 = m_2;
    let _e150 = x_source(clamp((_e141 + _e142), vec2(0f), vec2(1f)), _e149);
    cr = _e150;
    let _e152 = q;
    let _e153 = dx;
    let _e160 = m_2;
    let _e161 = x_source(clamp((_e152 - _e153), vec2(0f), vec2(1f)), _e160);
    cb = _e161;
    let _e163 = cr;
    let _e165 = x_luma(_e163.xyz);
    let _e166 = cr;
    lr = (_e165 * _e166.w);
    let _e170 = cb;
    let _e172 = x_luma(_e170.xyz);
    let _e173 = cb;
    lb = (_e172 * _e173.w);
    let _e179 = lr;
    let _e180 = l;
    let _e181 = lb;
    g = smoothstep(vec3(0.05f), vec3(0.9f), vec3<f32>(_e179, _e180, _e181));
    let _e189 = g;
    let _e195 = g;
    let _e197 = g;
    let _e199 = g;
    holo = ((x_tint * (vec3(0.06f) + (1.25f * _e189))) + (((0.45f * _e195) * _e197) * _e199));
    let _e203 = uv_3;
    let _e206 = p_2;
    roll = fract((_e203.y + (2f * _e206)));
    let _e211 = holo;
    let _e224 = roll;
    let _e230 = roll;
    holo = (_e211 + ((vec3<f32>(0.07f, 0.2625f, 0.35f) * smoothstep(0.85f, 1f, _e224)) * (1f - smoothstep(0.98f, 1f, _e230))));
    let _e235 = holo;
    holo = clamp(_e235, vec3(0f), vec3(1f));
    let _e242 = q;
    let _e245 = q;
    inside = (step(0f, _e242.x) * step(_e245.x, 1f));
    let _e253 = uv_3;
    let _e256 = p_2;
    lines = (0.5f + (0.5f * sin(((((_e253.y * x_scanlines) - (_e256 * 6f)) * 2f) * x_PI))));
    let _e270 = lines;
    let _e273 = h;
    vis = mix(1f, (0.15f + (0.85f * _e270)), _e273);
    let _e276 = vis;
    let _e280 = b;
    let _e284 = f;
    let _e287 = x_hash(vec2<f32>(_e284, 3.1f));
    let _e289 = h;
    vis = (_e276 * (1f - (((x_flicker * (0.25f + (0.75f * _e280))) * _e287) * _e289)));
    let _e293 = uv_3;
    let _e298 = f;
    let _e302 = x_hash(vec2<f32>(floor((_e293.y * 90f)), (_e298 + 0.71f)));
    let _e306 = b;
    gap = step(_e302, (0.27f * _e306));
    let _e310 = vis;
    let _e312 = gap;
    vis = (_e310 * (1f - _e312));
    let _e315 = holo;
    let _e316 = c_4;
    let _e318 = vis;
    let _e320 = inside;
    layer = vec4<f32>(_e315.x, _e315.y, _e315.z, ((_e316.w * _e318) * _e320));
    let _e327 = uv_3;
    let _e328 = m_2;
    let _e329 = x_source(_e327, _e328);
    let _e330 = x_premultiplied(_e329);
    plain = _e330;
    let _e343 = plain;
    let _e345 = layer;
    let _e350 = x_premultiplied(vec4<f32>(0f, 0.02f, 0.05f, (1f * max(_e343.w, _e345.w))));
    back = _e350;
    let _e352 = layer;
    let _e353 = x_premultiplied(_e352);
    let _e354 = back;
    let _e356 = layer;
    holoColor = (_e353 + (_e354 * (1f - _e356.w)));
    let _e362 = plain;
    let _e363 = holoColor;
    let _e364 = h;
    o = mix(_e362, _e363, vec4(_e364));
    let _e368 = o;
    if (_e368.w > 0f) {
        let _e372 = o;
        let _e374 = o;
        let _e377 = (_e372.xyz / vec3(_e374.w));
        let _e378 = o;
        local_1 = vec4<f32>(_e377.x, _e377.y, _e377.z, _e378.w);
    } else {
        local_1 = vec4(0f);
    }
    let _e387 = local_1;
    return _e387;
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

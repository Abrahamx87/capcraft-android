// Warp Speed: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_center: vec2<f32> = vec2<f32>(0.5f, 0.5f);
const x_streaks: f32 = 160f;
const x_streakColor: vec4<f32> = vec4<f32>(0.78f, 0.88f, 1f, 1f);
const x_strength: f32 = 0.6f;
const x_flash: f32 = 0.5f;
const x_PI: f32 = 3.1415927f;
const x_TAPS: i32 = 12i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e13 = p_1;
    p3_ = fract((vec3<f32>(_e13.xyx) * 0.1031f));
    let _e20 = p3_;
    let _e21 = p3_;
    let _e22 = p3_;
    p3_ = (_e20 + vec3(dot(_e21, (_e22.yzx + vec3(33.33f)))));
    let _e30 = p3_;
    let _e32 = p3_;
    let _e35 = p3_;
    return fract(((_e30.x + _e32.y) * _e35.z));
}

fn x_stars(a: f32, r: f32, n: f32, layer: f32, travel: f32, speed: f32, reach: f32) -> f32 {
    var a_1: f32;
    var r_1: f32;
    var n_1: f32;
    var layer_1: f32;
    var travel_1: f32;
    var speed_1: f32;
    var reach_1: f32;
    var cell: f32;
    var h1_: f32;
    var h2_: f32;
    var h3_: f32;
    var life: f32;
    var head: f32;
    var tail: f32;
    var along: f32;
    var inside: f32;
    var profile: f32;
    var f: f32;
    var cellWidth: f32;
    var offset: f32;
    var across: f32;
    var width: f32;
    var x: f32;
    var line: f32;
    var fade: f32;

    a_1 = a;
    r_1 = r;
    n_1 = n;
    layer_1 = layer;
    travel_1 = travel;
    speed_1 = speed;
    reach_1 = reach;
    let _e25 = a_1;
    let _e26 = n_1;
    cell = floor((_e25 * _e26));
    let _e30 = cell;
    let _e31 = layer_1;
    let _e33 = x_hash(vec2<f32>(_e30, _e31));
    h1_ = _e33;
    let _e35 = cell;
    let _e36 = layer_1;
    let _e40 = x_hash(vec2<f32>(_e35, (_e36 + 17f)));
    h2_ = _e40;
    let _e42 = cell;
    let _e43 = layer_1;
    let _e47 = x_hash(vec2<f32>(_e42, (_e43 + 31f)));
    h3_ = _e47;
    let _e49 = h1_;
    let _e50 = travel_1;
    let _e53 = h2_;
    life = fract((_e49 + (_e50 * (0.6f + (0.8f * _e53)))));
    let _e60 = reach_1;
    let _e63 = life;
    head = (_e60 * (0.05f + (1.05f * pow(_e63, 1.4f))));
    let _e70 = head;
    let _e73 = speed_1;
    let _e76 = h3_;
    tail = (_e70 * (1f - min(0.9f, (_e73 * (0.15f + (0.5f * _e76))))));
    let _e84 = r_1;
    let _e85 = tail;
    let _e87 = head;
    let _e88 = tail;
    along = clamp(((_e84 - _e85) / max((_e87 - _e88), 0.0001f)), 0f, 1f);
    let _e97 = tail;
    let _e98 = r_1;
    let _e101 = head;
    let _e104 = head;
    let _e105 = r_1;
    inside = (step(_e97, _e98) * (1f - smoothstep((_e101 - 0.006f), _e104, _e105)));
    let _e110 = inside;
    let _e111 = along;
    let _e113 = along;
    profile = ((_e110 * _e111) * _e113);
    let _e116 = a_1;
    let _e117 = n_1;
    f = fract((_e116 * _e117));
    let _e124 = r_1;
    let _e126 = n_1;
    cellWidth = ((6.2831855f * _e124) / _e126);
    let _e131 = h3_;
    offset = (0.3f + (0.4f * _e131));
    let _e135 = f;
    let _e136 = offset;
    let _e138 = cellWidth;
    across = ((_e135 - _e136) * _e138);
    let _e143 = r_1;
    let _e145 = reach_1;
    let _e149 = cellWidth;
    width = min((0.0014f + ((0.002f * _e143) / _e145)), (0.15f * _e149));
    let _e153 = across;
    let _e154 = across;
    let _e156 = width;
    let _e157 = width;
    x = ((_e153 * _e154) / (_e156 * _e157));
    let _e161 = x;
    let _e165 = x;
    let _e174 = f;
    let _e176 = f;
    line = ((exp(-(_e161)) + (0.25f * exp((-(_e165) / 9f)))) * smoothstep(0f, 0.2f, min(_e174, (1f - _e176))));
    let _e184 = life;
    let _e189 = life;
    fade = (smoothstep(0f, 0.2f, _e184) * (1f - smoothstep(0.9f, 1f, _e189)));
    let _e194 = profile;
    let _e195 = line;
    let _e197 = fade;
    let _e201 = h2_;
    let _e206 = cell;
    let _e207 = layer_1;
    let _e211 = x_hash(vec2<f32>(_e206, (_e207 + 43f)));
    return ((((_e194 * _e195) * _e197) * (0.4f + (0.6f * _e201))) * step(0.25f, _e211));
}

fn x_smear(uv: vec2<f32>, k: f32, b: f32, jitter: f32, incoming: bool) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var k_1: f32;
    var b_1: f32;
    var jitter_1: f32;
    var incoming_1: bool;
    var local: vec4<f32>;
    var c: vec4<f32>;
    var sum: vec4<f32> = vec4(0f);
    var i: i32 = 0i;
    var s: f32;
    var q: vec2<f32>;
    var local_1: vec4<f32>;
    var c_1: vec4<f32>;

    uv_1 = uv;
    k_1 = k;
    b_1 = b;
    jitter_1 = jitter;
    incoming_1 = incoming;
    let _e21 = b_1;
    let _e24 = k_1;
    if ((_e21 <= 0f) && (_e24 >= 1f)) {
        {
            let _e28 = incoming_1;
            if _e28 {
                let _e29 = uv_1;
                let _e30 = gl_to(_e29);
                local = _e30;
            } else {
                let _e31 = uv_1;
                let _e32 = gl_from(_e31);
                local = _e32;
            }
            let _e34 = local;
            c = _e34;
            let _e36 = c;
            let _e38 = c;
            let _e40 = (_e36.xyz * _e38.w);
            let _e41 = c;
            return vec4<f32>(_e40.x, _e40.y, _e40.z, _e41.w);
        }
    }
    loop {
        let _e52 = i;
        if !((_e52 < x_TAPS)) {
            break;
        }
        {
            let _e58 = k_1;
            let _e60 = b_1;
            let _e61 = i;
            let _e63 = jitter_1;
            s = (_e58 * (1f - ((_e60 * (f32(_e61) + _e63)) / 12f)));
            let _e72 = uv_1;
            let _e74 = s;
            q = (x_center + ((_e72 - x_center) * _e74));
            let _e78 = incoming_1;
            if _e78 {
                let _e79 = q;
                let _e80 = gl_to(_e79);
                local_1 = _e80;
            } else {
                let _e81 = q;
                let _e82 = gl_from(_e81);
                local_1 = _e82;
            }
            let _e84 = local_1;
            c_1 = _e84;
            let _e86 = sum;
            let _e87 = c_1;
            let _e89 = c_1;
            let _e91 = (_e87.xyz * _e89.w);
            let _e92 = c_1;
            sum = (_e86 + vec4<f32>(_e91.x, _e91.y, _e91.z, _e92.w));
        }
        continuing {
            let _e55 = i;
            i = (_e55 + 1i);
        }
    }
    let _e99 = sum;
    return (_e99 / vec4(12f));
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var p_2: f32;
    var aspect: vec2<f32>;
    var d: vec2<f32>;
    var r_2: f32;
    var a_2: f32;
    var far: vec2<f32>;
    var reach_2: f32;
    var speed_2: f32;
    var travel_2: f32;
    var jitter_2: f32;
    var goOut: f32;
    var goIn: f32;
    var soft: f32;
    var edge: f32;
    var m: f32;
    var before: vec4<f32> = vec4(0f);
    var after: vec4<f32> = vec4(0f);
    var c_2: vec4<f32>;
    var local_2: f32;
    var dark: f32;
    var n_2: f32 = 160f;
    var len: f32;
    var s_1: f32;
    var core: f32;
    var peak: f32;
    var glow: f32;
    var light: vec3<f32>;
    var local_3: vec4<f32>;

    uv_3 = uv_2;
    let _e13 = gl_progress;
    p_2 = _e13;
    let _e15 = gl_ratio;
    aspect = vec2<f32>(_e15, 1f);
    let _e19 = uv_3;
    let _e21 = aspect;
    d = ((_e19 - x_center) * _e21);
    let _e24 = d;
    r_2 = length(_e24);
    let _e27 = d;
    let _e29 = d;
    a_2 = ((atan2(_e27.y, (_e29.x + 0.000001f)) / 6.2831855f) + 0.5f);
    let _e59 = aspect;
    far = (vec2<f32>(0.5f, 0.5f) * _e59);
    let _e62 = far;
    reach_2 = length(_e62);
    let _e65 = p_2;
    speed_2 = sin((x_PI * _e65));
    let _e69 = speed_2;
    let _e70 = speed_2;
    speed_2 = (_e69 * _e70);
    let _e73 = p_2;
    let _e77 = p_2;
    travel_2 = (3f * (_e73 - (sin((6.2831855f * _e77)) / 6.2831855f)));
    let _e87 = uv_3;
    let _e88 = aspect;
    let _e93 = x_hash(floor(((_e87 * _e88) * 997f)));
    jitter_2 = _e93;
    let _e97 = p_2;
    goOut = smoothstep(0f, 0.55f, _e97);
    let _e103 = p_2;
    goIn = (1f - smoothstep(0.45f, 1f, _e103));
    let _e108 = reach_2;
    soft = (0.35f * _e108);
    let _e111 = soft;
    let _e113 = reach_2;
    let _e114 = soft;
    let _e118 = p_2;
    edge = mix(-(_e111), (_e113 + _e114), smoothstep(0.42f, 0.78f, _e118));
    let _e123 = edge;
    let _e124 = soft;
    let _e126 = edge;
    let _e127 = r_2;
    m = (1f - smoothstep((_e123 - _e124), _e126, _e127));
    let _e137 = m;
    if (_e137 < 1f) {
        let _e140 = uv_3;
        let _e145 = goOut;
        let _e147 = goOut;
        let _e153 = goOut;
        let _e155 = jitter_2;
        let _e157 = x_smear(_e140, (1f - ((0.18f * _e145) * _e147)), (0.36f * _e153), _e155, false);
        before = _e157;
    }
    let _e158 = m;
    if (_e158 > 0f) {
        let _e161 = uv_3;
        let _e166 = goIn;
        let _e168 = goIn;
        let _e174 = goIn;
        let _e176 = jitter_2;
        let _e178 = x_smear(_e161, (1f - ((0.18f * _e166) * _e168)), (0.36f * _e174), _e176, true);
        after = _e178;
    }
    let _e179 = before;
    let _e180 = after;
    let _e181 = m;
    c_2 = mix(_e179, _e180, vec4(_e181));
    let _e185 = p_2;
    if (_e185 < 0.5f) {
        let _e188 = speed_2;
        local_2 = _e188;
    } else {
        let _e189 = speed_2;
        let _e190 = speed_2;
        let _e192 = speed_2;
        local_2 = ((_e189 * _e190) * _e192);
    }
    let _e195 = local_2;
    dark = _e195;
    let _e197 = c_2;
    let _e199 = c_2;
    let _e209 = dark;
    let _e212 = (_e199.xyz * (1f - (0.52f * _e209)));
    c_2.x = _e212.x;
    c_2.y = _e212.y;
    c_2.z = _e212.z;
    let _e224 = speed_2;
    len = (_e224 * 1.4000001f);
    let _e232 = a_2;
    let _e233 = r_2;
    let _e234 = n_2;
    let _e236 = travel_2;
    let _e237 = len;
    let _e238 = reach_2;
    let _e239 = x_stars(_e232, _e233, _e234, 1f, _e236, _e237, _e238);
    s_1 = _e239;
    let _e241 = s_1;
    let _e242 = a_2;
    let _e246 = r_2;
    let _e247 = n_2;
    let _e254 = travel_2;
    let _e257 = len;
    let _e258 = reach_2;
    let _e259 = x_stars(fract((_e242 + 0.37f)), _e246, max(floor((_e247 * 0.71f)), 1f), 2f, (_e254 * 1.3f), _e257, _e258);
    s_1 = (_e241 + _e259);
    let _e261 = r_2;
    let _e263 = reach_2;
    core = (_e261 / (0.35f * _e263));
    let _e267 = p_2;
    peak = ((_e267 - 0.5f) * 9f);
    let _e273 = peak;
    let _e275 = peak;
    let _e279 = speed_2;
    let _e283 = core;
    let _e285 = core;
    glow = (((x_flash * exp((-(_e273) * _e275))) * _e279) * (0.35f + (0.9f * exp((-(_e283) * _e285)))));
    let _e309 = s_1;
    let _e311 = speed_2;
    let _e313 = glow;
    light = (vec3<f32>(0.78f, 0.88f, 1f) * (((2.2f * _e309) * _e311) + _e313));
    let _e317 = c_2;
    if (_e317.w > 0f) {
        let _e321 = c_2;
        let _e323 = c_2;
        let _e327 = light;
        let _e333 = clamp(((_e321.xyz / vec3(_e323.w)) + _e327), vec3(0f), vec3(1f));
        let _e334 = c_2;
        local_3 = vec4<f32>(_e333.x, _e333.y, _e333.z, _e334.w);
    } else {
        local_3 = vec4(0f);
    }
    let _e343 = local_3;
    return _e343;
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

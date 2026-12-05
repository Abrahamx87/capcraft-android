// Bloom Dissolve: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_spread: f32 = 0.25f;
const x_threshold: f32 = 0.6f;
const x_intensity: f32 = 1.5f;
const x_tint: vec3<f32> = vec3<f32>(1f, 0.9f, 0.75f);
const x_PAIRS: i32 = 10i;
const x_GOLDEN_ANGLE: f32 = 2.399963f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e12 = v_1;
    v3_ = fract((vec3<f32>(_e12.xyx) * 0.1031f));
    let _e19 = v3_;
    let _e20 = v3_;
    let _e21 = v3_;
    v3_ = (_e19 + vec3(dot(_e20, (_e21.yzx + vec3(33.33f)))));
    let _e29 = v3_;
    let _e31 = v3_;
    let _e34 = v3_;
    return fract(((_e29.x + _e31.y) * _e34.z));
}

fn x_mirror(v_2: vec2<f32>) -> vec2<f32> {
    var v_3: vec2<f32>;

    v_3 = v_2;
    let _e14 = v_3;
    let _e16 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e14 - (floor((_e14 / _e16)) * _e16)))));
}

fn x_image(st: vec2<f32>, m: f32) -> vec4<f32> {
    var st_1: vec2<f32>;
    var m_1: f32;
    var c: vec4<f32>;
    var c_1: vec4<f32>;
    var a: vec4<f32>;
    var b: vec4<f32>;

    st_1 = st;
    m_1 = m;
    let _e14 = m_1;
    if (_e14 <= 0f) {
        {
            let _e17 = st_1;
            let _e18 = gl_from(_e17);
            c = _e18;
            let _e20 = c;
            let _e22 = c;
            let _e24 = (_e20.xyz * _e22.w);
            let _e25 = c;
            return vec4<f32>(_e24.x, _e24.y, _e24.z, _e25.w);
        }
    }
    let _e31 = m_1;
    if (_e31 >= 1f) {
        {
            let _e34 = st_1;
            let _e35 = gl_to(_e34);
            c_1 = _e35;
            let _e37 = c_1;
            let _e39 = c_1;
            let _e41 = (_e37.xyz * _e39.w);
            let _e42 = c_1;
            return vec4<f32>(_e41.x, _e41.y, _e41.z, _e42.w);
        }
    }
    let _e48 = st_1;
    let _e49 = gl_from(_e48);
    a = _e49;
    let _e51 = st_1;
    let _e52 = gl_to(_e51);
    b = _e52;
    let _e54 = a;
    let _e56 = a;
    let _e58 = (_e54.xyz * _e56.w);
    let _e59 = a;
    let _e65 = b;
    let _e67 = b;
    let _e69 = (_e65.xyz * _e67.w);
    let _e70 = b;
    let _e76 = m_1;
    return mix(vec4<f32>(_e58.x, _e58.y, _e58.z, _e59.w), vec4<f32>(_e69.x, _e69.y, _e69.z, _e70.w), vec4(_e76));
}

fn x_glow(c_2: vec4<f32>, knee: f32) -> vec3<f32> {
    var c_3: vec4<f32>;
    var knee_1: f32;
    var lum: f32;

    c_3 = c_2;
    knee_1 = knee;
    let _e14 = c_3;
    lum = dot(_e14.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e22 = c_3;
    let _e24 = knee_1;
    let _e25 = knee_1;
    let _e28 = knee_1;
    let _e34 = lum;
    return (_e22.xyz * smoothstep(_e24, (_e25 + max((0.3f * (1f - _e28)), 0.001f)), _e34));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var amount: f32;
    var peak: f32;
    var flood: f32;
    var m_2: f32;
    var local: vec4<f32>;
    var c_4: vec4<f32>;
    var knee_2: f32;
    var radius: f32;
    var cell: vec2<f32>;
    var spin: f32;
    var shift: f32;
    var bloom: vec3<f32> = vec3(0f);
    var soft: vec4<f32> = vec4(0f);
    var total: f32 = 0f;
    var i: i32 = 0i;
    var s: f32;
    var r: f32;
    var a_1: f32;
    var offset: vec2<f32>;
    var i0_: vec4<f32>;
    var i1_: vec4<f32>;
    var l: vec3<f32>;
    var w: f32;
    var sw: f32;
    var local_1: vec3<f32>;
    var blurred: vec3<f32>;
    var base: vec3<f32>;

    uv_1 = uv;
    let _e12 = gl_progress;
    p = _e12;
    let _e15 = p;
    let _e18 = p;
    amount = ((4f * _e15) * (1f - _e18));
    let _e22 = amount;
    let _e23 = amount;
    peak = (_e22 * _e23);
    let _e26 = peak;
    let _e27 = peak;
    let _e29 = peak;
    flood = ((_e26 * _e27) * _e29);
    let _e34 = p;
    m_2 = smoothstep(0.44f, 0.56f, _e34);
    let _e37 = amount;
    if (_e37 <= 0f) {
        let _e40 = m_2;
        if (_e40 < 0.5f) {
            let _e43 = uv_1;
            let _e44 = gl_from(_e43);
            local = _e44;
        } else {
            let _e45 = uv_1;
            let _e46 = gl_to(_e45);
            local = _e46;
        }
        let _e48 = local;
        return _e48;
    }
    let _e49 = uv_1;
    let _e50 = m_2;
    let _e51 = x_image(_e49, _e50);
    c_4 = _e51;
    let _e53 = c_4;
    if (_e53.w <= 0f) {
        return vec4(0f);
    }
    let _e59 = c_4;
    let _e61 = c_4;
    let _e63 = c_4;
    let _e66 = (_e61.xyz / vec3(_e63.w));
    c_4.x = _e66.x;
    c_4.y = _e66.y;
    c_4.z = _e66.z;
    let _e75 = peak;
    let _e80 = flood;
    knee_2 = ((x_threshold * (1f - (0.3f * _e75))) * (1f - _e80));
    let _e84 = amount;
    radius = (x_spread * _e84);
    let _e87 = uv_1;
    let _e88 = gl_ratio;
    cell = floor(((_e87 * vec2<f32>(_e88, 1f)) * 997f));
    let _e97 = cell;
    let _e98 = x_hash12_(_e97);
    spin = (6.2831855f * _e98);
    let _e101 = cell;
    let _e105 = x_hash12_((_e101 + vec2(71f)));
    shift = _e105;
    loop {
        let _e117 = i;
        if !((_e117 < x_PAIRS)) {
            break;
        }
        {
            let _e123 = i;
            let _e125 = shift;
            s = ((f32(_e123) + _e125) / 10f);
            let _e131 = s;
            let _e132 = s;
            r = (_e131 * _e132);
            let _e135 = i;
            let _e138 = spin;
            a_1 = ((f32(_e135) * x_GOLDEN_ANGLE) + _e138);
            let _e141 = radius;
            let _e142 = r;
            let _e144 = a_1;
            let _e146 = gl_ratio;
            let _e148 = a_1;
            offset = ((_e141 * _e142) * vec2<f32>((cos(_e144) / _e146), sin(_e148)));
            let _e153 = uv_1;
            let _e154 = offset;
            let _e156 = x_mirror((_e153 + _e154));
            let _e157 = m_2;
            let _e158 = x_image(_e156, _e157);
            i0_ = _e158;
            let _e160 = uv_1;
            let _e161 = offset;
            let _e163 = x_mirror((_e160 - _e161));
            let _e164 = m_2;
            let _e165 = x_image(_e163, _e164);
            i1_ = _e165;
            let _e167 = i0_;
            let _e168 = knee_2;
            let _e169 = x_glow(_e167, _e168);
            let _e170 = i1_;
            let _e171 = knee_2;
            let _e172 = x_glow(_e170, _e171);
            l = (_e169 + _e172);
            let _e177 = s;
            w = (1f - (0.75f * _e177));
            let _e181 = bloom;
            let _e182 = w;
            let _e187 = r;
            let _e192 = l;
            bloom = (_e181 + ((_e182 * mix(vec3(1f), x_tint, vec3(smoothstep(0f, 0.5f, _e187)))) * _e192));
            let _e195 = total;
            let _e196 = w;
            total = (_e195 + _e196);
            let _e199 = s;
            let _e202 = s;
            sw = ((1f - _e199) * (1f - _e202));
            let _e206 = soft;
            let _e207 = sw;
            let _e208 = i0_;
            let _e209 = i1_;
            soft = (_e206 + (_e207 * (_e208 + _e209)));
        }
        continuing {
            let _e120 = i;
            i = (_e120 + 1i);
        }
    }
    let _e213 = bloom;
    let _e215 = total;
    bloom = (_e213 / vec3((2f * _e215)));
    let _e219 = soft;
    if (_e219.w > 0f) {
        let _e223 = soft;
        let _e225 = soft;
        local_1 = (_e223.xyz / vec3(_e225.w));
    } else {
        let _e229 = c_4;
        local_1 = _e229.xyz;
    }
    let _e232 = local_1;
    blurred = _e232;
    let _e234 = c_4;
    let _e236 = blurred;
    let _e238 = flood;
    base = mix(_e234.xyz, _e236, vec3((0.7f * _e238)));
    let _e243 = bloom;
    let _e244 = peak;
    let _e248 = flood;
    bloom = (_e243 * ((x_intensity * _e244) * (1f + (2f * _e248))));
    let _e255 = bloom;
    bloom = (0.92f * (vec3(1f) - exp(-(_e255))));
    let _e261 = base;
    let _e264 = peak;
    base = min((_e261 * (1f + (0.25f * _e264))), vec3(1f));
    let _e271 = base;
    let _e272 = bloom;
    let _e274 = base;
    let _e275 = bloom;
    let _e277 = ((_e271 + _e272) - (_e274 * _e275));
    let _e278 = c_4;
    return vec4<f32>(_e277.x, _e277.y, _e277.z, _e278.w);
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

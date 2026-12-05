// Speed Lines: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_center: vec2<f32> = vec2<f32>(0.5f, 0.5f);
const x_lineColor: vec4<f32> = vec4<f32>(1f, 1f, 1f, 1f);
const x_density: f32 = 110f;
const x_focus: f32 = 0.35f;
const x_zoom: f32 = 0.12f;
const x_PI: f32 = 3.1415927f;
const x_AA: f32 = 0.0012f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(p: vec2<f32>) -> f32 {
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

fn x_reachOf(h: f32) -> f32 {
    var h_1: f32;
    var d: f32;
    var a: f32;
    var b: f32;

    h_1 = h;
    let _e14 = h_1;
    d = (0.05f * _e14);
    let _e18 = gl_progress;
    let _e19 = d;
    a = (1f - clamp(((_e18 - _e19) / 0.4f), 0f, 1f));
    let _e28 = gl_progress;
    let _e31 = d;
    b = clamp((((_e28 - 0.5f) - _e31) / 0.4f), 0f, 1f);
    let _e40 = a;
    let _e41 = a;
    let _e43 = a;
    let _e47 = b;
    let _e48 = b;
    let _e50 = b;
    return ((1f - ((_e40 * _e41) * _e43)) * (1f - ((_e47 * _e48) * _e50)));
}

fn x_layer(a_1: f32, e: f32, r: f32, n: f32, seed: f32, E: f32) -> f32 {
    var a_2: f32;
    var e_1: f32;
    var r_1: f32;
    var n_1: f32;
    var seed_1: f32;
    var E_1: f32;
    var cell: f32;
    var h1_: f32;
    var h2_: f32;
    var h3_: f32;
    var on: f32;
    var h4_: f32;
    var len: f32;
    var tipPeak: f32;
    var tip: f32;
    var t: f32;
    var cellWidth: f32;
    var offset: f32;
    var width: f32;
    var across: f32;

    a_2 = a_1;
    e_1 = e;
    r_1 = r;
    n_1 = n;
    seed_1 = seed;
    E_1 = E;
    let _e23 = a_2;
    let _e24 = n_1;
    let _e26 = floor((_e23 * _e24));
    let _e27 = n_1;
    cell = (_e26 - (floor((_e26 / _e27)) * _e27));
    let _e33 = cell;
    let _e34 = seed_1;
    let _e36 = x_hash12_(vec2<f32>(_e33, _e34));
    h1_ = _e36;
    let _e38 = cell;
    let _e39 = seed_1;
    let _e43 = x_hash12_(vec2<f32>(_e38, (_e39 + 7f)));
    h2_ = _e43;
    let _e45 = cell;
    let _e46 = seed_1;
    let _e50 = x_hash12_(vec2<f32>(_e45, (_e46 + 13f)));
    h3_ = _e50;
    let _e53 = h1_;
    on = step(0.22f, _e53);
    let _e56 = cell;
    let _e57 = seed_1;
    let _e60 = gl_progress;
    let _e66 = x_hash12_(vec2<f32>(_e56, ((_e57 + 50f) + floor((_e60 * 12f)))));
    h4_ = _e66;
    let _e70 = h2_;
    let _e72 = h2_;
    let _e76 = h4_;
    len = ((1f - ((0.85f * _e70) * _e72)) - (0.15f * _e76));
    let _e80 = E_1;
    let _e87 = len;
    tipPeak = (_e80 * (1f - (0.65f * (0.55f + (0.45f * _e87)))));
    let _e94 = E_1;
    let _e97 = tipPeak;
    let _e98 = h3_;
    let _e99 = x_reachOf(_e98);
    tip = mix((_e94 + 0.05f), _e97, _e99);
    let _e102 = e_1;
    let _e103 = tip;
    let _e105 = E_1;
    let _e108 = h2_;
    t = clamp(((_e102 - _e103) / max((_e105 * (0.2f + (0.5f * _e108))), 0.0001f)), 0f, 1f);
    let _e122 = r_1;
    let _e124 = n_1;
    cellWidth = ((6.2831855f * _e122) / _e124);
    let _e129 = h3_;
    offset = (0.3f + (0.4f * _e129));
    let _e133 = cellWidth;
    let _e136 = h1_;
    let _e140 = t;
    let _e144 = offset;
    let _e149 = cellWidth;
    width = min(((_e133 * (0.06f + (0.22f * _e136))) * sqrt(_e140)), (((0.5f - abs((_e144 - 0.5f))) * _e149) - x_AA));
    let _e154 = a_2;
    let _e155 = n_1;
    let _e158 = offset;
    let _e161 = cellWidth;
    across = (abs((fract((_e154 * _e155)) - _e158)) * _e161);
    let _e164 = on;
    let _e166 = width;
    let _e168 = width;
    let _e170 = across;
    let _e174 = tip;
    let _e175 = e_1;
    return ((_e164 * (1f - smoothstep((_e166 - x_AA), (_e168 + x_AA), _e170))) * step(_e174, _e175));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: f32;
    var asp: vec2<f32>;
    var d_1: vec2<f32>;
    var r_2: f32;
    var a_3: f32;
    var e_2: f32;
    var w: vec2<f32>;
    var local: f32;
    var local_1: f32;
    var room: vec2<f32>;
    var exits: vec2<f32>;
    var E_2: f32;
    var local_2: f32;
    var k: f32;
    var s: f32;
    var q: vec2<f32>;
    var local_3: vec4<f32>;
    var c: vec4<f32>;
    var n_2: f32 = 110f;
    var l: f32;
    var pc: vec4<f32>;
    var local_4: vec4<f32>;

    uv_1 = uv;
    let _e13 = gl_progress;
    p_2 = _e13;
    let _e15 = gl_ratio;
    asp = vec2<f32>(_e15, 1f);
    let _e19 = uv_1;
    let _e21 = asp;
    d_1 = ((_e19 - x_center) * _e21);
    let _e24 = d_1;
    r_2 = length(_e24);
    let _e27 = d_1;
    let _e29 = d_1;
    a_3 = ((atan2(_e27.y, (_e29.x + 0.000001f)) / 6.2831855f) + 0.5f);
    let _e41 = uv_1;
    e_2 = length(((_e41 - x_center) * 2f));
    let _e47 = uv_1;
    w = (_e47 - x_center);
    let _e50 = w;
    if (_e50.x > 0f) {
        local = 0.5f;
    } else {
        local = 0.5f;
    }
    let _e63 = local;
    let _e64 = w;
    if (_e64.y > 0f) {
        local_1 = 0.5f;
    } else {
        local_1 = 0.5f;
    }
    let _e77 = local_1;
    room = vec2<f32>(_e63, _e77);
    let _e80 = room;
    let _e81 = w;
    exits = (_e80 / max(abs(_e81), vec2(0.000001f)));
    let _e88 = e_2;
    let _e89 = exits;
    let _e91 = exits;
    E_2 = (_e88 * min(_e89.x, _e91.y));
    let _e96 = p_2;
    if (_e96 < 0.5f) {
        let _e101 = p_2;
        local_2 = smoothstep(0f, 0.5f, _e101);
    } else {
        let _e106 = p_2;
        local_2 = (1f - smoothstep(0.5f, 1f, _e106));
    }
    let _e110 = local_2;
    k = _e110;
    let _e113 = k;
    let _e115 = k;
    s = (1f - ((x_zoom * _e113) * _e115));
    let _e119 = uv_1;
    let _e121 = s;
    q = (x_center + ((_e119 - x_center) * _e121));
    let _e125 = p_2;
    if (_e125 < 0.5f) {
        let _e128 = q;
        let _e129 = gl_from(_e128);
        local_3 = _e129;
    } else {
        let _e130 = q;
        let _e131 = gl_to(_e130);
        local_3 = _e131;
    }
    let _e133 = local_3;
    c = _e133;
    let _e140 = a_3;
    let _e141 = e_2;
    let _e142 = r_2;
    let _e143 = n_2;
    let _e145 = E_2;
    let _e146 = x_layer(_e140, _e141, _e142, _e143, 1f, _e145);
    l = _e146;
    let _e148 = l;
    let _e149 = a_3;
    let _e151 = n_2;
    let _e155 = e_2;
    let _e156 = r_2;
    let _e157 = n_2;
    let _e159 = E_2;
    let _e160 = x_layer(fract((_e149 + (0.5f / _e151))), _e155, _e156, _e157, 31f, _e159);
    l = max(_e148, _e160);
    let _e162 = l;
    l = (_e162 * 1f);
    let _e169 = c;
    let _e171 = c;
    let _e173 = (_e169.xyz * _e171.w);
    let _e174 = c;
    pc = vec4<f32>(_e173.x, _e173.y, _e173.z, _e174.w);
    let _e181 = pc;
    let _e183 = l;
    let _e194 = l;
    pc = ((_e181 * (1f - _e183)) + (vec4<f32>(1f, 1f, 1f, 1f) * _e194));
    let _e197 = pc;
    if (_e197.w > 0f) {
        let _e201 = pc;
        let _e203 = pc;
        let _e206 = (_e201.xyz / vec3(_e203.w));
        let _e207 = pc;
        local_4 = vec4<f32>(_e206.x, _e206.y, _e206.z, _e207.w);
    } else {
        local_4 = vec4(0f);
    }
    let _e216 = local_4;
    return _e216;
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

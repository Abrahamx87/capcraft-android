// Snap: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_sag: f32 = 0.12f;
const x_jaggedness: f32 = 0.035f;
const x_shadow: vec4<f32> = vec4<f32>(0f, 0f, 0f, 0.5f);
const x_PI: f32 = 3.1415927f;
const x_BREAK: f32 = 0.34f;
const x_AA: f32 = 0.002f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(n: f32) -> f32 {
    var n_1: f32;

    n_1 = n;
    let _e12 = n_1;
    n_1 = fract((_e12 * 0.1031f));
    let _e16 = n_1;
    let _e17 = n_1;
    n_1 = (_e16 * (_e17 + 33.33f));
    let _e21 = n_1;
    let _e22 = n_1;
    let _e23 = n_1;
    n_1 = (_e21 * (_e22 + _e23));
    let _e26 = n_1;
    return fract(_e26);
}

fn x_jag(y: f32, freq: f32, seed: f32) -> f32 {
    var y_1: f32;
    var freq_1: f32;
    var seed_1: f32;
    var k: f32;

    y_1 = y;
    freq_1 = freq;
    seed_1 = seed;
    let _e16 = y_1;
    let _e17 = freq_1;
    k = (_e16 * _e17);
    let _e20 = k;
    let _e22 = seed_1;
    let _e24 = x_hash((floor(_e20) + _e22));
    let _e25 = k;
    let _e27 = seed_1;
    let _e31 = x_hash(((floor(_e25) + _e27) + 1f));
    let _e32 = k;
    return (mix(_e24, _e31, fract(_e32)) - 0.5f);
}

fn x_crackX(y_2: f32) -> f32 {
    var y_3: f32;

    y_3 = y_2;
    let _e13 = gl_ratio;
    let _e15 = y_3;
    let _e18 = x_jag(_e15, 7f, 3f);
    let _e20 = y_3;
    let _e23 = x_jag(_e20, 23f, 41f);
    return ((0.5f * _e13) + (x_jaggedness * (_e18 + (0.4f * _e23))));
}

fn x_toPiece(p: vec2<f32>, rot: mat2x2<f32>, fall: f32, bend: f32) -> vec2<f32> {
    var p_1: vec2<f32>;
    var rot_1: mat2x2<f32>;
    var fall_1: f32;
    var bend_1: f32;
    var q: vec2<f32>;

    p_1 = p;
    rot_1 = rot;
    fall_1 = fall;
    bend_1 = bend;
    let _e18 = rot_1;
    let _e19 = p_1;
    let _e21 = fall_1;
    q = ((_e18 * (_e19 + vec2<f32>(0f, (_e21 - 1f)))) + vec2<f32>(0f, 1f));
    let _e33 = q;
    let _e35 = bend_1;
    let _e36 = q;
    let _e38 = gl_ratio;
    q.y = (_e33.y + (_e35 * sin((x_PI * clamp((_e36.x / _e38), 0f, 1f)))));
    let _e47 = q;
    return _e47;
}

fn x_toCrack(q_1: vec2<f32>, side: f32) -> f32 {
    var q_2: vec2<f32>;
    var side_1: f32;
    var c: f32;
    var local: f32;

    q_2 = q_1;
    side_1 = side;
    let _e14 = q_2;
    let _e16 = x_crackX(_e14.y);
    c = _e16;
    let _e18 = side_1;
    if (_e18 > 0f) {
        let _e21 = gl_ratio;
        let _e22 = c;
        local = (_e21 - _e22);
    } else {
        let _e24 = c;
        local = _e24;
    }
    let _e26 = local;
    let _e27 = q_2;
    return (_e26 - _e27.x);
}

fn x_cover(q_3: vec2<f32>, e: f32, w: f32) -> f32 {
    var q_4: vec2<f32>;
    var e_1: f32;
    var w_1: f32;
    var d: vec2<f32>;

    q_4 = q_3;
    e_1 = e;
    w_1 = w;
    let _e16 = q_4;
    let _e17 = gl_ratio;
    let _e20 = q_4;
    d = min(_e16, (vec2<f32>(_e17, 1f) - _e20));
    let _e24 = d;
    let _e26 = d;
    let _e29 = e_1;
    let _e31 = w_1;
    return clamp(((min(min(_e24.x, _e26.y), _e29) / _e31) + 1f), 0f, 1f);
}

fn x_shade(q_5: vec2<f32>, e_2: f32, side_2: f32, sa: f32, front: f32, t: f32) -> vec4<f32> {
    var q_6: vec2<f32>;
    var e_3: f32;
    var side_3: f32;
    var sa_1: f32;
    var front_1: f32;
    var t_1: f32;
    var local_1: f32;
    var col: vec4<f32>;
    var crack: f32;

    q_6 = q_5;
    e_3 = e_2;
    side_3 = side_2;
    sa_1 = sa;
    front_1 = front;
    t_1 = t;
    let _e22 = side_3;
    if (_e22 > 0f) {
        let _e26 = q_6;
        let _e28 = gl_ratio;
        local_1 = (1f - (_e26.x / _e28));
    } else {
        let _e31 = q_6;
        let _e33 = gl_ratio;
        local_1 = (_e31.x / _e33);
    }
    let _e36 = local_1;
    let _e37 = q_6;
    let _e40 = gl_from(vec2<f32>(_e36, _e37.y));
    col = _e40;
    let _e45 = e_3;
    let _e49 = front_1;
    let _e52 = front_1;
    let _e53 = q_6;
    crack = ((1f - smoothstep(0f, 0.005f, _e45)) * (1f - smoothstep((_e49 - 0.05f), _e52, _e53.y)));
    let _e59 = col;
    let _e61 = col;
    let _e65 = crack;
    let _e70 = t_1;
    let _e77 = sa_1;
    let _e81 = gl_ratio;
    let _e83 = q_6;
    let _e89 = (_e61.xyz * ((1f - ((0.75f * _e65) * (1f - smoothstep(0f, 0.08f, _e70)))) * (1f - ((0.3f * _e77) * smoothstep(0f, (0.5f * _e81), _e83.x)))));
    col.x = _e89.x;
    col.y = _e89.y;
    col.z = _e89.z;
    let _e96 = col;
    return _e96;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_2: vec2<f32>;
    var m: vec2<f32>;
    var load: f32;
    var t_2: f32;
    var bend_2: f32;
    var front_2: f32;
    var a: f32;
    var d_1: f32;
    var fall_2: f32;
    var ca: f32;
    var sa_2: f32;
    var rot_2: mat2x2<f32>;
    var ql: vec2<f32>;
    var qr: vec2<f32>;
    var el: f32;
    var er: f32;
    var cl: f32;
    var cr: f32;
    var lift: f32;
    var o: vec2<f32>;
    var soft: f32;
    var sl: vec2<f32>;
    var sr: vec2<f32>;
    var sh: f32;
    var to: vec4<f32>;
    var alpha: f32;
    var col_1: vec4<f32>;

    uv_1 = uv;
    let _e12 = uv_1;
    let _e14 = gl_ratio;
    let _e16 = uv_1;
    p_2 = vec2<f32>((_e12.x * _e14), _e16.y);
    let _e20 = gl_ratio;
    let _e21 = p_2;
    let _e24 = p_2;
    m = vec2<f32>((_e20 - _e21.x), _e24.y);
    let _e29 = gl_progress;
    load = smoothstep(0f, x_BREAK, _e29);
    let _e32 = gl_progress;
    t_2 = clamp(((_e32 - x_BREAK) / 0.65999997f), 0f, 1f);
    let _e42 = load;
    let _e47 = t_2;
    bend_2 = ((x_sag * _e42) * (1f - smoothstep(0f, 0.3f, _e47)));
    let _e54 = gl_progress;
    front_2 = ((1.12f * smoothstep(0.12f, x_BREAK, _e54)) - 0.06f);
    let _e61 = t_2;
    let _e65 = t_2;
    a = ((1.1f * _e61) * (0.6f + (0.4f * _e65)));
    let _e70 = t_2;
    d_1 = (max((_e70 - 0.25f), 0f) / 0.75f);
    let _e79 = d_1;
    let _e81 = d_1;
    fall_2 = ((1.1f * _e79) * _e81);
    let _e84 = a;
    ca = cos(_e84);
    let _e87 = a;
    sa_2 = sin(_e87);
    let _e90 = ca;
    let _e91 = sa_2;
    let _e92 = sa_2;
    let _e94 = ca;
    rot_2 = mat2x2<f32>(vec2<f32>(_e90, _e91), vec2<f32>(-(_e92), _e94));
    let _e99 = p_2;
    let _e100 = rot_2;
    let _e101 = fall_2;
    let _e102 = bend_2;
    let _e103 = x_toPiece(_e99, _e100, _e101, _e102);
    ql = _e103;
    let _e105 = m;
    let _e106 = rot_2;
    let _e107 = fall_2;
    let _e108 = bend_2;
    let _e109 = x_toPiece(_e105, _e106, _e107, _e108);
    qr = _e109;
    let _e111 = ql;
    let _e114 = x_toCrack(_e111, -1f);
    el = _e114;
    let _e116 = qr;
    let _e118 = x_toCrack(_e116, 1f);
    er = _e118;
    let _e120 = ql;
    let _e121 = el;
    let _e122 = x_cover(_e120, _e121, x_AA);
    cl = _e122;
    let _e124 = qr;
    let _e125 = er;
    let _e126 = x_cover(_e124, _e125, x_AA);
    cr = _e126;
    let _e129 = load;
    let _e134 = t_2;
    lift = ((0.3f * _e129) + (0.7f * smoothstep(0f, 0.4f, _e134)));
    let _e143 = lift;
    o = (vec2<f32>(0.015f, -0.03f) * _e143);
    let _e148 = lift;
    soft = (0.004f + (0.05f * _e148));
    let _e152 = p_2;
    let _e153 = o;
    let _e155 = rot_2;
    let _e156 = fall_2;
    let _e157 = bend_2;
    let _e158 = x_toPiece((_e152 - _e153), _e155, _e156, _e157);
    sl = _e158;
    let _e160 = m;
    let _e161 = o;
    let _e164 = o;
    let _e168 = rot_2;
    let _e169 = fall_2;
    let _e170 = bend_2;
    let _e171 = x_toPiece((_e160 - vec2<f32>(-(_e161.x), _e164.y)), _e168, _e169, _e170);
    sr = _e171;
    let _e178 = lift;
    let _e180 = sl;
    let _e181 = sl;
    let _e184 = x_toCrack(_e181, -1f);
    let _e185 = soft;
    let _e186 = x_cover(_e180, _e184, _e185);
    let _e187 = sr;
    let _e188 = sr;
    let _e190 = x_toCrack(_e188, 1f);
    let _e191 = soft;
    let _e192 = x_cover(_e187, _e190, _e191);
    sh = ((0.5f * _e178) * max(_e186, _e192));
    let _e196 = uv_1;
    let _e197 = gl_to(_e196);
    to = _e197;
    let _e199 = sh;
    let _e200 = to;
    let _e203 = sh;
    alpha = (_e199 + (_e200.w * (1f - _e203)));
    let _e214 = sh;
    let _e216 = to;
    let _e218 = to;
    let _e222 = sh;
    let _e226 = alpha;
    let _e230 = (((vec3<f32>(0f, 0f, 0f) * _e214) + ((_e216.xyz * _e218.w) * (1f - _e222))) / vec3(max(_e226, 0.00001f)));
    let _e231 = alpha;
    to = vec4<f32>(_e230.x, _e230.y, _e230.z, _e231);
    let _e236 = to;
    let _e237 = ql;
    let _e238 = el;
    let _e241 = sa_2;
    let _e242 = front_2;
    let _e243 = t_2;
    let _e244 = x_shade(_e237, _e238, -1f, _e241, _e242, _e243);
    let _e245 = cl;
    col_1 = mix(_e236, _e244, vec4(_e245));
    let _e249 = col_1;
    let _e250 = qr;
    let _e251 = er;
    let _e253 = sa_2;
    let _e254 = front_2;
    let _e255 = t_2;
    let _e256 = x_shade(_e250, _e251, 1f, _e253, _e254, _e255);
    let _e257 = cr;
    return mix(_e249, _e256, vec4(_e257));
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

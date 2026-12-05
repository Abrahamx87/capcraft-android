// Shatter: from the GL Transitions collection (https://gl-transitions.com),
// author lbl, licence MIT. Ported from GLSL to WGSL.
const x_center: vec2<f32> = vec2<f32>(0.5f, 0.5f);
const x_shards: f32 = 6f;
const x_gravity: f32 = 1f;
const x_seed: f32 = 0f;
const x_EYE: f32 = 2.5f;
const x_JITTER: f32 = 0.32f;
const x_EDGE: f32 = 0.0012f;
const x_CRACK_WIDTH: f32 = 0.0025f;
const x_BEVEL: f32 = 0.006f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash32_(p: vec2<f32>) -> vec3<f32> {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e15 = p_1;
    p3_ = fract((vec3<f32>(_e15.xyx) * vec3<f32>(0.1031f, 0.103f, 0.0973f)));
    let _e25 = p3_;
    let _e26 = p3_;
    let _e27 = p3_;
    p3_ = (_e25 + vec3(dot(_e26, (_e27.yxz + vec3(33.33f)))));
    let _e35 = p3_;
    let _e37 = p3_;
    let _e40 = p3_;
    return fract(((_e35.xxy + _e37.yzz) * _e40.zyx));
}

fn x_cellSize() -> f32 {
    return 0.16666667f;
}

fn x_seedOffset() -> vec2<f32> {
    return vec2<f32>(0f, 0f);
}

fn x_corner(p_2: vec2<f32>) -> vec2<f32> {
    var p_3: vec2<f32>;

    p_3 = p_2;
    let _e15 = p_3;
    let _e17 = p_3;
    let _e18 = x_seedOffset();
    let _e20 = x_hash32_((_e17 + _e18));
    let _e28 = x_cellSize();
    return ((_e15 + (x_JITTER * ((2f * _e20.xy) - vec2(1f)))) * _e28);
}

fn x_side(q: vec2<f32>, a: vec2<f32>, b: vec2<f32>) -> f32 {
    var q_1: vec2<f32>;
    var a_1: vec2<f32>;
    var b_1: vec2<f32>;
    var d: vec2<f32>;

    q_1 = q;
    a_1 = a;
    b_1 = b;
    let _e19 = b_1;
    let _e20 = a_1;
    d = (_e19 - _e20);
    let _e23 = d;
    let _e25 = q_1;
    let _e27 = a_1;
    let _e31 = d;
    let _e33 = q_1;
    let _e35 = a_1;
    let _e40 = d;
    return (((_e23.x * (_e25.y - _e27.y)) - (_e31.y * (_e33.x - _e35.x))) / length(_e40));
}

fn x_diagonalUp(c: vec2<f32>) -> bool {
    var c_1: vec2<f32>;

    c_1 = c;
    let _e15 = c_1;
    let _e16 = x_seedOffset();
    let _e21 = x_hash32_(((_e15 + _e16) + vec2(0.5f)));
    return (_e21.z > 0.5f);
}

fn x_triangleDist(q_2: vec2<f32>, p0_: vec2<f32>, p1_: vec2<f32>, p2_: vec2<f32>) -> f32 {
    var q_3: vec2<f32>;
    var p0_1: vec2<f32>;
    var p1_1: vec2<f32>;
    var p2_1: vec2<f32>;

    q_3 = q_2;
    p0_1 = p0_;
    p1_1 = p1_;
    p2_1 = p2_;
    let _e21 = q_3;
    let _e22 = p0_1;
    let _e23 = p1_1;
    let _e24 = x_side(_e21, _e22, _e23);
    let _e25 = q_3;
    let _e26 = p1_1;
    let _e27 = p2_1;
    let _e28 = x_side(_e25, _e26, _e27);
    let _e30 = q_3;
    let _e31 = p2_1;
    let _e32 = p0_1;
    let _e33 = x_side(_e30, _e31, _e32);
    return min(min(_e24, _e28), _e33);
}

fn x_locate(q_4: vec2<f32>) -> vec4<f32> {
    var q_5: vec2<f32>;
    var c_2: vec2<f32>;
    var a_2: vec2<f32>;
    var b_2: vec2<f32>;
    var cc: vec2<f32>;
    var d_1: vec2<f32>;
    var i: i32 = 0i;
    var local: f32;
    var local_1: f32;
    var local_2: f32;
    var local_3: f32;
    var up: bool;
    var local_4: f32;
    var d0_: f32;
    var local_5: f32;
    var d1_: f32;
    var local_6: f32;

    q_5 = q_4;
    let _e15 = q_5;
    let _e16 = x_cellSize();
    c_2 = floor((_e15 / vec2(_e16)));
    loop {
        let _e27 = i;
        if !((_e27 < 2i)) {
            break;
        }
        {
            let _e34 = c_2;
            let _e35 = x_corner(_e34);
            a_2 = _e35;
            let _e36 = c_2;
            let _e41 = x_corner((_e36 + vec2<f32>(1f, 0f)));
            b_2 = _e41;
            let _e42 = c_2;
            let _e46 = x_corner((_e42 + vec2(1f)));
            cc = _e46;
            let _e47 = c_2;
            let _e52 = x_corner((_e47 + vec2<f32>(0f, 1f)));
            d_1 = _e52;
            let _e54 = c_2;
            let _e56 = q_5;
            let _e57 = d_1;
            let _e58 = a_2;
            let _e59 = x_side(_e56, _e57, _e58);
            if (_e59 < 0f) {
                local_1 = -1f;
            } else {
                let _e64 = q_5;
                let _e65 = b_2;
                let _e66 = cc;
                let _e67 = x_side(_e64, _e65, _e66);
                if (_e67 < 0f) {
                    local = 1f;
                } else {
                    local = 0f;
                }
                let _e73 = local;
                local_1 = _e73;
            }
            let _e75 = local_1;
            c_2.x = (_e54.x + _e75);
            let _e77 = c_2;
            let _e78 = x_corner(_e77);
            a_2 = _e78;
            let _e79 = c_2;
            let _e84 = x_corner((_e79 + vec2<f32>(1f, 0f)));
            b_2 = _e84;
            let _e85 = c_2;
            let _e89 = x_corner((_e85 + vec2(1f)));
            cc = _e89;
            let _e90 = c_2;
            let _e95 = x_corner((_e90 + vec2<f32>(0f, 1f)));
            d_1 = _e95;
            let _e97 = c_2;
            let _e99 = q_5;
            let _e100 = a_2;
            let _e101 = b_2;
            let _e102 = x_side(_e99, _e100, _e101);
            if (_e102 < 0f) {
                local_3 = -1f;
            } else {
                let _e107 = q_5;
                let _e108 = cc;
                let _e109 = d_1;
                let _e110 = x_side(_e107, _e108, _e109);
                if (_e110 < 0f) {
                    local_2 = 1f;
                } else {
                    local_2 = 0f;
                }
                let _e116 = local_2;
                local_3 = _e116;
            }
            let _e118 = local_3;
            c_2.y = (_e97.y + _e118);
        }
        continuing {
            let _e31 = i;
            i = (_e31 + 1i);
        }
    }
    let _e120 = c_2;
    let _e121 = x_corner(_e120);
    a_2 = _e121;
    let _e122 = c_2;
    let _e127 = x_corner((_e122 + vec2<f32>(1f, 0f)));
    b_2 = _e127;
    let _e128 = c_2;
    let _e132 = x_corner((_e128 + vec2(1f)));
    cc = _e132;
    let _e133 = c_2;
    let _e138 = x_corner((_e133 + vec2<f32>(0f, 1f)));
    d_1 = _e138;
    let _e139 = c_2;
    let _e140 = x_diagonalUp(_e139);
    up = _e140;
    let _e142 = up;
    if _e142 {
        let _e143 = q_5;
        let _e144 = a_2;
        let _e145 = b_2;
        let _e146 = cc;
        let _e147 = x_triangleDist(_e143, _e144, _e145, _e146);
        local_4 = _e147;
    } else {
        let _e148 = q_5;
        let _e149 = a_2;
        let _e150 = b_2;
        let _e151 = d_1;
        let _e152 = x_triangleDist(_e148, _e149, _e150, _e151);
        local_4 = _e152;
    }
    let _e154 = local_4;
    d0_ = _e154;
    let _e156 = up;
    if _e156 {
        let _e157 = q_5;
        let _e158 = a_2;
        let _e159 = cc;
        let _e160 = d_1;
        let _e161 = x_triangleDist(_e157, _e158, _e159, _e160);
        local_5 = _e161;
    } else {
        let _e162 = q_5;
        let _e163 = b_2;
        let _e164 = cc;
        let _e165 = d_1;
        let _e166 = x_triangleDist(_e162, _e163, _e164, _e165);
        local_5 = _e166;
    }
    let _e168 = local_5;
    d1_ = _e168;
    let _e170 = c_2;
    let _e171 = d1_;
    let _e172 = d0_;
    if (_e171 > _e172) {
        local_6 = 1f;
    } else {
        local_6 = 0f;
    }
    let _e177 = local_6;
    let _e178 = d0_;
    let _e179 = d1_;
    return vec4<f32>(_e170.x, _e170.y, _e177, abs(max(_e178, _e179)));
}

fn x_rotate(v: vec3<f32>, k: vec3<f32>, c_3: f32, s: f32) -> vec3<f32> {
    var v_1: vec3<f32>;
    var k_1: vec3<f32>;
    var c_4: f32;
    var s_1: f32;

    v_1 = v;
    k_1 = k;
    c_4 = c_3;
    s_1 = s;
    let _e21 = v_1;
    let _e22 = c_4;
    let _e24 = k_1;
    let _e25 = v_1;
    let _e27 = s_1;
    let _e30 = k_1;
    let _e31 = k_1;
    let _e32 = v_1;
    let _e36 = c_4;
    return (((_e21 * _e22) + (cross(_e24, _e25) * _e27)) + ((_e30 * dot(_e31, _e32)) * (1f - _e36)));
}

fn x_impact() -> vec2<f32> {
    let _e26 = gl_ratio;
    return (vec2<f32>(0.5f, 0.5f) * vec2<f32>(_e26, 1f));
}

fn x_reach() -> f32 {
    var c_5: vec2<f32>;

    let _e13 = x_impact();
    c_5 = _e13;
    let _e15 = c_5;
    let _e16 = gl_ratio;
    let _e19 = c_5;
    return length(max(_e15, (vec2<f32>(_e16, 1f) - _e19)));
}

fn x_fallMargin() -> f32 {
    let _e15 = x_cellSize();
    return (0.1f + (1.5f * _e15));
}

fn x_releaseTime(mid: vec2<f32>, dn: f32, h: f32, g: f32, margin: f32) -> f32 {
    var mid_1: vec2<f32>;
    var dn_1: f32;
    var h_1: f32;
    var g_1: f32;
    var margin_1: f32;
    var latest: f32;

    mid_1 = mid;
    dn_1 = dn;
    h_1 = h;
    g_1 = g;
    margin_1 = margin;
    let _e25 = mid_1;
    let _e27 = margin_1;
    let _e30 = g_1;
    latest = max((0.98f - sqrt(((2f * (_e25.y + _e27)) / _e30))), 0.04f);
    let _e38 = latest;
    let _e42 = dn_1;
    let _e47 = h_1;
    return (0.04f + ((_e38 - 0.04f) * ((0.8f * pow(_e42, 0.8f)) + (0.2f * _e47))));
}

fn x_flash(q_6: vec2<f32>) -> f32 {
    var q_7: vec2<f32>;
    var f: f32;
    var d_2: vec2<f32>;

    q_7 = q_6;
    let _e16 = gl_progress;
    f = sin((3.1415927f * clamp((_e16 / 0.12f), 0f, 1f)));
    let _e25 = q_7;
    let _e26 = x_impact();
    d_2 = (_e25 - _e26);
    let _e30 = f;
    let _e32 = d_2;
    let _e33 = d_2;
    let _e38 = gl_progress;
    return ((0.6f * _e30) * exp((-(dot(_e32, _e33)) / (0.004f + (0.02f * _e38)))));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var s_2: f32;
    var a_3: vec2<f32>;
    var eye: vec3<f32>;
    var ray: vec3<f32>;
    var light: vec3<f32> = vec3<f32>(-0.29319775f, 0.46073934f, -0.8377079f);
    var halfway: vec3<f32>;
    var g_2: f32 = 12f;
    var imp: vec2<f32>;
    var rch: f32;
    var margin_2: f32;
    var crackTime: f32;
    var pane: vec4<f32> = vec4(0f);
    var paneDepth: f32 = 1000000000f;
    var here: vec4<f32>;
    var hc: vec2<f32>;
    var ha: vec2<f32>;
    var hb: vec2<f32>;
    var hcc: vec2<f32>;
    var hd: vec2<f32>;
    var hup: bool;
    var local_7: vec2<f32>;
    var local_8: vec2<f32>;
    var local_9: vec2<f32>;
    var hcenter: vec2<f32>;
    var hh: vec3<f32>;
    var col: vec4<f32>;
    var crack: f32;
    var tilt: f32;
    var n: vec3<f32>;
    var line: f32;
    var t1_: f32 = 1000000000f;
    var t2_: f32 = 1000000000f;
    var c1_: vec4<f32> = vec4(0f);
    var c2_: vec4<f32> = vec4(0f);
    var a1_: f32 = 0f;
    var a2_: f32 = 0f;
    var shadow: f32 = 0f;
    var look: vec2<f32>;
    var g0_: vec2<f32>;
    var rows: f32;
    var j0_: f32;
    var highest: f32;
    var raySq: f32;
    var ci: i32 = 0i;
    var cd: vec2<f32>;
    var ccc: vec2<f32>;
    var ri: i32;
    var c_6: vec2<f32>;
    var ca: vec2<f32>;
    var cb: vec2<f32>;
    var up_1: bool;
    var k_2: i32;
    var local_10: vec2<f32>;
    var p0_2: vec2<f32>;
    var local_11: vec2<f32>;
    var p1_2: vec2<f32>;
    var local_12: vec2<f32>;
    var p2_2: vec2<f32>;
    var mid_2: vec2<f32>;
    var h1_: vec3<f32>;
    var away: vec2<f32>;
    var dist: f32;
    var dn_2: f32;
    var e: f32;
    var d0_1: vec2<f32>;
    var d1_1: vec2<f32>;
    var d2_: vec2<f32>;
    var size2_: f32;
    var near: f32;
    var vel: vec3<f32>;
    var pos: vec3<f32>;
    var missed: vec3<f32>;
    var unlit: vec3<f32>;
    var seen: bool;
    var lit: bool;
    var h2_: vec3<f32>;
    var axis: vec3<f32>;
    var local_13: f32;
    var angle: f32;
    var cs: f32;
    var sn: f32;
    var n_1: vec3<f32>;
    var rel: f32;
    var den: f32;
    var local_14: f32;
    var t: f32;
    var q_8: vec2<f32>;
    var border: f32;
    var inside: f32;
    var ed: f32;
    var local_15: vec3<f32>;
    var nf: vec3<f32>;
    var col_1: vec4<f32>;
    var glint: f32;
    var line_1: f32;
    var bevel: f32;
    var cover: f32;
    var lden: f32;
    var local_16: f32;
    var ts: f32;
    var qs: vec2<f32>;
    var eds: f32;
    var back: vec4<f32>;
    var color: vec4<f32>;

    uv_1 = uv;
    let _e15 = x_cellSize();
    s_2 = _e15;
    let _e17 = uv_1;
    let _e19 = gl_ratio;
    let _e21 = uv_1;
    a_3 = vec2<f32>((_e17.x * _e19), _e21.y);
    let _e26 = gl_ratio;
    eye = vec3<f32>((0.5f * _e26), 0.5f, -2.5f);
    let _e33 = a_3;
    let _e38 = eye;
    ray = (vec3<f32>(_e33.x, _e33.y, 0f) - _e38);
    let _e53 = light;
    let _e54 = ray;
    halfway = normalize((_e53 - normalize(_e54)));
    let _e66 = x_impact();
    imp = _e66;
    let _e68 = x_reach();
    rch = _e68;
    let _e70 = x_fallMargin();
    margin_2 = _e70;
    let _e76 = margin_2;
    let _e79 = g_2;
    crackTime = clamp((0.6f * (0.94f - sqrt(((2f * (1f + _e76)) / _e79)))), 0.05f, 0.22f);
    let _e93 = a_3;
    let _e94 = x_locate(_e93);
    here = _e94;
    let _e96 = here;
    hc = _e96.xy;
    let _e99 = hc;
    let _e100 = x_corner(_e99);
    ha = _e100;
    let _e102 = hc;
    let _e107 = x_corner((_e102 + vec2<f32>(1f, 0f)));
    hb = _e107;
    let _e109 = hc;
    let _e113 = x_corner((_e109 + vec2(1f)));
    hcc = _e113;
    let _e115 = hc;
    let _e120 = x_corner((_e115 + vec2<f32>(0f, 1f)));
    hd = _e120;
    let _e122 = hc;
    let _e123 = x_diagonalUp(_e122);
    hup = _e123;
    let _e125 = here;
    if (_e125.z < 0.5f) {
        let _e129 = hup;
        if _e129 {
            let _e130 = ha;
            let _e131 = hb;
            let _e133 = hcc;
            local_7 = ((_e130 + _e131) + _e133);
        } else {
            let _e135 = ha;
            let _e136 = hb;
            let _e138 = hd;
            local_7 = ((_e135 + _e136) + _e138);
        }
        let _e141 = local_7;
        local_9 = _e141;
    } else {
        let _e142 = hup;
        if _e142 {
            let _e143 = ha;
            let _e144 = hcc;
            let _e146 = hd;
            local_8 = ((_e143 + _e144) + _e146);
        } else {
            let _e148 = hb;
            let _e149 = hcc;
            let _e151 = hd;
            local_8 = ((_e148 + _e149) + _e151);
        }
        let _e154 = local_8;
        local_9 = _e154;
    }
    let _e156 = local_9;
    hcenter = _e156;
    let _e158 = hc;
    let _e162 = here;
    let _e168 = x_seedOffset();
    let _e170 = x_hash32_(((_e158 + (vec2<f32>(0.31f, 0.57f) * (_e162.z + 1f))) + _e168));
    hh = _e170;
    let _e172 = hcenter;
    hcenter = (_e172 / vec2(3f));
    let _e176 = gl_progress;
    let _e177 = hcenter;
    let _e178 = hcenter;
    let _e179 = imp;
    let _e182 = rch;
    let _e187 = hh;
    let _e189 = g_2;
    let _e190 = margin_2;
    let _e191 = x_releaseTime(_e177, clamp((length((_e178 - _e179)) / _e182), 0f, 1f), _e187.x, _e189, _e190);
    if (_e176 < _e191) {
        {
            let _e193 = uv_1;
            let _e194 = gl_from(_e193);
            col = _e194;
            let _e196 = gl_progress;
            let _e197 = crackTime;
            let _e198 = a_3;
            let _e199 = imp;
            let _e203 = rch;
            crack = clamp(((_e196 - ((_e197 * length((_e198 - _e199))) / _e203)) / 0.03f), 0f, 1f);
            let _e213 = crack;
            let _e215 = hh;
            tilt = ((0.06f * _e213) * (_e215.x - 0.5f));
            let _e226 = hh;
            let _e230 = (_e226.yz - vec2(0.5f));
            let _e239 = tilt;
            let _e241 = tilt;
            let _e243 = x_rotate(vec3<f32>(0f, 0f, -1f), normalize((vec3<f32>(_e230.x, _e230.y, 0f) + vec3(0.0001f))), cos(_e239), sin(_e241));
            n = _e243;
            let _e245 = col;
            let _e247 = col;
            let _e251 = n;
            let _e252 = light;
            let _e254 = light;
            let _e259 = (_e247.xyz * (1f + (1.2f * (dot(_e251, _e252) + _e254.z))));
            col.x = _e259.x;
            col.y = _e259.y;
            col.z = _e259.z;
            let _e266 = col;
            let _e268 = col;
            let _e270 = crack;
            let _e273 = n;
            let _e274 = halfway;
            let _e281 = col;
            let _e285 = (_e268.xyz + vec3((((_e270 * 0.35f) * pow(max(dot(_e273, _e274), 0f), 400f)) * _e281.w)));
            col.x = _e285.x;
            col.y = _e285.y;
            col.z = _e285.z;
            let _e292 = crack;
            let _e295 = here;
            line = (_e292 * (1f - smoothstep(0f, x_CRACK_WIDTH, _e295.w)));
            let _e301 = col;
            let _e303 = col;
            let _e309 = col;
            let _e313 = line;
            let _e316 = mix(_e303.xyz, (vec3<f32>(0.95f, 0.98f, 1f) * _e309.w), vec3((0.85f * _e313)));
            col.x = _e316.x;
            col.y = _e316.y;
            col.z = _e316.z;
            let _e323 = col;
            pane = _e323;
            paneDepth = 1f;
        }
    }
    let _e341 = a_3;
    let _e343 = gl_progress;
    let _e345 = a_3;
    let _e346 = imp;
    let _e349 = rch;
    let _e353 = a_3;
    let _e354 = eye;
    let _e359 = gl_progress;
    look = ((_e341 - (((0.06f * _e343) * (_e345 - _e346)) / vec2(_e349))) - (((_e353 - _e354.xy) * 0.06f) * _e359));
    let _e363 = look;
    let _e364 = s_2;
    g0_ = (floor((_e363 / vec2(_e364))) - vec2(1f));
    let _e373 = s_2;
    rows = ceil((1f / _e373));
    let _e377 = g0_;
    j0_ = max(_e377.y, -1f);
    let _e383 = g0_;
    let _e388 = g_2;
    let _e390 = gl_progress;
    let _e392 = gl_progress;
    let _e395 = gl_progress;
    let _e398 = s_2;
    highest = (_e383.y + min(10.5f, (4f + (((((0.5f * _e388) * _e390) * _e392) + (0.25f * _e395)) / _e398))));
    let _e404 = ray;
    let _e405 = ray;
    raySq = dot(_e404, _e405);
    loop {
        let _e410 = ci;
        if !((_e410 < 3i)) {
            break;
        }
        {
            let _e417 = g0_;
            let _e419 = ci;
            let _e422 = j0_;
            let _e424 = x_corner(vec2<f32>((_e417.x + f32(_e419)), _e422));
            cd = _e424;
            let _e426 = g0_;
            let _e428 = ci;
            let _e433 = j0_;
            let _e435 = x_corner(vec2<f32>(((_e426.x + f32(_e428)) + 1f), _e433));
            ccc = _e435;
            ri = 0i;
            loop {
                let _e439 = ri;
                if !((_e439 < 11i)) {
                    break;
                }
                {
                    let _e446 = g0_;
                    let _e448 = ci;
                    let _e451 = j0_;
                    let _e452 = ri;
                    c_6 = vec2<f32>((_e446.x + f32(_e448)), (_e451 + f32(_e452)));
                    let _e457 = c_6;
                    let _e459 = rows;
                    let _e461 = c_6;
                    let _e463 = highest;
                    if ((_e457.y > _e459) || (_e461.y > _e463)) {
                        break;
                    }
                    let _e466 = cd;
                    ca = _e466;
                    let _e468 = ccc;
                    cb = _e468;
                    let _e470 = c_6;
                    let _e475 = x_corner((_e470 + vec2<f32>(0f, 1f)));
                    cd = _e475;
                    let _e476 = c_6;
                    let _e480 = x_corner((_e476 + vec2(1f)));
                    ccc = _e480;
                    let _e481 = c_6;
                    let _e482 = x_diagonalUp(_e481);
                    up_1 = _e482;
                    k_2 = 0i;
                    loop {
                        let _e486 = k_2;
                        if !((_e486 < 2i)) {
                            break;
                        }
                        {
                            let _e493 = k_2;
                            let _e496 = up_1;
                            if ((_e493 == 1i) && !(_e496)) {
                                let _e499 = cb;
                                local_10 = _e499;
                            } else {
                                let _e500 = ca;
                                local_10 = _e500;
                            }
                            let _e502 = local_10;
                            p0_2 = _e502;
                            let _e504 = k_2;
                            if (_e504 == 0i) {
                                let _e507 = cb;
                                local_11 = _e507;
                            } else {
                                let _e508 = ccc;
                                local_11 = _e508;
                            }
                            let _e510 = local_11;
                            p1_2 = _e510;
                            let _e512 = k_2;
                            let _e515 = up_1;
                            if ((_e512 == 0i) && _e515) {
                                let _e517 = ccc;
                                local_12 = _e517;
                            } else {
                                let _e518 = cd;
                                local_12 = _e518;
                            }
                            let _e520 = local_12;
                            p2_2 = _e520;
                            let _e522 = p0_2;
                            let _e523 = p1_2;
                            let _e525 = p2_2;
                            mid_2 = (((_e522 + _e523) + _e525) / vec2(3f));
                            let _e531 = c_6;
                            let _e535 = k_2;
                            let _e541 = x_seedOffset();
                            let _e543 = x_hash32_(((_e531 + (vec2<f32>(0.31f, 0.57f) * f32((_e535 + 1i)))) + _e541));
                            h1_ = _e543;
                            let _e545 = mid_2;
                            let _e546 = imp;
                            away = (_e545 - _e546);
                            let _e549 = away;
                            dist = length(_e549);
                            let _e552 = dist;
                            let _e553 = rch;
                            dn_2 = clamp((_e552 / _e553), 0f, 1f);
                            let _e559 = gl_progress;
                            let _e560 = mid_2;
                            let _e561 = dn_2;
                            let _e562 = h1_;
                            let _e564 = g_2;
                            let _e565 = margin_2;
                            let _e566 = x_releaseTime(_e560, _e561, _e562.x, _e564, _e565);
                            e = (_e559 - _e566);
                            let _e569 = e;
                            if (_e569 <= 0f) {
                                continue;
                            }
                            let _e572 = p0_2;
                            let _e573 = mid_2;
                            d0_1 = (_e572 - _e573);
                            let _e576 = p1_2;
                            let _e577 = mid_2;
                            d1_1 = (_e576 - _e577);
                            let _e580 = p2_2;
                            let _e581 = mid_2;
                            d2_ = (_e580 - _e581);
                            let _e584 = d0_1;
                            let _e585 = d0_1;
                            let _e587 = d1_1;
                            let _e588 = d1_1;
                            let _e590 = d2_;
                            let _e591 = d2_;
                            size2_ = max(dot(_e584, _e585), max(dot(_e587, _e588), dot(_e590, _e591)));
                            let _e596 = mid_2;
                            let _e599 = g_2;
                            let _e601 = e;
                            let _e603 = e;
                            let _e606 = a_3;
                            let _e611 = size2_;
                            let _e615 = e;
                            if (abs(((_e596.y - (((0.5f * _e599) * _e601) * _e603)) - _e606.y)) > ((1.25f * sqrt(_e611)) + (0.36f * _e615))) {
                                continue;
                            }
                            let _e620 = dn_2;
                            near = (1f - _e620);
                            let _e623 = away;
                            let _e624 = dist;
                            let _e631 = h1_;
                            let _e637 = near;
                            let _e639 = (((_e623 / vec2(max(_e624, 0.001f))) * (0.03f + (0.08f * _e631.y))) * (0.4f + _e637));
                            let _e642 = near;
                            let _e644 = h1_;
                            vel = vec3<f32>(_e639.x, _e639.y, -((0.05f + ((0.2f * _e642) * _e644.z))));
                            let _e653 = mid_2;
                            let _e658 = vel;
                            let _e659 = e;
                            let _e664 = g_2;
                            let _e666 = e;
                            let _e668 = e;
                            pos = ((vec3<f32>(_e653.x, _e653.y, 0f) + (_e658 * _e659)) - vec3<f32>(0f, (((0.5f * _e664) * _e666) * _e668), 0f));
                            let _e674 = pos;
                            let _e677 = s_2;
                            if ((_e674.y + (1.5f * _e677)) < -0.05f) {
                                continue;
                            }
                            let _e683 = pos;
                            let _e684 = eye;
                            let _e686 = ray;
                            missed = cross((_e683 - _e684), _e686);
                            let _e689 = pos;
                            let _e690 = a_3;
                            let _e696 = light;
                            unlit = cross((_e689 - vec3<f32>(_e690.x, _e690.y, 0f)), _e696);
                            let _e699 = missed;
                            let _e700 = missed;
                            let _e702 = size2_;
                            let _e703 = raySq;
                            seen = (dot(_e699, _e700) < (_e702 * _e703));
                            let _e707 = unlit;
                            let _e708 = unlit;
                            let _e710 = size2_;
                            lit = (dot(_e707, _e708) < _e710);
                            let _e713 = seen;
                            let _e715 = lit;
                            if (!(_e713) && !(_e715)) {
                                continue;
                            }
                            let _e718 = c_6;
                            let _e722 = k_2;
                            let _e728 = x_seedOffset();
                            let _e730 = x_hash32_(((_e718 + (vec2<f32>(0.73f, 0.19f) * f32((_e722 + 1i)))) + _e728));
                            h2_ = _e730;
                            let _e732 = h2_;
                            let _e736 = h2_;
                            let _e741 = h2_;
                            axis = normalize((vec3<f32>((_e732.x - 0.5f), (_e736.y - 0.5f), (0.3f * (_e741.z - 0.5f))) + vec3(0.0001f)));
                            let _e754 = h2_;
                            let _e758 = h2_;
                            if (_e758.x < 0.5f) {
                                local_13 = -1f;
                            } else {
                                local_13 = 1f;
                            }
                            let _e766 = local_13;
                            let _e768 = e;
                            angle = (((3f + (5f * _e754.z)) * _e766) * _e768);
                            let _e771 = angle;
                            cs = cos(_e771);
                            let _e774 = angle;
                            sn = sin(_e774);
                            let _e782 = axis;
                            let _e783 = cs;
                            let _e784 = sn;
                            let _e785 = x_rotate(vec3<f32>(0f, 0f, -1f), _e782, _e783, _e784);
                            n_1 = _e785;
                            let _e789 = e;
                            rel = smoothstep(0f, 0.04f, _e789);
                            let _e792 = ray;
                            let _e793 = n_1;
                            den = dot(_e792, _e793);
                            let _e796 = pos;
                            let _e797 = eye;
                            let _e799 = n_1;
                            let _e801 = den;
                            if (abs(_e801) > 0.0001f) {
                                let _e805 = den;
                                local_14 = _e805;
                            } else {
                                local_14 = 0.0001f;
                            }
                            let _e808 = local_14;
                            t = (dot((_e796 - _e797), _e799) / _e808);
                            let _e811 = seen;
                            let _e812 = t;
                            let _e816 = t;
                            let _e817 = t2_;
                            let _e820 = t;
                            let _e821 = paneDepth;
                            if (((_e811 && (_e812 > 0f)) && (_e816 < _e817)) && (_e820 < _e821)) {
                                {
                                    let _e824 = mid_2;
                                    let _e825 = eye;
                                    let _e826 = t;
                                    let _e827 = ray;
                                    let _e830 = pos;
                                    let _e832 = axis;
                                    let _e833 = cs;
                                    let _e834 = sn;
                                    let _e836 = x_rotate(((_e825 + (_e826 * _e827)) - _e830), _e832, _e833, -(_e834));
                                    q_8 = (_e824 + _e836.xy);
                                    let _e840 = q_8;
                                    let _e842 = gl_ratio;
                                    let _e843 = q_8;
                                    let _e847 = q_8;
                                    let _e850 = q_8;
                                    border = min(min(_e840.x, (_e842 - _e843.x)), min(_e847.y, (1f - _e850.y)));
                                    let _e856 = q_8;
                                    let _e857 = p0_2;
                                    let _e858 = p1_2;
                                    let _e859 = p2_2;
                                    let _e860 = x_triangleDist(_e856, _e857, _e858, _e859);
                                    inside = _e860;
                                    let _e862 = inside;
                                    let _e863 = border;
                                    ed = min(_e862, _e863);
                                    let _e866 = ed;
                                    if (_e866 > 0f) {
                                        {
                                            let _e869 = den;
                                            if (_e869 > 0f) {
                                                let _e872 = n_1;
                                                local_15 = -(_e872);
                                            } else {
                                                let _e874 = n_1;
                                                local_15 = _e874;
                                            }
                                            let _e876 = local_15;
                                            nf = _e876;
                                            let _e878 = q_8;
                                            let _e880 = gl_ratio;
                                            let _e882 = q_8;
                                            let _e885 = gl_from(vec2<f32>((_e878.x / _e880), _e882.y));
                                            col_1 = _e885;
                                            let _e887 = col_1;
                                            let _e889 = col_1;
                                            let _e892 = nf;
                                            let _e893 = light;
                                            let _e895 = light;
                                            let _e902 = rel;
                                            let _e904 = (_e889.xyz * mix(1f, clamp((dot(_e892, _e893) / -(_e895.z)), 0.45f, 1.1f), _e902));
                                            col_1.x = _e904.x;
                                            col_1.y = _e904.y;
                                            col_1.z = _e904.z;
                                            let _e911 = nf;
                                            let _e912 = halfway;
                                            glint = max(dot(_e911, _e912), 0f);
                                            let _e917 = col_1;
                                            let _e919 = col_1;
                                            let _e921 = rel;
                                            let _e924 = glint;
                                            let _e928 = col_1;
                                            let _e932 = (_e919.xyz + vec3((((_e921 * 0.3f) * pow(_e924, 60f)) * _e928.w)));
                                            col_1.x = _e932.x;
                                            col_1.y = _e932.y;
                                            col_1.z = _e932.z;
                                            let _e942 = inside;
                                            let _e947 = rel;
                                            line_1 = ((0.85f * (1f - smoothstep(0f, x_CRACK_WIDTH, _e942))) * (1f - _e947));
                                            let _e952 = rel;
                                            let _e956 = ed;
                                            let _e962 = glint;
                                            bevel = (((0.8f * _e952) * (1f - smoothstep(0f, x_BEVEL, _e956))) * (0.3f + (0.7f * pow(_e962, 6f))));
                                            let _e969 = col_1;
                                            let _e971 = col_1;
                                            let _e977 = col_1;
                                            let _e980 = line_1;
                                            let _e981 = bevel;
                                            let _e984 = mix(_e971.xyz, (vec3<f32>(0.92f, 0.97f, 0.97f) * _e977.w), vec3(max(_e980, _e981)));
                                            col_1.x = _e984.x;
                                            col_1.y = _e984.y;
                                            col_1.z = _e984.z;
                                            let _e996 = ed;
                                            let _e998 = rel;
                                            cover = mix(1f, smoothstep(0f, 0.0024f, _e996), _e998);
                                            let _e1001 = t;
                                            let _e1002 = t1_;
                                            if (_e1001 < _e1002) {
                                                {
                                                    let _e1004 = t1_;
                                                    t2_ = _e1004;
                                                    let _e1005 = c1_;
                                                    c2_ = _e1005;
                                                    let _e1006 = a1_;
                                                    a2_ = _e1006;
                                                    let _e1007 = t;
                                                    t1_ = _e1007;
                                                    let _e1008 = col_1;
                                                    c1_ = _e1008;
                                                    let _e1009 = cover;
                                                    a1_ = _e1009;
                                                }
                                            } else {
                                                {
                                                    let _e1010 = t;
                                                    t2_ = _e1010;
                                                    let _e1011 = col_1;
                                                    c2_ = _e1011;
                                                    let _e1012 = cover;
                                                    a2_ = _e1012;
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            let _e1013 = light;
                            let _e1014 = n_1;
                            lden = dot(_e1013, _e1014);
                            let _e1017 = pos;
                            let _e1018 = a_3;
                            let _e1024 = n_1;
                            let _e1026 = lden;
                            if (abs(_e1026) > 0.0001f) {
                                let _e1030 = lden;
                                local_16 = _e1030;
                            } else {
                                local_16 = 0.0001f;
                            }
                            let _e1033 = local_16;
                            ts = (dot((_e1017 - vec3<f32>(_e1018.x, _e1018.y, 0f)), _e1024) / _e1033);
                            let _e1036 = lit;
                            let _e1037 = ts;
                            if (_e1036 && (_e1037 > 0f)) {
                                {
                                    let _e1041 = mid_2;
                                    let _e1042 = a_3;
                                    let _e1047 = ts;
                                    let _e1048 = light;
                                    let _e1051 = pos;
                                    let _e1053 = axis;
                                    let _e1054 = cs;
                                    let _e1055 = sn;
                                    let _e1057 = x_rotate(((vec3<f32>(_e1042.x, _e1042.y, 0f) + (_e1047 * _e1048)) - _e1051), _e1053, _e1054, -(_e1055));
                                    qs = (_e1041 + _e1057.xy);
                                    let _e1061 = qs;
                                    let _e1062 = p0_2;
                                    let _e1063 = p1_2;
                                    let _e1064 = p2_2;
                                    let _e1065 = x_triangleDist(_e1061, _e1062, _e1063, _e1064);
                                    let _e1066 = qs;
                                    let _e1068 = gl_ratio;
                                    let _e1069 = qs;
                                    let _e1073 = qs;
                                    let _e1076 = qs;
                                    eds = min(_e1065, min(min(_e1066.x, (_e1068 - _e1069.x)), min(_e1073.y, (1f - _e1076.y))));
                                    let _e1083 = eds;
                                    if (_e1083 > 0f) {
                                        {
                                            let _e1086 = shadow;
                                            let _e1087 = rel;
                                            let _e1091 = ts;
                                            let _e1094 = eds;
                                            let _e1102 = ts;
                                            shadow = max(_e1086, (((_e1087 * smoothstep(0f, (0.004f + (0.08f * _e1091)), _e1094)) * 0.45f) * (1f - smoothstep(0.1f, 0.9f, _e1102))));
                                        }
                                    }
                                }
                            }
                        }
                        continuing {
                            let _e490 = k_2;
                            k_2 = (_e490 + 1i);
                        }
                    }
                }
                continuing {
                    let _e443 = ri;
                    ri = (_e443 + 1i);
                }
            }
        }
        continuing {
            let _e414 = ci;
            ci = (_e414 + 1i);
        }
    }
    let _e1107 = uv_1;
    let _e1108 = gl_to(_e1107);
    back = _e1108;
    let _e1110 = back;
    let _e1112 = back;
    let _e1115 = shadow;
    let _e1117 = (_e1112.xyz * (1f - _e1115));
    back.x = _e1117.x;
    back.y = _e1117.y;
    back.z = _e1117.z;
    let _e1124 = pane;
    let _e1126 = pane;
    let _e1129 = shadow;
    let _e1131 = (_e1126.xyz * (1f - _e1129));
    pane.x = _e1131.x;
    pane.y = _e1131.y;
    pane.z = _e1131.z;
    let _e1138 = paneDepth;
    if (_e1138 == 1f) {
        let _e1141 = pane;
        back = _e1141;
    }
    let _e1142 = c1_;
    let _e1143 = a1_;
    let _e1145 = c2_;
    let _e1146 = a2_;
    let _e1148 = a1_;
    let _e1153 = back;
    let _e1155 = a1_;
    let _e1157 = a2_;
    color = (((_e1142 * _e1143) + (_e1145 * min(_e1146, (1f - _e1148)))) + (_e1153 * max(((1f - _e1155) - _e1157), 0f)));
    let _e1164 = color;
    let _e1166 = color;
    let _e1168 = a_3;
    let _e1169 = x_flash(_e1168);
    let _e1170 = color;
    let _e1174 = (_e1166.xyz + vec3((_e1169 * _e1170.w)));
    color.x = _e1174.x;
    color.y = _e1174.y;
    color.z = _e1174.z;
    let _e1181 = color;
    return _e1181;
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

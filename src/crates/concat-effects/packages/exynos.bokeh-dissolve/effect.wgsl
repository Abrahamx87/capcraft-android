// Bokeh Dissolve: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_radius: f32 = 0.05f;
const x_blades: i32 = 0i;
const x_threshold: f32 = 0.7f;
const x_intensity: f32 = 1f;
const x_TAPS: i32 = 16i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e13 = v_1;
    let _e15 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e13 - (floor((_e13 / _e15)) * _e15)))));
}

fn x_hash12_(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e11 = p_1;
    p3_ = fract((vec3<f32>(_e11.xyx) * 0.1031f));
    let _e18 = p3_;
    let _e19 = p3_;
    let _e20 = p3_;
    p3_ = (_e18 + vec3(dot(_e19, (_e20.yzx + vec3(33.33f)))));
    let _e28 = p3_;
    let _e30 = p3_;
    let _e33 = p3_;
    return fract(((_e28.x + _e30.y) * _e33.z));
}

fn x_highlight(c: vec4<f32>, t: f32) -> f32 {
    var c_1: vec4<f32>;
    var t_1: f32;
    var lum: f32;
    var h: f32;

    c_1 = c;
    t_1 = t;
    let _e13 = c_1;
    lum = dot(_e13.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e21 = t_1;
    if (_e21 >= 1f) {
        return 0f;
    }
    let _e25 = t_1;
    let _e27 = lum;
    h = smoothstep(_e25, 1f, _e27);
    let _e30 = h;
    let _e31 = h;
    let _e33 = c_1;
    return ((_e30 * _e31) * _e33.w);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var t_2: f32;
    var k: f32;
    var w: f32;
    var r: f32;
    var boost: f32;
    var local: f32;
    var n: f32;
    var local_1: f32;
    var sector: f32;
    var apothem: f32;
    var cell: vec2<f32>;
    var spin: f32;
    var jitter: f32;
    var useFrom: bool;
    var useTo: bool;
    var s0_: vec4<f32> = vec4(0f);
    var s1_: vec4<f32> = vec4(0f);
    var t0_: f32 = 0f;
    var t1_: f32 = 0f;
    var l0_: vec3<f32> = vec3(0f);
    var l1_: vec3<f32> = vec3(0f);
    var c_2: vec4<f32>;
    var h_1: f32;
    var wt: f32;
    var c_3: vec4<f32>;
    var h_2: f32;
    var wt_1: f32;
    var i: i32 = 0i;
    var fi: f32;
    var a: f32;
    var d: f32;
    var s: f32;
    var st: vec2<f32>;
    var c_4: vec4<f32>;
    var h_3: f32;
    var wt_2: f32;
    var c_5: vec4<f32>;
    var h_4: f32;
    var wt_3: f32;
    var local_2: vec4<f32>;
    var local_3: vec4<f32>;
    var b: vec4<f32>;
    var rgb: vec3<f32>;
    var light: vec3<f32>;

    uv_1 = uv;
    let _e13 = gl_progress;
    t_2 = (1f - abs(((2f * _e13) - 1f)));
    let _e20 = t_2;
    let _e21 = t_2;
    let _e25 = t_2;
    k = ((_e20 * _e21) * (3f - (2f * _e25)));
    let _e32 = gl_progress;
    w = smoothstep(0.35f, 0.65f, _e32);
    let _e35 = k;
    r = (x_radius * _e35);
    let _e41 = k;
    boost = (12f * _e41);
    if false {
        local = 0f;
    } else {
        local = 0f;
    }
    let _e51 = local;
    n = _e51;
    let _e53 = n;
    if (_e53 > 0f) {
        let _e59 = n;
        local_1 = (6.2831855f / _e59);
    } else {
        local_1 = 1f;
    }
    let _e63 = local_1;
    sector = _e63;
    let _e66 = sector;
    apothem = cos((0.5f * _e66));
    let _e70 = uv_1;
    let _e71 = gl_ratio;
    cell = floor(((_e70 * vec2<f32>(_e71, 1f)) * 997f));
    let _e82 = cell;
    let _e83 = x_hash12_(_e82);
    spin = (6.2831855f * _e83);
    let _e86 = cell;
    let _e90 = x_hash12_((_e86 + vec2(17f)));
    jitter = _e90;
    let _e92 = w;
    useFrom = (_e92 < 1f);
    let _e96 = w;
    useTo = (_e96 > 0f);
    let _e116 = useFrom;
    if _e116 {
        {
            let _e117 = uv_1;
            let _e118 = gl_from(_e117);
            c_2 = _e118;
            let _e120 = c_2;
            let _e121 = x_highlight(_e120, x_threshold);
            h_1 = _e121;
            let _e124 = boost;
            let _e125 = h_1;
            wt = (1f + (_e124 * _e125));
            let _e129 = wt;
            let _e130 = c_2;
            let _e132 = c_2;
            let _e134 = (_e130.xyz * _e132.w);
            let _e135 = c_2;
            s0_ = (_e129 * vec4<f32>(_e134.x, _e134.y, _e134.z, _e135.w));
            let _e142 = wt;
            t0_ = _e142;
            let _e143 = h_1;
            let _e144 = c_2;
            l0_ = (_e143 * _e144.xyz);
        }
    }
    let _e147 = useTo;
    if _e147 {
        {
            let _e148 = uv_1;
            let _e149 = gl_to(_e148);
            c_3 = _e149;
            let _e151 = c_3;
            let _e152 = x_highlight(_e151, x_threshold);
            h_2 = _e152;
            let _e155 = boost;
            let _e156 = h_2;
            wt_1 = (1f + (_e155 * _e156));
            let _e160 = wt_1;
            let _e161 = c_3;
            let _e163 = c_3;
            let _e165 = (_e161.xyz * _e163.w);
            let _e166 = c_3;
            s1_ = (_e160 * vec4<f32>(_e165.x, _e165.y, _e165.z, _e166.w));
            let _e173 = wt_1;
            t1_ = _e173;
            let _e174 = h_2;
            let _e175 = c_3;
            l1_ = (_e174 * _e175.xyz);
        }
    }
    loop {
        let _e180 = i;
        if !((_e180 < x_TAPS)) {
            break;
        }
        {
            let _e186 = i;
            fi = f32(_e186);
            let _e189 = fi;
            let _e192 = spin;
            a = ((_e189 * 2.3999631f) + _e192);
            let _e195 = fi;
            let _e196 = jitter;
            d = sqrt(((_e195 + _e196) / 16f));
            let _e203 = n;
            if (_e203 > 0f) {
                {
                    let _e206 = a;
                    let _e207 = sector;
                    let _e213 = sector;
                    s = ((_e206 - (floor((_e206 / _e207)) * _e207)) - (0.5f * _e213));
                    let _e217 = d;
                    let _e218 = apothem;
                    let _e219 = s;
                    d = (_e217 * (_e218 / cos(_e219)));
                }
            }
            let _e223 = uv_1;
            let _e224 = r;
            let _e225 = d;
            let _e227 = a;
            let _e229 = gl_ratio;
            let _e231 = a;
            let _e236 = x_mirror((_e223 + ((_e224 * _e225) * vec2<f32>((cos(_e227) / _e229), sin(_e231)))));
            st = _e236;
            let _e238 = useFrom;
            if _e238 {
                {
                    let _e239 = st;
                    let _e240 = gl_from(_e239);
                    c_4 = _e240;
                    let _e242 = c_4;
                    let _e243 = x_highlight(_e242, x_threshold);
                    h_3 = _e243;
                    let _e246 = boost;
                    let _e247 = h_3;
                    wt_2 = (1f + (_e246 * _e247));
                    let _e251 = s0_;
                    let _e252 = wt_2;
                    let _e253 = c_4;
                    let _e255 = c_4;
                    let _e257 = (_e253.xyz * _e255.w);
                    let _e258 = c_4;
                    s0_ = (_e251 + (_e252 * vec4<f32>(_e257.x, _e257.y, _e257.z, _e258.w)));
                    let _e266 = t0_;
                    let _e267 = wt_2;
                    t0_ = (_e266 + _e267);
                    let _e269 = l0_;
                    let _e270 = h_3;
                    let _e271 = c_4;
                    l0_ = (_e269 + (_e270 * _e271.xyz));
                }
            }
            let _e275 = useTo;
            if _e275 {
                {
                    let _e276 = st;
                    let _e277 = gl_to(_e276);
                    c_5 = _e277;
                    let _e279 = c_5;
                    let _e280 = x_highlight(_e279, x_threshold);
                    h_4 = _e280;
                    let _e283 = boost;
                    let _e284 = h_4;
                    wt_3 = (1f + (_e283 * _e284));
                    let _e288 = s1_;
                    let _e289 = wt_3;
                    let _e290 = c_5;
                    let _e292 = c_5;
                    let _e294 = (_e290.xyz * _e292.w);
                    let _e295 = c_5;
                    s1_ = (_e288 + (_e289 * vec4<f32>(_e294.x, _e294.y, _e294.z, _e295.w)));
                    let _e303 = t1_;
                    let _e304 = wt_3;
                    t1_ = (_e303 + _e304);
                    let _e306 = l1_;
                    let _e307 = h_4;
                    let _e308 = c_5;
                    l1_ = (_e306 + (_e307 * _e308.xyz));
                }
            }
        }
        continuing {
            let _e183 = i;
            i = (_e183 + 1i);
        }
    }
    let _e312 = useFrom;
    if _e312 {
        let _e313 = s0_;
        let _e314 = t0_;
        local_2 = (_e313 / vec4(_e314));
    } else {
        local_2 = vec4(0f);
    }
    let _e320 = local_2;
    let _e321 = useTo;
    if _e321 {
        let _e322 = s1_;
        let _e323 = t1_;
        local_3 = (_e322 / vec4(_e323));
    } else {
        local_3 = vec4(0f);
    }
    let _e329 = local_3;
    let _e330 = w;
    b = mix(_e320, _e329, vec4(_e330));
    let _e334 = b;
    if (_e334.w <= 0f) {
        {
            return vec4(0f);
        }
    }
    let _e340 = b;
    let _e342 = b;
    rgb = (_e340.xyz / vec3(_e342.w));
    let _e347 = l0_;
    let _e348 = l1_;
    let _e349 = w;
    let _e352 = k;
    light = (mix(_e347, _e348, vec3(_e349)) * (((x_intensity * _e352) * 4f) / 17f));
    let _e365 = rgb;
    let _e373 = light;
    rgb = (vec3(1f) - ((vec3(1f) - clamp(_e365, vec3(0f), vec3(1f))) * exp(-(_e373))));
    let _e379 = rgb;
    let _e380 = b;
    return vec4<f32>(_e379.x, _e379.y, _e379.z, _e380.w);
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

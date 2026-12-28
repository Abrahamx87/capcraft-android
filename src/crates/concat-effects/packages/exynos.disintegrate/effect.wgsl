// Disintegrate: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_particleSize: f32 = 0.008f;
const x_direction: vec2<f32> = vec2<f32>(1f, -0.15f);
const x_spread: f32 = 0.75f;
const x_NEAR: i32 = 17i;
const x_CANDIDATES: i32 = 35i;
const x_LIFE: f32 = 0.45f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e12 = p_1;
    p3_ = fract((vec3<f32>(_e12.xyx) * 0.1031f));
    let _e19 = p3_;
    let _e20 = p3_;
    let _e21 = p3_;
    p3_ = (_e19 + vec3(dot(_e20, (_e21.yzx + vec3(33.33f)))));
    let _e29 = p3_;
    let _e31 = p3_;
    let _e34 = p3_;
    return fract(((_e29.x + _e31.y) * _e34.z));
}

fn x_noise(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;
    var a: f32;
    var b: f32;
    var c: f32;
    var d: f32;

    p_3 = p_2;
    let _e12 = p_3;
    i = floor(_e12);
    let _e15 = p_3;
    f = fract(_e15);
    let _e18 = f;
    let _e19 = f;
    let _e23 = f;
    f = ((_e18 * _e19) * (vec2(3f) - (2f * _e23)));
    let _e28 = i;
    let _e29 = x_hash12_(_e28);
    a = _e29;
    let _e31 = i;
    let _e36 = x_hash12_((_e31 + vec2<f32>(1f, 0f)));
    b = _e36;
    let _e38 = i;
    let _e43 = x_hash12_((_e38 + vec2<f32>(0f, 1f)));
    c = _e43;
    let _e45 = i;
    let _e50 = x_hash12_((_e45 + vec2<f32>(1f, 1f)));
    d = _e50;
    let _e53 = a;
    let _e54 = b;
    let _e55 = f;
    let _e58 = c;
    let _e59 = d;
    let _e60 = f;
    let _e63 = f;
    return ((2f * mix(mix(_e53, _e54, _e55.x), mix(_e58, _e59, _e60.x), _e63.y)) - 1f);
}

fn x_gust(x: f32) -> f32 {
    var x_1: f32;
    var i_1: f32;
    var f_1: f32;

    x_1 = x;
    let _e12 = x_1;
    i_1 = floor(_e12);
    let _e15 = x_1;
    f_1 = fract(_e15);
    let _e18 = f_1;
    let _e19 = f_1;
    let _e23 = f_1;
    f_1 = ((_e18 * _e19) * (3f - (2f * _e23)));
    let _e28 = i_1;
    let _e31 = x_hash12_(vec2<f32>(_e28, 7f));
    let _e32 = i_1;
    let _e37 = x_hash12_(vec2<f32>((_e32 + 1f), 7f));
    let _e38 = f_1;
    return ((2f * mix(_e31, _e37, _e38)) - 1f);
}

fn x_release(center: vec2<f32>, h: f32, halfLength: f32, s: f32) -> f32 {
    var center_1: vec2<f32>;
    var h_1: f32;
    var halfLength_1: f32;
    var s_1: f32;
    var front: f32;

    center_1 = center;
    h_1 = h;
    halfLength_1 = halfLength;
    s_1 = s;
    let _e19 = center_1;
    let _e21 = halfLength_1;
    let _e24 = halfLength_1;
    let _e29 = center_1;
    let _e30 = s_1;
    let _e34 = x_noise(((_e29 * _e30) * 6f));
    let _e38 = h_1;
    front = (((1f - ((_e19.x + _e21) / (2f * _e24))) + (0.14f * _e34)) + (0.08f * (_e38 - 0.5f)));
    let _e44 = front;
    return (clamp(((_e44 + 0.12f) / 1.24f), 0f, 1f) * 0.55f);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var local: vec2<f32>;
    var d_1: vec2<f32>;
    var n: vec2<f32>;
    var fp: vec2<f32>;
    var s_2: f32 = x_particleSize;
    var g: vec2<f32>;
    var halfLength_2: f32;
    var reach: f32;
    var px: f32;
    var own: vec2<f32>;
    var local_1: vec4<f32>;
    var under: vec4<f32>;
    var grainUV: vec2<f32> = vec2(0.5f);
    var cover: f32 = 0f;
    var i_2: i32 = 0i;
    var fi: f32;
    var cx: f32;
    var local_2: f32;
    var local_3: f32;
    var visible: f32;
    var drift: f32;
    var cell: vec2<f32>;
    var center_2: vec2<f32>;
    var cuv: vec2<f32>;
    var h_2: f32;
    var t: f32;
    var r2_: f32;
    var travel: f32;
    var crumble: f32;
    var pos: vec2<f32>;
    var local_4: vec2<f32>;
    var size: f32;
    var feather: f32;
    var a_1: f32;

    uv_1 = uv;
    if true {
        local = vec2<f32>(0.98893636f, -0.14834046f);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e30 = local;
    d_1 = _e30;
    let _e32 = d_1;
    let _e35 = d_1;
    n = vec2<f32>(-(_e32.y), _e35.x);
    let _e39 = uv_1;
    let _e43 = gl_ratio;
    fp = ((_e39 - vec2(0.5f)) * vec2<f32>(_e43, 1f));
    let _e49 = fp;
    let _e50 = d_1;
    let _e52 = fp;
    let _e53 = n;
    let _e56 = s_2;
    g = (vec2<f32>(dot(_e49, _e50), dot(_e52, _e53)) / vec2(_e56));
    let _e61 = gl_ratio;
    let _e62 = d_1;
    let _e66 = d_1;
    let _e71 = s_2;
    halfLength_2 = ((0.5f * ((_e61 * abs(_e62.x)) + abs(_e66.y))) / _e71);
    let _e77 = s_2;
    reach = min((0.33749998f / _e77), 60f);
    let _e82 = g;
    px = floor(_e82.x);
    let _e86 = g;
    own = floor(_e86);
    let _e89 = gl_progress;
    let _e90 = own;
    let _e94 = own;
    let _e95 = x_hash12_(_e94);
    let _e96 = halfLength_2;
    let _e97 = s_2;
    let _e98 = x_release((_e90 + vec2(0.5f)), _e95, _e96, _e97);
    if (_e89 > _e98) {
        let _e100 = uv_1;
        let _e101 = gl_to(_e100);
        local_1 = _e101;
    } else {
        let _e102 = uv_1;
        let _e103 = gl_from(_e102);
        local_1 = _e103;
    }
    let _e105 = local_1;
    under = _e105;
    loop {
        let _e114 = i_2;
        if !((_e114 < x_CANDIDATES)) {
            break;
        }
        {
            let _e120 = i_2;
            fi = f32(_e120);
            let _e123 = px;
            let _e124 = fi;
            cx = (_e123 - _e124);
            let _e127 = i_2;
            if (_e127 >= 26i) {
                {
                    let _e132 = px;
                    let _e139 = fi;
                    cx = ((floor((_e132 / 4f)) * 4f) - (4f * ((_e139 - 26f) + 8f)));
                }
            } else {
                let _e149 = i_2;
                if (_e149 >= x_NEAR) {
                    {
                        let _e151 = px;
                        let _e158 = fi;
                        cx = ((floor((_e151 / 2f)) * 2f) - (2f * ((_e158 - 17f) + 8f)));
                    }
                }
            }
            let _e166 = cx;
            if ((_e166 - (floor((_e166 / 4f)) * 4f)) < 0.5f) {
                local_3 = 63f;
            } else {
                let _e175 = cx;
                if ((_e175 - (floor((_e175 / 2f)) * 2f)) < 0.5f) {
                    local_2 = 31f;
                } else {
                    local_2 = 15f;
                }
                let _e186 = local_2;
                local_3 = _e186;
            }
            let _e188 = local_3;
            visible = _e188;
            let _e191 = cx;
            let _e192 = s_2;
            let _e196 = x_gust(((_e191 * _e192) * 4f));
            drift = (0.3f * _e196);
            let _e199 = cx;
            let _e200 = g;
            let _e202 = drift;
            let _e203 = g;
            let _e205 = cx;
            cell = vec2<f32>(_e199, floor((_e200.y - (_e202 * ((_e203.x - _e205) - 0.5f)))));
            let _e214 = cell;
            center_2 = (_e214 + vec2(0.5f));
            let _e219 = center_2;
            let _e221 = d_1;
            let _e223 = center_2;
            let _e225 = n;
            let _e228 = s_2;
            let _e230 = gl_ratio;
            cuv = (((((_e219.x * _e221) + (_e223.y * _e225)) * _e228) / vec2<f32>(_e230, 1f)) + vec2(0.5f));
            let _e238 = cuv;
            let _e242 = cuv;
            let _e247 = cuv;
            let _e252 = cuv;
            if ((((_e238.x < 0f) || (_e242.x > 1f)) || (_e247.y < 0f)) || (_e252.y > 1f)) {
                continue;
            }
            let _e257 = cell;
            let _e258 = x_hash12_(_e257);
            h_2 = _e258;
            let _e260 = gl_progress;
            let _e261 = center_2;
            let _e262 = h_2;
            let _e263 = halfLength_2;
            let _e264 = s_2;
            let _e265 = x_release(_e261, _e262, _e263, _e264);
            t = ((_e260 - _e265) / x_LIFE);
            let _e269 = t;
            let _e272 = t;
            if ((_e269 <= 0f) || (_e272 >= 1f)) {
                continue;
            }
            let _e276 = h_2;
            r2_ = fract((_e276 * 13.7f));
            let _e281 = reach;
            let _e284 = r2_;
            let _e288 = t;
            let _e292 = t;
            travel = (((_e281 * (0.4f + (0.6f * _e284))) * _e288) * (0.2f + (0.8f * _e292)));
            let _e299 = t;
            crumble = smoothstep(0f, 0.25f, _e299);
            let _e302 = center_2;
            let _e303 = travel;
            let _e304 = h_2;
            let _e312 = crumble;
            let _e315 = drift;
            let _e316 = travel;
            pos = (_e302 + vec2<f32>((_e303 + (((fract((_e304 * 71.1f)) - 0.5f) * 0.3f) * _e312)), (_e315 * _e316)));
            let _e321 = g;
            let _e322 = pos;
            local_4 = abs((_e321 - _e322));
            let _e330 = t;
            let _e336 = h_2;
            let _e340 = crumble;
            size = mix(0.5f, ((0.3f * (1f - (0.5f * _e330))) * (0.6f + (0.4f * _e336))), _e340);
            let _e345 = crumble;
            feather = (0.001f + (0.12f * _e345));
            let _e350 = size;
            let _e351 = feather;
            let _e353 = size;
            let _e354 = local_4;
            let _e356 = local_4;
            let _e364 = t;
            let _e370 = visible;
            let _e372 = visible;
            let _e373 = travel;
            a_1 = (((1f - smoothstep((_e350 - _e351), _e353, max(_e354.x, _e356.y))) * (1f - smoothstep(0.15f, 1f, _e364))) * (1f - smoothstep((0.6f * _e370), _e372, _e373)));
            let _e378 = a_1;
            let _e379 = cover;
            if (_e378 > _e379) {
                {
                    let _e381 = a_1;
                    cover = _e381;
                    let _e382 = cuv;
                    grainUV = _e382;
                }
            }
        }
        continuing {
            let _e117 = i_2;
            i_2 = (_e117 + 1i);
        }
    }
    let _e383 = under;
    let _e384 = grainUV;
    let _e385 = gl_from(_e384);
    let _e386 = cover;
    return mix(_e383, _e385, vec4(_e386));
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

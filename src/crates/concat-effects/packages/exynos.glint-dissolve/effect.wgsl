// Glint Dissolve: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_size: f32 = 0.15f;
const x_threshold: f32 = 0.6f;
const x_intensity: f32 = 2f;
const x_diagonals: bool = false;
const x_rotation: f32 = 0f;
const x_rainbow: f32 = 0.35f;
const x_tint: vec3<f32> = vec3<f32>(1f, 0.95f, 0.85f);
const x_REACH: f32 = 6f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e14 = v_1;
    v3_ = fract((vec3<f32>(_e14.xyx) * 0.1031f));
    let _e21 = v3_;
    let _e22 = v3_;
    let _e23 = v3_;
    v3_ = (_e21 + vec3(dot(_e22, (_e23.yzx + vec3(33.33f)))));
    let _e31 = v3_;
    let _e33 = v3_;
    let _e36 = v3_;
    return fract(((_e31.x + _e33.y) * _e36.z));
}

fn x_ray(d: vec2<f32>, len: f32, width: f32) -> f32 {
    var d_1: vec2<f32>;
    var len_1: f32;
    var width_1: f32;
    var a: f32;
    var fall: f32;
    var w: f32;

    d_1 = d;
    len_1 = len;
    width_1 = width;
    let _e18 = d_1;
    let _e21 = len_1;
    a = (abs(_e18.x) / _e21);
    let _e24 = a;
    if (_e24 >= 1f) {
        return 0f;
    }
    let _e29 = a;
    let _e32 = a;
    fall = ((1f - _e29) * (1f - _e32));
    let _e36 = width_1;
    let _e39 = a;
    w = (_e36 * (1f - (0.7f * _e39)));
    let _e44 = fall;
    let _e45 = d_1;
    let _e48 = d_1;
    let _e51 = w;
    let _e52 = w;
    return (_e44 * exp(((-(_e45.y) * _e48.y) / (_e51 * _e52))));
}

fn x_spectrum(a_1: f32) -> vec3<f32> {
    var a_2: f32;

    a_2 = a_1;
    let _e17 = a_2;
    return (vec3(0.5f) + (0.5f * cos((6.2831855f * (vec3(_e17) + vec3<f32>(0f, 0.33f, 0.67f))))));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var t: f32;
    var amount: f32;
    var m: f32;
    var local: vec4<f32>;
    var fromColor: vec4<f32>;
    var toColor: vec4<f32>;
    var c: vec4<f32>;
    var base: vec3<f32>;
    var cell: f32 = 0.025f;
    var ang: f32 = 0f;
    var cs: vec2<f32>;
    var aspect: vec2<f32>;
    var o: vec2<f32>;
    var q: vec2<f32>;
    var home: vec2<f32>;
    var width_2: f32;
    var light: vec3<f32> = vec3(0f);
    var k: i32 = 0i;
    var fk: f32;
    var off: vec2<f32>;
    var local_1: f32;
    var local_2: f32;
    var local_3: f32;
    var id: vec2<f32>;
    var h0_: f32;
    var h1_: f32;
    var h2_: f32;
    var h3_: f32;
    var center: vec2<f32>;
    var cw: vec2<f32>;
    var st: vec2<f32>;
    var turn: f32;
    var local_4: vec4<f32>;
    var src: vec4<f32>;
    var lum: f32;
    var knee: f32;
    var b: f32;
    var twinkle: f32;
    var len_2: f32;
    var d_2: vec2<f32>;
    var r: f32;
    var star: f32;
    var e: vec2<f32>;
    var cr: f32;
    var along: f32;
    var hue: vec3<f32>;
    var col: vec3<f32>;

    uv_1 = uv;
    let _e14 = gl_progress;
    p = _e14;
    let _e18 = p;
    t = (1f - abs(((2f * _e18) - 1f)));
    let _e25 = t;
    let _e27 = t;
    amount = (_e25 * (2f - _e27));
    let _e33 = p;
    m = smoothstep(0.42f, 0.58f, _e33);
    let _e36 = amount;
    if (_e36 <= 0f) {
        let _e39 = m;
        if (_e39 < 0.5f) {
            let _e42 = uv_1;
            let _e43 = gl_from(_e42);
            local = _e43;
        } else {
            let _e44 = uv_1;
            let _e45 = gl_to(_e44);
            local = _e45;
        }
        let _e47 = local;
        return _e47;
    }
    let _e48 = uv_1;
    let _e49 = gl_from(_e48);
    fromColor = _e49;
    let _e51 = uv_1;
    let _e52 = gl_to(_e51);
    toColor = _e52;
    let _e54 = fromColor;
    let _e56 = fromColor;
    let _e58 = (_e54.xyz * _e56.w);
    let _e59 = fromColor;
    let _e65 = toColor;
    let _e67 = toColor;
    let _e69 = (_e65.xyz * _e67.w);
    let _e70 = toColor;
    let _e76 = m;
    c = mix(vec4<f32>(_e58.x, _e58.y, _e58.z, _e59.w), vec4<f32>(_e69.x, _e69.y, _e69.z, _e70.w), vec4(_e76));
    let _e80 = c;
    if (_e80.w <= 0f) {
        return vec4(0f);
    }
    let _e86 = c;
    let _e88 = c;
    base = (_e86.xyz / vec3(_e88.w));
    let _e100 = ang;
    let _e102 = ang;
    cs = vec2<f32>(cos(_e100), sin(_e102));
    let _e106 = gl_ratio;
    aspect = vec2<f32>(_e106, 1f);
    let _e110 = uv_1;
    let _e114 = aspect;
    o = ((_e110 - vec2(0.5f)) * _e114);
    let _e117 = o;
    let _e119 = cs;
    let _e122 = o;
    let _e124 = cs;
    let _e128 = o;
    let _e130 = cs;
    let _e133 = o;
    let _e135 = cs;
    let _e140 = cell;
    q = (vec2<f32>(((_e117.x * _e119.x) + (_e122.y * _e124.y)), ((_e128.y * _e130.x) - (_e133.x * _e135.y))) / vec2(_e140));
    let _e144 = q;
    home = floor(_e144);
    let _e148 = cell;
    width_2 = min((0.0022f / _e148), 0.07f);
    loop {
        let _e158 = k;
        if !((_e158 < 29i)) {
            break;
        }
        {
            let _e165 = k;
            fk = f32(_e165);
            off = vec2(0f);
            let _e171 = k;
            let _e174 = k;
            if ((_e171 >= 1i) && (_e174 <= 12i)) {
                let _e178 = fk;
                if (_e178 < 7f) {
                    let _e181 = fk;
                    local_1 = (_e181 - 7f);
                } else {
                    let _e184 = fk;
                    local_1 = (_e184 - 6f);
                }
                let _e188 = local_1;
                off = vec2<f32>(_e188, 0f);
            } else {
                let _e191 = k;
                let _e194 = k;
                if ((_e191 >= 13i) && (_e194 <= 24i)) {
                    let _e199 = fk;
                    if (_e199 < 19f) {
                        let _e202 = fk;
                        local_2 = (_e202 - 19f);
                    } else {
                        let _e205 = fk;
                        local_2 = (_e205 - 18f);
                    }
                    let _e209 = local_2;
                    off = vec2<f32>(0f, _e209);
                } else {
                    let _e211 = k;
                    if (_e211 >= 25i) {
                        let _e214 = fk;
                        let _e224 = fk;
                        if (_e224 < 27f) {
                            local_3 = -1f;
                        } else {
                            local_3 = 1f;
                        }
                        let _e231 = local_3;
                        off = vec2<f32>((((_e214 - (floor((_e214 / 2f)) * 2f)) * 2f) - 1f), _e231);
                    }
                }
            }
            let _e233 = off;
            let _e236 = off;
            let _e240 = amount;
            if (max(abs(_e233.x), abs(_e236.y)) > ((x_REACH * _e240) + 1f)) {
                continue;
            }
            let _e245 = home;
            let _e246 = off;
            id = (_e245 + _e246);
            let _e249 = id;
            let _e253 = x_hash12_((_e249 + vec2(89.5f)));
            if (_e253 > 0.55f) {
                continue;
            }
            let _e256 = id;
            let _e260 = x_hash12_((_e256 + vec2(0.5f)));
            h0_ = _e260;
            let _e262 = id;
            let _e266 = x_hash12_((_e262 + vec2(19.5f)));
            h1_ = _e266;
            let _e268 = id;
            let _e272 = x_hash12_((_e268 + vec2(41.5f)));
            h2_ = _e272;
            let _e274 = id;
            let _e278 = x_hash12_((_e274 + vec2(67.5f)));
            h3_ = _e278;
            let _e280 = id;
            let _e285 = h0_;
            let _e286 = h1_;
            center = ((_e280 + vec2(0.5f)) + (0.6f * (vec2<f32>(_e285, _e286) - vec2(0.5f))));
            let _e294 = center;
            let _e295 = cell;
            cw = (_e294 * _e295);
            let _e298 = cw;
            let _e300 = cs;
            let _e303 = cw;
            let _e305 = cs;
            let _e309 = cw;
            let _e311 = cs;
            let _e314 = cw;
            let _e316 = cs;
            let _e321 = aspect;
            st = ((vec2<f32>(((_e298.x * _e300.x) - (_e303.y * _e305.y)), ((_e309.x * _e311.y) + (_e314.y * _e316.x))) / _e321) + vec2(0.5f));
            let _e327 = st;
            let _e331 = st;
            let _e336 = st;
            let _e341 = st;
            if ((((_e327.x < 0f) || (_e331.x > 1f)) || (_e336.y < 0f)) || (_e341.y > 1f)) {
                continue;
            }
            let _e348 = h3_;
            turn = (0.15f + (0.7f * _e348));
            let _e352 = m;
            let _e353 = turn;
            if (_e352 < _e353) {
                let _e355 = st;
                let _e356 = gl_from(_e355);
                local_4 = _e356;
            } else {
                let _e357 = st;
                let _e358 = gl_to(_e357);
                local_4 = _e358;
            }
            let _e360 = local_4;
            src = _e360;
            let _e362 = src;
            let _e369 = src;
            lum = (dot(_e362.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) * _e369.w);
            let _e378 = h2_;
            knee = (x_threshold + (0.32f * _e378));
            let _e382 = knee;
            let _e383 = knee;
            let _e392 = lum;
            b = smoothstep(_e382, ((_e383 + 0.08f) + 0.001f), _e392);
            let _e395 = b;
            if (_e395 <= 0f) {
                continue;
            }
            let _e401 = h2_;
            let _e403 = h0_;
            let _e405 = p;
            let _e414 = m;
            let _e415 = turn;
            twinkle = ((0.6f + (0.4f * sin((6.2831855f * (_e401 + ((1.5f + _e403) * _e405)))))) * smoothstep(0f, 0.12f, abs((_e414 - _e415))));
            let _e421 = amount;
            let _e425 = b;
            let _e431 = h1_;
            let _e433 = h1_;
            let _e439 = twinkle;
            len_2 = ((((x_REACH * _e421) * (0.45f + (0.55f * _e425))) * (0.3f + ((0.7f * _e431) * _e433))) * (0.85f + (0.15f * _e439)));
            let _e444 = q;
            let _e445 = center;
            d_2 = (_e444 - _e445);
            let _e448 = d_2;
            r = length(_e448);
            let _e451 = d_2;
            let _e452 = len_2;
            let _e453 = width_2;
            let _e454 = x_ray(_e451, _e452, _e453);
            let _e455 = d_2;
            let _e457 = len_2;
            let _e458 = width_2;
            let _e459 = x_ray(_e455.yx, _e457, _e458);
            star = (_e454 + _e459);
            if x_diagonals {
                {
                    let _e462 = d_2;
                    let _e464 = d_2;
                    let _e467 = d_2;
                    let _e469 = d_2;
                    e = (vec2<f32>((_e462.x + _e464.y), (_e467.x - _e469.y)) * 0.70710677f);
                    let _e476 = star;
                    let _e478 = e;
                    let _e480 = len_2;
                    let _e482 = width_2;
                    let _e483 = x_ray(_e478, (0.25f * _e480), _e482);
                    let _e484 = e;
                    let _e487 = len_2;
                    let _e489 = width_2;
                    let _e490 = x_ray(_e484.yx, (0.25f * _e487), _e489);
                    star = (_e476 + (0.5f * (_e483 + _e490)));
                }
            }
            let _e494 = r;
            let _e496 = len_2;
            cr = (_e494 / (0.08f * _e496));
            let _e500 = star;
            let _e501 = cr;
            let _e503 = cr;
            let _e507 = r;
            star = (_e500 + (exp((-(_e501) * _e503)) + (0.3f * exp((-(_e507) / 0.2f)))));
            let _e515 = r;
            let _e516 = len_2;
            along = (_e515 / _e516);
            let _e522 = along;
            let _e524 = h0_;
            let _e526 = x_spectrum(((1.3f * _e522) + _e524));
            let _e529 = along;
            hue = mix(vec3(1f), _e526, vec3((x_rainbow * smoothstep(0.05f, 0.4f, _e529))));
            let _e535 = src;
            let _e537 = src;
            let _e539 = src;
            let _e541 = src;
            col = mix((_e535.xyz / vec3(max(max(_e537.x, max(_e539.y, _e541.z)), 0.001f))), vec3(1f), vec3(0.6f));
            let _e555 = light;
            let _e556 = b;
            let _e557 = twinkle;
            let _e559 = star;
            let _e561 = hue;
            let _e563 = col;
            light = (_e555 + ((((_e556 * _e557) * _e559) * _e561) * _e563));
        }
        continuing {
            let _e162 = k;
            k = (_e162 + 1i);
        }
    }
    let _e566 = light;
    let _e577 = amount;
    let _e579 = amount;
    light = (_e566 * ((vec3<f32>(2f, 1.9f, 1.7f) * _e577) * _e579));
    let _e583 = light;
    light = (vec3(1f) - exp(-(_e583)));
    let _e588 = base;
    let _e589 = light;
    let _e591 = base;
    let _e592 = light;
    let _e599 = clamp(((_e588 + _e589) - (_e591 * _e592)), vec3(0f), vec3(1f));
    let _e600 = c;
    return vec4<f32>(_e599.x, _e599.y, _e599.z, _e600.w);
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

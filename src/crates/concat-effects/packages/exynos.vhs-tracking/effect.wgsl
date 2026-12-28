// Vhs Tracking: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_bands: i32 = 3i;
const x_noise: f32 = 0.6f;
const x_bleed: f32 = 0.5f;
const x_wobble: f32 = 0.5f;
const x_LINES: f32 = 220f;
const x_FRAMES: f32 = 40f;
const x_BAND: f32 = 0.11f;
const x_STRIP: f32 = 0.06f;
const x_TAPS: i32 = 6i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var v3_: vec3<f32>;

    v_1 = v;
    let _e15 = v_1;
    v3_ = fract((vec3<f32>(_e15.xyx) * 0.1031f));
    let _e22 = v3_;
    let _e23 = v3_;
    let _e24 = v3_;
    v3_ = (_e22 + vec3(dot(_e23, (_e24.yzx + vec3(33.33f)))));
    let _e32 = v3_;
    let _e34 = v3_;
    let _e37 = v3_;
    return fract(((_e32.x + _e34.y) * _e37.z));
}

fn x_mirror(v_2: vec2<f32>) -> vec2<f32> {
    var v_3: vec2<f32>;

    v_3 = v_2;
    let _e17 = v_3;
    let _e19 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e17 - (floor((_e17 / _e19)) * _e19)))));
}

fn x_tape(p: vec2<f32>, fresh: bool) -> vec4<f32> {
    var p_1: vec2<f32>;
    var fresh_1: bool;
    var local: vec4<f32>;
    var c: vec4<f32>;

    p_1 = p;
    fresh_1 = fresh;
    let _e17 = p_1;
    let _e18 = x_mirror(_e17);
    p_1 = _e18;
    let _e19 = fresh_1;
    if _e19 {
        let _e20 = p_1;
        let _e21 = gl_to(_e20);
        local = _e21;
    } else {
        let _e22 = p_1;
        let _e23 = gl_from(_e22);
        local = _e23;
    }
    let _e25 = local;
    c = _e25;
    let _e27 = c;
    let _e29 = c;
    let _e31 = (_e27.xyz * _e29.w);
    let _e32 = c;
    return vec4<f32>(_e31.x, _e31.y, _e31.z, _e32.w);
}

fn x_luma(c_1: vec3<f32>) -> f32 {
    var c_2: vec3<f32>;

    c_2 = c_1;
    let _e15 = c_2;
    return dot(_e15, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn x_bandDensity(y: f32, c_3: f32, w: f32, jitter: f32) -> f32 {
    var y_1: f32;
    var c_4: f32;
    var w_1: f32;
    var jitter_1: f32;
    var d: f32;

    y_1 = y;
    c_4 = c_3;
    w_1 = w;
    jitter_1 = jitter;
    let _e21 = y_1;
    let _e22 = c_4;
    let _e25 = w_1;
    let _e28 = jitter_1;
    d = ((abs((_e21 - _e22)) / _e25) + (0.35f * _e28));
    let _e35 = d;
    return (1f - smoothstep(0f, 1f, _e35));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var h: f32;
    var env: f32;
    var f: f32;
    var flash: f32;
    var frame: f32;
    var line: f32;
    var jitter_2: f32;
    var c0_: f32;
    var fresh_2: bool;
    var dens: f32;
    var tear: f32;
    var i: i32 = 1i;
    var k: f32;
    var w_2: f32;
    var speed: f32;
    var cy: f32;
    var rowTear: f32;
    var dx: f32;
    var strip: f32;
    var q: vec2<f32>;
    var c_5: vec4<f32>;
    var len: f32;
    var avg: vec4<f32>;
    var i_1: i32 = 0i;
    var u_4: f32;
    var chroma: vec3<f32>;
    var rgb: vec3<f32>;
    var cell: vec2<f32>;
    var n: f32;
    var amount: f32;
    var local_1: f32;
    var snow: f32;
    var g: f32;
    var local_2: f32;
    var local_3: f32;
    var dark: f32;
    var group: f32;
    var drop: f32;

    uv_1 = uv;
    let _e18 = gl_progress;
    h = clamp((2.5f * (1f - abs(((2f * _e18) - 1f)))), 0f, 1f);
    let _e29 = h;
    let _e30 = h;
    let _e34 = h;
    env = ((_e29 * _e30) * (3f - (2f * _e34)));
    let _e40 = gl_progress;
    f = clamp((1f - (abs((_e40 - 0.5f)) / 0.04f)), 0f, 1f);
    let _e51 = f;
    let _e52 = f;
    let _e56 = f;
    flash = ((_e51 * _e52) * (3f - (2f * _e56)));
    let _e61 = gl_progress;
    frame = floor((_e61 * x_FRAMES));
    let _e65 = uv_1;
    line = floor((_e65.y * x_LINES));
    let _e70 = line;
    let _e71 = frame;
    let _e75 = x_hash12_(vec2<f32>(_e70, (_e71 + 7f)));
    jitter_2 = (_e75 - 0.5f);
    let _e88 = gl_progress;
    c0_ = mix(1.132f, -0.132f, _e88);
    let _e91 = uv_1;
    let _e93 = c0_;
    let _e97 = jitter_2;
    fresh_2 = (_e91.y > (_e93 + (0.088f * _e97)));
    let _e102 = uv_1;
    let _e104 = c0_;
    let _e105 = jitter_2;
    let _e106 = x_bandDensity(_e102.y, _e104, x_BAND, _e105);
    dens = _e106;
    let _e111 = uv_1;
    let _e113 = c0_;
    tear = (1f - smoothstep(0f, 1f, (abs((_e111.y - _e113)) / 0.275f)));
    loop {
        let _e125 = i;
        if !((_e125 < 4i)) {
            break;
        }
        {
            let _e132 = i;
            if (_e132 < x_bands) {
                {
                    let _e134 = i;
                    k = f32(_e134);
                    let _e139 = k;
                    let _e142 = x_hash12_(vec2<f32>(_e139, 3f));
                    w_2 = (x_BAND * (0.35f + (0.2f * _e142)));
                    let _e149 = k;
                    speed = (1.3f + (0.9f * _e149));
                    let _e153 = w_2;
                    let _e157 = w_2;
                    let _e160 = k;
                    let _e163 = x_hash12_(vec2<f32>(_e160, 5f));
                    let _e164 = speed;
                    let _e165 = gl_progress;
                    cy = (-(_e153) + ((1f + (2f * _e157)) * fract((_e163 - (_e164 * _e165)))));
                    let _e172 = dens;
                    let _e174 = uv_1;
                    let _e176 = cy;
                    let _e177 = w_2;
                    let _e178 = jitter_2;
                    let _e179 = x_bandDensity(_e174.y, _e176, _e177, _e178);
                    dens = max(_e172, (0.6f * _e179));
                    let _e182 = tear;
                    let _e187 = uv_1;
                    let _e189 = cy;
                    let _e193 = w_2;
                    tear = max(_e182, (0.5f * (1f - smoothstep(0f, 1f, (abs((_e187.y - _e189)) / (2.5f * _e193))))));
                }
            }
        }
        continuing {
            let _e129 = i;
            i = (_e129 + 1i);
        }
    }
    let _e200 = dens;
    let _e201 = env;
    dens = (_e200 * _e201);
    let _e203 = tear;
    let _e204 = env;
    tear = (_e203 * _e204);
    let _e206 = uv_1;
    let _e212 = frame;
    let _e216 = x_hash12_(vec2<f32>(floor(((_e206.y * x_LINES) * 0.5f)), (_e212 + 31f)));
    rowTear = (_e216 - 0.5f);
    let _e220 = env;
    let _e223 = uv_1;
    let _e227 = gl_progress;
    let _e234 = jitter_2;
    dx = ((x_wobble * _e220) * ((0.006f * sin(((_e223.y * 7f) + (_e227 * 23f)))) + (0.004f * _e234)));
    let _e239 = dx;
    let _e245 = tear;
    let _e249 = rowTear;
    dx = (_e239 + (((0.72f * _e245) * 0.18f) * _e249));
    let _e252 = env;
    let _e255 = uv_1;
    strip = (_e252 * (1f - smoothstep(0f, x_STRIP, _e255.y)));
    let _e261 = dx;
    let _e262 = strip;
    let _e266 = uv_1;
    let _e275 = frame;
    let _e278 = x_hash12_(vec2<f32>(_e275, 41f));
    dx = (_e261 + ((_e262 * (0.03f + (0.06f * (1f - (_e266.y / x_STRIP))))) * (0.6f + (0.8f * _e278))));
    let _e283 = uv_1;
    let _e285 = dx;
    let _e287 = uv_1;
    q = vec2<f32>((_e283.x + _e285), _e287.y);
    let _e291 = q;
    let _e292 = fresh_2;
    let _e293 = x_tape(_e291, _e292);
    c_5 = _e293;
    let _e295 = c_5;
    if (_e295.w <= 0f) {
        return vec4(0f);
    }
    let _e303 = dens;
    let _e307 = env;
    len = ((x_bleed * (0.02f + (0.05f * _e303))) * _e307);
    let _e310 = c_5;
    avg = _e310;
    let _e312 = len;
    if (_e312 > 0f) {
        {
            avg = vec4(0f);
            loop {
                let _e319 = i_1;
                if !((_e319 < x_TAPS)) {
                    break;
                }
                {
                    let _e325 = i_1;
                    u_4 = ((f32(_e325) + 0.5f) / 6f);
                    let _e333 = avg;
                    let _e334 = q;
                    let _e335 = len;
                    let _e337 = u_4;
                    let _e343 = fresh_2;
                    let _e344 = x_tape((_e334 - vec2<f32>((_e335 * (0.4f + _e337)), 0f)), _e343);
                    avg = (_e333 + _e344);
                }
                continuing {
                    let _e322 = i_1;
                    i_1 = (_e322 + 1i);
                }
            }
            let _e346 = avg;
            avg = (_e346 / vec4(6f));
        }
    }
    let _e351 = avg;
    let _e353 = avg;
    let _e355 = x_luma(_e353.xyz);
    let _e358 = avg;
    chroma = ((_e351.xyz - vec3(_e355)) / vec3(max(_e358.w, 0.00001f)));
    let _e365 = c_5;
    let _e367 = x_luma(_e365.xyz);
    let _e368 = chroma;
    let _e369 = c_5;
    rgb = (vec3(_e367) + (_e368 * _e369.w));
    let _e375 = rgb;
    let _e376 = rgb;
    let _e377 = x_luma(_e376);
    let _e380 = dens;
    rgb = mix(_e375, vec3(_e377), vec3((0.6f * _e380)));
    let _e384 = uv_1;
    let _e389 = gl_ratio;
    let _e392 = jitter_2;
    let _e396 = line;
    cell = vec2<f32>(floor(((((_e384.x * x_LINES) * 0.3f) * _e389) + (40f * _e392))), _e396);
    let _e399 = cell;
    let _e400 = frame;
    let _e406 = x_hash12_((_e399 + (_e400 * vec2<f32>(37f, 17f))));
    n = _e406;
    let _e409 = dens;
    let _e412 = strip;
    let _e417 = flash;
    amount = clamp(((x_noise * max((1.3f * _e409), (0.8f * _e412))) + (0.35f * _e417)), 0f, 1f);
    let _e424 = amount;
    if (_e424 > 0f) {
        let _e428 = amount;
        let _e432 = amount;
        let _e435 = n;
        local_1 = smoothstep((1f - _e428), (1f - (0.6f * _e432)), _e435);
    } else {
        local_1 = 0f;
    }
    let _e439 = local_1;
    snow = _e439;
    let _e441 = snow;
    let _e444 = cell;
    let _e446 = frame;
    let _e449 = x_hash12_((_e444.yx + vec2(_e446)));
    snow = (_e441 * (0.55f + (0.45f * _e449)));
    let _e453 = uv_1;
    let _e456 = gl_ratio;
    let _e459 = line;
    let _e461 = frame;
    let _e467 = x_hash12_((vec2<f32>(floor(((_e453.x * x_LINES) * _e456)), _e459) + (_e461 * vec2<f32>(13f, 29f))));
    g = _e467;
    let _e469 = snow;
    let _e470 = amount;
    if (_e470 > 0f) {
        let _e476 = amount;
        let _e480 = g;
        local_2 = (0.7f * smoothstep((1f - (0.4f * _e476)), 1f, _e480));
    } else {
        local_2 = 0f;
    }
    let _e485 = local_2;
    snow = max(_e469, _e485);
    let _e487 = g;
    let _e489 = amount;
    if (_e487 < (0.1f * _e489)) {
        let _e493 = amount;
        local_3 = min((10f * _e493), 1f);
    } else {
        local_3 = 0f;
    }
    let _e499 = local_3;
    dark = _e499;
    let _e501 = uv_1;
    group = floor(((_e501.y * x_LINES) / 3f));
    let _e510 = flash;
    let _e513 = group;
    let _e514 = uv_1;
    let _e519 = group;
    let _e520 = frame;
    let _e522 = x_hash12_(vec2<f32>(_e519, _e520));
    let _e526 = frame;
    let _e531 = x_hash12_(vec2<f32>(_e513, (floor(((_e514.x * 6f) + (5f * _e522))) + (_e526 * 7f))));
    drop = step((1f - (0.15f * _e510)), _e531);
    let _e534 = rgb;
    let _e537 = dark;
    rgb = (_e534 * (1f - (0.5f * _e537)));
    let _e541 = snow;
    let _e543 = amount;
    snow = (_e541 * min((10f * _e543), 1f));
    let _e548 = rgb;
    let _e549 = snow;
    let _e550 = drop;
    let _e553 = flash;
    let _e559 = c_5;
    let _e561 = rgb;
    rgb = (_e548 + (clamp(((_e549 + _e550) + (0.12f * _e553)), 0f, 1f) * (vec3(_e559.w) - _e561)));
    let _e566 = rgb;
    let _e567 = c_5;
    let _e575 = clamp((_e566 / vec3(_e567.w)), vec3(0f), vec3(1f));
    let _e576 = c_5;
    return vec4<f32>(_e575.x, _e575.y, _e575.z, _e576.w);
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

// Inside Cube: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(1f, 0f);
const x_fov: f32 = 90f;
const x_shading: f32 = 0.6f;
const x_background: vec4<f32> = vec4<f32>(0.09f, 0.09f, 0.1f, 1f);
const x_PI: f32 = 3.1415927f;
const x_EDGE: f32 = 0.002f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_premultiply(c: vec4<f32>) -> vec4<f32> {
    var c_1: vec4<f32>;

    c_1 = c;
    let _e12 = c_1;
    let _e14 = c_1;
    let _e16 = (_e12.xyz * _e14.w);
    let _e17 = c_1;
    return vec4<f32>(_e16.x, _e16.y, _e16.z, _e17.w);
}

fn x_cornerShadow(dist: f32, size: f32) -> f32 {
    var dist_1: f32;
    var size_1: f32;
    var k: f32;

    dist_1 = dist;
    size_1 = size;
    let _e16 = size_1;
    let _e17 = dist_1;
    k = (1f - smoothstep(0f, _e16, _e17));
    let _e21 = k;
    let _e22 = k;
    return (_e21 * _e22);
}

fn x_wallColor(l: vec2<f32>, incoming: bool, vertical: bool, s: f32) -> vec4<f32> {
    var l_1: vec2<f32>;
    var incoming_1: bool;
    var vertical_1: bool;
    var s_1: f32;
    var h: vec2<f32>;
    var local: vec2<f32>;
    var p: vec2<f32>;
    var st: vec2<f32>;
    var local_1: vec4<f32>;

    l_1 = l;
    incoming_1 = incoming;
    vertical_1 = vertical;
    s_1 = s;
    let _e18 = l_1;
    let _e20 = s_1;
    let _e22 = l_1;
    h = vec2<f32>((_e18.x * _e20), _e22.y);
    let _e26 = vertical_1;
    if _e26 {
        let _e27 = h;
        local = _e27.yx;
    } else {
        let _e29 = h;
        local = _e29;
    }
    let _e31 = local;
    p = _e31;
    let _e33 = p;
    let _e34 = gl_ratio;
    st = clamp(((_e33 / vec2<f32>(_e34, 1f)) + vec2(0.5f)), vec2(0f), vec2(1f));
    let _e47 = incoming_1;
    if _e47 {
        let _e48 = st;
        let _e49 = gl_to(_e48);
        local_1 = _e49;
    } else {
        let _e50 = st;
        let _e51 = gl_from(_e50);
        local_1 = _e51;
    }
    let _e53 = local_1;
    let _e54 = x_premultiply(_e53);
    return _e54;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var vertical_2: bool = false;
    var local_2: f32;
    var local_3: f32;
    var s_2: f32;
    var p_1: vec2<f32>;
    var local_4: vec2<f32>;
    var q: vec2<f32>;
    var local_5: f32;
    var A: f32;
    var local_6: f32;
    var B: f32;
    var F: f32;
    var e: f32;
    var th: f32;
    var c_2: f32;
    var sn: f32;
    var amount: f32;
    var aa: f32;
    var shadow: f32;
    var cam: vec2<f32>;
    var d: vec2<f32>;
    var P: vec2<f32>;
    var sc: f32;
    var local_7: f32;
    var tf: f32;
    var af: f32;
    var lf: vec2<f32>;
    var local_8: f32;
    var ti: f32;
    var ai: f32;
    var li: vec2<f32>;
    var size_2: f32;
    var edgeF: f32;
    var edgeI: f32;
    var shadeF: f32;
    var shadeI: f32;
    var wF: f32;
    var covF: f32;
    var covI: f32;
    var local_9: vec4<f32>;
    var colF: vec4<f32>;
    var local_10: vec4<f32>;
    var colI: vec4<f32>;
    var bg: vec4<f32>;
    var cov: f32;
    var tb: f32;
    var fl: vec2<f32>;
    var edgeB: f32;
    var col: vec4<f32>;
    var local_11: vec4<f32>;

    uv_1 = uv;
    let _e22 = vertical_2;
    if _e22 {
        local_2 = 0f;
    } else {
        local_2 = 1f;
    }
    let _e30 = local_2;
    if (_e30 < 0f) {
        local_3 = -1f;
    } else {
        local_3 = 1f;
    }
    let _e37 = local_3;
    s_2 = _e37;
    let _e39 = uv_1;
    let _e43 = gl_ratio;
    p_1 = ((_e39 - vec2(0.5f)) * vec2<f32>(_e43, 1f));
    let _e48 = vertical_2;
    if _e48 {
        let _e49 = p_1;
        local_4 = _e49.yx;
    } else {
        let _e51 = p_1;
        local_4 = _e51;
    }
    let _e53 = local_4;
    q = _e53;
    let _e56 = q;
    let _e58 = s_2;
    q.x = (_e56.x * _e58);
    let _e60 = vertical_2;
    if _e60 {
        local_5 = 0.5f;
    } else {
        let _e63 = gl_ratio;
        local_5 = (0.5f * _e63);
    }
    let _e66 = local_5;
    A = _e66;
    let _e68 = vertical_2;
    if _e68 {
        let _e70 = gl_ratio;
        local_6 = (0.5f * _e70);
    } else {
        local_6 = 0.5f;
    }
    let _e74 = local_6;
    B = _e74;
    let _e76 = A;
    F = (_e76 / 1f);
    let _e89 = gl_progress;
    e = smoothstep(0f, 1f, _e89);
    let _e95 = e;
    th = (1.5707964f * _e95);
    let _e98 = th;
    c_2 = cos(_e98);
    let _e101 = th;
    sn = sin(_e101);
    let _e104 = e;
    amount = max(sin((x_PI * _e104)), 0f);
    let _e112 = amount;
    aa = ((x_EDGE * min(1f, (40f * _e112))) + 0.000001f);
    let _e121 = amount;
    shadow = (x_shading * min(1f, (4f * _e121)));
    let _e126 = A;
    let _e127 = F;
    let _e129 = e;
    cam = (((_e126 - _e127) * _e129) * vec2<f32>(1f, -1f));
    let _e137 = q;
    let _e139 = c_2;
    let _e141 = F;
    let _e142 = sn;
    let _e145 = F;
    let _e146 = c_2;
    let _e148 = q;
    let _e150 = sn;
    d = vec2<f32>(((_e137.x * _e139) + (_e141 * _e142)), ((_e145 * _e146) - (_e148.x * _e150)));
    let _e155 = A;
    let _e156 = F;
    let _e158 = cam;
    P = (vec2<f32>(_e155, _e156) - _e158);
    let _e161 = F;
    let _e162 = P;
    let _e164 = c_2;
    let _e166 = P;
    let _e168 = sn;
    let _e172 = P;
    let _e174 = sn;
    let _e176 = P;
    let _e178 = c_2;
    sc = ((_e161 * ((_e162.x * _e164) - (_e166.y * _e168))) / max(((_e172.x * _e174) + (_e176.y * _e178)), 0.000001f));
    let _e185 = d;
    if (_e185.y > 0.000001f) {
        let _e189 = F;
        let _e190 = cam;
        let _e193 = d;
        local_7 = ((_e189 - _e190.y) / _e193.y);
    } else {
        local_7 = 1000000f;
    }
    let _e198 = local_7;
    tf = _e198;
    let _e200 = cam;
    let _e202 = tf;
    let _e203 = d;
    af = (_e200.x + (_e202 * _e203.x));
    let _e208 = af;
    let _e209 = q;
    let _e211 = tf;
    lf = vec2<f32>(_e208, (_e209.y * _e211));
    let _e215 = d;
    if (_e215.x > 0.000001f) {
        let _e219 = A;
        let _e220 = cam;
        let _e223 = d;
        local_8 = ((_e219 - _e220.x) / _e223.x);
    } else {
        local_8 = 1000000f;
    }
    let _e228 = local_8;
    ti = _e228;
    let _e230 = F;
    let _e231 = A;
    let _e233 = cam;
    let _e235 = ti;
    let _e236 = d;
    ai = ((_e230 - _e231) - (_e233.y + (_e235 * _e236.y)));
    let _e242 = ai;
    let _e243 = q;
    let _e245 = ti;
    li = vec2<f32>(_e242, (_e243.y * _e245));
    let _e250 = A;
    let _e251 = B;
    size_2 = (0.8f * min(_e250, _e251));
    let _e255 = A;
    let _e256 = af;
    let _e258 = size_2;
    let _e259 = x_cornerShadow((_e255 - _e256), _e258);
    let _e261 = B;
    let _e262 = lf;
    let _e266 = size_2;
    let _e267 = x_cornerShadow((_e261 - abs(_e262.y)), _e266);
    edgeF = (_e259 + (0.5f * _e267));
    let _e271 = ai;
    let _e272 = A;
    let _e274 = size_2;
    let _e275 = x_cornerShadow((_e271 + _e272), _e274);
    let _e277 = B;
    let _e278 = li;
    let _e282 = size_2;
    let _e283 = x_cornerShadow((_e277 - abs(_e278.y)), _e282);
    edgeI = (_e275 + (0.5f * _e283));
    let _e292 = c_2;
    let _e298 = shadow;
    let _e300 = edgeF;
    shadeF = ((1f - (0.48000002f * (1f - _e292))) * (1f - ((0.7f * _e298) * min(_e300, 1f))));
    let _e312 = sn;
    let _e318 = shadow;
    let _e320 = edgeI;
    shadeI = ((1f - (0.48000002f * (1f - _e312))) * (1f - ((0.7f * _e318) * min(_e320, 1f))));
    let _e328 = sc;
    let _e329 = q;
    let _e332 = aa;
    wF = clamp((0.5f + ((_e328 - _e329.x) / _e332)), 0f, 1f);
    let _e339 = wF;
    let _e341 = B;
    let _e342 = tf;
    let _e344 = q;
    let _e348 = aa;
    let _e356 = af;
    let _e357 = A;
    let _e359 = d;
    let _e362 = tf;
    let _e363 = F;
    let _e365 = aa;
    covF = ((_e339 * clamp((0.5f + (((_e341 / _e342) - abs(_e344.y)) / _e348)), 0f, 1f)) * clamp((0.5f + (((_e356 + _e357) * _e359.y) / ((_e362 * _e363) * _e365))), 0f, 1f));
    let _e375 = wF;
    let _e378 = B;
    let _e379 = ti;
    let _e381 = q;
    let _e385 = aa;
    let _e393 = A;
    let _e394 = ai;
    let _e396 = d;
    let _e399 = ti;
    let _e400 = F;
    let _e402 = aa;
    covI = (((1f - _e375) * clamp((0.5f + (((_e378 / _e379) - abs(_e381.y)) / _e385)), 0f, 1f)) * clamp((0.5f + (((_e393 - _e394) * _e396.x) / ((_e399 * _e400) * _e402))), 0f, 1f));
    let _e411 = covF;
    if (_e411 > 0f) {
        let _e414 = lf;
        let _e416 = vertical_2;
        let _e417 = s_2;
        let _e418 = x_wallColor(_e414, false, _e416, _e417);
        local_9 = _e418;
    } else {
        local_9 = vec4(0f);
    }
    let _e422 = local_9;
    colF = _e422;
    let _e424 = covI;
    if (_e424 > 0f) {
        let _e427 = li;
        let _e429 = vertical_2;
        let _e430 = s_2;
        let _e431 = x_wallColor(_e427, true, _e429, _e430);
        local_10 = _e431;
    } else {
        local_10 = vec4(0f);
    }
    let _e435 = local_10;
    colI = _e435;
    let _e437 = colF;
    let _e439 = colF;
    let _e441 = shadeF;
    let _e442 = (_e439.xyz * _e441);
    colF.x = _e442.x;
    colF.y = _e442.y;
    colF.z = _e442.z;
    let _e449 = colI;
    let _e451 = colI;
    let _e453 = shadeI;
    let _e454 = (_e451.xyz * _e453);
    colI.x = _e454.x;
    colI.y = _e454.y;
    colI.z = _e454.z;
    let _e461 = x_premultiply(x_background);
    bg = _e461;
    let _e463 = covF;
    let _e464 = covI;
    cov = (_e463 + _e464);
    let _e467 = cov;
    if (_e467 < 1f) {
        {
            let _e470 = B;
            let _e471 = q;
            let _e477 = tf;
            let _e478 = ti;
            tb = min((_e470 / max(abs(_e471.y), 0.000001f)), min(_e477, _e478));
            let _e482 = cam;
            let _e483 = tb;
            let _e484 = d;
            fl = (_e482 + (_e483 * _e484));
            let _e488 = F;
            let _e489 = fl;
            let _e492 = size_2;
            let _e493 = x_cornerShadow((_e488 - _e489.y), _e492);
            let _e494 = A;
            let _e495 = fl;
            let _e498 = size_2;
            let _e499 = x_cornerShadow((_e494 - _e495.x), _e498);
            edgeB = (_e493 + _e499);
            let _e502 = bg;
            let _e504 = bg;
            let _e508 = shadow;
            let _e510 = edgeB;
            let _e515 = (_e504.xyz * (1f - ((0.5f * _e508) * min(_e510, 1f))));
            bg.x = _e515.x;
            bg.y = _e515.y;
            bg.z = _e515.z;
        }
    }
    let _e522 = colF;
    let _e523 = covF;
    let _e525 = colI;
    let _e526 = covI;
    let _e529 = bg;
    let _e531 = cov;
    col = (((_e522 * _e523) + (_e525 * _e526)) + (_e529 * (1f - _e531)));
    let _e536 = col;
    if (_e536.w > 0f) {
        let _e540 = col;
        let _e542 = col;
        let _e545 = (_e540.xyz / vec3(_e542.w));
        let _e546 = col;
        local_11 = vec4<f32>(_e545.x, _e545.y, _e545.z, _e546.w);
    } else {
        local_11 = vec4(0f);
    }
    let _e555 = local_11;
    return _e555;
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

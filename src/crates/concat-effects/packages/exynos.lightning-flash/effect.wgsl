// Lightning Flash: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_bolts: i32 = 2i;
const x_strike: f32 = 0.55f;
const x_seed: f32 = 0f;
const x_color: vec3<f32> = vec3<f32>(0.75f, 0.85f, 1f);
const x_glow: f32 = 0.5f;
const x_flashes: i32 = 3i;
const x_LEADER: f32 = 0.3f;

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

fn x_jag(s: f32, k: f32) -> f32 {
    var s_1: f32;
    var k_1: f32;
    var i: f32;

    s_1 = s;
    k_1 = k;
    let _e15 = s_1;
    i = floor(_e15);
    let _e18 = i;
    let _e19 = k_1;
    let _e21 = x_hash(vec2<f32>(_e18, _e19));
    let _e22 = i;
    let _e25 = k_1;
    let _e27 = x_hash(vec2<f32>((_e22 + 1f), _e25));
    let _e28 = s_1;
    return (mix(_e21, _e27, fract(_e28)) - 0.5f);
}

fn x_zigzag(y: f32, k_2: f32) -> f32 {
    var y_1: f32;
    var k_3: f32;

    y_1 = y;
    k_3 = k_2;
    let _e15 = gl_ratio;
    let _e19 = y_1;
    let _e22 = k_3;
    let _e23 = x_jag((_e19 * 5f), _e22);
    let _e26 = y_1;
    let _e29 = k_3;
    let _e32 = x_jag((_e26 * 13f), (_e29 + 1f));
    let _e36 = y_1;
    let _e39 = k_3;
    let _e42 = x_jag((_e36 * 31f), (_e39 + 2f));
    let _e46 = y_1;
    let _e49 = k_3;
    let _e52 = x_jag((_e46 * 67f), (_e49 + 3f));
    return (min(_e15, 1f) * ((((0.15f * _e23) + (0.06f * _e32)) + (0.03f * _e42)) + (0.012f * _e52)));
}

fn x_boltX(y_2: f32, x0_: f32, x1_: f32, y1_: f32, z0_: f32, z1_: f32, k_4: f32) -> f32 {
    var y_3: f32;
    var x0_1: f32;
    var x1_1: f32;
    var y1_1: f32;
    var z0_1: f32;
    var z1_1: f32;
    var k_5: f32;
    var t: f32;

    y_3 = y_2;
    x0_1 = x0_;
    x1_1 = x1_;
    y1_1 = y1_;
    z0_1 = z0_;
    z1_1 = z1_;
    k_5 = k_4;
    let _e26 = y_3;
    let _e29 = y1_1;
    t = ((1f - _e26) / (1f - _e29));
    let _e33 = x0_1;
    let _e34 = z0_1;
    let _e36 = x1_1;
    let _e37 = z1_1;
    let _e39 = t;
    let _e41 = y_3;
    let _e42 = k_5;
    let _e43 = x_zigzag(_e41, _e42);
    return (mix((_e33 - _e34), (_e36 - _e37), _e39) + _e43);
}

fn x_branchX(y_4: f32, xb: f32, yb: f32, zb: f32, dir: f32, k_6: f32) -> f32 {
    var y_5: f32;
    var xb_1: f32;
    var yb_1: f32;
    var zb_1: f32;
    var dir_1: f32;
    var k_7: f32;

    y_5 = y_4;
    xb_1 = xb;
    yb_1 = yb;
    zb_1 = zb;
    dir_1 = dir;
    k_7 = k_6;
    let _e23 = xb_1;
    let _e24 = dir_1;
    let _e25 = yb_1;
    let _e26 = y_5;
    let _e31 = y_5;
    let _e32 = k_7;
    let _e33 = x_zigzag(_e31, _e32);
    let _e34 = zb_1;
    return ((_e23 + (_e24 * (_e25 - _e26))) + (0.6f * (_e33 - _e34)));
}

fn x_curveDist(q: vec2<f32>, x: f32, slope: f32, outside: f32) -> f32 {
    var q_1: vec2<f32>;
    var x_1: f32;
    var slope_1: f32;
    var outside_1: f32;
    var dx: f32;
    var d: f32;

    q_1 = q;
    x_1 = x;
    slope_1 = slope;
    outside_1 = outside;
    let _e19 = q_1;
    let _e21 = x_1;
    dx = abs((_e19.x - _e21));
    let _e25 = dx;
    let _e27 = slope_1;
    let _e28 = slope_1;
    let _e35 = dx;
    d = (_e25 * mix(inverseSqrt((1f + (_e27 * _e28))), 1f, smoothstep(0f, 0.08f, _e35)));
    let _e40 = d;
    let _e41 = outside_1;
    return length(vec2<f32>(_e40, max(_e41, 0f)));
}

fn x_pulse(p_2: f32, t0_: f32, hold: f32, decay: f32) -> f32 {
    var p_3: f32;
    var t0_1: f32;
    var hold_1: f32;
    var decay_1: f32;
    var x_2: f32;

    p_3 = p_2;
    t0_1 = t0_;
    hold_1 = hold;
    decay_1 = decay;
    let _e19 = p_3;
    let _e20 = t0_1;
    x_2 = (_e19 - _e20);
    let _e23 = x_2;
    if (_e23 < 0f) {
        let _e29 = x_2;
        return smoothstep(-0.012f, 0f, _e29);
    }
    let _e31 = x_2;
    let _e32 = hold_1;
    let _e37 = decay_1;
    return exp((-(max((_e31 - _e32), 0f)) / _e37));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_4: f32;
    var q_2: vec2<f32>;
    var k0_: f32 = 0f;
    var local: i32;
    var local_1: i32;
    var nb: i32;
    var local_2: i32;
    var local_3: i32;
    var nf: i32;
    var local_4: i32;
    var cut: i32;
    var flash: f32 = 0f;
    var lit: f32 = 0f;
    var tCut: f32 = x_LEADER;
    var tLast: f32 = x_LEADER;
    var t_1: f32 = x_LEADER;
    var i_1: i32 = 0i;
    var isCut: bool;
    var local_5: f32;
    var local_6: f32;
    var amp: f32;
    var local_7: f32;
    var local_8: f32;
    var s_2: f32;
    var local_9: f32;
    var stutter: f32;
    var whiteout: f32;
    var local_10: f32;
    var tail: f32;
    var grow: f32;
    var faint: f32;
    var local_11: f32;
    var boltLight: f32;
    var core: f32 = 0f;
    var halo: f32 = 0f;
    var near: f32 = 10f;
    var lightsOn: bool;
    var b: i32 = 0i;
    var fb: f32;
    var kb: f32;
    var x1_2: f32;
    var y1_2: f32;
    var bright: f32;
    var local_12: f32;
    var roomy: f32;
    var cramped: bool;
    var local_13: f32;
    var side: f32;
    var local_14: f32;
    var dist: f32;
    var x0_2: f32;
    var tip: f32;
    var e: f32;
    var z0_2: f32;
    var z1_2: f32;
    var x_3: f32;
    var slope_2: f32;
    var d_1: f32;
    var w: f32;
    var j: i32;
    var fj: f32;
    var kj: f32;
    var tb: f32;
    var yb_2: f32;
    var len: f32;
    var local_15: f32;
    var dir_2: f32;
    var xb_2: f32;
    var zb_2: f32;
    var bx: f32;
    var bs: f32;
    var bd: f32;
    var along: f32;
    var fade: f32;
    var bw: f32;
    var m: f32;
    var c: vec4<f32> = vec4(0f);
    var a: vec4<f32>;
    var a_1: vec4<f32>;
    var col: vec3<f32>;
    var live: f32;
    var dim: f32;
    var f: f32;
    var g: f32 = 1f;
    var light: vec3<f32>;

    uv_1 = uv;
    let _e13 = gl_progress;
    p_4 = _e13;
    let _e15 = uv_1;
    let _e17 = gl_ratio;
    let _e19 = uv_1;
    q_2 = vec2<f32>((_e15.x * _e17), _e19.y);
    if false {
        local_1 = 1i;
    } else {
        if false {
            local = 3i;
        } else {
            local = x_bolts;
        }
        let _e37 = local;
        local_1 = _e37;
    }
    let _e39 = local_1;
    nb = _e39;
    if false {
        local_3 = 1i;
    } else {
        if false {
            local_2 = 4i;
        } else {
            local_2 = x_flashes;
        }
        let _e50 = local_2;
        local_3 = _e50;
    }
    let _e52 = local_3;
    nf = _e52;
    let _e54 = nf;
    if (_e54 > 1i) {
        local_4 = 1i;
    } else {
        local_4 = 0i;
    }
    let _e60 = local_4;
    cut = _e60;
    loop {
        let _e71 = i_1;
        if !((_e71 < 4i)) {
            break;
        }
        {
            let _e78 = i_1;
            let _e79 = nf;
            if (_e78 < _e79) {
                {
                    let _e81 = i_1;
                    let _e82 = cut;
                    isCut = (_e81 == _e82);
                    let _e85 = isCut;
                    if _e85 {
                        local_6 = 1f;
                    } else {
                        let _e87 = i_1;
                        let _e88 = cut;
                        if (_e87 < _e88) {
                            local_5 = 0.55f;
                        } else {
                            let _e93 = i_1;
                            let _e94 = cut;
                            local_5 = (0.7f * pow(0.75f, f32(((_e93 - _e94) - 1i))));
                        }
                        let _e102 = local_5;
                        local_6 = _e102;
                    }
                    let _e104 = local_6;
                    amp = _e104;
                    let _e106 = amp;
                    let _e107 = p_4;
                    let _e108 = t_1;
                    let _e109 = isCut;
                    if _e109 {
                        local_7 = 0.025f;
                    } else {
                        local_7 = 0.004f;
                    }
                    let _e113 = local_7;
                    let _e114 = isCut;
                    if _e114 {
                        local_8 = 0.03f;
                    } else {
                        local_8 = 0.022f;
                    }
                    let _e118 = local_8;
                    let _e119 = x_pulse(_e107, _e108, _e113, _e118);
                    s_2 = (_e106 * _e119);
                    let _e122 = flash;
                    let _e123 = s_2;
                    flash = max(_e122, _e123);
                    let _e125 = lit;
                    let _e126 = p_4;
                    let _e127 = t_1;
                    let _e130 = x_pulse(_e126, _e127, 0.01f, 0.045f);
                    lit = max(_e125, _e130);
                    let _e132 = isCut;
                    if _e132 {
                        let _e133 = t_1;
                        tCut = _e133;
                    }
                    let _e134 = t_1;
                    tLast = _e134;
                    let _e135 = t_1;
                    let _e136 = isCut;
                    if _e136 {
                        local_9 = 0.12f;
                    } else {
                        local_9 = 0.08f;
                    }
                    let _e140 = local_9;
                    let _e142 = i_1;
                    let _e144 = k0_;
                    let _e148 = x_hash(vec2<f32>(f32(_e142), (_e144 + 5f)));
                    t_1 = (_e135 + (_e140 + (0.04f * _e148)));
                }
            }
        }
        continuing {
            let _e75 = i_1;
            i_1 = (_e75 + 1i);
        }
    }
    let _e154 = p_4;
    let _e158 = k0_;
    let _e162 = x_hash(vec2<f32>(floor((_e154 * 70f)), (_e158 + 9f)));
    stutter = mix(0.7f, 1f, _e162);
    let _e165 = flash;
    let _e166 = stutter;
    flash = (_e165 * _e166);
    let _e168 = p_4;
    let _e169 = tCut;
    let _e172 = x_pulse(_e168, _e169, 0.025f, 0.02f);
    whiteout = _e172;
    let _e174 = p_4;
    let _e175 = tLast;
    if (_e174 > _e175) {
        let _e177 = p_4;
        let _e178 = tLast;
        let _e186 = p_4;
        let _e187 = tLast;
        local_10 = (exp((-((_e177 - _e178)) / 0.1f)) * smoothstep(0.03f, 0.06f, (_e186 - _e187)));
    } else {
        local_10 = 0f;
    }
    let _e193 = local_10;
    tail = _e193;
    let _e195 = flash;
    let _e197 = tail;
    let _e200 = p_4;
    let _e204 = k0_;
    let _e208 = x_hash(vec2<f32>(floor((_e200 * 40f)), (_e204 + 13f)));
    flash = max(_e195, ((0.35f * _e197) * step(0.45f, _e208)));
    let _e212 = p_4;
    grow = clamp((_e212 / x_LEADER), 0f, 1f);
    let _e218 = grow;
    let _e224 = grow;
    grow = ((floor((_e218 * 7f)) + smoothstep(0f, 1f, fract((_e224 * 7f)))) / 7f);
    let _e235 = p_4;
    let _e239 = k0_;
    let _e243 = x_hash(vec2<f32>(floor((_e235 * 50f)), (_e239 + 11f)));
    faint = (0.5f * mix(0.6f, 1f, _e243));
    let _e247 = p_4;
    if (_e247 < x_LEADER) {
        let _e249 = faint;
        let _e252 = p_4;
        local_11 = (_e249 * smoothstep(0f, 0.06f, _e252));
    } else {
        let _e255 = lit;
        let _e256 = stutter;
        let _e258 = faint;
        let _e259 = p_4;
        local_11 = max((_e255 * _e256), (_e258 * exp((-((_e259 - x_LEADER)) / 0.12f))));
    }
    let _e268 = local_11;
    boltLight = _e268;
    let _e270 = boltLight;
    let _e272 = flash;
    let _e274 = tail;
    boltLight = max(_e270, ((0.6f * _e272) * _e274));
    let _e277 = boltLight;
    let _e279 = tLast;
    let _e282 = tLast;
    let _e285 = p_4;
    boltLight = (_e277 * (1f - smoothstep((_e279 + 0.1f), (_e282 + 0.3f), _e285)));
    let _e295 = boltLight;
    let _e298 = flash;
    lightsOn = ((_e295 > 0f) || (_e298 > 0f));
    loop {
        let _e305 = b;
        if !((_e305 < 3i)) {
            break;
        }
        {
            let _e312 = b;
            let _e313 = nb;
            let _e315 = lightsOn;
            if ((_e312 < _e313) && _e315) {
                {
                    let _e317 = b;
                    fb = f32(_e317);
                    let _e320 = k0_;
                    let _e321 = fb;
                    kb = (_e320 + (_e321 * 17f));
                    let _e326 = gl_ratio;
                    x1_2 = (x_strike * _e326);
                    y1_2 = -0.05f;
                    bright = 1f;
                    let _e334 = b;
                    if (_e334 > 0i) {
                        {
                            if false {
                                local_12 = 1f;
                            } else {
                                local_12 = -1f;
                            }
                            let _e344 = local_12;
                            roomy = _e344;
                            cramped = false;
                            let _e354 = b;
                            let _e357 = cramped;
                            if ((_e354 == 1i) || _e357) {
                                let _e359 = roomy;
                                local_13 = _e359;
                            } else {
                                let _e360 = roomy;
                                local_13 = -(_e360);
                            }
                            let _e363 = local_13;
                            side = _e363;
                            let _e365 = b;
                            let _e368 = cramped;
                            if ((_e365 == 2i) && _e368) {
                                local_14 = 0.5f;
                            } else {
                                local_14 = 0.22f;
                            }
                            let _e373 = local_14;
                            dist = _e373;
                            let _e375 = x1_2;
                            let _e376 = side;
                            let _e377 = gl_ratio;
                            let _e379 = dist;
                            let _e381 = fb;
                            let _e382 = kb;
                            let _e384 = x_hash(vec2<f32>(_e381, _e382));
                            let _e390 = gl_ratio;
                            let _e393 = gl_ratio;
                            x1_2 = clamp((_e375 + ((_e376 * _e377) * (_e379 + (0.12f * _e384)))), (0.08f * _e390), (0.92f * _e393));
                            let _e398 = fb;
                            let _e399 = kb;
                            let _e403 = x_hash(vec2<f32>(_e398, (_e399 + 1f)));
                            y1_2 = (0.25f + (0.25f * _e403));
                            bright = 0.7f;
                        }
                    }
                    let _e407 = x1_2;
                    let _e408 = fb;
                    let _e409 = kb;
                    let _e413 = x_hash(vec2<f32>(_e408, (_e409 + 2f)));
                    let _e418 = gl_ratio;
                    let _e424 = gl_ratio;
                    let _e427 = gl_ratio;
                    x0_2 = clamp((_e407 + (((_e413 - 0.5f) * 0.5f) * min(_e418, 1f))), (0.1f * _e424), (0.9f * _e427));
                    let _e432 = y1_2;
                    let _e433 = grow;
                    tip = mix(1.02f, _e432, _e433);
                    e = 0.01f;
                    let _e439 = kb;
                    let _e440 = x_zigzag(1f, _e439);
                    z0_2 = _e440;
                    let _e442 = y1_2;
                    let _e443 = kb;
                    let _e444 = x_zigzag(_e442, _e443);
                    z1_2 = _e444;
                    let _e446 = q_2;
                    let _e448 = x0_2;
                    let _e449 = x1_2;
                    let _e450 = y1_2;
                    let _e451 = z0_2;
                    let _e452 = z1_2;
                    let _e453 = kb;
                    let _e454 = x_boltX(_e446.y, _e448, _e449, _e450, _e451, _e452, _e453);
                    x_3 = _e454;
                    let _e456 = q_2;
                    let _e458 = e;
                    let _e460 = x0_2;
                    let _e461 = x1_2;
                    let _e462 = y1_2;
                    let _e463 = z0_2;
                    let _e464 = z1_2;
                    let _e465 = kb;
                    let _e466 = x_boltX((_e456.y + _e458), _e460, _e461, _e462, _e463, _e464, _e465);
                    let _e467 = q_2;
                    let _e469 = e;
                    let _e471 = x0_2;
                    let _e472 = x1_2;
                    let _e473 = y1_2;
                    let _e474 = z0_2;
                    let _e475 = z1_2;
                    let _e476 = kb;
                    let _e477 = x_boltX((_e467.y - _e469), _e471, _e472, _e473, _e474, _e475, _e476);
                    let _e480 = e;
                    slope_2 = ((_e466 - _e477) / (2f * _e480));
                    let _e484 = q_2;
                    let _e485 = x_3;
                    let _e486 = slope_2;
                    let _e487 = y1_2;
                    let _e488 = tip;
                    let _e490 = q_2;
                    let _e493 = q_2;
                    let _e498 = x_curveDist(_e484, _e485, _e486, max((max(_e487, _e488) - _e490.y), (_e493.y - 1.05f)));
                    d_1 = _e498;
                    let _e500 = near;
                    let _e501 = d_1;
                    near = min(_e500, _e501);
                    let _e506 = fb;
                    w = (0.003f * mix(1f, 0.7f, (_e506 / 2f)));
                    let _e512 = core;
                    let _e513 = bright;
                    let _e514 = d_1;
                    let _e516 = d_1;
                    let _e518 = w;
                    let _e519 = w;
                    core = (_e512 + (_e513 * exp(((-(_e514) * _e516) / (_e518 * _e519)))));
                    let _e525 = halo;
                    let _e526 = bright;
                    let _e528 = d_1;
                    let _e535 = d_1;
                    halo = (_e525 + (_e526 * ((0.7f * exp((-(_e528) * 24f))) + (0.25f * exp((-(_e535) * 6f))))));
                    j = 0i;
                    loop {
                        let _e546 = j;
                        if !((_e546 < 3i)) {
                            break;
                        }
                        {
                            let _e553 = j;
                            fj = f32(_e553);
                            let _e556 = kb;
                            let _e559 = fj;
                            kj = ((_e556 + 3f) + (_e559 * 5f));
                            let _e566 = fj;
                            let _e570 = fj;
                            let _e571 = kj;
                            let _e573 = x_hash(vec2<f32>(_e570, _e571));
                            tb = ((0.12f + (0.2f * _e566)) + (0.15f * _e573));
                            let _e578 = y1_2;
                            let _e579 = tb;
                            yb_2 = mix(1f, _e578, _e579);
                            let _e584 = fj;
                            let _e585 = kj;
                            let _e589 = x_hash(vec2<f32>(_e584, (_e585 + 1f)));
                            let _e593 = tb;
                            let _e597 = y1_2;
                            len = (((0.3f + (0.25f * _e589)) * (1f - _e593)) * (1f - _e597));
                            let _e601 = j;
                            if (_e601 == 1i) {
                                local_15 = -1f;
                            } else {
                                local_15 = 1f;
                            }
                            let _e608 = local_15;
                            let _e611 = fj;
                            let _e612 = kj;
                            let _e616 = x_hash(vec2<f32>(_e611, (_e612 + 2f)));
                            let _e620 = gl_ratio;
                            dir_2 = ((_e608 * (0.2f + (0.45f * _e616))) * min(_e620, 1f));
                            let _e625 = yb_2;
                            let _e626 = x0_2;
                            let _e627 = x1_2;
                            let _e628 = y1_2;
                            let _e629 = z0_2;
                            let _e630 = z1_2;
                            let _e631 = kb;
                            let _e632 = x_boltX(_e625, _e626, _e627, _e628, _e629, _e630, _e631);
                            xb_2 = _e632;
                            let _e634 = yb_2;
                            let _e635 = kj;
                            let _e636 = x_zigzag(_e634, _e635);
                            zb_2 = _e636;
                            let _e638 = q_2;
                            let _e640 = xb_2;
                            let _e641 = yb_2;
                            let _e642 = zb_2;
                            let _e643 = dir_2;
                            let _e644 = kj;
                            let _e645 = x_branchX(_e638.y, _e640, _e641, _e642, _e643, _e644);
                            bx = _e645;
                            let _e647 = q_2;
                            let _e649 = e;
                            let _e651 = xb_2;
                            let _e652 = yb_2;
                            let _e653 = zb_2;
                            let _e654 = dir_2;
                            let _e655 = kj;
                            let _e656 = x_branchX((_e647.y + _e649), _e651, _e652, _e653, _e654, _e655);
                            let _e657 = q_2;
                            let _e659 = e;
                            let _e661 = xb_2;
                            let _e662 = yb_2;
                            let _e663 = zb_2;
                            let _e664 = dir_2;
                            let _e665 = kj;
                            let _e666 = x_branchX((_e657.y - _e659), _e661, _e662, _e663, _e664, _e665);
                            let _e669 = e;
                            bs = ((_e656 - _e666) / (2f * _e669));
                            let _e673 = q_2;
                            let _e674 = bx;
                            let _e675 = bs;
                            let _e676 = yb_2;
                            let _e677 = len;
                            let _e679 = tip;
                            let _e681 = q_2;
                            let _e684 = q_2;
                            let _e686 = yb_2;
                            let _e689 = x_curveDist(_e673, _e674, _e675, max((max((_e676 - _e677), _e679) - _e681.y), (_e684.y - _e686)));
                            bd = _e689;
                            let _e691 = near;
                            let _e692 = bd;
                            near = min(_e691, _e692);
                            let _e694 = yb_2;
                            let _e695 = q_2;
                            let _e698 = len;
                            along = clamp(((_e694 - _e695.y) / _e698), 0f, 1f);
                            let _e704 = bright;
                            let _e707 = along;
                            fade = (_e704 * (1f - (0.8f * _e707)));
                            let _e712 = w;
                            let _e715 = along;
                            bw = (_e712 * mix(0.8f, 0.4f, _e715));
                            let _e719 = core;
                            let _e720 = fade;
                            let _e721 = bd;
                            let _e723 = bd;
                            let _e725 = bw;
                            let _e726 = bw;
                            core = (_e719 + (_e720 * exp(((-(_e721) * _e723) / (_e725 * _e726)))));
                            let _e732 = halo;
                            let _e733 = fade;
                            let _e737 = bd;
                            let _e744 = bd;
                            halo = (_e732 + ((_e733 * 0.6f) * ((0.7f * exp((-(_e737) * 24f))) + (0.25f * exp((-(_e744) * 6f))))));
                        }
                        continuing {
                            let _e550 = j;
                            j = (_e550 + 1i);
                        }
                    }
                }
            }
        }
        continuing {
            let _e309 = b;
            b = (_e309 + 1i);
        }
    }
    let _e753 = tCut;
    let _e754 = tCut;
    let _e757 = p_4;
    m = smoothstep(_e753, (_e754 + 0.025f), _e757);
    let _e763 = m;
    if (_e763 < 1f) {
        {
            let _e766 = uv_1;
            let _e767 = gl_from(_e766);
            a = _e767;
            let _e769 = c;
            let _e771 = m;
            let _e773 = a;
            let _e775 = a;
            let _e777 = (_e773.xyz * _e775.w);
            let _e778 = a;
            c = (_e769 + ((1f - _e771) * vec4<f32>(_e777.x, _e777.y, _e777.z, _e778.w)));
        }
    }
    let _e786 = m;
    if (_e786 > 0f) {
        {
            let _e789 = uv_1;
            let _e790 = gl_to(_e789);
            a_1 = _e790;
            let _e792 = c;
            let _e793 = m;
            let _e794 = a_1;
            let _e796 = a_1;
            let _e798 = (_e794.xyz * _e796.w);
            let _e799 = a_1;
            c = (_e792 + (_e793 * vec4<f32>(_e798.x, _e798.y, _e798.z, _e799.w)));
        }
    }
    let _e807 = c;
    if (_e807.w <= 0f) {
        return vec4(0f);
    }
    let _e813 = c;
    let _e815 = c;
    col = (_e813.xyz / vec3(_e815.w));
    let _e822 = p_4;
    let _e827 = p_4;
    live = (smoothstep(0f, 0.03f, _e822) * (1f - smoothstep(0.85f, 1f, _e827)));
    let _e834 = p_4;
    let _e838 = tCut;
    let _e839 = tLast;
    let _e842 = p_4;
    dim = ((0.4f * smoothstep(0f, x_LEADER, _e834)) * (1f - smoothstep(_e838, (_e839 + 0.15f), _e842)));
    let _e847 = flash;
    let _e850 = near;
    let _e860 = flash;
    f = (_e847 * mix((0.6f + (0.4f * exp((-(_e850) * 4f)))), 1f, smoothstep(0.6f, 1f, _e860)));
    let _e865 = col;
    let _e867 = dim;
    let _e868 = live;
    col = (_e865 * (1f - (_e867 * _e868)));
    let _e872 = col;
    let _e875 = f;
    let _e877 = live;
    let _e882 = f;
    let _e884 = live;
    col = ((_e872 * (1f + ((2.5f * _e875) * _e877))) + (x_color * ((1.1f * _e882) * _e884)));
    let _e903 = core;
    let _e909 = g;
    let _e911 = halo;
    light = (((mix(x_color, vec3(1f), vec3(0.75f)) * min(_e903, 1.5f)) * 1.6f) + ((x_color * _e909) * _e911));
    let _e915 = col;
    let _e916 = light;
    let _e917 = boltLight;
    let _e919 = live;
    col = (_e915 + ((_e916 * _e917) * _e919));
    let _e922 = col;
    let _e926 = whiteout;
    let _e928 = live;
    col = mix(_e922, vec3(1f), vec3(((0.92f * _e926) * _e928)));
    let _e932 = col;
    let _e937 = clamp(_e932, vec3(0f), vec3(1f));
    let _e938 = c;
    return vec4<f32>(_e937.x, _e937.y, _e937.z, _e938.w);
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

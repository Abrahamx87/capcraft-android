// Prisms: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_slats: i32 = 8i;
const x_stagger: f32 = 0.45f;
const x_perspective: f32 = 1f;
const x_shading: f32 = 0.6f;
const x_horizontal: bool = false;
const x_backColor: vec4<f32> = vec4<f32>(0f, 0f, 0f, 1f);
const x_PI: f32 = 3.1415927f;
const x_EDGE: f32 = 0.002f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var n: f32 = 8f;
    var local: f32;
    var a: f32;
    var local_1: f32;
    var b: f32;
    var local_2: f32;
    var hw: f32;
    var k: f32;
    var local_3: f32;
    var bScale: f32;
    var near1_: vec4<f32> = vec4(0f);
    var near2_: vec4<f32> = vec4(0f);
    var cover1_: f32 = 0f;
    var cover2_: f32 = 0f;
    var z1_: f32 = -2f;
    var z2_: f32 = -2f;
    var d: i32 = -1i;
    var i: f32;
    var local_4: f32;
    var order: f32;
    var t: f32;
    var c: f32;
    var s: f32;
    var edge: f32;
    var x: f32;
    var f: i32;
    var local_5: f32;
    var cf: f32;
    var local_6: f32;
    var u_4: f32;
    var local_7: f32;
    var z: f32;
    var scale: f32;
    var y: f32;
    var local_8: f32;
    var outer: f32;
    var cover: f32;
    var sa: f32;
    var local_9: vec2<f32>;
    var p: vec2<f32>;
    var local_10: vec4<f32>;
    var img: vec4<f32>;
    var local_11: f32;
    var lambert: f32;
    var color: vec4<f32>;

    uv_1 = uv;
    if x_horizontal {
        let _e17 = uv_1;
        local = _e17.y;
    } else {
        let _e19 = uv_1;
        local = _e19.x;
    }
    let _e22 = local;
    a = _e22;
    if x_horizontal {
        let _e24 = uv_1;
        local_1 = _e24.x;
    } else {
        let _e26 = uv_1;
        local_1 = _e26.y;
    }
    let _e29 = local_1;
    b = _e29;
    let _e32 = n;
    if x_horizontal {
        local_2 = 1f;
    } else {
        let _e35 = gl_ratio;
        local_2 = _e35;
    }
    let _e37 = local_2;
    hw = ((0.5f / _e32) * _e37);
    let _e40 = hw;
    k = min((x_perspective * _e40), 0.5f);
    if x_horizontal {
        let _e45 = gl_ratio;
        local_3 = _e45;
    } else {
        local_3 = 1f;
    }
    let _e48 = local_3;
    bScale = _e48;
    loop {
        let _e69 = d;
        if !((_e69 <= 1i)) {
            break;
        }
        {
            let _e76 = a;
            let _e77 = n;
            let _e80 = d;
            i = (floor((_e76 * _e77)) + f32(_e80));
            let _e84 = i;
            let _e87 = i;
            let _e88 = n;
            if ((_e84 < 0f) || (_e87 > (_e88 - 1f))) {
                continue;
            }
            if x_horizontal {
                let _e93 = n;
                let _e96 = i;
                local_4 = ((_e93 - 1f) - _e96);
            } else {
                let _e98 = i;
                local_4 = _e98;
            }
            let _e100 = local_4;
            let _e101 = n;
            order = (_e100 / (_e101 - 1f));
            let _e106 = gl_progress;
            let _e107 = order;
            t = clamp(((_e106 - (x_stagger * _e107)) / 0.55f), 0f, 1f);
            let _e118 = t;
            let _e119 = t;
            let _e120 = t;
            let _e124 = t;
            t = mix(_e118, ((_e119 * _e120) * (3f - (2f * _e124))), 0.7f);
            let _e133 = t;
            c = cos((1.5707964f * _e133));
            let _e140 = t;
            s = sin((1.5707964f * _e140));
            let _e146 = s;
            let _e148 = c;
            edge = ((x_EDGE * min(1f, ((20f * _e146) * _e148))) + 0.000001f);
            let _e156 = a;
            let _e157 = n;
            let _e159 = i;
            x = ((2f * ((_e156 * _e157) - _e159)) - 1f);
            f = 0i;
            loop {
                let _e167 = f;
                if !((_e167 < 2i)) {
                    break;
                }
                {
                    let _e174 = f;
                    if (_e174 == 0i) {
                        let _e177 = c;
                        local_5 = _e177;
                    } else {
                        let _e178 = s;
                        local_5 = _e178;
                    }
                    let _e180 = local_5;
                    cf = _e180;
                    let _e182 = cf;
                    if (_e182 < 0.0001f) {
                        continue;
                    }
                    let _e185 = f;
                    if (_e185 == 0i) {
                        let _e188 = x;
                        let _e189 = s;
                        let _e191 = c;
                        local_6 = ((_e188 + _e189) / _e191);
                    } else {
                        let _e193 = x;
                        let _e194 = c;
                        let _e196 = s;
                        local_6 = ((_e193 - _e194) / _e196);
                    }
                    let _e199 = local_6;
                    u_4 = _e199;
                    let _e201 = f;
                    if (_e201 == 0i) {
                        let _e204 = u_4;
                        let _e205 = s;
                        let _e207 = c;
                        local_7 = ((_e204 * _e205) + _e207);
                    } else {
                        let _e209 = s;
                        let _e210 = u_4;
                        let _e211 = c;
                        local_7 = (_e209 - (_e210 * _e211));
                    }
                    let _e215 = local_7;
                    z = _e215;
                    let _e217 = u_4;
                    let _e221 = z;
                    let _e222 = z2_;
                    if ((abs(_e217) > 1f) || (_e221 <= _e222)) {
                        continue;
                    }
                    let _e226 = k;
                    let _e227 = z;
                    scale = (1f - (_e226 * (_e227 - 1f)));
                    let _e233 = b;
                    let _e236 = scale;
                    y = (((_e233 - 0.5f) * _e236) + 0.5f);
                    let _e241 = y;
                    let _e244 = y;
                    if ((_e241 < 0f) || (_e244 > 1f)) {
                        continue;
                    }
                    let _e248 = f;
                    if (_e248 == 0i) {
                        let _e252 = u_4;
                        local_8 = (1f + _e252);
                    } else {
                        let _e255 = u_4;
                        local_8 = (1f - _e255);
                    }
                    let _e258 = local_8;
                    outer = _e258;
                    let _e260 = outer;
                    let _e261 = hw;
                    let _e263 = cf;
                    let _e265 = edge;
                    let _e270 = y;
                    let _e272 = y;
                    let _e275 = bScale;
                    let _e277 = scale;
                    let _e279 = edge;
                    cover = (clamp((((_e260 * _e261) * _e263) / _e265), 0f, 1f) * clamp((((min(_e270, (1f - _e272)) * _e275) / _e277) / _e279), 0f, 1f));
                    let _e286 = i;
                    let _e290 = u_4;
                    let _e293 = n;
                    sa = (((_e286 + 0.5f) + (0.5f * _e290)) / _e293);
                    if x_horizontal {
                        let _e296 = y;
                        let _e297 = sa;
                        local_9 = vec2<f32>(_e296, _e297);
                    } else {
                        let _e299 = sa;
                        let _e300 = y;
                        local_9 = vec2<f32>(_e299, _e300);
                    }
                    let _e303 = local_9;
                    p = _e303;
                    let _e305 = f;
                    if (_e305 == 0i) {
                        let _e308 = p;
                        let _e309 = gl_from(_e308);
                        local_10 = _e309;
                    } else {
                        let _e310 = p;
                        let _e311 = gl_to(_e310);
                        local_10 = _e311;
                    }
                    let _e313 = local_10;
                    img = _e313;
                    let _e315 = f;
                    if (_e315 == 0i) {
                        let _e318 = c;
                        let _e320 = s;
                        local_11 = (_e318 - (0.6f * _e320));
                    } else {
                        let _e323 = s;
                        let _e325 = c;
                        local_11 = (_e323 + (0.6f * _e325));
                    }
                    let _e329 = local_11;
                    lambert = clamp(_e329, 0f, 1f);
                    let _e334 = img;
                    let _e340 = lambert;
                    let _e342 = (_e334.xyz * mix(0.39999998f, 1f, _e340));
                    let _e343 = img;
                    color = vec4<f32>(_e342.x, _e342.y, _e342.z, _e343.w);
                    let _e350 = z;
                    let _e351 = z1_;
                    if (_e350 > _e351) {
                        {
                            let _e353 = near1_;
                            near2_ = _e353;
                            let _e354 = cover1_;
                            cover2_ = _e354;
                            let _e355 = z1_;
                            z2_ = _e355;
                            let _e356 = color;
                            near1_ = _e356;
                            let _e357 = cover;
                            cover1_ = _e357;
                            let _e358 = z;
                            z1_ = _e358;
                        }
                    } else {
                        {
                            let _e359 = color;
                            near2_ = _e359;
                            let _e360 = cover;
                            cover2_ = _e360;
                            let _e361 = z;
                            z2_ = _e361;
                        }
                    }
                }
                continuing {
                    let _e171 = f;
                    f = (_e171 + 1i);
                }
            }
        }
        continuing {
            let _e73 = d;
            d = (_e73 + 1i);
        }
    }
    let _e362 = near2_;
    let _e363 = cover2_;
    let _e366 = near1_;
    let _e367 = cover1_;
    return mix(mix(x_backColor, _e362, vec4(_e363)), _e366, vec4(_e367));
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

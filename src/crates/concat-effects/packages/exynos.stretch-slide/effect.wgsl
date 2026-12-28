// Stretch Slide: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(-1f, 0f);
const x_stretch: f32 = 0.6f;
const x_bounce: f32 = 0.6f;
const x_PI: f32 = 3.1415927f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e12 = v_1;
    let _e14 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e12 - (floor((_e12 / _e14)) * _e14)))));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var dl: f32 = 1f;
    var local: vec2<f32>;
    var d: vec2<f32>;
    var n: vec2<f32>;
    var ext: f32;
    var q: vec2<f32>;
    var s: f32;
    var t: f32;
    var land: f32;
    var m: f32 = 1.8000001f;
    var x: f32;
    var e: f32;
    var w: f32 = 7.853982f;
    var u_4: f32;
    var osc: f32;
    var len: f32;
    var bulge: f32;
    var g: f32;
    var pt: vec2<f32>;
    var b: vec4<f32>;
    var l: f32;
    var k: f32;
    var y: f32;
    var v_2: f32;
    var a: vec4<f32>;
    var local_1: vec4<f32>;

    uv_1 = uv;
    let _e16 = dl;
    if (_e16 > 0.000001f) {
        let _e19 = dl;
        local = (x_direction / vec2(_e19));
    } else {
        local = vec2<f32>(-1f, 0f);
    }
    let _e27 = local;
    d = _e27;
    let _e29 = d;
    let _e32 = d;
    n = vec2<f32>(-(_e29.y), _e32.x);
    let _e36 = d;
    let _e39 = d;
    ext = (abs(_e36.x) + abs(_e39.y));
    let _e44 = uv_1;
    q = (_e44 - vec2(0.5f));
    let _e50 = q;
    let _e51 = d;
    let _e53 = ext;
    s = (0.5f + (dot(_e50, _e51) / _e53));
    let _e57 = gl_progress;
    t = _e57;
    land = mix(1f, 0.5f, x_bounce);
    let _e68 = t;
    let _e69 = land;
    x = clamp((_e68 / _e69), 0f, 1f);
    let _e75 = x;
    let _e76 = x;
    let _e80 = x;
    let _e84 = m;
    let _e85 = x;
    let _e87 = x;
    let _e89 = x;
    e = (((_e75 * _e76) * (3f - (2f * _e80))) + (((_e84 * _e85) * _e87) * (_e89 - 1f)));
    let _e99 = t;
    let _e100 = land;
    let _e103 = land;
    u_4 = clamp(((_e99 - _e100) / max((1f - _e103), 0.0001f)), 0f, 1f);
    let _e112 = m;
    let _e114 = land;
    let _e117 = land;
    let _e118 = w;
    let _e121 = u_4;
    let _e125 = w;
    let _e126 = u_4;
    let _e131 = u_4;
    let _e135 = u_4;
    osc = ((((((_e112 * (1f - _e114)) / (_e117 * _e118)) * exp(-(_e121))) * sin((_e125 * _e126))) * (1f - _e131)) * (1f - _e135));
    let _e139 = e;
    let _e140 = osc;
    len = (_e139 + max(_e140, 0f));
    let _e146 = e;
    let _e149 = osc;
    bulge = ((1f - _e146) + (3f * max(-(_e149), 0f)));
    let _e160 = bulge;
    g = (1f + (0.36f * _e160));
    let _e164 = q;
    let _e165 = d;
    let _e166 = s;
    let _e167 = len;
    let _e171 = s;
    let _e174 = ext;
    pt = (_e164 + ((_e165 * ((_e166 / max(_e167, 0.0001f)) - _e171)) * _e174));
    let _e178 = pt;
    let _e179 = n;
    let _e180 = pt;
    let _e181 = n;
    let _e186 = g;
    pt = (_e178 - ((_e179 * dot(_e180, _e181)) * (1f - (1f / _e186))));
    let _e191 = pt;
    let _e195 = x_mirror((_e191 + vec2(0.5f)));
    let _e196 = gl_to(_e195);
    b = _e196;
    let _e202 = e;
    l = (1f + (2.4f * _e202));
    let _e209 = e;
    k = clamp((0.96000004f * _e209), 0f, 0.8f);
    let _e215 = s;
    let _e216 = e;
    let _e220 = l;
    y = (max((_e215 - _e216), 0f) / _e220);
    let _e224 = y;
    let _e227 = k;
    let _e230 = k;
    let _e233 = k;
    let _e237 = k;
    let _e239 = y;
    v_2 = ((2f * _e224) / ((1f + _e227) + sqrt((((1f + _e230) * (1f + _e233)) - ((4f * _e237) * _e239)))));
    let _e246 = q;
    let _e247 = d;
    let _e248 = v_2;
    let _e249 = s;
    let _e252 = ext;
    let _e258 = x_mirror(((_e246 + ((_e247 * (_e248 - _e249)) * _e252)) + vec2(0.5f)));
    let _e259 = gl_from(_e258);
    a = _e259;
    let _e261 = s;
    let _e262 = len;
    let _e264 = t;
    let _e265 = land;
    if ((_e261 < _e262) || (_e264 >= _e265)) {
        let _e268 = b;
        local_1 = _e268;
    } else {
        let _e269 = a;
        local_1 = _e269;
    }
    let _e271 = local_1;
    return _e271;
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

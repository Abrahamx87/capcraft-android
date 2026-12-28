// Funnel: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_target: f32 = 0.7f;
const x_curvature: f32 = 0.8f;
const x_shadow: f32 = 0.5f;
const x_NECK: f32 = 0.04f;
const x_OVERSHOOT: f32 = 0.03f;
const x_EDGE: f32 = 0.0015f;
const x_SOFT: f32 = 0.06f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var t: f32;
    var f: f32;
    var slide: f32;
    var r: f32;
    var nh: f32;
    var tx: f32;
    var c: f32 = 0.8f;
    var q: f32;
    var w: f32;
    var dw: f32;
    var L: f32;
    var R: f32;
    var dL: f32;
    var dR: f32;
    var v: f32;
    var e: f32;
    var local: f32;
    var left: f32;
    var local_1: f32;
    var right: f32;
    var cov: f32;
    var img: vec4<f32> = vec4(0f);
    var s: f32 = 0.5f;
    var width: f32;
    var src: vec2<f32>;
    var across: f32;
    var bg: vec4<f32>;
    var ox: f32;
    var oy: f32;
    var dist: f32;

    uv_1 = uv;
    let _e13 = gl_progress;
    t = _e13;
    let _e19 = t;
    let _e22 = t;
    let _e26 = t;
    f = smoothstep(0f, 1f, (1f - (((1f - _e19) * (1f - _e22)) * (1f - _e26))));
    let _e35 = t;
    let _e37 = t;
    let _e41 = t;
    slide = (((1.03f * _e35) * _e37) * (1.5f - (0.5f * _e41)));
    let _e46 = gl_ratio;
    r = max(_e46, 0.0001f);
    let _e53 = r;
    nh = (0.02f / _e53);
    let _e56 = nh;
    let _e58 = nh;
    tx = clamp(x_target, _e56, (1f - _e58));
    let _e67 = uv_1;
    q = clamp(_e67.y, 0f, 1f);
    let _e73 = q;
    let _e74 = q;
    let _e75 = q;
    let _e79 = q;
    let _e83 = c;
    w = mix(_e73, ((_e74 * _e75) * (3f - (2f * _e79))), _e83);
    let _e88 = q;
    let _e91 = q;
    let _e94 = c;
    dw = mix(1f, ((6f * _e88) * (1f - _e91)), _e94);
    let _e97 = f;
    let _e98 = tx;
    let _e99 = nh;
    let _e102 = w;
    L = (_e97 * mix((_e98 - _e99), 0f, _e102));
    let _e107 = f;
    let _e109 = tx;
    let _e110 = nh;
    let _e113 = w;
    R = (1f - (_e107 * (1f - mix((_e109 + _e110), 1f, _e113))));
    let _e119 = f;
    let _e121 = tx;
    let _e122 = nh;
    let _e125 = dw;
    dL = ((-(_e119) * (_e121 - _e122)) * _e125);
    let _e128 = f;
    let _e130 = tx;
    let _e132 = nh;
    let _e135 = dw;
    dR = ((_e128 * ((1f - _e130) - _e132)) * _e135);
    let _e138 = uv_1;
    let _e140 = slide;
    v = (_e138.y + _e140);
    let _e145 = t;
    e = ((x_EDGE * min(1f, (10f * _e145))) + 0.000001f);
    let _e152 = L;
    if (_e152 > 0f) {
        let _e155 = uv_1;
        let _e157 = L;
        let _e159 = r;
        let _e162 = dL;
        let _e163 = dL;
        let _e165 = r;
        let _e167 = r;
        local = (((_e155.x - _e157) * _e159) / sqrt((1f + (((_e162 * _e163) * _e165) * _e167))));
    } else {
        local = 1f;
    }
    let _e174 = local;
    left = _e174;
    let _e176 = R;
    if (_e176 < 1f) {
        let _e179 = R;
        let _e180 = uv_1;
        let _e183 = r;
        let _e186 = dR;
        let _e187 = dR;
        let _e189 = r;
        let _e191 = r;
        local_1 = (((_e179 - _e180.x) * _e183) / sqrt((1f + (((_e186 * _e187) * _e189) * _e191))));
    } else {
        local_1 = 1f;
    }
    let _e198 = local_1;
    right = _e198;
    let _e200 = left;
    let _e201 = right;
    let _e204 = v;
    let _e207 = e;
    cov = clamp(((min(min(_e200, _e201), (1f - _e204)) / _e207) + 0.5f), 0f, 1f);
    let _e223 = cov;
    if (_e223 > 0f) {
        {
            let _e226 = R;
            let _e227 = L;
            width = (_e226 - _e227);
            let _e230 = uv_1;
            let _e232 = L;
            let _e234 = width;
            let _e236 = v;
            src = clamp(vec2<f32>(((_e230.x - _e232) / _e234), _e236), vec2(0f), vec2(1f));
            let _e244 = src;
            let _e245 = gl_from(_e244);
            img = _e245;
            let _e247 = src;
            across = ((2f * _e247.x) - 1f);
            let _e253 = img;
            let _e255 = img;
            let _e258 = s;
            let _e260 = width;
            let _e264 = across;
            let _e266 = across;
            let _e270 = w;
            let _e276 = (_e255.xyz * (1f - ((_e258 * (1f - _e260)) * (((0.5f * _e264) * _e266) + (0.3f * (1f - _e270))))));
            img.x = _e276.x;
            img.y = _e276.y;
            img.z = _e276.z;
            let _e283 = cov;
            if (_e283 >= 1f) {
                let _e286 = img;
                return _e286;
            }
        }
    }
    let _e287 = uv_1;
    let _e288 = gl_to(_e287);
    bg = _e288;
    let _e290 = L;
    let _e291 = uv_1;
    let _e294 = uv_1;
    let _e296 = R;
    let _e299 = r;
    ox = (max((_e290 - _e291.x), (_e294.x - _e296)) * _e299);
    let _e302 = uv_1;
    let _e305 = slide;
    oy = (_e302.y - (1f - _e305));
    let _e309 = ox;
    let _e310 = oy;
    dist = length(max(vec2<f32>(_e309, _e310), vec2(0f)));
    let _e317 = bg;
    let _e319 = bg;
    let _e322 = s;
    let _e325 = f;
    let _e328 = t;
    let _e333 = dist;
    let _e338 = (_e319.xyz * (1f - ((((_e322 * 0.6f) * _e325) * (1f - _e328)) * (1f - smoothstep(0f, x_SOFT, _e333)))));
    bg.x = _e338.x;
    bg.y = _e338.y;
    bg.z = _e338.z;
    let _e345 = bg;
    let _e346 = img;
    let _e347 = cov;
    return mix(_e345, _e346, vec4(_e347));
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

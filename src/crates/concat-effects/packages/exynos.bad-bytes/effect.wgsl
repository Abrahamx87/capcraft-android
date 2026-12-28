// Bad Bytes: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_rows: f32 = 30f;
const x_tint: f32 = 0.55f;
const x_EVENTS: i32 = 9i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash(n: f32) -> f32 {
    var n_1: f32;
    var q: f32;

    n_1 = n;
    let _e9 = n_1;
    q = fract(((_e9 * 0.1031f) + 0.37f));
    let _e16 = q;
    let _e17 = q;
    q = (_e16 * (_e17 + 33.33f));
    let _e21 = q;
    let _e22 = q;
    let _e23 = q;
    return fract((_e21 * (_e22 + _e23)));
}

fn x_luma(c: vec3<f32>) -> f32 {
    var c_1: vec3<f32>;

    c_1 = c;
    let _e9 = c_1;
    return dot(_e9, vec3<f32>(0.299f, 0.587f, 0.114f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var n_2: vec2<f32>;
    var b: vec2<f32>;
    var d: f32;
    var shift: f32 = 0f;
    var chroma: f32 = 0f;
    var seg: f32 = 0f;
    var dc: vec3<f32> = vec3(0f);
    var i: i32 = 0i;
    var f: f32;
    var h: f32;
    var on: f32;
    var off: f32;
    var restart: f32;
    var q_1: vec2<f32>;
    var r: vec2<f32>;
    var incoming: bool;
    var local: vec4<f32>;
    var c_2: vec4<f32>;
    var local_1: vec3<f32>;
    var hue: vec3<f32>;
    var col: vec3<f32>;

    uv_1 = uv;
    let _e9 = gl_progress;
    p = _e9;
    let _e11 = gl_ratio;
    n_2 = floor(vec2<f32>((x_rows * _e11), x_rows));
    let _e16 = uv_1;
    let _e17 = n_2;
    let _e20 = n_2;
    b = min(floor((_e16 * _e17)), (_e20 - vec2(1f)));
    let _e26 = n_2;
    let _e30 = b;
    let _e33 = n_2;
    let _e36 = b;
    d = ((((_e26.y - 1f) - _e30.y) * _e33.x) + _e36.x);
    loop {
        let _e51 = i;
        if !((_e51 < x_EVENTS)) {
            break;
        }
        {
            let _e57 = i;
            f = f32(_e57);
            let _e60 = f;
            let _e63 = x_hash((_e60 + 3f));
            h = _e63;
            let _e65 = d;
            let _e66 = n_2;
            let _e68 = n_2;
            let _e71 = f;
            let _e73 = h;
            if (_e65 < floor((((_e66.x * _e68.y) * (_e71 + (0.8f * _e73))) / 9f))) {
                break;
            }
            let _e84 = f;
            let _e87 = x_hash((_e84 + 41f));
            on = (0.03f + (0.4f * _e87));
            let _e93 = f;
            let _e96 = x_hash((_e93 + 19f));
            off = (0.6f + (0.36f * _e96));
            let _e100 = f;
            seg = (_e100 + 1f);
            let _e103 = p;
            let _e104 = on;
            let _e106 = p;
            let _e107 = off;
            if ((_e103 < _e104) || (_e106 > _e107)) {
                continue;
            }
            let _e112 = p;
            let _e113 = on;
            let _e116 = off;
            let _e117 = on;
            restart = (1f + floor(((3f * (_e112 - _e113)) / (_e116 - _e117))));
            let _e123 = shift;
            let _e124 = h;
            let _e129 = n_2;
            let _e135 = restart;
            shift = (_e123 + (floor((((_e124 - 0.5f) * 0.5f) * _e129.x)) * (0.5f + (0.5f * _e135))));
            let _e140 = chroma;
            let _e141 = f;
            let _e144 = x_hash((_e141 + 77f));
            chroma = (_e140 + floor(((_e144 - 0.5f) * 8f)));
            let _e151 = dc;
            let _e152 = f;
            let _e155 = restart;
            let _e157 = x_hash(((_e152 + 5f) + _e155));
            let _e158 = f;
            let _e161 = x_hash((_e158 + 25f));
            let _e162 = f;
            let _e165 = x_hash((_e162 + 61f));
            let _e172 = f;
            dc = (_e151 + (((vec3<f32>(_e157, _e161, _e165) - vec3(0.5f)) * 1.6f) * (((_e172 - (floor((_e172 / 2f)) * 2f)) * 2f) - 1f)));
        }
        continuing {
            let _e54 = i;
            i = (_e54 + 1i);
        }
    }
    let _e184 = dc;
    let _e187 = dc;
    dc = (_e184 / vec3((1f + (0.9f * length(_e187)))));
    let _e193 = uv_1;
    let _e195 = shift;
    let _e197 = n_2;
    let _e202 = uv_1;
    q_1 = vec2<f32>(fract((_e193.x + (floor(_e195) / _e197.x))), _e202.y);
    let _e206 = uv_1;
    let _e208 = shift;
    let _e210 = chroma;
    let _e212 = n_2;
    let _e217 = uv_1;
    r = vec2<f32>(fract((_e206.x + ((floor(_e208) + _e210) / _e212.x))), _e217.y);
    let _e221 = p;
    let _e224 = seg;
    let _e227 = x_hash((_e224 + 11f));
    incoming = (_e221 > (0.3f + (0.4f * _e227)));
    let _e232 = incoming;
    if _e232 {
        let _e233 = q_1;
        let _e234 = gl_to(_e233);
        local = _e234;
    } else {
        let _e235 = q_1;
        let _e236 = gl_from(_e235);
        local = _e236;
    }
    let _e238 = local;
    c_2 = _e238;
    let _e240 = incoming;
    if _e240 {
        let _e241 = r;
        let _e242 = gl_to(_e241);
        local_1 = _e242.xyz;
    } else {
        let _e244 = r;
        let _e245 = gl_from(_e244);
        local_1 = _e245.xyz;
    }
    let _e248 = local_1;
    hue = _e248;
    let _e250 = c_2;
    let _e252 = x_luma(_e250.xyz);
    let _e253 = hue;
    let _e254 = hue;
    let _e255 = x_luma(_e254);
    let _e260 = dc;
    col = (vec3(_e252) + ((_e253 - vec3(_e255)) * (1f + (0.8f * min(length(_e260), 1f)))));
    let _e270 = col;
    let _e271 = dc;
    let _e273 = dc;
    let _e274 = x_luma(_e273);
    col = (_e270 + (x_tint * (_e271 - vec3((0.6f * _e274)))));
    let _e280 = col;
    let _e285 = clamp(_e280, vec3(0f), vec3(1f));
    let _e286 = c_2;
    return vec4<f32>(_e285.x, _e285.y, _e285.z, _e286.w);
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

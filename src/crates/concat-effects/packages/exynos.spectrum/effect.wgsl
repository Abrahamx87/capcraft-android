// Spectrum: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_saturation: f32 = 0.85f;
const x_slit: f32 = 0.2f;
const x_bow: f32 = 0.6f;
const x_TAPS: i32 = 30i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_wavelength(l: f32) -> vec3<f32> {
    var l_1: f32;
    var a: vec3<f32>;
    var c: vec3<f32>;
    var v: f32;

    l_1 = l;
    let _e10 = l_1;
    a = ((vec3(_e10) - vec3<f32>(0.16f, 0.47f, 0.78f)) / vec3<f32>(0.25f, 0.22f, 0.21f));
    let _e23 = a;
    let _e25 = a;
    c = exp((-(_e23) * _e25));
    let _e29 = l_1;
    v = ((_e29 - 1f) / 0.12f);
    let _e36 = c;
    let _e39 = v;
    let _e41 = v;
    c.x = (_e36.x + (0.4f * exp((-(_e39) * _e41))));
    let _e46 = c;
    return (_e46 + vec3(0.004f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var e: f32;
    var d: f32;
    var w: f32;
    var dy: f32;
    var x: f32;
    var reach: f32;
    var D: f32;
    var lo: f32;
    var hi: f32;
    var m: f32;
    var cell: vec2<f32>;
    var jit: f32;
    var acc: vec4<f32> = vec4(0f);
    var sum: vec3<f32> = vec3(0f);
    var i: i32 = 0i;
    var l_2: f32;
    var at: vec2<f32>;
    var s: vec3<f32>;
    var c_1: vec4<f32>;
    var n: f32 = 30f;
    var alpha: f32;
    var white: vec3<f32>;
    var ray: vec3<f32>;
    var tint: vec3<f32>;
    var col: vec3<f32>;
    var rgb: vec3<f32>;
    var local: vec4<f32>;

    uv_1 = uv;
    let _e10 = gl_progress;
    p = _e10;
    let _e14 = p;
    e = (1f - abs(((2f * _e14) - 1f)));
    let _e21 = e;
    let _e22 = e;
    let _e25 = e;
    e = (_e21 * (_e22 * (3f - (2f * _e25))));
    let _e30 = e;
    d = (pow(_e30, 2.4f) * 0.8f);
    let _e42 = d;
    w = (1f - _e42);
    let _e45 = uv_1;
    dy = (_e45.y - 0.5f);
    let _e50 = uv_1;
    let _e54 = d;
    let _e56 = w;
    let _e58 = dy;
    let _e60 = dy;
    let _e64 = p;
    x = ((_e50.x - 0.5f) + ((((x_bow * _e54) * _e56) * _e58) * (_e60 + (0.8f * (1f - (2f * _e64))))));
    let _e73 = w;
    let _e76 = d;
    let _e81 = d;
    reach = ((0.5f * _e73) + ((0.6f * _e76) * (1f - smoothstep(0.1f, 0.5f, _e81))));
    let _e87 = d;
    D = max(_e87, 0.0001f);
    let _e91 = x;
    let _e92 = reach;
    let _e94 = D;
    lo = clamp((((_e91 - _e92) / _e94) + 0.5f), 0f, 0.97f);
    let _e102 = x;
    let _e103 = reach;
    let _e105 = D;
    hi = clamp((((_e102 + _e103) / _e105) + 0.5f), 0.03f, 1f);
    let _e115 = p;
    m = ((smoothstep(0.43f, 0.57f, _e115) * 1.02f) - 0.01f);
    let _e122 = uv_1;
    let _e123 = gl_ratio;
    cell = floor(((_e122 * vec2<f32>(_e123, 1f)) * 720f));
    let _e132 = cell;
    let _e144 = d;
    jit = ((fract((52.982918f * fract(dot(_e132, vec2<f32>(0.06711056f, 0.00583715f))))) - 0.5f) * smoothstep(0f, 0.2f, _e144));
    loop {
        let _e156 = i;
        if !((_e156 < x_TAPS)) {
            break;
        }
        {
            let _e162 = lo;
            let _e163 = hi;
            let _e164 = i;
            let _e168 = jit;
            l_2 = mix(_e162, _e163, (((f32(_e164) + 0.5f) + _e168) / 30f));
            let _e175 = x;
            let _e176 = d;
            let _e177 = l_2;
            let _e182 = w;
            let _e186 = uv_1;
            at = vec2<f32>((((_e175 - (_e176 * (_e177 - 0.5f))) / _e182) + 0.5f), _e186.y);
            let _e193 = at;
            at.x = (1f - abs((1f - (_e193.x - (floor((_e193.x / 2f)) * 2f)))));
            let _e203 = l_2;
            let _e204 = x_wavelength(_e203);
            s = _e204;
            let _e207 = i;
            let _e214 = m;
            if (fract(((f32(_e207) * 0.618034f) + 0.31f)) < _e214) {
                let _e216 = at;
                let _e217 = gl_to(_e216);
                c_1 = _e217;
            } else {
                let _e218 = at;
                let _e219 = gl_from(_e218);
                c_1 = _e219;
            }
            let _e220 = acc;
            let _e221 = c_1;
            let _e223 = c_1;
            let _e226 = s;
            let _e227 = ((_e221.xyz * _e223.w) * _e226);
            let _e228 = c_1;
            acc = (_e220 + vec4<f32>(_e227.x, _e227.y, _e227.z, _e228.w));
            let _e235 = sum;
            let _e236 = s;
            sum = (_e235 + _e236);
        }
        continuing {
            let _e159 = i;
            i = (_e159 + 1i);
        }
    }
    let _e241 = acc;
    let _e243 = n;
    alpha = (_e241.w / _e243);
    let _e246 = acc;
    let _e248 = sum;
    white = (_e246.xyz / _e248);
    let _e251 = white;
    let _e252 = white;
    let _e258 = d;
    let _e260 = d;
    ray = mix(_e251, vec3(dot(_e252, vec3(0.333f))), vec3(((0.7f * _e258) * _e260)));
    let _e265 = sum;
    let _e266 = n;
    tint = (_e265 / vec3(_e266));
    let _e270 = tint;
    let _e271 = tint;
    let _e275 = tint;
    let _e277 = tint;
    let _e280 = tint;
    col = (_e270 / vec3(mix(dot(_e271, vec3(0.333f)), max(max(_e275.x, _e277.y), _e280.z), 0.6f)));
    let _e288 = col;
    let _e293 = hi;
    let _e294 = lo;
    col = mix(_e288, vec3(1f), vec3(smoothstep(0.5f, 1f, (_e293 - _e294))));
    let _e299 = white;
    let _e300 = ray;
    let _e303 = col;
    let _e309 = col;
    let _e311 = d;
    let _e313 = alpha;
    let _e318 = d;
    rgb = mix(_e299, ((_e300 * (vec3(0.2f) + (1.2f * _e303))) + (((0.1f * _e309) * _e311) * _e313)), vec3((x_saturation * smoothstep(0f, 0.45f, _e318))));
    let _e324 = alpha;
    if (_e324 > 0f) {
        let _e327 = rgb;
        let _e328 = alpha;
        let _e333 = min((_e327 / vec3(_e328)), vec3(1f));
        let _e334 = alpha;
        local = vec4<f32>(_e333.x, _e333.y, _e333.z, _e334);
    } else {
        local = vec4(0f);
    }
    let _e342 = local;
    return _e342;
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

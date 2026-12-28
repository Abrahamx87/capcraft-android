// Lens Flare: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_angle: f32 = -12f;
const x_height: f32 = 0.18f;
const x_intensity: f32 = 1f;
const x_color: vec3<f32> = vec3<f32>(0.35f, 0.6f, 1f);
const x_BLOOM_TAPS: i32 = 12i;
const x_GHOSTS: i32 = 6i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e14 = v_1;
    let _e16 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e14 - (floor((_e14 / _e16)) * _e16)))));
}

fn x_premultiplied(c: vec4<f32>) -> vec4<f32> {
    var c_1: vec4<f32>;

    c_1 = c;
    let _e12 = c_1;
    let _e14 = c_1;
    let _e16 = (_e12.xyz * _e14.w);
    let _e17 = c_1;
    return vec4<f32>(_e16.x, _e16.y, _e16.z, _e17.w);
}

fn x_frame(st: vec2<f32>, m: f32) -> vec4<f32> {
    var st_1: vec2<f32>;
    var m_1: f32;

    st_1 = st;
    m_1 = m;
    let _e14 = m_1;
    if (_e14 <= 0f) {
        let _e17 = st_1;
        let _e18 = gl_from(_e17);
        let _e19 = x_premultiplied(_e18);
        return _e19;
    }
    let _e20 = m_1;
    if (_e20 >= 1f) {
        let _e23 = st_1;
        let _e24 = gl_to(_e23);
        let _e25 = x_premultiplied(_e24);
        return _e25;
    }
    let _e26 = st_1;
    let _e27 = gl_from(_e26);
    let _e28 = x_premultiplied(_e27);
    let _e29 = st_1;
    let _e30 = gl_to(_e29);
    let _e31 = x_premultiplied(_e30);
    let _e32 = m_1;
    return mix(_e28, _e31, vec4(_e32));
}

fn x_highlight(c_2: vec4<f32>) -> vec3<f32> {
    var c_3: vec4<f32>;
    var lum: f32;

    c_3 = c_2;
    let _e12 = c_3;
    lum = dot(_e12.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e20 = c_3;
    let _e24 = lum;
    return (_e20.xyz * smoothstep(0.55f, 0.95f, _e24));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p: f32;
    var env: f32;
    var peak: f32;
    var aspect: vec2<f32>;
    var q: vec2<f32>;
    var r: f32 = -0.20943952f;
    var dir: vec2<f32>;
    var normal: vec2<f32>;
    var t: f32;
    var travel: f32;
    var along: f32;
    var src: vec2<f32>;
    var d: vec2<f32>;
    var dist: f32;
    var k: f32;
    var cut: f32;
    var s: f32;
    var soft: f32 = 0.3f;
    var reach: f32;
    var front: f32;
    var m_2: f32;
    var base: vec4<f32>;
    var ax: f32;
    var ay: f32;
    var thin: f32;
    var wide: f32;
    var tint: vec3<f32> = x_color;
    var streak: vec3<f32>;
    var core: vec3<f32>;
    var ghosts: vec3<f32> = vec3(0f);
    var i: i32 = 0i;
    var fi: f32;
    var f: f32;
    var g: vec2<f32>;
    var size: f32;
    var gd: f32;
    var disc: f32;
    var hue: vec3<f32>;
    var bloom: vec3<f32> = vec3(0f);
    var radius: f32;
    var i_1: i32 = 0i;
    var fi_1: f32;
    var a: f32;
    var rr: f32;
    var o: vec2<f32>;
    var glare: vec3<f32>;
    var light: vec3<f32>;
    var c_4: vec3<f32>;

    uv_1 = uv;
    let _e12 = gl_progress;
    p = _e12;
    let _e15 = p;
    let _e18 = p;
    env = ((4f * _e15) * (1f - _e18));
    let _e22 = env;
    peak = pow(_e22, 24f);
    let _e26 = gl_ratio;
    aspect = vec2<f32>(_e26, 1f);
    let _e30 = uv_1;
    let _e34 = aspect;
    q = ((_e30 - vec2(0.5f)) * _e34);
    let _e40 = r;
    let _e42 = r;
    dir = vec2<f32>(cos(_e40), -(sin(_e42)));
    let _e47 = dir;
    let _e50 = dir;
    normal = vec2<f32>(-(_e47.y), _e50.x);
    let _e54 = p;
    t = (_e54 - 0.5f);
    let _e59 = dir;
    let _e62 = gl_ratio;
    let _e64 = dir;
    travel = ((0.5f * ((abs(_e59.x) * _e62) + abs(_e64.y))) + 0.3f);
    let _e72 = travel;
    let _e74 = t;
    let _e79 = t;
    let _e81 = t;
    along = ((_e72 * (2f * _e74)) * (0.55f + ((1.8f * _e79) * _e81)));
    let _e86 = dir;
    let _e87 = along;
    let _e89 = normal;
    src = ((_e86 * _e87) + (_e89 * x_height));
    let _e93 = q;
    let _e94 = src;
    d = (_e93 - _e94);
    let _e97 = d;
    dist = length(_e97);
    let _e100 = env;
    k = (x_intensity * _e100);
    cut = mix(0.2f, 0.06f, 1f);
    let _e111 = p;
    let _e114 = cut;
    let _e117 = cut;
    s = clamp((((_e111 - 0.5f) + _e114) / (2f * _e117)), 0f, 1f);
    let _e127 = aspect;
    let _e130 = src;
    let _e133 = soft;
    reach = (((0.5f * length(_e127)) + length(_e130)) + _e133);
    let _e136 = s;
    let _e137 = reach;
    let _e138 = soft;
    front = (_e136 * (_e137 + _e138));
    let _e142 = front;
    let _e143 = front;
    let _e144 = soft;
    let _e146 = dist;
    m_2 = smoothstep(_e142, (_e143 - _e144), _e146);
    let _e149 = uv_1;
    let _e150 = m_2;
    let _e151 = x_frame(_e149, _e150);
    base = _e151;
    let _e153 = d;
    ax = abs(_e153.x);
    let _e157 = d;
    ay = abs(_e157.y);
    let _e161 = ay;
    let _e166 = ax;
    thin = (exp((-(_e161) * 140f)) * exp((-(_e166) * 0.7f)));
    let _e173 = ay;
    let _e178 = ax;
    wide = (exp((-(_e173) * 30f)) * exp((-(_e178) * 1.6f)));
    let _e186 = thin;
    let _e189 = tint;
    let _e192 = ax;
    let _e198 = wide;
    let _e200 = tint;
    streak = (((_e186 * mix(vec3(1f), _e189, vec3(smoothstep(0f, 0.3f, _e192)))) + ((0.5f * _e198) * _e200)) * 3f);
    let _e210 = dist;
    let _e212 = dist;
    let _e222 = tint;
    let _e226 = dist;
    core = (((vec3<f32>(1f, 0.97f, 0.92f) * exp(((-(_e210) * _e212) * 600f))) * 3f) + ((mix(vec3(1f), _e222, vec3(0.5f)) * exp((-(_e226) * 7f))) * 0.6f));
    loop {
        let _e241 = i;
        if !((_e241 < x_GHOSTS)) {
            break;
        }
        {
            let _e247 = i;
            fi = f32(_e247);
            let _e253 = fi;
            let _e257 = fi;
            f = ((-0.45f + (0.42f * _e253)) + (0.08f * sin((_e257 * 2.3f))));
            let _e264 = src;
            let _e266 = f;
            g = (-(_e264) * _e266);
            let _e271 = fi;
            size = (0.025f + (0.06f * fract(((_e271 * 0.618f) + 0.2f))));
            let _e280 = q;
            let _e281 = g;
            let _e284 = size;
            gd = (length((_e280 - _e281)) / _e284);
            let _e289 = gd;
            let _e295 = gd;
            disc = (smoothstep(1f, 0.8f, _e289) * (0.35f + (0.65f * smoothstep(0.4f, 0.95f, _e295))));
            let _e301 = tint;
            let _e306 = fi;
            hue = mix(_e301, vec3<f32>(1f, 0.65f, 0.35f), vec3(fract((_e306 * 0.53f))));
            let _e313 = hue;
            let _e319 = fi;
            hue = mix(_e313, vec3<f32>(0.5f, 1f, 0.6f), vec3((step(4.5f, _e319) * 0.6f)));
            let _e325 = ghosts;
            let _e326 = disc;
            let _e327 = hue;
            ghosts = (_e325 + ((_e326 * _e327) * 0.45f));
        }
        continuing {
            let _e244 = i;
            i = (_e244 + 1i);
        }
    }
    let _e335 = peak;
    if (_e335 > 0.001f) {
        {
            let _e339 = env;
            radius = (0.06f * _e339);
            loop {
                let _e344 = i_1;
                if !((_e344 < x_BLOOM_TAPS)) {
                    break;
                }
                {
                    let _e350 = i_1;
                    fi_1 = f32(_e350);
                    let _e353 = fi_1;
                    a = (_e353 * 2.39996f);
                    let _e357 = radius;
                    let _e358 = fi_1;
                    rr = (_e357 * sqrt(((_e358 + 0.5f) / 12f)));
                    let _e367 = a;
                    let _e369 = a;
                    let _e372 = rr;
                    let _e374 = aspect;
                    o = ((vec2<f32>(cos(_e367), sin(_e369)) * _e372) / _e374);
                    let _e377 = bloom;
                    let _e378 = uv_1;
                    let _e379 = o;
                    let _e381 = x_mirror((_e378 + _e379));
                    let _e382 = m_2;
                    let _e383 = x_frame(_e381, _e382);
                    let _e384 = x_highlight(_e383);
                    bloom = (_e377 + _e384);
                }
                continuing {
                    let _e347 = i_1;
                    i_1 = (_e347 + 1i);
                }
            }
            let _e386 = bloom;
            bloom = (_e386 / vec3(12f));
        }
    }
    let _e393 = tint;
    let _e397 = peak;
    let _e401 = dist;
    glare = ((mix(vec3(1f), _e393, vec3(0.5f)) * _e397) * (0.45f + (2.2f * exp((-(_e401) * 3f)))));
    let _e410 = k;
    let _e411 = streak;
    let _e412 = core;
    let _e414 = ghosts;
    let _e417 = bloom;
    let _e420 = peak;
    let _e422 = glare;
    light = ((_e410 * ((_e411 + _e412) + _e414)) + (x_intensity * (((_e417 * 2.5f) * _e420) + _e422)));
    let _e428 = light;
    light = (vec3(1f) - exp(-(_e428)));
    let _e433 = base;
    let _e435 = light;
    let _e436 = base;
    let _e440 = base;
    let _e442 = light;
    c_4 = ((_e433.xyz + (_e435 * _e436.w)) - (_e440.xyz * _e442));
    let _e446 = base;
    if (_e446.w <= 0f) {
        return vec4(0f);
    }
    let _e452 = c_4;
    let _e453 = base;
    let _e461 = clamp((_e452 / vec3(_e453.w)), vec3(0f), vec3(1f));
    let _e462 = base;
    return vec4<f32>(_e461.x, _e461.y, _e461.z, _e462.w);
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

// Sphere: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(1f, 0f);
const x_size: f32 = 0.3f;
const x_shading: f32 = 0.6f;
const x_shadow: f32 = 0.5f;
const x_PI: f32 = 3.1415927f;
const x_AA: f32 = 0.0015f;
const x_LIGHT: vec3<f32> = vec3<f32>(-0.39404207f, 0.4728505f, 0.78808415f);

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var b: vec4<f32>;
    var local: vec2<f32>;
    var dir: vec2<f32>;
    var side: vec2<f32>;
    var p: vec2<f32>;
    var shorter: f32;
    var r0_: f32;
    var w: f32;
    var away: f32;
    var wrapped: f32;
    var radius: f32;
    var tight: f32;
    var paper: f32;
    var e: f32;
    var full: f32;
    var travel: f32;
    var center: vec2<f32>;
    var angle: f32;
    var d: vec2<f32>;
    var r: f32;
    var sd: vec2<f32>;
    var sh: f32;
    var bg: vec4<f32>;
    var ball: vec4<f32> = vec4(0f);
    var cover: f32;
    var nd: vec2<f32>;
    var n: vec3<f32>;
    var u_4: f32;
    var s: f32;
    var cu: f32;
    var su: f32;
    var q: vec3<f32>;
    var lq: f32;
    var arc: f32;
    var local_1: vec2<f32>;
    var img: vec2<f32>;
    var iuv: vec2<f32>;
    var edge: vec2<f32>;
    var inside: f32;
    var c: vec4<f32>;
    var diff: f32;
    var spec: f32;
    var k: f32;
    var lit: vec3<f32>;
    var c_1: vec4<f32>;
    var local_2: vec4<f32>;

    uv_1 = uv;
    let _e13 = uv_1;
    let _e14 = gl_to(_e13);
    b = _e14;
    if true {
        local = vec2<f32>(1f, 0f);
    } else {
        local = vec2<f32>(1f, 0f);
    }
    let _e34 = local;
    dir = _e34;
    let _e36 = dir;
    let _e39 = dir;
    side = vec2<f32>(-(_e36.y), _e39.x);
    let _e43 = uv_1;
    let _e47 = gl_ratio;
    p = ((_e43 - vec2(0.5f)) * vec2<f32>(_e47, 1f));
    let _e52 = gl_ratio;
    shorter = min(_e52, 1f);
    let _e60 = shorter;
    r0_ = (0.3f * _e60);
    let _e63 = gl_progress;
    w = clamp((_e63 / 0.45f), 0f, 1f);
    let _e72 = w;
    let _e75 = w;
    w = (1f - ((1f - _e72) * (1f - _e75)));
    let _e81 = gl_progress;
    away = smoothstep(0.3f, 1f, _e81);
    let _e84 = away;
    let _e85 = away;
    away = (_e84 * _e85);
    let _e87 = r0_;
    let _e88 = w;
    wrapped = (_e87 / max(_e88, 0.0001f));
    let _e93 = wrapped;
    let _e96 = away;
    radius = (_e93 * mix(1f, 0.5f, _e96));
    let _e103 = shorter;
    let _e105 = r0_;
    let _e109 = w;
    let _e110 = w;
    tight = mix(1f, min(1f, ((0.48f * _e103) / (x_PI * _e105))), (_e109 * _e110));
    let _e114 = radius;
    let _e115 = tight;
    paper = (_e114 * _e115);
    let _e119 = dir;
    let _e122 = gl_ratio;
    let _e124 = dir;
    e = (0.5f * ((abs(_e119.x) * _e122) + abs(_e124.y)));
    let _e130 = e;
    let _e132 = r0_;
    full = ((_e130 + (1.1f * _e132)) + 0.003f);
    let _e140 = away;
    let _e141 = full;
    travel = (_e140 * _e141);
    let _e144 = dir;
    let _e145 = travel;
    center = (_e144 * _e145);
    let _e150 = full;
    let _e154 = away;
    let _e159 = wrapped;
    angle = (((-2f * _e150) * log((1f - (0.5f * _e154)))) / _e159);
    let _e162 = p;
    let _e163 = center;
    d = (_e162 - _e163);
    let _e166 = d;
    r = length(_e166);
    let _e169 = d;
    let _e174 = radius;
    let _e176 = w;
    sd = (_e169 - ((vec2<f32>(0.25f, -0.3f) * _e174) * _e176));
    let _e180 = w;
    let _e184 = radius;
    let _e187 = radius;
    let _e189 = sd;
    sh = ((x_shadow * _e180) * (1f - smoothstep((0.6f * _e184), (1.4f * _e187), length(_e189))));
    let _e195 = b;
    let _e197 = b;
    let _e201 = sh;
    let _e203 = ((_e195.xyz * _e197.w) * (1f - _e201));
    let _e204 = b;
    bg = vec4<f32>(_e203.x, _e203.y, _e203.z, _e204.w);
    let _e215 = radius;
    let _e217 = radius;
    let _e219 = r;
    cover = (1f - smoothstep((_e215 - x_AA), (_e217 + x_AA), _e219));
    let _e223 = cover;
    if (_e223 > 0f) {
        {
            let _e226 = d;
            let _e227 = radius;
            nd = (_e226 / vec2(_e227));
            let _e231 = nd;
            let _e233 = nd;
            let _e234 = nd;
            n = vec3<f32>(_e231.x, _e231.y, sqrt(max((1f - dot(_e233, _e234)), 0f)));
            let _e244 = n;
            let _e246 = dir;
            u_4 = dot(_e244.xy, _e246);
            let _e249 = n;
            let _e251 = side;
            s = dot(_e249.xy, _e251);
            let _e254 = angle;
            cu = cos(_e254);
            let _e257 = angle;
            su = sin(_e257);
            let _e260 = u_4;
            let _e261 = cu;
            let _e263 = n;
            let _e265 = su;
            let _e268 = s;
            let _e269 = u_4;
            let _e270 = su;
            let _e272 = n;
            let _e274 = cu;
            q = vec3<f32>(((_e260 * _e261) - (_e263.z * _e265)), _e268, ((_e269 * _e270) + (_e272.z * _e274)));
            let _e279 = q;
            lq = length(_e279.xy);
            let _e283 = lq;
            let _e284 = q;
            let _e287 = paper;
            arc = (atan2(_e283, _e284.z) * _e287);
            let _e290 = lq;
            if (_e290 > 0f) {
                let _e293 = q;
                let _e295 = dir;
                let _e297 = q;
                let _e299 = side;
                let _e302 = lq;
                let _e305 = arc;
                local_1 = ((((_e293.x * _e295) + (_e297.y * _e299)) / vec2(_e302)) * _e305);
            } else {
                local_1 = vec2(0f);
            }
            let _e310 = local_1;
            img = _e310;
            let _e312 = img;
            let _e313 = gl_ratio;
            iuv = ((_e312 / vec2<f32>(_e313, 1f)) + vec2(0.5f));
            let _e321 = iuv;
            let _e323 = iuv;
            let _e327 = gl_ratio;
            edge = (min(_e321, (vec2(1f) - _e323)) * vec2<f32>(_e327, 1f));
            let _e332 = cover;
            let _e335 = edge;
            let _e337 = edge;
            inside = (_e332 * smoothstep(-0.0015f, x_AA, min(_e335.x, _e337.y)));
            let _e343 = inside;
            if (_e343 > 0f) {
                {
                    let _e346 = iuv;
                    let _e352 = gl_from(clamp(_e346, vec2(0f), vec2(1f)));
                    c = _e352;
                    let _e354 = n;
                    diff = max(dot(_e354, x_LIGHT), 0f);
                    let _e368 = n;
                    spec = pow(max(reflect(vec3<f32>(0.39404207f, -0.4728505f, -0.78808415f), _e368).z, 0f), 24f);
                    let _e376 = w;
                    k = (x_shading * _e376);
                    let _e379 = c;
                    let _e384 = diff;
                    let _e387 = k;
                    let _e391 = k;
                    let _e393 = spec;
                    lit = ((_e379.xyz * mix(1f, (0.25f + (0.85f * _e384)), _e387)) + vec3(((0.35f * _e391) * _e393)));
                    let _e398 = lit;
                    let _e404 = c;
                    let _e406 = (clamp(_e398, vec3(0f), vec3(1f)) * _e404.w);
                    let _e407 = c;
                    let _e413 = inside;
                    ball = (vec4<f32>(_e406.x, _e406.y, _e406.z, _e407.w) * _e413);
                }
            }
        }
    }
    let _e415 = ball;
    let _e416 = bg;
    let _e418 = ball;
    c_1 = (_e415 + (_e416 * (1f - _e418.w)));
    let _e424 = c_1;
    if (_e424.w > 0f) {
        let _e428 = c_1;
        let _e430 = c_1;
        let _e433 = (_e428.xyz / vec3(_e430.w));
        let _e434 = c_1;
        local_2 = vec4<f32>(_e433.x, _e433.y, _e433.z, _e434.w);
    } else {
        local_2 = vec4(0f);
    }
    let _e443 = local_2;
    return _e443;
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

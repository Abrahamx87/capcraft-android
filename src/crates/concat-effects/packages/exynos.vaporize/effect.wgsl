// Vaporize: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_direction: vec2<f32> = vec2<f32>(0f, 1f);
const x_rise: f32 = 0.4f;
const x_swirl: f32 = 0.6f;
const x_color: vec4<f32> = vec4<f32>(0.92f, 0.92f, 0.94f, 1f);
const x_RAGGED: f32 = 0.09f;
const x_BAND: f32 = 0.12f;
const x_LIFE: f32 = 0.16f;
const x_TAPS: i32 = 6i;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hash12_(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var p3_: vec3<f32>;

    p_1 = p;
    let _e14 = p_1;
    p3_ = fract((vec3<f32>(_e14.xyx) * 0.1031f));
    let _e21 = p3_;
    let _e22 = p3_;
    let _e23 = p3_;
    p3_ = (_e21 + vec3(dot(_e22, (_e23.yzx + vec3(33.33f)))));
    let _e31 = p3_;
    let _e33 = p3_;
    let _e36 = p3_;
    return fract(((_e31.x + _e33.y) * _e36.z));
}

fn x_vnoise(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;
    var i: vec2<f32>;
    var f: vec2<f32>;

    p_3 = p_2;
    let _e14 = p_3;
    i = floor(_e14);
    let _e17 = p_3;
    f = fract(_e17);
    let _e20 = f;
    let _e21 = f;
    let _e25 = f;
    f = ((_e20 * _e21) * (vec2(3f) - (2f * _e25)));
    let _e30 = i;
    let _e31 = x_hash12_(_e30);
    let _e32 = i;
    let _e37 = x_hash12_((_e32 + vec2<f32>(1f, 0f)));
    let _e38 = f;
    let _e41 = i;
    let _e46 = x_hash12_((_e41 + vec2<f32>(0f, 1f)));
    let _e47 = i;
    let _e52 = x_hash12_((_e47 + vec2<f32>(1f, 1f)));
    let _e53 = f;
    let _e56 = f;
    return mix(mix(_e31, _e37, _e38.x), mix(_e46, _e52, _e53.x), _e56.y);
}

fn x_fbm(p_4: vec2<f32>) -> f32 {
    var p_5: vec2<f32>;

    p_5 = p_4;
    let _e15 = p_5;
    let _e16 = x_vnoise(_e15);
    let _e19 = p_5;
    let _e25 = x_vnoise(((_e19 * 2.03f) + vec2(5.1f)));
    let _e29 = p_5;
    let _e35 = x_vnoise(((_e29 * 4.1f) + vec2(9.7f)));
    return (((0.55f * _e16) + (0.3f * _e25)) + (0.15f * _e35));
}

fn x_curl(p_6: vec2<f32>) -> vec2<f32> {
    var p_7: vec2<f32>;
    var e: f32 = 0.1f;
    var n: f32;
    var nx: f32;
    var ny: f32;

    p_7 = p_6;
    let _e16 = p_7;
    let _e17 = x_vnoise(_e16);
    n = _e17;
    let _e19 = p_7;
    let _e20 = e;
    let _e24 = x_vnoise((_e19 + vec2<f32>(_e20, 0f)));
    nx = _e24;
    let _e26 = p_7;
    let _e28 = e;
    let _e31 = x_vnoise((_e26 + vec2<f32>(0f, _e28)));
    ny = _e31;
    let _e33 = ny;
    let _e34 = n;
    let _e36 = n;
    let _e37 = nx;
    let _e40 = e;
    return (vec2<f32>((_e33 - _e34), (_e36 - _e37)) / vec2(_e40));
}

fn x_sweep(t: f32) -> f32 {
    var t_1: f32;

    t_1 = t;
    let _e14 = t_1;
    let _e16 = t_1;
    let _e19 = t_1;
    let _e24 = t_1;
    return (_e14 + (((0.6f * _e16) * (1f - _e19)) * (1f - (2f * _e24))));
}

fn x_mirror(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;

    v_1 = v;
    let _e16 = v_1;
    let _e18 = vec2(2f);
    return (vec2(1f) - abs((vec2(1f) - (_e16 - (floor((_e16 / _e18)) * _e18)))));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var local: vec2<f32>;
    var dir: vec2<f32>;
    var side: vec2<f32>;
    var q: vec2<f32>;
    var along: f32;
    var across: f32;
    var ext: f32;
    var ragged: f32;
    var start: f32;
    var travel: f32;
    var front: f32;
    var gone: f32;
    var base: vec4<f32>;
    var height: f32;
    var age: f32;
    var released: f32;
    var origin: f32;
    var org: vec2<f32>;
    var sw: vec2<f32>;
    var src: vec2<f32>;
    var spreadOut: vec2<f32>;
    var c: vec4<f32> = vec4(0f);
    var i_1: i32 = 0i;
    var t_2: f32;
    var img: vec4<f32>;
    var local_1: vec4<f32>;
    var wq: vec2<f32>;
    var w: f32;
    var density: f32;
    var pale: f32;
    var l: f32;
    var a: f32;
    var outA: f32;

    uv_1 = uv;
    if true {
        local = vec2<f32>(0f, 1f);
    } else {
        local = vec2<f32>(0f, 1f);
    }
    let _e32 = local;
    dir = _e32;
    let _e34 = dir;
    let _e37 = dir;
    side = vec2<f32>(-(_e34.y), _e37.x);
    let _e41 = uv_1;
    let _e45 = gl_ratio;
    q = ((_e41 - vec2(0.5f)) * vec2<f32>(_e45, 1f));
    let _e50 = q;
    let _e51 = dir;
    along = dot(_e50, _e51);
    let _e54 = q;
    let _e55 = side;
    across = dot(_e54, _e55);
    let _e59 = dir;
    let _e62 = gl_ratio;
    let _e64 = dir;
    ext = (0.5f * ((abs(_e59.x) * _e62) + abs(_e64.y)));
    let _e71 = q;
    let _e77 = x_fbm(((_e71 * 2.5f) + vec2(1.3f)));
    ragged = (x_RAGGED * ((2f * _e77) - 1f));
    let _e83 = ext;
    start = (-(_e83) - x_RAGGED);
    let _e88 = ext;
    travel = (((2f * _e88) + 0.18f) + x_BAND);
    let _e96 = start;
    let _e97 = travel;
    let _e98 = gl_progress;
    let _e99 = x_sweep(_e98);
    let _e102 = ragged;
    front = ((_e96 + (_e97 * _e99)) + _e102);
    let _e106 = front;
    let _e107 = along;
    gone = smoothstep(0f, x_BAND, (_e106 - _e107));
    let _e111 = uv_1;
    let _e112 = gl_from(_e111);
    let _e113 = uv_1;
    let _e114 = gl_to(_e113);
    let _e115 = gone;
    base = mix(_e112, _e114, vec4(_e115));
    let _e124 = across;
    let _e131 = x_vnoise(vec2<f32>(((_e124 * 3f) + 2.7f), 0.5f));
    height = (0.4f * (0.7f + (0.6f * _e131)));
    let _e136 = along;
    let _e137 = front;
    let _e139 = height;
    age = ((_e136 - _e137) / _e139);
    let _e142 = gl_progress;
    let _e143 = age;
    released = (_e142 - (_e143 * x_LIFE));
    let _e147 = age;
    let _e150 = age;
    let _e154 = released;
    if (((_e147 <= 0f) || (_e150 >= 1f)) || (_e154 <= 0f)) {
        let _e158 = base;
        return _e158;
    }
    let _e159 = start;
    let _e160 = travel;
    let _e161 = released;
    let _e162 = x_sweep(_e161);
    let _e165 = ragged;
    origin = ((_e159 + (_e160 * _e162)) + _e165);
    let _e168 = q;
    let _e169 = dir;
    let _e170 = along;
    let _e171 = origin;
    org = (_e168 - (_e169 * (_e170 - _e171)));
    let _e176 = org;
    let _e179 = dir;
    let _e180 = gl_progress;
    let _e185 = x_curl(((_e176 * 3f) + ((_e179 * _e180) * 1.5f)));
    let _e189 = age;
    sw = (_e185 * (0.048f * sqrt(_e189)));
    let _e194 = org;
    let _e195 = sw;
    src = (_e194 - _e195);
    let _e198 = side;
    let _e201 = dir;
    let _e205 = age;
    spreadOut = (((_e198 * 0.07f) + (_e201 * 0.02f)) * sqrt(_e205));
    loop {
        let _e214 = i_1;
        if !((_e214 < x_TAPS)) {
            break;
        }
        {
            let _e220 = i_1;
            t_2 = ((f32(_e220) / 5f) - 0.5f);
            let _e230 = src;
            let _e231 = spreadOut;
            let _e232 = t_2;
            let _e235 = gl_ratio;
            let _e242 = x_mirror((((_e230 + (_e231 * _e232)) / vec2<f32>(_e235, 1f)) + vec2(0.5f)));
            let _e243 = gl_from(_e242);
            img = _e243;
            let _e245 = c;
            let _e246 = img;
            let _e248 = img;
            let _e250 = (_e246.xyz * _e248.w);
            let _e251 = img;
            c = (_e245 + vec4<f32>(_e250.x, _e250.y, _e250.z, _e251.w));
        }
        continuing {
            let _e217 = i_1;
            i_1 = (_e217 + 1i);
        }
    }
    let _e258 = c;
    if (_e258.w > 0f) {
        let _e262 = c;
        let _e264 = c;
        let _e267 = (_e262.xyz / vec3(_e264.w));
        let _e268 = c;
        local_1 = vec4<f32>(_e267.x, _e267.y, _e267.z, (_e268.w / 6f));
    } else {
        local_1 = vec4(0f);
    }
    let _e280 = local_1;
    c = _e280;
    let _e281 = q;
    let _e283 = sw;
    let _e286 = dir;
    let _e287 = gl_progress;
    wq = (((_e281 - (0.6f * _e283)) - (_e286 * (_e287 * 2.5f))) * 4f);
    let _e295 = wq;
    let _e296 = side;
    let _e298 = wq;
    let _e299 = dir;
    let _e307 = x_fbm((vec2<f32>(dot(_e295, _e296), (dot(_e298, _e299) * 0.6f)) + vec2(2f)));
    w = _e307;
    let _e310 = age;
    let _e315 = age;
    let _e319 = w;
    density = smoothstep(((1.2f * _e310) - 0.2f), ((1.2f * _e315) + 0.1f), _e319);
    let _e322 = density;
    let _e326 = age;
    density = (_e322 * (1f - smoothstep(0.3f, 1f, _e326)));
    let _e330 = density;
    let _e331 = ext;
    let _e333 = ext;
    let _e337 = origin;
    density = (_e330 * smoothstep(-(_e331), (-(_e333) + 0.05f), _e337));
    let _e342 = age;
    pale = smoothstep(0f, 0.5f, _e342);
    let _e345 = c;
    l = dot(_e345.xyz, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e353 = c;
    let _e354 = l;
    let _e364 = mix(vec3(_e354), vec3<f32>(0.92f, 0.92f, 0.94f), vec3(0.7f));
    let _e365 = c;
    let _e377 = pale;
    c = mix(_e353, vec4<f32>(_e364.x, _e364.y, _e364.z, (_e365.w * 1f)), vec4((_e377 * 0.85f)));
    let _e382 = c;
    let _e384 = c;
    let _e387 = pale;
    let _e389 = density;
    let _e392 = density;
    let _e399 = min((_e384.xyz + vec3((((0.12f * _e387) * _e389) * (1f - _e392)))), vec3(1f));
    c.x = _e399.x;
    c.y = _e399.y;
    c.z = _e399.z;
    let _e406 = density;
    let _e407 = c;
    a = (_e406 * _e407.w);
    let _e411 = a;
    let _e412 = base;
    let _e415 = a;
    outA = (_e411 + (_e412.w * (1f - _e415)));
    let _e420 = outA;
    if (_e420 <= 0f) {
        return vec4(0f);
    }
    let _e425 = c;
    let _e427 = a;
    let _e429 = base;
    let _e431 = base;
    let _e435 = a;
    let _e439 = outA;
    let _e441 = (((_e425.xyz * _e427) + ((_e429.xyz * _e431.w) * (1f - _e435))) / vec3(_e439));
    let _e442 = outA;
    return vec4<f32>(_e441.x, _e441.y, _e441.z, _e442);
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

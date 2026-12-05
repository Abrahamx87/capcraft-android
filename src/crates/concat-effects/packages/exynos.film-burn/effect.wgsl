// Film Burn: from the GL Transitions collection (https://gl-transitions.com),
// author Anastasia Dunbar, licence MIT. Ported from GLSL to WGSL.
const x_Seed: f32 = 2.31f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_sigmoid(x: f32, a: f32) -> f32 {
    var x_1: f32;
    var a_1: f32;
    var b: f32;

    x_1 = x;
    a_1 = a;
    let _e9 = x_1;
    let _e12 = a_1;
    b = (pow((_e9 * 2f), _e12) / 2f);
    let _e17 = x_1;
    if (_e17 > 0.5f) {
        {
            let _e22 = x_1;
            let _e26 = a_1;
            b = (1f - (pow((2f - (_e22 * 2f)), _e26) / 2f));
        }
    }
    let _e31 = b;
    return _e31;
}

fn x_rand(co: f32) -> f32 {
    var co_1: f32;

    co_1 = co;
    let _e7 = co_1;
    return fract((sin(((_e7 * 24.9898f) + x_Seed)) * 43758.547f));
}

fn x_rand_1(co_2: vec2<f32>) -> f32 {
    var co_3: vec2<f32>;

    co_3 = co_2;
    let _e7 = co_3;
    return fract((sin(dot(_e7.xy, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn x_apow(a_2: f32, b_1: f32) -> f32 {
    var a_3: f32;
    var b_2: f32;

    a_3 = a_2;
    b_2 = b_1;
    let _e9 = a_3;
    let _e11 = b_2;
    let _e13 = b_2;
    return (pow(abs(_e9), _e11) * sign(_e13));
}

fn x_pow3_(a_4: vec3<f32>, b_3: vec3<f32>) -> vec3<f32> {
    var a_5: vec3<f32>;
    var b_4: vec3<f32>;

    a_5 = a_4;
    b_4 = b_3;
    let _e9 = a_5;
    let _e11 = b_4;
    let _e13 = x_apow(_e9.x, _e11.x);
    let _e14 = a_5;
    let _e16 = b_4;
    let _e18 = x_apow(_e14.y, _e16.y);
    let _e19 = a_5;
    let _e21 = b_4;
    let _e23 = x_apow(_e19.z, _e21.z);
    return vec3<f32>(_e13, _e18, _e23);
}

fn x_ease(x_2: f32) -> f32 {
    var x_3: f32;
    var local: f32;

    x_3 = x_2;
    let _e7 = x_3;
    if (_e7 > 0.5f) {
        let _e13 = x_3;
        let _e17 = x_3;
        local = (1f - ((2f * (1f - _e13)) * (1f - _e17)));
    } else {
        let _e22 = x_3;
        let _e24 = x_3;
        local = ((2f * _e22) * _e24);
    }
    let _e27 = local;
    return _e27;
}

fn x_random(co_4: vec2<f32>, k: f32) -> f32 {
    var co_5: vec2<f32>;
    var k_1: f32;

    co_5 = co_4;
    k_1 = k;
    let _e9 = co_5;
    let _e14 = k_1;
    return fract((sin(dot((_e9 + vec2(10f)), vec2<f32>((12.9898f + (_e14 * 0.5f)), 80.543f))) * 43758.547f));
}

fn x_corners(co_6: vec2<f32>, k_2: f32) -> vec4<f32> {
    var co_7: vec2<f32>;
    var k_3: f32;
    var c: vec2<f32>;

    co_7 = co_6;
    k_3 = k_2;
    let _e9 = co_7;
    c = floor(_e9);
    let _e12 = c;
    let _e13 = k_3;
    let _e14 = x_random(_e12, _e13);
    let _e15 = c;
    let _e20 = k_3;
    let _e21 = x_random((_e15 + vec2<f32>(1f, 0f)), _e20);
    let _e22 = c;
    let _e27 = k_3;
    let _e28 = x_random((_e22 + vec2<f32>(0f, 1f)), _e27);
    let _e29 = c;
    let _e34 = k_3;
    let _e35 = x_random((_e29 + vec2<f32>(1f, 1f)), _e34);
    return vec4<f32>(_e14, _e21, _e28, _e35);
}

fn x_bilinear(v: vec4<f32>, co_8: vec2<f32>) -> f32 {
    var v_1: vec4<f32>;
    var co_9: vec2<f32>;
    var x_4: f32;

    v_1 = v;
    co_9 = co_8;
    let _e9 = co_9;
    let _e12 = x_ease(fract(_e9.x));
    x_4 = _e12;
    let _e14 = v_1;
    let _e16 = v_1;
    let _e18 = x_4;
    let _e20 = v_1;
    let _e22 = v_1;
    let _e24 = x_4;
    let _e26 = co_9;
    let _e29 = x_ease(fract(_e26.y));
    return mix(mix(_e14.x, _e16.y, _e18), mix(_e20.z, _e22.w, _e24), _e29);
}

fn x_smooth_random(co_10: vec2<f32>, shft: f32) -> f32 {
    var co_11: vec2<f32>;
    var shft_1: f32;

    co_11 = co_10;
    shft_1 = shft;
    let _e9 = co_11;
    let _e10 = shft_1;
    let _e12 = x_corners(_e9, floor(_e10));
    let _e13 = co_11;
    let _e14 = shft_1;
    let _e18 = x_corners(_e13, floor((_e14 + 1f)));
    let _e19 = shft_1;
    let _e21 = x_ease(fract(_e19));
    let _e24 = co_11;
    let _e25 = x_bilinear(mix(_e12, _e18, vec4(_e21)), _e24);
    return _e25;
}

fn gl_transition(p: vec2<f32>) -> vec4<f32> {
    var p_1: vec2<f32>;
    var f: vec3<f32> = vec3(0f);
    var i: f32 = 0f;
    var x_5: f32;
    var sharp: f32;
    var bluramount: f32;
    var turned: f32;
    var blurred_image: vec4<f32> = vec4(0f);
    var dir: vec2<f32> = vec2<f32>(1f, 0f);
    var turn: vec2<f32> = vec2<f32>(-0.5562213f, -0.8310342f);
    var i_1: f32 = 0f;
    var q: vec2<f32>;
    var uv2_: vec2<f32>;

    p_1 = p;
    loop {
        let _e12 = i;
        if !((_e12 < 13f)) {
            break;
        }
        {
            let _e19 = f;
            let _e20 = p_1;
            let _e22 = i;
            let _e23 = x_rand(_e22);
            let _e27 = gl_progress;
            let _e31 = i;
            let _e34 = x_rand((_e31 + 1.43f));
            let _e37 = p_1;
            let _e39 = i;
            let _e42 = x_rand((_e39 + 4.4f));
            let _e46 = gl_progress;
            let _e50 = i;
            let _e53 = x_rand((_e50 + 2.4f));
            f = (_e19 + vec3((sin(((((_e20.x * _e23) * 6f) + (_e27 * 8f)) + _e34)) * sin(((((_e37.y * _e42) * 6f) + (_e46 * 6f)) + _e53)))));
            let _e59 = p_1;
            let _e61 = gl_progress;
            let _e65 = i;
            let _e68 = x_corners(vec2((_e61 * 1.3f)), (_e65 + 1f));
            let _e69 = gl_progress;
            let _e73 = x_bilinear(_e68, vec2((_e69 * 1.3f)));
            x_5 = (_e59.x - _e73);
            let _e78 = i;
            let _e79 = x_rand(_e78);
            sharp = mix(20f, 70f, _e79);
            let _e82 = x_5;
            let _e84 = sharp;
            if ((abs(_e82) * _e84) < 1f) {
                let _e88 = f;
                let _e90 = x_5;
                let _e91 = p_1;
                let _e93 = gl_progress;
                let _e97 = i;
                let _e100 = x_smooth_random(vec2((_e93 * 0.5f)), (_e97 + 6.25f));
                let _e104 = sharp;
                f = (_e88 + vec3((1f - clamp((length(vec2<f32>(_e90, (_e91.y - _e100))) * _e104), 0f, 1f))));
            }
        }
        continuing {
            let _e16 = i;
            i = (_e16 + 1f);
        }
    }
    let _e112 = f;
    f = (_e112 + vec3(4f));
    let _e116 = f;
    f = (_e116 / vec3(11f));
    let _e120 = f;
    let _e128 = gl_progress;
    let _e135 = x_pow3_((_e120 * vec3<f32>(1f, 0.7f, 0.6f)), vec3<f32>(1f, (2f - sin((_e128 * 3.1415927f))), 1.3f));
    f = _e135;
    let _e136 = f;
    let _e137 = gl_progress;
    f = (_e136 * sin((_e137 * 3.1415927f)));
    let _e142 = p_1;
    p_1 = (_e142 - vec2(0.5f));
    let _e146 = p_1;
    let _e148 = gl_progress;
    let _e153 = x_smooth_random(vec2((_e148 * 5f)), 6.3f);
    let _e154 = gl_progress;
    p_1 = (_e146 * (1f + ((_e153 * sin((_e154 * 3.1415927f))) * 0.05f)));
    let _e163 = p_1;
    p_1 = (_e163 + vec2(0.5f));
    let _e167 = gl_progress;
    bluramount = (sin((_e167 * 3.1415927f)) * 0.03f);
    let _e174 = gl_progress;
    let _e176 = x_sigmoid(_e174, 10f);
    turned = _e176;
    loop {
        let _e193 = i_1;
        if !((_e193 < 50f)) {
            break;
        }
        {
            let _e200 = dir;
            let _e201 = i_1;
            let _e202 = p_1;
            let _e204 = p_1;
            let _e208 = x_rand_1(vec2<f32>(_e201, (_e202.x + _e204.y)));
            let _e209 = bluramount;
            q = (_e200 * (_e208 + _e209));
            let _e213 = p_1;
            let _e214 = q;
            let _e215 = bluramount;
            uv2_ = (_e213 + (_e214 * _e215));
            let _e219 = blurred_image;
            let _e220 = uv2_;
            let _e221 = gl_from(_e220);
            let _e222 = uv2_;
            let _e223 = gl_to(_e222);
            let _e224 = turned;
            blurred_image = (_e219 + mix(_e221, _e223, vec4(_e224)));
            let _e228 = dir;
            let _e230 = turn;
            let _e233 = dir;
            let _e235 = turn;
            let _e239 = dir;
            let _e241 = turn;
            let _e244 = dir;
            let _e246 = turn;
            dir = vec2<f32>(((_e228.x * _e230.x) - (_e233.y * _e235.y)), ((_e239.x * _e241.y) + (_e244.y * _e246.x)));
        }
        continuing {
            let _e197 = i_1;
            i_1 = (_e197 + 1f);
        }
    }
    let _e251 = blurred_image;
    blurred_image = (_e251 / vec4(50f));
    let _e255 = blurred_image;
    let _e256 = f;
    return (_e255 + vec4<f32>(_e256.x, _e256.y, _e256.z, 0f));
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

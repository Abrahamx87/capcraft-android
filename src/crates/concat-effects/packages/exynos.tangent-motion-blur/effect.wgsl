// Tangent Motion Blur: from the GL Transitions collection (https://gl-transitions.com),
// author chenkai, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_rand(co: vec2<f32>) -> f32 {
    var co_1: vec2<f32>;

    co_1 = co;
    let _e6 = co_1;
    return fract((sin(dot(_e6.xy, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn x_motionBlurFrom(_st: vec2<f32>, speed: vec2<f32>) -> vec4<f32> {
    var _st_1: vec2<f32>;
    var speed_1: vec2<f32>;
    var texCoord: vec2<f32>;
    var color: vec3<f32> = vec3(0f);
    var alpha: f32 = 0f;
    var total: f32 = 0f;
    var offset: f32;
    var t: f32 = 0f;
    var percent: f32;
    var weight: f32;
    var newuv: vec2<f32>;
    var c: vec4<f32>;

    _st_1 = _st;
    speed_1 = speed;
    let _e8 = _st_1;
    texCoord = (_e8.xy / vec2(1f));
    let _e22 = _st_1;
    let _e23 = x_rand(_e22);
    offset = _e23;
    loop {
        let _e27 = t;
        if !((_e27 <= 20f)) {
            break;
        }
        {
            let _e34 = t;
            let _e35 = offset;
            percent = ((_e34 + _e35) / 20f);
            let _e41 = percent;
            let _e42 = percent;
            let _e43 = percent;
            weight = (4f * (_e41 - (_e42 * _e43)));
            let _e48 = texCoord;
            let _e49 = speed_1;
            let _e50 = percent;
            newuv = (_e48 + (_e49 * _e50));
            let _e54 = newuv;
            newuv = fract(_e54);
            let _e56 = newuv;
            let _e57 = gl_from(_e56);
            c = _e57;
            let _e59 = color;
            let _e60 = c;
            let _e62 = c;
            let _e65 = weight;
            color = (_e59 + ((_e60.xyz * _e62.w) * _e65));
            let _e68 = alpha;
            let _e69 = c;
            let _e71 = weight;
            alpha = (_e68 + (_e69.w * _e71));
            let _e74 = total;
            let _e75 = weight;
            total = (_e74 + _e75);
        }
        continuing {
            let _e31 = t;
            t = (_e31 + 1f);
        }
    }
    let _e77 = color;
    let _e78 = alpha;
    let _e82 = (_e77 / vec3(max(_e78, 0.00001f)));
    let _e83 = alpha;
    let _e84 = total;
    return vec4<f32>(_e82.x, _e82.y, _e82.z, (_e83 / _e84));
}

fn x_motionBlurTo(_st_2: vec2<f32>, speed_2: vec2<f32>) -> vec4<f32> {
    var _st_3: vec2<f32>;
    var speed_3: vec2<f32>;
    var texCoord_1: vec2<f32>;
    var color_1: vec3<f32> = vec3(0f);
    var alpha_1: f32 = 0f;
    var total_1: f32 = 0f;
    var offset_1: f32;
    var t_1: f32 = 0f;
    var percent_1: f32;
    var weight_1: f32;
    var newuv_1: vec2<f32>;
    var c_1: vec4<f32>;

    _st_3 = _st_2;
    speed_3 = speed_2;
    let _e8 = _st_3;
    texCoord_1 = (_e8.xy / vec2(1f));
    let _e22 = _st_3;
    let _e23 = x_rand(_e22);
    offset_1 = _e23;
    loop {
        let _e27 = t_1;
        if !((_e27 <= 20f)) {
            break;
        }
        {
            let _e34 = t_1;
            let _e35 = offset_1;
            percent_1 = ((_e34 + _e35) / 20f);
            let _e41 = percent_1;
            let _e42 = percent_1;
            let _e43 = percent_1;
            weight_1 = (4f * (_e41 - (_e42 * _e43)));
            let _e48 = texCoord_1;
            let _e49 = speed_3;
            let _e50 = percent_1;
            newuv_1 = (_e48 + (_e49 * _e50));
            let _e54 = newuv_1;
            newuv_1 = fract(_e54);
            let _e56 = newuv_1;
            let _e57 = gl_to(_e56);
            c_1 = _e57;
            let _e59 = color_1;
            let _e60 = c_1;
            let _e62 = c_1;
            let _e65 = weight_1;
            color_1 = (_e59 + ((_e60.xyz * _e62.w) * _e65));
            let _e68 = alpha_1;
            let _e69 = c_1;
            let _e71 = weight_1;
            alpha_1 = (_e68 + (_e69.w * _e71));
            let _e74 = total_1;
            let _e75 = weight_1;
            total_1 = (_e74 + _e75);
        }
        continuing {
            let _e31 = t_1;
            t_1 = (_e31 + 1f);
        }
    }
    let _e77 = color_1;
    let _e78 = alpha_1;
    let _e82 = (_e77 / vec3(max(_e78, 0.00001f)));
    let _e83 = alpha_1;
    let _e84 = total_1;
    return vec4<f32>(_e82.x, _e82.y, _e82.z, (_e83 / _e84));
}

fn x_A(aA1_: f32, aA2_: f32) -> f32 {
    var aA1_1: f32;
    var aA2_1: f32;

    aA1_1 = aA1_;
    aA2_1 = aA2_;
    let _e10 = aA2_1;
    let _e14 = aA1_1;
    return ((1f - (3f * _e10)) + (3f * _e14));
}

fn x_B(aA1_2: f32, aA2_2: f32) -> f32 {
    var aA1_3: f32;
    var aA2_3: f32;

    aA1_3 = aA1_2;
    aA2_3 = aA2_2;
    let _e9 = aA2_3;
    let _e12 = aA1_3;
    return ((3f * _e9) - (6f * _e12));
}

fn x_C(aA1_4: f32) -> f32 {
    var aA1_5: f32;

    aA1_5 = aA1_4;
    let _e7 = aA1_5;
    return (3f * _e7);
}

fn x_GetSlope(aT: f32, aA1_6: f32, aA2_4: f32) -> f32 {
    var aT_1: f32;
    var aA1_7: f32;
    var aA2_5: f32;

    aT_1 = aT;
    aA1_7 = aA1_6;
    aA2_5 = aA2_4;
    let _e11 = aA1_7;
    let _e12 = aA2_5;
    let _e13 = x_A(_e11, _e12);
    let _e15 = aT_1;
    let _e17 = aT_1;
    let _e20 = aA1_7;
    let _e21 = aA2_5;
    let _e22 = x_B(_e20, _e21);
    let _e24 = aT_1;
    let _e27 = aA1_7;
    let _e28 = x_C(_e27);
    return (((((3f * _e13) * _e15) * _e17) + ((2f * _e22) * _e24)) + _e28);
}

fn x_CalcBezier(aT_2: f32, aA1_8: f32, aA2_6: f32) -> f32 {
    var aT_3: f32;
    var aA1_9: f32;
    var aA2_7: f32;

    aT_3 = aT_2;
    aA1_9 = aA1_8;
    aA2_7 = aA2_6;
    let _e10 = aA1_9;
    let _e11 = aA2_7;
    let _e12 = x_A(_e10, _e11);
    let _e13 = aT_3;
    let _e15 = aA1_9;
    let _e16 = aA2_7;
    let _e17 = x_B(_e15, _e16);
    let _e19 = aT_3;
    let _e21 = aA1_9;
    let _e22 = x_C(_e21);
    let _e24 = aT_3;
    return (((((_e12 * _e13) + _e17) * _e19) + _e22) * _e24);
}

fn x_GetTForX(aX: f32, mX1_: f32, mX2_: f32) -> f32 {
    var aX_1: f32;
    var mX1_1: f32;
    var mX2_1: f32;
    var aGuessT: f32;
    var i: i32 = 0i;
    var currentSlope: f32;
    var currentX: f32;

    aX_1 = aX;
    mX1_1 = mX1_;
    mX2_1 = mX2_;
    let _e10 = aX_1;
    aGuessT = _e10;
    loop {
        let _e14 = i;
        if !((_e14 < 4i)) {
            break;
        }
        {
            let _e21 = aGuessT;
            let _e22 = mX1_1;
            let _e23 = mX2_1;
            let _e24 = x_GetSlope(_e21, _e22, _e23);
            currentSlope = _e24;
            let _e26 = currentSlope;
            if (_e26 == 0f) {
                let _e29 = aGuessT;
                return _e29;
            }
            let _e30 = aGuessT;
            let _e31 = mX1_1;
            let _e32 = mX2_1;
            let _e33 = x_CalcBezier(_e30, _e31, _e32);
            let _e34 = aX_1;
            currentX = (_e33 - _e34);
            let _e37 = aGuessT;
            let _e38 = currentX;
            let _e39 = currentSlope;
            aGuessT = (_e37 - (_e38 / _e39));
        }
        continuing {
            let _e18 = i;
            i = (_e18 + 1i);
        }
    }
    let _e42 = aGuessT;
    return _e42;
}

fn x_KeySpline(aX_2: f32, mX1_2: f32, mY1_: f32, mX2_2: f32, mY2_: f32) -> f32 {
    var aX_3: f32;
    var mX1_3: f32;
    var mY1_1: f32;
    var mX2_3: f32;
    var mY2_1: f32;

    aX_3 = aX_2;
    mX1_3 = mX1_2;
    mY1_1 = mY1_;
    mX2_3 = mX2_2;
    mY2_1 = mY2_;
    let _e14 = mX1_3;
    let _e15 = mY1_1;
    let _e17 = mX2_3;
    let _e18 = mY2_1;
    if ((_e14 == _e15) && (_e17 == _e18)) {
        let _e21 = aX_3;
        return _e21;
    }
    let _e22 = aX_3;
    let _e23 = mX1_3;
    let _e24 = mX2_3;
    let _e25 = x_GetTForX(_e22, _e23, _e24);
    let _e26 = mY1_1;
    let _e27 = mY2_1;
    let _e28 = x_CalcBezier(_e25, _e26, _e27);
    return _e28;
}

fn x_normpdf(x: f32) -> f32 {
    var x_1: f32;
    var d: f32;

    x_1 = x;
    let _e6 = x_1;
    d = (_e6 - 0.5f);
    let _e12 = d;
    let _e14 = d;
    return exp(((-20f * _e12) * _e14));
}

fn x_rotateUv(uv: vec2<f32>, angle: f32, anchor: vec2<f32>, zDirection: f32) -> vec2<f32> {
    var uv_1: vec2<f32>;
    var angle_1: f32;
    var anchor_1: vec2<f32>;
    var zDirection_1: f32;
    var s: f32;
    var c_2: f32;
    var m: mat2x2<f32>;

    uv_1 = uv;
    angle_1 = angle;
    anchor_1 = anchor;
    zDirection_1 = zDirection;
    let _e12 = uv_1;
    let _e13 = anchor_1;
    uv_1 = (_e12 - _e13);
    let _e15 = angle_1;
    s = sin(_e15);
    let _e18 = angle_1;
    c_2 = cos(_e18);
    let _e21 = c_2;
    let _e22 = s;
    let _e24 = s;
    let _e25 = c_2;
    m = mat2x2<f32>(vec2<f32>(_e21, -(_e22)), vec2<f32>(_e24, _e25));
    let _e30 = m;
    let _e31 = uv_1;
    uv_1 = (_e30 * _e31);
    let _e33 = uv_1;
    let _e34 = anchor_1;
    uv_1 = (_e33 + _e34);
    let _e36 = uv_1;
    return _e36;
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var myst: vec2<f32>;
    var animationTime: f32;
    var easingTime: f32;
    var blur: f32;
    var r: f32 = 0f;
    var rotation: f32 = 3.14159f;
    var mystCurrent: vec2<f32>;
    var timeInterval: f32 = 0.0334f;
    var mystNext: vec2<f32>;
    var speed_4: vec2<f32>;

    uv_3 = uv_2;
    let _e6 = uv_3;
    myst = _e6;
    let _e8 = gl_progress;
    animationTime = _e8;
    let _e10 = animationTime;
    let _e15 = x_KeySpline(_e10, 0.68f, 0.01f, 0.17f, 0.98f);
    easingTime = _e15;
    let _e17 = easingTime;
    let _e18 = x_normpdf(_e17);
    blur = (max((_e18 - 0.006737947f), 0f) / 0.99326205f);
    let _e40 = easingTime;
    if (_e40 <= 0.5f) {
        {
            let _e43 = rotation;
            let _e44 = easingTime;
            r = (_e43 * _e44);
        }
    } else {
        {
            let _e46 = rotation;
            let _e48 = rotation;
            let _e49 = easingTime;
            r = (-(_e46) + (_e48 * _e49));
        }
    }
    let _e52 = myst;
    mystCurrent = _e52;
    let _e55 = mystCurrent;
    let _e58 = gl_ratio;
    mystCurrent.y = (_e55.y * (1f / _e58));
    let _e61 = mystCurrent;
    let _e62 = r;
    let _e68 = x_rotateUv(_e61, _e62, vec2<f32>(1f, 0f), -1f);
    mystCurrent = _e68;
    let _e70 = mystCurrent;
    let _e72 = gl_ratio;
    mystCurrent.y = (_e70.y * _e72);
    let _e78 = easingTime;
    if (_e78 <= 0.5f) {
        {
            let _e81 = rotation;
            let _e82 = easingTime;
            let _e83 = timeInterval;
            r = (_e81 * (_e82 + _e83));
        }
    } else {
        {
            let _e86 = rotation;
            let _e88 = rotation;
            let _e89 = easingTime;
            let _e90 = timeInterval;
            r = (-(_e86) + (_e88 * (_e89 + _e90)));
        }
    }
    let _e94 = myst;
    mystNext = _e94;
    let _e97 = mystNext;
    let _e100 = gl_ratio;
    mystNext.y = (_e97.y * (1f / _e100));
    let _e103 = mystNext;
    let _e104 = r;
    let _e110 = x_rotateUv(_e103, _e104, vec2<f32>(1f, 0f), -1f);
    mystNext = _e110;
    let _e112 = mystNext;
    let _e114 = gl_ratio;
    mystNext.y = (_e112.y * _e114);
    let _e116 = mystNext;
    let _e117 = mystCurrent;
    let _e119 = timeInterval;
    let _e122 = blur;
    speed_4 = ((((_e116 - _e117) / vec2(_e119)) * _e122) * 0.5f);
    let _e127 = easingTime;
    if (_e127 <= 0.5f) {
        {
            let _e130 = mystCurrent;
            let _e131 = speed_4;
            let _e132 = x_motionBlurFrom(_e130, _e131);
            return _e132;
        }
    } else {
        {
            let _e133 = mystCurrent;
            let _e134 = speed_4;
            let _e135 = x_motionBlurTo(_e133, _e134);
            return _e135;
        }
    }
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

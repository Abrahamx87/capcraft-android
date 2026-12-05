// Cube: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_persp: f32 = 0.7f;
const x_unzoom: f32 = 0.3f;
const x_reflection: f32 = 0.4f;
const x_floating: f32 = 3f;
const x_shading: f32 = 0.5f;
const x_PI: f32 = 3.1415927f;
const x_EDGE: f32 = 0.002f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_hitBox(eye: vec3<f32>, dir: vec3<f32>, w: f32, c: f32, s: f32) -> vec4<f32> {
    var eye_1: vec3<f32>;
    var dir_1: vec3<f32>;
    var w_1: f32;
    var c_1: f32;
    var s_1: f32;
    var pivot: vec2<f32>;
    var e: vec2<f32>;
    var o: vec2<f32>;
    var d: vec2<f32>;
    var local: f32;
    var local_1: f32;
    var inv: vec2<f32>;
    var t0_: vec2<f32>;
    var t1_: vec2<f32>;
    var tn: vec2<f32>;
    var tf: vec2<f32>;
    var tin: f32;
    var hit: vec2<f32>;
    var y: f32;

    eye_1 = eye;
    dir_1 = dir;
    w_1 = w;
    c_1 = c;
    s_1 = s;
    let _e22 = w_1;
    pivot = vec2((0.5f * _e22));
    let _e26 = eye_1;
    let _e28 = pivot;
    e = (_e26.xz - _e28);
    let _e31 = e;
    let _e33 = c_1;
    let _e35 = e;
    let _e37 = s_1;
    let _e40 = e;
    let _e43 = s_1;
    let _e45 = e;
    let _e47 = c_1;
    let _e51 = pivot;
    o = (vec2<f32>(((_e31.x * _e33) + (_e35.y * _e37)), ((-(_e40.x) * _e43) + (_e45.y * _e47))) + _e51);
    let _e54 = dir_1;
    let _e56 = c_1;
    let _e58 = dir_1;
    let _e60 = s_1;
    let _e63 = dir_1;
    let _e66 = s_1;
    let _e68 = dir_1;
    let _e70 = c_1;
    d = vec2<f32>(((_e54.x * _e56) + (_e58.z * _e60)), ((-(_e63.x) * _e66) + (_e68.z * _e70)));
    let _e76 = d;
    if (_e76.x < 0f) {
        let _e80 = d;
        local = min(_e80.x, -0.000001f);
    } else {
        let _e85 = d;
        local = max(_e85.x, 0.000001f);
    }
    let _e90 = local;
    let _e91 = d;
    if (_e91.y < 0f) {
        let _e95 = d;
        local_1 = min(_e95.y, -0.000001f);
    } else {
        let _e100 = d;
        local_1 = max(_e100.y, 0.000001f);
    }
    let _e105 = local_1;
    inv = (vec2(1f) / vec2<f32>(_e90, _e105));
    let _e112 = o;
    let _e114 = inv;
    t0_ = ((vec2(0f) - _e112) * _e114);
    let _e117 = w_1;
    let _e119 = o;
    let _e121 = inv;
    t1_ = ((vec2(_e117) - _e119) * _e121);
    let _e124 = t0_;
    let _e125 = t1_;
    tn = min(_e124, _e125);
    let _e128 = t0_;
    let _e129 = t1_;
    tf = max(_e128, _e129);
    let _e132 = tn;
    let _e134 = tn;
    tin = max(_e132.x, _e134.y);
    let _e138 = tin;
    let _e141 = tin;
    let _e142 = tf;
    let _e144 = tf;
    if ((_e138 <= 0f) || (_e141 > min(_e142.x, _e144.y))) {
        return vec4(-1f);
    }
    let _e152 = o;
    let _e153 = tin;
    let _e154 = d;
    hit = (_e152 + (_e153 * _e154));
    let _e158 = eye_1;
    let _e160 = tin;
    let _e161 = dir_1;
    y = (_e158.y + (_e160 * _e161.y));
    let _e166 = y;
    let _e169 = y;
    if ((_e166 < 0f) || (_e169 > 1f)) {
        return vec4(-1f);
    }
    let _e176 = tn;
    let _e178 = tn;
    if (_e176.y >= _e178.x) {
        {
            let _e181 = d;
            if (_e181.y <= 0f) {
                return vec4(-1f);
            }
            let _e188 = tin;
            let _e189 = hit;
            let _e191 = w_1;
            let _e193 = y;
            return vec4<f32>(_e188, (_e189.x / _e191), _e193, 0f);
        }
    }
    let _e196 = d;
    if (_e196.x <= 0f) {
        return vec4(-1f);
    }
    let _e203 = tin;
    let _e205 = hit;
    let _e207 = w_1;
    let _e210 = y;
    return vec4<f32>(_e203, (1f - (_e205.y / _e207)), _e210, 1f);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var w_2: f32;
    var turn: f32;
    var a: f32;
    var c_2: f32;
    var s_2: f32;
    var motion: f32;
    var zoom: f32;
    var dist: f32;
    var eye_2: vec3<f32>;
    var sp: vec2<f32>;
    var dir_2: vec3<f32>;
    var px: f32;
    var shade0_: f32;
    var shade1_: f32;
    var front: vec4<f32> = vec4(0f);
    var b: vec4<f32>;
    var local_2: vec4<f32>;
    var img: vec4<f32>;
    var m: f32 = 1f;
    var e_1: f32;
    var local_3: vec3<f32>;
    var n: vec3<f32>;
    var fore: f32;
    var local_4: f32;
    var edge: f32;
    var local_5: f32;
    var local_6: f32;
    var ground: vec4<f32> = vec4(0f);
    var h: f32 = 0.015f;
    var tf_1: f32;
    var f: vec3<f32>;
    var meye: vec3<f32>;
    var mdir: vec3<f32>;
    var r: vec4<f32>;
    var local_7: vec4<f32>;
    var img_1: vec4<f32>;
    var k: f32;
    var local_8: f32;
    var q: vec2<f32>;
    var l: vec2<f32>;
    var soft: f32;
    var sh: f32;
    var bl: vec2<f32>;
    var local_9: f32;
    var color: vec4<f32>;
    var local_10: vec4<f32>;

    uv_1 = uv;
    let _e13 = gl_ratio;
    w_2 = _e13;
    let _e15 = gl_progress;
    let _e16 = gl_progress;
    let _e20 = gl_progress;
    turn = ((_e15 * _e16) * (3f - (2f * _e20)));
    let _e28 = turn;
    a = (1.5707964f * _e28);
    let _e31 = a;
    c_2 = cos(_e31);
    let _e34 = a;
    s_2 = sin(_e34);
    let _e37 = gl_progress;
    if (_e37 >= 1f) {
        {
            c_2 = 0f;
            s_2 = 1f;
        }
    }
    let _e42 = gl_progress;
    motion = sin((x_PI * clamp(_e42, 0f, 1f)));
    let _e53 = motion;
    zoom = (1f + (0.3f * _e53));
    let _e58 = w_2;
    dist = ((0.8f * max(_e58, 1f)) / 0.7f);
    let _e69 = w_2;
    let _e72 = dist;
    eye_2 = vec3<f32>((0.5f * _e69), 0.5f, -(_e72));
    let _e76 = uv_1;
    let _e80 = zoom;
    sp = (((_e76 - vec2(0.5f)) * _e80) + vec2(0.5f));
    let _e86 = sp;
    let _e88 = w_2;
    let _e90 = sp;
    let _e94 = eye_2;
    dir_2 = (vec3<f32>((_e86.x * _e88), _e90.y, 0f) - _e94);
    let _e97 = zoom;
    let _e100 = motion;
    px = ((x_EDGE * _e97) * min((10f * _e100), 1f));
    let _e108 = c_2;
    shade0_ = (1f - (x_shading * (1f - _e108)));
    let _e115 = s_2;
    shade1_ = (1f - (x_shading * (1f - _e115)));
    let _e123 = eye_2;
    let _e124 = dir_2;
    let _e125 = w_2;
    let _e126 = c_2;
    let _e127 = s_2;
    let _e128 = x_hitBox(_e123, _e124, _e125, _e126, _e127);
    b = _e128;
    let _e130 = b;
    if (_e130.x > 0f) {
        {
            let _e134 = b;
            if (_e134.w < 0.5f) {
                let _e138 = b;
                let _e140 = b;
                let _e143 = gl_from(vec2<f32>(_e138.y, _e140.z));
                local_2 = _e143;
            } else {
                let _e144 = b;
                let _e146 = b;
                let _e149 = gl_to(vec2<f32>(_e144.y, _e146.z));
                local_2 = _e149;
            }
            let _e151 = local_2;
            img = _e151;
            let _e155 = px;
            if (_e155 > 0f) {
                {
                    let _e158 = px;
                    let _e159 = b;
                    e_1 = (_e158 * _e159.x);
                    let _e163 = b;
                    if (_e163.w < 0.5f) {
                        let _e167 = s_2;
                        let _e169 = c_2;
                        local_3 = vec3<f32>(_e167, 0f, -(_e169));
                    } else {
                        let _e172 = c_2;
                        let _e175 = s_2;
                        local_3 = vec3<f32>(-(_e172), 0f, -(_e175));
                    }
                    let _e179 = local_3;
                    n = _e179;
                    let _e181 = n;
                    let _e182 = dir_2;
                    fore = max(abs(dot(_e181, normalize(_e182))), 0.05f);
                    let _e189 = b;
                    if (_e189.w < 0.5f) {
                        let _e194 = b;
                        local_4 = (1f - _e194.y);
                    } else {
                        let _e197 = b;
                        local_4 = _e197.y;
                    }
                    let _e200 = local_4;
                    edge = _e200;
                    let _e202 = b;
                    let _e205 = b;
                    let _e209 = e_1;
                    let _e214 = edge;
                    let _e215 = w_2;
                    let _e217 = fore;
                    let _e219 = e_1;
                    m = (clamp((min(_e202.z, (1f - _e205.z)) / _e209), 0f, 1f) * clamp((((_e214 * _e215) * _e217) / _e219), 0f, 1f));
                }
            }
            let _e225 = m;
            let _e228 = img;
            if ((_e225 >= 1f) && (_e228.w >= 1f)) {
                {
                    let _e233 = img;
                    let _e235 = b;
                    if (_e235.w < 0.5f) {
                        let _e239 = shade0_;
                        local_5 = _e239;
                    } else {
                        let _e240 = shade1_;
                        local_5 = _e240;
                    }
                    let _e242 = local_5;
                    let _e243 = (_e233.xyz * _e242);
                    let _e244 = img;
                    return vec4<f32>(_e243.x, _e243.y, _e243.z, _e244.w);
                }
            }
            let _e250 = img;
            let _e252 = b;
            if (_e252.w < 0.5f) {
                let _e256 = shade0_;
                local_6 = _e256;
            } else {
                let _e257 = shade1_;
                local_6 = _e257;
            }
            let _e259 = local_6;
            let _e261 = img;
            let _e263 = ((_e250.xyz * _e259) * _e261.w);
            let _e264 = img;
            let _e270 = m;
            front = (vec4<f32>(_e263.x, _e263.y, _e263.z, _e264.w) * _e270);
        }
    }
    let _e281 = dir_2;
    let _e285 = motion;
    if ((_e281.y < 0f) && (_e285 > 0f)) {
        {
            let _e289 = eye_2;
            let _e291 = h;
            let _e294 = dir_2;
            tf_1 = (-((_e289.y + _e291)) / _e294.y);
            let _e298 = eye_2;
            let _e299 = tf_1;
            let _e300 = dir_2;
            f = (_e298 + (_e299 * _e300));
            let _e304 = eye_2;
            let _e308 = h;
            let _e310 = eye_2;
            let _e313 = eye_2;
            meye = vec3<f32>(_e304.x, ((-2f * _e308) - _e310.y), _e313.z);
            let _e317 = dir_2;
            let _e319 = dir_2;
            let _e322 = dir_2;
            mdir = vec3<f32>(_e317.x, -(_e319.y), _e322.z);
            let _e326 = meye;
            let _e327 = mdir;
            let _e328 = w_2;
            let _e329 = c_2;
            let _e330 = s_2;
            let _e331 = x_hitBox(_e326, _e327, _e328, _e329, _e330);
            r = _e331;
            let _e333 = r;
            if (_e333.x > 0f) {
                {
                    let _e337 = r;
                    if (_e337.w < 0.5f) {
                        let _e341 = r;
                        let _e343 = r;
                        let _e346 = gl_from(vec2<f32>(_e341.y, _e343.z));
                        local_7 = _e346;
                    } else {
                        let _e347 = r;
                        let _e349 = r;
                        let _e352 = gl_to(vec2<f32>(_e347.y, _e349.z));
                        local_7 = _e352;
                    }
                    let _e354 = local_7;
                    img_1 = _e354;
                    let _e361 = r;
                    let _e366 = r;
                    k = ((0.4f * (1f - _e361.z)) * (1f - _e366.z));
                    let _e371 = img_1;
                    let _e373 = r;
                    if (_e373.w < 0.5f) {
                        let _e377 = shade0_;
                        local_8 = _e377;
                    } else {
                        let _e378 = shade1_;
                        local_8 = _e378;
                    }
                    let _e380 = local_8;
                    let _e382 = img_1;
                    let _e384 = ((_e371.xyz * _e380) * _e382.w);
                    let _e385 = img_1;
                    let _e391 = k;
                    ground = (vec4<f32>(_e384.x, _e384.y, _e384.z, _e385.w) * _e391);
                }
            }
            let _e393 = f;
            let _e396 = w_2;
            q = (_e393.xz - vec2((0.5f * _e396)));
            let _e401 = q;
            let _e403 = c_2;
            let _e405 = q;
            let _e407 = s_2;
            let _e410 = q;
            let _e413 = s_2;
            let _e415 = q;
            let _e417 = c_2;
            l = vec2<f32>(((_e401.x * _e403) + (_e405.y * _e407)), ((-(_e410.x) * _e413) + (_e415.y * _e417)));
            let _e424 = h;
            soft = (0.03f + (1.5f * _e424));
            let _e431 = l;
            let _e434 = w_2;
            let _e443 = soft;
            sh = (0.35f * exp((-(length(max((abs(_e431) - vec2((0.5f * _e434))), vec2(0f)))) / _e443)));
            let _e448 = l;
            let _e450 = w_2;
            bl = (_e448 + vec2((0.5f * _e450)));
            let _e455 = sh;
            let _e456 = l;
            let _e458 = l;
            if (_e456.y < _e458.x) {
                let _e461 = bl;
                let _e463 = w_2;
                let _e470 = gl_from(vec2<f32>(clamp((_e461.x / _e463), 0f, 1f), 0f));
                local_9 = _e470.w;
            } else {
                let _e473 = bl;
                let _e475 = w_2;
                let _e483 = gl_to(vec2<f32>(clamp((1f - (_e473.y / _e475)), 0f, 1f), 0f));
                local_9 = _e483.w;
            }
            let _e486 = local_9;
            sh = (_e455 * _e486);
            let _e488 = ground;
            let _e490 = sh;
            let _e496 = sh;
            ground = ((_e488 * (1f - _e490)) + vec4<f32>(0f, 0f, 0f, _e496));
            let _e499 = ground;
            let _e501 = motion;
            ground = (_e499 * min((6f * _e501), 1f));
        }
    }
    let _e506 = front;
    let _e507 = ground;
    let _e509 = front;
    color = (_e506 + (_e507 * (1f - _e509.w)));
    let _e515 = color;
    if (_e515.w > 0f) {
        let _e519 = color;
        let _e521 = color;
        let _e524 = (_e519.xyz / vec3(_e521.w));
        let _e525 = color;
        local_10 = vec4<f32>(_e524.x, _e524.y, _e524.z, _e525.w);
    } else {
        local_10 = vec4(0f);
    }
    let _e534 = local_10;
    return _e534;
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

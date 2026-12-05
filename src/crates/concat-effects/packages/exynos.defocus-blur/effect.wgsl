// Defocus Blur: from the GL Transitions collection (https://gl-transitions.com),
// author Sergey Kosarevsky, licence MIT. Ported from GLSL to WGSL.
const x_blurSize: f32 = 0.02f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var T: f32;
    var half: f32 = 0.5f;
    var local: f32;
    var D: f32;
    var C0_: vec4<f32>;
    var C1_: vec4<f32>;

    uv_1 = uv;
    let _e7 = gl_progress;
    T = _e7;
    let _e11 = T;
    let _e12 = half;
    if (_e11 < _e12) {
        let _e15 = T;
        let _e16 = half;
        local = mix(0f, x_blurSize, (_e15 / _e16));
    } else {
        let _e20 = T;
        let _e21 = half;
        let _e23 = half;
        local = mix(x_blurSize, 0f, ((_e20 - _e21) / _e23));
    }
    let _e27 = local;
    D = _e27;
    let _e29 = uv_1;
    let _e30 = gl_from(_e29);
    C0_ = _e30;
    let _e32 = uv_1;
    let _e33 = gl_to(_e32);
    C1_ = _e33;
    let _e35 = C0_;
    let _e41 = D;
    let _e43 = uv_1;
    let _e45 = gl_from(((vec2<f32>(-0.326f, -0.406f) * _e41) + _e43));
    C0_ = (_e35 + _e45);
    let _e47 = C1_;
    let _e53 = D;
    let _e55 = uv_1;
    let _e57 = gl_to(((vec2<f32>(-0.326f, -0.406f) * _e53) + _e55));
    C1_ = (_e47 + _e57);
    let _e59 = C0_;
    let _e65 = D;
    let _e67 = uv_1;
    let _e69 = gl_from(((vec2<f32>(-0.84f, -0.074f) * _e65) + _e67));
    C0_ = (_e59 + _e69);
    let _e71 = C1_;
    let _e77 = D;
    let _e79 = uv_1;
    let _e81 = gl_to(((vec2<f32>(-0.84f, -0.074f) * _e77) + _e79));
    C1_ = (_e71 + _e81);
    let _e83 = C0_;
    let _e88 = D;
    let _e90 = uv_1;
    let _e92 = gl_from(((vec2<f32>(-0.696f, 0.457f) * _e88) + _e90));
    C0_ = (_e83 + _e92);
    let _e94 = C1_;
    let _e99 = D;
    let _e101 = uv_1;
    let _e103 = gl_to(((vec2<f32>(-0.696f, 0.457f) * _e99) + _e101));
    C1_ = (_e94 + _e103);
    let _e105 = C0_;
    let _e110 = D;
    let _e112 = uv_1;
    let _e114 = gl_from(((vec2<f32>(-0.203f, 0.621f) * _e110) + _e112));
    C0_ = (_e105 + _e114);
    let _e116 = C1_;
    let _e121 = D;
    let _e123 = uv_1;
    let _e125 = gl_to(((vec2<f32>(-0.203f, 0.621f) * _e121) + _e123));
    C1_ = (_e116 + _e125);
    let _e127 = C0_;
    let _e132 = D;
    let _e134 = uv_1;
    let _e136 = gl_from(((vec2<f32>(0.962f, -0.195f) * _e132) + _e134));
    C0_ = (_e127 + _e136);
    let _e138 = C1_;
    let _e143 = D;
    let _e145 = uv_1;
    let _e147 = gl_to(((vec2<f32>(0.962f, -0.195f) * _e143) + _e145));
    C1_ = (_e138 + _e147);
    let _e149 = C0_;
    let _e154 = D;
    let _e156 = uv_1;
    let _e158 = gl_from(((vec2<f32>(0.473f, -0.48f) * _e154) + _e156));
    C0_ = (_e149 + _e158);
    let _e160 = C1_;
    let _e165 = D;
    let _e167 = uv_1;
    let _e169 = gl_to(((vec2<f32>(0.473f, -0.48f) * _e165) + _e167));
    C1_ = (_e160 + _e169);
    let _e171 = C0_;
    let _e175 = D;
    let _e177 = uv_1;
    let _e179 = gl_from(((vec2<f32>(0.519f, 0.767f) * _e175) + _e177));
    C0_ = (_e171 + _e179);
    let _e181 = C1_;
    let _e185 = D;
    let _e187 = uv_1;
    let _e189 = gl_to(((vec2<f32>(0.519f, 0.767f) * _e185) + _e187));
    C1_ = (_e181 + _e189);
    let _e191 = C0_;
    let _e196 = D;
    let _e198 = uv_1;
    let _e200 = gl_from(((vec2<f32>(0.185f, -0.893f) * _e196) + _e198));
    C0_ = (_e191 + _e200);
    let _e202 = C1_;
    let _e207 = D;
    let _e209 = uv_1;
    let _e211 = gl_to(((vec2<f32>(0.185f, -0.893f) * _e207) + _e209));
    C1_ = (_e202 + _e211);
    let _e213 = C0_;
    let _e217 = D;
    let _e219 = uv_1;
    let _e221 = gl_from(((vec2<f32>(0.507f, 0.064f) * _e217) + _e219));
    C0_ = (_e213 + _e221);
    let _e223 = C1_;
    let _e227 = D;
    let _e229 = uv_1;
    let _e231 = gl_to(((vec2<f32>(0.507f, 0.064f) * _e227) + _e229));
    C1_ = (_e223 + _e231);
    let _e233 = C0_;
    let _e237 = D;
    let _e239 = uv_1;
    let _e241 = gl_from(((vec2<f32>(0.896f, 0.412f) * _e237) + _e239));
    C0_ = (_e233 + _e241);
    let _e243 = C1_;
    let _e247 = D;
    let _e249 = uv_1;
    let _e251 = gl_to(((vec2<f32>(0.896f, 0.412f) * _e247) + _e249));
    C1_ = (_e243 + _e251);
    let _e253 = C0_;
    let _e259 = D;
    let _e261 = uv_1;
    let _e263 = gl_from(((vec2<f32>(-0.322f, -0.933f) * _e259) + _e261));
    C0_ = (_e253 + _e263);
    let _e265 = C1_;
    let _e271 = D;
    let _e273 = uv_1;
    let _e275 = gl_to(((vec2<f32>(-0.322f, -0.933f) * _e271) + _e273));
    C1_ = (_e265 + _e275);
    let _e277 = C0_;
    let _e283 = D;
    let _e285 = uv_1;
    let _e287 = gl_from(((vec2<f32>(-0.792f, -0.598f) * _e283) + _e285));
    C0_ = (_e277 + _e287);
    let _e289 = C1_;
    let _e295 = D;
    let _e297 = uv_1;
    let _e299 = gl_to(((vec2<f32>(-0.792f, -0.598f) * _e295) + _e297));
    C1_ = (_e289 + _e299);
    let _e301 = C0_;
    C0_ = (_e301 / vec4(13f));
    let _e305 = C1_;
    C1_ = (_e305 / vec4(13f));
    let _e309 = C0_;
    let _e310 = C1_;
    let _e311 = T;
    return mix(_e309, _e310, vec4(_e311));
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

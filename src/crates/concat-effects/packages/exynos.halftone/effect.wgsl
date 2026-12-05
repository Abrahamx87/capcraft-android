// Halftone: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_dots: f32 = 28f;
const x_angle: f32 = 45f;
const x_paper: vec4<f32> = vec4<f32>(1f, 1f, 1f, 1f);

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_dotRadius(c: vec4<f32>) -> f32 {
    var c_1: vec4<f32>;
    var shade: f32;

    c_1 = c;
    let _e10 = c_1;
    shade = (1f - dot(_e10.xyz, vec3<f32>(0.299f, 0.587f, 0.114f)));
    let _e21 = shade;
    let _e27 = c_1;
    return (mix(0.1f, 0.74f, sqrt(clamp(_e21, 0f, 1f))) * _e27.w);
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var h: f32;
    var t: f32;
    var a: f32 = 0.7853982f;
    var rot: mat2x2<f32>;
    var scale: vec2<f32>;
    var g: vec2<f32>;
    var base: vec2<f32>;
    var local: vec4<f32>;
    var pixel: vec4<f32>;
    var best: f32 = 1000f;
    var ink: vec4<f32>;
    var i: i32 = 0i;
    var center: vec2<f32>;
    var cuv: vec2<f32>;
    var cf: vec4<f32>;
    var ct: vec4<f32>;
    var m: f32;
    var r: f32;
    var sd: f32;

    uv_1 = uv;
    let _e11 = gl_progress;
    let _e16 = gl_progress;
    h = (smoothstep(0f, 0.3f, _e11) * (1f - smoothstep(0.7f, 1f, _e16)));
    let _e21 = gl_progress;
    t = ((_e21 - 0.3f) / 0.4f);
    let _e30 = a;
    let _e32 = a;
    let _e34 = a;
    let _e37 = a;
    rot = mat2x2<f32>(vec2<f32>(cos(_e30), sin(_e32)), vec2<f32>(-(sin(_e34)), cos(_e37)));
    let _e43 = gl_ratio;
    let _e47 = gl_ratio;
    scale = ((vec2<f32>(_e43, 1f) * x_dots) / vec2(min(_e47, 1f)));
    let _e53 = rot;
    let _e54 = uv_1;
    let _e58 = scale;
    g = (_e53 * ((_e54 - vec2(0.5f)) * _e58));
    let _e62 = g;
    base = (floor((_e62 - vec2(0.5f))) + vec2(0.5f));
    let _e71 = gl_progress;
    if (_e71 < 0.5f) {
        let _e74 = uv_1;
        let _e75 = gl_from(_e74);
        local = _e75;
    } else {
        let _e76 = uv_1;
        let _e77 = gl_to(_e76);
        local = _e77;
    }
    let _e79 = local;
    pixel = _e79;
    let _e83 = pixel;
    ink = _e83;
    loop {
        let _e87 = i;
        if !((_e87 < 4i)) {
            break;
        }
        {
            let _e94 = base;
            let _e95 = i;
            let _e96 = f32(_e95);
            let _e102 = i;
            center = (_e94 + vec2<f32>((_e96 - (floor((_e96 / 2f)) * 2f)), floor((f32(_e102) / 2f))));
            let _e110 = center;
            let _e111 = rot;
            let _e113 = scale;
            cuv = (((_e110 * _e111) / _e113) + vec2(0.5f));
            let _e119 = cuv;
            let _e120 = gl_from(_e119);
            cf = _e120;
            let _e122 = cuv;
            let _e123 = gl_to(_e122);
            ct = _e123;
            let _e128 = t;
            let _e131 = cuv;
            m = smoothstep(0f, 1f, clamp(((2.5f * _e128) - (1.5f * _e131.x)), 0f, 1f));
            let _e141 = cf;
            let _e142 = x_dotRadius(_e141);
            let _e143 = ct;
            let _e144 = x_dotRadius(_e143);
            let _e145 = m;
            let _e147 = h;
            r = mix(0.78f, mix(_e142, _e144, _e145), _e147);
            let _e150 = g;
            let _e151 = center;
            let _e154 = r;
            sd = (length((_e150 - _e151)) - _e154);
            let _e157 = sd;
            let _e158 = best;
            if (_e157 < _e158) {
                {
                    let _e160 = sd;
                    best = _e160;
                    let _e161 = pixel;
                    let _e162 = cf;
                    let _e163 = ct;
                    let _e164 = m;
                    let _e167 = h;
                    ink = mix(_e161, mix(_e162, _e163, vec4(_e164)), vec4(_e167));
                }
            }
        }
        continuing {
            let _e91 = i;
            i = (_e91 + 1i);
        }
    }
    let _e170 = ink;
    let _e175 = best;
    return mix(x_paper, _e170, vec4((1f - smoothstep(-0.06f, 0.06f, _e175))));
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

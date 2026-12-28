// Zoom Wipe Right: from the GL Transitions collection (https://gl-transitions.com),
// author Handk, licence MIT. Ported from GLSL to WGSL.
const x_zoom_quickness: f32 = 0.8f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_zoom(uv: vec2<f32>, amount: f32) -> vec2<f32> {
    var uv_1: vec2<f32>;
    var amount_1: f32;

    uv_1 = uv;
    amount_1 = amount;
    let _e9 = amount_1;
    if (_e9 < 0.5f) {
        let _e13 = uv_1;
        let _e18 = amount_1;
        return (vec2(0.5f) + ((_e13 - vec2(0.5f)) * (1f - _e18)));
    } else {
        let _e24 = uv_1;
        let _e28 = amount_1;
        return (vec2(0.5f) + ((_e24 - vec2(0.5f)) * _e28));
    }
}

fn gl_transition(uv_2: vec2<f32>) -> vec4<f32> {
    var uv_3: vec2<f32>;
    var nQuick: f32 = 0.5f;
    var c: vec4<f32>;
    var p: vec2<f32>;
    var d: vec4<f32>;
    var e: vec4<f32>;
    var f: vec4<f32>;

    uv_3 = uv_2;
    let _e12 = gl_progress;
    if (_e12 < 0.5f) {
        {
            let _e15 = uv_3;
            let _e17 = nQuick;
            let _e18 = gl_progress;
            let _e20 = x_zoom(_e15, smoothstep(0f, _e17, _e18));
            let _e21 = gl_from(_e20);
            let _e22 = uv_3;
            let _e23 = gl_to(_e22);
            let _e25 = gl_progress;
            c = mix(_e21, _e23, vec4(step(0.5f, _e25)));
            let _e30 = c;
            return _e30;
        }
    } else {
        {
            let _e31 = uv_3;
            p = (_e31.xy / vec2(1f));
            let _e38 = p;
            let _e39 = gl_from(_e38);
            d = _e39;
            let _e41 = p;
            let _e42 = gl_to(_e41);
            e = _e42;
            let _e44 = d;
            let _e45 = e;
            let _e47 = p;
            let _e50 = gl_progress;
            f = mix(_e44, _e45, vec4(step((0f + _e47.x), ((_e50 - 0.5f) * 2f))));
            let _e59 = f;
            return _e59;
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

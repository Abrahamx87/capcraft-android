// Squeeze: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_colorSeparation: f32 = 0.04f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var y: f32;
    var fp: vec2<f32>;
    var off: vec2<f32>;
    var c: vec4<f32>;
    var cn: vec4<f32>;
    var cp: vec4<f32>;

    uv_1 = uv;
    let _e8 = uv_1;
    let _e13 = gl_progress;
    y = (0.5f + ((_e8.y - 0.5f) / (1f - _e13)));
    let _e18 = y;
    let _e21 = y;
    if ((_e18 < 0f) || (_e21 > 1f)) {
        {
            let _e25 = uv_1;
            let _e26 = gl_to(_e25);
            return _e26;
        }
    } else {
        {
            let _e27 = uv_1;
            let _e29 = y;
            fp = vec2<f32>(_e27.x, _e29);
            let _e32 = gl_progress;
            off = (_e32 * vec2<f32>(0f, 0.04f));
            let _e38 = fp;
            let _e39 = gl_from(_e38);
            c = _e39;
            let _e41 = fp;
            let _e42 = off;
            let _e44 = gl_from((_e41 - _e42));
            cn = _e44;
            let _e46 = fp;
            let _e47 = off;
            let _e49 = gl_from((_e46 + _e47));
            cp = _e49;
            let _e51 = cn;
            let _e53 = c;
            let _e55 = cp;
            let _e57 = c;
            return vec4<f32>(_e51.x, _e53.y, _e55.z, _e57.w);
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

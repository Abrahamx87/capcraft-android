// Glitch Bands: from the GL Transitions collection (https://gl-transitions.com),
// author Yoni Maltsman @friendlyspinach, licence MIT. Ported from GLSL to WGSL.
const x_ampx: f32 = 1f;
const x_ampy: f32 = 1f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var from_: vec4<f32>;
    var to: vec4<f32>;
    var r: f32;
    var g: f32;
    var b: f32;
    var sphere: f32;
    var spiralX: f32;
    var spiralY: f32;
    var st: vec2<f32>;
    var diff: vec2<f32>;

    uv_1 = uv;
    let _e8 = uv_1;
    let _e9 = gl_from(_e8);
    from_ = _e9;
    let _e11 = uv_1;
    let _e12 = gl_to(_e11);
    to = _e12;
    let _e14 = from_;
    r = _e14.x;
    let _e17 = from_;
    g = _e17.y;
    let _e20 = from_;
    b = _e20.z;
    let _e23 = r;
    let _e24 = r;
    let _e26 = g;
    let _e27 = g;
    let _e30 = b;
    let _e31 = b;
    sphere = ((((_e23 * _e24) + (_e26 * _e27)) + (_e30 * _e31)) - 1f);
    let _e37 = sphere;
    let _e38 = uv_1;
    let _e40 = gl_progress;
    spiralX = cos((_e37 - (_e38.x / (_e40 + 0.01f))));
    let _e47 = sphere;
    let _e48 = uv_1;
    let _e50 = gl_progress;
    spiralY = sin((_e47 - (_e48.y / (_e50 + 0.01f))));
    let _e57 = uv_1;
    st = _e57;
    let _e60 = st;
    let _e63 = spiralX;
    st.x = fract(((x_ampx * _e60.x) * _e63));
    let _e67 = st;
    let _e70 = spiralY;
    st.y = fract(((x_ampy * _e67.y) * _e70));
    let _e73 = uv_1;
    let _e74 = st;
    diff = (_e73 - _e74);
    let _e77 = uv_1;
    let _e78 = gl_progress;
    let _e79 = diff;
    let _e82 = gl_from((_e77 + (_e78 * _e79)));
    from_ = _e82;
    let _e83 = from_;
    let _e84 = to;
    let _e85 = gl_progress;
    return mix(_e83, _e84, vec4(_e85));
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

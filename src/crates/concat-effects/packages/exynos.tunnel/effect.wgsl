// Tunnel: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_speed: f32 = 6f;
const x_twist: f32 = 0.5f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_rotate(v: vec2<f32>, a: f32) -> vec2<f32> {
    var v_1: vec2<f32>;
    var a_1: f32;
    var c: f32;
    var s: f32;

    v_1 = v;
    a_1 = a;
    let _e10 = a_1;
    c = cos(_e10);
    let _e13 = a_1;
    s = sin(_e13);
    let _e16 = c;
    let _e17 = v_1;
    let _e20 = s;
    let _e21 = v_1;
    let _e25 = s;
    let _e26 = v_1;
    let _e29 = c;
    let _e30 = v_1;
    return vec2<f32>(((_e16 * _e17.x) - (_e20 * _e21.y)), ((_e25 * _e26.x) + (_e29 * _e30.y)));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var aspect: vec2<f32>;
    var c_1: vec2<f32>;
    var r: f32;
    var R: f32;
    var far: f32 = 7f;
    var e: f32;
    var d: f32;
    var t: f32;
    var local: f32;
    var k: f32;
    var a_2: f32;
    var walls: vec4<f32>;
    var open: f32;
    var q: vec2<f32>;
    var inside: vec2<f32>;

    uv_1 = uv;
    let _e8 = gl_ratio;
    aspect = vec2<f32>(_e8, 1f);
    let _e12 = uv_1;
    let _e16 = aspect;
    c_1 = ((_e12 - vec2(0.5f)) * _e16);
    let _e19 = c_1;
    r = length(_e19);
    let _e23 = aspect;
    R = length((0.5f * _e23));
    let _e31 = gl_progress;
    let _e32 = gl_progress;
    let _e33 = gl_progress;
    let _e37 = gl_progress;
    e = mix(_e31, ((_e32 * _e33) * (3f - (2f * _e37))), 0.7f);
    let _e44 = far;
    let _e46 = e;
    d = pow(_e44, (1f - _e46));
    let _e50 = far;
    let _e51 = d;
    t = (_e50 - _e51);
    let _e54 = r;
    let _e55 = d;
    let _e57 = R;
    if ((_e54 * _e55) < _e57) {
        let _e59 = d;
        let _e60 = far;
        local = (_e59 / _e60);
    } else {
        let _e62 = R;
        let _e63 = R;
        let _e64 = t;
        let _e65 = r;
        local = (_e62 / (_e63 + (_e64 * _e65)));
    }
    let _e70 = local;
    k = _e70;
    let _e72 = t;
    let _e73 = r;
    let _e75 = R;
    let _e77 = t;
    let _e78 = d;
    a_2 = (x_twist * min(((_e72 * _e73) / _e75), (_e77 / _e78)));
    let _e84 = c_1;
    let _e85 = k;
    let _e87 = a_2;
    let _e88 = x_rotate((_e84 * _e85), _e87);
    let _e89 = aspect;
    let _e93 = gl_from((vec2(0.5f) + (_e88 / _e89)));
    walls = _e93;
    let _e95 = walls;
    let _e97 = walls;
    let _e101 = k;
    let _e105 = (_e97.xyz * (0.4f + (0.6f * sqrt(_e101))));
    walls.x = _e105.x;
    walls.y = _e105.y;
    walls.z = _e105.z;
    let _e114 = gl_progress;
    open = smoothstep(0f, 0.6f, _e114);
    let _e118 = uv_1;
    let _e122 = d;
    let _e124 = open;
    q = (vec2(0.5f) + (((_e118 - vec2(0.5f)) * _e122) / vec2(max(_e124, 0.0001f))));
    let _e133 = q;
    let _e136 = q;
    inside = (step(vec2(0f), _e133) * step(_e136, vec2(1f)));
    let _e142 = walls;
    let _e143 = q;
    let _e144 = gl_to(_e143);
    let _e145 = inside;
    let _e147 = inside;
    let _e150 = r;
    let _e151 = d;
    let _e153 = R;
    return mix(_e142, _e144, vec4(((_e145.x * _e147.y) * step((_e150 * _e151), _e153))));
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

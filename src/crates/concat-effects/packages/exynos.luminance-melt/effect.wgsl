// Luminance Melt: from the GL Transitions collection (https://gl-transitions.com),
// author 0gust1, licence MIT. Ported from GLSL to WGSL.
const x_direction: bool = true;
const x_l_threshold: f32 = 0.8f;
const x_above: bool = false;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_rand(co: vec2<f32>) -> f32 {
    var co_1: vec2<f32>;

    co_1 = co;
    let _e9 = co_1;
    return fract((sin(dot(_e9.xy, vec2<f32>(12.9898f, 78.233f))) * 43758.547f));
}

fn x_mod289_(x: vec3<f32>) -> vec3<f32> {
    var x_1: vec3<f32>;

    x_1 = x;
    let _e9 = x_1;
    let _e10 = x_1;
    return (_e9 - (floor((_e10 * 0.0034602077f)) * 289f));
}

fn x_mod289_1(x_2: vec2<f32>) -> vec2<f32> {
    var x_3: vec2<f32>;

    x_3 = x_2;
    let _e9 = x_3;
    let _e10 = x_3;
    return (_e9 - (floor((_e10 * 0.0034602077f)) * 289f));
}

fn x_permute(x_4: vec3<f32>) -> vec3<f32> {
    var x_5: vec3<f32>;

    x_5 = x_4;
    let _e9 = x_5;
    let _e15 = x_5;
    let _e17 = x_mod289_((((_e9 * 34f) + vec3(1f)) * _e15));
    return _e17;
}

fn x_snoise(v: vec2<f32>) -> f32 {
    var v_1: vec2<f32>;
    var x_C: vec4<f32> = vec4<f32>(0.21132487f, 0.36602542f, -0.57735026f, 0.024390243f);
    var i: vec2<f32>;
    var x0_: vec2<f32>;
    var i1_: vec2<f32>;
    var local: vec2<f32>;
    var x12_: vec4<f32>;
    var p: vec3<f32>;
    var m: vec3<f32>;
    var x_6: vec3<f32>;
    var h: vec3<f32>;
    var ox: vec3<f32>;
    var a0_: vec3<f32>;
    var g: vec3<f32>;

    v_1 = v;
    let _e16 = v_1;
    let _e17 = v_1;
    let _e18 = x_C;
    i = floor((_e16 + vec2(dot(_e17, _e18.yy))));
    let _e25 = v_1;
    let _e26 = i;
    let _e28 = i;
    let _e29 = x_C;
    x0_ = ((_e25 - _e26) + vec2(dot(_e28, _e29.xx)));
    let _e36 = x0_;
    let _e38 = x0_;
    if (_e36.x > _e38.y) {
        local = vec2<f32>(1f, 0f);
    } else {
        local = vec2<f32>(0f, 1f);
    }
    let _e48 = local;
    i1_ = _e48;
    let _e49 = x0_;
    let _e51 = x_C;
    x12_ = (_e49.xyxy + _e51.xxzz);
    let _e55 = x12_;
    let _e57 = x12_;
    let _e59 = i1_;
    let _e60 = (_e57.xy - _e59);
    x12_.x = _e60.x;
    x12_.y = _e60.y;
    let _e65 = i;
    let _e66 = x_mod289_1(_e65);
    i = _e66;
    let _e67 = i;
    let _e70 = i1_;
    let _e76 = x_permute((vec3(_e67.y) + vec3<f32>(0f, _e70.y, 1f)));
    let _e77 = i;
    let _e82 = i1_;
    let _e87 = x_permute(((_e76 + vec3(_e77.x)) + vec3<f32>(0f, _e82.x, 1f)));
    p = _e87;
    let _e90 = x0_;
    let _e91 = x0_;
    let _e93 = x12_;
    let _e95 = x12_;
    let _e98 = x12_;
    let _e100 = x12_;
    m = max((vec3(0.5f) - vec3<f32>(dot(_e90, _e91), dot(_e93.xy, _e95.xy), dot(_e98.zw, _e100.zw))), vec3(0f));
    let _e110 = m;
    let _e111 = m;
    m = (_e110 * _e111);
    let _e113 = m;
    let _e114 = m;
    m = (_e113 * _e114);
    let _e117 = p;
    let _e118 = x_C;
    x_6 = ((2f * fract((_e117 * _e118.www))) - vec3(1f));
    let _e127 = x_6;
    h = (abs(_e127) - vec3(0.5f));
    let _e133 = x_6;
    ox = floor((_e133 + vec3(0.5f)));
    let _e139 = x_6;
    let _e140 = ox;
    a0_ = (_e139 - _e140);
    let _e143 = m;
    let _e146 = a0_;
    let _e147 = a0_;
    let _e149 = h;
    let _e150 = h;
    m = (_e143 * (vec3(1.7928429f) - (0.85373473f * ((_e146 * _e147) + (_e149 * _e150)))));
    let _e159 = a0_;
    let _e161 = x0_;
    let _e164 = h;
    let _e166 = x0_;
    g.x = ((_e159.x * _e161.x) + (_e164.x * _e166.y));
    let _e170 = g;
    let _e172 = a0_;
    let _e174 = x12_;
    let _e177 = h;
    let _e179 = x12_;
    let _e182 = ((_e172.yz * _e174.xz) + (_e177.yz * _e179.yw));
    g.y = _e182.x;
    g.z = _e182.y;
    let _e188 = m;
    let _e189 = g;
    return (130f * dot(_e188, _e189));
}

fn x_luminance(color: vec4<f32>) -> f32 {
    var color_1: vec4<f32>;

    color_1 = color;
    let _e9 = color_1;
    let _e13 = color_1;
    let _e18 = color_1;
    return (((_e9.x * 0.299f) + (_e13.y * 0.587f)) + (_e18.z * 0.114f));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var center: vec2<f32> = vec2<f32>(1f, 1f);
    var p_1: vec2<f32>;
    var x_7: f32;
    var dist: f32;
    var r: f32;
    var m_1: f32;
    var local_1: f32;
    var local_2: f32;

    uv_1 = uv;
    let _e14 = uv_1;
    p_1 = (_e14.xy / vec2(1f));
    {
        let _e21 = gl_progress;
        x_7 = _e21;
        let _e23 = center;
        let _e24 = p_1;
        let _e26 = gl_progress;
        let _e27 = p_1;
        let _e31 = x_snoise(vec2<f32>(_e27.x, 0f));
        dist = (distance(_e23, _e24) - (_e26 * exp(_e31)));
        let _e36 = x_7;
        let _e37 = p_1;
        let _e41 = x_rand(vec2<f32>(_e37.x, 0.1f));
        r = (_e36 - _e41);
        if x_above {
            {
                let _e45 = dist;
                let _e46 = r;
                let _e48 = p_1;
                let _e49 = gl_from(_e48);
                let _e50 = x_luminance(_e49);
                if ((_e45 <= _e46) && (_e50 > x_l_threshold)) {
                    local_1 = 1f;
                } else {
                    let _e54 = gl_progress;
                    let _e55 = gl_progress;
                    let _e57 = gl_progress;
                    local_1 = ((_e54 * _e55) * _e57);
                }
                let _e60 = local_1;
                m_1 = _e60;
            }
        } else {
            {
                let _e61 = dist;
                let _e62 = r;
                let _e64 = p_1;
                let _e65 = gl_from(_e64);
                let _e66 = x_luminance(_e65);
                if ((_e61 <= _e62) && (_e66 < x_l_threshold)) {
                    local_2 = 1f;
                } else {
                    let _e70 = gl_progress;
                    let _e71 = gl_progress;
                    let _e73 = gl_progress;
                    local_2 = ((_e70 * _e71) * _e73);
                }
                let _e76 = local_2;
                m_1 = _e76;
            }
        }
        let _e77 = p_1;
        let _e78 = gl_from(_e77);
        let _e79 = p_1;
        let _e80 = gl_to(_e79);
        let _e81 = m_1;
        return mix(_e78, _e80, vec4(_e81));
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

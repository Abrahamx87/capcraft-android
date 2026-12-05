// Glitch Displace: from the GL Transitions collection (https://gl-transitions.com),
// author Matt DesLauriers, licence MIT. Ported from GLSL to WGSL.
var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_random(co: vec2<f32>) -> f32 {
    var co_1: vec2<f32>;
    var a: f32 = 12.9898f;
    var b: f32 = 78.233f;
    var c: f32 = 43758.547f;
    var dt: f32;
    var sn: f32;

    co_1 = co;
    let _e12 = co_1;
    let _e14 = a;
    let _e15 = b;
    dt = dot(_e12.xy, vec2<f32>(_e14, _e15));
    let _e19 = dt;
    sn = (_e19 - (floor((_e19 / 3.14f)) * 3.14f));
    let _e26 = sn;
    let _e28 = c;
    return fract((sin(_e26) * _e28));
}

fn x_voronoi(x: vec2<f32>) -> f32 {
    var x_1: vec2<f32>;
    var p: vec2<f32>;
    var f: vec2<f32>;
    var res: f32 = 8f;
    var j: f32 = -1f;
    var i: f32;
    var b_1: vec2<f32>;
    var r: vec2<f32>;
    var d: f32;

    x_1 = x;
    let _e6 = x_1;
    p = floor(_e6);
    let _e9 = x_1;
    f = fract(_e9);
    loop {
        let _e17 = j;
        if !((_e17 <= 1f)) {
            break;
        }
        i = -1f;
        loop {
            let _e27 = i;
            if !((_e27 <= 1f)) {
                break;
            }
            {
                let _e34 = i;
                let _e35 = j;
                b_1 = vec2<f32>(_e34, _e35);
                let _e38 = b_1;
                let _e39 = f;
                let _e41 = p;
                let _e42 = b_1;
                let _e44 = x_random((_e41 + _e42));
                r = ((_e38 - _e39) + vec2(_e44));
                let _e48 = r;
                let _e49 = r;
                d = dot(_e48, _e49);
                let _e52 = res;
                let _e53 = d;
                res = min(_e52, _e53);
            }
            continuing {
                let _e31 = i;
                i = (_e31 + 1f);
            }
        }
        continuing {
            let _e21 = j;
            j = (_e21 + 1f);
        }
    }
    let _e55 = res;
    return sqrt(_e55);
}

fn x_displace(tex: vec4<f32>, texCoord: vec2<f32>, dotDepth: f32, textureDepth: f32, strength: f32) -> vec2<f32> {
    var tex_1: vec4<f32>;
    var texCoord_1: vec2<f32>;
    var dotDepth_1: f32;
    var textureDepth_1: f32;
    var strength_1: f32;
    var b_2: f32;
    var g: f32;
    var r_1: f32;
    var dt_1: vec4<f32>;
    var dis: vec4<f32>;
    var res_uv: vec2<f32>;

    tex_1 = tex;
    texCoord_1 = texCoord;
    dotDepth_1 = dotDepth;
    textureDepth_1 = textureDepth;
    strength_1 = strength;
    let _e15 = texCoord_1;
    let _e20 = x_voronoi(((0.003f * _e15) + vec2(2f)));
    b_2 = _e20;
    let _e23 = texCoord_1;
    let _e25 = x_voronoi((0.2f * _e23));
    g = _e25;
    let _e27 = texCoord_1;
    let _e31 = x_voronoi((_e27 - vec2(1f)));
    r_1 = _e31;
    let _e33 = tex_1;
    dt_1 = (_e33 * 1f);
    let _e37 = dt_1;
    let _e38 = dotDepth_1;
    let _e43 = tex_1;
    let _e44 = textureDepth_1;
    dis = (((_e37 * _e38) + vec4(1f)) - (_e43 * _e44));
    let _e49 = dis;
    let _e53 = textureDepth_1;
    let _e54 = dotDepth_1;
    dis.x = ((_e49.x - 1f) + (_e53 * _e54));
    let _e58 = dis;
    let _e62 = textureDepth_1;
    let _e63 = dotDepth_1;
    dis.y = ((_e58.y - 1f) + (_e62 * _e63));
    let _e67 = dis;
    let _e69 = strength_1;
    dis.x = (_e67.x * _e69);
    let _e72 = dis;
    let _e74 = strength_1;
    dis.y = (_e72.y * _e74);
    let _e76 = texCoord_1;
    res_uv = _e76;
    let _e79 = res_uv;
    let _e81 = dis;
    res_uv.x = ((_e79.x + _e81.x) - 0f);
    let _e87 = res_uv;
    let _e89 = dis;
    res_uv.y = (_e87.y + _e89.y);
    let _e92 = res_uv;
    return _e92;
}

fn x_ease1_(t: f32) -> f32 {
    var t_1: f32;
    var local: f32;
    var local_1: f32;

    t_1 = t;
    let _e6 = t_1;
    let _e9 = t_1;
    if ((_e6 == 0f) || (_e9 == 1f)) {
        let _e13 = t_1;
        local_1 = _e13;
    } else {
        let _e14 = t_1;
        if (_e14 < 0.5f) {
            let _e20 = t_1;
            local = (0.5f * pow(2f, ((20f * _e20) - 10f)));
        } else {
            let _e30 = t_1;
            local = ((-0.5f * pow(2f, (10f - (_e30 * 20f)))) + 1f);
        }
        let _e39 = local;
        local_1 = _e39;
    }
    let _e41 = local_1;
    return _e41;
}

fn x_ease2_(t_2: f32) -> f32 {
    var t_3: f32;
    var local_2: f32;

    t_3 = t_2;
    let _e6 = t_3;
    if (_e6 == 1f) {
        let _e9 = t_3;
        local_2 = _e9;
    } else {
        let _e14 = t_3;
        local_2 = (1f - pow(2f, (-10f * _e14)));
    }
    let _e19 = local_2;
    return _e19;
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var p_1: vec2<f32>;
    var color1_: vec4<f32>;
    var color2_: vec4<f32>;
    var disp: vec2<f32>;
    var disp2_: vec2<f32>;
    var dColor1_: vec4<f32>;
    var dColor2_: vec4<f32>;
    var val: f32;
    var gray: vec3<f32>;

    uv_1 = uv;
    let _e6 = uv_1;
    p_1 = (_e6.xy / vec2(1f));
    let _e13 = p_1;
    let _e14 = gl_from(_e13);
    color1_ = _e14;
    let _e16 = p_1;
    let _e17 = gl_to(_e16);
    color2_ = _e17;
    let _e19 = color1_;
    let _e20 = p_1;
    let _e24 = gl_progress;
    let _e25 = x_ease1_(_e24);
    let _e27 = x_displace(_e19, _e20, 0.33f, 0.7f, (1f - _e25));
    disp = _e27;
    let _e29 = color2_;
    let _e30 = p_1;
    let _e33 = gl_progress;
    let _e34 = x_ease2_(_e33);
    let _e35 = x_displace(_e29, _e30, 0.33f, 0.5f, _e34);
    disp2_ = _e35;
    let _e37 = disp;
    let _e38 = gl_to(_e37);
    dColor1_ = _e38;
    let _e40 = disp2_;
    let _e41 = gl_from(_e40);
    dColor2_ = _e41;
    let _e43 = gl_progress;
    let _e44 = x_ease1_(_e43);
    val = _e44;
    let _e46 = dColor2_;
    let _e47 = dColor1_;
    gray = vec3(dot(min(_e46, _e47).xyz, vec3<f32>(0.299f, 0.587f, 0.114f)));
    let _e57 = gray;
    let _e59 = (_e57 * 2f);
    let _e60 = dColor2_;
    dColor2_ = vec4<f32>(_e59.x, _e59.y, _e59.z, _e60.w);
    let _e66 = color1_;
    let _e67 = dColor2_;
    let _e70 = gl_progress;
    color1_ = mix(_e66, _e67, vec4(smoothstep(0f, 0.5f, _e70)));
    let _e74 = color2_;
    let _e75 = dColor1_;
    let _e78 = gl_progress;
    color2_ = mix(_e74, _e75, vec4(smoothstep(1f, 0.5f, _e78)));
    let _e82 = color1_;
    let _e83 = color2_;
    let _e84 = val;
    return mix(_e82, _e83, vec4(_e84));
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

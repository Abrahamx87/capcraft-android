// Whirlwind: from the GL Transitions collection (https://gl-transitions.com),
// author gre, licence MIT. Ported from GLSL to WGSL.
const x_turns: f32 = 1.6f;
const x_size: f32 = 0.32f;
const x_PI: f32 = 3.1415927f;
const x_TAPS: i32 = 16i;
const x_LEAN: f32 = 0.35f;
const x_PX: f32 = 0.004f;

var<private> gl_progress: f32;
var<private> gl_ratio: f32;



fn x_mirrored(v: vec2<f32>) -> vec2<f32> {
    var v_1: vec2<f32>;
    var m: vec2<f32>;

    v_1 = v;
    let _e12 = v_1;
    let _e14 = vec2(2f);
    m = (_e12 - (floor((_e12 / _e14)) * _e14));
    let _e20 = m;
    let _e22 = m;
    let _e26 = m;
    return mix(_e20, (vec2(2f) - _e22), step(vec2(1f), _e26));
}

fn gl_transition(uv: vec2<f32>) -> vec4<f32> {
    var uv_1: vec2<f32>;
    var t: f32;
    var R: f32;
    var Q: vec2<f32>;
    var S: f32;
    var reach: f32 = 0.185f;
    var x: f32;
    var c: vec2<f32>;
    var ramp: f32;
    var g: f32;
    var d: vec2<f32>;
    var s2_: f32;
    var k: f32;
    var k3_: f32;
    var kp: f32;
    var A: f32 = 10.053097f;
    var th: f32;
    var inflow: f32;
    var spread: f32;
    var col: vec4<f32> = vec4(0f);
    var wsum: f32 = 0f;
    var i: i32 = 0i;
    var u_4: f32;
    var a: f32;
    var w: f32;
    var ca: f32;
    var sa: f32;
    var s: vec2<f32>;
    var f: f32;
    var su: vec2<f32>;
    var v_2: vec4<f32>;

    uv_1 = uv;
    let _e12 = gl_progress;
    t = _e12;
    let _e14 = gl_ratio;
    R = _e14;
    let _e16 = uv_1;
    let _e18 = R;
    let _e20 = uv_1;
    Q = vec2<f32>((_e16.x * _e18), _e20.y);
    let _e24 = R;
    S = (x_size * min(_e24, 1f));
    let _e35 = t;
    let _e40 = t;
    x = (_e35 + ((0.3f * sin((6.2831855f * _e40))) / 6.2831855f));
    let _e50 = reach;
    let _e52 = R;
    let _e53 = reach;
    let _e55 = x;
    let _e59 = t;
    c = vec2<f32>(mix(-(_e50), (_e52 + _e53), _e55), (0.5f + (0.08f * sin((_e59 * 6f)))));
    let _e68 = S;
    let _e71 = R;
    ramp = min((2f * _e68), (0.7f * _e71));
    let _e76 = ramp;
    let _e77 = c;
    let _e81 = ramp;
    let _e82 = R;
    let _e83 = c;
    g = (smoothstep(0f, _e76, _e77.x) * smoothstep(0f, _e81, (_e82 - _e83.x)));
    let _e89 = Q;
    let _e90 = c;
    d = (_e89 - _e90);
    let _e93 = S;
    let _e94 = S;
    s2_ = (_e93 * _e94);
    let _e97 = s2_;
    let _e98 = d;
    let _e99 = d;
    let _e101 = s2_;
    k = (_e97 / (dot(_e98, _e99) + _e101));
    let _e105 = k;
    let _e106 = k;
    let _e108 = k;
    k3_ = ((_e105 * _e106) * _e108);
    let _e111 = k3_;
    let _e112 = g;
    kp = (_e111 * _e112);
    let _e121 = A;
    let _e122 = kp;
    th = (_e121 * _e122);
    let _e127 = kp;
    inflow = (1f + (0.5f * _e127));
    let _e132 = th;
    let _e134 = k;
    let _e139 = A;
    let _e141 = g;
    let _e143 = d;
    let _e146 = k3_;
    let _e148 = k;
    let _e150 = s2_;
    spread = min((((0.15f * _e132) * _e134) + ((((((0.024f * _e139) * _e141) * length(_e143)) * _e146) * _e148) / _e150)), 1f);
    loop {
        let _e163 = i;
        if !((_e163 < x_TAPS)) {
            break;
        }
        {
            let _e169 = i;
            u_4 = ((f32(_e169) / 15f) - 0.5f);
            let _e179 = th;
            let _e180 = spread;
            let _e181 = u_4;
            a = (_e179 + (_e180 * _e181));
            let _e186 = u_4;
            w = (1f - abs(_e186));
            let _e190 = a;
            ca = cos(_e190);
            let _e193 = a;
            sa = sin(_e193);
            let _e196 = c;
            let _e197 = ca;
            let _e198 = sa;
            let _e200 = sa;
            let _e201 = ca;
            let _e205 = d;
            let _e207 = inflow;
            s = (_e196 + ((mat2x2<f32>(vec2<f32>(_e197, -(_e198)), vec2<f32>(_e200, _e201)) * _e205) * _e207));
            let _e211 = s;
            let _e213 = c;
            let _e216 = s;
            f = ((_e211.x - _e213.x) + (x_LEAN * (_e216.y - 0.5f)));
            let _e223 = s;
            let _e225 = R;
            let _e227 = s;
            let _e230 = x_mirrored(vec2<f32>((_e223.x / _e225), _e227.y));
            su = _e230;
            let _e232 = su;
            let _e233 = gl_to(_e232);
            let _e234 = su;
            let _e235 = gl_from(_e234);
            let _e239 = f;
            v_2 = mix(_e233, _e235, vec4(smoothstep(-0.004f, 0.004f, _e239)));
            let _e244 = col;
            let _e245 = w;
            let _e246 = v_2;
            let _e248 = v_2;
            let _e250 = (_e246.xyz * _e248.w);
            let _e251 = v_2;
            col = (_e244 + (_e245 * vec4<f32>(_e250.x, _e250.y, _e250.z, _e251.w)));
            let _e259 = wsum;
            let _e260 = w;
            wsum = (_e259 + _e260);
        }
        continuing {
            let _e166 = i;
            i = (_e166 + 1i);
        }
    }
    let _e262 = col;
    let _e263 = wsum;
    col = (_e262 / vec4(_e263));
    let _e266 = col;
    let _e268 = col;
    let _e276 = kp;
    let _e278 = k;
    let _e281 = ((_e266.xyz / vec3(max(_e268.w, 0.00001f))) * (1f - ((0.3f * _e276) * _e278)));
    let _e282 = col;
    return vec4<f32>(_e281.x, _e281.y, _e281.z, _e282.w);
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

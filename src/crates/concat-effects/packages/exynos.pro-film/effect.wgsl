// Film Slip: original transition written for Exynos (AGPL-3.0-or-later).
// The film slips in the gate: the frame rolls past, scratched, its edge flaring.

fn value_noise(p: vec2<f32>, seed: f32) -> f32 {
    let i = floor(p);
    let f = p - i;
    let u = f * f * (3.0 - 2.0 * f);
    let a = mix(hash(i, seed), hash(i + vec2<f32>(1.0, 0.0), seed), u.x);
    let b = mix(hash(i + vec2<f32>(0.0, 1.0), seed), hash(i + vec2<f32>(1.0, 1.0), seed), u.x);
    return mix(a, b, u.y);
}

fn clouds(p: vec2<f32>, seed: f32) -> f32 {
    return value_noise(p, seed) * 0.5 + value_noise(p * 2.1 + 7.3, seed + 1.0) * 0.27
        + value_noise(p * 4.3 + 1.7, seed + 2.0) * 0.15 + value_noise(p * 9.1 + 3.1, seed + 3.0) * 0.08;
}

/// The cut's picture at `uv`, mirrored past its edges: the outgoing one
/// until `m` says the incoming.
fn shot(uv: vec2<f32>, m: f32) -> vec3<f32> {
    let w = uv - 2.0 * floor(uv / 2.0);
    let q = vec2<f32>(1.0) - abs(vec2<f32>(1.0) - w);
    if (m <= 0.0) { return to_display(from_at(q).rgb); }
    if (m >= 1.0) { return to_display(to_at(q).rgb); }
    return to_display(mix(from_at(q).rgb, to_at(q).rgb, m));
}

/// Red ahead of blue along a blur, the sum still white.
fn fringe(j: f32) -> vec3<f32> { return vec3<f32>(1.6 - 1.2 * j, 1.0, 0.4 + 1.2 * j); }

/// How hard the cut is hitting: nothing at its ends, all of it at the join.
fn hit(p: f32) -> f32 { return 1.0 - abs(2.0 * p - 1.0); }

fn out(c: vec3<f32>) -> vec4<f32> { return vec4<f32>(from_display(max(c, vec3<f32>(0.0))), 1.0); }

const EMBER: vec3<f32> = vec3<f32>(1.0, 0.56, 0.20);
const PAPER: vec3<f32> = vec3<f32>(1.0, 0.91, 0.72);

fn transition(uv: vec2<f32>, p: f32) -> vec4<f32> {
    let e = hit(p);
    // two frames of film roll by and the next shot catches
    let roll = smoothstep(0.0, 0.94, p) * mix(p, 1.0, 0.7) / 0.982;
    
    let y = uv.y + min(roll, 1.0) * 3.0;
    let frame_no = floor(y);
    let v = fract(y);
    let m = step(1.0, frame_no);
    let smear = 0.10 * e;
    let shake = hash(floor(uv * frame.size), 3.0);
    var c = vec3<f32>(0.0);
    let sway = (value_noise(vec2<f32>(p * 22.0, 1.0), 5.0) - 0.5) * 0.03 * e;
    for (var i = 0; i < 10; i++) {
        let j = (f32(i) + shake) / 10.0;
        c += shot(vec2<f32>(uv.x + sway, v + smear * (j - 0.5)), m) * fringe(j);
    }
    c = c / (vec3<f32>(10.0) + vec3<f32>(-1.2, 0.0, 1.2) * (shake - 0.5));
    let bar = smoothstep(0.035, 0.0, min(v, 1.0 - v)) * smoothstep(0.0, 0.06, e);
    c = mix(c, vec3<f32>(0.02), bar);
    let flare = smoothstep(0.45, 0.0, uv.x + 0.12 * value_noise(vec2<f32>(uv.y * 4.0, p * 9.0), 9.0)) * e;
    c += EMBER * flare * 0.9 + PAPER * pow(flare, 3.0) * 0.6;
    let lines = smoothstep(0.93, 1.0, value_noise(vec2<f32>(uv.x * 260.0, floor(p * 12.0)), 13.0));
    c += vec3<f32>(0.75, 0.7, 0.55) * lines * e;
    return out(c);
}

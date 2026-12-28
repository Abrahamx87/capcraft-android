// Ink Bloom: original transition written for Exynos (AGPL-3.0-or-later).
// Ink opens in water and the next shot is inside it.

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
    let ratio = frame.size.x / frame.size.y;
    let w = vec2<f32>(uv.x * ratio, uv.y);
    let curl = vec2<f32>(clouds(w * 2.6 + p, 5.0), clouds(w * 2.6 - p, 9.0)) - 0.5;
    let n = clamp((clouds(w * 2.2 + curl * 2.4, 21.0) - 0.22) * 1.75, 0.0, 1.0);
    let line = p * 1.7 - 0.35;
    let black = smoothstep(n - 0.05, n + 0.30, line + 0.24);
    let through = smoothstep(n - 0.04, n + 0.22, line - 0.10);
    let old = shot(uv + curl * 0.10 * p, 0.0);
    let next = shot(uv - curl * 0.10 * (1.0 - p), 1.0);
    return out(mix(old * (1.0 - black), next, through));
}

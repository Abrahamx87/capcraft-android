// Negative Strike: original transition written for Exynos (AGPL-3.0-or-later).
// The cut struck in negative: a flash, the shot burnt sepia for an instant, and a hard shake.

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
    let m = step(0.42, p);
    let tick = floor(p * 14.0);
    let jolt = (vec2<f32>(hash(vec2<f32>(tick, 1.0), 5.0), hash(vec2<f32>(tick, 2.0), 5.0)) - 0.5) * 0.07 * e;
    let q = vec2<f32>(0.5) + (uv - vec2<f32>(0.5)) / (1.0 + 0.22 * e * e) + jolt;
    let split = 0.012 * e;
    var c = vec3<f32>(shot(q + vec2<f32>(split, 0.0), m).r, shot(q, m).g, shot(q - vec2<f32>(split, 0.0), m).b);
    // negative through the middle, on and off as a strobe is
    let lit = step(0.34, p) * step(p, 0.70) * step(0.5, fract(p * 7.0 + 0.15));
    let n = clamp(1.0 - luma(c) * 1.35, 0.0, 1.0);
    let sepia = mix(vec3<f32>(0.05, 0.03, 0.02), PAPER, smoothstep(0.05, 1.0, n));
    c = mix(c, sepia, lit);
    let flash = exp(-pow((p - 0.42) * 16.0, 2.0));
    return out(mix(c, PAPER * 1.15, flash * 0.9));
}

// Amber Leak: original transition written for Exynos (AGPL-3.0-or-later).
// Light gets into the camera, floods the shot, and the next is there when it clears.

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
    let e = smoothstep(0.0, 1.0, hit(p));
    let m = smoothstep(0.30, 0.70, p + 0.25 * (uv.x - 0.5));
    let c = shot(vec2<f32>(0.5) + (uv - vec2<f32>(0.5)) / (1.0 + 0.05 * e), m);
    let drift = p * 1.5 - 0.25;
    let band = exp(-pow((uv.x + (uv.y - 0.5) * 0.45 - drift) * 2.1, 2.0));
    let haze = clouds(vec2<f32>(uv.x * 2.4 - p * 2.0, uv.y * 1.6), 7.0);
    let light = band * (0.55 + 0.9 * haze) * e;
    let hue = mix(vec3<f32>(0.80, 0.36, 0.08), PAPER, smoothstep(0.30, 1.15, light));
    let l = clamp(hue * light * 1.05, vec3<f32>(0.0), vec3<f32>(1.3));
    return out(vec3<f32>(1.0) - (vec3<f32>(1.0) - min(c, vec3<f32>(1.0))) * (vec3<f32>(1.0) - min(l, vec3<f32>(1.0))));
}

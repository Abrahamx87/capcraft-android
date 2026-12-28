// Ember Burn: original transition written for Exynos (AGPL-3.0-or-later).
// The shot burns through like film in the gate, its edge alight, embers rising off it.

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
    let n = clamp((clouds(w * 3.2, 17.0) - 0.22) * 1.75, 0.0, 1.0) * 0.72 + 0.28 * length(uv - vec2<f32>(0.28, 0.75));
    let line = p * 1.36 - 0.16;
    let through = smoothstep(n - 0.010, n + 0.010, line);
    let warp = (1.0 - smoothstep(0.0, 0.16, n - line)) * (1.0 - through);
    let old = shot(uv + vec2<f32>(0.0, 0.016) * warp, 0.0) * (1.0 - 0.85 * warp);
    let next = shot(uv, 1.0);
    var c = mix(old, next, through);
    let rim = exp(-pow((line - n) * 34.0, 2.0));
    let halo = exp(-pow((line - n) * 8.0, 2.0));
    c += (EMBER * 0.55 * halo + EMBER * 1.3 * rim + PAPER * pow(rim, 6.0)) * step(0.004, p) * step(p, 0.996);
    // embers, carried up from the burn
    for (var k = 0; k < 2; k++) {
        let s = 34.0 + 22.0 * f32(k);
        let g = w * s + vec2<f32>(sin(w.y * 9.0 + frame.time * 5.0) * 0.6, frame.time * (9.0 + 5.0 * f32(k)));
        let cell = floor(g);
        let at = fract(g) - 0.5 - (vec2<f32>(hash(cell, 7.0), hash(cell, 8.0)) - 0.5) * 0.6;
        let on = step(0.93, hash(cell, 9.0 + f32(k)));
        c += EMBER * 2.0 * on * smoothstep(0.16, 0.02, length(at)) * hit(p);
    }
    return out(c);
}

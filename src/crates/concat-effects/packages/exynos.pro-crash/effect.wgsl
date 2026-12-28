// Crash Zoom: original transition written for Exynos (AGPL-3.0-or-later).
// Thrown into the shot and out into the next, streaked from its middle, warm light at the join.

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
    let m = smoothstep(0.46, 0.54, p);
    let near = select(1.0 + 1.6 * pow(2.0 * p, 3.0), 1.0 / (1.0 + 0.9 * pow(2.0 - 2.0 * p, 3.0)), p > 0.5);
    let c0 = uv - vec2<f32>(0.5);
    let roll = 0.10 * e * e * select(1.0, -1.0, p > 0.5);
    let ratio = frame.size.x / frame.size.y;
    let shake = hash(floor(uv * frame.size), 3.0);
    var c = vec3<f32>(0.0);
    for (var i = 0; i < 18; i++) {
        let j = (f32(i) + shake) / 18.0;
        let s = near * (1.0 + 0.55 * e * e * j);
        let w = vec2<f32>(c0.x * ratio, c0.y) / s;
        let q = vec2<f32>(w.x * cos(roll) - w.y * sin(roll), w.x * sin(roll) + w.y * cos(roll));
        c += shot(vec2<f32>(0.5) + vec2<f32>(q.x / ratio, q.y), m) * fringe(j);
    }
    let flash = pow(e, 6.0);
    return out(mix(c / (vec3<f32>(18.0) + vec3<f32>(-1.2, 0.0, 1.2) * (shake - 0.5)), PAPER * 1.1, flash * 0.6) + EMBER * 0.35 * pow(e, 3.0) * smoothstep(0.9, 0.0, length(c0)));
}

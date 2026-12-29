struct Params { punch: f32, bpm: f32, every: f32, hand: f32, split: f32, start: f32 }

// Beat Camera: written for Exynos (AGPL-3.0-or-later).
// A hand-held camera that leaps towards the shot on every beat, its edges splitting as it does.

/// Mirrored past the edges, so a camera that moves never shows them.
fn shot(uv: vec2<f32>) -> vec4<f32> {
    let w = uv - 2.0 * floor(uv / 2.0);
    return sample(vec2<f32>(1.0) - abs(vec2<f32>(1.0) - w));
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let t = frame.time;
    let count = (t - params.start) * params.bpm / 60.0 / max(params.every, 1.0);
    let since = fract(count + 0.01) * 60.0 / params.bpm * max(params.every, 1.0);
    let strike = exp(-since * 9.0) * params.punch / 100.0;
    let h = params.hand / 100.0;
    let sway = vec2<f32>(sin(t * 2.1) * 0.0052 + sin(t * 5.3) * 0.0028 + sin(t * 9.7) * 0.0010,
        cos(t * 1.7) * 0.0072 + sin(t * 4.1) * 0.0034 + cos(t * 11.3) * 0.0014) * h;
    let roll = (sin(t * 1.3) * 0.010 + sin(t * 3.1) * 0.004) * h + strike * 0.010 * sin(floor(count) * 2.4);
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let s = 1.0 + 0.024 * h + 0.10 * strike;
    let c0 = (uv - vec2<f32>(0.5)) * vec2<f32>(ratio, 1.0) / s;
    let q = vec2<f32>(c0.x * cos(roll) - c0.y * sin(roll), c0.x * sin(roll) + c0.y * cos(roll));
    let at = vec2<f32>(0.5) + vec2<f32>(q.x / ratio, q.y) + sway;
    let c = shot(at);
    let d = (at - vec2<f32>(0.5)) * 0.030 * strike * params.split / 100.0;
    if (strike * params.split < 0.5) { return c; }
    return vec4<f32>(shot(at - d).r, c.g, shot(at + d).b, c.a);
}

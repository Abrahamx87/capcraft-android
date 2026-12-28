struct Params { amount: f32, bokeh: f32, leak: f32, speed: f32 }

// Dust & Bokeh: written for Exynos (AGPL-3.0-or-later).
// Dust hanging in the light, soft discs out of focus among it, and a warm leak that breathes at the edge.

const WARM: vec3<f32> = vec3<f32>(1.0, 0.92, 0.72);

/// One sheet of specks, a cell to each: `size` across the cell, and `soft`
/// the part of it that is its edge.
fn sheet(w: vec2<f32>, scale: f32, drift: vec2<f32>, size: f32, soft: f32, few: f32, seed: f32) -> f32 {
    let g = w * scale + drift;
    let cell = floor(g);
    let own = hash(cell, seed);
    if (own < few) { return 0.0; }
    let sway = 0.16 * sin(frame.time * 1.3 + own * 40.0);
    let at = fract(g) - vec2<f32>(0.5 + sway, 0.5) - (vec2<f32>(hash(cell, seed + 1.0), hash(cell, seed + 2.0)) - 0.5) * 0.4;
    let r = size * (0.45 + 0.55 * hash(cell, seed + 3.0));
    let twinkle = 0.55 + 0.45 * sin(frame.time * (1.5 + 3.0 * own) + own * 60.0);
    return smoothstep(r, r * (1.0 - soft), length(at)) * twinkle * (0.35 + 0.65 * hash(cell, seed + 4.0));
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let w = vec2<f32>(uv.x * ratio, uv.y);
    let t = frame.time * params.speed / 100.0;
    var add = 0.0;
    add += sheet(w, 26.0, vec2<f32>(0.30, 0.55) * t, 0.10, 0.7, 0.72, 3.0) * 0.85;
    add += sheet(w, 15.0, vec2<f32>(-0.22, 0.40) * t, 0.10, 0.6, 0.66, 13.0) * 0.75;
    add += sheet(w, 48.0, vec2<f32>(0.45, 0.70) * t, 0.13, 0.8, 0.80, 23.0) * 0.45;
    let discs = sheet(w, 5.0, vec2<f32>(0.10, 0.16) * t, 0.15, 0.18, 0.62, 33.0) * 0.17
        + sheet(w, 3.1, vec2<f32>(-0.07, 0.11) * t, 0.17, 0.12, 0.62, 43.0) * 0.13;
    let breath = 0.6 + 0.4 * sin(t * 0.9) * sin(t * 0.37 + 1.0);
    let leak = exp(-pow((uv.x + (uv.y - 0.4) * 0.4 + 0.02) * 2.6, 2.0)) * breath;
    let light = WARM * (add * params.amount / 100.0 + discs * params.bokeh / 55.0)
        + vec3<f32>(0.95, 0.45, 0.16) * leak * params.leak / 100.0 * 0.75;
    return vec4<f32>(screen(c.rgb, min(light, vec3<f32>(1.0))), c.a);
}

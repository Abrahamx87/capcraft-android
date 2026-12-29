struct Params { amount: f32, heat: f32, sweep: f32, speed: f32, seed: f32 }

// Embers & Fire: written for Exynos (AGPL-3.0-or-later).
// Sparks rising off a fire, its heat at the foot of the frame, and flames that sweep up over a cut.

fn lattice(p: vec2<f32>, seed: f32) -> f32 {
    let i = floor(p);
    let f = p - i;
    let u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i, seed), hash(i + vec2<f32>(1.0, 0.0), seed), u.x),
        mix(hash(i + vec2<f32>(0.0, 1.0), seed), hash(i + vec2<f32>(1.0, 1.0), seed), u.x), u.y);
}

fn tongues(p: vec2<f32>, seed: f32) -> f32 {
    return lattice(p, seed) * 0.55 + lattice(p * 2.3 + 5.1, seed + 1.0) * 0.30 + lattice(p * 5.1 + 2.7, seed + 2.0) * 0.15;
}

/// One sheet of sparks, a cell to each: they climb, sway, stretch along the
/// way they go, and go out on the way up.
fn sparks(w: vec2<f32>, scale: f32, climb: f32, size: f32, few: f32, seed: f32, t: f32) -> vec3<f32> {
    let g = vec2<f32>(w.x * scale, w.y * scale * 0.55 + climb * t);
    let column = floor(g.x);
    let lane = g.y + hash(vec2<f32>(column, 0.0), seed + 9.0) * 7.0;
    let cell = vec2<f32>(column, floor(lane));
    let own = hash(cell, seed);
    if (own < few) { return vec3<f32>(0.0); }
    let sway = 0.20 * sin(t * (1.6 + own * 2.0) + own * 40.0 + w.y * 6.0);
    let at = vec2<f32>(fract(g.x) - 0.5 - sway, (fract(lane) - 0.5) * 1.8 - (hash(cell, seed + 2.0) - 0.5) * 0.7);
    let r = size * (0.4 + 0.6 * hash(cell, seed + 3.0));
    let body = smoothstep(r, r * 0.25, length(at * vec2<f32>(1.0, 0.42)));
    let halo = exp(-dot(at, at) / (r * r * 7.0)) * 0.22;
    let life = 0.45 + 0.55 * sin(t * (5.0 + 9.0 * own) + own * 70.0);
    let hot = mix(vec3<f32>(1.0, 0.26, 0.05), vec3<f32>(1.0, 0.80, 0.42), hash(cell, seed + 4.0));
    return hot * (body + halo) * max(life, 0.0) * smoothstep(-0.05, 0.55, w.y + own * 0.4);
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let t = frame.time * params.speed / 100.0;
    // the air over a fire bends what is behind it, most at the foot
    let foot = smoothstep(0.45, 1.05, uv.y);
    let wave = (tongues(vec2<f32>(uv.x * ratio * 9.0, uv.y * 7.0 + t * 1.9), 5.0) - 0.5) * 0.0065 * foot * params.heat / 100.0;
    let c = sample(clamp(uv + vec2<f32>(wave / ratio, wave), vec2<f32>(0.0), vec2<f32>(1.0)));
    let w = vec2<f32>(uv.x * ratio, uv.y);
    var light = vec3<f32>(0.0);
    if (params.amount > 0.5) {
        light += sparks(w, 13.0, 1.7, 0.075, 0.62, 3.0 + params.seed, t) * 1.2;
        light += sparks(w, 24.0, 2.6, 0.090, 0.70, 13.0 + params.seed, t) * 0.8;
        light += sparks(w, 5.5, 1.1, 0.055, 0.60, 23.0 + params.seed, t) * 0.9;
        light *= params.amount / 60.0;
    }
    if (params.heat > 0.5) {
        let lick = tongues(vec2<f32>(uv.x * ratio * 3.0, uv.y * 2.2 + t * 1.3), 41.0);
        let glow = pow(clamp((uv.y - 0.62) / 0.38 + (lick - 0.5) * 0.7, 0.0, 1.0), 2.0);
        light += vec3<f32>(0.95, 0.26, 0.06) * glow * 0.42 * params.heat / 100.0;
    }
    var picture = c.rgb;
    if (params.sweep > 0.5 && frame.clip_time < 0.62) {
        // fire climbs the frame from the cut and leaves the new picture behind it
        let p = frame.clip_time / 0.62;
        let q = 1.0 - (1.0 - p) * (1.0 - p);
        let edge = 1.12 - q * 1.55;
        let n = tongues(vec2<f32>(uv.x * ratio * 4.2, uv.y * 3.0 + t * 3.2), 61.0 + params.seed);
        let d = uv.y + (n - 0.5) * 0.62 - edge;
        let on = params.sweep / 100.0;
        // over the edge the picture still waits, charred
        let charred = smoothstep(0.02, -0.10, d) * on;
        picture = mix(picture, picture * vec3<f32>(0.34, 0.10, 0.07), charred);
        let body = exp(-pow(d * 5.2, 2.0));
        let core = exp(-pow((d - 0.03) * 8.0, 2.0));
        light += (vec3<f32>(1.0, 0.30, 0.05) * body * 1.05 + vec3<f32>(1.0, 0.82, 0.46) * core * 0.95 * smoothstep(0.25, 0.75, n)) * (0.55 + 0.9 * n) * on * (1.0 - p * p * 0.6);
    }
    return vec4<f32>(screen(picture, min(light, vec3<f32>(1.0))), c.a);
}

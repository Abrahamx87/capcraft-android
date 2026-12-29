struct Params { leak: f32, flash: f32, split: f32, grain: f32, before: f32, plate: f32, seed: f32, warm: f32 }

// Cut Light: written for Exynos (AGPL-3.0-or-later).
// Light gets in at the cut and washes over everything, the words too, and is gone in half a second.

fn leak_at(uv: vec2<f32>, k: f32) -> f32 {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let x = (uv.x - (0.1 + 0.8 * fract(k * 0.37))) * ratio;
    let d = (x * 0.8 + (uv.y - 0.3) * 0.45) / 0.481;
    return exp(-d * d);
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let age = frame.clip_time;
    let left = select(9.0, frame.clip_length - age, frame.clip_length > 0.0);
    let px = 0.0048 * clamp(1.0 - age / 0.21, 0.0, 1.0) * params.split / 50.0;
    var c = sample(uv);
    if (px > 0.0003) {
        c.r = sample(clamp(uv - vec2<f32>(px, 0.0), vec2<f32>(0.0), vec2<f32>(1.0))).r;
        c.b = sample(clamp(uv + vec2<f32>(px, 0.0), vec2<f32>(0.0), vec2<f32>(1.0))).b;
    }
    let amber = vec3<f32>(0.92, 0.745, 0.43);
    let out = clamp(1.0 - age / 0.45, 0.0, 1.0);
    c = vec4<f32>(c.rgb + amber * leak_at(uv, params.seed) * out * out * params.leak / 100.0, c.a);
    let hit = clamp(1.0 - age / 0.17, 0.0, 1.0) * params.flash / 100.0;
    c = vec4<f32>(mix(c.rgb, vec3<f32>(0.98, 0.91, 0.737), hit), c.a);
    let near = clamp(1.0 - left / 0.45, 0.0, 1.0);
    c = vec4<f32>(c.rgb + amber * leak_at(uv, params.seed + 3.0) * near * near * params.before / 100.0, c.a);
    if (params.plate > 0.5) {
        // the burnt plate: a stretch of film the gate let light onto, over
        // the join and with a straight, slanted edge that jumps as frames do
        let since = select(age, -left, left < 0.17);
        let beat = floor(frame.time * 12.0);
        let k = params.seed;
        let lean = (hash(vec2<f32>(beat, k), 5.0) - 0.5) * 0.55;
        let side = select(1.0, -1.0, hash(vec2<f32>(k, 2.0), 7.0) > 0.5);
        // all of it at the join, then drawing off to one side in jumps
        var cover = 1.25 - clamp(since / 0.55, 0.0, 1.0) * 1.35 + (hash(vec2<f32>(beat, k), 9.0) - 0.5) * 0.30;
        if (since < 0.0) { cover = 0.55 + 0.5 * hash(vec2<f32>(beat, k), 11.0); }
        if (since > 0.55) { cover = -1.0; }
        let across = 0.5 + (uv.x - 0.5) * side + (uv.y - 0.5) * lean;
        let on = smoothstep(cover + 0.006, cover - 0.006, across);
        // hotter near the edge that was open, and never quite even
        let power = (0.80 + 0.20 * uv.y * hash(vec2<f32>(beat, k), 13.0)) * (1.0 - 0.30 * clamp(since / 0.55, 0.0, 1.0)) * params.plate / 100.0;
        let tint = mix(vec3<f32>(0.62, 0.67, 0.53), vec3<f32>(0.40, 0.55, 0.56), hash(vec2<f32>(beat, k), 15.0) * 0.7);
        let ember = mix(vec3<f32>(0.90, 0.40, 0.10), vec3<f32>(0.72, 0.07, 0.05), hash(vec2<f32>(beat, k), 15.0));
        let burnt = vec3<f32>(1.0) - (vec3<f32>(1.0) - min(c.rgb * 1.45, vec3<f32>(1.0))) * (vec3<f32>(1.0) - mix(tint, ember, params.warm / 100.0) * power);
        // specks of dirt, black on the light
        let sp = uv * vec2<f32>(26.0 * frame.size.x / max(frame.size.y, 1.0), 26.0);
        let cell = floor(sp);
        let at = fract(sp) - vec2<f32>(0.3) - 0.4 * vec2<f32>(hash(cell, beat), hash(cell, beat + 3.0));
        let dirt = step(0.985, hash(cell, beat + 6.0)) * smoothstep(0.10, 0.05, length(at));
        c = vec4<f32>(mix(c.rgb, burnt * (1.0 - 0.8 * dirt), on), c.a);
    }
    if (params.grain > 0.5) {
        // soft-edged grain, as film's is: two cells' worth mixed
        let tick = floor(frame.time * 24.0);
        let g = uv * frame.size * 1080.0 / max(frame.size.y, 1.0) / 1.7;
        let cell = floor(g);
        let f = g - cell;
        let a = hash(cell, tick) + hash(cell, tick + 57.0);
        let b = hash(cell + vec2<f32>(1.0, 0.0), tick) + hash(cell + vec2<f32>(1.0, 0.0), tick + 57.0);
        let d = hash(cell + vec2<f32>(0.0, 1.0), tick) + hash(cell + vec2<f32>(0.0, 1.0), tick + 57.0);
        c = vec4<f32>(c.rgb + (mix(a, b, f.x * 0.5) * 0.6 + d * 0.4 - 1.0) * 0.17 * params.grain / 100.0, c.a);
    }
    return vec4<f32>(max(c.rgb, vec3<f32>(0.0)), c.a);
}

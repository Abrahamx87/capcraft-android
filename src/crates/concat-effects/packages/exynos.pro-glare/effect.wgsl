struct Params { amount: f32, reach: f32, above: f32, pulse: f32, bpm: f32, start: f32 }

// Lens Glints: written for Exynos (AGPL-3.0-or-later).
// Every light in the picture flares across the lens and glows, harder on the beat.

/// Only what shines, in its own colour warmed a little.
fn lights(uv: vec2<f32>) -> vec4<f32> {
    let px = vec2<f32>(1.5) / frame.size;
    let c = (sample(uv + vec2<f32>(-px.x, -px.y)).rgb + sample(uv + vec2<f32>(px.x, -px.y)).rgb + sample(uv + vec2<f32>(-px.x, px.y)).rgb + sample(uv + px).rgb) * 0.25;
    let over = clamp((max(c.r, max(c.g, c.b)) - params.above / 100.0) / max(1.0 - params.above / 100.0, 0.05), 0.0, 1.0);
    return vec4<f32>(c * over * over, 1.0);
}

/// Drawn out along the row, as an anamorphic lens draws it.
fn drawn(uv: vec2<f32>) -> vec4<f32> {
    let reach = 0.06 + 0.30 * params.reach / 100.0;
    var sum = vec3<f32>(0.0);
    var total = 0.0;
    for (var i = -22; i <= 22; i++) {
        let d = f32(i) / 22.0;
        let k = exp(-abs(d) * 3.6);
        let at = uv + vec2<f32>(d * reach, 0.0);
        sum += lights_at(clamp(at, vec2<f32>(0.0), vec2<f32>(1.0))).rgb * k;
        total += k;
    }
    return vec4<f32>(sum / total, 1.0);
}

/// And round about, for the glow.
fn halo(uv: vec2<f32>) -> vec4<f32> {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    var sum = vec3<f32>(0.0);
    var total = 0.0;
    for (var i = 0; i < 26; i++) {
        let a = f32(i) * 2.399963;
        let d = sqrt((f32(i) + 0.5) / 26.0);
        let k = exp(-d * d * 2.2);
        sum += lights_at(clamp(uv + vec2<f32>(cos(a) / ratio, sin(a)) * d * 0.075, vec2<f32>(0.0), vec2<f32>(1.0))).rgb * k;
        total += k;
    }
    return vec4<f32>(sum / total, 1.0);
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let beat = 60.0 / max(params.bpm, 1.0);
    let since = fract((frame.time - params.start) / beat + 0.01) * beat;
    let power = params.amount / 100.0 * (1.0 - 0.45 * params.pulse / 100.0 + 1.5 * params.pulse / 100.0 * exp(-since * 7.0));
    let light = drawn_at(uv).rgb * vec3<f32>(1.0, 0.62, 0.34) * 3.6 + halo_at(uv).rgb * vec3<f32>(1.0, 0.70, 0.42) * 1.5;
    let l = light * power;
    return vec4<f32>(max(c.rgb, vec3<f32>(0.0)) + l * (vec3<f32>(1.0) - clamp(c.rgb, vec3<f32>(0.0), vec3<f32>(1.0)) * 0.75), c.a);
}

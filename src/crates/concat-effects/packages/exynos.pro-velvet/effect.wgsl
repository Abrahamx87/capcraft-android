struct Params { amount: f32, keep: f32, dark: f32, level: f32, vignette: f32, flicker: f32, negative: f32, strike: f32 }

// Velvet & Candle: written for Exynos (AGPL-3.0-or-later).
// Wine in the shadows, crimson velvet, candle gold in the lights: any footage put at the same table.

fn ramp(x: f32) -> vec3<f32> {
    var c = mix(vec3<f32>(0.016, 0.004, 0.010), vec3<f32>(0.130, 0.012, 0.030), clamp(x / 0.18, 0.0, 1.0));
    c = mix(c, vec3<f32>(0.520, 0.045, 0.058), clamp((x - 0.18) / 0.27, 0.0, 1.0));
    c = mix(c, vec3<f32>(0.930, 0.430, 0.190), clamp((x - 0.45) / 0.27, 0.0, 1.0));
    return mix(c, vec3<f32>(1.0, 0.925, 0.760), clamp((x - 0.72) / 0.28, 0.0, 1.0));
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let src = sample(uv);
    let x = pow(clamp(luma(src.rgb), 0.0, 1.0), 0.45 + params.dark / 100.0 * 0.9);
    // struck: the other way round for the clip's first three frames
    var negative = params.negative;
    if (params.strike > 0.5 && frame.clip_time < 0.13) { negative = 1.0 - negative; }
    var c: vec3<f32>;
    if (negative < 0.5) {
        c = ramp(x);
        // the footage's own colour under it, its shadows as deep as the rest's
        let own = src.rgb * mix(1.0, x / max(luma(src.rgb), 0.02), 0.45);
        c = mix(c, own, params.keep / 100.0);
    } else {
        // a negative lit from behind by embers
        let n = clamp(1.05 - x * 1.4, 0.0, 1.0);
        c = mix(vec3<f32>(0.050, 0.004, 0.012), vec3<f32>(0.600, 0.040, 0.040), clamp(n / 0.42, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.980, 0.480, 0.240), clamp((n - 0.42) / 0.36, 0.0, 1.0));
        c = mix(c, vec3<f32>(1.0, 0.900, 0.720), clamp((n - 0.78) / 0.22, 0.0, 1.0));
    }
    c += max(src.rgb - vec3<f32>(1.0), vec3<f32>(0.0));
    let d = (uv - vec2<f32>(0.5)) * 2.0;
    let t = frame.time;
    // the room breathes as its candles do: never even, never far
    let breath = 0.5 * sin(t * 7.3) * sin(t * 3.1 + 1.0) + 0.3 * sin(t * 13.7 + 2.0) + 0.2 * sin(t * 29.0);
    let room = 1.0 + breath * 0.10 * params.flicker / 100.0;
    c *= (1.0 - clamp(dot(d, d) * (0.62 - 0.05 * breath * params.flicker / 100.0) * params.vignette / 100.0, 0.0, 0.92)) * room * params.level / 100.0;
    return vec4<f32>(mix(src.rgb, max(c, vec3<f32>(0.0)), params.amount / 100.0), src.a);
}

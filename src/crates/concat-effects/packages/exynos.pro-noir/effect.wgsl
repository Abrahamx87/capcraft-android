struct Params { amount: f32, dark: f32, level: f32, bloom: f32, vignette: f32, grain: f32, negative: f32, strike: f32 }

// Gothic Noir: written for Exynos (AGPL-3.0-or-later).
// Teal in the shadows, candlelight above: a dark print, vignetted and grained, that can turn to a sepia negative.

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let src = sample(uv);
    let x = pow(clamp(luma(src.rgb), 0.0, 1.0), 0.35 + params.dark / 100.0 * 0.9);
    // struck: the other way round for the clip's first three frames
    var negative = params.negative;
    if (params.strike > 0.5 && frame.clip_time < 0.13) { negative = 1.0 - negative; }
    var c: vec3<f32>;
    if (negative < 0.5) {
        c = mix(vec3<f32>(0.008, 0.027, 0.035), vec3<f32>(0.055, 0.133, 0.149), clamp(x / 0.157, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.243, 0.361, 0.353), clamp((x - 0.157) / 0.274, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.659, 0.682, 0.549), clamp((x - 0.431) / 0.275, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.980, 0.933, 0.769), clamp((x - 0.706) / 0.294, 0.0, 1.0));
        c = mix(c, src.rgb, 0.12);
    } else {
        let n = clamp(1.086 - x * 1.45, 0.0, 1.0);
        c = mix(vec3<f32>(0.031, 0.024, 0.047), vec3<f32>(0.133, 0.098, 0.086), clamp(n / 0.275, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.384, 0.306, 0.204), clamp((n - 0.275) / 0.314, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.722, 0.627, 0.431), clamp((n - 0.588) / 0.255, 0.0, 1.0));
        c = mix(c, vec3<f32>(0.933, 0.863, 0.667), clamp((n - 0.843) / 0.157, 0.0, 1.0));
    }
    // a highlight past white stays past it by as much
    c += max(src.rgb - vec3<f32>(1.0), vec3<f32>(0.0));
    // the lights spreading a little into the dark round them
    if (params.bloom > 0.5) {
        let ratio = frame.size.x / max(frame.size.y, 1.0);
        var sum = 0.0;
        for (var i = 0; i < 12; i++) {
            let a = f32(i) * 2.399963;
            let r = 0.008 + 0.034 * sqrt(f32(i) / 12.0);
            let l = luma(sample(clamp(uv + vec2<f32>(cos(a) / ratio, sin(a)) * r, vec2<f32>(0.0), vec2<f32>(1.0))).rgb);
            sum += clamp(l - 0.55, 0.0, 0.6);
        }
        c += vec3<f32>(1.0, 0.72, 0.42) * sum / 12.0 * 1.1 * params.bloom / 100.0 * (1.0 - negative);
    }
    let d = (uv - vec2<f32>(0.5)) * 2.0;
    c *= (1.0 - clamp(dot(d, d) * 0.62 * params.vignette / 100.0, 0.0, 0.92)) * params.level / 100.0;
    let tick = floor(frame.time * 24.0);
    let cell = floor(uv * frame.size * 1080.0 / max(frame.size.y, 1.0) / 1.6);
    c += (hash(cell, tick + 1.0) + hash(cell, tick + 57.0) - 1.0) * 0.13 * params.grain / 100.0;
    return vec4<f32>(mix(src.rgb, max(c, vec3<f32>(0.0)), params.amount / 100.0), src.a);
}

struct Params { color: vec4<f32>, amount: f32, panels: f32, slant: f32, gap: f32, closer: f32, stagger: f32, tint: f32 }

// Split Panels: written for Exynos (AGPL-3.0-or-later).
// The shot broken into slanted panels that slide in one after another, each closer than the last.

fn shot(uv: vec2<f32>) -> vec4<f32> {
    let w = uv - 2.0 * floor(uv / 2.0);
    return sample(vec2<f32>(1.0) - abs(vec2<f32>(1.0) - w));
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    if (params.amount < 0.5) { return c; }
    let n = round(params.panels);
    let middle = (n - 1.0) * 0.5;
    let x = uv.x + (uv.y - 0.5) * 0.30 * params.slant / 100.0;
    let i = clamp(floor(x * n), 0.0, n - 1.0);
    let off = i - middle;
    // the middle one stays; the rest come from above and below in turn
    let late = abs(off) * 0.11 * params.stagger / 100.0;
    let k = clamp((frame.clip_time - late) / 0.26, 0.0, 1.0);
    let come = pow(1.0 - k, 3.0) * step(0.25, abs(off));
    let way = select(-1.0, 1.0, i - 2.0 * floor(i / 2.0) > 0.5);
    let inside = step(abs(uv.y - 0.5 - way * come * 1.05), 0.5);
    let drift = frame.clip_time * 0.022 * way;
    let zoom = 1.0 + (0.14 + 0.62 * abs(off) / max(middle, 0.5)) * params.closer / 100.0 + frame.clip_time * 0.03;
    // every panel looks at the middle of the shot, each from its own side
    let centre = (i + 0.5) / n - (uv.y - 0.5) * 0.30 * params.slant / 100.0;
    let at = vec2<f32>(0.5 + off * 0.055 + (uv.x - centre) / zoom, 0.47 + (uv.y - 0.5 - way * come * 1.05) / zoom + drift);
    var p = shot(at).rgb;
    let side = params.tint / 100.0 * step(0.25, abs(off));
    p = mix(p, screen(vec3<f32>(luma(p)) * params.color.rgb * 1.5, p * 0.35), side);
    // the gaps: dark, with a hot thread down each side
    let edge = min(fract(x * n), 1.0 - fract(x * n)) / n;
    let real = select(edge, 1.0, (i < 0.5 && fract(x * n) < 0.5) || (i > n - 1.5 && fract(x * n) > 0.5));
    let wide = 0.0075 * params.gap / 50.0;
    let thread = exp(-pow((real - wide * 1.25) / 0.0016, 2.0)) * step(0.5, params.gap);
    p = p * smoothstep(wide * 0.8, wide * 1.2, real) + vec3<f32>(1.0, 0.55, 0.24) * thread * 0.95;
    p += vec3<f32>(1.0, 0.45, 0.16) * exp(-real * 60.0) * 0.16 * step(wide, real);
    let whole = mix(c.rgb * 0.12, p, inside);
    return vec4<f32>(mix(c.rgb, whole, params.amount / 100.0), c.a);
}

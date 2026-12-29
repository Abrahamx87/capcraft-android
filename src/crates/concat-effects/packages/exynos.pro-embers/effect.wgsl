struct Params { amount: f32, near: f32, burst: f32, smoke: f32, edge: f32, heat: f32, sweep: f32, speed: f32, every: f32, bpm: f32, start: f32, seed: f32 }

// Embers & Fire: written for Exynos (AGPL-3.0-or-later).
// A fire close by: sparks near and far, smoke lit from below, bursts on the beat, flames at the edges and over a cut.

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

/// A fire's own colours, from its dark edge to its heart.
fn flame(f: f32) -> vec3<f32> {
    return vec3<f32>(1.0, 0.24, 0.03) * smoothstep(0.0, 0.45, f) + vec3<f32>(0.0, 0.36, 0.06) * smoothstep(0.30, 0.85, f) + vec3<f32>(0.0, 0.22, 0.36) * smoothstep(0.65, 1.0, f);
}

/// One sheet of sparks, a cell to each. They come in flocks and not evenly,
/// ride the same gusts, and draw out along the way they go.
fn sparks(w: vec2<f32>, scale: f32, climb: f32, size: f32, few: f32, long: f32, seed: f32, t: f32) -> vec3<f32> {
    let gust = (lattice(vec2<f32>(t * 0.55, w.y * 0.8), seed + 31.0) - 0.5) * 0.55;
    let g = vec2<f32>((w.x + gust * (1.2 - w.y)) * scale, w.y * scale * 0.5 + climb * t);
    let column = floor(g.x);
    let lane = g.y + hash(vec2<f32>(column, 0.0), seed + 9.0) * 7.0;
    let cell = vec2<f32>(column, floor(lane));
    let own = hash(cell, seed);
    let flock = lattice(vec2<f32>(column / scale * 2.4 + seed, floor(lane) * 0.31), seed + 17.0);
    if (own < few + (0.5 - flock) * 0.9) { return vec3<f32>(0.0); }
    let sway = 0.22 * sin(t * (1.6 + own * 2.0) + own * 40.0 + w.y * 6.0);
    let at = vec2<f32>(fract(g.x) - 0.5 - sway, (fract(lane) - 0.5) * 2.0 - (hash(cell, seed + 2.0) - 0.5) * 0.6);
    let big = hash(cell, seed + 3.0);
    let r = size * (0.25 + 1.1 * big * big);
    let lean = vec2<f32>(at.x + at.y * (sway * 0.5 + gust * 0.6), at.y / (1.0 + long * (0.3 + big)));
    let body = smoothstep(r, r * 0.2, length(lean));
    let halo = exp(-dot(lean, lean) / (r * r * 9.0)) * 0.30;
    let life = 0.40 + 0.60 * sin(t * (5.0 + 9.0 * own) + own * 70.0);
    let hot = mix(vec3<f32>(1.0, 0.22, 0.03), vec3<f32>(1.0, 0.78, 0.40), hash(cell, seed + 4.0));
    // nothing of one reaches past its own cell, so none is cut square
    let room = smoothstep(0.5, 0.36, abs(fract(g.x) - 0.5)) * smoothstep(0.5, 0.30, abs(fract(lane) - 0.5));
    return hot * (body * 1.3 + halo) * room * max(life, 0.0) * smoothstep(-0.05, 0.6, w.y + own * 0.5);
}

/// The ones close to the lens, out of focus: wide discs, brighter at the rim.
fn discs(w: vec2<f32>, scale: f32, climb: f32, seed: f32, t: f32) -> vec3<f32> {
    let g = vec2<f32>(w.x * scale + 0.35 * sin(t * 0.7 + w.y * 2.0), w.y * scale + climb * t);
    let column = floor(g.x);
    let lane = g.y + hash(vec2<f32>(column, 0.0), seed + 9.0) * 5.0;
    let cell = vec2<f32>(column, floor(lane));
    let own = hash(cell, seed);
    if (own < 0.56) { return vec3<f32>(0.0); }
    let at = vec2<f32>(fract(g.x), fract(lane)) - vec2<f32>(0.5) - (vec2<f32>(hash(cell, seed + 1.0), hash(cell, seed + 2.0)) - vec2<f32>(0.5)) * 0.34;
    let r = 0.12 + 0.20 * hash(cell, seed + 3.0);
    let d = length(at) / r;
    let disc = smoothstep(1.0, 0.72, d) * (0.62 + 0.30 * smoothstep(0.35, 0.95, d));
    let hot = mix(vec3<f32>(1.0, 0.24, 0.05), vec3<f32>(1.0, 0.62, 0.24), hash(cell, seed + 4.0));
    return hot * disc * (0.45 + 0.35 * sin(t * (1.5 + own * 3.0) + own * 60.0));
}

/// Struck embers: thrown out from under the frame on the count, falling back as they cool.
fn thrown(w: vec2<f32>, ratio: f32, since: f32, count: f32) -> vec3<f32> {
    if (since > 1.15) { return vec3<f32>(0.0); }
    var sum = vec3<f32>(0.0);
    for (var k = 0; k < 3; k++) {
        let seed = f32(k) * 7.0 + count * 3.0;
        let pit = vec2<f32>(ratio * (0.5 + 0.42 * (hash(vec2<f32>(count, f32(k)), 71.0) - 0.5) * 2.0), 1.06);
        let p = w - pit - vec2<f32>(0.0, 0.42 * since * since);
        let rays = 46.0 + 20.0 * f32(k);
        let a = atan2(p.x, -p.y) / 6.2831853 * rays;
        let cell = vec2<f32>(floor(a), f32(k));
        let own = hash(cell, seed + 1.0);
        if (abs(a) > rays * 0.21 || own < 0.35) { continue; }
        let far = (0.35 + 1.05 * hash(cell, seed + 2.0)) * (1.0 - exp(-since * 4.2));
        let r = length(p);
        let tail = 0.012 + 0.16 * exp(-since * 5.0) * own;
        let side = abs(fract(a) - 0.5) / rays * 6.2831853 * r;
        let thick = 0.0016 + 0.0034 * hash(cell, seed + 3.0);
        let along = smoothstep(far - tail, far, r) * step(r, far + thick);
        let line = smoothstep(thick, thick * 0.25, side) * along + exp(-(side * side + (r - far) * (r - far)) / (thick * thick * 26.0)) * 0.5;
        sum += mix(vec3<f32>(1.0, 0.30, 0.05), vec3<f32>(1.0, 0.86, 0.52), exp(-since * 3.0)) * line * (1.0 - since / 1.15);
    }
    return sum;
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let t = frame.time * params.speed / 100.0;
    let beat = 60.0 / max(params.bpm, 1.0) * max(params.every, 1.0);
    let count = (frame.time - params.start) / beat + 0.004;
    let since = fract(count) * beat;
    // the air over a fire bends what is behind it, most at the foot
    let foot = smoothstep(0.45, 1.05, uv.y);
    let wave = (tongues(vec2<f32>(uv.x * ratio * 9.0, uv.y * 7.0 + t * 1.9), 5.0) - 0.5) * 0.0065 * foot * params.heat / 100.0;
    let c = sample(clamp(uv + vec2<f32>(wave / ratio, wave), vec2<f32>(0.0), vec2<f32>(1.0)));
    let w = vec2<f32>(uv.x * ratio, uv.y);
    var light = vec3<f32>(0.0);
    if (params.smoke > 0.5) {
        let bend = vec2<f32>(lattice(w * 1.7 + vec2<f32>(0.0, t * 0.22), 91.0), lattice(w * 1.9 + vec2<f32>(t * 0.10, 4.0), 92.0));
        let cloud = tongues(w * vec2<f32>(1.5, 2.0) + bend * 1.6 + vec2<f32>(t * 0.06, t * 0.30), 81.0);
        let body = smoothstep(0.42, 0.85, cloud) * (0.30 + 0.90 * smoothstep(0.15, 1.05, uv.y));
        light += mix(vec3<f32>(0.42, 0.07, 0.05), vec3<f32>(0.95, 0.34, 0.12), smoothstep(0.35, 1.0, uv.y)) * body * 0.52 * params.smoke / 100.0;
    }
    if (params.amount > 0.5) {
        var s = sparks(w, 24.0, 2.6, 0.085, 0.66, 1.0, 13.0 + params.seed, t) * 0.7;
        s += sparks(w, 11.0, 2.1, 0.080, 0.60, 3.4, 3.0 + params.seed, t) * 1.25;
        s += sparks(w, 5.5, 2.3, 0.062, 0.58, 6.0, 23.0 + params.seed, t) * 1.3;
        light += s * params.amount / 60.0;
    }
    if (params.near > 0.5) { light += discs(w, 2.3, 0.42, 43.0 + params.seed, t) * 0.62 * params.near / 100.0; }
    if (params.burst > 0.5) { light += thrown(w, ratio, since, floor(count)) * 1.5 * params.burst / 100.0; }
    if (params.heat > 0.5) {
        let lick = tongues(vec2<f32>(uv.x * ratio * 3.0, uv.y * 2.2 + t * 1.3), 41.0);
        let glow = pow(clamp((uv.y - 0.62) / 0.38 + (lick - 0.5) * 0.7, 0.0, 1.0), 2.0);
        light += vec3<f32>(0.95, 0.26, 0.06) * glow * 0.42 * params.heat / 100.0;
    }
    if (params.edge > 0.5) {
        let side = min(w.x, ratio - w.x);
        if (side < 0.42) {
            let lift = params.edge / 100.0 * (1.0 + 0.45 * exp(-since * 5.0) * step(0.5, params.burst));
            let base = 0.14 * lift * (0.35 + 0.95 * uv.y);
            let n = tongues(vec2<f32>(w.x * 5.0, uv.y * 3.0 + t * 3.0), 51.0) - 0.5 + (tongues(vec2<f32>(w.x * 13.0, uv.y * 6.0 + t * 4.6), 57.0) - 0.5) * 0.45;
            let f = clamp((base - side + n * 0.34 * lift) / (0.17 * max(lift, 0.2)), 0.0, 1.0);
            light += flame(f) * smoothstep(0.42, 0.25, side) + vec3<f32>(0.70, 0.15, 0.03) * exp(-side * 7.0) * 0.55 * lift;
        }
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

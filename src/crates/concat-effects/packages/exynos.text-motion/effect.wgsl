struct Params {
    accent: vec4<f32>,
    enter: f32,
    enter_span: f32,
    leave: f32,
    leave_span: f32,
    blur: f32,
    bpm: f32,
    beat: f32,
    push: f32,
    worn: f32,
    metal: f32,
}

// A title in motion. Each way in is a place to read the title from, `x` of
// the way there - 0 not yet, 1 arrived - and a way out is a way in read
// backwards. The pixel is gathered along the path the title travels in the
// shutter's time, the path's start in red and its end in blue, so what is
// fast is blurred and fringed and what has arrived is sharp and exact.

const TAPS: i32 = 14;
const PI: f32 = 3.14159265;

fn value_noise(p: vec2<f32>, seed: f32) -> f32 {
    let i = floor(p);
    let f = p - i;
    let u = f * f * (3.0 - 2.0 * f);
    let a = mix(hash(i, seed), hash(i + vec2<f32>(1.0, 0.0), seed), u.x);
    let b = mix(hash(i + vec2<f32>(0.0, 1.0), seed), hash(i + vec2<f32>(1.0, 1.0), seed), u.x);
    return mix(a, b, u.y);
}

fn clouds(p: vec2<f32>, seed: f32) -> f32 {
    return value_noise(p, seed) * 0.5 + value_noise(p * 2.1 + 7.3, seed + 1.0) * 0.27
        + value_noise(p * 4.3 + 1.7, seed + 2.0) * 0.15 + value_noise(p * 9.1 + 3.1, seed + 3.0) * 0.08;
}

/// The title at `uv`, premultiplied, and nothing past its canvas.
fn ink(uv: vec2<f32>) -> vec4<f32> {
    let inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
    let c = sample(clamp(uv, vec2<f32>(0.0), vec2<f32>(1.0)));
    return vec4<f32>(c.rgb * c.a, c.a) * inside;
}

fn settle(x: f32) -> f32 { let r = 1.0 - x; return 1.0 - r * r * r; }

/// Settles past the mark and comes back to it.
fn spring(x: f32) -> f32 {
    let r = x - 1.0;
    return 1.0 + 2.2 * r * r * r + 1.2 * r * r;
}

/// Where the title is read from for the pixel `uv`, `x` of the way in.
fn place(kind: i32, uv: vec2<f32>, x: f32, ratio: f32) -> vec2<f32> {
    let c = uv - vec2<f32>(0.5);
    let e = settle(x);
    let away = 1.0 - e;
    switch kind {
        case 1: { return vec2<f32>(0.5) + c / (1.0 + 0.85 * away); }
        case 2: { return uv + vec2<f32>(0.34 * (1.0 - spring(x)), 0.0); }
        case 3: { return uv - vec2<f32>(0.34 * (1.0 - spring(x)), 0.0); }
        case 4: { return uv - vec2<f32>(0.0, 0.36 * (1.0 - spring(x))); }
        case 5: { return uv + vec2<f32>(0.0, 0.36 * (1.0 - spring(x))); }
        case 7: {
            let n = vec2<f32>(clouds(uv * vec2<f32>(ratio, 1.0) * 5.0, 11.0), clouds(uv * vec2<f32>(ratio, 1.0) * 5.0, 23.0)) - 0.5;
            return uv + n * vec2<f32>(0.20 / ratio, 0.34) * away + vec2<f32>(0.0, 0.05 * away);
        }
        case 8: {
            // bands of uneven height, thrown to either side, a new throw each frame or two
            let tick = floor(frame.clip_time * 18.0);
            let band = floor(uv.y * mix(9.0, 34.0, hash(vec2<f32>(tick, 3.0), 5.0)));
            let throw_by = hash(vec2<f32>(band, tick), 9.0) - 0.5;
            let hit = step(0.35, hash(vec2<f32>(band, tick), 17.0));
            return uv + vec2<f32>(throw_by * hit * 0.42 * (1.0 - x) * (1.0 - x * x), 0.0);
        }
        case 9: {
            // the wave: each column a little later than the one before it
            let own = clamp(x * 2.1 - uv.x * 1.1, 0.0, 1.0);
            let back = 1.0 - spring(own);
            return uv - vec2<f32>(0.0, 0.30 * back);
        }
        case 10: {
            // tipped back about its middle line, seen in perspective
            let angle = away * 1.45;
            let y = c.y / max(cos(angle) - c.y * sin(angle) * 1.6, 0.05);
            let depth = 1.0 + y * sin(angle) * 1.6;
            return vec2<f32>(0.5) + vec2<f32>(c.x * depth, y);
        }
        case 11: { return vec2<f32>(0.5) + vec2<f32>(c.x / (1.0 + 0.28 * away), c.y / (1.0 + 0.06 * away)); }
        default: { return uv; }
    }
}

/// How long the shutter is open, as a part of the way in.
fn shutter(kind: i32) -> f32 {
    switch kind {
        case 1: { return 0.30; }
        case 2, 3, 4, 5: { return 0.26; }
        case 9: { return 0.10; }
        case 10: { return 0.16; }
        default: { return 0.0; }
    }
}

/// Whether a short way in, which is soft while it is under way, could read
/// any ink from about `uv`: every other pixel of the stretch its taps reach
/// and this picture's own pixels cover. Nearly all of the canvas has none,
/// and is not gathered over. One once the title has arrived, when nothing
/// asks.
fn ink_near(uv: vec2<f32>) -> f32 {
    let arriving = params.enter > 13.5 && params.enter < 17.5 && frame.clip_time < params.enter_span;
    if (!arriving) { return 1.0; }
    let r = clamp(1.0 - clamp((frame.clip_time + 0.012) / max(params.enter_span, 0.02), 0.0, 1.0) * 1.5, 0.0, 1.0) * params.blur / 60.0;
    // two of this picture's pixels, for the reading between them, and the reach of the taps
    let reach = vec2<f32>(17.0) + vec2<f32>(0.0150, 0.0118) * r * vec2<f32>(frame.size.x, frame.size.y);
    let n = vec2<i32>(ceil(reach / 2.0));
    for (var y = -n.y; y <= n.y; y++) {
        for (var x = -n.x; x <= n.x; x++) {
            let at = uv + vec2<f32>(f32(x), f32(y)) * 2.0 / frame.size;
            if (textureSampleLevel(source, source_sampler, clamp(at, vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).a > 0.0) { return 1.0; }
        }
    }
    return 0.0;
}

/// Where the ink begins and ends across the canvas, in one corner of the
/// picture and nothing elsewhere: a scan too dear to make at every pixel.
fn ends(uv: vec2<f32>) -> vec4<f32> {
    let near = ink_near(uv);
    let wanted = i32(round(params.enter)) >= 18 || i32(round(params.leave)) >= 18;
    if (!wanted || uv.x > 0.03 || uv.y > 0.05) { return vec4<f32>(0.0, 1.0, near, 1.0); }
    var first = 1.0;
    var last = 0.0;
    for (var i = 0; i < 160; i++) {
        let x = (f32(i) + 0.5) / 160.0;
        var some = 0.0;
        for (var j = 0; j < 24; j++) {
            some = max(some, textureSampleLevel(source, source_sampler, vec2<f32>(x, (f32(j) + 0.5) / 24.0), 0.0).a);
        }
        if (some > 0.3) {
            first = min(first, x);
            last = max(last, x);
        }
    }
    return vec4<f32>(first, last, near, 1.0);
}

fn effect(uv_in: vec2<f32>) -> vec4<f32> {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let t = frame.clip_time;

    // the beat: a strike at each count that dies away before the next
    let count = frame.time * params.bpm / 60.0;
    let strike = exp(-fract(count + 0.02) * 5.0) * params.beat / 100.0;
    let grown = (1.0 + 0.055 * strike) * (1.0 + params.push / 100.0 * t);
    let uv = vec2<f32>(0.5) + (uv_in - vec2<f32>(0.5)) / grown;

    // coming in, or going
    var kind = i32(round(params.enter));
    var x = clamp((t + 0.012) / max(params.enter_span, 0.02), 0.0, 1.0);
    let going = i32(round(params.leave));
    if (frame.clip_length > 0.0 && going > 0) {
        let left = clamp((frame.clip_length - t) / max(params.leave_span, 0.02), 0.0, 1.0);
        if (left < 1.0) {
            // the way out starts slowly and is quick at the end
            kind = going;
            x = left;
        }
    }
    if (kind == 0) { x = 1.0; }
    let leaving = kind > 0 && kind == going && frame.clip_length > 0.0
        && frame.clip_length - t < params.leave_span;

    var c = vec4<f32>(0.0);
    var glow = vec3<f32>(0.0);
    let open = shutter(kind) * params.blur / 60.0 * (1.0 - x);
    if (kind == 19 && leaving) {
        // blown out: it leans away on the breath as it goes
        let gone = (1.0 - x) * (1.0 - x);
        c = ink(uv + vec2<f32>(0.0, 0.020 * gone));
    } else if (x >= 0.999 || kind >= 18 || (kind >= 14 && leaving)) {
        c = ink(uv);
    } else if (kind >= 14) {
        // the short ones: there in six frames, soft for the first four, and
        // not a colour out of place
        let e = settle(x);
        let r = clamp(1.0 - x * 1.5, 0.0, 1.0) * params.blur / 60.0;
        var at = uv;
        if (kind == 14) { at = vec2<f32>(0.5) + (uv - vec2<f32>(0.5)) / (1.45 - 0.45 * e); }
        if (kind == 15) { at.x += (1.0 - e) * 0.135; }
        if (kind == 16) { at.x -= (1.0 - e) * 0.135; }
        if (kind == 17) { at = vec2<f32>(0.5) + (uv - vec2<f32>(0.5)) / (0.8 + 0.2 * e); }
        let empty = ends_at(clamp(at, vec2<f32>(0.0), vec2<f32>(1.0))).b < 0.001;
        if (empty) {
            c = vec4<f32>(0.0);
        } else if (kind == 15 || kind == 16) {
            for (var i = 0; i < 16; i++) {
                c += ink(at + vec2<f32>((f32(i) - 7.5) / 7.5 * 0.0145 * r, 0.0));
            }
            c = c / 16.0;
        } else {
            for (var i = 0; i < 25; i++) {
                let g = vec2<f32>(f32(i % 5) - 2.0, f32(i / 5) - 2.0) / 2.0;
                c += ink(at + vec2<f32>(g.x / ratio, g.y) * 0.0115 * r);
            }
            c = c / 25.0;
        }
    } else if (kind == 7 || kind == 11) {
        // out of focus, coming sharp: two rings of taps
        let r = (1.0 - settle(x)) * select(0.030, 0.045, kind == 11);
        let at = place(kind, uv, x, ratio);
        let turn = hash(floor(uv_in * frame.size), 3.0) * 2.0 * PI;
        for (var i = 0; i < 16; i++) {
            let a = turn + f32(i) * 2.399963;
            let d = sqrt((f32(i) + 0.5) / 16.0) * r;
            c += ink(at + vec2<f32>(cos(a) / ratio, sin(a)) * d);
        }
        c = c / 16.0;
    } else if (open > 0.004) {
        // along its path while the shutter is open: red leads, blue trails
        let shake = hash(floor(uv_in * frame.size), 7.0);
        for (var i = 0; i < TAPS; i++) {
            let j = (f32(i) + shake) / f32(TAPS);
            let s = ink(place(kind, uv, clamp(x + open * (0.5 - j), 0.0, 1.0), ratio));
            let hue = vec3<f32>(1.6 - 1.2 * j, 1.0, 0.4 + 1.2 * j);
            c += vec4<f32>(s.rgb * hue, s.a);
        }
        // the fringe's colours sum to white wherever the taps happen to fall
        c = c / f32(TAPS);
        c = vec4<f32>(c.rgb / (vec3<f32>(1.0) + vec3<f32>(-1.2, 0.0, 1.2) * (shake - 0.5) / f32(TAPS)), c.a);
    } else if (kind == 8) {
        let at = place(kind, uv, x, ratio);
        let split = 0.018 * (1.0 - x);
        let r = ink(at + vec2<f32>(split, 0.0));
        let g = ink(at);
        let b = ink(at - vec2<f32>(split, 0.0));
        c = vec4<f32>(r.r, g.g, b.b, max(g.a, max(r.a, b.a)));
    } else {
        c = ink(place(kind, uv, x, ratio));
    }

    // what it is made of as it arrives
    let wide = vec2<f32>(uv.x * ratio, uv.y);
    var shown = 1.0;
    var tone = vec3<f32>(1.0);
    switch kind {
        case 1: {
            shown = smoothstep(0.0, 0.22, x);
            glow = params.accent.rgb * pow(1.0 - x, 2.0) * 0.9 + vec3<f32>(pow(1.0 - x, 5.0));
        }
        case 2, 3, 4, 5: { shown = smoothstep(0.0, 0.3, x); }
        case 6: {
            // burnt in from the paper: the edge of the burn alight
            let n = clamp((clouds(wide * vec2<f32>(7.0, 9.0), 31.0) - 0.24) * 1.9, 0.0, 1.0) * 0.85 + 0.15 * uv.x;
            let line = x * 1.25 - 0.12;
            shown = smoothstep(n - 0.012, n + 0.012, line);
            let edge = 1.0 - smoothstep(0.0, 0.13, line - n);
            glow = (params.accent.rgb * 1.7 * edge + vec3<f32>(1.0, 0.85, 0.55) * pow(edge, 5.0)) * step(x, 0.998);
        }
        case 7: {
            let n = clamp((clouds(wide * 4.0 + vec2<f32>(0.0, t * 0.4), 47.0) - 0.24) * 1.9, 0.0, 1.0);
            shown = smoothstep(n - 0.25, n + 0.25, x * 1.5 - 0.25);
        }
        case 8: {
            let tick = floor(t * 24.0);
            shown = select(1.0, step(0.38, hash(vec2<f32>(tick, 1.0), 71.0)), x < 0.7);
            glow = params.accent.rgb * (1.0 - x) * step(0.7, hash(vec2<f32>(floor(uv.y * 40.0), tick), 73.0));
        }
        case 9: { shown = smoothstep(0.02, 0.4, clamp(x * 2.1 - uv.x * 1.1, 0.0, 1.0)); }
        case 10: {
            shown = smoothstep(0.0, 0.35, x);
            glow = vec3<f32>(1.0, 0.95, 0.85) * exp(-pow((x - 0.62) * 7.0, 2.0)) * 0.55;
        }
        case 11: { shown = smoothstep(0.0, 0.6, x); }
        case 12: {
            // a tube striking: dark, two false starts, and lit
            let tick = floor(t * 24.0);
            let lit = step(1.0 - x * 1.25, hash(vec2<f32>(tick, 2.0), 83.0));
            shown = select(mix(0.10, 1.0, lit), 1.0, x > 0.92);
            glow = params.accent.rgb * lit * 0.5 * (1.0 - x);
        }
        case 13: {
            // a blade of light passes and leaves the words behind it
            let line = (uv.x + (uv.y - 0.5) * 0.35) - (settle(x) * 1.5 - 0.25);
            shown = 1.0 - smoothstep(-0.05, 0.0, line);
            glow = (params.accent.rgb * 0.9 + vec3<f32>(0.6)) * exp(-pow(line * 11.0 + 0.5, 2.0));
        }
        case 18: {
            // written: each stretch comes up a moment after the one before
            let span = ends_at(vec2<f32>(0.008, 0.012)).rg;
            let along = clamp((uv.x - span.x) / max(span.y - span.x, 0.01), 0.0, 1.0);
            shown = clamp((x * 1.16 - along) / 0.16, 0.0, 1.0);
            shown = shown * shown;
        }
        case 19: {
            if (leaving) {
                // an ember for a moment, and then the dark
                shown = smoothstep(0.0, 0.55, x);
                tone = mix(vec3<f32>(1.0, 0.20, 0.05), vec3<f32>(1.0), smoothstep(0.45, 1.0, x));
            } else {
                // a taper goes along the words: each takes, flares, and settles
                let span = ends_at(vec2<f32>(0.008, 0.012)).rg;
                let along = clamp((uv.x - span.x) / max(span.y - span.x, 0.01), 0.0, 1.0);
                let catching = clouds(wide * vec2<f32>(9.0, 5.0), 57.0) * 0.16;
                let own = clamp((x * 1.62 - along - catching + 0.10) / 0.62, 0.0, 1.0);
                shown = smoothstep(0.02, 0.30, own);
                tone = mix(vec3<f32>(1.0, 0.16, 0.03), vec3<f32>(1.0), smoothstep(0.12, 0.62, own));
                glow = (params.accent.rgb * 1.1 + vec3<f32>(0.5, 0.40, 0.22)) * exp(-pow((own - 0.44) * 5.2, 2.0));
            }
        }
        case 14, 15, 16, 17: {
            if (leaving) {
                shown = 0.3 + 0.7 * x;
            } else {
                // in within three frames, one of them blinking
                shown = clamp(x * 2.4 + 0.25, 0.0, 1.0);
                if (x > 0.5 && x < 0.70) { shown *= 0.55; }
            }
        }
        default: {}
    }
    c = c * shown;
    var rgb = c.rgb / max(c.a, 1e-5) * tone;

    // in metal: dark at the waist and the feet, bright at the shoulders, the
    // edges catching the light, and a gleam that crosses every fourth count
    if (params.metal > 0.0 && c.a > 0.001) {
        let m = params.metal / 100.0;
        let px = 2.2 / frame.size.y;
        let lean = ink(uv + vec2<f32>(-px / ratio, -px)).a - ink(uv + vec2<f32>(px / ratio, px)).a;
        let band = 0.5 + 0.5 * sin(uv.y * 31.0 + 1.2 * sin(uv.x * 3.0) + 0.6);
        let steel = mix(0.52, 1.18, smoothstep(0.15, 0.85, band));
        var gilt = rgb * mix(vec3<f32>(1.0), vec3<f32>(steel, steel * 0.96, steel * 0.86), 0.75);
        gilt += vec3<f32>(1.0, 0.93, 0.74) * clamp(-lean, 0.0, 1.0) * 0.75;
        gilt *= 1.0 - clamp(lean, 0.0, 1.0) * 0.55;
        let pass_at = fract(count / 8.0) * 3.2 - 0.6;
        let gleam = exp(-pow((uv.x + (uv.y - 0.5) * 0.5 - pass_at) * 9.0, 2.0));
        gilt += vec3<f32>(1.0, 0.95, 0.82) * gleam * 0.7;
        rgb = mix(rgb, gilt, m);
    }
    // worn: scratched down its length and rubbed thin, the wear jumping as a
    // print does from one frame of film to another
    if (params.worn > 0.0) {
        let jump = floor(frame.time * 6.0);
        let slip = vec2<f32>(hash(vec2<f32>(jump, 1.0), 91.0), hash(vec2<f32>(jump, 2.0), 91.0)) * 0.012;
        let q = wide + slip;
        let lines = value_noise(vec2<f32>(q.x * 190.0, q.y * 7.0), 101.0);
        let rub = clouds(q * vec2<f32>(16.0, 22.0), 113.0);
        let lost = smoothstep(0.74, 0.93, lines) * 0.75 + smoothstep(0.62, 0.78, rub) * 0.55;
        c.a = c.a * (1.0 - clamp(lost, 0.0, 0.85) * params.worn / 100.0);
    }
    rgb = rgb * (1.0 + 0.45 * strike) + glow;
    return vec4<f32>(max(rgb, vec3<f32>(0.0)), clamp(c.a, 0.0, 1.0));
}

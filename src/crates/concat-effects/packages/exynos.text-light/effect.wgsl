struct Params { color: vec4<f32>, strength: f32, range: f32, shade: f32, pulse: f32, bpm: f32, flame: f32, rays: f32, start: f32 }

// The letters' coverage blurred twice over, close (a hundredth of the
// frame) and far (a twentieth), each along the rows and then down the
// columns. The light is then added to the picture and not laid on it: it
// goes out as a colour brighter than white on a thin alpha, which is what a
// light over a picture is.

const TAPS: i32 = 14;

/// Less far light than this is none: where there is no more, no letter is
/// near enough for the close light to reach, and the pixel is not worked
/// out. Most of a frame has no letter near it, and three lit titles cost a
/// phone more than all the rest of a frame before this was asked.
const DARK: f32 = 0.0002;

fn weight(d: f32) -> f32 { return exp(-0.5 * d * d); }

/// The far blur's sigma, as a part of the frame's height.
fn far() -> f32 { return 0.052 * params.range / 50.0; }
fn close() -> f32 { return 0.0085 * params.range / 50.0; }

fn coverage(uv: vec2<f32>) -> f32 {
    let inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
    return textureSampleLevel(source, source_sampler, clamp(uv, vec2<f32>(0.0), vec2<f32>(1.0)), 0.0).a * inside;
}

fn along(uv: vec2<f32>, sigma: f32) -> vec4<f32> {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    var sum = 0.0;
    var total = 0.0;
    for (var i = -TAPS; i <= TAPS; i++) {
        let d = f32(i) / f32(TAPS) * 2.7;
        // two readings a tap, so thin strokes are not stepped over
        let w = weight(d);
        sum += w * (coverage(uv + vec2<f32>((d - 0.05) * sigma / ratio, 0.0)) + coverage(uv + vec2<f32>((d + 0.05) * sigma / ratio, 0.0)));
        total += 2.0 * w;
    }
    let a = sum / total;
    return vec4<f32>(a, a, a, 1.0);
}

/// How many taps each side the close blur takes: one every two pixels, which
/// the sampler averages into it, so every pixel is read once and none twice.
fn close_taps() -> i32 {
    return clamp(i32(ceil(close() * 2.7 * frame.size.y / 2.0)), 3, 28);
}

fn across(uv: vec2<f32>) -> vec4<f32> { return along(uv, far()); }
fn near_across(uv: vec2<f32>) -> vec4<f32> {
    if (down_at(uv).r < DARK) { return vec4<f32>(0.0, 0.0, 0.0, 1.0); }
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let reach = close() * 2.7;
    let taps = close_taps();
    var sum = 0.0;
    var total = 0.0;
    for (var i = -taps; i <= taps; i++) {
        let d = f32(i) / f32(taps);
        let w = weight(d * 2.7);
        sum += w * coverage(uv + vec2<f32>(d * reach / ratio, 0.0));
        total += w;
    }
    let a = sum / total;
    return vec4<f32>(a, a, a, 1.0);
}

fn down(uv: vec2<f32>) -> vec4<f32> {
    var sum = 0.0;
    var total = 0.0;
    for (var i = -TAPS; i <= TAPS; i++) {
        let d = f32(i) / f32(TAPS) * 2.7;
        let w = weight(d);
        sum += w * across_at(uv + vec2<f32>(0.0, d * far())).r;
        total += w;
    }
    let a = sum / total;
    return vec4<f32>(a, a, a, 1.0);
}

fn near_down(uv: vec2<f32>) -> vec4<f32> {
    if (down_at(uv).r < DARK) { return vec4<f32>(0.0, 0.0, 0.0, 1.0); }
    let reach = close() * 2.7;
    let taps = close_taps();
    var sum = 0.0;
    var total = 0.0;
    for (var i = -taps; i <= taps; i++) {
        let d = f32(i) / f32(taps);
        let w = weight(d * 2.7);
        sum += w * near_across_at(uv + vec2<f32>(0.0, d * reach)).r;
        total += w;
    }
    let a = sum / total;
    return vec4<f32>(a, a, a, 1.0);
}

fn lattice(p: vec2<f32>, seed: f32) -> f32 {
    let i = floor(p);
    let f = p - i;
    let u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i, seed), hash(i + vec2<f32>(1.0, 0.0), seed), u.x),
        mix(hash(i + vec2<f32>(0.0, 1.0), seed), hash(i + vec2<f32>(1.0, 1.0), seed), u.x), u.y);
}

/// Fire off the letters at `uv`: the ink below it, carried up and thinned
/// the higher it gets, torn by noise that climbs.
fn fire(uv: vec2<f32>) -> vec3<f32> {
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let t = frame.time;
    let w = vec2<f32>(uv.x * ratio, uv.y);
    let lean = (lattice(vec2<f32>(w.x * 9.0, w.y * 7.0 + t * 1.6), 5.0) - 0.5) * 0.030;
    let tall = 0.150 * (0.45 + 0.85 * lattice(vec2<f32>(w.x * 11.0, t * 2.2), 9.0));
    var heat = 0.0;
    for (var i = 0; i < 9; i++) {
        let k = (f32(i) + 0.5) / 9.0;
        heat += near_down_at(uv + vec2<f32>(lean * k / ratio, k * tall)).r * (1.0 - k);
    }
    heat = heat / 4.5;
    let tear = lattice(vec2<f32>(w.x * 26.0, w.y * 13.0 + t * 4.6), 21.0) * 0.6 + lattice(vec2<f32>(w.x * 55.0, w.y * 25.0 + t * 7.4), 23.0) * 0.4;
    let f = clamp((heat * 1.75 - tear * 0.80) * 1.35, 0.0, 1.0);
    return vec3<f32>(1.0, 0.27, 0.04) * f + vec3<f32>(0.45, 0.42, 0.20) * pow(f, 3.0);
}

/// The letters' light drawn out from a lamp behind the middle of the frame,
/// broken into shafts. Nothing is worked out while there are none.
fn shafts(uv: vec2<f32>) -> vec4<f32> {
    if (params.rays < 0.5) { return vec4<f32>(0.0, 0.0, 0.0, 1.0); }
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let lamp = vec2<f32>(0.5, 0.52);
    let way = (lamp - uv) * 0.62;
    var sum = 0.0;
    var total = 0.0;
    for (var i = 0; i < 30; i++) {
        let k = (f32(i) + 0.5) / 30.0;
        let g = pow(1.0 - k, 1.4);
        sum += near_down_at(uv + way * k).r * g;
        total += g;
    }
    let a = atan2((uv.y - lamp.y), (uv.x - lamp.x) * ratio);
    let comb = 0.45 + 0.55 * lattice(vec2<f32>(a * 13.0, frame.time * 0.8), 33.0) + 0.35 * (lattice(vec2<f32>(a * 41.0, frame.time * 1.3), 35.0) - 0.5);
    let l = sum / total * comb;
    return vec4<f32>(l, l, l, 1.0);
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let wide = down_at(uv).r;
    let shaft = shafts_at(uv).r;
    if (wide < DARK && shaft < 0.002 && textureSampleLevel(source, source_sampler, uv, 0.0).a < 0.0005) { return vec4<f32>(0.0); }
    let c = sample(uv);
    let tight = near_down_at(uv).r;
    let t = frame.time;
    let strike = exp(-fract((t - params.start) * params.bpm / 60.0 + 0.01) * 60.0 / params.bpm * 8.0) * params.pulse / 100.0;
    let flicker = 0.94 + 0.05 * sin(t * 45.6) + 0.03 * sin(t * 27.1);
    let power = params.strength / 50.0 * params.color.a * (flicker + strike);
    var light = params.color.rgb * (tight * 0.20 + wide * 0.55) * power;
    if (params.flame > 0.5) { light += fire(uv) * (1.0 - 0.75 * c.a) * params.flame / 50.0 * (0.85 + 0.6 * strike); }
    if (params.rays > 0.5) {
        let landing = 0.42 + 1.25 * exp(-frame.clip_time * 3.2) * smoothstep(0.0, 0.10, frame.clip_time) + 0.5 * strike;
        light += mix(params.color.rgb, vec3<f32>(1.0, 0.86, 0.62), 0.35) * shaft * 2.3 * landing * params.rays / 100.0 * (1.0 - c.a);
    }
    // the letters burn with their own light
    let core = c.rgb + light;
    // round them: the picture held down a little, and the light added to it
    let held = clamp(mix(wide, tight, 0.35) * 1.15, 0.0, 1.0) * params.shade / 100.0;
    let floor_level = vec3<f32>(0.10);
    let added = max(from_display(floor_level + light) - from_display(floor_level), vec3<f32>(0.0));
    let around = max(held, clamp(max(light.r, max(light.g, light.b)) * 0.45, 0.0, 0.5));
    let a = c.a + around * (1.0 - c.a);
    if (a < 0.0005) { return vec4<f32>(c.rgb, 0.0); }
    let lit = from_display(core) * c.a + added * (1.0 - c.a);
    return vec4<f32>(to_display(lit / a), a);
}

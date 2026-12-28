struct Params { zoom: f32, blur: f32, vertical: f32, jolt: f32 }

// Cut Punch: written for Exynos (AGPL-3.0-or-later).
// Every layer it starts with is a cut that lands: a punch in, a whip of blur, a jolt.

fn shot(uv: vec2<f32>) -> vec4<f32> {
    let w = uv - 2.0 * floor(uv / 2.0);
    return sample(vec2<f32>(1.0) - abs(vec2<f32>(1.0) - w));
}

fn effect(uv: vec2<f32>) -> vec4<f32> {
    let age = frame.clip_time;
    let left = select(9.0, frame.clip_length - age, frame.clip_length > 0.0);
    // the punch: thrown in and settled within five frames
    let k = clamp(1.0 - age / 0.2, 0.0, 1.0);
    let s = 1.0 + 0.29 * params.zoom / 100.0 * k * k;
    let q = clamp(1.0 - age / 0.4, 0.0, 1.0) * params.jolt / 100.0;
    let tick = floor(frame.time * 24.0);
    let jolt = vec2<f32>(sin(tick * 2.6) * 0.0136, cos(tick * 3.7) * 0.0186) * q;
    let at = vec2<f32>(0.5) + (uv - vec2<f32>(0.5)) / s + jolt;
    // the whip: into the cut for two frames, out of it for three
    var reach = 0.057 * clamp(1.0 - age / 0.13, 0.0, 1.0);
    if (left < 0.09) { reach = max(reach, 0.036); }
    reach *= params.blur / 60.0;
    if (reach < 0.0008) { return shot(at); }
    let ratio = frame.size.x / max(frame.size.y, 1.0);
    let way = select(vec2<f32>(1.0, 0.0), vec2<f32>(0.0, ratio), params.vertical > 0.5) * reach;
    var c = vec4<f32>(0.0);
    for (var i = 0; i < 20; i++) { c += shot(at + way * ((f32(i) + 0.5) / 20.0 - 0.5)); }
    return c / 20.0;
}

// Diamond Cut: original transition written for Exynos (AGPL-3.0-or-later).
// Seen through a cut stone: the facets turn, throw the shots about, and settle on the next.

/// The cut's picture at `uv`, mirrored past its edges: the outgoing one
/// until `m` says the incoming.
fn shot(uv: vec2<f32>, m: f32) -> vec3<f32> {
    let w = uv - 2.0 * floor(uv / 2.0);
    let q = vec2<f32>(1.0) - abs(vec2<f32>(1.0) - w);
    if (m <= 0.0) { return to_display(from_at(q).rgb); }
    if (m >= 1.0) { return to_display(to_at(q).rgb); }
    return to_display(mix(from_at(q).rgb, to_at(q).rgb, m));
}

/// Red ahead of blue along a blur, the sum still white.
fn fringe(j: f32) -> vec3<f32> { return vec3<f32>(1.6 - 1.2 * j, 1.0, 0.4 + 1.2 * j); }

/// How hard the cut is hitting: nothing at its ends, all of it at the join.
fn hit(p: f32) -> f32 { return 1.0 - abs(2.0 * p - 1.0); }

fn out(c: vec3<f32>) -> vec4<f32> { return vec4<f32>(from_display(max(c, vec3<f32>(0.0))), 1.0); }

const EMBER: vec3<f32> = vec3<f32>(1.0, 0.56, 0.20);
const PAPER: vec3<f32> = vec3<f32>(1.0, 0.91, 0.72);

fn transition(uv: vec2<f32>, p: f32) -> vec4<f32> {
    let ratio = frame.size.x / frame.size.y;
    let e = smoothstep(0.0, 0.5, p) * smoothstep(1.0, 0.5, p) * 1.0;
    let c0 = (uv - vec2<f32>(0.5)) * vec2<f32>(ratio, 1.0);
    let turn = p * 2.2;
    let r = length(c0);
    let a = atan2(c0.y, c0.x) + turn;
    let slice = 3.14159265 / 8.0;
    let sector = floor(a / slice);
    let ring = floor(r * 5.0 - p * 2.0 + 0.5 * abs(fract(a / slice) - 0.5));
    let id = vec2<f32>(sector, ring);
    let lean = vec2<f32>(hash(id, 3.0), hash(id, 4.0)) - 0.5;
    let m = smoothstep(0.38, 0.62, p + 0.18 * (hash(id, 6.0) - 0.5));
    var c = vec3<f32>(0.0);
    for (var i = 0; i < 6; i++) {
        let j = (f32(i) + 0.5) / 6.0;
        c += shot(uv + lean * e * (0.34 + 0.09 * j), m) * fringe(j);
    }
    c = c / 6.0;
    // each face catches the light as it turns past it
    let face = pow(hash(id + vec2<f32>(floor(p * 9.0), 0.0), 8.0), 6.0);
    let u = abs(fract(a / slice) - 0.5) * 2.0;
    let seam = smoothstep(0.965, 1.0, u) + smoothstep(0.06, 0.0, abs(fract(r * 5.0 - p * 2.0 + 0.25 * u) - 0.5) * 0.9 + 0.45) ;
    c += PAPER * e * (0.65 * face + 0.35 * seam);
    return out(c);
}

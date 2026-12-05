// SPDX-License-Identifier: AGPL-3.0-or-later
//! Draws packaged transitions through the real compositor, for looking at.
//! `transition_sheet FROM.rgba TO.rgba WIDTH HEIGHT OUT.rgba STEPS ID...`
//! writes STEPS frames per id, one after the other, as raw RGBA.
use std::collections::BTreeMap;

use concat_core::frame::Frame;
use concat_effects::Catalogue;
use concat_render::{Compositor, WgpuCompositor};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let (w, h): (u32, u32) = (a[3].parse().unwrap(), a[4].parse().unwrap());
    let steps: u32 = a[6].parse().unwrap();
    let from = Frame::from_rgba(w, h, std::fs::read(&a[1]).unwrap()).expect("from");
    let to = Frame::from_rgba(w, h, std::fs::read(&a[2]).unwrap()).expect("to");
    let catalogue = Catalogue::builtin();
    let mut gpu = WgpuCompositor::new().expect("no adapter");
    let mut out = Vec::new();
    let timing = std::env::var("TIMING").is_ok();
    for id in &a[7..] {
        let started = std::time::Instant::now();
        for s in 0..steps {
            let p = f64::from(s) / f64::from(steps - 1);
            let pass = catalogue.transition_pass(id, &BTreeMap::new(), p).expect(id);
            match gpu.combine(w, h, 0.0, &from, &to, &pass) {
                Some(frame) => out.extend_from_slice(frame.pixels()),
                None => {
                    eprintln!("no frame for {id} at {p}");
                    out.extend(std::iter::repeat_n(255u8, (w * h * 4) as usize));
                }
            }
        }
        if timing {
            println!("{id} {:.1} ms/frame", started.elapsed().as_secs_f64() * 1000.0 / f64::from(steps));
        }
    }
    std::fs::write(&a[5], out).unwrap();
}

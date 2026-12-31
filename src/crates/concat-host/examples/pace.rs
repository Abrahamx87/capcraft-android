// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 CapCraft contributors

//! Plays a project in real time as the app does, decoding only, and says how
//! many frames came late and how long the picture stood still:
//!
//! ```text
//! cargo run --release -p concat-host --features gpu --example pace -- FOLDER FROM SECONDS plain|proxies [paused]
//! ```
//!
//! `proxies` writes the playback copies meanwhile, as a project just opened
//! does; `paused` rests on the first frame before playing, as the editor does.
//! The document's `@PROYECTO@` must be the folder's real path.
use concat_host::{
    preview::{FrameSpec, Monitor},
    session::Session,
};
use std::{
    sync::Arc,
    time::{Duration, Instant},
};
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let (from, len, proxies): (f64, f64, bool) = (
        a[2].parse().unwrap(),
        a[3].parse().unwrap(),
        a[4] == "proxies",
    );
    let session = Session::open(
        &a[1],
        concat_project::DocumentSettings {
            name: "x".into(),
            width: 1080,
            height: 1920,
            rate_num: 60,
            rate_den: 1,
            canvas: [0, 0, 0, 255],
        },
    )
    .expect("opens");
    let clips = Arc::new(session.flattened_clips());
    let video = session.video();
    let settings = session.settings();
    eprintln!(
        "{} clips, {:?}",
        clips.len(),
        (settings.rate_num, settings.rate_den)
    );
    let monitor = Monitor::new();
    if proxies {
        for m in &session.project().media {
            if let (Some(w), Some(h)) = (m.width, m.height) {
                if m.kind == concat_project::model::MediaKind::Video {
                    concat_host::proxy::ensure(
                        std::path::Path::new(session.path()),
                        &m.path,
                        w,
                        h,
                        None,
                        false,
                    );
                }
            }
        }
    }
    let fps = f64::from(video.rate_num as i32) / f64::from(video.rate_den as i32);
    let canvas = settings.canvas;
    let spec = move |time: f64| FrameSpec {
        time,
        width: 470,
        height: 836,
        moving: true,
        proxy: true,
        scrub: false,
        color_space: Default::default(),
        canvas,
    };
    if a.get(5).is_some() {
        // paused there a second first, as the app is before a play
        let _ = monitor.frame_sources(
            Arc::clone(&clips),
            &settings,
            FrameSpec {
                proxy: false,
                moving: false,
                ..spec(from)
            },
        );
        monitor.prefetch(
            Arc::clone(&clips),
            &settings,
            spec(from),
            concat_media::prefetch::AHEAD,
        );
        monitor.forget_early();
        std::thread::sleep(Duration::from_millis(1500));
    }
    let (mut waits, mut shown, mut skipped) = (Vec::new(), 0u32, 0i64);
    let start = Instant::now();
    let mut last = -1i64;
    let total = (len * fps) as i64;
    let mut freeze = (0f64, 0f64);
    let mut prev = 0f64;
    loop {
        let now = (start.elapsed().as_secs_f64() * fps) as i64;
        let next = (last + 1).max(now);
        if next >= total {
            break;
        }
        // like the app: at most four frames ahead of the clock
        if next > now + 4 {
            std::thread::sleep(Duration::from_millis(2));
            continue;
        }
        if last >= 0 {
            skipped += next - last - 1;
        }
        let t = from + next as f64 / fps;
        let began = Instant::now();
        concat_host::scheduler().mark_playing();
        let got = monitor.frame_sources(Arc::clone(&clips), &settings, spec(t));
        let ms = began.elapsed().as_secs_f64() * 1e3;
        if let Err(e) = got {
            eprintln!("{t:.2}: {e}");
        }
        waits.push((ms, t));
        shown += 1;
        last = next;
        let at = start.elapsed().as_secs_f64();
        if shown > 1 && at - prev > freeze.0 {
            freeze = (at - prev, t);
        }
        prev = at;
        let (m, c, s2) = (monitor.clone(), Arc::clone(&clips), settings.clone());
        std::thread::spawn(move || m.prefetch(c, &s2, spec(t), concat_media::prefetch::AHEAD));
        std::thread::sleep(Duration::from_millis(4)); // the drawing
    }
    waits.sort_by(|a, b| b.0.total_cmp(&a.0));
    let over = |x: f64| waits.iter().filter(|w| w.0 > x).count();
    println!(
        "{shown} of {total} frames, {skipped} skipped; waits over 16 ms: {}, over 50: {}, over 100: {}; total {:.0} ms; longest freeze {:.0} ms at {:.2}",
        over(16.0),
        over(50.0),
        over(100.0),
        waits.iter().map(|w| w.0).sum::<f64>(),
        freeze.0 * 1e3,
        freeze.1
    );
    println!(
        "worst: {:?}",
        waits
            .iter()
            .take(8)
            .map(|w| format!("{:.0}ms@{:.2}", w.0, w.1))
            .collect::<Vec<_>>()
    );
    if proxies {
        // Held while it played; now they must go on by themselves.
        let written = || {
            std::fs::read_dir(std::path::Path::new(session.path()).join("cache/proxy")).map_or(
                0,
                |dir| {
                    dir.flatten()
                        .filter(|file| !file.file_name().to_string_lossy().contains(".part"))
                        .count()
                },
            )
        };
        let at_once = written();
        std::thread::sleep(Duration::from_secs(20));
        println!(
            "copies written: {at_once} during the play, {} twenty seconds on",
            written()
        );
    }
}

// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 CapCraft contributors

//! Each video's scrub copy, read while the playhead is dragged: written in
//! the background into the project's cache, one at a time, from the moment
//! the video is added or the project opens. Playback and the playhead at
//! rest read the files themselves. See `concat_host::scrub`.

use std::collections::HashSet;
use std::path::Path;

use concat_host::session::Session;
use concat_project::model::MediaKind;

/// One video a copy is made from: its path, size, the range it is read as
/// and whether it is HDR.
struct Video {
    path: String,
    width: u32,
    height: u32,
    range: Option<concat_media::ColorRange>,
    hdr: bool,
}

/// The project's videos, every one, by id.
fn videos(session: &Session) -> Vec<(String, Video)> {
    session
        .project()
        .media
        .iter()
        .filter(|item| item.kind == MediaKind::Video && !item.placeholder)
        .filter_map(|item| {
            Some((
                item.id.clone(),
                Video {
                    path: item.path.clone(),
                    width: item.width?,
                    height: item.height?,
                    range: item.color_range.map(concat_export::engine_range),
                    hdr: item.color_space.is_hdr(),
                },
            ))
        })
        .collect()
}

/// Queues the copy of every video not in `seen`, then adds it there. A
/// copy already written is adopted at once.
pub(crate) fn see_to(session: &Session, seen: &mut HashSet<String>) {
    let project = Path::new(session.path());
    for (id, video) in videos(session) {
        if seen.insert(id) {
            concat_host::scrub::ensure(
                project,
                &video.path,
                video.width,
                video.height,
                video.range,
                video.hdr,
            );
            // And the copy playback reads, a larger one written once behind it:
            // the originals are full-HD HEVC at 60 frames a second, which a phone
            // does not decode in step with the clock, least of all two at a time
            // across a transition. It was never asked for here, so playback read
            // the files themselves and the preview stuttered.
            concat_host::proxy::ensure(
                project,
                &video.path,
                video.width,
                video.height,
                video.range,
                video.hdr,
            );
        }
    }
}

/// Removes the copies of media no longer in the project, or read as a
/// range they no longer are: nothing else clears them.
pub(crate) fn sweep(session: &Session) {
    let project = Path::new(session.path());
    let keep: HashSet<_> = videos(session)
        .iter()
        .filter_map(|(_, video)| concat_host::scrub::path_for(project, &video.path, video.range))
        .collect();
    let swept = concat_host::scrub::sweep(project, &keep);
    // The playback copies too, an HDR file's under its own name.
    let proxies: HashSet<_> = videos(session)
        .iter()
        .flat_map(|(_, video)| {
            [true, false].into_iter().filter_map(move |hdr| {
                concat_host::proxy::path_for(project, &video.path, video.range, hdr)
            })
        })
        .collect();
    let old = concat_host::proxy::sweep(project, &proxies);
    if old > 0 {
        log::info!("{old} stale playback copies swept from {}", project.display());
    }
    if swept > 0 {
        log::info!(
            "{swept} stale scrub copies swept from {}",
            project.display()
        );
    }
}

/// A video of a project and the light playback copy Exynos already wrote of it.
#[derive(Debug, Clone, uniffi::Record)]
pub struct PlaybackCopy {
    /// The video's file name, as it sits in the project's media folder.
    pub file_name: String,
    /// Where its copy is (H.264, long side 960 or more): what a browser plays.
    pub copy_path: String,
}

/// The playback copies of the videos of the project at `project_dir`, those
/// written already, read from its document with no session open: what «Subir
/// a la nube» sends along so Exynos Web can play videos a browser cannot
/// (HEVC from a phone, which Chrome on Linux does not decode).
#[uniffi::export]
pub fn playback_copies(project_dir: String) -> Vec<PlaybackCopy> {
    let project = Path::new(&project_dir);
    let Ok(text) = std::fs::read_to_string(project.join("concat.json")) else {
        return Vec::new();
    };
    let Some(doc) = serde_json::from_str(&text).ok().and_then(|v| concat_project::doc::from_document(&v)) else {
        return Vec::new();
    };
    doc.media
        .iter()
        .filter(|item| item.kind == MediaKind::Video && !item.placeholder)
        .filter_map(|item| {
            let range = item.color_range.map(concat_export::engine_range);
            let copy = concat_host::proxy::existing(project, &item.path, range)?;
            Some(PlaybackCopy {
                file_name: Path::new(&item.path).file_name()?.to_string_lossy().into_owned(),
                copy_path: copy.to_string_lossy().into_owned(),
            })
        })
        .collect()
}

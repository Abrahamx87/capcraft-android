// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 CapCraft contributors

//! Linkage: what sits over a main-track clip - a title, a sticker, an
//! effect or filter layer, an overlay, the clip's own extracted sound -
//! follows that clip when an edit moves it along the main track (a clip
//! before it deleted, trimmed, sped up, or the clips reordered).
//!
//! Every edit goes through [`MobileSession::apply_all`]: before it, each
//! follower is tied to the main clip under its start; after it, a follower
//! the edit did not move itself goes as far as its main clip went. On by
//! default; the timeline keeps it switched off, and the main clips whose
//! followers stay put, under `capcraftLinkage`.

use std::collections::{HashMap, HashSet};
use std::sync::atomic::{AtomicBool, Ordering};

use concat_project::commands::ClipMove;
use concat_project::model::{Clip, ClipKind, Timeline};
use concat_project::placement::TOUCH;
use serde_json::Value;

use crate::lanes;

/// Where the timeline keeps the switch (`"off": true`) and the main clips
/// whose followers stay put (`"unlinked": [ids]`).
pub const LINKAGE: &str = "capcraftLinkage";

/// The switch, the same for every project, as the app last set it.
static ON: AtomicBool = AtomicBool::new(true);

/// Switches linkage on or off for every project (the app keeps the choice).
#[uniffi::export]
pub fn set_linkage(on: bool) {
    ON.store(on, Ordering::Relaxed);
}

/// Whether linkage is on.
#[uniffi::export]
pub fn linkage_on() -> bool {
    ON.load(Ordering::Relaxed)
}

/// The main clips and their followers as they stood before an edit.
pub(crate) struct Before {
    /// Each main clip's start, seconds.
    owners: HashMap<String, f64>,
    /// Each follower: its id, its main clip's, and its start.
    followers: Vec<(String, String, f64)>,
}

/// Whether a clip off the main track goes with the main clip under it: all
/// but sound, which goes only when it was pulled out of a video.
fn follows(clip: &Clip) -> bool {
    clip.kind != ClipKind::Audio || clip.detached_from.is_some()
}

/// The followers of `timeline`'s main clips, or None with linkage off.
pub(crate) fn before(timeline: &Timeline) -> Option<Before> {
    if !linkage_on() {
        return None;
    }
    let settings = timeline.extra.get(LINKAGE);
    if settings.and_then(|s| s.get("off")).and_then(Value::as_bool) == Some(true) {
        return None;
    }
    let unlinked: HashSet<&str> = settings
        .and_then(|s| s.get("unlinked"))
        .and_then(Value::as_array)
        .map(|ids| ids.iter().filter_map(Value::as_str).collect())
        .unwrap_or_default();
    let main = timeline.tracks.first()?;
    let mains: Vec<&Clip> = timeline
        .clips
        .iter()
        .map(|clip| clip.as_ref())
        .filter(|clip| clip.track_id == main.id)
        .collect();
    if mains.is_empty() {
        return None;
    }
    let owners = mains
        .iter()
        .map(|clip| (clip.id.clone(), clip.start))
        .collect();
    let followers = timeline
        .clips
        .iter()
        .filter(|clip| clip.track_id != main.id && follows(clip))
        .filter_map(|clip| {
            let owner = mains.iter().find(|owner| {
                clip.start >= owner.start - 1e-6 && clip.start < owner.start + owner.duration - 1e-6
            })?;
            (!unlinked.contains(owner.id.as_str()))
                .then(|| (clip.id.clone(), owner.id.clone(), clip.start))
        })
        .collect();
    Some(Before { owners, followers })
}

/// How far a main clip may have gone, and how far two clips may run into each
/// other, without it meaning anything: closing the main track up nudges its
/// clips by rounding, a few millionths of a second. Following those pushed
/// titles into the ones they touch.
const HAIR: f64 = 2e-3;

/// Where the followers go after an edit.
#[derive(Default)]
pub(crate) struct Following {
    /// The moves. A track id of [`Following::lanes`] stands for a lane that
    /// is still to be made.
    pub moves: Vec<ClipMove>,
    /// The lanes to make: the stand-in id, and the lane it goes just above.
    pub lanes: Vec<(String, String)>,
}

/// What each lane holds while the followers are being placed.
type Held = HashMap<String, Vec<(f64, f64)>>;

/// `start` on `lane`, or a hair later where the clip before it runs into it;
/// None when something is there. What this lets through the project's own
/// rule lets through too, which would otherwise move every follower to the
/// first gap that holds them all.
fn fits(held: &Held, lane: &str, start: f64, duration: f64) -> Option<f64> {
    let Some(spans) = held.get(lane) else {
        return Some(start);
    };
    let mut at = start;
    for (_, end) in spans {
        if *end > at && *end - at <= HAIR {
            at = *end;
        }
    }
    let over = |&(from, to): &(f64, f64)| at < to - TOUCH && from < at + duration - TOUCH;
    (!spans.iter().any(over)).then_some(at)
}

/// The moves that carry the followers along after an edit: each by as far
/// as its main clip went, on its own lane when there is room there, else
/// on a free lane of its kind, else on a new one. Each is placed by itself:
/// one without room never takes the others with it. A follower the edit
/// moved itself, or whose main clip is gone, stays where it is.
pub(crate) fn follow(before: &Before, after: &Timeline) -> Following {
    let Some(main) = after.tracks.first() else {
        return Following::default();
    };
    let clips: HashMap<&str, &Clip> = after
        .clips
        .iter()
        .map(|clip| (clip.id.as_str(), clip.as_ref()))
        .collect();
    let mut wanted: Vec<(&Clip, f64)> = Vec::new();
    for (id, owner, start) in &before.followers {
        let (Some(old), Some(now)) = (
            before.owners.get(owner),
            clips
                .get(owner.as_str())
                .filter(|clip| clip.track_id == main.id),
        ) else {
            continue;
        };
        let shift = now.start - old;
        if shift.abs() < HAIR {
            continue;
        }
        let Some(clip) = clips.get(id.as_str()) else {
            continue;
        };
        if (clip.start - start).abs() > 1e-6 {
            continue;
        }
        wanted.push((clip, (start + shift).max(0.0)));
    }
    if wanted.is_empty() {
        return Following::default();
    }
    wanted.sort_by(|a, b| a.1.total_cmp(&b.1));

    let moving: HashSet<&str> = wanted.iter().map(|(clip, _)| clip.id.as_str()).collect();
    let mut held = Held::new();
    for clip in &after.clips {
        if !moving.contains(clip.id.as_str()) {
            held.entry(clip.track_id.clone())
                .or_default()
                .push((clip.start, clip.start + clip.duration));
        }
    }
    // what each lane is for, so a title only borrows a lane of titles
    let roles: HashMap<&str, (lanes::RowKind, bool)> = after
        .tracks
        .iter()
        .enumerate()
        .skip(1)
        .filter_map(|(index, track)| {
            let role = lanes::role(after, index)?;
            Some((track.id.as_str(), (role, lanes::reaches_all(after, index))))
        })
        .collect();

    let mut following = Following::default();
    for (clip, target) in wanted {
        let own = clip.track_id.as_str();
        let mut found = fits(&held, own, target, clip.duration).map(|at| (own.to_owned(), at));
        if found.is_none() {
            found = after
                .tracks
                .iter()
                .skip(1)
                .filter(|track| track.id != own && roles.get(track.id.as_str()) == roles.get(own))
                .find_map(|track| {
                    let at = fits(&held, &track.id, target, clip.duration)?;
                    Some((track.id.clone(), at))
                });
        }
        if found.is_none() {
            found = following
                .lanes
                .iter()
                .filter(|(_, over)| roles.get(over.as_str()) == roles.get(own))
                .find_map(|(lane, _)| {
                    let at = fits(&held, lane, target, clip.duration)?;
                    Some((lane.clone(), at))
                });
        }
        let (lane, at) = found.unwrap_or_else(|| {
            let lane = format!("capcraft-new-lane-{}", following.lanes.len());
            following.lanes.push((lane.clone(), own.to_owned()));
            (lane, target)
        });
        held.entry(lane.clone())
            .or_default()
            .push((at, at + clip.duration));
        following.moves.push(ClipMove {
            clip_id: clip.id.clone(),
            start: at,
            track_id: lane,
        });
    }
    following
}

#[cfg(test)]
mod tests {
    use super::*;
    use concat_project::model::Track;
    use std::sync::Arc;

    fn clip(id: &str, track: &str, kind: ClipKind, start: f64, duration: f64) -> Arc<Clip> {
        Arc::new(Clip {
            id: id.to_owned(),
            track_id: track.to_owned(),
            kind,
            start,
            duration,
            ..Clip::default()
        })
    }

    fn timeline(clips: Vec<Arc<Clip>>) -> Timeline {
        let mut timeline = Timeline::default();
        for id in ["main", "text", "music"] {
            timeline.tracks.push(Track {
                id: id.to_owned(),
                visible: true,
                muted: false,
                extra: Default::default(),
            });
        }
        timeline.clips = clips;
        timeline
    }

    #[test]
    fn a_title_goes_with_its_clip_and_music_stays() {
        let before_edit = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 4.0),
            clip("b", "main", ClipKind::Video, 4.0, 4.0),
            clip("t", "text", ClipKind::Text, 5.0, 2.0),
            clip("m", "music", ClipKind::Audio, 5.0, 2.0),
        ]);
        let tied = before(&before_edit).expect("on");
        // the first clip deleted, the second closed up to zero
        let after_edit = timeline(vec![
            clip("b", "main", ClipKind::Video, 0.0, 4.0),
            clip("t", "text", ClipKind::Text, 5.0, 2.0),
            clip("m", "music", ClipKind::Audio, 5.0, 2.0),
        ]);
        let moves = follow(&tied, &after_edit).moves;
        assert_eq!(moves.len(), 1);
        assert_eq!(moves[0].clip_id, "t");
        assert!((moves[0].start - 1.0).abs() < 1e-9);
    }

    #[test]
    fn switched_off_or_unlinked_nothing_follows() {
        let mut edit = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 4.0),
            clip("t", "text", ClipKind::Text, 1.0, 2.0),
        ]);
        edit.extra
            .insert(LINKAGE.to_owned(), serde_json::json!({"off": true}));
        assert!(before(&edit).is_none());
        edit.extra
            .insert(LINKAGE.to_owned(), serde_json::json!({"unlinked": ["a"]}));
        assert!(before(&edit).expect("on").followers.is_empty());
    }

    #[test]
    fn what_the_edit_moved_itself_is_left_alone() {
        let before_edit = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 4.0),
            clip("b", "main", ClipKind::Video, 4.0, 4.0),
            clip("t", "text", ClipKind::Text, 5.0, 2.0),
        ]);
        let tied = before(&before_edit).expect("on");
        let after_edit = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 2.0),
            clip("b", "main", ClipKind::Video, 2.0, 4.0),
            clip("t", "text", ClipKind::Text, 9.0, 2.0),
        ]);
        assert!(follow(&tied, &after_edit).moves.is_empty());
    }

    /// The main track closing up moves its clips by rounding. That is no
    /// move, and one follower without room sends nobody else away.
    #[test]
    fn a_hair_is_no_move_and_one_without_room_goes_alone() {
        let before_edit = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 4.0),
            clip("b", "main", ClipKind::Video, 4.0, 4.0),
            clip("t", "text", ClipKind::Text, 1.0, 3.0),
            clip("u", "text", ClipKind::Text, 4.0, 2.0),
        ]);
        let tied = before(&before_edit).expect("on");
        let nudged = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 4.0),
            clip("b", "main", ClipKind::Video, 3.999_998, 4.0),
            clip("t", "text", ClipKind::Text, 1.0, 3.0),
            clip("u", "text", ClipKind::Text, 4.0, 2.0),
        ]);
        assert!(follow(&tied, &nudged).moves.is_empty());
        // the second clip a second earlier: its title lands on the first's
        let closer = timeline(vec![
            clip("a", "main", ClipKind::Video, 0.0, 3.0),
            clip("b", "main", ClipKind::Video, 3.0, 4.0),
            clip("t", "text", ClipKind::Text, 1.0, 3.0),
            clip("u", "text", ClipKind::Text, 4.0, 2.0),
        ]);
        let following = follow(&tied, &closer);
        assert_eq!(following.moves.len(), 1);
        assert!((following.moves[0].start - 3.0).abs() < 1e-9);
        assert_eq!(following.lanes.len(), 1);
        assert_eq!(following.lanes[0].1, "text");
    }
}

//! Several clips moved, scaled and turned as one, as the preview does when
//! more than one title is chosen.

use concat_project::Command;

use crate::MobileError;
use crate::session::{MobileSession, TimelineView};

/// How small and how large a clip may be scaled, as the single-clip gesture keeps.
const SCALE: (f64, f64) = (0.05, 8.0);

/// Degrees kept in (-180, 180].
fn wrapped(degrees: f64) -> f64 {
    let mut turned = degrees % 360.0;
    if turned > 180.0 {
        turned -= 360.0;
    }
    if turned <= -180.0 {
        turned += 360.0;
    }
    turned
}

#[uniffi::export]
impl MobileSession {
    /// Moves the clips together by (`pan_x`, `pan_y`), as fractions of the
    /// frame, then scales them by `zoom` and turns them by `turn` clockwise
    /// degrees about their common middle, so what they spell keeps its
    /// arrangement. Each call is one more step of the same undo step.
    pub fn transform_clips(
        &self,
        ids: Vec<String>,
        pan_x: f64,
        pan_y: f64,
        zoom: f64,
        turn: f64,
    ) -> Result<TimelineView, MobileError> {
        let mut state = self.lock();
        let (frame_w, frame_h) = {
            let settings = state.session.settings();
            (f64::from(settings.width), f64::from(settings.height))
        };
        let poses: Vec<(String, f64, f64, f64, f64)> = {
            let timeline = state.session.project().active();
            ids.iter()
                .filter_map(|id| timeline.clips.iter().find(|clip| &clip.id == id))
                .map(|clip| {
                    (
                        clip.id.clone(),
                        clip.offset_x,
                        clip.offset_y,
                        clip.scale,
                        clip.rotation,
                    )
                })
                .collect()
        };
        if poses.is_empty() || !(zoom.is_finite() && zoom > 0.0) {
            return Ok(Self::changed(&mut state, None));
        }
        let count = poses.len() as f64;
        let middle_x = poses.iter().map(|pose| pose.1).sum::<f64>() / count;
        let middle_y = poses.iter().map(|pose| pose.2).sum::<f64>() / count;
        let (sin, cos) = turn.to_radians().sin_cos();
        let commands: Vec<Command> = poses
            .into_iter()
            .map(|(clip_id, offset_x, offset_y, scale, rotation)| {
                // turned in the frame's pixels, so the turn does not squash it
                let across = (offset_x - middle_x) * frame_w;
                let down = (offset_y - middle_y) * frame_h;
                let (turned_x, turned_y) = (across * cos - down * sin, across * sin + down * cos);
                Command::SetClipTransform {
                    clip_id,
                    scale: Some((scale * zoom).clamp(SCALE.0, SCALE.1)),
                    offset_x: Some((middle_x + pan_x + zoom * turned_x / frame_w).clamp(-3.0, 3.0)),
                    offset_y: Some((middle_y + pan_y + zoom * turned_y / frame_h).clamp(-3.0, 3.0)),
                    rotation: Some(wrapped(rotation + turn)),
                    stretch_x: None,
                    stretch_y: None,
                }
            })
            .collect();
        Self::apply_all(&mut state, commands, Some("group-transform"))?;
        Ok(Self::changed(&mut state, None))
    }
}

#[cfg(test)]
mod tests {
    use super::wrapped;

    #[test]
    fn a_turn_stays_within_half_a_circle() {
        assert_eq!(wrapped(190.0), -170.0);
        assert_eq!(wrapped(-180.0), 180.0);
        assert_eq!(wrapped(45.0), 45.0);
    }
}

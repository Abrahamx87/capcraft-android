// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Jareer Abdullah and Concat contributors

//! Reading the export's footage ahead of its drawing.
//!
//! After `ahead.rs` in Concat 0.2.15 (https://github.com/jub0t/Concat),
//! cut down to what this engine needs.
//!
//! A paced clip's decoder used to be pulled on the drawing thread, layer
//! after layer: a frame was read, then drawn, then the next one read, so
//! the GPU sat idle while the footage was read and the decoders of two
//! layers took turns. Here each paced clip has a [`Feed`]: its decoder on a
//! thread of its own, a few frames ahead in a bounded queue. What comes out
//! is what the drawing thread's own decoder gave, frame for frame.
//!
//! A still - a photo, a title, a shape - is one picture for as long as its
//! clip lasts. It used to be converted again for every output frame, and
//! each copy was a new picture to the GPU, uploaded again. Its feed reads
//! it to its end once and goes on handing out the same [`Arc`], which the
//! compositor knows by its id and does not upload twice.

use std::collections::HashMap;
use std::path::PathBuf;
use std::sync::Arc;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::mpsc::{Receiver, sync_channel};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

use concat_core::frame::Frame;
use concat_core::timeline::ClipId;
use concat_media::{DecodeOptions, Decoder, FrameSource};

/// How much decoded picture one feed may hold waiting, in bytes: a few
/// 1080p frames, or one 4K frame. The one being decoded is on top.
const QUEUED_BYTES: usize = 48 << 20;

/// Frames a feed holds at most, whatever their size.
const QUEUED_MOST: usize = 4;

/// How one paced clip is read.
pub(crate) struct Reading {
    pub(crate) media: PathBuf,
    pub(crate) options: DecodeOptions,
    /// Bytes a decoded frame takes, which says how many may wait.
    pub(crate) bytes: usize,
    /// A still, whose last picture stands until its clip ends. Opened
    /// without looping: the feed does the holding.
    pub(crate) still: bool,
}

/// One clip, decoded on its own thread.
struct Feed {
    frames: Option<Receiver<Result<Option<Frame>, String>>>,
    thread: Option<JoinHandle<()>>,
    still: bool,
    /// A still's last picture, handed out again once its file has run out.
    held: Option<Arc<Frame>>,
}

impl Feed {
    /// Starts reading, adding the time spent decoding to `busy`.
    fn open(reading: Reading, busy: Arc<AtomicU64>) -> Result<Self, String> {
        let Reading {
            media,
            options,
            bytes,
            still,
        } = reading;
        let depth = (QUEUED_BYTES / bytes.max(1)).clamp(1, QUEUED_MOST);
        let (sender, frames) = sync_channel(depth);
        let named = media.display().to_string();
        let thread = std::thread::Builder::new()
            .name("export-reader".to_owned())
            .spawn(move || {
                let mut decoder = match Decoder::open(&media, &options) {
                    Ok(decoder) => decoder,
                    Err(error) => {
                        let _ = sender.send(Err(error.to_string()));
                        return;
                    }
                };
                // Until the file runs out, fails, or nobody is reading: a
                // send to a feed that was dropped fails, and that is the
                // thread's signal to go.
                loop {
                    let began = Instant::now();
                    let next = decoder.next_frame().map_err(|error| error.to_string());
                    busy.fetch_add(began.elapsed().as_nanos() as u64, Ordering::Relaxed);
                    let last = !matches!(next, Ok(Some(_)));
                    if sender.send(next).is_err() || last {
                        break;
                    }
                }
            })
            .map_err(|error| format!("could not start reading {named}: {error}"))?;
        Ok(Self {
            frames: Some(frames),
            thread: Some(thread),
            still,
            held: None,
        })
    }

    /// The clip's next frame. `None` once footage has run out; a still
    /// goes on with its last picture.
    fn next(&mut self) -> Result<Option<Arc<Frame>>, String> {
        let received = match self.frames.as_ref() {
            Some(frames) => frames.recv(),
            None => return Ok(self.held.clone()),
        };
        match received {
            Ok(Ok(Some(frame))) => {
                let frame = Arc::new(frame);
                if self.still {
                    self.held = Some(Arc::clone(&frame));
                }
                Ok(Some(frame))
            }
            Ok(Err(error)) => Err(error),
            Ok(Ok(None)) => {
                // Let go now, not when the clip ends, so a phone's seat on
                // the chip is free for the next clip.
                self.stop();
                Ok(self.held.clone())
            }
            // The thread sends its ending before it goes, so a queue that
            // closed without one is a reader that died: an error, never a
            // clip that quietly goes missing from the file.
            Err(_) => Err("the thread reading a clip stopped unexpectedly".to_owned()),
        }
    }

    /// Closes the queue and waits for the thread, so its decoder is gone.
    fn stop(&mut self) {
        // The queue goes first, so a thread waiting to hand over a frame is
        // told at once and one decoding stops after the frame in hand.
        self.frames = None;
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}

impl Drop for Feed {
    fn drop(&mut self) {
        // Waited for, so its decoder - and on a phone, its seat on the chip
        // - is let go before the next one is asked for.
        self.stop();
    }
}

/// Every paced clip's feed over one pass of an export.
#[derive(Default)]
pub(crate) struct Feeds {
    feeds: HashMap<ClipId, Feed>,
    /// Nanoseconds every reader has spent decoding, so far.
    busy: Arc<AtomicU64>,
}

impl Feeds {
    /// The next frame of `clip`, whose reader is opened as `reading` says
    /// the first time the clip is asked for.
    pub(crate) fn next(
        &mut self,
        clip: ClipId,
        reading: impl FnOnce() -> Reading,
    ) -> Result<Option<Arc<Frame>>, String> {
        use std::collections::hash_map::Entry;
        match self.feeds.entry(clip) {
            Entry::Occupied(entry) => entry.into_mut().next(),
            Entry::Vacant(entry) => entry
                .insert(Feed::open(reading(), Arc::clone(&self.busy))?)
                .next(),
        }
    }

    /// Lets go of every reader whose clip is not among `live`.
    pub(crate) fn retire(&mut self, live: &[ClipId]) {
        self.feeds.retain(|clip, _| live.contains(clip));
    }

    /// What the readers have spent decoding, added up over all of them.
    pub(crate) fn busy(&self) -> Duration {
        Duration::from_nanos(self.busy.load(Ordering::Relaxed))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use concat_core::time::{FrameRate, Rational};
    use concat_media::{EncodeOptions, Encoder, FrameSink};

    fn clip() -> ClipId {
        concat_render::detached_clip()
    }

    fn footage(name: &str, frames: u8) -> Option<PathBuf> {
        let path = std::env::temp_dir().join(format!("{name}-{}.mp4", std::process::id()));
        let options = EncodeOptions::default();
        let mut encoder = Encoder::create(&path, 64, 64, FrameRate::THIRTY, &options).ok()?;
        for shade in 0..frames {
            let mut frame = Frame::black(64, 64);
            frame.fill([shade * 8, 255 - shade * 8, 90, 255]);
            encoder.write_frame(&frame).expect("writes");
        }
        encoder.finish().expect("finishes");
        Some(path)
    }

    fn options() -> DecodeOptions {
        DecodeOptions::default()
            .starting_at(Rational::ZERO)
            .scaled_to(64, 64)
            .at_rate(FrameRate::THIRTY)
    }

    /// The feed gives exactly what a decoder pulled on the spot gives, in
    /// order, and ends where it ends.
    #[test]
    fn a_feed_reads_what_the_decoder_reads() {
        let Some(path) = footage("ahead-same", 24) else {
            return; // no ffmpeg here
        };
        let mut plain = Decoder::open(&path, &options()).expect("opens");
        let mut feeds = Feeds::default();
        let id = clip();
        let reading = || Reading {
            media: path.clone(),
            options: options(),
            bytes: 64 * 64 * 4,
            still: false,
        };
        let mut frames = 0;
        loop {
            let expected = plain.next_frame().expect("decodes");
            let got = feeds.next(id, reading).expect("reads");
            match (expected, got) {
                (Some(expected), Some(got)) => {
                    assert_eq!(expected.pixels(), got.pixels(), "frame {frames}");
                    frames += 1;
                }
                (None, None) => break,
                (expected, got) => panic!(
                    "one ended before the other at {frames}: {} {}",
                    expected.is_some(),
                    got.is_some()
                ),
            }
        }
        assert_eq!(frames, 24);
        assert!(feeds.next(id, reading).expect("stays over").is_none());
        feeds.retire(&[]);
        assert!(feeds.feeds.is_empty());
        let _ = std::fs::remove_file(path);
    }

    /// A still gives the pictures a looping decoder gave, and soon the very
    /// same one each time, which the GPU need not be sent again.
    #[test]
    fn a_still_is_read_once_and_held() {
        let Some(path) = footage("ahead-still", 1) else {
            return; // no ffmpeg here
        };
        let mut looping = Decoder::open(&path, &options().repeating()).expect("opens");
        let mut feeds = Feeds::default();
        let id = clip();
        let mut ids = Vec::new();
        for index in 0..90 {
            let expected = looping.next_frame().expect("decodes").expect("loops");
            let got = feeds
                .next(id, || Reading {
                    media: path.clone(),
                    options: options(),
                    bytes: 64 * 64 * 4,
                    still: true,
                })
                .expect("reads")
                .expect("holds");
            assert_eq!(expected.pixels(), got.pixels(), "frame {index}");
            ids.push(got.id());
        }
        assert!(ids[10..].iter().all(|id| *id == ids[10]), "{ids:?}");
        let _ = std::fs::remove_file(path);
    }

    /// A file that cannot be read is an error, not a missing layer, and a
    /// feed dropped with its queue full does not hang.
    #[test]
    fn a_bad_file_is_said_and_a_full_queue_closes() {
        let mut feeds = Feeds::default();
        let missing = feeds.next(clip(), || Reading {
            media: PathBuf::from("/nowhere/at-all.mp4"),
            options: options(),
            bytes: 1,
            still: false,
        });
        assert!(missing.is_err());
        // `clip()` is one id every time, so this one needs feeds of its own.
        let mut feeds = Feeds::default();
        let Some(path) = footage("ahead-full", 24) else {
            return; // no ffmpeg here
        };
        let read = feeds.next(clip(), || Reading {
            media: path.clone(),
            options: options(),
            bytes: usize::MAX,
            still: false,
        });
        assert!(read.expect("reads").is_some());
        drop(feeds);
        let _ = std::fs::remove_file(path);
    }
}

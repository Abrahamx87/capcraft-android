// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Jareer Abdullah and Concat contributors

//! The paused monitor's true frame.
//!
//! One reader pool for the app's lifetime: its whole value is what stays
//! warm between scrubs. The pool locks per reader, so a frame is decoded on
//! whatever thread the caller chose while another thread decodes ahead on a
//! different file - the window debounces and drops stale results, so a slow
//! decode never wedges anything but itself.
//!
//! With the `gpu` feature and a device from [`Monitor::with_gpu`], a frame
//! is drawn on that device and handed back as a texture: decoded pictures
//! go up once, the composite happens where it is shown, and no pixel comes
//! back down. A frame is therefore two calls and not one -
//! [`Monitor::frame_sources`] anywhere, [`Monitor::texture_of`] on the
//! thread that owns the device - because the drawing is not a thing a
//! worker may do; see `texture_of`.

use std::path::PathBuf;
use std::sync::{Arc, Mutex};

use concat_export::ExportClip;
use concat_project::DocumentSettings;
use concat_project::model::ColorSpace;

/// How far ahead of the playhead playback opens the file a cut leads to;
/// see [`Monitor::prefetch`]. Two seconds: opening a long-GOP HEVC
/// file at an offset decodes from its last whole picture, which can take
/// a few hundred milliseconds.
const NEXT_CUT: f64 = 2.0;

/// A frame request: the instant and the size, with the clips coming from
/// the session that owns them.
#[derive(Clone, Copy, Debug)]
pub struct FrameSpec {
    /// The timeline instant to composite, in seconds.
    pub time: f64,
    /// Preview frame width in pixels.
    pub width: u32,
    /// Preview frame height in pixels.
    pub height: u32,
    /// The picture is moving - playing - rather than paused or scrubbed:
    /// what tells the scheduler which way to decode ahead.
    pub moving: bool,
    /// Read each file's proxy where it has one - the low stand-in that
    /// keeps playback smooth - rather than the file. A moving picture at
    /// less than full quality; at Full the file itself plays, since a
    /// proxy drawn at full size is a blur, which is what Full was picked
    /// against.
    pub proxy: bool,
    /// The playhead is being dragged: read each file's scrub copy where it
    /// has one, else its proxy - any instant one decode away, the picture
    /// coarse until the drag stops and the paused monitor asks for the file.
    pub scrub: bool,
    /// What the timeline is output in: an HDR one keeps its clips' light
    /// above white and is rolled off for the SDR screen.
    pub color_space: ColorSpace,
    /// What shows where no picture covers the frame; see
    /// `VideoSettings::canvas`.
    pub canvas: [u8; 4],
}

impl FrameSpec {
    /// Which copy of each file the frame is read from.
    pub fn reading(&self) -> concat_media::Reading {
        if self.scrub {
            concat_media::Reading::Scrub
        } else if self.proxy {
            concat_media::Reading::Proxy
        } else {
            concat_media::Reading::Original
        }
    }
}

/// What [`Monitor::prefetch`] has looked at ahead of the playhead.
#[derive(Default)]
struct Early {
    /// The output frame the last look was made from.
    here: Option<i64>,
    /// The output frame it has looked up to.
    looked: Option<i64>,
    /// Every stretch of a file met on the way, so each is opened once.
    heads: Vec<Head>,
}

/// A stretch of one file, played on from frame to frame. A file cut into
/// pieces has one for each: the piece a cut jumps to needs a reader there.
struct Head {
    path: PathBuf,
    /// The last instant of the file asked for.
    source: f64,
    /// The last instant of the timeline that asked for it.
    last: f64,
}

impl Early {
    /// Notes that `path` is read at `source` when the timeline is at `time`;
    /// true when that carries on a stretch already met.
    fn meets(&mut self, path: &std::path::Path, source: f64, time: f64) -> bool {
        let head = self.heads.iter_mut().find(|head| {
            head.path == path
                && (time - head.last).abs() < 0.25
                && (source - head.source).abs() < 1.0
        });
        match head {
            Some(head) => {
                head.source = source;
                head.last = time;
                true
            }
            None => {
                self.heads.push(Head {
                    path: path.to_owned(),
                    source,
                    last: time,
                });
                false
            }
        }
    }
}

/// The reader pool behind the monitor, shareable across threads.
#[derive(Clone)]
pub struct Monitor {
    pool: Arc<concat_media::ReaderPool>,
    /// The last clip list's plan, kept until the list changes: playback
    /// and scrubbing ask for many instants of one document, and the plan
    /// is the half of a frame that does not depend on the instant.
    plan: Arc<Mutex<Option<PlanEntry>>>,
    /// The files a coming cut leads into that playback has already sent
    /// to be opened early, so each is opened once and not once a frame.
    early: Arc<Mutex<Early>>,
    #[cfg(feature = "gpu")]
    gpu: Option<Arc<Mutex<concat_render::WgpuCompositor>>>,
}

/// One kept plan and what it was built for.
struct PlanEntry {
    clips: Arc<Vec<ExportClip>>,
    width: u32,
    height: u32,
    rate: (i64, i64),
    color_space: ColorSpace,
    canvas: [u8; 4],
    plan: Arc<concat_export::PreviewPlan>,
}

/// The wgpu the monitor's textures belong to.
#[cfg(feature = "gpu")]
pub use concat_render::wgpu;

impl Default for Monitor {
    fn default() -> Self {
        Self::new()
    }
}

impl Monitor {
    /// A monitor with the engine's default pool budget.
    pub fn new() -> Self {
        Self {
            pool: Arc::clone(crate::scheduler().pool()),
            plan: Arc::new(Mutex::new(None)),
            early: Arc::new(Mutex::new(Early::default())),
            #[cfg(feature = "gpu")]
            gpu: None,
        }
    }

    /// A monitor that composites on `device` - the window's - so
    /// [`Monitor::texture_of`] yields textures the window shows as they
    /// are.
    #[cfg(feature = "gpu")]
    pub fn with_gpu(device: wgpu::Device, queue: wgpu::Queue) -> Self {
        Self {
            pool: Arc::clone(crate::scheduler().pool()),
            plan: Arc::new(Mutex::new(None)),
            early: Arc::new(Mutex::new(Early::default())),
            gpu: Some(Arc::new(Mutex::new(
                concat_render::WgpuCompositor::with_device(device, queue),
            ))),
        }
    }

    /// Lets the GPU's frame textures go down to a quarter of their budget,
    /// for when playback stops: the pool fills as frames stream past, and a
    /// still picture needs only the few it shows. Nothing without a GPU.
    pub fn shrink(&self) {
        #[cfg(feature = "gpu")]
        if let Some(gpu) = self.gpu.as_ref() {
            gpu.lock()
                .unwrap_or_else(|poisoned| poisoned.into_inner())
                .shrink_pool(0.25);
        }
    }

    /// A compositor of its own on the window's device, for work off the
    /// monitor's thread - the effect cards. None without a GPU here.
    #[cfg(feature = "gpu")]
    pub fn sibling(&self) -> Option<concat_render::WgpuCompositor> {
        let gpu = self.gpu.as_ref()?;
        let gpu = gpu.lock().unwrap_or_else(|poisoned| poisoned.into_inner());
        Some(gpu.sibling())
    }

    /// [`Monitor::sibling`] for work on a thread of its own - the export,
    /// the effect cards - where the window's queue can take it, and None
    /// on Vulkan, where the work then opens a device of its own. Skia
    /// submits the window's frames to the raw Vulkan queue without wgpu's
    /// lock, and a Vulkan queue must not be submitted to from two threads
    /// at once: an export from the window on Linux lost the device part
    /// way through, and the window's with it (#324). Direct3D 12 and Metal
    /// queues take submissions from any thread, so there the work stays on
    /// the window's device, which is what kept the export alive on Windows
    /// laptops with NVIDIA chips (#202).
    #[cfg(feature = "gpu")]
    pub fn off_thread(&self) -> Option<concat_render::WgpuCompositor> {
        let gpu = self.gpu.as_ref()?;
        let gpu = gpu.lock().unwrap_or_else(|poisoned| poisoned.into_inner());
        (gpu.adapter_info().backend != wgpu::Backend::Vulkan).then(|| gpu.sibling())
    }

    /// Whether frames can be composited on the GPU.
    pub fn has_gpu(&self) -> bool {
        #[cfg(feature = "gpu")]
        {
            self.gpu.is_some()
        }
        #[cfg(not(feature = "gpu"))]
        {
            false
        }
    }

    /// Makes `frame` the still the pool serves under `path`, a name no
    /// file has; see `ReaderPool::hold_still`.
    pub fn hold_still(&self, path: &std::path::Path, frame: Arc<concat_core::frame::Frame>) {
        self.pool.hold_still(path, frame);
    }

    /// The pictures a monitor frame is made of, decoded and placed but not
    /// yet drawn.
    ///
    /// The half of a frame that is safe on any thread: it reads files and
    /// the reader pool and never touches the device. The other half is
    /// [`Monitor::texture_of`], which is safe on exactly one - see there
    /// for why the two are split at all.
    #[cfg(feature = "gpu")]
    pub fn frame_sources(
        &self,
        clips: Arc<Vec<ExportClip>>,
        settings: &DocumentSettings,
        spec: FrameSpec,
    ) -> Result<concat_export::PreviewSources, String> {
        let plan = self.plan_for(clips, settings, spec);
        concat_export::preview_sources_of(&self.pool, &plan, spec.time, spec.reading())
    }

    /// Draws [`Monitor::frame_sources`] into a texture on the device this
    /// monitor was given: `Rgba8Unorm`, `spec.width` by `spec.height`,
    /// bindable and renderable. Errs without a device, or once the device
    /// is lost.
    ///
    /// # Call this from the thread that owns the device, and nowhere else
    ///
    /// That device is the window's, and the window's renderer took the
    /// native queue out of it and submits to that queue itself, from the
    /// event loop, outside anything wgpu locks. A queue is externally
    /// synchronised in every one of the three APIs underneath: two threads
    /// submitting to one is undefined, and what it does is not a wrong
    /// pixel. On Mesa's Intel driver it corrupts the submission the driver
    /// is building, the GPU hangs on the bad batch, and the reset takes the
    /// device down for every process on the machine - the editor, the
    /// player, the browser - until the machine is restarted (#70).
    ///
    /// So the decode goes to a worker and the drawing comes back here.
    #[cfg(feature = "gpu")]
    pub fn texture_of(
        &self,
        sources: &concat_export::PreviewSources,
        spec: FrameSpec,
    ) -> Result<wgpu::Texture, String> {
        let gpu = self
            .gpu
            .as_ref()
            .ok_or_else(|| "the monitor has no GPU device".to_owned())?;
        let mut gpu = gpu.lock().map_err(|_| "compositor poisoned".to_owned())?;
        if sources.needs_cpu() {
            // A packaged transition, and nothing else in the way, is drawn
            // whole on the device with no round trip through memory.
            if let Some(texture) = sources.transition_texture(&mut gpu) {
                return Ok(texture);
            }
            // A layer that needs FFmpeg for a package with no shader takes
            // the frame through the CPU; the picture then goes up as one
            // layer of its own.
            let frame = sources.composite(&mut *gpu);
            let mut plan = concat_render::FramePlan::empty(spec.width, spec.height);
            plan.canvas = spec.canvas;
            plan.layers.push(concat_render::PlannedLayer::picture(
                concat_render::detached_clip(),
                Arc::new(frame),
            ));
            plan.output = sources.plan().output;
            return gpu
                .render_texture(&plan)
                .ok_or_else(|| "the GPU device was lost".to_owned());
        }
        gpu.render_texture(sources.plan())
            .ok_or_else(|| "the GPU device was lost".to_owned())
    }

    /// The plan for this clip list at this size and rate: the kept one
    /// when it was built for the same list, the same allocation, and a
    /// fresh one otherwise, kept in its place. Two lists are not read
    /// through to see whether they are equal: for a lyric video's hundreds
    /// of titles that took seven times what building the plan does.
    fn plan_for(
        &self,
        clips: Arc<Vec<ExportClip>>,
        settings: &DocumentSettings,
        spec: FrameSpec,
    ) -> Arc<concat_export::PreviewPlan> {
        let rate = (settings.rate_num, settings.rate_den);
        let mut slot = self
            .plan
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        if let Some(entry) = slot.as_ref()
            && entry.width == spec.width
            && entry.height == spec.height
            && entry.rate == rate
            && entry.color_space == spec.color_space
            && entry.canvas == spec.canvas
            && Arc::ptr_eq(&entry.clips, &clips)
        {
            return Arc::clone(&entry.plan);
        }
        let plan = Arc::new(concat_export::preview_plan(
            &clips,
            spec.width,
            spec.height,
            rate.0,
            rate.1,
            spec.color_space,
            spec.canvas,
        ));
        *slot = Some(PlanEntry {
            clips,
            width: spec.width,
            height: spec.height,
            rate,
            color_space: spec.color_space,
            canvas: spec.canvas,
            plan: Arc::clone(&plan),
        });
        plan
    }

    /// The engine-composited frame at one instant, as raw RGBA bytes:
    /// exactly `width * height * 4` of them.
    pub fn frame(
        &self,
        clips: Arc<Vec<ExportClip>>,
        settings: &DocumentSettings,
        spec: FrameSpec,
    ) -> Result<Vec<u8>, String> {
        let plan = self.plan_for(clips, settings, spec);
        let sources =
            concat_export::preview_sources_of(&self.pool, &plan, spec.time, spec.reading())?;
        sources.pixels()
    }

    /// Decode-ahead for the playback stream: hands the scheduler the next
    /// `frames` instants after `spec.time`, so the following
    /// [`Monitor::frame`] pulls are cache hits instead of decode waits.
    /// Clamped, so a confused caller cannot queue a long decode march. The
    /// proxies are read where [`Monitor::frame`] would read them, so what
    /// is decoded ahead is what will be asked for.
    pub fn prefetch(
        &self,
        clips: Arc<Vec<ExportClip>>,
        settings: &DocumentSettings,
        spec: FrameSpec,
        frames: u32,
    ) {
        let plan = self.plan_for(clips, settings, spec);
        let moments = concat_export::preview_moments(
            &plan,
            spec.time,
            frames.min(concat_media::prefetch::AHEAD),
            spec.reading(),
        );
        let fps = (settings.rate_num as f64 / settings.rate_den.max(1) as f64).max(1.0);
        crate::scheduler().advance(
            concat_media::Cursor {
                time: spec.time,
                direction: concat_media::Direction::Forward,
                rate: if spec.moving { 1.0 } else { 0.0 },
            },
            1.0 / fps,
            moments,
        );
        // The files the cuts ahead lead into, opened and brought to their
        // first frame two seconds early: that costs more than the frames
        // ahead cover, so a cut would otherwise wait on it. Queued after the
        // cursor has moved, since a cursor that jumps empties the queue: sent
        // before it, what a play needed first was thrown away and still
        // counted as sent.
        let mut early = self
            .early
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner());
        if !spec.moving {
            *early = Early::default();
            return;
        }
        // From where the last look ended, or, after a jump, all of the two
        // seconds: looking only at their far end left every cut before it
        // cold, and the first seconds after pressing play froze at each one.
        let far = ((spec.time + NEXT_CUT) * fps).floor() as i64;
        let here = (spec.time * fps + 1e-6).floor() as i64;
        let jumped = early.here.is_none_or(|before| !(before..=before + fps as i64).contains(&here));
        if jumped {
            *early = Early::default();
        }
        early.here = Some(here);
        let from = early.looked.unwrap_or(here).max(here);
        let mut fresh = Vec::new();
        if far > from {
            let count = u32::try_from(far - from).unwrap_or(0);
            let start = from as f64 / fps;
            for moment in concat_export::preview_moments(&plan, start, count, spec.reading()) {
                let source: Vec<_> = moment.frames.into_iter().filter(|read| !read.still).collect();
                for request in source {
                    if early.meets(&request.path, request.time.as_f64(), moment.time) {
                        continue;
                    }
                    fresh.push(request);
                }
            }
            early.looked = Some(far);
        }
        early.heads.retain(|head| head.last >= spec.time - 0.1);
        let wanted = early.heads.iter().map(|head| head.path.clone()).collect();
        drop(early);
        let pool = Arc::clone(&self.pool);
        pool.close_passed(&wanted, std::time::Duration::from_millis(400));
        // One job a file, at the playback priority: at the filmstrips' they
        // waited behind the tiles of every clip of the timeline.
        for request in fresh {
            let pool = Arc::clone(&pool);
            crate::scheduler().submit(concat_media::Priority::Playback, move || {
                let _ = pool.frame(&request);
            });
        }
    }

    /// Lets every file read early be read early again. A picture at rest warms the files a play from it
    /// would need, but by the time play is pressed others may have taken their readers: counted as sent,
    /// they were not opened anew, and the cut froze until they were.
    pub fn forget_early(&self) {
        *self
            .early
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) = Early::default();
    }

    /// Forgets the kept plan, so the next frame builds it again: for when
    /// something the plan read from the project folder - a stabilized
    /// clip's measured movement - has changed under a clip list that has
    /// not.
    pub fn forget_plan(&self) {
        *self
            .plan
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) = None;
    }

    /// Forgets every cached frame, reader and plan, for when the project
    /// closes.
    pub fn clear(&self) {
        self.pool.clear();
        *self
            .plan
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) = None;
        *self
            .early
            .lock()
            .unwrap_or_else(|poisoned| poisoned.into_inner()) = Early::default();
    }
}

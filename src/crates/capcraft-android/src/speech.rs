// SPDX-License-Identifier: AGPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Jareer and Concat contributors
// SPDX-FileCopyrightText: 2026 CapCraft contributors

//! Speech on the phone, all of it local: captions from what is said in the
//! clips (whisper.cpp) and voices reading titles aloud (Kokoro and Pocket
//! through sherpa-onnx). The models are downloaded on first use, checked
//! against their digests, and kept in the engine's folder.

use std::sync::{Arc, OnceLock};

use concat_project::Command;
use concat_project::commands::ClipPatch;
use concat_project::model::{AppliedFilter, ClipKind, TextAlign, TextStyle};
use concat_speech::transcribe::TranscribeRequest;
use concat_speech::tts::SpeakRequest;
use concat_speech::{DownloadProgress, JobStage, Speech, Transcriber};

use crate::lanes::{self, RowKind};
use crate::session::MobileSession;
use crate::{MobileError, context};

fn transcriber() -> &'static Transcriber {
    static ONE: OnceLock<Transcriber> = OnceLock::new();
    ONE.get_or_init(Transcriber::new)
}

fn speech() -> &'static Speech {
    static ONE: OnceLock<Speech> = OnceLock::new();
    ONE.get_or_init(Speech::new)
}

/// What a long speech job reports.
#[uniffi::export(with_foreign)]
pub trait SpeechListener: Send + Sync {
    /// How far along it is, 0 to 1, and what it is doing ("download",
    /// "unpack", "read", "load", "work").
    fn on_progress(&self, fraction: f32, stage: String);
    /// It finished: `result` is the view after the edit, or empty for a
    /// download.
    fn on_done(&self, result: Option<crate::session::TimelineView>);
    /// It failed or was cancelled.
    fn on_failed(&self, message: String);
}

/// One line of the transcript: what was said, from when to when on the
/// timeline.
#[derive(Debug, Clone, uniffi::Record)]
pub struct TranscriptLine {
    /// Where it starts, microseconds into the timeline.
    pub start_us: i64,
    /// Where it ends.
    pub end_us: i64,
    /// The words.
    pub text: String,
}

/// Said when a lyric is to be timed and nothing on the timeline sounds.
const NO_SONG: &str = "There is no sound on the timeline to time the lyrics by.";
/// Said when a lyric does not go with what is sung.
const ANOTHER_SONG: &str = "These lyrics do not match the song.";
/// The least of a lyric's words that must be heard where they were put.
const LEAST_AGREEMENT: f64 = 0.12;

/// The words of every sound as one voice, in time order. The same song is
/// often there twice (the clip's own sound and the song under it): where two
/// sounds are heard at once the one with more words is kept.
fn one_voice(mut sounds: Vec<Vec<(f64, f64, String)>>) -> Vec<(f64, f64, String)> {
    sounds.sort_by_key(|words| std::cmp::Reverse(words.len()));
    let mut taken: Vec<(f64, f64)> = Vec::new();
    let mut voice = Vec::new();
    for words in sounds {
        let (Some(first), Some(last)) = (words.first(), words.last()) else {
            continue;
        };
        let span = (first.0, last.1);
        voice.extend(
            words
                .into_iter()
                .filter(|word| !taken.iter().any(|&(from, to)| word.0 >= from && word.0 <= to)),
        );
        taken.push(span);
    }
    voice.sort_by(|a, b| a.0.total_cmp(&b.0));
    voice
}

/// What a transcript job reports.
#[uniffi::export(with_foreign)]
pub trait TranscriptListener: Send + Sync {
    /// How far along it is, 0 to 1, and what it is doing.
    fn on_progress(&self, fraction: f32, stage: String);
    /// It finished with these lines, in time order.
    fn on_done(&self, lines: Vec<TranscriptLine>);
    /// It failed or was cancelled.
    fn on_failed(&self, message: String);
}

/// The language captions are heard in unless the person picks another for
/// one run: Spanish. The editor puts it back after every run.
const DEFAULT_CAPTION_LANGUAGE: &str = "es";

fn caption_language_cell() -> &'static std::sync::Mutex<String> {
    static ONE: OnceLock<std::sync::Mutex<String>> = OnceLock::new();
    ONE.get_or_init(|| std::sync::Mutex::new(DEFAULT_CAPTION_LANGUAGE.to_owned()))
}

/// The language captions are heard in now: whisper's code ("es", "en"...),
/// or "auto" to let a multilingual model detect it. Naming it is far more
/// accurate than detecting it, above all over singing.
fn caption_language() -> String {
    caption_language_cell()
        .lock()
        .map(|language| language.clone())
        .unwrap_or_else(|_| DEFAULT_CAPTION_LANGUAGE.to_owned())
}

/// Sets the language the next captions are heard in; an empty code is
/// Spanish again.
#[uniffi::export]
pub fn set_caption_language(code: String) {
    let code = code.trim().to_ascii_lowercase();
    if let Ok(mut language) = caption_language_cell().lock() {
        *language = if code.is_empty() {
            DEFAULT_CAPTION_LANGUAGE.to_owned()
        } else {
            code
        };
    }
}

/// Removes a downloaded caption model from the phone to free its space.
/// Refused while a transcription is using it.
#[uniffi::export]
pub fn delete_caption_model(id: String) -> Result<(), MobileError> {
    transcriber().delete_model(&context()?.dirs, &id)?;
    Ok(())
}

/// What is heard on the timeline: each audible clip's window of its file,
/// with where the clip starts and its speed, to be heard with `model_id`.
fn heard(
    session: &MobileSession,
    model_id: &str,
    word_timestamps: bool,
) -> Result<Vec<(f64, f64, TranscribeRequest)>, MobileError> {
    session.with_session(|session| {
        let project = session.project();
        let timeline = project.active();
        Ok(timeline
            .clips
            .iter()
            .filter(|clip| {
                // A clip or a whole row switched off, or turned all the way
                // down, makes no sound to caption.
                clip.muted != Some(true)
                    && clip.volume > 0.001
                    && !timeline
                        .tracks
                        .iter()
                        .any(|track| track.id == clip.track_id && track.muted)
                    && match clip.kind {
                        ClipKind::Audio => true,
                        ClipKind::Video => project
                            .media
                            .iter()
                            .any(|item| item.id == clip.media_id && item.has_audio),
                        _ => false,
                    }
            })
            .filter_map(|clip| {
                let media = project.media.iter().find(|item| item.id == clip.media_id)?;
                // A clip whose file is gone (the project was copied without it,
                // or it was moved) plays no sound, so there is nothing of it to
                // hear: the others are captioned, and the rest of the timeline
                // is not stopped by it.
                if !std::path::Path::new(&media.path).exists() {
                    return None;
                }
                Some((
                    clip.start,
                    clip.speed,
                    TranscribeRequest {
                        path: media.path.clone(),
                        audio_stream: clip.audio_stream,
                        source_start: clip.source_start,
                        window: clip.duration * clip.speed,
                        model_id: model_id.to_owned(),
                        // Named, not detected: detection over music or a
                        // short first window is what made the text drift.
                        language: Some(caption_language()),
                        word_timestamps,
                    },
                ))
            })
            .collect())
    })
}

/// A downloadable model.
#[derive(Debug, Clone, uniffi::Record)]
pub struct SpeechModel {
    /// The id the engine knows it by.
    pub id: String,
    /// The engine's name for it.
    pub label: String,
    /// "whisper", "kokoro" or "pocket".
    pub family: String,
    /// About how big the download is.
    pub size_bytes: u64,
    /// Whether it is on the phone.
    pub downloaded: bool,
}

/// A voice a model reads with.
#[derive(Debug, Clone, uniffi::Record)]
pub struct Voice {
    /// The engine's number for it.
    pub id: i32,
    /// Its name.
    pub name: String,
    /// "kokoro" or "pocket" (the model family it needs).
    pub family: String,
}

fn family_name(family: &concat_speech::tts::Family) -> String {
    serde_json::to_value(family)
        .ok()
        .and_then(|value| value.as_str().map(str::to_lowercase))
        .unwrap_or_default()
}

/// The caption models.
#[uniffi::export]
pub fn caption_models() -> Result<Vec<SpeechModel>, MobileError> {
    let status = Transcriber::status(&context()?.dirs)?;
    Ok(status
        .models
        .into_iter()
        .map(|model| SpeechModel {
            id: model.id,
            label: model.label,
            family: "whisper".to_owned(),
            size_bytes: model.size_bytes,
            downloaded: model.downloaded,
        })
        .collect())
}

/// The voice models.
#[uniffi::export]
pub fn voice_models() -> Result<Vec<SpeechModel>, MobileError> {
    let status = Speech::status(&context()?.dirs)?;
    Ok(status
        .models
        .into_iter()
        .filter(|model| family_name(&model.family) != "chatterbox")
        .map(|model| SpeechModel {
            id: model.id,
            label: model.label,
            family: family_name(&model.family),
            size_bytes: model.size_bytes,
            downloaded: model.downloaded,
        })
        .collect())
}

/// The voices.
#[uniffi::export]
pub fn voices() -> Result<Vec<Voice>, MobileError> {
    let status = Speech::status(&context()?.dirs)?;
    Ok(status
        .voices
        .into_iter()
        .filter(|voice| family_name(&voice.family) != "chatterbox")
        .map(|voice| Voice {
            id: voice.id,
            name: voice.name,
            family: family_name(&voice.family),
        })
        .collect())
}

fn report_download(listener: &Arc<dyn SpeechListener>, progress: DownloadProgress) {
    let fraction = if progress.total > 0 {
        (progress.received as f32 / progress.total as f32).clamp(0.0, 1.0)
    } else {
        0.0
    };
    let stage = if progress.unpacking {
        "unpack"
    } else {
        "download"
    };
    listener.on_progress(fraction, stage.to_owned());
}

/// Downloads a caption model (whisper) or a voice model, on a thread of its
/// own.
#[uniffi::export]
pub fn download_speech_model(
    id: String,
    family: String,
    listener: Arc<dyn SpeechListener>,
) -> Result<(), MobileError> {
    let dirs = context()?.dirs.clone();
    std::thread::Builder::new()
        .name("capcraft-download".to_owned())
        .spawn(move || {
            let report = |progress: DownloadProgress| report_download(&listener, progress);
            let result = if family == "whisper" {
                transcriber().download_model(&dirs, &id, report)
            } else {
                speech().download_model(&dirs, &id, report)
            };
            match result {
                Ok(()) => listener.on_done(None),
                Err(message) => listener.on_failed(message),
            }
        })
        .map_err(|error| MobileError::Failed(format!("could not start the download: {error}")))?;
    Ok(())
}

/// Stops a download in progress.
#[uniffi::export]
pub fn cancel_speech() {
    transcriber().cancel_download();
    transcriber().cancel();
    speech().cancel_download();
    speech().cancel();
}

/// A line that only names the sound - "Música", "[Music]", "♪", "(aplausos)" -
/// which whisper writes over a stretch it takes for music: not a caption.
fn is_sound_tag(text: &str) -> bool {
    let bare: String = text
        .chars()
        .filter(|c| c.is_alphabetic() || c.is_whitespace())
        .collect::<String>()
        .trim()
        .to_lowercase();
    bare.is_empty()
        || matches!(
            bare.as_str(),
            "música"
                | "musica"
                | "music"
                | "música de fondo"
                | "música instrumental"
                | "musica instrumental"
                | "instrumental"
                | "aplausos"
                | "applause"
                | "silencio"
                | "silence"
                | "risas"
                | "laughter"
                // what whisper adds at the end of a sound it has run out of
                // things to hear in, from the videos it learned from
                | "gracias por ver el video"
                | "gracias por ver el vídeo"
                | "gracias por ver"
                | "thanks for watching"
                | "thank you for watching"
        )
}

fn stage_of(stage: JobStage) -> (f32, String) {
    match stage {
        JobStage::Reading => (0.0, "read".to_owned()),
        JobStage::Loading => (0.0, "load".to_owned()),
        JobStage::Working { done, .. } => (done, "work".to_owned()),
    }
}

/// The most words one caption shows: phrases short enough to read at a
/// glance, as phone editors' captions are.
const WORDS_PER_CAPTION: usize = 6;

/// The most words a lyric caption shows: one verse, as the transcriber cuts it.
const LYRIC_WORDS_PER_CAPTION: usize = concat_speech::verses::MAX_WORDS;

/// How long a verse stays up after its last word is sung, in seconds.
const VERSE_LINGERS: f64 = 0.3;

/// A recognised phrase cut into captions of a few words each, the time
/// shared out by how many letters each holds.
fn chunks(from: f64, to: f64, text: &str) -> Vec<(f64, f64, String)> {
    let words: Vec<&str> = text.split_whitespace().collect();
    if words.len() <= WORDS_PER_CAPTION {
        return vec![(from, to, words.join(" "))];
    }
    let pieces: Vec<String> = words
        .chunks(
            WORDS_PER_CAPTION.min(
                words
                    .len()
                    .div_ceil(words.len().div_ceil(WORDS_PER_CAPTION)),
            ),
        )
        .map(|chunk| chunk.join(" "))
        .collect();
    let letters: usize = pieces.iter().map(|piece| piece.len()).sum::<usize>().max(1);
    let mut at = from;
    pieces
        .into_iter()
        .map(|piece| {
            let length = (to - from) * piece.len() as f64 / letters as f64;
            let caption = (at, at + length, piece);
            at += length;
            caption
        })
        .collect()
}

/// A caption to place: when it is up, what it says, and - for lyrics - when
/// each of its words is sung.
#[derive(Clone, Debug, PartialEq)]
pub(crate) struct TimedCaption {
    /// Seconds on the timeline where the caption comes up.
    pub from: f64,
    /// Seconds on the timeline where it goes.
    pub to: f64,
    /// The words, as shown.
    pub text: String,
    /// Each word with when it starts and ends, in seconds from `from`; empty
    /// for a caption nobody timed word by word.
    pub words: Vec<(f64, f64, String)>,
}

/// One verse of a lyric the person gave, as the caption that holds it: the
/// words come up at the time each is sung, and the verse goes a moment after
/// the last (or sooner, where the next one comes up).
fn timed_verse(words: &[(f64, f64, String)]) -> TimedCaption {
    let up = words.first().map_or(0.0, |word| word.0);
    let last_end = words.last().map_or(up, |word| word.1);
    TimedCaption {
        from: up,
        to: last_end + VERSE_LINGERS,
        text: words
            .iter()
            .map(|word| word.2.as_str())
            .collect::<Vec<_>>()
            .join(" "),
        words: words
            .iter()
            .map(|word| ((word.0 - up).max(0.0), (word.1 - up).max(0.0), word.2.clone()))
            .collect(),
    }
}

/// A sung phrase cut into captions of a few words each, at the words:
/// each caption comes up when its first word is sung and stays until the
/// next one comes up (the last, until `to`). `words` are timeline seconds,
/// in order, inside `from..to`.
fn timed_chunks(from: f64, to: f64, words: &[(f64, f64, String)]) -> Vec<TimedCaption> {
    if words.is_empty() {
        return Vec::new();
    }
    // The transcriber already hands lyrics over verse by verse; a verse is
    // cut here only when it is longer than a line, and never at six words,
    // which left every caption half of one verse and half of the next.
    let size = LYRIC_WORDS_PER_CAPTION.min(
        words
            .len()
            .div_ceil(words.len().div_ceil(LYRIC_WORDS_PER_CAPTION)),
    );
    let groups: Vec<&[(f64, f64, String)]> = words.chunks(size).collect();
    groups
        .iter()
        .enumerate()
        .map(|(index, group)| {
            let up = group[0].0.max(from);
            let last_end = group.last().map_or(up, |word| word.1);
            let down = match groups.get(index + 1) {
                Some(next) => next[0].0.max(up),
                // a verse lingers a moment after its last word, and is
                // trimmed to the next verse where that comes up sooner
                None => to.max(last_end) + VERSE_LINGERS,
            };
            TimedCaption {
                from: up,
                to: down,
                text: group
                    .iter()
                    .map(|word| word.2.as_str())
                    .collect::<Vec<_>>()
                    .join(" "),
                words: group
                    .iter()
                    .map(|word| {
                        (
                            (word.0 - up).max(0.0),
                            (word.1 - up).max(0.0),
                            word.2.clone(),
                        )
                    })
                    .collect(),
            }
        })
        .collect()
}

/// The look of a caption: white words with a dark outline, low on the frame.
fn caption_style(text: &str) -> TextStyle {
    TextStyle {
        content: text.to_owned(),
        font_family: "Inter".to_owned(),
        font_size: 0.034,
        font_weight: 700.0,
        stroke_width: 0.004,
        stroke_color: "#000000".to_owned(),
        shadow: false,
        max_width: 0.8,
        ..TextStyle::default()
    }
}

#[uniffi::export]
impl MobileSession {
    /// Captions from what is said in every audible clip, with `model_id`,
    /// placed as titles on a text row of their own: one per phrase, at the
    /// time it is said. Runs on a thread of its own; one undo step.
    pub fn auto_captions(
        self: Arc<Self>,
        model_id: String,
        replace: bool,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        self.caption(model_id, replace, false, None, listener)
    }

    /// Lyrics: [`MobileSession::auto_captions`] of what is sung, with the
    /// time of each word kept so that the words come in as they are sung.
    pub fn auto_lyrics(
        self: Arc<Self>,
        model_id: String,
        replace: bool,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        self.caption(model_id, replace, true, None, listener)
    }

    /// [`MobileSession::auto_lyrics`] with the lyric the person gives: what
    /// is sung is heard only to time it, and the captions say the lyric's own
    /// words, a verse to a line. When the lyric has nothing in common with
    /// what is heard, what is heard is captioned as it is.
    pub fn auto_lyrics_from(
        self: Arc<Self>,
        model_id: String,
        replace: bool,
        lyric: String,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        let lyric = lyric.trim().to_owned();
        self.caption(
            model_id,
            replace,
            true,
            (!lyric.is_empty()).then_some(lyric),
            listener,
        )
    }
}

impl MobileSession {
    /// The captions of every audible clip, with the time of each word kept
    /// when `lyrics` asks; see [`MobileSession::auto_captions`].
    fn caption(
        self: Arc<Self>,
        model_id: String,
        replace: bool,
        lyrics: bool,
        given: Option<String>,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        let dirs = context()?.dirs.clone();
        let windows = heard(&self, &model_id, lyrics)?;
        if windows.is_empty() {
            return Err(MobileError::Failed(
                "There is no sound on the timeline to caption.".to_owned(),
            ));
        }
        std::thread::Builder::new()
            .name("capcraft-captions".to_owned())
            .spawn(move || {
                // Lyrics are heard in the sound as it is. The voice used to be
                // cleaned out of the file first, with the speech denoiser that
                // Isolate voice uses, but that model is made for speech over
                // noise: over a song it took the singing out with the music
                // (a song's level fell to a twelfth) and whisper heard a
                // stretch of "Música" where the lyrics were.
                let count = windows.len() as f32;
                let mut captions: Vec<TimedCaption> = Vec::new();
                for (index, (start, speed, request)) in windows.iter().enumerate() {
                    let listener_for_progress = Arc::clone(&listener);
                    let base = index as f32;
                    let result = transcriber().transcribe(&dirs, request, move |stage| {
                        let (done, name) = stage_of(stage);
                        let fraction = (base + done) / count;
                        listener_for_progress.on_progress(fraction, name);
                    });
                    match result {
                        Ok(segments) => {
                            // The lyric the person gave is set to the times
                            // heard here; where it does not match what was
                            // heard, what was heard is captioned instead.
                            if let Some(lyric) = &given {
                                let sung: Vec<(f64, f64, String)> = segments
                                    .iter()
                                    .filter(|segment| !is_sound_tag(segment.text.trim()))
                                    .flat_map(|segment| segment.words.iter())
                                    .map(|word| {
                                        (
                                            start + word.start / speed.max(1e-6),
                                            start + word.end / speed.max(1e-6),
                                            word.text.clone(),
                                        )
                                    })
                                    .collect();
                                let verses = concat_speech::align::align(lyric, &sung);
                                if !verses.is_empty() {
                                    captions.extend(verses.iter().map(|verse| timed_verse(verse)));
                                    continue;
                                }
                            }
                            for segment in segments {
                                let text = segment.text.trim().to_owned();
                                if text.is_empty() || is_sound_tag(&text) {
                                    continue;
                                }
                                let from = start + segment.start / speed.max(1e-6);
                                let to = start + segment.end / speed.max(1e-6);
                                if to - from > 0.05 {
                                    // Lyrics know when each word is sung: the
                                    // phrase is cut where the words are, and
                                    // each word keeps its time. Without word
                                    // times it is cut by letters, as ever.
                                    let sung: Vec<(f64, f64, String)> = segment
                                        .words
                                        .iter()
                                        .map(|word| {
                                            (
                                                start + word.start / speed.max(1e-6),
                                                start + word.end / speed.max(1e-6),
                                                word.text.clone(),
                                            )
                                        })
                                        .collect();
                                    if sung.is_empty() {
                                        captions.extend(chunks(from, to, &text).into_iter().map(
                                            |(from, to, text)| TimedCaption {
                                                from,
                                                to,
                                                text,
                                                words: Vec::new(),
                                            },
                                        ));
                                    } else {
                                        captions.extend(timed_chunks(from, to, &sung));
                                    }
                                }
                            }
                        }
                        Err(message) => {
                            listener.on_failed(message);
                            return;
                        }
                    }
                }
                if captions.is_empty() {
                    listener.on_failed("No speech was found.".to_owned());
                    return;
                }
                captions.sort_by(|a, b| a.from.total_cmp(&b.from));
                // Whisper sometimes loops, saying one line again and again over
                // a stretch it cannot make out. A line said a third time in a
                // row is that loop, not the song, and is dropped.
                if given.is_none() {
                    let mut kept: Vec<TimedCaption> = Vec::with_capacity(captions.len());
                    for caption in captions {
                        let same = |other: &TimedCaption| {
                            other.text.trim().eq_ignore_ascii_case(caption.text.trim())
                        };
                        let n = kept.len();
                        if n >= 2 && same(&kept[n - 1]) && same(&kept[n - 2]) {
                            continue;
                        }
                        kept.push(caption);
                    }
                    captions = kept;
                }
                // Phrases that overlap are trimmed to follow each other.
                for i in 1..captions.len() {
                    if captions[i].from < captions[i - 1].to {
                        captions[i - 1].to = captions[i].from;
                    }
                }
                match self.place_timed_captions(&captions, replace) {
                    Ok(view) => {
                        // The captions are painted here, as part of the job, and
                        // not all at once on the first preview after it.
                        listener.on_progress(1.0, "paint".to_owned());
                        self.warm_titles(&|_| {});
                        listener.on_done(Some(view))
                    }
                    Err(error) => listener.on_failed(error.to_string()),
                }
            })
            .map_err(|error| MobileError::Failed(format!("could not start: {error}")))?;
        Ok(())
    }
}

#[uniffi::export]
impl MobileSession {
    /// What is said on the timeline, line by line with the time of each,
    /// heard with `model_id`, for the transcript to edit by: nothing is
    /// placed. Runs on a thread of its own.
    pub fn transcript(
        self: Arc<Self>,
        model_id: String,
        listener: Arc<dyn TranscriptListener>,
    ) -> Result<(), MobileError> {
        let dirs = context()?.dirs.clone();
        let windows = heard(&self, &model_id, false)?;
        if windows.is_empty() {
            return Err(MobileError::Failed(
                "There is no sound on the timeline to transcribe.".to_owned(),
            ));
        }
        std::thread::Builder::new()
            .name("capcraft-transcript".to_owned())
            .spawn(move || {
                let count = windows.len() as f32;
                let mut lines: Vec<TranscriptLine> = Vec::new();
                for (index, (start, speed, request)) in windows.iter().enumerate() {
                    let progress = Arc::clone(&listener);
                    let base = index as f32;
                    let result = transcriber().transcribe(&dirs, request, move |stage| {
                        let (done, name) = stage_of(stage);
                        progress.on_progress((base + done) / count, name);
                    });
                    match result {
                        Ok(segments) => {
                            for segment in segments {
                                let text = segment.text.trim().to_owned();
                                let from = start + segment.start / speed.max(1e-6);
                                let to = start + segment.end / speed.max(1e-6);
                                if !text.is_empty() && to - from > 0.05 {
                                    lines.push(TranscriptLine {
                                        start_us: crate::micros(from),
                                        end_us: crate::micros(to),
                                        text,
                                    });
                                }
                            }
                        }
                        Err(message) => {
                            listener.on_failed(message);
                            return;
                        }
                    }
                }
                lines.sort_by_key(|line| line.start_us);
                listener.on_done(lines);
            })
            .map_err(|error| MobileError::Failed(format!("could not start: {error}")))?;
        Ok(())
    }

    /// The words of `lyric` with the time each is sung, one to a line, heard
    /// with `model_id`: what is on the timeline is listened to only to time
    /// them and nothing is placed. For the lyric guide, given a lyric without
    /// times. Runs on a thread of its own.
    pub fn time_lyric(
        self: Arc<Self>,
        model_id: String,
        lyric: String,
        listener: Arc<dyn TranscriptListener>,
    ) -> Result<(), MobileError> {
        let dirs = context()?.dirs.clone();
        let windows = heard(&self, &model_id, true)?;
        if windows.is_empty() {
            return Err(MobileError::Failed(NO_SONG.to_owned()));
        }
        std::thread::Builder::new()
            .name("capcraft-lyric".to_owned())
            .spawn(move || {
                let count = windows.len() as f32;
                let mut sounds: Vec<Vec<(f64, f64, String)>> = Vec::new();
                for (index, (start, speed, request)) in windows.iter().enumerate() {
                    let progress = Arc::clone(&listener);
                    let base = index as f32;
                    let result = transcriber().transcribe(&dirs, request, move |stage| {
                        let (done, name) = stage_of(stage);
                        progress.on_progress((base + done) / count, name);
                    });
                    match result {
                        Ok(segments) => sounds.push(
                            segments
                                .iter()
                                .filter(|segment| !is_sound_tag(segment.text.trim()))
                                .flat_map(|segment| segment.words.iter())
                                .map(|word| {
                                    (
                                        start + word.start / speed.max(1e-6),
                                        start + word.end / speed.max(1e-6),
                                        word.text.clone(),
                                    )
                                })
                                .collect(),
                        ),
                        Err(message) => {
                            listener.on_failed(message);
                            return;
                        }
                    }
                }
                let sung = one_voice(sounds);
                let verses = concat_speech::align::align(&lyric, &sung);
                if verses.is_empty()
                    || concat_speech::align::agreement(&lyric, &verses, &sung).is_some_and(|share| share < LEAST_AGREEMENT)
                {
                    listener.on_failed(ANOTHER_SONG.to_owned());
                    return;
                }
                listener.on_done(
                    verses
                        .into_iter()
                        .flatten()
                        .map(|(from, to, text)| TranscriptLine {
                            start_us: crate::micros(from),
                            end_us: crate::micros(to),
                            text,
                        })
                        .collect(),
                );
            })
            .map_err(|error| MobileError::Failed(format!("could not start: {error}")))?;
        Ok(())
    }

    /// Reads a title's words aloud with `model_id` and `voice`, and puts
    /// the reading on an audio row where the title starts. Runs on a thread
    /// of its own.
    pub fn text_to_speech(
        self: Arc<Self>,
        clip_id: String,
        model_id: String,
        voice: i32,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        let (text, start) = self.with_session(|session| {
            let clip = session
                .project()
                .active()
                .clips
                .iter()
                .find(|clip| clip.id == clip_id)
                .ok_or_else(|| MobileError::Failed("That title is gone.".to_owned()))?;
            let text = clip
                .text
                .as_ref()
                .map(|style| style.content.clone())
                .unwrap_or_default();
            Ok((text, clip.start))
        })?;
        if text.trim().is_empty() {
            return Err(MobileError::Failed(
                "The title has no words to read.".to_owned(),
            ));
        }
        speak_onto(self, text, start, model_id, voice, listener)
    }

    /// Reads `text` aloud with `model_id` and `voice`, and puts the reading
    /// on an audio row at `at_us`: words typed for the purpose, with no
    /// title to read them from. Runs on a thread of its own.
    pub fn speak_text(
        self: Arc<Self>,
        text: String,
        at_us: i64,
        model_id: String,
        voice: i32,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        if text.trim().is_empty() {
            return Err(MobileError::Failed(
                "There are no words to read.".to_owned(),
            ));
        }
        speak_onto(self, text, crate::seconds(at_us), model_id, voice, listener)
    }
}

/// Reads `text` aloud on a thread of its own and puts the reading on an
/// audio row at `start` seconds, telling `listener` how it goes.
fn speak_onto(
    session: Arc<MobileSession>,
    text: String,
    start: f64,
    model_id: String,
    voice: i32,
    listener: Arc<dyn SpeechListener>,
) -> Result<(), MobileError> {
    let dirs = context()?.dirs.clone();
    let project = session.with_session(|s| Ok(s.path().to_owned()))?;
    std::thread::Builder::new()
        .name("capcraft-speech".to_owned())
        .spawn(move || {
            let request = SpeakRequest {
                model_id,
                voice,
                reference: None,
                text,
                speed: 1.0,
                pauses: None,
                steps: None,
                project,
            };
            let listener_for_progress = Arc::clone(&listener);
            let result = speech().speak(&dirs, &request, move |stage| {
                let (done, name) = stage_of(stage);
                listener_for_progress.on_progress(done, name);
            });
            let spoken = match result {
                Ok(spoken) => spoken,
                Err(message) => {
                    listener.on_failed(message);
                    return;
                }
            };
            let placed = session
                .import(spoken.path)
                .and_then(|media| session.add_audio(media.id, crate::micros(start)));
            match placed {
                Ok(view) => listener.on_done(Some(view)),
                Err(error) => listener.on_failed(error.to_string()),
            }
        })
        .map_err(|error| MobileError::Failed(format!("could not start: {error}")))?;
    Ok(())
}

impl MobileSession {
    /// The captions as titles on one text row (a free one, or a new one),
    /// as one undo step; with `replace`, the captions made before are taken
    /// off in the same step. The titles made are kept on the timeline as
    /// its captions ([`CAPTIONS`]).
    pub(crate) fn place_captions(
        &self,
        captions: &[(f64, f64, String)],
        replace: bool,
    ) -> Result<crate::session::TimelineView, MobileError> {
        let timed: Vec<TimedCaption> = captions
            .iter()
            .map(|(from, to, text)| TimedCaption {
                from: *from,
                to: *to,
                text: text.clone(),
                words: Vec::new(),
            })
            .collect();
        self.place_timed_captions(&timed, replace)
    }

    /// [`MobileSession::place_captions`] for captions that carry the time of
    /// each word: the words are kept on the timeline, under
    /// [`CAPTION_WORDS`], by the id of the caption they belong to.
    pub(crate) fn place_timed_captions(
        &self,
        captions: &[TimedCaption],
        replace: bool,
    ) -> Result<crate::session::TimelineView, MobileError> {
        let first = captions.first().map_or(0.0, |c| c.from);
        let last = captions.last().map_or(0.0, |c| c.to);
        let (known, before) = self.with_session(|session| {
            let timeline = session.project().active();
            Ok((
                caption_ids(timeline),
                timeline
                    .clips
                    .iter()
                    .filter(|clip| clip.kind == ClipKind::Text)
                    .map(|clip| clip.id.clone())
                    .collect::<std::collections::HashSet<_>>(),
            ))
        })?;
        let make = |track_id: String| -> Vec<Command> {
            let mut commands = Vec::new();
            if replace && !known.is_empty() {
                commands.push(Command::RemoveClips {
                    clip_ids: known.clone(),
                    ripple: false,
                });
            }
            commands.extend(captions.iter().map(|caption| Command::AddTextClip {
                track_id: Some(track_id.clone()),
                above: false,
                start: caption.from,
                style: Some(caption_style(&caption.text)),
                duration: Some((caption.to - caption.from).max(0.1)),
                offset_y: Some(0.32),
            }));
            commands
        };
        let then = |after: &concat_project::model::Timeline| -> Vec<Command> {
            let mut list = if replace { Vec::new() } else { known.clone() };
            list.extend(
                after
                    .clips
                    .iter()
                    .filter(|clip| clip.kind == ClipKind::Text && !before.contains(&clip.id))
                    .map(|clip| clip.id.clone()),
            );
            let mut commands = vec![Command::SetTimelineExtra {
                key: CAPTIONS.to_owned(),
                value: Some(serde_json::json!(list)),
            }];
            // The words' times, for the captions that have them. Words kept
            // from before stay (unless the captions were replaced) and those
            // of a caption that is gone are let go.
            let mut words = match after.extra.get(CAPTION_WORDS) {
                Some(serde_json::Value::Object(map)) if !replace => map.clone(),
                _ => serde_json::Map::new(),
            };
            for clip in after
                .clips
                .iter()
                .filter(|clip| clip.kind == ClipKind::Text && !before.contains(&clip.id))
            {
                let Some(caption) = captions
                    .iter()
                    .filter(|caption| !caption.words.is_empty())
                    .min_by(|a, b| {
                        (a.from - clip.start)
                            .abs()
                            .total_cmp(&(b.from - clip.start).abs())
                    })
                    .filter(|caption| (caption.from - clip.start).abs() < 0.05)
                else {
                    continue;
                };
                let length = (caption.to - caption.from).max(0.1);
                // The words come in as they are sung: the "Word by Word"
                // effect, whose reading order the title's reveal map then
                // fills with the time of each word. Its span is the caption
                // with the 15 % the effect keeps back so the last word is
                // seen, so that a word comes in at its own time and not a
                // little before it.
                commands.push(Command::UpdateClip {
                    clip_id: clip.id.clone(),
                    patch: ClipPatch {
                        video_effects: Some(vec![AppliedFilter {
                            id: WORD_REVEAL.to_owned(),
                            params: std::collections::BTreeMap::from([
                                ("span".to_owned(), (length * 1.15).clamp(0.1, 30.0)),
                                ("karaoke".to_owned(), 0.0),
                            ]),
                            enabled: true,
                            keys: std::collections::BTreeMap::new(),
                        }]),
                        ..ClipPatch::default()
                    },
                });
                words.insert(
                    clip.id.clone(),
                    serde_json::json!(
                        caption
                            .words
                            .iter()
                            .map(|(from, to, text)| serde_json::json!([
                                from.min(length),
                                to.min(length),
                                text
                            ]))
                            .collect::<Vec<_>>()
                    ),
                );
            }
            words.retain(|id, _| after.clips.iter().any(|clip| clip.id == *id));
            if words.is_empty() && !after.extra.contains_key(CAPTION_WORDS) {
                return commands;
            }
            commands.push(Command::SetTimelineExtra {
                key: CAPTION_WORDS.to_owned(),
                value: (!words.is_empty()).then(|| serde_json::Value::Object(words)),
            });
            commands
        };
        self.place_many(RowKind::Text, first, last - first, make, then)
    }
}

#[uniffi::export]
impl MobileSession {
    /// How many of the timeline's captions are still on it.
    pub fn caption_count(&self) -> u32 {
        self.with_session(|session| Ok(caption_ids(session.project().active()).len() as u32))
            .unwrap_or(0)
    }
}

/// Where the timeline keeps the ids of the titles that are its captions.
pub const CAPTIONS: &str = "capcraftCaptions";

/// The effect that brings a title's words in one after another.
const WORD_REVEAL: &str = "capcraft.word-reveal";

/// Where the timeline keeps when each word of a caption is sung: an object
/// from a caption's id to its words, each `[start, end, "word"]` in seconds
/// from the caption's own start. Only captions made from lyrics have them.
pub const CAPTION_WORDS: &str = "capcraftCaptionWords";

/// Where the timeline keeps the ids of the clips that hold one word each,
/// made by [`MobileSession::split_captions_into_words`].
pub const WORD_CLIPS: &str = "capcraftWordCaptions";

/// The words of `content` with the character each starts at (characters, as a
/// run counts them).
fn word_starts(content: &str) -> Vec<(usize, String)> {
    let mut out = Vec::new();
    let mut word = String::new();
    let mut start = 0;
    for (at, character) in content.chars().enumerate() {
        if character.is_whitespace() {
            if !word.is_empty() {
                out.push((start, std::mem::take(&mut word)));
            }
        } else {
            if word.is_empty() {
                start = at;
            }
            word.push(character);
        }
    }
    if !word.is_empty() {
        out.push((start, word));
    }
    out
}

/// One word of a caption as a clip of its own.
struct WordClip {
    style: TextStyle,
    start: f64,
    duration: f64,
    offset_x: f64,
    offset_y: f64,
    scale: f64,
    rotation: f64,
    opacity: f64,
    blend: String,
    effects: Vec<AppliedFilter>,
}

#[uniffi::export]
impl MobileSession {
    /// "More control of the words": every caption made from lyrics, whose words
    /// are timed, becomes a clip for each word, with the look of the caption,
    /// placed where the word sits in it, there from the time it is sung to the
    /// end of the caption. Each can then be moved, timed and animated alone.
    /// The captions it split are gone, the new clips are the timeline's
    /// captions, and all of it is one undo step.
    pub fn split_captions_into_words(&self) -> Result<crate::session::TimelineView, MobileError> {
        let context = context()?;
        let mut state = self.lock();
        let project = state.session.project().clone();
        let (frame_w, frame_h) = {
            let settings = state.session.settings();
            (settings.width, settings.height)
        };
        let timeline = project.active();
        let timed = match timeline.extra.get(CAPTION_WORDS) {
            Some(serde_json::Value::Object(map)) => map.clone(),
            _ => serde_json::Map::new(),
        };
        let mut kept: Vec<String> = Vec::new();
        let mut split: Vec<String> = Vec::new();
        let mut words: Vec<WordClip> = Vec::new();
        for id in caption_ids(timeline) {
            let Some(clip) = timeline.clips.iter().find(|clip| clip.id == id) else {
                continue;
            };
            let (Some(style), Some(serde_json::Value::Array(sung))) =
                (clip.text.as_ref(), timed.get(&id))
            else {
                kept.push(id);
                continue;
            };
            let starts: Vec<f64> = sung
                .iter()
                .filter_map(|word| word.as_array()?.first()?.as_f64())
                .collect();
            let tokens = word_starts(&style.content);
            let boxes = context.titles.word_boxes(&project, style, frame_w, frame_h);
            let Some((canvas, rects)) = boxes
                .filter(|(_, rects)| rects.len() == tokens.len() && starts.len() == tokens.len())
            else {
                kept.push(id);
                continue;
            };
            let turn = clip.rotation.to_radians();
            let end = clip.start + clip.duration;
            for (index, (at, token)) in tokens.iter().enumerate() {
                let (x, y, width, height) = rects[index];
                let dx = f64::from(x) + f64::from(width) / 2.0 - f64::from(canvas.0) / 2.0;
                let dy = f64::from(y) + f64::from(height) / 2.0 - f64::from(canvas.1) / 2.0;
                let (rx, ry) = (
                    dx * turn.cos() - dy * turn.sin(),
                    dx * turn.sin() + dy * turn.cos(),
                );
                let size = style
                    .runs
                    .iter()
                    .find(|run| run.start <= *at && *at < run.end)
                    .and_then(|run| run.style.font_scale)
                    .unwrap_or(1.0);
                let mut word = style.clone();
                word.content = token.clone();
                word.runs.clear();
                word.align = TextAlign::Center;
                word.max_width = 0.0;
                word.max_height = 0.0;
                word.font_size = (style.font_size * size).clamp(0.01, 1.0);
                let start = clip.start + starts[index].clamp(0.0, clip.duration);
                words.push(WordClip {
                    style: word,
                    start,
                    duration: (end - start).max(0.1),
                    offset_x: clip.offset_x + clip.scale * rx / f64::from(frame_w.max(1)),
                    offset_y: clip.offset_y + clip.scale * ry / f64::from(frame_h.max(1)),
                    scale: clip.scale,
                    rotation: clip.rotation,
                    opacity: clip.opacity,
                    blend: clip.blend.clone(),
                    effects: clip
                        .video_effects
                        .iter()
                        .filter(|effect| effect.id != WORD_REVEAL)
                        .cloned()
                        .collect(),
                });
            }
            split.push(id);
        }
        if words.is_empty() {
            return Ok(Self::changed(&mut state, None));
        }
        let previous: Vec<String> = match timeline.extra.get(WORD_CLIPS) {
            Some(serde_json::Value::Array(ids)) => ids
                .iter()
                .filter_map(|id| id.as_str().map(str::to_owned))
                .collect(),
            _ => Vec::new(),
        };
        let mut left = timed.clone();
        for id in &split {
            left.remove(id);
        }
        let gesture = self.gesture();
        let made = (|| {
            Self::apply_all(
                &mut state,
                vec![Command::RemoveClips {
                    clip_ids: split.clone(),
                    ripple: false,
                }],
                Some(&gesture),
            )?;
            let mut ids: Vec<String> = Vec::new();
            for word in &words {
                let now = state.session.project().active().clone();
                let lane = match lanes::free_lane(&now, RowKind::Text, word.start, word.duration) {
                    Some(lane) => lane,
                    None => {
                        let index = lanes::insert_index(&now, RowKind::Text);
                        Self::apply_all(
                            &mut state,
                            vec![Command::InsertTrack { index }],
                            Some(&gesture),
                        )?
                        .ok_or_else(|| "the new lane has no id".to_owned())?
                    }
                };
                let id = Self::apply_all(
                    &mut state,
                    vec![Command::AddTextClip {
                        track_id: Some(lane),
                        above: false,
                        start: word.start,
                        style: Some(word.style.clone()),
                        duration: Some(word.duration),
                        offset_y: None,
                    }],
                    Some(&gesture),
                )?
                .ok_or_else(|| "the word has no clip".to_owned())?;
                ids.push(id);
            }
            let mut follow: Vec<Command> = Vec::new();
            for (id, word) in ids.iter().zip(&words) {
                follow.push(Command::SetClipTransform {
                    clip_id: id.clone(),
                    scale: Some(word.scale),
                    offset_x: Some(word.offset_x),
                    offset_y: Some(word.offset_y),
                    rotation: Some(word.rotation),
                    stretch_x: None,
                    stretch_y: None,
                });
                follow.push(Command::UpdateClip {
                    clip_id: id.clone(),
                    patch: ClipPatch {
                        opacity: Some(word.opacity),
                        blend: Some(word.blend.clone()),
                        video_effects: Some(word.effects.clone()),
                        ..ClipPatch::default()
                    },
                });
            }
            let mut captions = kept.clone();
            captions.extend(ids.iter().cloned());
            let mut word_clips = previous.clone();
            word_clips.extend(ids.iter().cloned());
            follow.push(Command::SetTimelineExtra {
                key: CAPTIONS.to_owned(),
                value: Some(serde_json::json!(captions)),
            });
            follow.push(Command::SetTimelineExtra {
                key: WORD_CLIPS.to_owned(),
                value: Some(serde_json::json!(word_clips)),
            });
            follow.push(Command::SetTimelineExtra {
                key: CAPTION_WORDS.to_owned(),
                value: (!left.is_empty()).then(|| serde_json::Value::Object(left.clone())),
            });
            Self::apply_all(&mut state, follow, Some(&gesture))?;
            Ok::<_, MobileError>(())
        })();
        state.session.end_gesture();
        made?;
        Ok(Self::changed(&mut state, None))
    }
}

/// The captions still on `timeline`, by id.
pub(crate) fn caption_ids(timeline: &concat_project::model::Timeline) -> Vec<String> {
    let Some(serde_json::Value::Array(ids)) = timeline.extra.get(CAPTIONS) else {
        return Vec::new();
    };
    ids.iter()
        .filter_map(|id| id.as_str())
        .filter(|id| timeline.clips.iter().any(|clip| clip.id == *id))
        .map(str::to_owned)
        .collect()
}

/// The lines of typed `text`, a caption each; blank lines are dropped.
fn caption_lines(text: &str) -> Vec<String> {
    text.lines()
        .map(str::trim)
        .filter(|line| !line.is_empty())
        .map(str::to_owned)
        .collect()
}

/// How long a typed caption of `line` stays up when nothing reads it: half
/// a second a word, between one and six seconds.
fn reading_time(line: &str) -> f64 {
    (0.5 * line.split_whitespace().count() as f64).clamp(1.0, 6.0)
}

/// The breath between one read caption and the next, in seconds.
const BETWEEN_LINES: f64 = 0.15;

#[uniffi::export]
impl MobileSession {
    /// Typed captions, as the reference's Enter captions makes them: each
    /// line of `text` a caption, one after another from `at_us`, each up for
    /// as long as it takes to read, on one text row in one undo step and kept
    /// as the timeline's captions.
    pub fn enter_captions(
        &self,
        text: String,
        at_us: i64,
    ) -> Result<crate::session::TimelineView, MobileError> {
        let lines = caption_lines(&text);
        if lines.is_empty() {
            return Err(MobileError::Failed(
                "There are no words to caption.".to_owned(),
            ));
        }
        let mut at = crate::seconds(at_us).max(0.0);
        let captions: Vec<(f64, f64, String)> = lines
            .into_iter()
            .map(|line| {
                let from = at;
                at += reading_time(&line);
                (from, at, line)
            })
            .collect();
        self.place_captions(&captions, false)
    }

    /// Typed captions read aloud: each line of `text` spoken with `model_id`
    /// and `voice`, its caption up for as long as the reading, and the
    /// readings on an audio row under them. Runs on a thread of its own.
    pub fn enter_captions_spoken(
        self: Arc<Self>,
        text: String,
        at_us: i64,
        model_id: String,
        voice: i32,
        listener: Arc<dyn SpeechListener>,
    ) -> Result<(), MobileError> {
        let lines = caption_lines(&text);
        if lines.is_empty() {
            return Err(MobileError::Failed(
                "There are no words to caption.".to_owned(),
            ));
        }
        let dirs = context()?.dirs.clone();
        let project = self.with_session(|session| Ok(session.path().to_owned()))?;
        let start = crate::seconds(at_us).max(0.0);
        std::thread::Builder::new()
            .name("capcraft-captions".to_owned())
            .spawn(move || {
                let count = lines.len() as f32;
                let mut readings = Vec::new();
                for (index, line) in lines.iter().enumerate() {
                    let request = SpeakRequest {
                        model_id: model_id.clone(),
                        voice,
                        reference: None,
                        text: line.clone(),
                        speed: 1.0,
                        pauses: None,
                        steps: None,
                        project: project.clone(),
                    };
                    let progress = Arc::clone(&listener);
                    let base = index as f32;
                    match speech().speak(&dirs, &request, move |stage| {
                        let (done, name) = stage_of(stage);
                        progress.on_progress((base + done) / count, name);
                    }) {
                        Ok(spoken) => readings.push(spoken),
                        Err(message) => {
                            listener.on_failed(message);
                            return;
                        }
                    }
                }
                // back to back, each caption as long as its reading
                let mut at = start;
                let mut captions = Vec::new();
                let mut sounds = Vec::new();
                for (line, spoken) in lines.into_iter().zip(readings) {
                    let length = spoken.duration.max(0.5);
                    captions.push((at, at + length, line));
                    sounds.push((at, length, spoken.path));
                    at += length + BETWEEN_LINES;
                }
                let placed = self
                    .place_captions(&captions, false)
                    .and_then(|_| self.place_readings(&sounds));
                match placed {
                    Ok(view) => listener.on_done(Some(view)),
                    Err(error) => listener.on_failed(error.to_string()),
                }
            })
            .map_err(|error| MobileError::Failed(format!("could not start: {error}")))?;
        Ok(())
    }
}

impl MobileSession {
    /// Readings of typed captions, `(start, length, file)` each, brought in
    /// and put on one audio row at their times as one undo step.
    fn place_readings(
        &self,
        sounds: &[(f64, f64, String)],
    ) -> Result<crate::session::TimelineView, MobileError> {
        let mut placed = Vec::new();
        for (at, _, path) in sounds {
            placed.push((*at, self.import(path.clone())?.id));
        }
        let first = sounds.first().map_or(0.0, |sound| sound.0);
        let last = sounds.last().map_or(0.0, |sound| sound.0 + sound.1);
        self.place_many(
            RowKind::Audio,
            first,
            last - first,
            |track| {
                placed
                    .iter()
                    .map(|(at, media_id)| Command::AddClip {
                        media_id: media_id.clone(),
                        track_id: track.clone(),
                        start: *at,
                        ripple: false,
                    })
                    .collect()
            },
            |_| Vec::new(),
        )
    }
}

#[cfg(test)]
mod word_tests {
    use super::*;

    #[test]
    fn a_song_that_sounds_twice_is_heard_once() {
        let song = sung(&[(1.0, 1.2, "me"), (1.3, 1.8, "pegué"), (2.0, 2.4, "un")]);
        let clip = sung(&[(1.1, 1.2, "me"), (5.0, 5.4, "adiós")]);
        let voice = one_voice(vec![clip, Vec::new(), song]);
        let said: Vec<&str> = voice.iter().map(|w| w.2.as_str()).collect();
        assert_eq!(said, ["me", "pegué", "un", "adiós"]);
    }

    fn sung(list: &[(f64, f64, &str)]) -> Vec<(f64, f64, String)> {
        list.iter()
            .map(|(from, to, text)| (*from, *to, (*text).to_owned()))
            .collect()
    }

    #[test]
    fn a_short_phrase_is_one_caption_with_its_words_timed_from_its_start() {
        let words = sung(&[
            (10.0, 10.4, "Te"),
            (10.5, 11.0, "ando"),
            (11.2, 11.9, "siguiendo"),
        ]);
        let captions = timed_chunks(9.8, 12.5, &words);
        assert_eq!(captions.len(), 1);
        assert_eq!(captions[0].text, "Te ando siguiendo");
        // It comes up when the first word is sung, not when the phrase began.
        assert!((captions[0].from - 10.0).abs() < 1e-9);
        assert!((captions[0].to - (12.5 + VERSE_LINGERS)).abs() < 1e-9);
        assert!((captions[0].words[1].0 - 0.5).abs() < 1e-9);
        assert_eq!(captions[0].words[2].2, "siguiendo");
    }

    #[test]
    fn a_phrase_longer_than_a_line_is_cut_at_the_words_and_each_part_stays_until_the_next() {
        let words: Vec<(f64, f64, String)> = (0..12)
            .map(|i| (i as f64, i as f64 + 0.5, format!("w{i}")))
            .collect();
        let captions = timed_chunks(0.0, 13.0, &words);
        assert_eq!(captions.len(), 2);
        assert_eq!(captions[0].text, "w0 w1 w2 w3 w4 w5");
        assert_eq!(captions[1].text, "w6 w7 w8 w9 w10 w11");
        // The first part stays up until the second is sung.
        assert!((captions[0].to - 6.0).abs() < 1e-9);
        assert!((captions[1].from - 6.0).abs() < 1e-9);
        assert!((captions[1].words[0].0).abs() < 1e-9);
        assert!((captions[1].to - (13.0 + VERSE_LINGERS)).abs() < 1e-9);
    }

    #[test]
    fn a_verse_is_never_cut_at_six_words() {
        let words: Vec<(f64, f64, String)> = (0..9)
            .map(|i| (i as f64, i as f64 + 0.5, format!("w{i}")))
            .collect();
        assert_eq!(timed_chunks(0.0, 9.5, &words).len(), 1);
    }

    #[test]
    fn no_words_make_no_captions() {
        assert!(timed_chunks(0.0, 1.0, &[]).is_empty());
    }
}

#[cfg(test)]
mod sound_tag_tests {
    use super::is_sound_tag;

    #[test]
    fn names_of_sound_are_not_lyrics() {
        for tag in ["Música", "[Música]", "(aplausos)", "♪", "♪ ♪", "[Music]", " Musica. "] {
            assert!(is_sound_tag(tag), "{tag}");
        }
        for line in ["Música para mis oídos", "Te extraño", "I miss you"] {
            assert!(!is_sound_tag(line), "{line}");
        }
    }
}

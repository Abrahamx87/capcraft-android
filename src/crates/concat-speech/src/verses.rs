//! Lyrics set in verses: a sung passage cut where the singer breathes, not
//! every so many words.
//!
//! Whisper hears a song in long stretches ("nada de esto, yo me sé tus
//! secretos, dijimos no te puedes, ..."); cutting such a stretch every six
//! words left every caption with half of one verse and half of the next. A
//! verse here ends where the text ends a sentence, where a comma follows a
//! few words, or where the singer lets a word ring out before the next one
//! starts. Nothing in this file depends on whisper: it works on words with
//! the time each starts and ends, so it can be tried without a model.

use std::ops::Range;

/// The most words a verse holds: one line of a lyric video, read at a glance.
pub const MAX_WORDS: usize = 9;

/// A verse of fewer words than this is joined to its neighbour when it can.
const SHORT_VERSE: usize = 3;

/// Silence between two words that is a breath between verses, in seconds.
const BREATH: f64 = 0.45;

/// A word is held no longer than this much per letter, plus a second, before
/// the next one starts, or the singer paused after it.
const HELD_PER_LETTER: f64 = 0.12;

/// One word of a lyric: when it starts, when it ends, what it says.
pub type Timed<'a> = (f64, f64, &'a str);

fn letters(text: &str) -> usize {
    text.chars().filter(|c| c.is_alphanumeric()).count().max(1)
}

fn ends_sentence(text: &str) -> bool {
    text.trim_end_matches(['"', '\'', ')', '»', '”'])
        .ends_with(['.', '?', '!', '…', ';', ':'])
}

fn ends_clause(text: &str) -> bool {
    text.trim_end_matches(['"', '\'', ')', '»', '”']).ends_with(',')
}

/// How long the singer is silent after word `index`, or lets it ring beyond
/// what its letters take: the sign of a breath between two verses.
fn pause_after(words: &[Timed], index: usize) -> f64 {
    let Some(next) = words.get(index + 1) else {
        return 0.0;
    };
    let (start, end, text) = words[index];
    let silence = next.0 - end;
    let held = (next.0 - start) - (1.0 + HELD_PER_LETTER * letters(text) as f64);
    silence.max(held).max(0.0)
}

/// Where to cut the run `from..to` (more than [`MAX_WORDS`] words) in two:
/// the index of the first word of the second half. A comma or a breath is
/// preferred, and the middle is the tiebreak.
fn cut_long(words: &[Timed], from: usize, to: usize) -> usize {
    let count = to - from;
    let least = SHORT_VERSE.min(count / 2).max(1);
    let middle = count as f64 / 2.0;
    let mut best = from + count / 2;
    let mut best_score = f64::MIN;
    for first_of_second in (from + least)..=(to - least) {
        let last = first_of_second - 1;
        let mut score = pause_after(words, last).min(2.0) * 2.0;
        if ends_clause(words[last].2) {
            score += 2.0;
        }
        score -= ((first_of_second - from) as f64 - middle).abs() * 0.3;
        if score > best_score {
            best_score = score;
            best = first_of_second;
        }
    }
    best
}

fn cut_run(words: &[Timed], from: usize, to: usize, out: &mut Vec<Range<usize>>) {
    if to - from <= MAX_WORDS {
        out.push(from..to);
        return;
    }
    let at = cut_long(words, from, to);
    cut_run(words, from, at, out);
    cut_run(words, at, to, out);
}

/// The verses of `words` (in order, as their index ranges).
pub fn split(words: &[Timed]) -> Vec<Range<usize>> {
    if words.is_empty() {
        return Vec::new();
    }
    // First the cuts the text and the singer ask for.
    let mut runs: Vec<Range<usize>> = Vec::new();
    let mut from = 0;
    for index in 0..words.len() {
        let last = index + 1 == words.len();
        let so_far = index + 1 - from;
        let (_, _, text) = words[index];
        let cut = last
            || ends_sentence(text)
            || (ends_clause(text) && so_far >= SHORT_VERSE && words.len() - index - 1 >= 2)
            || pause_after(words, index) >= BREATH;
        if cut {
            runs.push(from..index + 1);
            from = index + 1;
        }
    }
    // A short verse joins the one next to it when no breath lies between
    // them and they fit one line.
    let mut joined: Vec<Range<usize>> = Vec::new();
    for run in runs {
        if let Some(before) = joined.last_mut() {
            let fits = before.len() + run.len() <= MAX_WORDS;
            let short = before.len() < SHORT_VERSE || run.len() < SHORT_VERSE;
            if fits && short && pause_after(words, before.end - 1) < BREATH {
                before.end = run.end;
                continue;
            }
        }
        joined.push(run);
    }
    // Then a verse too long for a line is cut where it reads best.
    let mut verses = Vec::new();
    for run in joined {
        cut_run(words, run.start, run.end, &mut verses);
    }
    verses
}

/// Words timed all at one moment - what whisper gives when it cannot tell
/// where each is sung - are spread over the verse by their letters instead.
/// `words` are (start, end, text) in seconds; they are changed in place.
pub fn spread_if_degenerate(words: &mut [(f64, f64, String)]) {
    if words.len() < 2 {
        return;
    }
    let start = words[0].0;
    let end = words.last().map_or(start, |word| word.1);
    if end - start < 0.05 * words.len() as f64 {
        return;
    }
    let brief = words.iter().filter(|word| word.1 - word.0 <= 0.06).count();
    if brief * 3 < words.len() {
        return;
    }
    let total: usize = words.iter().map(|word| letters(&word.2)).sum();
    let mut at = start;
    for word in words.iter_mut() {
        let length = (end - start) * letters(&word.2) as f64 / total as f64;
        word.0 = at;
        word.1 = at + length;
        at += length;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Words of `text`, each `each` seconds long, from `at`, one straight after another.
    fn said(text: &str, at: f64, each: f64) -> Vec<(f64, f64, String)> {
        text.split_whitespace()
            .enumerate()
            .map(|(i, w)| (at + each * i as f64, at + each * (i + 1) as f64, w.to_owned()))
            .collect()
    }

    fn lines(words: &[(f64, f64, String)]) -> Vec<String> {
        let timed: Vec<Timed> = words.iter().map(|w| (w.0, w.1, w.2.as_str())).collect();
        split(&timed)
            .into_iter()
            .map(|range| {
                words[range]
                    .iter()
                    .map(|w| w.2.as_str())
                    .collect::<Vec<_>>()
                    .join(" ")
            })
            .collect()
    }

    #[test]
    fn a_run_of_verses_is_cut_where_whisper_put_its_commas() {
        // what whisper wrote over "Ya lo ves": cut every six words, every
        // verse came out half of one and half of the next
        let words = said(
            "Sería una pena que no sea nada de esto, yo me sé tus secretos, dijimos no te puedes, todos vos esta vez, esta vez sepas bien.",
            0.0,
            0.4,
        );
        assert_eq!(
            lines(&words),
            vec![
                "Sería una pena que no sea nada de esto,",
                "yo me sé tus secretos,",
                "dijimos no te puedes,",
                "todos vos esta vez,",
                "esta vez sepas bien."
            ]
        );
    }

    #[test]
    fn a_long_verse_with_no_commas_is_cut_near_its_middle() {
        let words = said("uno dos tres cuatro cinco seis siete ocho nueve diez once doce", 0.0, 0.4);
        let cut = lines(&words);
        assert_eq!(cut.len(), 2);
        assert!(cut.iter().all(|line| line.split(' ').count() <= MAX_WORDS));
    }

    #[test]
    fn a_breath_between_words_ends_a_verse() {
        let mut words = said("ya lo ves ya lo ves", 0.0, 0.3);
        // a second of silence after the third word
        for word in words.iter_mut().skip(3) {
            word.0 += 1.2;
            word.1 += 1.2;
        }
        assert_eq!(lines(&words), vec!["ya lo ves", "ya lo ves"]);
    }

    #[test]
    fn a_word_that_rings_out_ends_a_verse_even_when_the_next_starts_where_it_ends() {
        // whisper's word times run each word into the next one
        let words: Vec<(f64, f64, String)> = vec![
            (0.0, 0.3, "solo".into()),
            (0.3, 0.6, "lo".into()),
            (0.6, 0.9, "hace".into()),
            (0.9, 4.0, "perfecto".into()),
            (4.0, 4.3, "ya".into()),
            (4.3, 4.6, "lo".into()),
            (4.6, 4.9, "ves".into()),
        ];
        assert_eq!(lines(&words), vec!["solo lo hace perfecto", "ya lo ves"]);
    }

    #[test]
    fn a_word_or_two_does_not_stand_alone_when_it_can_join() {
        let words = said("esta vez, sepas bien", 0.0, 0.3);
        assert_eq!(lines(&words), vec!["esta vez, sepas bien"]);
    }

    #[test]
    fn nothing_makes_no_verses() {
        assert!(split(&[]).is_empty());
    }

    #[test]
    fn words_timed_at_one_moment_are_spread_over_their_verse() {
        let mut words = vec![
            (5.98, 6.02, "yo".to_owned()),
            (5.98, 6.02, "me".to_owned()),
            (5.98, 6.02, "sé".to_owned()),
            (5.98, 6.02, "tus".to_owned()),
            (6.0, 8.0, "secretos".to_owned()),
        ];
        spread_if_degenerate(&mut words);
        assert!(words.windows(2).all(|pair| pair[1].0 >= pair[0].1 - 1e-9));
        assert!(words[1].0 > words[0].0 + 0.05);
        assert!((words.last().unwrap().1 - 8.0).abs() < 1e-9);
    }

    #[test]
    fn well_timed_words_are_left_alone() {
        let mut words = said("yo me sé tus secretos", 6.0, 0.4);
        let before = words.clone();
        spread_if_degenerate(&mut words);
        assert_eq!(words, before);
    }
}

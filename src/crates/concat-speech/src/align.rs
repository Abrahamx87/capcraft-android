//! A lyric the person gives, set to the time it is sung.
//!
//! Whisper hears a song badly ("dejémonos de cuentos" comes out "dijimos no
//! te puedes"), but it still says roughly how many words are sung and when.
//! The words the person pastes are the right ones: here each is matched to the
//! word whisper heard in its place (the same word, a near one, or just the one
//! in that position) and takes its time; the words with no match in between
//! are set across the gap. The lines of the lyric are the verses.
//!
//! Nothing here depends on whisper: it takes words with their times, so it
//! can be tried without a model.

/// One word with the time it starts and ends, in seconds.
pub type Word = (f64, f64, String);

/// What a word of the lyric earns against a heard one that is the same.
const SAME: f64 = 2.0;
/// What a word left without a partner costs, on either side.
const GAP: f64 = -0.7;

/// The least a word is shown, and the most a letter adds to it, in seconds.
const LEAST: f64 = 0.18;
const PER_LETTER: f64 = 0.06;

/// The longest a line of the lyric is shown whole.
const LONGEST_LINE: usize = 12;

/// The word as it is compared: no case, accents or marks.
fn plain(word: &str) -> String {
    word.chars()
        .filter(|c| c.is_alphanumeric())
        .flat_map(char::to_lowercase)
        .map(|c| match c {
            'á' | 'à' | 'ä' | 'â' => 'a',
            'é' | 'è' | 'ë' | 'ê' => 'e',
            'í' | 'ì' | 'ï' | 'î' => 'i',
            'ó' | 'ò' | 'ö' | 'ô' => 'o',
            'ú' | 'ù' | 'ü' | 'û' => 'u',
            'ñ' => 'n',
            other => other,
        })
        .collect()
}

fn distance(a: &[char], b: &[char]) -> usize {
    let mut row: Vec<usize> = (0..=b.len()).collect();
    for (i, x) in a.iter().enumerate() {
        let mut diagonal = row[0];
        row[0] = i + 1;
        for (j, y) in b.iter().enumerate() {
            let above = row[j + 1];
            row[j + 1] = (above + 1).min(row[j] + 1).min(diagonal + usize::from(x != y));
            diagonal = above;
        }
    }
    row[b.len()]
}

/// How well two words go together: the same word earns most, one that is
/// partly the same earns a little (a word is often heard as one that sounds
/// like it), and one that is not costs more than a word left out.
fn score(lyric: &[char], heard: &[char]) -> f64 {
    if lyric == heard {
        return SAME;
    }
    let longest = lyric.len().max(heard.len()).max(1);
    let like = 1.0 - distance(lyric, heard) as f64 / longest as f64;
    (1.8 * like - 0.9).max(-0.9)
}

fn natural(word: &str) -> f64 {
    let letters = word.chars().filter(|c| c.is_alphanumeric()).count().max(1);
    LEAST.max(PER_LETTER * letters as f64)
}

/// A word of the lyric: its text, and the line it is on.
struct Sung {
    text: String,
    line: usize,
    plain: Vec<char>,
}

/// The pairs (word of the lyric, word heard) that line up, in order. The
/// lyric may be longer than the stretch heard at both ends (a song, and a clip
/// of it), but every word heard is either paired or left out.
fn pairs(lyric: &[Sung], heard: &[Vec<char>]) -> Vec<(usize, usize)> {
    let n = lyric.len();
    let m = heard.len();
    // best[i][j]: the best score with the first i words of the lyric and the
    // first j heard words used up; the lyric may begin anywhere.
    let mut best = vec![vec![f64::MIN; m + 1]; n + 1];
    let mut came = vec![vec![0u8; m + 1]; n + 1];
    for row in best.iter_mut() {
        row[0] = 0.0;
    }
    for i in 0..=n {
        for j in 1..=m {
            let mut top = f64::MIN;
            let mut how = 0u8;
            // the heard word has no partner
            if best[i][j - 1] > f64::MIN {
                top = best[i][j - 1] + GAP;
                how = 2;
            }
            if i > 0 {
                // paired with the lyric's word
                if best[i - 1][j - 1] > f64::MIN {
                    let value = best[i - 1][j - 1] + score(&lyric[i - 1].plain, &heard[j - 1]);
                    if value > top {
                        top = value;
                        how = 1;
                    }
                }
                // the lyric's word was not heard (inside the stretch)
                if best[i - 1][j] > f64::MIN {
                    let value = best[i - 1][j] + GAP;
                    if value > top {
                        top = value;
                        how = 3;
                    }
                }
            }
            best[i][j] = top;
            came[i][j] = how;
        }
    }
    // the lyric may end anywhere
    let mut end = 0;
    for i in 0..=n {
        if best[i][m] > best[end][m] {
            end = i;
        }
    }
    let (mut i, mut j) = (end, m);
    let mut found = Vec::new();
    while j > 0 {
        match came[i][j] {
            1 => {
                found.push((i - 1, j - 1));
                i -= 1;
                j -= 1;
            }
            3 => i -= 1,
            _ => j -= 1,
        }
    }
    found.reverse();
    found
}

/// Places the words `from..to` of the lyric (none of which has a time) between
/// `after` (when the word before them ends) and `before` (when the word after
/// them starts). Words on the line of the one before follow it at the pace of
/// speech; words on the line of the one after come up to it; whole lines in
/// between share what is left.
fn spread(words: &[Sung], from: usize, to: usize, after: f64, before: f64, line_before: usize, line_after: usize, out: &mut [(f64, f64)]) {
    let run = &words[from..to];
    let nat: Vec<f64> = run.iter().map(|w| natural(&w.text)).collect();
    let total: f64 = nat.iter().sum();
    let gap = (before - after).max(0.0);
    let proportional = |lo: usize, hi: usize, start: f64, end: f64, out: &mut [(f64, f64)]| {
        let weight: f64 = nat[lo..hi].iter().sum();
        let mut at = start;
        for k in lo..hi {
            let length = if weight > 0.0 { (end - start) * nat[k] / weight } else { 0.0 };
            out[from + k] = (at, at + length);
            at += length;
        }
    };
    if total >= gap || line_before == line_after {
        proportional(0, run.len(), after, before, out);
        return;
    }
    // the words on the line of the one before, then the ones on the line of
    // the one after, then the whole lines in the middle
    let first = run.iter().take_while(|w| w.line == line_before).count();
    let last = run.iter().rev().take_while(|w| w.line == line_after).count();
    let last_start = run.len() - last.min(run.len() - first);
    let mut at = after;
    for k in 0..first {
        out[from + k] = (at, at + nat[k]);
        at += nat[k];
    }
    let mut stop = before;
    for k in (last_start..run.len()).rev() {
        out[from + k] = (stop - nat[k], stop);
        stop -= nat[k];
    }
    if first < last_start {
        proportional(first, last_start, at, stop.max(at), out);
    }
}

/// The word as it is shown: without the comma or period it ends in.
fn shown(text: &str) -> String {
    let trimmed = text.trim_end_matches([',', '.', ';', ':']);
    if trimmed.is_empty() { text.to_owned() } else { trimmed.to_owned() }
}

/// A line of the lyric as a verse; one longer than [`LONGEST_LINE`] is cut in
/// two where the singer leaves the biggest silence near the middle, again if
/// need be.
fn cut_line(line: Vec<Word>, out: &mut Vec<Vec<Word>>) {
    if line.len() <= LONGEST_LINE {
        if !line.is_empty() {
            out.push(line);
        }
        return;
    }
    let n = line.len();
    let mut at = n / 2;
    let mut best = f64::MIN;
    for k in (n / 3)..=(n - n / 3) {
        let silence = line[k].0 - line[k - 1].1;
        let score = silence - ((k as f64) - (n as f64) / 2.0).abs() * 0.01;
        if score > best {
            best = score;
            at = k;
        }
    }
    let mut second = line;
    let first: Vec<Word> = second.drain(..at).collect();
    cut_line(first, out);
    cut_line(second, out);
}

/// `lyric`, whose lines are the verses, set to the time of `heard`: the
/// verses, each with its words timed. Only the stretch of the lyric that was
/// heard comes out (a clip of a song is a few of its lines). Nothing comes
/// out when the lyric and what was heard have nothing in common.
pub fn align(lyric: &str, heard: &[Word]) -> Vec<Vec<Word>> {
    let mut sung: Vec<Sung> = Vec::new();
    let mut lines = 0;
    for line in lyric.lines() {
        let mut any = false;
        for word in line.split_whitespace() {
            let letters = plain(word);
            if letters.is_empty() {
                continue;
            }
            sung.push(Sung {
                text: word.to_owned(),
                line: lines,
                plain: letters.chars().collect(),
            });
            any = true;
        }
        if any {
            lines += 1;
        }
    }
    let heard_plain: Vec<Vec<char>> = heard.iter().map(|word| plain(&word.2).chars().collect()).collect();
    if sung.is_empty() || heard.is_empty() {
        return Vec::new();
    }
    let mut found = pairs(&sung, &heard_plain);
    // The ends are only as sure as their words: a pair at either end on a
    // line where no pair looks alike is a stray word of the sound, not the
    // lyric.
    let alike = |&(i, j): &(usize, usize)| score(&sung[i].plain, &heard_plain[j]) > 0.0;
    let sure: Vec<usize> = found.iter().filter(|pair| alike(pair)).map(|&(i, _)| sung[i].line).collect();
    while found.first().is_some_and(|&(i, _)| !sure.contains(&sung[i].line)) {
        found.remove(0);
    }
    while found.last().is_some_and(|&(i, _)| !sure.contains(&sung[i].line)) {
        found.pop();
    }
    // Pairs of words that really are the same or near are the anchors; a
    // pairing of two different words only counts when it lies between
    // anchors, where position is all that is known.
    let (Some(&(first, _)), Some(&(last, _))) = (found.first(), found.last()) else {
        return Vec::new();
    };
    if !found
        .iter()
        .any(|&(i, j)| score(&sung[i].plain, &heard_plain[j]) > 0.0)
    {
        return Vec::new();
    }
    let mut times: Vec<Option<(f64, f64)>> = vec![None; sung.len()];
    for &(i, j) in &found {
        times[i] = Some((heard[j].0, heard[j].1));
    }
    let mut placed: Vec<(f64, f64)> = vec![(0.0, 0.0); sung.len()];
    let mut index = first;
    while index <= last {
        if let Some(time) = times[index] {
            placed[index] = time;
            index += 1;
            continue;
        }
        let from = index;
        while times[index].is_none() {
            index += 1;
        }
        let (after, line_before) = (placed[from - 1].1, sung[from - 1].line);
        let (before, line_after) = (times[index].map_or(after, |t| t.0), sung[index].line);
        spread(&sung, from, index, after, before, line_before, line_after, &mut placed);
    }
    // Each word ends by the time the next starts and starts after the last.
    let mut floor = f64::MIN;
    for i in first..=last {
        let start = placed[i].0.max(floor);
        let mut end = placed[i].1.max(start);
        if i < last {
            end = end.min(placed[i + 1].0.max(start));
        }
        placed[i] = (start, end);
        floor = start;
    }
    // The lines of the lyric are the verses; one longer than a line is cut.
    let mut verses_out: Vec<Vec<Word>> = Vec::new();
    let mut current: Vec<Word> = Vec::new();
    let mut line = sung[first].line;
    let flush = |current: &mut Vec<Word>, verses_out: &mut Vec<Vec<Word>>| {
        cut_line(std::mem::take(current), verses_out);
    };
    for i in first..=last {
        if sung[i].line != line {
            flush(&mut current, &mut verses_out);
            line = sung[i].line;
        }
        current.push((placed[i].0, placed[i].1, shown(&sung[i].text)));
    }
    flush(&mut current, &mut verses_out);
    verses_out
}

/// How well `lyric`, set to a sound as `verses` by [`align`], goes with what
/// was heard, 0 to 1: of its longer words, the ones heard, the same or
/// nearly, about where they were put. The right lyric over a song whisper
/// hears badly still has a good part of them; another song's has almost none,
/// since the little words any two songs share are not counted. When only a
/// few lines found a place it is measured against all that could have: the
/// words heard or the lyric's, whichever are fewer. `None` when there are too
/// few words to tell.
pub fn agreement(lyric: &str, verses: &[Vec<Word>], heard: &[Word]) -> Option<f64> {
    let long = |word: &str| -> Option<Vec<char>> {
        let letters: Vec<char> = plain(word).chars().collect();
        (letters.len() >= 4).then_some(letters)
    };
    let heard: Vec<(f64, Vec<char>)> =
        heard.iter().filter_map(|w| long(&w.2).map(|letters| (w.0, letters))).collect();
    let mut placed = 0usize;
    let mut found = 0usize;
    for word in verses.iter().flatten() {
        let Some(letters) = long(&word.2) else {
            continue;
        };
        placed += 1;
        let near = |(at, other): &(f64, Vec<char>)| {
            (at - word.0).abs() < 1.5 && distance(&letters, other) * 4 <= letters.len()
        };
        found += usize::from(heard.iter().any(near));
    }
    let given = lyric.split_whitespace().filter(|word| long(word).is_some()).count();
    let could = placed.max(given.min(heard.len()));
    (could >= 5).then(|| found as f64 / could as f64)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_right_lyric_agrees_and_another_does_not() {
        let sung = heard(&[
            ("sería", 0.3), ("una", 0.7), ("pena", 1.0), ("que", 2.1), ("no", 2.4), ("sea", 2.8), ("nada", 3.4), ("de", 3.9),
            ("esto", 4.1), ("yo", 6.3), ("me", 6.6), ("sé", 6.9), ("tus", 7.1), ("secreto", 7.4), ("dijimos", 9.1), ("cuento", 10.2),
        ]);
        let right = align(SONG, &sung);
        assert!(agreement(SONG, &right, &sung).unwrap() > 0.5, "{:?}", agreement(SONG, &right, &sung));
        let other = "La noche que te fuiste no volví\nBuscando una mirada me perdí\nCaminando tus calles yo cantaba\nMientras nadie de aquí me esperaba";
        let wrong = align(other, &sung);
        assert!(agreement(other, &wrong, &sung).is_some_and(|a| a < 0.12), "{:?}", agreement(other, &wrong, &sung));
        // spoken words, and a lyric that shares only the small ones with them
        let spoken = heard(&[
            ("Hola,", 0.1), ("esta", 0.6), ("es", 0.9), ("una", 1.1), ("prueba", 1.3), ("de", 1.7), ("subtítulos", 1.9),
            ("automáticos.", 2.7), ("Vamos", 4.0), ("a", 4.3), ("ver", 4.4), ("si", 4.7), ("cada", 4.9), ("palabra", 5.2),
            ("aparece", 5.7), ("justo", 6.2), ("cuando", 6.6), ("la", 7.0), ("digo", 7.1), ("en", 7.4), ("voz", 7.5), ("alta.", 7.8),
        ]);
        let wrong = align(other, &spoken);
        assert!(agreement(other, &wrong, &spoken).is_some_and(|a| a < 0.12), "{:?}", agreement(other, &wrong, &spoken));
        // a few seconds of a long song are enough
        let bit = heard(&[("yo", 6.3), ("me", 6.6), ("sé", 6.9), ("tus", 7.1), ("secretos", 7.4), ("dejemos", 9.0), ("de", 9.6), ("cuentos", 9.9), ("esta", 11.0), ("vez", 11.3), ("viendo", 12.0)]);
        assert!(agreement(SONG, &align(SONG, &bit), &bit).unwrap() > 0.5);
        assert!(agreement("hola", &[], &sung).is_none());
    }

    fn heard(words: &[(&str, f64)]) -> Vec<Word> {
        words
            .iter()
            .map(|(text, start)| (*start, *start + 0.3, (*text).to_owned()))
            .collect()
    }

    const SONG: &str = "Intro que no se oye aquí\n\
        Sería una pena que no se haga nada de esto\n\
        Yo me sé tus secretos\n\
        Dejémonos de cuentos\n\
        Esta vez, esta vez estás viendo\n\
        Ni al caso tus defectos\n\
        Solo lo hace perfecto\n\
        Ya lo ves, ya lo ves, ya lo ves\n\
        Otra estrofa que viene después";

    fn texts(verses: &[Vec<Word>]) -> Vec<String> {
        verses
            .iter()
            .map(|v| v.iter().map(|w| w.2.as_str()).collect::<Vec<_>>().join(" "))
            .collect()
    }

    #[test]
    fn the_right_words_take_the_times_of_the_wrong_ones_heard() {
        // what whisper heard over "Ya lo ves"
        let heard = heard(&[
            ("Sería", 0.3), ("una", 0.7), ("pena", 1.0), ("que", 2.1), ("no", 2.4), ("sea", 2.8),
            ("nada", 3.4), ("de", 3.9), ("esto,", 4.1),
            ("yo", 6.3), ("me", 6.6), ("sé", 6.9), ("tus", 7.1), ("secretos,", 7.4),
            ("dijimos", 9.1), ("no", 9.6), ("te", 9.9), ("puedes,", 10.2),
        ]);
        let verses = align(SONG, &heard);
        assert_eq!(
            texts(&verses),
            vec![
                "Sería una pena que no se haga nada de esto",
                "Yo me sé tus secretos",
                "Dejémonos de cuentos"
            ]
        );
        // each verse starts where its first heard word does
        assert!((verses[0][0].0 - 0.3).abs() < 1e-9);
        assert!((verses[1][0].0 - 6.3).abs() < 1e-9);
        assert!((verses[2][0].0 - 9.1).abs() < 1e-9);
        // the word that was not heard ("haga") sits between its neighbours
        let haga = verses[0].iter().find(|w| w.2 == "haga").unwrap();
        let se = verses[0].iter().find(|w| w.2 == "se").unwrap();
        let nada = verses[0].iter().find(|w| w.2 == "nada").unwrap();
        assert!(haga.0 >= se.0 && haga.1 <= nada.0 + 1e-9, "{se:?} {haga:?} {nada:?}");
    }

    #[test]
    fn times_never_run_backwards() {
        let heard = heard(&[("yo", 6.3), ("me", 6.6), ("secretos", 7.4), ("dijimos", 9.1)]);
        let verses = align(SONG, &heard);
        let all: Vec<&Word> = verses.iter().flatten().collect();
        assert!(all.windows(2).all(|p| p[1].0 >= p[0].0 && p[0].1 <= p[1].0 + 1e-9));
        assert!(all.iter().all(|w| w.1 >= w.0));
    }

    #[test]
    fn words_missed_in_a_verse_wait_close_to_it_not_across_the_pause() {
        // "secretos" is heard at 7.4; "dejémonos de cuentos" next at 9.1 with
        // nothing heard for the first of them: it comes up to the verse's
        // heard words and does not sit in the pause
        let heard = heard(&[("yo", 6.3), ("me", 6.6), ("sé", 6.9), ("tus", 7.1), ("secretos", 7.4), ("de", 9.6), ("cuentos", 9.9)]);
        let verses = align(SONG, &heard);
        let dejemonos = verses[1].iter().find(|w| w.2 == "Dejémonos").unwrap();
        assert!(dejemonos.0 > 8.9, "{dejemonos:?}");
    }

    #[test]
    fn a_lyric_with_nothing_in_common_makes_nothing() {
        let heard = heard(&[("hola", 1.0), ("mundo", 1.5)]);
        assert!(align(SONG, &heard).is_empty());
        assert!(align("", &heard).is_empty());
        assert!(align(SONG, &[]).is_empty());
    }

    #[test]
    fn a_line_longer_than_a_line_is_cut_in_two() {
        let words: Vec<Word> = (0..14).map(|i| (i as f64, i as f64 + 0.3, format!("w{i}"))).collect();
        let mut out = Vec::new();
        cut_line(words, &mut out);
        assert_eq!(out.len(), 2);
        assert!(out.iter().all(|v| v.len() <= LONGEST_LINE));
    }

    #[test]
    fn a_chorus_said_three_times_is_found_where_it_is_sung() {
        let heard = heard(&[("solo", 21.4), ("lo", 21.7), ("hace", 22.0), ("perfecto", 22.4), ("ya", 26.9), ("lo", 27.2), ("ves", 27.5), ("ya", 28.4), ("lo", 28.7), ("ves", 29.0)]);
        let verses = align(SONG, &heard);
        assert_eq!(texts(&verses), vec!["Solo lo hace perfecto", "Ya lo ves ya lo ves"]);
        assert!((verses[1][0].0 - 26.9).abs() < 1e-9);
    }
}

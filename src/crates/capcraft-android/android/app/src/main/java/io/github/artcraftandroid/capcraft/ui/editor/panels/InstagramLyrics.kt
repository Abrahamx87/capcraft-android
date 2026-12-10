package io.github.artcraftandroid.capcraft.ui.editor.panels

import org.json.JSONArray
import org.json.JSONObject

/*
 * The "Instagram" look for lyrics: the words of a phrase set in capitals at the top left, a line to
 * each stretch of words, one line big, the others medium or small; every word comes in grey as it is
 * sung and brightens to white. This file is the layout of a phrase; AutoCaptions.kt puts it on the
 * captions.
 */

/** The effect that brings a title's words in one after another; its Fade in and Starts at make them come in grey. */
internal const val LYRIC_WORDS = "capcraft.word-reveal"

/** Seconds a word takes to go from grey to white. */
private const val LYRIC_FADE = 0.3

/** How much of its light a word has the moment it is sung. */
private const val LYRIC_DIM = 0.35

/** The base size: the size of a small line, as a fraction of the frame's height. */
private const val LYRIC_SIZE = 0.035

/** The width the lines may take, as a fraction of the frame's width, and where their left edge sits. */
private const val LYRIC_BOX = 0.55
private const val LYRIC_LEFT = 0.23

/** Where the top of the first line sits, as a fraction of the frame's height. */
private const val LYRIC_TOP = 0.14

/** The baseline pitch, a fraction of the bigger of the two lines it sits between. */
private const val LYRIC_PITCH = 1.0

private const val SMALL = 1.0
private const val MEDIUM = 1.35
private const val HERO = 1.9

/** The font face's own measures, in ems: where the capitals' top is and how far the line reaches up and down. */
private const val CAP = 0.727
private const val ASCENT = 0.969
private const val DESCENT = 0.241

/** One line of a phrase: its words and how many times the base size it is set in. */
internal class LyricLine(val words: List<String>, var scale: Double)

/** Words that carry little: a line made of them is set small. */
private val LIGHT_WORDS = setOf(
    "a", "al", "con", "de", "del", "e", "el", "en", "es", "la", "las", "le", "les", "lo", "los", "me", "mi", "mis", "ni", "no", "o", "para",
    "pa", "por", "que", "se", "si", "sin", "su", "sus", "te", "ti", "tu", "tus", "u", "un", "una", "y", "ya", "yo", "tú", "él", "mí", "vas",
    "the", "an", "of", "to", "in", "on", "at", "is", "it", "and", "or", "my", "your", "i", "you", "me", "be", "so", "but", "for", "was",
)

private fun light(word: String): Boolean = word.lowercase().trim { !it.isLetterOrDigit() } in LIGHT_WORDS || word.length <= 2

/** How wide [text] is set, in ems: a capital in this face is about two thirds of its size, a space less than half that. */
private fun ems(text: String): Double = text.sumOf { if (it == ' ') 0.28 else 0.66 }

/**
 * The lines of a phrase: each word that carries meaning on a line of its own, the small words between
 * them together on one (a single small word goes with the word after it); the longest line of one word
 * is the big one, the other meaning-lines are medium, the small-word lines small. [height] over
 * [width] is the frame's, which says how wide a size runs.
 */
internal fun lyricLines(words: List<String>, heightOverWidth: Double): List<LyricLine> {
    val lines = ArrayList<LyricLine>()
    var run = ArrayList<String>()
    fun flush() {
        if (run.isNotEmpty()) lines.add(LyricLine(run.toList(), SMALL))
        run = ArrayList()
    }
    for (word in words) {
        if (light(word)) {
            run.add(word)
        } else if (run.size == 1) {
            // one small word leans on the one after it
            lines.add(LyricLine(listOf(run[0], word), MEDIUM))
            run = ArrayList()
        } else {
            flush()
            lines.add(LyricLine(listOf(word), MEDIUM))
        }
    }
    flush()
    // five lines at most: the closest pair of small ones fall together
    while (lines.size > 5) {
        var at = 0
        var least = Int.MAX_VALUE
        for (i in 0 until lines.size - 1) {
            val size = lines[i].words.size + lines[i + 1].words.size
            if (size < least) { least = size; at = i }
        }
        val joined = LyricLine(lines[at].words + lines[at + 1].words, maxOf(lines[at].scale, lines[at + 1].scale))
        lines[at] = joined
        lines.removeAt(at + 1)
    }
    // the big one: the longest word that is alone on its line, the first of them; a phrase with no such word is set medium
    val alone = lines.withIndex().filter { it.value.words.size == 1 && it.value.scale == MEDIUM }
    val hero = alone.maxByOrNull { it.value.words[0].length * 10 - it.index }
    if (hero != null) hero.value.scale = HERO
    else if (lines.size == 1 && lines[0].scale == SMALL) lines[0].scale = MEDIUM
    // no line wider than the box
    for (line in lines) {
        val widest = ems(line.words.joinToString(" ")) * LYRIC_SIZE * heightOverWidth
        if (widest > 0.0) line.scale = line.scale.coerceAtMost(LYRIC_BOX * 0.97 / widest).coerceAtLeast(0.5)
    }
    return lines
}

/** A phrase set out: its text (a line to each stretch) and the runs that make the lines their sizes. */
internal class LyricLayout(val content: String, val runs: JSONArray, val offsetX: Double, val offsetY: Double)

/** [words] laid out for a frame whose height over width is [heightOverWidth]. */
internal fun lyricLayout(words: List<String>, heightOverWidth: Double): LyricLayout {
    val lines = lyricLines(words, heightOverWidth)
    val content = StringBuilder()
    val runs = JSONArray()
    for ((row, line) in lines.withIndex()) {
        if (row > 0) content.append('\n')
        val start = content.codePointCount(0, content.length)
        content.append(line.words.joinToString(" "))
        val end = content.codePointCount(0, content.length)
        if (line.scale != 1.0 && end > start) {
            runs.put(JSONObject().put("start", start).put("end", end).put("fontScale", line.scale))
        }
    }
    // The block is as the engine sets it: a left edge on the clip's position, centred in the frame's height.
    // Its height is the pitches (each the bigger of the two lines it sits between) and the first line's
    // reach above its baseline and the last one's below it.
    var drop = 0.0
    for (row in 1 until lines.size) drop += LYRIC_PITCH * maxOf(lines[row - 1].scale, lines[row].scale) * LYRIC_SIZE
    val first = lines.first().scale * LYRIC_SIZE
    val last = lines.last().scale * LYRIC_SIZE
    val block = drop + ASCENT * first + DESCENT * last
    val offsetY = LYRIC_TOP - (1.0 - block) / 2.0 - (ASCENT - CAP) * first
    // the box is a little wider than the lines, so its left edge is the frame's half less the box
    val offsetX = LYRIC_LEFT - (1.0 - LYRIC_BOX).coerceAtMost(0.5)
    return LyricLayout(content.toString(), runs, offsetX, offsetY)
}

/** The words of a caption's text, however it is broken into lines. */
internal fun lyricWords(content: String): List<String> = content.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }

/** Put the Instagram look on one caption's [text] (its style, changed here) and [chain] (its effects, returned). */
internal fun dressLyric(text: JSONObject, chain: JSONArray, seconds: Double, heightOverWidth: Double): Pair<LyricLayout, JSONArray> {
    val layout = lyricLayout(lyricWords(text.optString("content")), heightOverWidth)
    text.put("content", layout.content)
    text.put("runs", layout.runs)
    text.put("textCase", "upper")
    text.put("align", "left")
    text.put("maxWidth", LYRIC_BOX)
    text.put("maxHeight", 0.0)
    text.put("fontSize", LYRIC_SIZE)
    text.put("lineHeight", LYRIC_PITCH)
    text.put("tracking", -0.001)
    text.put("italic", false)
    // the words come in grey, from the time they are sung
    var span = seconds * 1.15
    for (i in 0 until chain.length()) {
        val link = chain.getJSONObject(i)
        if (link.optString("id") == LYRIC_WORDS) link.optJSONObject("params")?.optDouble("span")?.takeIf { it > 0 }?.let { span = it }
    }
    val params = JSONObject().put("span", span.coerceIn(0.1, 30.0)).put("karaoke", 0).put("fade", LYRIC_FADE).put("dim", LYRIC_DIM)
    return layout to chainWith(chain, mapOf(LYRIC_WORDS to params))
}

/** True when a caption's effects carry the grey-to-white way of coming in: the Instagram look is on it. */
internal fun lyricDressed(chain: JSONArray?): Boolean {
    chain ?: return false
    for (i in 0 until chain.length()) {
        val link = chain.getJSONObject(i)
        if (link.optString("id") == LYRIC_WORDS && (link.optJSONObject("params")?.optDouble("fade", 0.0) ?: 0.0) > 0.0) return true
    }
    return false
}

/** Take the Instagram look off one caption: one line again, in the captions' own place and size. Returns the chain without its fade. */
internal fun undressLyric(text: JSONObject, chain: JSONArray): JSONArray {
    text.put("content", lyricWords(text.optString("content")).joinToString(" "))
    text.remove("runs")
    text.put("textCase", "original")
    text.put("align", "center")
    text.put("maxWidth", 0.8)
    text.put("lineHeight", 1.2)
    text.put("tracking", 0.0)
    text.put("fontSize", 0.034)
    val out = JSONArray()
    for (i in 0 until chain.length()) {
        val link = JSONObject(chain.getJSONObject(i).toString())
        if (link.optString("id") == LYRIC_WORDS) link.optJSONObject("params")?.apply { remove("fade"); remove("dim") }
        out.put(link)
    }
    return out
}

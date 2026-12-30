package io.github.artcraftandroid.capcraft.lyrics

/**
 * Letra al ritmo: los toques de la persona hechos frases con principio y final. Aquí no hay nada de Android, para poder
 * probarlo solo.
 */
object TapTimes {
    /** Un toque: ahí empieza la frase que sigue o, con [silence], se calla la que sonaba. */
    data class Mark(val atUs: Long, val silence: Boolean)

    data class Phrase(val startUs: Long, val endUs: Long, val text: String)

    /** Lo que tarda el dedo desde que se oye la frase. */
    private const val REACTION_US = 90_000L

    /** Una frase no dura menos que esto. */
    private const val SHORTEST_US = 120_000L

    /** Sin otro toque, una frase se queda esto y no hasta el final de la canción. */
    private const val LONGEST_US = 5_000_000L

    /** Los renglones que dicen algo; los de corchetes ([Coro]) son notas y no se cantan. */
    fun lines(lyric: String): List<String> =
        lyric.lines().map { it.trim().replace(Regex("\\s+"), " ") }.filter { it.isNotEmpty() && !Regex("""^\[.*]$|^\(.*\)$""").matches(it) }

    /** Cuándo empezó lo que se marcó con la canción en [playheadUs], siempre después del toque anterior. */
    fun heard(playheadUs: Long, lastUs: Long): Long = (playheadUs - REACTION_US).coerceAtLeast(if (lastUs > 0) lastUs + SHORTEST_US else 0L)

    fun phrases(lines: List<String>, marks: List<Mark>, totalUs: Long): List<Phrase> {
        val out = ArrayList<Phrase>()
        var said = 0
        marks.forEachIndexed { i, m ->
            if (m.silence) return@forEachIndexed
            val text = lines.getOrNull(said++) ?: return@forEachIndexed
            val until = marks.getOrNull(i + 1)?.atUs ?: totalUs
            // un milisegundo de aire: dos textos pegados en la misma fila no chocan
            val end = minOf(until - 1_000L, m.atUs + LONGEST_US, totalUs)
            if (end - m.atUs >= 50_000L) out += Phrase(m.atUs, end, text)
        }
        return out
    }

    fun srt(phrases: List<Phrase>): String = phrases.withIndex().joinToString("\n\n") { (i, p) ->
        "${i + 1}\n${stamp(p.startUs)} --> ${stamp(p.endUs)}\n${p.text}"
    } + "\n"

    private fun stamp(us: Long): String {
        val ms = us / 1000
        return "%02d:%02d:%02d,%03d".format(java.util.Locale.US, ms / 3_600_000, ms / 60_000 % 60, ms / 1000 % 60, ms % 1000)
    }
}

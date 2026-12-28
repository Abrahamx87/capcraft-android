package io.github.artcraftandroid.capcraft.lyrics

/**
 * La Guía de letra: qué palabras de un archivo .lrc van en cada texto del proyecto.
 *
 * Una plantilla de lyric video trae sus textos ya puestos a tiempo ("FRASE 12"): cada uno empieza
 * cuando se canta su primera palabra. Con los tiempos del .lrc, cada palabra le toca al último texto
 * que empezó y sigue en pantalla. No depende de nombres ni de una plantilla en particular.
 *
 * Aquí no hay nada de Android, para poder probarlo solo.
 */
object LyricGuide {
    /** Una palabra cantada y cuándo empieza. */
    data class Word(val atUs: Long, val text: String)

    /** Un texto del proyecto, tal como está. */
    data class Clip(
        val id: String,
        val startUs: Long,
        val endUs: Long,
        val text: String,
        val font: String = "",
        val size: Double = 0.0,
        /** Se dibuja en mayúsculas. */
        val upper: Boolean = false,
    )

    /** Una caja por llenar: un texto, o varios iguales que salen a la vez (arriba y abajo). */
    data class Box(val ids: List<String>, val startUs: Long, val endUs: Long, val now: String, val words: String) {
        /** Con qué se guardan las correcciones de esta caja. */
        val key: String get() = ids.first()
    }

    /** Las cajas que se ven juntas y se van juntas. */
    data class Phrase(val number: Int, val startUs: Long, val endUs: Long, val boxes: List<Box>) {
        /** Un momento en que ya se ven todas sus cajas, para mostrar la frase. */
        val showUs: Long get() {
            val last = boxes.maxOf { it.startUs }
            return last + minOf(450_000L, (endUs - last) * 6 / 10)
        }
    }

    private val WORD_TAG = Regex("""<(\d+):(\d+(?:[.:]\d+)?)>([^<\[\r\n]*)""")
    private val LINE_TAG = Regex("""\[(\d+):(\d+(?:[.:]\d+)?)]""")

    private fun us(minutes: String, seconds: String): Long =
        minutes.toLong() * 60_000_000L + Math.round(seconds.replace(':', '.').toDouble() * 1_000_000.0)

    /** Si el archivo trae el tiempo de cada palabra, o solo el de cada renglón. */
    fun wordTimed(lrc: String): Boolean = WORD_TAG.containsMatchIn(lrc)

    /**
     * Las palabras de un .lrc en orden. Si solo trae el tiempo de cada renglón, sus palabras se
     * reparten hasta el renglón siguiente según su largo (aproximado).
     */
    fun parse(lrc: String): List<Word> = withoutCredits(read(lrc))

    /**
     * Las transcripciones automáticas inventan un crédito de subtítulos donde ya no se canta
     * ("Subtítulos realizados por la comunidad de Amara.org"): no es letra y caería en los títulos.
     */
    private fun withoutCredits(words: List<Word>): List<Word> {
        val end = words.indexOfFirst { it.text.contains("amara.org", ignoreCase = true) }
        if (end < 0) return words
        val from = (end downTo maxOf(0, end - 8)).firstOrNull { words[it].text.startsWith("subt", ignoreCase = true) } ?: end
        return words.filterIndexed { i, _ -> i !in from..end }
    }

    private fun read(lrc: String): List<Word> {
        if (wordTimed(lrc)) {
            return WORD_TAG.findAll(lrc)
                .flatMap { m ->
                    val at = us(m.groupValues[1], m.groupValues[2])
                    m.groupValues[3].trim().split(Regex("\\s+")).filter { it.isNotBlank() }.map { Word(at, it) }
                }
                .sortedBy { it.atUs }.toList()
        }
        val lines = lrc.lines().flatMap { line ->
            val tags = LINE_TAG.findAll(line).toList()
            val said = line.replace(LINE_TAG, " ").trim()
            tags.map { us(it.groupValues[1], it.groupValues[2]) to said }
        }.sortedBy { it.first }
        return lines.flatMapIndexed { i, (at, said) ->
            val words = said.split(Regex("\\s+")).filter { it.isNotBlank() }
            // lo que dura el renglón: hasta el siguiente, sin pasar de lo que se tarda en cantarlo
            val sung = words.sumOf { it.length + 1 } * 90_000L
            val span = minOf(lines.getOrNull(i + 1)?.let { it.first - at } ?: sung, sung)
            val total = words.sumOf { it.length + 1 }.coerceAtLeast(1)
            var before = 0
            words.map { w -> Word(at + span * before / total, w).also { before += w.length + 1 } }
        }
    }

    /** Las palabras como se escriben en una caja: sin la puntuación de los cortes. */
    fun clean(words: String, upper: Boolean): String {
        val plain = words.replace(Regex("[,.;:]+(?=\\s|$)"), "").replace(Regex("\\s+"), " ").trim()
        return if (upper) plain.uppercase() else plain
    }

    /** Si una caja ya dice eso, sin fijarse en mayúsculas ni en espacios. */
    fun same(a: String, b: String): Boolean =
        a.replace(Regex("\\s+"), " ").trim().equals(b.replace(Regex("\\s+"), " ").trim(), ignoreCase = true)

    /** Un texto más largo que esto no es una frase: es una marca de agua o un título fijo. */
    private const val LONGEST = 15_000_000L
    /** Una palabra puede empezar esto antes que su caja (los tiempos vienen redondeados). */
    private const val EARLY = 15_000L

    /** Las frases del proyecto con lo que dice el .lrc para cada caja. */
    fun phrases(clips: List<Clip>, words: List<Word>): List<Phrase> {
        val sorted = clips.filter { it.endUs - it.startUs <= LONGEST }.sortedBy { it.startUs }
        // la misma palabra puesta dos veces: mismo tipo de letra y tamaño, empiezan casi juntas y se van juntas
        val groups = mutableListOf<MutableList<Clip>>()
        for (c in sorted) {
            val twin = groups.lastOrNull { g ->
                val o = g.first()
                c.startUs - o.startUs <= 200_000L && kotlin.math.abs(c.endUs - o.endUs) <= 60_000L &&
                    c.font == o.font && kotlin.math.abs(c.size - o.size) < 1e-6 && same(c.text, o.text)
            }
            if (twin != null) twin.add(c) else groups.add(mutableListOf(c))
        }
        val said = groups.map { StringBuilder() }
        for (w in words) {
            var best = -1
            for (i in groups.indices) {
                val c = groups[i].first()
                if (c.startUs > w.atUs + EARLY) break
                if (c.endUs > w.atUs && (best < 0 || c.startUs >= groups[best].first().startUs)) best = i
            }
            if (best >= 0) said[best].append(w.text).append(' ')
        }
        val boxes = groups.mapIndexed { i, g ->
            val c = g.first()
            Box(g.map { it.id }, c.startUs, g.maxOf { it.endUs }, c.text, clean(said[i].toString(), c.upper))
        }
        val together = mutableListOf<MutableList<Box>>()
        for (b in boxes) {
            val open = together.lastOrNull()
            if (open != null && b.startUs < open.first().endUs && kotlin.math.abs(b.endUs - open.first().endUs) <= 60_000L) open.add(b)
            else together.add(mutableListOf(b))
        }
        return together.filter { p -> p.any { it.words.isNotEmpty() } }
            .mapIndexed { i, p -> Phrase(i + 1, p.first().startUs, p.maxOf { it.endUs }, p) }
    }

    /** La frase que está en pantalla en un momento, o la última que empezó antes; -1 si ninguna. */
    fun at(phrases: List<Phrase>, us: Long): Int = phrases.indexOfLast { it.startUs <= us + EARLY }
}

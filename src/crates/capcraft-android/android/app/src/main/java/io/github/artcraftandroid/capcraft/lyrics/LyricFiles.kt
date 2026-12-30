package io.github.artcraftandroid.capcraft.lyrics

import io.github.artcraftandroid.capcraft.lyrics.LyricGuide.Word
import java.io.ByteArrayInputStream
import java.util.zip.ZipInputStream
import org.json.JSONArray
import org.json.JSONObject

/**
 * Los archivos de letra que la Guía sabe leer. Se reconocen por lo que traen dentro y no por su nombre,
 * porque en Android muchas veces llegan sin extensión o con otra.
 *
 * Con tiempos: LRC, SRT, VTT, SBV, ASS/SSA, TTML, JSON (Whisper, LRCLIB, Spotify, YouTube), tablas TSV y CSV, y
 * texto con el minuto al inicio de cada renglón. Todos se vuelven un .lrc, que es lo que guarda el proyecto.
 * Sin tiempos: texto, Word, OpenDocument y RTF (el PDF lo abre Android): de esos sale la letra sola.
 *
 * Aquí no hay nada de la app, para poder probarlo solo.
 */
object LyricFiles {
    sealed interface Lyric {
        /** Letra con tiempos, como .lrc. [exact]: trae el de cada palabra, y no solo el de cada renglón. */
        data class Timed(val lrc: String, val exact: Boolean) : Lyric
        /** Solo la letra: hay que oír la canción para saber cuándo va cada palabra. */
        data class Plain(val text: String) : Lyric
        /** Es un PDF: su texto se saca con Android y vuelve aquí por [text]. */
        data object Pdf : Lyric
        /** No hay letra que se pueda leer. */
        data object None : Lyric
    }

    /** Un renglón con sus tiempos en microsegundos, y sus palabras si cada una trae el suyo. */
    private class Line(val from: Long, val to: Long, val text: String, val words: List<Word> = emptyList())

    fun read(bytes: ByteArray): Lyric {
        if (bytes.size > 4 && bytes[0] == 'P'.code.toByte() && bytes[1] == 'K'.code.toByte()) return office(bytes)?.let(::text) ?: Lyric.None
        val head = String(bytes, 0, minOf(bytes.size, 1024), Charsets.ISO_8859_1)
        if ("%PDF-" in head) return Lyric.Pdf
        val said = decode(bytes) ?: return Lyric.None
        return text(if (said.trimStart().startsWith("{\\rtf")) rtf(said) else said)
    }

    /** Lo que dice un archivo de texto, en UTF-8, UTF-16 o la codificación vieja de Windows; null si no es texto. */
    private fun decode(bytes: ByteArray): String? {
        fun starts(vararg b: Int) = bytes.size >= b.size && b.indices.all { bytes[it] == b[it].toByte() }
        val text = when {
            starts(0xFF, 0xFE) -> String(bytes, Charsets.UTF_16LE)
            starts(0xFE, 0xFF) -> String(bytes, Charsets.UTF_16BE)
            else -> String(bytes, Charsets.UTF_8).let { if ('\uFFFD' in it) String(bytes, charset("windows-1252")) else it }
        }.removePrefix("\uFEFF")
        // una foto, una canción o un .doc viejo están llenos de signos que ningún texto lleva
        val odd = text.count { it < ' ' && it != '\n' && it != '\r' && it != '\t' && it != '\u000C' }
        return if (text.isBlank() || odd > text.length / 200) null else text
    }

    /** La letra que hay en un texto, con o sin tiempos. */
    fun text(raw: String): Lyric {
        val text = raw.replace("\r\n", "\n").replace('\r', '\n').replace(Regex("[\u200B-\u200D\u2060\uFEFF]"), "").replace('\u00A0', ' ')
        val start = text.trimStart()
        if (start.startsWith("{") || start.startsWith("[{")) runCatching { json(start) }.getOrNull()?.let { return it }
        val lines = when {
            Regex("""<tt[\s>:]""").containsMatchIn(start) -> ttml(text)
            Regex("""(?m)^Dialogue:""").containsMatchIn(text) -> ass(text)
            ARROW.containsMatchIn(text) -> cues(text)
            Regex("""(?m)^\d+:\d\d:\d\d[.,]\d+,\d+:\d\d:\d\d[.,]\d+\s*$""").containsMatchIn(text) -> sbv(text)
            else -> null
        }
        if (lines != null) return timed(lines)
        lrc(text)?.let { return it }
        table(text)?.let { return timed(it) }
        minutes(text)?.let { return timed(it) }
        return plain(text)
    }

    // ── De renglones con tiempo a .lrc ──

    private fun timed(found: List<Line>): Lyric {
        val seen = HashSet<Pair<Long, String>>()
        val lines = found.filter { it.text.any(Char::isLetterOrDigit) || it.words.isNotEmpty() }
            // los .ass de karaoke repiten el renglón en varias capas, una por efecto
            .filter { seen.add(it.from to it.text.trim().ifEmpty { it.words.joinToString(" ") { w -> w.text } }) }
            .sortedBy { it.from }
        val out = lines.map { l -> l.words.ifEmpty { spread(l) } }.map { ws -> ws.filter { it.text.any(Char::isLetterOrDigit) } }.filter { it.isNotEmpty() }
        if (out.isEmpty()) return Lyric.None
        // un subtítulo de una sola palabra ya dice cuándo va esa palabra
        val exact = lines.count { it.words.isNotEmpty() || said(it.text).size <= 1 } * 10 >= lines.size * 8
        return Lyric.Timed(lrcOf(out), exact)
    }

    /** Las palabras de un renglón repartidas en lo que dura, según su largo. */
    private fun spread(line: Line): List<Word> {
        val words = said(line.text)
        val letters = words.sumOf { it.length + 1 }.coerceAtLeast(1)
        val span = if (line.to > line.from) minOf(line.to - line.from, letters * 90_000L) else letters * 90_000L
        var before = 0
        return words.map { w -> Word(line.from + span * before / letters, w).also { before += w.length + 1 } }
    }

    private fun said(text: String): List<String> =
        text.replace(SOUND, " ").replace(Regex("[♪♫♬]"), " ").trim().removePrefix("- ").split(Regex("\\s+")).filter { w -> w.any(Char::isLetterOrDigit) }

    /** Lo que un subtítulo anota y no se canta: [Música], (Aplausos). */
    private val SOUND = Regex("""\[[^\]\d]*]|\((?i:m[úu]sica|music|aplausos|applause|risas|instrumental)[^)]*\)""")

    /** Palabras con su tiempo, un renglón por lista, escritas como .lrc. */
    fun lrcOf(lines: List<List<Word>>): String = lines.joinToString("\n") { line ->
        "[${stamp(line.first().atUs)}]" + line.joinToString("") { " <${stamp(it.atUs)}>" + it.text.replace(Regex("[<>\\[\\]]"), "") }
    }

    private fun stamp(us: Long): String {
        val ms = us.coerceAtLeast(0) / 1000
        return "%02d:%02d.%03d".format(java.util.Locale.ROOT, ms / 60_000, ms / 1000 % 60, ms % 1000)
    }

    // ── Tiempos ──

    /** Un tiempo escrito "1:02:03.4", "2:03,4" o "3.4", en microsegundos. */
    private fun clock(text: String): Long? {
        val parts = text.trim().replace(',', '.').split(':')
        if (parts.size > 3) return null
        var seconds = 0.0
        for (p in parts) seconds = seconds * 60 + (p.toDoubleOrNull() ?: return null)
        return Math.round(seconds * 1e6)
    }

    private const val TIME = """(?:\d+:)?\d{1,2}:\d{1,2}(?:[.,]\d+)?"""
    private val ARROW = Regex("""(?m)^\s*($TIME)\s*-->\s*($TIME)""")

    // ── SRT y VTT ──

    private fun cues(text: String): List<Line> {
        class Cue(val from: Long, val to: Long, val body: MutableList<String> = mutableListOf())
        val cues = mutableListOf<Cue>()
        var open: Cue? = null
        for (line in text.lines()) {
            val m = ARROW.find(line)
            if (m != null) {
                // el número de un subtítulo que venía pegado al anterior, sin renglón vacío entre los dos
                open?.body?.let { if (it.lastOrNull()?.trim()?.toIntOrNull() != null) it.removeAt(it.lastIndex) }
                open = Cue(clock(m.groupValues[1]) ?: continue, clock(m.groupValues[2]) ?: continue).also { cues += it }
            } else if (line.isBlank()) open = null
            else open?.body?.add(line)
        }
        // YouTube marca cada palabra dentro del renglón, y vuelve a mostrar el anterior sin marcas: ese sobra
        val inner = Regex("""<($TIME)>""")
        val marked = cues.any { c -> c.body.any(inner::containsMatchIn) }
        return cues.mapNotNull { c ->
            if (!marked) return@mapNotNull Line(c.from, c.to, untag(c.body.joinToString(" ")))
            val body = c.body.filter(inner::containsMatchIn).joinToString(" ").ifEmpty { return@mapNotNull null }
            val words = mutableListOf<Word>()
            var at = c.from
            var from = 0
            for (m in inner.findAll(body) + null) {
                said(untag(body.substring(from, m?.range?.first ?: body.length))).forEach { words += Word(at, it) }
                if (m != null) {
                    at = clock(m.groupValues[1]) ?: at
                    from = m.range.last + 1
                }
            }
            Line(c.from, c.to, "", words)
        }
    }

    private fun untag(text: String) = entities(text.replace(Regex("""<[^>]*>|\{\\[^}]*\}"""), ""))

    private fun entities(text: String): String = if ('&' !in text) text else
        Regex("""&(#x?[0-9a-fA-F]+|\w+);""").replace(text) { m ->
            val name = m.groupValues[1]
            when {
                name.startsWith("#x") -> name.drop(2).toIntOrNull(16)?.let { String(Character.toChars(it)) }
                name.startsWith("#") -> name.drop(1).toIntOrNull()?.let { String(Character.toChars(it)) }
                else -> mapOf("amp" to "&", "lt" to "<", "gt" to ">", "quot" to "\"", "apos" to "'", "nbsp" to " ")[name]
            } ?: m.value
        }

    private fun sbv(text: String): List<Line> = text.split(Regex("\\n\\s*\\n")).mapNotNull { block ->
        val rows = block.trim().lines()
        val times = rows.first().split(',')
        if (times.size != 2) return@mapNotNull null
        Line(clock(times[0]) ?: return@mapNotNull null, clock(times[1]) ?: return@mapNotNull null, untag(rows.drop(1).joinToString(" ")))
    }

    // ── ASS / SSA, también de karaoke ──

    private fun ass(text: String): List<Line> {
        var columns = listOf("layer", "start", "end", "style", "name", "marginl", "marginr", "marginv", "effect", "text")
        var events = false
        val out = mutableListOf<Line>()
        for (line in text.lines()) {
            when {
                line.startsWith("[") -> events = line.trim().equals("[Events]", ignoreCase = true)
                events && line.startsWith("Format:") -> columns = line.substringAfter(':').split(',').map { it.trim().lowercase() }
                line.startsWith("Dialogue:") -> {
                    val cells = line.substringAfter(':').split(",", limit = columns.size)
                    fun cell(name: String) = cells.getOrNull(columns.indexOf(name))
                    val from = cell("start")?.let(::clock) ?: continue
                    val to = cell("end")?.let(::clock) ?: continue
                    val body = cell("text").orEmpty().replace("\\N", " ").replace("\\n", " ").replace("\\h", " ")
                    // {\k25}: lo que dura cada sílaba, en centésimas
                    val beats = Regex("""\{[^}]*\\(?:k|K|kf|ko)(\d+)[^}]*\}([^{]*)""").findAll(body).toList()
                    val sung = mutableListOf<Pair<Long, String>>()
                    var at = from
                    for (b in beats) {
                        sung += at to b.groupValues[2]
                        at += b.groupValues[1].toLong() * 10_000
                    }
                    val plain = body.replace(Regex("""\{[^}]*\}"""), "")
                    // con un dibujo ({\p1}) no hay letra
                    if (!Regex("""\\p[1-9]""").containsMatchIn(body)) out += Line(from, to, plain, syllables(sung))
                }
            }
        }
        return out
    }

    /** Sílabas con su tiempo, juntas en palabras: la palabra acaba donde hay un espacio. */
    private fun syllables(parts: List<Pair<Long, String>>): List<Word> {
        val out = mutableListOf<Word>()
        val word = StringBuilder()
        var at = 0L
        for ((time, text) in parts) {
            for (c in text) {
                if (c.isWhitespace()) {
                    if (word.isNotEmpty()) out += Word(at, word.toString())
                    word.clear()
                } else {
                    if (word.isEmpty()) at = time
                    word.append(c)
                }
            }
        }
        if (word.isNotEmpty()) out += Word(at, word.toString())
        return out
    }

    // ── TTML (Apple Music y otros) ──

    private fun ttml(text: String): List<Line> {
        fun attr(tag: String, name: String) = Regex("""\s$name\s*=\s*["']([^"']*)["']""").find(tag)?.groupValues?.get(1)
        fun time(t: String?): Long? = when {
            t == null -> null
            t.endsWith("ms") -> t.dropLast(2).toDoubleOrNull()?.let { Math.round(it * 1000) }
            t.endsWith("s") -> t.dropLast(1).toDoubleOrNull()?.let { Math.round(it * 1e6) }
            // el cuarto número son cuadros, no fracción de segundo: se deja en el segundo
            t.count { it == ':' } == 3 -> clock(t.substringBeforeLast(':'))
            else -> clock(t)
        }
        return Regex("""(?s)<(?:\w+:)?p(\s[^>]*)>(.*?)</(?:\w+:)?p>""").findAll(text).mapNotNull { p ->
            val from = time(attr(p.groupValues[1], "begin"))
            val to = time(attr(p.groupValues[1], "end")) ?: from?.let { f -> time(attr(p.groupValues[1], "dur"))?.plus(f) }
            val body = p.groupValues[2].replace(Regex("""<(?:\w+:)?br\s*/?>"""), " ")
            val parts = mutableListOf<Pair<Long, String>>()
            var at = from ?: 0L
            var last = 0
            var spans = 0
            // el texto entre las etiquetas también cuenta: ahí va el espacio que separa dos palabras
            for (tag in Regex("""<(/?)(?:\w+:)?(\w+)((?:\s[^>]*)?)>""").findAll(body)) {
                parts += at to entities(body.substring(last, tag.range.first))
                last = tag.range.last + 1
                if (tag.groupValues[1].isEmpty()) time(attr(tag.groupValues[3], "begin"))?.let { at = it; spans++ }
            }
            parts += at to entities(body.substring(last))
            val plain = entities(body.replace(Regex("<[^>]*>"), ""))
            if (spans > 0) Line(from ?: parts.first { it.second.isNotBlank() }.first, to ?: 0L, plain, syllables(parts))
            else Line(from ?: return@mapNotNull null, to ?: 0L, plain)
        }.toList()
    }

    // ── LRC ──

    private val TAG = Regex("""\[(\d+:\d+(?:[.:]\d+)?)]""")

    private fun lrc(text: String): Lyric? {
        val tagged = text.lines().count { TAG.containsMatchIn(it) }
        val exact = LyricGuide.wordTimed(text)
        if (tagged < 2 && !exact) return null
        // [offset:+200]: la letra sale 200 ms antes de lo que dicen sus tiempos
        val offset = Regex("""(?i)\[offset:\s*([+-]?\d+)\s*]""").find(text)?.groupValues?.get(1)?.toLongOrNull() ?: 0L
        // [00:01.00]Una [00:01.40]palabra: el tiempo de cada una entre corchetes, no el renglón repetido
        val inline = !exact && text.lines().any { l -> TAG.findAll(l).drop(1).any { t -> l.substring(0, t.range.first).replace(TAG, "").isNotBlank() && t.range.last < l.trimEnd().lastIndex } }
        if (inline) {
            val lines = text.lines().mapNotNull { l ->
                val tags = TAG.findAll(l).toList()
                val parts = tags.mapIndexed { i, t ->
                    LyricGuide.parse(t.value + "x").first().atUs to l.substring(t.range.last + 1, tags.getOrNull(i + 1)?.range?.first ?: l.length)
                }
                syllables(parts).takeIf { it.isNotEmpty() }
            }.map { ws -> ws.map { Word(it.atUs - offset * 1000, it.text) } }
            return if (lines.isEmpty()) Lyric.None else Lyric.Timed(lrcOf(lines), true)
        }
        val words = LyricGuide.parse(text)
        if (words.isEmpty()) return Lyric.None
        if (offset == 0L) return Lyric.Timed(text, exact)
        return Lyric.Timed(lrcOf(words.map { Word(it.atUs - offset * 1000, it.text) }.chunked(8)), exact)
    }

    // ── Tablas y texto con minutos ──

    /** "inicio, fin, texto" en columnas: Whisper (milésimas, con encabezado) o las etiquetas de Audacity (segundos). */
    private fun table(text: String): List<Line>? {
        val rows = text.lines().filter { it.isNotBlank() }
        for (mark in listOf('\t', ',', ';')) {
            val header = rows.first().lowercase().replace("\"", "").split(mark).map { it.trim() }
            val named = header.firstOrNull() == "start" && "text" in header
            val out = (if (named) rows.drop(1) else rows).mapNotNull { row ->
                val cells = row.split(mark, limit = 3)
                val from = cells.getOrNull(0)?.trim()?.trim('"')?.replace(',', '.')?.toDoubleOrNull() ?: return@mapNotNull null
                val to = cells.getOrNull(1)?.trim()?.trim('"')?.replace(',', '.')?.toDoubleOrNull() ?: return@mapNotNull null
                val said = cells.getOrNull(2)?.trim()?.removeSurrounding("\"")?.replace("\"\"", "\"") ?: return@mapNotNull null
                Triple(from, to, said)
            }
            val expected = if (named) rows.size - 1 else rows.size
            if (out.size < (if (named) 1 else 2) || out.size * 10 < expected * 7) continue
            // las milésimas van sin punto; los segundos, con él
            val unit = if (rows.drop(1).none { it.split(mark).first().contains('.') } && out.maxOf { it.second } > 1000) 1e3 else 1e6
            return out.map { (a, b, said) -> Line(Math.round(a * unit), Math.round(b * unit), said) }
        }
        return null
    }

    /** Letra con el minuto al inicio de cada renglón: "0:12 Me pegué un lineazo". */
    private fun minutes(text: String): List<Line>? {
        val rows = text.lines().filter { it.isNotBlank() }
        val found = rows.mapNotNull { row ->
            val m = Regex("""^\s*[(\[]?($TIME)[)\]]?\s*[-–—:|]?\s+(\S.*)$""").find(row) ?: return@mapNotNull null
            (clock(m.groupValues[1]) ?: return@mapNotNull null) to m.groupValues[2]
        }
        if (found.size < 2 || found.size * 2 < rows.size) return null
        return found.mapIndexed { i, (at, said) -> Line(at, found.getOrNull(i + 1)?.first ?: 0L, said) }
    }

    // ── JSON ──

    private fun json(text: String): Lyric? {
        val root: Any = if (text.startsWith("[")) JSONArray(text) else JSONObject(text)
        // LRCLIB guarda un .lrc entero dentro
        (root as? JSONObject ?: (root as JSONArray).optJSONObject(0))?.let { o ->
            o.optString("syncedLyrics").takeIf { it.isNotBlank() && it != "null" }?.let { return text(it) }
            o.optString("plainLyrics").takeIf { it.isNotBlank() && it != "null" }?.let { return plain(it) }
        }
        val list = root as? JSONArray ?: rows(root as JSONObject) ?: return null
        val all = (0 until list.length()).mapNotNull { list.optJSONObject(it) }
        // los segundos llevan punto; en milésimas, no
        val whole = all.map { it.opt("start") }.all { it is Int || it is Long } && all.any { it.optDouble("start", 0.0) > 1000 }
        fun at(o: JSONObject, vararg names: String): Long? = names.firstNotNullOfOrNull { n ->
            val v = o.opt(n) ?: return@firstNotNullOfOrNull null
            val number = v.toString().toDoubleOrNull()
            when {
                number == null -> clock(v.toString())
                n.endsWith("Ms") || n.endsWith("_ms") || whole -> Math.round(number * 1000)
                else -> Math.round(number * 1e6)
            }
        }
        val from = arrayOf("start", "startTimeMs", "startMs", "start_ms", "tStartMs", "start_time", "startTime", "begin", "time", "timestamp")
        val to = arrayOf("end", "endTimeMs", "endMs", "end_ms", "end_time", "endTime")
        fun saying(o: JSONObject) = listOf("text", "word", "words", "line", "lyric", "content", "utf8", "punctuated_word").firstNotNullOfOrNull { n -> o.opt(n) as? String }.orEmpty()
        val lines = all.mapNotNull { o ->
            val start = at(o, *from) ?: return@mapNotNull null
            // YouTube: los pedazos de cada renglón, con lo que tardan desde que empieza
            val segs = o.optJSONArray("segs")
            val inner = o.optJSONArray("words")
            val words = when {
                segs != null -> syllables((0 until segs.length()).mapNotNull { segs.optJSONObject(it) }.map { start + it.optLong("tOffsetMs") * 1000 to it.optString("utf8") })
                inner != null -> (0 until inner.length()).mapNotNull { inner.optJSONObject(it) }.flatMap { w -> at(w, *from)?.let { t -> said(saying(w)).map { Word(t, it) } }.orEmpty() }
                else -> emptyList()
            }
            Line(start, at(o, *to) ?: 0L, saying(o), words)
        }
        return if (lines.isEmpty()) null else timed(lines)
    }

    /** La lista de renglones de un JSON, la guarde donde la guarde. */
    private fun rows(o: JSONObject): JSONArray? {
        for (n in listOf("segments", "lines", "events", "lyrics", "captions", "subtitles", "words", "result", "results", "transcription", "data", "body")) {
            when (val v = o.opt(n)) {
                is JSONArray -> if (v.optJSONObject(0) != null) return v
                is JSONObject -> rows(v)?.let { return it }
            }
        }
        return null
    }

    // ── Documentos ──

    /** El texto de un .docx o un .odt, que por dentro son un zip con la letra en XML. */
    private fun office(bytes: ByteArray): String? {
        ZipInputStream(ByteArrayInputStream(bytes)).use { zip ->
            while (true) {
                val e = zip.nextEntry ?: return null
                if (e.name != "word/document.xml" && e.name != "content.xml") continue
                val out = java.io.ByteArrayOutputStream()
                val buffer = ByteArray(32 * 1024)
                while (out.size() < (32 shl 20)) {
                    val n = zip.read(buffer)
                    if (n < 0) break
                    out.write(buffer, 0, n)
                }
                val xml = String(out.toByteArray(), Charsets.UTF_8)
                return if (e.name == "content.xml") {
                    entities(xml.substringAfter("<office:text", xml).replace(Regex("""</text:(?:p|h)>|<text:line-break\s*/>"""), "\n").replace(Regex("""<text:(?:s|tab)\b[^>]*/>"""), " ").replace(Regex("<[^>]*>"), ""))
                        .substringAfter('>')
                } else {
                    Regex("""<w:t(?:\s[^>]*)?>([^<]*)</w:t>|</w:p>|<w:(?:br|cr)\b[^>]*/>|<w:tab\s*/>""").findAll(xml).joinToString("") { m ->
                        when {
                            m.value.startsWith("<w:t>") || m.value.startsWith("<w:t ") -> entities(m.groupValues[1])
                            m.value.startsWith("<w:tab") -> " "
                            else -> "\n"
                        }
                    }
                }
            }
        }
    }

    /** El texto de un .rtf, sin su formato. */
    private fun rtf(text: String): String {
        val out = StringBuilder()
        val hidden = ArrayDeque<Boolean>()
        var hide = false
        var i = 0
        var skip = 0
        while (i < text.length) {
            val c = text[i]
            when {
                c == '{' -> { hidden.addLast(hide); i++ }
                c == '}' -> { hide = hidden.removeLastOrNull() ?: false; i++ }
                c == '\\' && i + 1 < text.length -> {
                    val m = Regex("""\\([a-zA-Z]+)(-?\d+)? ?""").matchAt(text, i)
                    if (m == null) {
                        when (text[i + 1]) {
                            '\'' -> {
                                val code = text.substring(minOf(i + 2, text.length), minOf(i + 4, text.length)).toIntOrNull(16)
                                if (skip > 0) skip-- else if (!hide && code != null) out.append(String(byteArrayOf(code.toByte()), charset("windows-1252")))
                                i += 4
                            }
                            '*' -> { hide = true; i += 2 }
                            '\n' -> { if (!hide) out.append('\n'); i += 2 }
                            '~' -> { if (!hide) out.append(' '); i += 2 }
                            else -> { if (!hide) out.append(text[i + 1]); i += 2 }
                        }
                    } else {
                        when (m.groupValues[1]) {
                            "par", "line" -> if (!hide) out.append('\n')
                            "tab" -> if (!hide) out.append(' ')
                            // después de \uN viene el signo que lo reemplaza en programas viejos
                            "u" -> if (!hide) m.groupValues[2].toIntOrNull()?.let { out.append((it and 0xFFFF).toChar()); skip = 1 }
                            "fonttbl", "colortbl", "stylesheet", "info", "pict", "header", "footer" -> hide = true
                        }
                        i = m.range.last + 1
                    }
                }
                c == '\n' || c == '\r' -> i++
                else -> { if (skip > 0) skip-- else if (!hide) out.append(c); i++ }
            }
        }
        return out.toString()
    }

    // ── Letra sola ──

    private val ENGLISH = setOf("the", "and", "you", "i", "my", "it", "to", "of", "in", "that", "is", "your", "i'm", "with", "for", "on", "don't", "we", "all", "be", "this", "what")
    private val SPANISH = setOf("que", "de", "la", "el", "y", "yo", "tu", "tú", "mi", "en", "los", "las", "se", "un", "una", "con", "por", "para", "lo", "es", "te", "si", "pa")

    /** El idioma en que se canta [text], para oírlo mejor: inglés si claramente lo es, si no español. */
    fun language(text: String): String {
        val words = text.lowercase().replace('’', '\'').split(Regex("[^\\p{L}']+"))
        return if (words.count { it in ENGLISH } > words.count { it in SPANISH } * 2) "en" else "es"
    }

    /** Los nombres de las partes, que se escriben en la letra pero no se cantan. */
    private val PART = Regex("""(?i)^\W*(?:pre-?coro|coro|estribillo|verso|estrofa|puente|intro|outro|hook|chorus|verse|bridge|pre-?chorus|instrumental|final|interludio)\W*(?:\d+|x\s*\d+|[ivx]+)?\W*$""")

    private fun plain(text: String): Lyric {
        val lines = text.lines().map { it.replace(Regex("\\s+"), " ").trim() }
            .filterNot { PART.matches(it) || Regex("""^\[[^\]]*]$""").matches(it) || Regex("""^\W*\d*\W*$""").matches(it) && it.isNotEmpty() }
        val whole = lines.joinToString("\n").replace(Regex("\n{3,}"), "\n\n").trim()
        val words = whole.split(Regex("\\s+")).count { w -> w.any(Char::isLetter) }
        return if (words < 4) Lyric.None else Lyric.Plain(whole)
    }
}

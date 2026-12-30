package io.github.artcraftandroid.capcraft.ui.editor.panels

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.core.RowKind
import io.github.artcraftandroid.capcraft.core.SpeechModel
import io.github.artcraftandroid.capcraft.core.captionModels
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.lyrics.LyricFiles
import io.github.artcraftandroid.capcraft.lyrics.LyricGuide
import io.github.artcraftandroid.capcraft.lyrics.LyricPdf
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject

/** Lo que mide la Guía: el editor sube la línea de tiempo esto mismo, para que siga a la vista. */
val GUIDE_HEIGHT = 296.dp

/** Dónde guarda el proyecto su letra, y las palabras corregidas a mano. */
internal const val LRC_FILE = "guia.lrc"
internal const val FIXES_FILE = "guia-cambios.json"

/** Una letra que llegó sin tiempos y espera a que se acomode con la canción. */
internal const val UNTIMED_FILE = "guia-letra.txt"

/** Lo más que se lee de un archivo de letra: un PDF con fotos pesa, pero no tanto. */
private const val MOST_BYTES = 24 shl 20

/**
 * La Guía de letra: con la letra de la canción, en casi cualquier formato, dice qué palabras van en cada texto del proyecto y las
 * pone con un toque. Sigue al cabezal, y Siguiente lleva a la frase que viene.
 */
@Composable
fun LyricGuidePanel(vm: EditorViewModel) {
    val scope = rememberCoroutineScope()
    val context = LocalContext.current
    val focus = LocalFocusManager.current
    // null mientras se lee del proyecto; vacío si todavía no tiene letra
    var lrc by remember { mutableStateOf<String?>(null) }
    var fixes by remember { mutableStateOf<Map<String, String>>(emptyMap()) }
    var phrases by remember { mutableStateOf<List<LyricGuide.Phrase>?>(null) }
    var index by remember { mutableIntStateOf(0) }
    // la letra sin tiempos que espera a la canción, y si se está eligiendo otra
    var untimed by remember { mutableStateOf<String?>(null) }
    var choosing by remember { mutableStateOf(false) }
    var model by remember { mutableStateOf<SpeechModel?>(null) }

    LaunchedEffect(vm.path, vm.guideChanged) {
        val (words, changed, waiting) = withContext(Dispatchers.IO) {
            val words = runCatching { File(vm.path, LRC_FILE).readText() }.getOrDefault("")
            val changed = runCatching {
                val json = JSONObject(File(vm.path, FIXES_FILE).readText())
                json.keys().asSequence().associateWith { json.getString(it) }
            }.getOrDefault(emptyMap())
            Triple(words, changed, runCatching { File(vm.path, UNTIMED_FILE).readText().ifBlank { null } }.getOrNull())
        }
        fixes = changed
        untimed = waiting
        lrc = words
    }
    LaunchedEffect(untimed) {
        if (untimed != null) model = withContext(Threads.thumbnails) {
            runCatching { captionModels().filter { it.id in CAPTION_MODEL_ORDER }.sortedBy { CAPTION_MODEL_ORDER.indexOf(it.id) } }.getOrDefault(emptyList())
                .let { all -> all.firstOrNull { it.downloaded } ?: all.firstOrNull() }
        }
    }

    // las cajas se vuelven a leer cuando cambia el proyecto: al poner, al deshacer, al mover un texto
    val revision = vm.timeline?.revision
    LaunchedEffect(revision, lrc) {
        val words = lrc?.takeIf { it.isNotEmpty() } ?: run { phrases = null; return@LaunchedEffect }
        val clips = vm.timeline?.rows.orEmpty().filter { it.kind == RowKind.TEXT }.flatMap { it.clips }.filter { it.kind == "text" }
        phrases = withContext(Dispatchers.Default) {
            LyricGuide.phrases(
                clips.map { c ->
                    val style = runCatching { JSONObject(c.json).optJSONObject("text") }.getOrNull() ?: JSONObject()
                    LyricGuide.Clip(
                        id = c.id,
                        startUs = c.startUs,
                        endUs = c.startUs + c.durationUs,
                        text = style.optString("content"),
                        font = style.optString("fontFamily"),
                        size = style.optDouble("fontSize", 0.0),
                        upper = style.optString("textCase") == "upper",
                    )
                },
                LyricGuide.parse(words),
            )
        }
    }
    val list = phrases.orEmpty()
    // al abrir, o con otra letra, el cabezal va a donde la frase ya se ve completa
    var shown by remember { mutableStateOf<String?>(null) }
    // la frase del cabezal, lo mueva quien lo mueva
    LaunchedEffect(list) {
        if (list.isNotEmpty() && shown != lrc) {
            shown = lrc
            val phrase = list[LyricGuide.at(list, vm.playhead).coerceIn(0, list.lastIndex)]
            val whole = phrase.boxes.maxOf { it.startUs }..phrase.boxes.maxOf { it.endUs }
            if (!vm.playing && vm.playhead !in whole) vm.scrub(phrase.showUs)
        }
        snapshotFlow { vm.playhead }.collect { at ->
            if (list.isNotEmpty()) index = LyricGuide.at(list, at).coerceIn(0, list.lastIndex)
        }
    }

    /** Se queda con la letra que se leyó: lista si trae tiempos, o a la espera de la canción si no. */
    suspend fun take(lyric: LyricFiles.Lyric) {
        when (lyric) {
            is LyricFiles.Lyric.Timed -> {
                withContext(Dispatchers.IO) {
                    runCatching { File(vm.path, LRC_FILE).writeText(lyric.lrc) }
                    runCatching { File(vm.path, FIXES_FILE).delete() }
                    runCatching { File(vm.path, UNTIMED_FILE).delete() }
                }
                fixes = emptyMap()
                untimed = null
                lrc = lyric.lrc
                vm.message = if (lyric.exact) "Letra cargada" else "Letra cargada. Solo trae tiempos por renglón: revisa cada frase"
            }
            is LyricFiles.Lyric.Plain -> {
                withContext(Dispatchers.IO) { runCatching { File(vm.path, UNTIMED_FILE).writeText(lyric.text) } }
                untimed = lyric.text
            }
            else -> {
                vm.message = "Ahí no encontré una letra. Prueba con otro archivo"
                return
            }
        }
        choosing = false
    }

    fun load(uri: Uri) {
        scope.launch {
            var why: String? = null
            val lyric = withContext(Dispatchers.IO) {
                runCatching {
                    val bytes = context.contentResolver.openInputStream(uri)?.use { from ->
                        val out = java.io.ByteArrayOutputStream()
                        val buffer = ByteArray(64 * 1024)
                        while (out.size() <= MOST_BYTES) {
                            val n = from.read(buffer)
                            if (n < 0) break
                            out.write(buffer, 0, n)
                        }
                        out.toByteArray()
                    } ?: return@runCatching null
                    if (bytes.size > MOST_BYTES) return@runCatching null
                    val read = LyricFiles.read(bytes)
                    if (read != LyricFiles.Lyric.Pdf) return@runCatching read
                    if (!LyricPdf.able) {
                        why = "Este celular no puede leer PDF. Copia la letra y toca Pegar letra copiada"
                        return@runCatching null
                    }
                    val said = LyricPdf.read(context, bytes)
                    if (said.isBlank()) why = "Ese PDF es una foto de la letra. Copia la letra y toca Pegar letra copiada"
                    LyricFiles.text(said)
                }.getOrNull()
            }
            if (why != null) vm.message = why else take(lyric ?: LyricFiles.Lyric.None)
        }
    }
    // muchos archivos de letra no tienen un tipo fijo en Android: se deja elegir cualquiera y se revisa al leerlo
    val picker = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri -> uri?.let(::load) }

    fun paste() {
        val text = runCatching {
            context.getSystemService(android.content.ClipboardManager::class.java).primaryClip?.getItemAt(0)?.coerceToText(context)?.toString()
        }.getOrNull()
        if (text.isNullOrBlank()) vm.message = "No hay nada copiado. Copia la letra y vuelve a tocar aquí"
        else scope.launch { take(withContext(Dispatchers.Default) { runCatching { LyricFiles.text(text) }.getOrDefault(LyricFiles.Lyric.None) }) }
    }

    /** Deja de lado la letra sin tiempos: vuelve la de antes, o la pregunta del principio. */
    fun forget() {
        untimed = null
        scope.launch(Dispatchers.IO) { runCatching { File(vm.path, UNTIMED_FILE).delete() } }
    }

    fun said(box: LyricGuide.Box) = fixes[box.key] ?: box.words
    fun placed(box: LyricGuide.Box) = said(box).isNotBlank() && LyricGuide.same(box.now, said(box))
    fun fix(box: LyricGuide.Box, words: String) {
        fixes = if (words == box.words) fixes - box.key else fixes + (box.key to words)
        val all = JSONObject().apply { fixes.forEach { (id, w) -> put(id, w) } }.toString()
        scope.launch(Dispatchers.IO) { runCatching { File(vm.path, FIXES_FILE).writeText(all) } }
    }
    fun put(boxes: List<LyricGuide.Box>, then: () -> Unit = {}) {
        focus.clearFocus()
        vm.stop()
        val words = boxes.filter { said(it).isNotBlank() && !placed(it) }.flatMap { b -> b.ids.map { it to said(b).trim() } }.toMap()
        if (words.isNotEmpty()) vm.putWords(words, then)
    }
    fun go(to: Int) {
        focus.clearFocus()
        val p = list.getOrNull(to) ?: return
        index = to
        vm.scrub(p.showUs)
    }

    val phrase = list.getOrNull(index)
    val extra = ((phrase?.boxes?.size ?: 2) - 2).coerceIn(0, 1)
    PanelFrame(
        "Guía de letra", vm,
        height = GUIDE_HEIGHT + 52.dp * extra,
        titleOnTop = true,
        left = {
            if (!lrc.isNullOrEmpty() && !choosing && untimed == null) {
                Row(
                    Modifier.height(44.dp).clickable { focus.clearFocus(); choosing = true }.padding(horizontal = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Glyph(LucideIcons.FileText, Palette.TextSecondary, size = 18.dp)
                    Spacer(Modifier.width(6.dp))
                    Text("Cambiar letra", style = Type.Small)
                }
            }
        },
    ) {
        val running = jobOf(TIMING_JOB)
        val waiting = untimed
        when {
            lrc == null -> Box(Modifier.fillMaxSize())
            running != null -> Column(Modifier.fillMaxSize().padding(horizontal = 24.dp), verticalArrangement = Arrangement.Center) {
                Text("Acomodando la letra con la canción", style = Type.Title)
                Spacer(Modifier.height(14.dp))
                JobLine(running, stop = "Cancelar")
            }
            choosing || (lrc!!.isEmpty() && waiting == null) -> Note(
                "Carga la letra de tu canción",
                "Puede ser LRC, SRT, VTT, ASS, PDF, Word o texto. Si no trae tiempos, Exynos los saca de la canción.",
            ) {
                GuideButton("Elegir archivo de letra", Modifier.width(240.dp)) { picker.launch(arrayOf("*/*")) }
                Spacer(Modifier.height(8.dp))
                GuideButton("Pegar letra copiada", Modifier.width(240.dp), Look.Quiet) { paste() }
                if (choosing) GuideLink("Dejar la que ya está") { choosing = false }
            }
            waiting != null -> Note(
                "Esta letra no trae tiempos",
                "Exynos puede oír la canción de tu proyecto y poner cada palabra en su momento. Mientras, puedes seguir editando.",
            ) {
                val m = model
                val size = if (m != null && !m.downloaded) " (descarga de %.0f MB)".format(m.sizeBytes.toLong() / 1_048_576.0) else ""
                GuideButton("Acomodar con la canción$size", Modifier.fillMaxWidth(), enabled = m != null) {
                    if (Jobs.active != null) vm.message = "Espera a que termine: ${Jobs.active?.title}"
                    else if (m != null) timeLyric(vm, m, waiting)
                }
                GuideLink(if (lrc!!.isEmpty()) "Usar otra letra" else "Dejar la letra anterior") { forget() }
            }
            phrases == null -> Box(Modifier.fillMaxSize())
            phrase == null -> Note(
                "Ningún texto coincide con la letra",
                "La Guía llena los textos que ya están en la línea de tiempo. Revisa que la letra sea de esta canción.",
            ) { GuideButton("Elegir otra letra", Modifier.width(240.dp)) { choosing = true } }
            else -> Column(Modifier.fillMaxSize().padding(horizontal = 14.dp)) {
                Row(Modifier.fillMaxWidth().height(38.dp), verticalAlignment = Alignment.CenterVertically) {
                    Box(Modifier.size(30.dp, 38.dp).clickable(enabled = index > 0) { go(index - 1) }, contentAlignment = Alignment.CenterStart) {
                        Glyph(LucideIcons.ChevronLeft, if (index > 0) Palette.DockText else Palette.Disabled, size = 22.dp, description = "Frase anterior")
                    }
                    Text("Frase ${phrase.number}", style = Type.BodyStrong.copy(fontSize = 16.sp))
                    Text(" de ${list.size}", style = Type.Body.copy(color = Palette.TextSecondary))
                    Spacer(Modifier.weight(1f))
                    val s = phrase.startUs / 100_000
                    Text("minuto %d:%02d.%d".format(s / 600, s / 10 % 60, s % 10), style = Type.Small.copy(color = Palette.Accent))
                }
                Column(Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    phrase.boxes.forEach { box ->
                        androidx.compose.runtime.key(box.key) {
                            BoxRow(box, said(box), placed(box), onType = { fix(box, it) }, onDone = { focus.clearFocus() }) { put(listOf(box)) }
                        }
                    }
                }
                Row(Modifier.fillMaxWidth().padding(top = 6.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    val done = phrase.boxes.all { said(it).isBlank() || placed(it) }
                    GuideButton(if (done) "Frase lista" else "Poner todo", Modifier.weight(1f), if (done) Look.Done else Look.Main) { put(phrase.boxes) }
                    GuideButton("Siguiente", Modifier.weight(1f), Look.Quiet) {
                        if (index < list.lastIndex) go(index + 1) else vm.message = "Esa es la última frase"
                    }
                }
                val left = list.count { p -> p.boxes.any { said(it).isNotBlank() && !placed(it) } }
                GuideButton(
                    if (left == 0) "Toda la letra está puesta" else "Poner toda la letra",
                    Modifier.fillMaxWidth().padding(top = 6.dp, bottom = 10.dp),
                    if (left == 0) Look.Done else Look.Outline,
                ) {
                    put(list.flatMap { it.boxes }) { vm.message = if (left == 1) "1 frase puesta. Deshacer la quita" else "$left frases puestas. Deshacer las quita" }
                }
            }
        }
    }
}

/** Una caja: qué dice ahora en la pantalla, las palabras que le tocan (se corrigen ahí mismo) y Poner. */
@Composable
private fun BoxRow(box: LyricGuide.Box, words: String, placed: Boolean, onType: (String) -> Unit, onDone: () -> Unit, onPut: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().height(46.dp).clip(RoundedCornerShape(8.dp)).background(Palette.Raised).padding(start = 12.dp, end = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            val times = if (box.ids.size > 1) " (sale ${box.ids.size} veces)" else ""
            Text(
                if (placed) "Ya está en su lugar$times" else "Donde dice ${box.now.replace('\n', ' ')}$times",
                style = Type.Tiny, maxLines = 1, overflow = TextOverflow.Ellipsis,
            )
            Box {
                if (words.isEmpty()) Text("Sin palabras. Escribe aquí", style = Type.Body.copy(color = Palette.TextTertiary, fontSize = 15.sp))
                BasicTextField(
                    value = words,
                    onValueChange = onType,
                    singleLine = true,
                    textStyle = Type.BodyStrong.copy(fontSize = 15.sp, fontWeight = FontWeight.SemiBold),
                    cursorBrush = SolidColor(Palette.Accent),
                    keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                    keyboardActions = KeyboardActions(onDone = { onDone() }),
                    modifier = Modifier.fillMaxWidth(),
                )
            }
        }
        Spacer(Modifier.width(8.dp))
        GuideButton(if (placed) "Puesto" else "Poner", Modifier.width(76.dp), if (placed) Look.Done else Look.Main, height = 34, enabled = words.isNotBlank(), onClick = onPut)
    }
}

private enum class Look { Main, Quiet, Outline, Done }

@Composable
private fun GuideButton(label: String, modifier: Modifier = Modifier, look: Look = Look.Main, height: Int = 40, enabled: Boolean = true, onClick: () -> Unit) {
    val shape = RoundedCornerShape(8.dp)
    val (ground, ink) = when {
        !enabled -> Palette.Control to Palette.Disabled
        look == Look.Main -> Palette.Accent to Palette.OnAccent
        look == Look.Quiet -> Palette.Control to Palette.Text
        look == Look.Done -> Color(0xFF123528) to Color(0xFF8FE0B4)
        else -> Color.Transparent to Palette.Accent
    }
    Box(
        modifier.height(height.dp).clip(shape).background(ground)
            .then(if (look == Look.Outline && enabled) Modifier.border(1.dp, Palette.Accent, shape) else Modifier)
            .clickable(enabled = enabled && look != Look.Done, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) { Text(label, style = Type.BodyStrong.copy(color = ink, fontWeight = FontWeight.SemiBold), maxLines = 1) }
}

/** Una salida discreta debajo de los botones. */
@Composable
private fun GuideLink(label: String, onClick: () -> Unit) {
    Box(Modifier.height(44.dp).clickable(onClick = onClick).padding(horizontal = 16.dp), contentAlignment = Alignment.Center) {
        Text(label, style = Type.Small.copy(color = Palette.TextSecondary))
    }
}

/** Un aviso al centro del panel, con lo que se puede hacer. */
@Composable
private fun Note(title: String, body: String, action: @Composable () -> Unit) {
    Column(Modifier.fillMaxSize().padding(horizontal = 32.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
        Text(title, style = Type.Title, textAlign = TextAlign.Center)
        Spacer(Modifier.height(6.dp))
        Text(body, style = Type.Body.copy(color = Palette.TextSecondary), textAlign = TextAlign.Center)
        Spacer(Modifier.height(18.dp))
        action()
    }
}

package io.github.artcraftandroid.capcraft.ui.editor.panels

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.lyrics.TapTimes
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import io.github.artcraftandroid.capcraft.ui.i18n.Text

/**
 * Letra al ritmo: se escribe o se pega la letra, un renglón por frase, y con la canción sonando se toca el botón cuando
 * empieza cada una. Al terminar quedan todas en su lugar, con el estilo que ya lleva el proyecto.
 */
@Composable
fun TapLyricPanel(vm: EditorViewModel) {
    val haptics = LocalHapticFeedback.current
    var lyric by rememberSaveable { mutableStateOf("") }
    var writing by remember { mutableStateOf(false) }
    var marking by remember { mutableStateOf(false) }
    val marks = remember { mutableStateListOf<TapTimes.Mark>() }
    var from by remember { mutableStateOf(0L) }
    val lines = remember(lyric) { TapTimes.lines(lyric) }

    if (writing) FullTextEditor(lyric, onBack = { writing = false }) { typed ->
        lyric = typed
        writing = false
        marks.clear()
    }

    fun finish() {
        vm.stop()
        marking = false
        val made = TapTimes.phrases(lines, marks.toList(), vm.timeline?.durationUs ?: 0L)
        if (made.isEmpty()) {
            vm.message = "Todavía no marcas ninguna frase"
            return
        }
        vm.placePhrases(made)
        marks.clear()
        vm.panel = null
    }

    fun mark() {
        val next = marks.count { !it.silence }
        if (next >= lines.size) {
            finish()
            return
        }
        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
        if (!vm.playing) vm.start()
        marks.add(TapTimes.Mark(TapTimes.heard(vm.playhead, marks.lastOrNull()?.atUs ?: 0L), silence = false))
    }

    fun back() {
        if (marks.isEmpty()) return
        val undone = marks.removeAt(marks.lastIndex)
        // un par de segundos antes, para alcanzar a oír por dónde va
        vm.scrub((undone.atUs - 2_000_000L).coerceAtLeast(0L))
        vm.start()
    }

    PanelFrame("Letra al ritmo", vm, height = TAP_HEIGHT, titleOnTop = true, onDone = {
        if (marking && marks.isNotEmpty()) finish() else { vm.stop(); vm.panel = null }
    }) {
        if (!marking) {
            Column(
                Modifier.fillMaxSize().padding(horizontal = 28.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                if (lines.isEmpty()) {
                    Text("Escribe o pega tu letra", style = Type.Title, textAlign = TextAlign.Center)
                    Spacer(Modifier.height(6.dp))
                    Text(
                        "Cada renglón es una frase. Después pones la canción y tocas un botón cuando empieza cada una.",
                        style = Type.Body.copy(color = Palette.TextSecondary), textAlign = TextAlign.Center,
                    )
                    Spacer(Modifier.height(16.dp))
                    Button("Escribir la letra", Modifier.fillMaxWidth(), main = true) { writing = true }
                } else {
                    Text(if (lines.size == 1) "1 frase lista" else "${lines.size} frases listas", style = Type.Title)
                    Spacer(Modifier.height(6.dp))
                    Text(
                        "Pon la línea blanca un poco antes de la primera frase y toca Empezar.",
                        style = Type.Body.copy(color = Palette.TextSecondary), textAlign = TextAlign.Center,
                    )
                    Spacer(Modifier.height(16.dp))
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        Button("Cambiar letra", Modifier.weight(1f)) { writing = true }
                        Button("Empezar", Modifier.weight(1f), main = true) {
                            marks.clear()
                            from = vm.playhead
                            marking = true
                            vm.start()
                        }
                    }
                }
            }
        } else {
            val done = marks.count { !it.silence }
            val now = if (marks.lastOrNull()?.silence == false) lines.getOrNull(done - 1) else null
            val next = lines.getOrNull(done)
            Column(Modifier.fillMaxSize().padding(horizontal = 14.dp, vertical = 10.dp)) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Text("Van $done de ${lines.size}", style = Type.Small.copy(color = Palette.Accent))
                    Spacer(Modifier.weight(1f))
                    Text(
                        now?.let { "Suena: $it" } ?: "En silencio",
                        style = Type.Small.copy(color = Palette.TextSecondary), maxLines = 1, overflow = TextOverflow.Ellipsis,
                    )
                }
                Spacer(Modifier.height(8.dp))
                // cuenta al poner el dedo y no al levantarlo: lo que tarda en levantarse se oiría tarde
                val press by rememberUpdatedState(::mark)
                Box(
                    Modifier.fillMaxWidth().weight(1f).clip(RoundedCornerShape(14.dp)).background(Palette.Accent)
                        .pointerInput(Unit) { awaitEachGesture { awaitFirstDown().consume(); press() } }
                        .padding(horizontal = 16.dp),
                    contentAlignment = Alignment.Center,
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(
                            next ?: "Terminar",
                            style = Type.Title.copy(color = Palette.OnAccent, fontSize = 24.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center),
                            maxLines = 2, overflow = TextOverflow.Ellipsis,
                        )
                        Text(
                            if (next != null) "Toca justo cuando empiece" else "Ya están todas",
                            style = Type.Small.copy(color = Palette.OnAccent),
                        )
                    }
                }
                Spacer(Modifier.height(10.dp))
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button("Regresar una", Modifier.weight(1f), enabled = marks.isNotEmpty()) { back() }
                    Button("Aquí se calla", Modifier.weight(1f), enabled = now != null) {
                        marks.add(TapTimes.Mark(TapTimes.heard(vm.playhead, marks.last().atUs), silence = true))
                    }
                    Button(if (vm.playing) "Pausa" else "Seguir", Modifier.weight(1f)) { vm.togglePlay() }
                }
            }
        }
    }
}

/** Lo que mide el panel: el video queda a la vista mientras se marca. */
private val TAP_HEIGHT = 300.dp

@Composable
private fun Button(label: String, modifier: Modifier, main: Boolean = false, enabled: Boolean = true, onClick: () -> Unit) {
    val ink = when { !enabled -> Palette.Disabled; main -> Palette.OnAccent; else -> Palette.Text }
    Box(
        modifier.height(44.dp).clip(RoundedCornerShape(10.dp)).background(if (main && enabled) Palette.Accent else Palette.Control)
            .clickable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) { Text(label, style = Type.BodyStrong.copy(color = ink, fontWeight = FontWeight.SemiBold), maxLines = 1) }
}

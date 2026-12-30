package io.github.artcraftandroid.capcraft.ui.editor

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.core.ClipView
import io.github.artcraftandroid.capcraft.core.RowKind
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.i18n.Text

/** Lo que mide la barra de corte rápido. */
val QUICK_HEIGHT = 50.dp

/** Más cerca que esto de una orilla no hay nada que cortar. */
private const val EDGE_US = 30_000L

/**
 * La barra de corte rápido, siempre a la mano: cortar en la línea blanca, quitar lo de antes o lo de después, brincar de
 * corte en corte y moverse de a un cuadro. No hay que elegir nada antes: sin nada elegido trabaja sobre la toma que está
 * bajo la línea blanca, y con algo elegido (un texto, un audio) sobre eso.
 */
@Composable
fun QuickBar(vm: EditorViewModel) {
    val haptics = LocalHapticFeedback.current
    fun does(act: () -> Unit): () -> Unit = {
        haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
        act()
    }
    Row(
        Modifier.fillMaxWidth().height(QUICK_HEIGHT).background(Palette.Timeline),
        horizontalArrangement = Arrangement.SpaceEvenly,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Key("Corte\nanterior", LucideIcons.ChevronsLeft, Modifier.weight(1f), onClick = does { vm.jump(forward = false) })
        Key("1 cuadro\natrás", LucideIcons.ChevronLeft, Modifier.weight(1f), onClick = does { vm.nudge(-1) })
        Key("Quitar\nantes", LucideIcons.ArrowRightToLine, Modifier.weight(1f), onClick = does { vm.quickTrim(before = true) })
        Key("Cortar\naquí", LucideIcons.Scissors, Modifier.weight(1f), Palette.Accent, onClick = does { vm.quickSplit() })
        Key("Quitar\ndespués", LucideIcons.ArrowLeftToLine, Modifier.weight(1f), onClick = does { vm.quickTrim(before = false) })
        Key("1 cuadro\nadelante", LucideIcons.ChevronRight, Modifier.weight(1f), onClick = does { vm.nudge(1) })
        Key("Corte\nsiguiente", LucideIcons.ChevronsLeft, Modifier.weight(1f), flip = true, onClick = does { vm.jump(forward = true) })
    }
}

@Composable
private fun Key(label: String, icon: ImageVector, modifier: Modifier, tint: Color = Palette.DockText, flip: Boolean = false, onClick: () -> Unit) {
    Column(
        modifier.fillMaxHeight().clickable(onClick = onClick),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        Glyph(icon, tint, if (flip) Modifier.scale(-1f, 1f) else Modifier, size = 19.dp)
        Spacer(Modifier.height(2.dp))
        Text(
            label,
            style = Type.DockLabel.copy(color = tint, fontSize = 9.sp, lineHeight = 10.sp, textAlign = TextAlign.Center),
            maxLines = 2,
        )
    }
}

/** Sobre qué trabaja la barra: lo elegido, o la toma bajo la línea blanca. Nulo, y lo dice, si ahí no hay nada que cortar. */
private fun EditorViewModel.quickClip(): ClipView? {
    stop()
    val c = selectedClip ?: mainClipAtPlayhead()
    if (c == null) {
        message = "Add a clip first"
        return null
    }
    val end = c.startUs + c.durationUs
    if (playhead <= c.startUs + EDGE_US || playhead >= end - EDGE_US) {
        message = if (selectedClip != null) "Pon la línea blanca dentro de lo que elegiste" else "Aquí ya hay un corte"
        return null
    }
    return c
}

fun EditorViewModel.quickSplit() {
    val c = quickClip() ?: return
    val at = playhead
    edit { split(listOf(c.id), at) }
}

/** Quita lo que hay entre la línea blanca y el principio del clip ([before]) o su final. */
fun EditorViewModel.quickTrim(before: Boolean) {
    val c = quickClip() ?: return
    val rows = timeline?.rows.orEmpty()
    val main = rowOf(c.id)?.kind == RowKind.MAIN
    val delta = if (before) playhead - c.startUs else playhead - (c.startUs + c.durationUs)
    if (main) {
        edit { trim(c.id, before, delta) }
        // la pista principal se cierra: lo que se veía queda ahora donde empezaba la toma
        if (before) scrub(c.startUs)
    } else {
        trimKeepingAnimations(this, rows, c.id, before, delta)
    }
}

/** Lleva la línea blanca al corte de junto: los de la pista principal o, con algo elegido en otra fila, los de su fila. */
fun EditorViewModel.jump(forward: Boolean) {
    stop()
    val row = selected?.let(::rowOf) ?: timeline?.rows?.firstOrNull { it.kind == RowKind.MAIN } ?: return
    val total = timeline?.durationUs ?: 0L
    val edges = (row.clips.flatMap { listOf(it.startUs, it.startUs + it.durationUs) } + 0L + total).distinct().sorted()
    val to = if (forward) edges.firstOrNull { it > playhead + 5_000L } else edges.lastOrNull { it < playhead - 5_000L }
    if (to != null) scrub(to)
}

/** Un cuadro del video para adelante o para atrás, siempre parado en un cuadro. */
fun EditorViewModel.nudge(frames: Int) {
    stop()
    val num = (timeline?.fpsNum ?: 30L).coerceAtLeast(1L)
    val den = (timeline?.fpsDen ?: 1L).coerceAtLeast(1L)
    val now = Math.round(playhead.toDouble() * num / (den * 1_000_000.0))
    scrub(Math.round((now + frames).coerceAtLeast(0L) * den * 1_000_000.0 / num))
}

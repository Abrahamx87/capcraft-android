package io.github.artcraftandroid.capcraft.ui.editor

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.core.exportSize
import io.github.artcraftandroid.capcraft.core.suggestedBitrateKbps
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.MaterialIcons
import androidx.compose.foundation.border
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.common.CardGap
import io.github.artcraftandroid.capcraft.ui.common.FriendlySheet
import io.github.artcraftandroid.capcraft.ui.common.IconTile
import io.github.artcraftandroid.capcraft.ui.common.Tint
import io.github.artcraftandroid.capcraft.ui.common.WideButton
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.panels.Tabs
import kotlin.math.abs
import kotlin.math.exp
import kotlin.math.ln
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

private val RESOLUTIONS = listOf(480, 720, 1080, 1440, 2160)
private val RESOLUTION_LABELS = listOf("480p", "720p", "1080p", "2k", "4k")
private val FRAME_RATES = listOf(24, 25, 30, 50, 60)
/** The bitrate stops, megabits a second. */
private val MBPS = listOf(5, 10, 20, 50, 100)
private val GIF_SIZES = listOf(240, 320, 480)
private val GIF_RATES = listOf(8, 10, 15)

/** The resolution an export uses: the one chosen, or the canvas's own up to 4K. */
fun exportResolutionOf(vm: EditorViewModel): Int {
    val t = vm.timeline
    val short = t?.let { min(it.width.toInt(), it.height.toInt()) } ?: 1080
    return vm.exportResolution ?: RESOLUTIONS.lastOrNull { it <= max(short, 480) } ?: 1080
}

/** The bitrate an export uses, kilobits a second: the one chosen, or the one suggested for its size. */
fun exportKbps(vm: EditorViewModel, width: Int, height: Int): Int =
    vm.exportMbps?.let { it * 1000 } ?: suggestedBitrateKbps(width.toUInt(), height.toUInt(), vm.exportFps.toUInt()).toInt()

/** What a video is for, and the size and smoothness that suit it. */
private class Purpose(val name: String, val icon: androidx.compose.ui.graphics.vector.ImageVector, val tint: Color, val resolution: Int, val fps: Int)

private val PURPOSES = listOf(
    Purpose("Instagram y TikTok", LucideIcons.Smartphone, Tint.Pink, 1080, 60),
    Purpose("Máxima calidad", LucideIcons.Sparkles, Tint.Violet, 2160, 60),
    Purpose("WhatsApp", LucideIcons.Share2, Tint.Good, 720, 30),
)

/**
 * Saving the video: what it is for sets everything in one touch, and "A mi gusto" opens the
 * resolution, the frame rate and the bitrate for whoever wants to choose them.
 */
@Composable
fun ExportSheet(vm: EditorViewModel, onExport: () -> Unit) {
    val t = vm.timeline ?: return
    val res = exportResolutionOf(vm)
    fun fits(p: Purpose) = res == p.resolution && vm.exportFps == p.fps && vm.exportMbps == null
    var own by remember { mutableStateOf(PURPOSES.none(::fits)) }
    val what = if (vm.exportPhoto) "la foto" else if (vm.exportGif) "el GIF" else "el video"
    FriendlySheet("Exportar $what", onDismiss = { vm.exportSheet = false }) {
        Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(Palette.Card).padding(4.dp)) {
            (if (vm.photoTab) listOf("Video", "GIF", "Photo") else listOf("Video", "GIF")).forEachIndexed { i, name ->
                val on = i == (if (vm.exportPhoto) 2 else if (vm.exportGif) 1 else 0)
                Box(
                    Modifier.weight(1f).height(38.dp).clip(RoundedCornerShape(11.dp)).background(if (on) Palette.Control else Color.Transparent).clickable {
                        vm.exportGif = i == 1
                        vm.exportPhoto = i == 2
                    },
                    contentAlignment = Alignment.Center,
                ) { Text(name, style = Type.BodyStrong.copy(color = if (on) Palette.Text else Palette.TextSecondary)) }
            }
        }
        Spacer(Modifier.height(14.dp))
        when {
            vm.exportGif -> {
                Text("A looping picture without sound", style = Type.Small.copy(fontSize = 13.sp), modifier = Modifier.padding(start = 4.dp, bottom = 6.dp))
                val size = GIF_SIZES.indexOf(vm.gifSize).coerceAtLeast(0)
                SettingSlider("Tamaño", "Smaller files load faster", GIF_SIZES.map { "${it}p" }, size.toFloat()) {
                    vm.gifSize = GIF_SIZES[it.roundToInt().coerceIn(0, GIF_SIZES.size - 1)]
                }
                val rate = GIF_RATES.indexOf(vm.gifFps).coerceAtLeast(0)
                SettingSlider("Fluidez", "More pictures, smoother motion", GIF_RATES.map { "$it" }, rate.toFloat()) {
                    vm.gifFps = GIF_RATES[it.roundToInt().coerceIn(0, GIF_RATES.size - 1)]
                }
            }
            vm.exportPhoto -> {
                Text("The picture under the playhead, saved as a photo", style = Type.Small.copy(fontSize = 13.sp), modifier = Modifier.padding(start = 4.dp, bottom = 6.dp))
                ResolutionSlider(vm, res)
            }
            else -> {
                Text("¿Para dónde es?", style = Type.BodyStrong.copy(color = Palette.TextSecondary, fontSize = 13.sp), modifier = Modifier.padding(start = 4.dp, bottom = 8.dp))
                PURPOSES.forEach { p ->
                    PurposeCard(p.icon, p.name, "${resolutionLabel(p.resolution)} · ${p.fps} cuadros por segundo · ${megabytes(vm, p.resolution, p.fps, null)}", p.tint, !own && fits(p)) {
                        own = false
                        vm.exportResolution = p.resolution
                        vm.exportFps = p.fps
                        vm.exportMbps = null
                    }
                    CardGap()
                }
                PurposeCard(LucideIcons.SlidersHorizontal, "A mi gusto", if (own) "${resolutionLabel(res)} · ${vm.exportFps} cuadros por segundo · ${megabytes(vm, res, vm.exportFps, vm.exportMbps)}" else "Elige tú el tamaño, la fluidez y la nitidez", Tint.Main, own) { own = true }
                if (own) {
                    Spacer(Modifier.height(10.dp))
                    ResolutionSlider(vm, res)
                    val f = FRAME_RATES.indexOf(vm.exportFps).coerceAtLeast(0)
                    SettingSlider("Fluidez", if (vm.exportFps >= 50) "Very smooth motion" else "Steady, everyday motion", FRAME_RATES.map { "$it" }, f.toFloat()) {
                        vm.exportFps = FRAME_RATES[it.roundToInt().coerceIn(0, FRAME_RATES.size - 1)]
                    }
                    val dims = exportSize(t.width, t.height, res.toUInt())
                    val suggested = (suggestedBitrateKbps(dims[0], dims[1], vm.exportFps.toUInt()).toInt() / 1000.0).roundToInt().coerceAtLeast(1)
                    val mbps = vm.exportMbps ?: suggested
                    SettingSlider("Nitidez (Mbps)", if (vm.exportMbps == null) "Recomendada: $suggested" else "$mbps · recomendada: $suggested", MBPS.map { "$it" }, mbpsToPosition(mbps), continuous = true) {
                        val chosen = positionToMbps(it)
                        // the suggestion is sticky, so it can be found again
                        vm.exportMbps = if (abs(chosen - suggested) <= max(1, suggested / 10)) null else chosen
                    }
                }
            }
        }
        Spacer(Modifier.height(14.dp))
        WideButton("Exportar $what", icon = LucideIcons.Download) {
            vm.exportSheet = false
            onExport()
        }
    }
}

/** What the file will weigh at a size, frame rate and bitrate, in words. */
private fun megabytes(vm: EditorViewModel, resolution: Int, fps: Int, mbps: Int?): String {
    val t = vm.timeline ?: return ""
    val dims = exportSize(t.width, t.height, resolution.toUInt())
    val kbps = mbps?.let { it * 1000 } ?: suggestedBitrateKbps(dims[0], dims[1], fps.toUInt()).toInt()
    val mb = (kbps + 128) / 8.0 / 1000.0 * (t.durationUs / 1e6)
    return when {
        mb >= 1000 -> "%.1f GB".format(mb / 1000)
        mb < 10 -> "%.1f MB".format(mb)
        else -> "${mb.roundToInt()} MB"
    }
}

@Composable
private fun ResolutionSlider(vm: EditorViewModel, res: Int) {
    val r = RESOLUTIONS.indexOf(res).coerceAtLeast(0)
    SettingSlider("Tamaño", RESOLUTION_HINTS[r], RESOLUTION_LABELS, r.toFloat()) {
        vm.exportResolution = RESOLUTIONS[it.roundToInt().coerceIn(0, RESOLUTIONS.size - 1)]
    }
}

/** One of the choices of what the video is for: outlined and ticked while it is the one chosen. */
@Composable
private fun PurposeCard(icon: androidx.compose.ui.graphics.vector.ImageVector, name: String, line: String, tint: Color, on: Boolean, onClick: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(Palette.Card)
            .then(if (on) Modifier.border(1.5.dp, Palette.Accent, RoundedCornerShape(14.dp)) else Modifier)
            .clickable(onClick = onClick).padding(horizontal = 12.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconTile(icon, tint, 40)
        Spacer(Modifier.width(14.dp))
        Column(Modifier.weight(1f)) {
            Text(name, style = Type.BodyStrong.copy(fontSize = 16.sp))
            Spacer(Modifier.height(2.dp))
            Text(line, style = Type.Small.copy(fontSize = 13.sp))
        }
        if (on) Glyph(LucideIcons.CircleCheck, Palette.Accent, size = 22.dp)
    }
}

private val RESOLUTION_HINTS = listOf(
    "Small file for quick sharing",
    "Good for most sharing",
    "Sharp on any phone",
    "Extra sharp on big screens",
    "The finest detail, the biggest file",
)

/** Where [mbps] sits on the bitrate slider: between its stops, on a log scale. */
private fun mbpsToPosition(mbps: Int): Float {
    val v = mbps.coerceIn(MBPS.first(), MBPS.last()).toDouble()
    val i = MBPS.indexOfLast { it <= v }.coerceIn(0, MBPS.size - 2)
    val a = MBPS[i].toDouble()
    val b = MBPS[i + 1].toDouble()
    return (i + (ln(v) - ln(a)) / (ln(b) - ln(a))).toFloat()
}

private fun positionToMbps(position: Float): Int {
    val p = position.coerceIn(0f, (MBPS.size - 1).toFloat())
    val i = p.toInt().coerceIn(0, MBPS.size - 2)
    val f = p - i
    return exp(ln(MBPS[i].toDouble()) + f * (ln(MBPS[i + 1].toDouble()) - ln(MBPS[i].toDouble()))).roundToInt()
}

/**
 * A setting's row: its name with a hint at the right, a track with a tick at each stop and a white
 * thumb, and the stops' names under it. Stepped unless [continuous].
 */
@Composable
private fun SettingSlider(title: String, hint: String, labels: List<String>, position: Float, continuous: Boolean = false, onChange: (Float) -> Unit) {
    Column(Modifier.fillMaxWidth().padding(horizontal = 4.dp, vertical = 8.dp)) {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            Text(title, style = Type.Body.copy(fontSize = 16.sp, color = Palette.DockText), modifier = Modifier.weight(1f))
            Text(hint, style = Type.Small.copy(fontSize = 13.sp))
        }
        Spacer(Modifier.height(12.dp))
        val last = (labels.size - 1).toFloat()
        BoxWithConstraints(Modifier.fillMaxWidth().height(28.dp)) {
            val widthPx = constraints.maxWidth.toFloat()
            fun at(x: Float): Float {
                val p = (x / widthPx * last).coerceIn(0f, last)
                return if (continuous) p else p.roundToInt().toFloat()
            }
            Canvas(
                Modifier.fillMaxSize()
                    .pointerInput(labels, continuous) { detectTapGestures { onChange(at(it.x)) } }
                    .pointerInput(labels, continuous) { detectDragGestures { change, _ -> onChange(at(change.position.x)) } },
            ) {
                val y = size.height / 2
                val x = size.width * (position / last)
                drawLine(Color(0xFF4A4A4A), Offset(0f, y), Offset(size.width, y), 2.dp.toPx(), StrokeCap.Round)
                for (i in 1 until labels.size - 1) {
                    val tx = size.width * i / last
                    drawLine(if (tx <= x) Palette.Accent else Color(0xFF5A5A5A), Offset(tx, y - 5.dp.toPx()), Offset(tx, y + 5.dp.toPx()), 2.dp.toPx())
                }
                drawLine(Palette.Accent, Offset(0f, y), Offset(x, y), 2.dp.toPx(), StrokeCap.Round)
                drawCircle(Color.White, 11.dp.toPx(), Offset(x.coerceIn(11.dp.toPx(), size.width - 11.dp.toPx()), y))
            }
        }
        Spacer(Modifier.height(6.dp))
        Row(Modifier.fillMaxWidth()) {
            labels.forEachIndexed { i, l ->
                Text(
                    l,
                    style = Type.Small.copy(fontSize = 13.sp, color = Palette.DockText),
                    textAlign = when (i) {
                        0 -> TextAlign.Start
                        labels.size - 1 -> TextAlign.End
                        else -> TextAlign.Center
                    },
                    modifier = Modifier.weight(1f),
                )
            }
        }
    }
}

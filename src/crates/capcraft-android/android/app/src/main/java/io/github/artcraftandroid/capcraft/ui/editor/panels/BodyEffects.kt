package io.github.artcraftandroid.capcraft.ui.editor.panels

import androidx.compose.foundation.Image
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.ColorMatrix
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.unit.dp
import io.github.artcraftandroid.capcraft.core.SpeechListener
import io.github.artcraftandroid.capcraft.core.TimelineView
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.userMessage
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import kotlin.math.roundToInt
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import org.json.JSONObject

/** Where the timeline keeps each clip's body effect (the bridge's `BODY`). */
private const val BODY = "capcraftBody"

/** A body effect: the bridge's name for it, and ours. */
private class BodyLook(val kind: String, val label: String)

private val LOOKS = listOf(
    BodyLook("", "None"),
    BodyLook("blur", "Blur background"),
    BodyLook("pop", "Colour pop"),
    BodyLook("spot", "Spotlight"),
    BodyLook("neon", "Neon outline"),
    BodyLook("aura", "Aura"),
    BodyLook("lines", "Glow lines"),
    BodyLook("dream", "Dream"),
    BodyLook("trippy", "Trippy"),
    BodyLook("glitch", "Glitch"),
    BodyLook("comic", "Comic"),
)

/**
 * Body effects: looks that treat the person in the clip apart from what is behind them. The
 * person is found on the phone (the model is fetched the first time), so a new look shows on the
 * background at once and on the person when the masks are in.
 */
@Composable
fun BodyEffectsPanel(vm: EditorViewModel) {
    val clip = vm.selectedClip?.takeIf { it.kind == "video" || it.kind == "image" } ?: vm.mainClipAtPlayhead()
    if (clip == null) {
        vm.message = "Add a video first"
        vm.panel = null
        return
    }
    val scope = rememberCoroutineScope()
    val current = remember(vm.timeline?.revision, clip.id) {
        runCatching { vm.session?.extra(BODY)?.takeIf { it.isNotBlank() }?.let(::JSONObject)?.optJSONObject(clip.id)?.optString("kind") }
            .getOrNull().orEmpty()
    }
    // the job lives apart from this panel (Jobs): it goes on with the panel closed or the app put away
    val job = jobOf("body")
    fun choose(kind: String) {
        val s = vm.session ?: return
        if (kind == current) return
        if (kind.isNotEmpty() && Jobs.active != null) {
            vm.message = "Another task is still running."
            return
        }
        // taking a look off is instant; the masks for a new one are a job
        val run = if (kind.isNotEmpty()) {
            Jobs.begin("body", "Efectos de cuerpo", "Finding the person") { runCatching { s.cancelBackground() } }
        } else {
            null
        }
        val listener = jobListener(
            vm, run, { stage -> if (stage == "download") "Downloading the model" else "Finding the person" },
            done = "Efecto de cuerpo listo",
        )
        scope.launch(Threads.commands) {
            // the edit is in at once; the masks come after, through the listener
            runCatching { s.bodyEffect(clip.id, kind, listener); s.view() }
                .onSuccess { view -> launch(Dispatchers.Main) { vm.applyView(view) } }
                .onFailure { e -> launch(Dispatchers.Main) { if (run != null) Jobs.end(run, failure = e.userMessage); vm.message = e.userMessage } }
        }
    }
    val frame = vm.lastFrame
    PanelFrame("Body effects", vm, tall = true, titleOnTop = true) {
        val p = job
        if (p != null) JobLine(p, Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp))
        ChoiceGrid(LOOKS.size, Modifier.weight(1f)) { i ->
            val look = LOOKS[i]
            GridTile(look.label, look.kind == current, onClick = { choose(look.kind) }) {
                if (look.kind.isEmpty() || frame == null) {
                    Glyph(if (look.kind.isEmpty()) LucideIcons.Ban else LucideIcons.UserRound, Palette.TextSecondary, size = 26.dp)
                } else {
                    // the frame at the playhead, shaded the way the look shades the background
                    Image(
                        frame.asImageBitmap(),
                        contentDescription = null,
                        contentScale = ContentScale.Crop,
                        colorFilter = tileShade(look.kind),
                        modifier = Modifier.fillMaxSize(),
                    )
                    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                        Glyph(
                            LucideIcons.UserRound,
                            when (look.kind) {
                                "neon" -> Palette.Accent
                                "aura" -> androidx.compose.ui.graphics.Color(0xFFFFC94D)
                                "lines" -> androidx.compose.ui.graphics.Color(0xFFFF4DFF)
                                else -> androidx.compose.ui.graphics.Color.White
                            },
                            size = 28.dp,
                        )
                    }
                }
            }
        }
        Spacer(Modifier.height(8.dp))
    }
}

/** How a look's tile shades the frame: grey, dark, or softened by a dimming for blur. */
private fun tileShade(kind: String): ColorFilter? = when (kind) {
    "pop" -> ColorFilter.colorMatrix(ColorMatrix().apply { setToSaturation(0f) })
    "spot" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(0.35f, 0f, 0f, 0f, 0f, 0f, 0.35f, 0f, 0f, 0f, 0f, 0f, 0.35f, 0f, 0f, 0f, 0f, 0f, 1f, 0f)))
    "neon" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(0.55f, 0f, 0f, 0f, 0f, 0f, 0.55f, 0f, 0f, 0f, 0f, 0f, 0.55f, 0f, 0f, 0f, 0f, 0f, 1f, 0f)))
    "blur" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(0.8f, 0f, 0f, 0f, 30f, 0f, 0.8f, 0f, 0f, 30f, 0f, 0f, 0.8f, 0f, 30f, 0f, 0f, 0f, 1f, 0f)))
    "aura", "lines" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(0.6f, 0f, 0f, 0f, 0f, 0f, 0.6f, 0f, 0f, 0f, 0f, 0f, 0.6f, 0f, 0f, 0f, 0f, 0f, 1f, 0f)))
    "dream" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(0.75f, 0f, 0f, 0f, 60f, 0f, 0.75f, 0f, 0f, 55f, 0f, 0f, 0.75f, 0f, 70f, 0f, 0f, 0f, 1f, 0f)))
    // the channels turned round, as the colours cycle
    "trippy" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(0f, 0f, 1f, 0f, 0f, 1f, 0f, 0f, 0f, 0f, 0f, 1f, 0f, 0f, 0f, 0f, 0f, 0f, 1f, 0f)))
    "glitch" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(1.2f, 0f, 0f, 0f, 0f, 0f, 0.7f, 0f, 0f, 0f, 0f, 0f, 1.3f, 0f, 0f, 0f, 0f, 0f, 1f, 0f)))
    "comic" -> ColorFilter.colorMatrix(ColorMatrix(floatArrayOf(1.5f, 0f, 0f, 0f, -50f, 0f, 1.5f, 0f, 0f, -50f, 0f, 0f, 1.5f, 0f, -50f, 0f, 0f, 0f, 1f, 0f)))
    else -> null
}

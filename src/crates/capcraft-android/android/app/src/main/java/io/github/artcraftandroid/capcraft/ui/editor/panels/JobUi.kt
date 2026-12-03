package io.github.artcraftandroid.capcraft.ui.editor.panels

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import io.github.artcraftandroid.capcraft.core.SpeechListener
import io.github.artcraftandroid.capcraft.core.TimelineView
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import io.github.artcraftandroid.capcraft.ui.editor.Panel
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * The listener for an engine job that hands back a new timeline, tied to [run] (the job's place in
 * [Jobs], null when what the engine does is too quick to be one). It lives apart from any panel,
 * so a panel closed meanwhile, or the app put away, changes nothing: the result is still put in,
 * and a notification says so when the person is away. [label] says what the engine is doing at a
 * stage; [done] is what the "ready" notification says; [onResult] puts the result in (by default
 * as the project's new timeline); [onEnd] runs last, whether it worked or not.
 */
internal fun jobListener(
    vm: EditorViewModel,
    run: Jobs.Running?,
    label: (stage: String) -> String,
    done: String? = null,
    onResult: (TimelineView?) -> Unit = { it?.let(vm::applyView) },
    onEnd: (failed: Boolean) -> Unit = {},
): SpeechListener = object : SpeechListener {
    override fun onProgress(fraction: Float, stage: String) {
        if (run != null) Jobs.scope.launch { Jobs.report(run, fraction, label(stage)) }
    }

    override fun onDone(result: TimelineView?) {
        Jobs.scope.launch {
            onResult(result)
            if (run != null) Jobs.end(run, done = done)
            onEnd(false)
        }
    }

    override fun onFailed(message: String) {
        Jobs.scope.launch {
            val stopped = run?.cancelled == true
            if (!stopped) vm.message = message
            if (run != null) Jobs.end(run, failure = if (stopped) null else message)
            onEnd(true)
        }
    }
}

/** The job in hand when it is of this [kind]; null when none runs or another does. */
internal fun jobOf(kind: String): Jobs.Running? = Jobs.active?.takeIf { it.kind == kind }

/**
 * Closes the panel a job was started from when it ends, but only if that panel is still the one
 * open: the person may have moved on to another while it ran.
 */
internal fun closeIfStill(vm: EditorViewModel, opened: Panel?) {
    if (vm.panel == opened) vm.panel = null
}

/** The progress of a job on a panel: what it does and how far, the time left, a way to stop, a bar. */
@Composable
internal fun JobLine(run: Jobs.Running, modifier: Modifier = Modifier, stop: String = "Cancel") {
    Column(modifier) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("${run.label} ${(run.shown * 100).toInt()}%", style = Type.Small.copy(color = Palette.Text), modifier = Modifier.weight(1f))
            Text(stop, style = Type.Small.copy(color = Palette.Text), modifier = Modifier.clickable { Jobs.cancelActive() }.padding(8.dp))
        }
        Spacer(Modifier.height(6.dp))
        Box(Modifier.fillMaxWidth().height(3.dp).clip(RoundedCornerShape(2.dp)).background(Color(0xFF3A3A3A))) {
            Box(Modifier.fillMaxWidth(run.shown.coerceIn(0f, 1f)).height(3.dp).background(Palette.Accent))
        }
        Spacer(Modifier.height(6.dp))
        Text(
            (run.etaSeconds?.let { "Faltan ${Jobs.etaText(it)} · " } ?: "Calculando el tiempo · ") + "sigue en segundo plano",
            style = Type.Tiny.copy(color = Palette.TextSecondary),
        )
    }
}

/**
 * A small strip over the editor while a long job goes on and no panel shows it: what it is doing,
 * how far, the time left, and Cancel. Touching it opens the job's own screen when it has one
 * ([onOpen], for an export).
 */
@Composable
fun JobBanner(job: Jobs.Running, onOpen: (() -> Unit)?, modifier: Modifier = Modifier) {
    Column(
        modifier.padding(horizontal = 12.dp).fillMaxWidth().clip(RoundedCornerShape(10.dp)).background(Color(0xEE2A2A2A))
            .then(if (onOpen != null) Modifier.clickable(onClick = onOpen) else Modifier)
            .padding(start = 12.dp, end = 4.dp, top = 6.dp, bottom = 8.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            val eta = job.etaSeconds?.let { " · faltan ${Jobs.etaText(it)}" } ?: ""
            Text(
                "${job.title} · ${(job.shown * 100).toInt()}%$eta",
                style = Type.Small.copy(color = Palette.Text),
                modifier = Modifier.weight(1f),
            )
            Text("Cancelar", style = Type.Small.copy(color = Palette.Accent), modifier = Modifier.clickable { Jobs.cancelActive() }.padding(8.dp))
        }
        Box(Modifier.padding(end = 8.dp).fillMaxWidth().height(3.dp).clip(RoundedCornerShape(2.dp)).background(Color(0xFF444444))) {
            Box(Modifier.fillMaxWidth(job.shown.coerceIn(0f, 1f)).height(3.dp).background(Palette.Accent))
        }
    }
}

/**
 * Says when the editor is making the lighter copies that let big videos play smoothly: while one
 * is being written ("Optimizando…"), and for a moment after the last ("Listo"). The engine writes
 * each under a name ending in ".part.mp4" until it is whole, so the project's proxy folder tells.
 * Seen from outside, so it asks nothing of the engine: the folder is looked at every second or so.
 */
@Composable
fun ProxyBadge(projectPath: String, modifier: Modifier = Modifier) {
    var working by androidx.compose.runtime.remember { androidx.compose.runtime.mutableStateOf(false) }
    var finished by androidx.compose.runtime.remember { androidx.compose.runtime.mutableStateOf(false) }
    androidx.compose.runtime.LaunchedEffect(projectPath) {
        var lastSeen = 0L
        var since = 0L
        while (isActive) {
            val now = android.os.SystemClock.elapsedRealtime()
            val writing = withContext(Dispatchers.IO) {
                runCatching {
                    java.io.File(projectPath, "cache/proxy").listFiles { f -> f.name.endsWith(".part.mp4") }?.isNotEmpty() == true
                }.getOrDefault(false)
            }
            if (writing) {
                if (!working) since = now
                lastSeen = now
                working = true
                finished = false
            } else if (working && now - lastSeen > 4000) {
                // the gap between one copy and the next is short: only after a longer quiet is it over
                working = false
                // a copy that took no time needs no announcing
                if (lastSeen - since > 8000) {
                    finished = true
                    launch { delay(3500); finished = false }
                }
            }
            delay(1000)
        }
    }
    if (!working && !finished) return
    Row(
        modifier.clip(RoundedCornerShape(14.dp)).background(Color(0xEE2A2A2A)).padding(horizontal = 10.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (working) {
            androidx.compose.material3.CircularProgressIndicator(
                modifier = Modifier.size(12.dp), strokeWidth = 2.dp, color = Palette.Accent, trackColor = Color(0xFF444444),
            )
            Spacer(Modifier.width(8.dp))
            Text("Optimizando para que corra fluido…", style = Type.Tiny.copy(color = Palette.Text))
        } else {
            Text("Listo, ya corre fluido ✓", style = Type.Tiny.copy(color = Palette.Accent))
        }
    }
}

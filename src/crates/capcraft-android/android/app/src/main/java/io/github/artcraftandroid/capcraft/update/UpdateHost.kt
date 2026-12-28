package io.github.artcraftandroid.capcraft.update

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.compose.foundation.background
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
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.collectAsState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.repeatOnLifecycle
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.common.FriendlyDialog
import io.github.artcraftandroid.capcraft.ui.common.ProgressLine
import io.github.artcraftandroid.capcraft.ui.common.Tint
import io.github.artcraftandroid.capcraft.ui.common.WideButton
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import kotlinx.coroutines.delay

/**
 * Looks for new releases while CapCraft is on screen (right away, and then every minute) and shows
 * the "Actualizar" box when there is one. Put it once, over the app.
 */
@Composable
fun UpdateHost() {
    val context = LocalContext.current
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    LaunchedEffect(lifecycle) {
        lifecycle.repeatOnLifecycle(Lifecycle.State.STARTED) {
            while (true) {
                Updater.check(context)
                delay(60_000)
            }
        }
    }

    val state by Updater.state.collectAsState()
    val start: () -> Unit = {
        if (!context.packageManager.canRequestPackageInstalls()) {
            // once: "allow from this source" for CapCraft, then come back and tap Actualizar again
            context.startActivity(
                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${context.packageName}"))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        } else {
            Updater.install(context)
        }
    }

    when (val s = state) {
        UpdateState.Idle -> {}
        is UpdateState.Available -> UpdateDialog(
            title = "Nueva versión disponible",
            body = "Exynos ${s.info.versionName}" + sizeText(if (s.info.deltaUrl != null) s.info.deltaSize else s.info.size),
            notes = s.info.notes,
            dismiss = "Después",
            confirm = "Actualizar",
            onDismiss = Updater::postpone,
            onConfirm = start,
        )
        is UpdateState.Downloading -> UpdateDialog(
            title = "Descargando ${s.info.versionName}",
            body = "${(s.progress * 100).toInt()} %" + if (s.speed > 0) "  ·  ${speedText(s.speed)}" else "",
            progress = s.progress,
            dismiss = "Cancelar",
            onDismiss = Updater::cancel,
        )
        is UpdateState.Installing -> UpdateDialog(
            title = "Instalando ${s.info.versionName}",
            body = "Exynos se cerrará un momento y te avisará cuando esté lista.",
            progress = null,
        )
        is UpdateState.Failed -> UpdateDialog(
            title = "No se pudo actualizar",
            body = s.message,
            dismiss = "Cerrar",
            confirm = "Reintentar",
            onDismiss = Updater::dismissFailure,
            onConfirm = start,
        )
    }
}

@Composable
private fun UpdateDialog(
    title: String,
    body: String,
    notes: String = "",
    progress: Float? = -1f,
    dismiss: String? = null,
    confirm: String? = null,
    onDismiss: () -> Unit = {},
    onConfirm: () -> Unit = {},
) {
    FriendlyDialog(
        when {
            progress == null || progress >= 0f -> LucideIcons.Download
            confirm == "Reintentar" -> LucideIcons.TriangleAlert
            else -> LucideIcons.Sparkles
        },
        title,
        body,
        tint = if (confirm == "Reintentar") Tint.Warn else Tint.Main,
        onDismiss = onDismiss,
        canDismiss = dismiss != null && progress == -1f,
        content = if (notes.isEmpty() && progress == -1f) null else ({
            if (notes.isNotEmpty()) {
                Column(
                    Modifier.fillMaxWidth().heightIn(max = 220.dp).clip(RoundedCornerShape(14.dp)).background(Palette.Card)
                        .verticalScroll(rememberScrollState()).padding(14.dp),
                ) {
                    Text("Novedades", style = Type.BodyStrong)
                    Spacer(Modifier.height(4.dp))
                    Text(notes, style = Type.Small.copy(fontSize = 13.sp))
                }
            }
            // progress: null = unknown length (installing), -1 = none, 0..1 = download
            if (progress == null) LinearProgressIndicator(Modifier.fillMaxWidth(), color = Palette.Accent, trackColor = Palette.Card)
            else if (progress >= 0f) ProgressLine(progress)
        }),
    ) {
        if (confirm != null) {
            WideButton(confirm, onClick = onConfirm)
            Spacer(Modifier.height(8.dp))
        }
        if (dismiss != null) WideButton(dismiss, main = false, onClick = onDismiss)
    }
}

/** 3.2 MB/s, or 640 KB/s when slower. */
private fun speedText(bytesPerSecond: Long): String =
    if (bytesPerSecond >= 1_000_000) String.format(java.util.Locale.US, "%.1f MB/s", bytesPerSecond / 1e6)
    else "${bytesPerSecond / 1000} KB/s"

/** " · 0.5 MB" for what is about to be downloaded; nothing when the size is not known. */
private fun sizeText(bytes: Long): String = when {
    bytes <= 0 -> ""
    bytes < 10_000_000 -> String.format(java.util.Locale.US, " · %.1f MB", bytes / 1e6)
    else -> " · ${bytes / 1_000_000} MB"
}

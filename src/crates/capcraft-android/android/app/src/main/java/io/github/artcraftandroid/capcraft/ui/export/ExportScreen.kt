package io.github.artcraftandroid.capcraft.ui.export

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.core.ExportListener
import io.github.artcraftandroid.capcraft.core.ExportSettings
import io.github.artcraftandroid.capcraft.core.GifSettings
import io.github.artcraftandroid.capcraft.core.Motion
import io.github.artcraftandroid.capcraft.core.cancelExport
import io.github.artcraftandroid.capcraft.core.exportPath
import io.github.artcraftandroid.capcraft.core.exportSize
import io.github.artcraftandroid.capcraft.core.startExport
import io.github.artcraftandroid.capcraft.core.startGifExport
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.engine.Safety
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.intoBitmap
import io.github.artcraftandroid.capcraft.engine.userMessage
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import io.github.artcraftandroid.capcraft.ui.editor.exportKbps
import io.github.artcraftandroid.capcraft.ui.editor.panels.jobOf
import io.github.artcraftandroid.capcraft.ui.editor.exportResolutionOf
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.min
import kotlin.math.roundToInt
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

internal sealed interface Stage {
    data class Running(val fraction: Float) : Stage
    data class Done(val uri: Uri?) : Stage
    data class Failed(val message: String) : Stage
    data object Cancelled : Stage
}

/**
 * The export in hand, kept apart from its screen so it goes on when the screen is left or the app
 * put away: its progress lives in [Jobs] (notification with the time left and Cancel), and how it
 * ended is left in [result] for the screen, if it is still there, to show.
 */
internal object ExportRun {
    /** How the last export ended; null while one runs or before any. */
    var result by mutableStateOf<Stage?>(null)

    /** The first frame, shown over the progress. */
    var cover by mutableStateOf<Bitmap?>(null)

    /** Whether the export screen is showing, so an end with it away is said in the editor instead. */
    @Volatile var screenOpen = false

    /**
     * Starts an export: [begin] hands the engine the listener and starts it (on the engine's thread).
     * Returns what went wrong starting it, or null.
     */
    suspend fun start(context: Context, vm: EditorViewModel, gif: Boolean, begin: (ExportListener) -> Unit): Throwable? {
        val app = context.applicationContext
        result = null
        val run = Jobs.begin("export", if (gif) "Exportando el GIF" else "Exportando el video", "Exporting") { runCatching { cancelExport() } }
        val listener = object : ExportListener {
            override fun onProgress(fraction: Float) {
                Jobs.scope.launch { Jobs.report(run, fraction, "Exporting") }
            }

            override fun onDone(path: String) {
                Jobs.scope.launch {
                    val uri = withContext(Dispatchers.IO) { if (gif) publishGif(app, File(path)) else publish(app, File(path)) }
                    result = Stage.Done(uri)
                    if (!screenOpen) vm.message = if (gif) "Saved to Pictures" else "Saved to your device"
                    Jobs.end(run, done = if (gif) "GIF guardado" else "Video exportado", openUri = uri, mime = if (gif) "image/gif" else "video/mp4", always = !screenOpen)
                }
            }

            override fun onFailed(message: String, cancelled: Boolean) {
                Jobs.scope.launch {
                    result = if (cancelled) Stage.Cancelled else Stage.Failed(message)
                    if (!cancelled && !screenOpen) vm.message = "Export failed"
                    Jobs.end(run, failure = if (cancelled) null else message, always = !screenOpen)
                }
            }
        }
        // started even if the screen is left this instant: a job begun must have its engine begun too
        val problem = withContext(kotlinx.coroutines.NonCancellable) {
            withContext(Threads.commands) { runCatching { begin(listener) }.exceptionOrNull() }
        }
        if (problem != null) Jobs.end(run, failure = problem.userMessage)
        return problem
    }
}

/**
 * Exporting: the cover with the progress around it while the engine writes the file, then the
 * finished video saved to the phone's Movies folder, with sharing.
 */
@Composable
fun ExportScreen(vm: EditorViewModel, onClose: () -> Unit, onHome: () -> Unit) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var stage by remember { mutableStateOf<Stage>(Stage.Running(0f)) }
    var cover by remember { mutableStateOf<Bitmap?>(null) }
    // the export itself lives apart from this screen (ExportRun, Jobs): leaving the screen does not stop it
    val running = jobOf("export")
    val progress = running?.shown ?: 0f
    // an earlier export's ending must not show as this one's, unless this screen is only back to one still going
    remember { if (jobOf("export") == null) ExportRun.result = null }
    // a new try after a failure starts the export again
    var attempt by remember { mutableIntStateOf(0) }
    // the notification an export in the background shows its progress in; asked for once
    val notify = androidx.activity.compose.rememberLauncherForActivityResult(
        androidx.activity.result.contract.ActivityResultContracts.RequestPermission(),
    ) {}

    // leaving while a video exports leaves it going; a GIF draws from the open project, so it stops
    fun leave() {
        if (stage is Stage.Running && running != null) {
            if (vm.exportGif) runCatching { Jobs.cancelActive() } else vm.message = "It keeps exporting in the background."
        }
        onClose()
    }
    BackHandler { leave() }

    DisposableEffect(Unit) {
        ExportRun.screenOpen = true
        onDispose { ExportRun.screenOpen = false }
    }
    // how the export ended, whenever it does
    val result = ExportRun.result
    LaunchedEffect(result) {
        when (result) {
            is Stage.Done, is Stage.Failed -> stage = result
            Stage.Cancelled -> onClose()
            else -> {}
        }
    }

    LaunchedEffect(attempt) {
        if (android.os.Build.VERSION.SDK_INT >= 33 &&
            androidx.core.content.ContextCompat.checkSelfPermission(context, android.Manifest.permission.POST_NOTIFICATIONS) !=
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) {
            runCatching { notify.launch(android.Manifest.permission.POST_NOTIFICATIONS) }
        }
        val s = vm.session ?: return@LaunchedEffect
        val t = vm.timeline ?: return@LaunchedEffect
        // coming back to an export still going: show it, do not start another
        if (!vm.exportPhoto && jobOf("export") != null) {
            cover = ExportRun.cover
            return@LaunchedEffect
        }
        if (vm.exportPhoto) {
            // a photo: the frame under the playhead at the chosen size, saved straight to Pictures
            val size = exportSize(t.width, t.height, exportResolutionOf(vm).toUInt())
            val at = vm.playhead.coerceIn(0, (t.durationUs - 1).coerceAtLeast(0))
            val picture = withContext(Threads.preview) {
                runCatching { s.frame(at, size[0], size[1], Motion.STILL).intoBitmap(null) }.getOrNull()
            }
            cover = picture
            val uri = picture?.let { withContext(Dispatchers.IO) { publishPhoto(context, it) } }
            stage = if (uri != null) Stage.Done(uri) else Stage.Failed("The photo could not be saved.")
            return@LaunchedEffect
        }
        cover = withContext(Threads.preview) {
            runCatching {
                val w = 360
                val h = (w * t.height.toFloat() / t.width.toFloat()).roundToInt() / 2 * 2
                s.frame(0, w.toUInt(), h.coerceAtLeast(2).toUInt(), Motion.STILL).intoBitmap(null)
            }.getOrNull()
        }
        ExportRun.cover = cover
        val short = min(t.width.toInt(), t.height.toInt())
        val res = exportResolutionOf(vm)
        val size = exportSize(t.width, t.height, res.toUInt())
        val kbps = exportKbps(vm, size[0].toInt(), size[1].toInt())
        val gif = vm.exportGif
        // a file the project uses that has gone from the phone would stop the export halfway: say which, now
        vm.saveNow()
        val missing = withContext(Dispatchers.IO) { Safety.missingMedia(vm.path) }
        if (missing.isNotEmpty()) {
            val names = missing.take(3).joinToString(", ")
            val more = if (missing.size > 3) " y ${missing.size - 3} más" else ""
            stage = Stage.Failed("Faltan archivos que usa tu proyecto: $names$more. Vuelve a agregarlos o quítalos de la línea de tiempo.")
            return@LaunchedEffect
        }
        // a video needs room for two copies and the encoder's work: better to say so now than to stall at 99%
        if (!gif) {
            val problem = Safety.exportRoomProblem(context.applicationContext, t.durationUs, kbps)
            if (problem != null) {
                stage = Stage.Failed(problem)
                return@LaunchedEffect
            }
        }
        // one long job at a time: another still going would be lost under this one
        if (Jobs.active != null) {
            stage = Stage.Failed("Another task is still running. Wait for it to finish (or cancel it) and export again.")
            return@LaunchedEffect
        }
        val name = "CapCraft_" + SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date()) + if (gif) ".gif" else ".mp4"
        val out = withContext(Threads.commands) { exportPath(name) }
        // the app may go to the background now: the job's service keeps it going
        val problem = ExportRun.start(context, vm, gif) { listener ->
            if (gif) {
                startGifExport(s, GifSettings(out, vm.gifSize.toUInt(), vm.gifFps.toUInt()), listener)
            } else {
                startExport(s, ExportSettings(res.toUInt(), vm.exportFps.toUInt(), kbps.toUInt(), false, out), listener)
            }
        }
        if (problem != null) stage = Stage.Failed(problem.userMessage)
    }

    // a hot phone slows itself down and can stall an export: say so while it runs
    var hot by remember { mutableStateOf(false) }
    DisposableEffect(Unit) {
        val power = context.getSystemService(android.os.PowerManager::class.java)
        val watcher = android.os.PowerManager.OnThermalStatusChangedListener { status ->
            hot = status >= android.os.PowerManager.THERMAL_STATUS_SEVERE
        }
        runCatching { power?.addThermalStatusListener(watcher) }
        onDispose { runCatching { power?.removeThermalStatusListener(watcher) } }
    }

    // keep the screen on while exporting
    val view = androidx.compose.ui.platform.LocalView.current
    DisposableEffect(stage is Stage.Running) {
        view.keepScreenOn = stage is Stage.Running
        onDispose { view.keepScreenOn = false }
    }

    // the page takes its colour from the video, deepening to black at the foot
    val tone = remember(cover) {
        cover?.let { c ->
            val one = android.graphics.Bitmap.createScaledBitmap(c, 1, 1, true).getPixel(0, 0)
            Color(android.graphics.Color.red(one) / 255f * 0.45f, android.graphics.Color.green(one) / 255f * 0.45f, android.graphics.Color.blue(one) / 255f * 0.45f)
        } ?: Color(0xFF1A1A1A)
    }
    Column(
        Modifier.fillMaxSize()
            .background(androidx.compose.ui.graphics.Brush.verticalGradient(listOf(tone, Color(0xFF0D0D0D))))
            .statusBarsPadding().navigationBarsPadding()
            .clickable(enabled = false) {},
    ) {
        Row(Modifier.fillMaxWidth().height(50.dp).padding(horizontal = 4.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(44.dp).clickable { leave() }, contentAlignment = Alignment.Center) {
                Glyph(if (stage is Stage.Done) LucideIcons.ChevronLeft else LucideIcons.X, Palette.Text, size = 26.dp)
            }
            Spacer(Modifier.weight(1f))
            if (stage is Stage.Done) {
                Text("Done", style = Type.BodyStrong, modifier = Modifier.clickable(onClick = onHome).padding(12.dp))
            }
        }
        Column(Modifier.fillMaxWidth().weight(1f), horizontalAlignment = Alignment.CenterHorizontally) {
            Spacer(Modifier.height(24.dp))
            val b = cover
            val t = vm.timeline
            val aspect = if (t != null && t.height > 0u) t.width.toFloat() / t.height.toFloat() else 9f / 16f
            Box(
                Modifier.height(300.dp).aspectRatio(aspect.coerceIn(0.4f, 2.2f)).clip(RoundedCornerShape(10.dp)).background(Color.Black),
                contentAlignment = Alignment.Center,
            ) {
                val st = stage
                if (st is Stage.Done && st.uri != null && !vm.exportGif && !vm.exportPhoto) {
                    // the finished video, playing quietly in place of the cover
                    androidx.compose.ui.viewinterop.AndroidView(
                        factory = { ctx ->
                            android.widget.VideoView(ctx).apply {
                                setOnPreparedListener { mp ->
                                    mp.isLooping = true
                                    mp.setVolume(0f, 0f)
                                    start()
                                }
                                setVideoURI(st.uri)
                            }
                        },
                        modifier = Modifier.fillMaxSize(),
                    )
                } else if (b != null) {
                    Image(b.asImageBitmap(), contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
                }
                if (stage is Stage.Running) {
                    // the share done, written over the dimmed cover
                    Box(Modifier.fillMaxSize().background(Color(0x99000000)), contentAlignment = Alignment.Center) {
                        Text("${(progress * 100).roundToInt()}%", style = Type.Title.copy(fontSize = 30.sp, fontWeight = androidx.compose.ui.text.font.FontWeight.Bold))
                    }
                    Box(
                        Modifier.align(Alignment.BottomStart).fillMaxWidth(progress.coerceIn(0f, 1f)).height(3.dp).background(Palette.Accent),
                    )
                }
            }
            Spacer(Modifier.height(28.dp))
            when (val st = stage) {
                is Stage.Running -> {
                    // a tip between two rules, as the page keeps the user waiting
                    Row(Modifier.padding(horizontal = 24.dp), verticalAlignment = Alignment.CenterVertically) {
                        Box(Modifier.weight(1f).height(1.dp).background(Color(0x33FFFFFF)))
                        Glyph(LucideIcons.Lightbulb, Palette.TextSecondary, size = 16.dp, modifier = Modifier.padding(horizontal = 8.dp))
                        Text(
                            "You can leave CapCraft while the video saves",
                            style = Type.Small.copy(textAlign = TextAlign.Center),
                            modifier = Modifier.width(240.dp),
                        )
                        Box(Modifier.padding(start = 8.dp).weight(1f).height(1.dp).background(Color(0x33FFFFFF)))
                    }
                    Spacer(Modifier.height(10.dp))
                    running?.etaSeconds?.let {
                        Text("Faltan ${Jobs.etaText(it)}", style = Type.Small.copy(color = Palette.TextSecondary))
                    } ?: Text("Calculando el tiempo…", style = Type.Small.copy(color = Palette.TextSecondary))
                    Spacer(Modifier.height(18.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                        if (!vm.exportGif) {
                            Box(
                                Modifier.clip(RoundedCornerShape(8.dp)).background(Color(0x26FFFFFF)).clickable { leave() }
                                    .padding(horizontal = 18.dp, vertical = 10.dp),
                            ) { Text("Keep editing", style = Type.BodyStrong) }
                        }
                        Box(
                            Modifier.clip(RoundedCornerShape(8.dp)).background(Color(0x26FFFFFF)).clickable { Jobs.cancelActive() }
                                .padding(horizontal = 18.dp, vertical = 10.dp),
                        ) { Text("Cancel", style = Type.BodyStrong) }
                    }
                    if (hot) {
                        Spacer(Modifier.height(14.dp))
                        Text(
                            "El teléfono está muy caliente y puede ir más lento. Déjalo descansar un momento o baja la calidad si se atora.",
                            style = Type.Small.copy(textAlign = TextAlign.Center, color = Color(0xFFFFB74D)),
                            modifier = Modifier.padding(horizontal = 32.dp),
                        )
                    }
                }
                is Stage.Done -> {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Glyph(LucideIcons.CircleCheck, Palette.Accent, size = 20.dp)
                        Spacer(Modifier.width(6.dp))
                        Text(if (vm.exportGif || vm.exportPhoto) "Saved to Pictures" else "Saved to your device", style = Type.BodyStrong.copy(fontSize = 16.sp))
                    }
                    Spacer(Modifier.height(26.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(36.dp)) {
                        ShareTarget(LucideIcons.Share2, "Share") { st.uri?.let { share(context, it) } }
                        ShareTarget(LucideIcons.ExternalLink, "Open") { st.uri?.let { open(context, it, vm.exportGif, vm.exportPhoto) } }
                    }
                }
                // stopped: the screen is already on its way out
                Stage.Cancelled -> {}
                is Stage.Failed -> {
                    Text("Export failed", style = Type.Title)
                    Spacer(Modifier.height(8.dp))
                    Text(st.message, style = Type.Small.copy(textAlign = TextAlign.Center), modifier = Modifier.padding(horizontal = 32.dp))
                    Spacer(Modifier.height(20.dp))
                    Box(
                        Modifier.clip(RoundedCornerShape(8.dp)).background(Palette.Accent).clickable {
                            stage = Stage.Running(0f)
                            attempt++
                        }.padding(horizontal = 24.dp, vertical = 10.dp),
                    ) { Text("Try again", style = Type.BodyStrong.copy(color = Color.White)) }
                }
            }
        }
        if (stage is Stage.Done) {
            Box(
                Modifier.padding(16.dp).fillMaxWidth().height(44.dp).clip(RoundedCornerShape(8.dp)).background(Color(0x22FFFFFF)).clickable(onClick = onHome),
                contentAlignment = Alignment.Center,
            ) { Text("New project", style = Type.BodyStrong) }
        }
    }
}

/** One way to send the finished video on: a round button and its name under it. */
@Composable
private fun ShareTarget(icon: androidx.compose.ui.graphics.vector.ImageVector, label: String, onClick: () -> Unit) {
    Column(Modifier.clickable(onClick = onClick), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(52.dp).clip(RoundedCornerShape(26.dp)).background(Color(0x26FFFFFF)), contentAlignment = Alignment.Center) {
            Glyph(icon, Palette.Text, size = 22.dp)
        }
        Spacer(Modifier.height(6.dp))
        Text(label, style = Type.Small.copy(color = Palette.Text))
    }
}

/** Opens the saved file in whatever app the phone shows videos or pictures with. */
private fun open(context: Context, uri: Uri, gif: Boolean, photo: Boolean = false) {
    runCatching {
        context.startActivity(
            android.content.Intent(android.content.Intent.ACTION_VIEW).setDataAndType(uri, if (photo) "image/jpeg" else if (gif) "image/gif" else "video/mp4")
                .addFlags(android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION or android.content.Intent.FLAG_ACTIVITY_NEW_TASK),
        )
    }
}

/** Saves a still as a JPEG in Pictures/CapCraft. */
private fun publishPhoto(context: Context, picture: Bitmap): Uri? = runCatching {
    val name = "CapCraft_" + SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date()) + ".jpg"
    val values = ContentValues().apply {
        put(MediaStore.Images.Media.DISPLAY_NAME, name)
        put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
        put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/CapCraft")
        put(MediaStore.Images.Media.IS_PENDING, 1)
    }
    val resolver = context.contentResolver
    val uri = resolver.insert(MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), values)
        ?: return@runCatching null
    resolver.openOutputStream(uri)?.use { out -> picture.compress(Bitmap.CompressFormat.JPEG, 95, out) }
    values.clear()
    values.put(MediaStore.Images.Media.IS_PENDING, 0)
    resolver.update(uri, values, null, null)
    uri
}.getOrNull()

/** Copies a finished GIF into Pictures/CapCraft and deletes the cache copy. */
private fun publishGif(context: Context, file: File): Uri? = runCatching {
    val values = ContentValues().apply {
        put(MediaStore.Images.Media.DISPLAY_NAME, file.name)
        put(MediaStore.Images.Media.MIME_TYPE, "image/gif")
        put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/CapCraft")
        put(MediaStore.Images.Media.IS_PENDING, 1)
    }
    val resolver = context.contentResolver
    val uri = resolver.insert(MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), values)
        ?: return@runCatching null
    resolver.openOutputStream(uri)?.use { out -> file.inputStream().use { it.copyTo(out, 1 shl 16) } }
    values.clear()
    values.put(MediaStore.Images.Media.IS_PENDING, 0)
    resolver.update(uri, values, null, null)
    file.delete()
    uri
}.getOrNull()

/** Copies the finished file into Movies/CapCraft and deletes the cache copy. */
private fun publish(context: Context, file: File): Uri? = runCatching {
    val values = ContentValues().apply {
        put(MediaStore.Video.Media.DISPLAY_NAME, file.name)
        put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
        put(MediaStore.Video.Media.RELATIVE_PATH, Environment.DIRECTORY_MOVIES + "/CapCraft")
        put(MediaStore.Video.Media.IS_PENDING, 1)
    }
    val resolver = context.contentResolver
    val uri = resolver.insert(MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY), values)
        ?: return@runCatching null
    resolver.openOutputStream(uri)?.use { out -> file.inputStream().use { it.copyTo(out, 1 shl 16) } }
    values.clear()
    values.put(MediaStore.Video.Media.IS_PENDING, 0)
    resolver.update(uri, values, null, null)
    file.delete()
    uri
}.getOrNull()

private fun share(context: Context, uri: Uri) {
    val send = Intent(Intent.ACTION_SEND).apply {
        type = context.contentResolver.getType(uri) ?: "video/mp4"
        putExtra(Intent.EXTRA_STREAM, uri)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }
    context.startActivity(Intent.createChooser(send, null))
}

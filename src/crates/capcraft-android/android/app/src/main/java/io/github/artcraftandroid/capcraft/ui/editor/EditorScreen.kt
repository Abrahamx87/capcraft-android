package io.github.artcraftandroid.capcraft.ui.editor

import android.app.Application
import android.graphics.Bitmap
import android.net.Uri
import android.os.SystemClock
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.CircularProgressIndicator
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.text.drawText
import androidx.compose.foundation.gestures.draggable
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.findRootCoordinates
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.AndroidUiDispatcher
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import io.github.artcraftandroid.capcraft.core.Motion
import io.github.artcraftandroid.capcraft.engine.Media
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.clock
import io.github.artcraftandroid.capcraft.engine.intoBitmap
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.MaterialIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.common.Toast
import io.github.artcraftandroid.capcraft.ui.editor.panels.PanelHost
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.ui.editor.panels.GUIDE_HEIGHT
import io.github.artcraftandroid.capcraft.ui.editor.panels.JobBanner
import io.github.artcraftandroid.capcraft.ui.editor.panels.ProxyBadge
import io.github.artcraftandroid.capcraft.ui.export.ExportScreen
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.conflate
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import kotlin.math.min
import kotlin.math.roundToInt

@Composable
fun EditorScreen(path: String, incoming: List<Uri>, then: String? = null, close: () -> Unit) {
    val app = LocalContext.current.applicationContext as Application
    val vm: EditorViewModel = viewModel(key = path, factory = EditorViewModel.Factory(app, path))
    val scope = rememberCoroutineScope()
    var exporting by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) { vm.open(incoming, then) }
    // the picker marks what this project holds already
    androidx.compose.runtime.DisposableEffect(path) {
        io.github.artcraftandroid.capcraft.ui.common.MediaPick.project = path
        onDispose { io.github.artcraftandroid.capcraft.ui.common.MediaPick.project = null }
    }
    // a project gets its cover as soon as it has a picture, in case the app is not left cleanly
    val hasMedia = (vm.timeline?.durationUs ?: 0L) > 0L
    LaunchedEffect(hasMedia) {
        if (hasMedia && !java.io.File(vm.path, "cover.jpg").exists()) saveCover(vm)
    }

    // Saved, cover and all, whenever the app goes to the background: it may not come back.
    val lifecycle = androidx.lifecycle.compose.LocalLifecycleOwner.current
    androidx.compose.runtime.DisposableEffect(lifecycle) {
        val observer = androidx.lifecycle.LifecycleEventObserver { _, event ->
            if (event == androidx.lifecycle.Lifecycle.Event.ON_STOP) {
                vm.stop()
                scope.launch {
                    saveCover(vm)
                    vm.saveNow()
                }
            }
        }
        lifecycle.lifecycle.addObserver(observer)
        onDispose { lifecycle.lifecycle.removeObserver(observer) }
    }

    fun leave() {
        scope.launch {
            vm.stop()
            saveCover(vm)
            vm.close()
            close()
        }
    }

    fun export() {
        vm.stop()
        if ((vm.timeline?.durationUs ?: 0L) <= 0L) vm.message = "Add media first" else exporting = true
    }

    BackHandler {
        when {
            exporting -> exporting = false
            vm.editingCover -> vm.editingCover = false
            vm.fullscreen -> vm.fullscreen = false
            vm.panel != null -> vm.panel = null
            vm.selected != null -> vm.select(null)
            vm.dock.size > 1 -> vm.dock = vm.dock.dropLast(1)
            else -> leave()
        }
    }

    // The player's clock, once a frame, while playing.
    LaunchedEffect(vm.playing) {
        if (!vm.playing) return@LaunchedEffect
        withContext(AndroidUiDispatcher.Main) {
            while (isActive && vm.playing) {
                androidx.compose.runtime.withFrameNanos { }
                vm.tick()
            }
        }
    }

    // how far above the screen's foot the preview ends: a notice shows just above it, as the reference's do
    var belowPreview by remember { mutableStateOf(0f) }
    val density = androidx.compose.ui.platform.LocalDensity.current
    Box(Modifier.fillMaxSize().background(Palette.EditorTop)) {
        Column(Modifier.fillMaxSize().statusBarsPadding()) {
            TopBar(vm = vm, onClose = ::leave, onExport = ::export)
            BoxWithConstraints(Modifier.weight(1f).fillMaxWidth()) {
                // the preview and the timeline share what the bars leave, about 60:40
                val free = maxHeight - EditorMetrics.PlayBarHeight - QUICK_HEIGHT
                val usual = maxOf(EditorMetrics.TimelineHeight, free * 0.4f)
                // the user's own height; with a panel open the usual one, which panels are made to cover
                val timelineHeight = if (vm.timelineUser > 0f && vm.panel == null) vm.timelineUser.dp.coerceIn(150.dp, maxOf(150.dp, free * 0.72f)) else usual
                // los paneles tapan la línea de tiempo y también la barra de corte
                vm.timelineHeight = usual + QUICK_HEIGHT
                vm.areaHeight = maxHeight
                Column(Modifier.fillMaxSize()) {
                    Box(
                        Modifier.weight(1f).fillMaxWidth().onGloballyPositioned { at ->
                            val root = at.findRootCoordinates().size.height
                            belowPreview = root - at.boundsInRoot().bottom
                        },
                    ) {
                        // under the full-screen player it is hidden, and would make every frame a second time
                        if (!vm.fullscreen) Preview(vm, Modifier.fillMaxSize())
                    }
                    PlayBar(vm, usual.value, (free * 0.72f).value)
                    Box(Modifier.fillMaxWidth().height(timelineHeight)) {
                        Timeline(vm, Modifier.fillMaxSize())
                    }
                    QuickBar(vm)
                    // con la Guía abierta todo sube: la vista previa y la línea de tiempo siguen a la vista
                    val room = (free - timelineHeight - 180.dp).coerceAtLeast(0.dp)
                    val raised by androidx.compose.animation.core.animateDpAsState(
                        if (vm.panel == Panel.LyricGuide) minOf(GUIDE_HEIGHT - EditorMetrics.DockHeight - QUICK_HEIGHT, room) else 0.dp,
                        label = "guide",
                    )
                    Spacer(Modifier.height(raised))
                }
            }
            Box(Modifier.fillMaxWidth().background(Palette.Timeline).navigationBarsPadding()) { Dock(vm) }
        }
        PanelHost(vm)
        if (vm.recording && vm.prompter.isNotBlank()) Teleprompter(vm.prompter)
        if (vm.toolSearch) ToolSearch(vm) { vm.toolSearch = false }
        vm.allTools?.let { AllTools(it) { vm.allTools = null } }
        if (vm.fullscreen) FullscreenPreview(vm)
        if (vm.exportSheet) ExportSheet(vm, onExport = ::export)
        if (vm.editingCover) CoverEditor(vm, onClose = { vm.editingCover = false })
        vm.busy?.let { Busy(it) }
        // the first long job asks to be allowed to leave notices (progress, and "ready" when the app is away)
        val context = androidx.compose.ui.platform.LocalContext.current
        val askNotices = androidx.activity.compose.rememberLauncherForActivityResult(
            androidx.activity.result.contract.ActivityResultContracts.RequestPermission(),
        ) {}
        val jobGoing = Jobs.active != null
        androidx.compose.runtime.LaunchedEffect(jobGoing) {
            if (jobGoing && android.os.Build.VERSION.SDK_INT >= 33 &&
                androidx.core.content.ContextCompat.checkSelfPermission(context, android.Manifest.permission.POST_NOTIFICATIONS) !=
                android.content.pm.PackageManager.PERMISSION_GRANTED
            ) {
                runCatching { askNotices.launch(android.Manifest.permission.POST_NOTIFICATIONS) }
            }
        }
        // over the editor, under the top bar: a long job going on (captions, an effect, an export) with
        // nothing else on screen to show it, and the lighter copies being made for smooth playback
        Column(
            Modifier.align(Alignment.TopCenter).statusBarsPadding().padding(top = EditorMetrics.TopBarHeight + 4.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            val background = Jobs.active
            if (background != null && vm.panel == null && !exporting && !vm.exportSheet) {
                JobBanner(background, onOpen = if (background.kind == "export") ({ exporting = true }) else null)
            }
            // al reproducir se detienen las copias, y el letrero taparía el video
            if (!exporting && !vm.playing && !vm.fullscreen && vm.panel == null && !vm.exportSheet && vm.allTools == null) ProxyBadge(vm.path, Modifier.padding(start = 12.dp))
        }
        if (exporting) {
            ExportScreen(vm, onClose = { exporting = false }, onHome = { exporting = false; leave() })
        }
        Toast(vm.message, bottom = with(density) { belowPreview.toDp() } + 28.dp) { vm.message = null }
    }
}

/** Sizes shared by the editor's parts. */
object EditorMetrics {
    val TopBarHeight = 50.dp
    val PlayBarHeight = 40.dp
    val TimelineHeight = 236.dp
    val DockHeight = 70.dp
}

@Composable
private fun TopBar(vm: EditorViewModel, onClose: () -> Unit, onExport: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().height(EditorMetrics.TopBarHeight).padding(horizontal = 4.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(Modifier.padding(start = 6.dp).size(44.dp, 50.dp).clickable(onClick = onClose), contentAlignment = Alignment.Center) {
            Glyph(LucideIcons.X, Palette.DockText, size = 26.dp, description = "Close")
        }
        // finding a tool by its name, beside the close button as the reference has it
        Box(Modifier.size(44.dp, 50.dp).clickable { vm.stop(); vm.toolSearch = true }, contentAlignment = Alignment.Center) {
            Glyph(LucideIcons.Search, Palette.DockText, size = 24.dp, description = "Find a tool")
        }
        Spacer(Modifier.weight(1f))
        val t = vm.timeline
        val short = t?.let { min(it.width.toInt(), it.height.toInt()) } ?: 1080
        Row(
            Modifier
                .height(32.dp)
                .clip(RoundedCornerShape(6.dp))
                .background(Palette.Chip)
                .clickable { vm.panel = null; vm.exportSheet = true }
                .padding(start = 12.dp, end = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                if (vm.exportGif) "GIF" else resolutionLabel(vm.exportResolution ?: short),
                style = Type.BodyStrong.copy(fontSize = 15.sp, fontWeight = FontWeight.SemiBold),
            )
            Glyph(MaterialIcons.ArrowDropDown, Palette.Text, size = 20.dp)
        }
        Spacer(Modifier.width(9.dp))
        Box(
            Modifier
                .height(32.dp)
                .clip(RoundedCornerShape(6.dp))
                .background(Palette.Accent)
                .clickable(onClick = onExport)
                .padding(horizontal = 14.dp),
            contentAlignment = Alignment.Center,
        ) {
            Text("Export", style = Type.BodyStrong.copy(color = Palette.OnAccent, fontSize = 15.sp, fontWeight = FontWeight.Medium))
        }
        Spacer(Modifier.width(16.dp))
    }
}

/** "1080P" for a 1080-pixel short side, "2K"/"4K" above. */
fun resolutionLabel(short: Int): String = when {
    short >= 2160 -> "4K"
    short >= 1440 -> "2K"
    else -> "${short}P"
}

/**
 * The composited frame at the playhead. While paused, every playhead or edit change asks for a new
 * frame (the newest wins); while playing, each frame of the timeline is drawn once, when the display reaches it.
 */
@Composable
fun Preview(vm: EditorViewModel, modifier: Modifier) {
    BoxWithConstraints(modifier.background(Palette.EditorTop), contentAlignment = Alignment.Center) {
        val t = vm.timeline
        if (t == null) {
            CircularProgressIndicator(color = Palette.Accent, modifier = Modifier.size(28.dp), strokeWidth = 2.dp)
            return@BoxWithConstraints
        }
        val density = LocalDensity.current
        val boxW = with(density) { maxWidth.toPx() }
        val boxH = with(density) { maxHeight.toPx() }
        val aspect = t.width.toFloat() / t.height.toFloat().coerceAtLeast(1f)
        val (shownW, shownH) = if (boxW / boxH > aspect) (boxH * aspect) to boxH else boxW to (boxW / aspect)
        // the frame the engine draws: the shown size, at most 1080 on its short side, or 720 while the
        // phone is warm, so the preview asks less of it before it has to slow itself down
        val warm = io.github.artcraftandroid.capcraft.engine.rememberThermalStatus() >= android.os.PowerManager.THERMAL_STATUS_MODERATE
        val cap = min(1f, (if (vm.lightPreview) 480f else if (warm) 720f else 1080f) / min(shownW, shownH).coerceAtLeast(1f))
        val frameW = ((shownW * cap).roundToInt() / 2 * 2).coerceAtLeast(2)
        val frameH = ((shownH * cap).roundToInt() / 2 * 2).coerceAtLeast(2)
        val drawn = remember { intArrayOf(0, 0) }
        if (!vm.resizing || drawn[0] == 0) { drawn[0] = frameW; drawn[1] = frameH }
        val image = rememberFrames(vm, drawn[0], drawn[1])
        Box(
            Modifier
                .size(with(density) { shownW.toDp() }, with(density) { shownH.toDp() })
                .background(Color.Black),
        ) {
            image?.let { Image(it, contentDescription = null, contentScale = ContentScale.FillBounds, modifier = Modifier.fillMaxSize()) }
            // while drawing, the finger draws on the frame instead of moving what is on it
            // the eyedropper's tap goes to the picture, not into a stroke
            if (vm.panel == Panel.Draw && vm.pickColor == null) {
                io.github.artcraftandroid.capcraft.ui.editor.panels.DrawSurface(Modifier.fillMaxSize())
            } else if (vm.panel == Panel.Tracking || vm.panel == Panel.CameraTracking) {
                io.github.artcraftandroid.capcraft.ui.editor.panels.TrackSurface(Modifier.fillMaxSize())
            } else if (vm.panel == Panel.Chroma && io.github.artcraftandroid.capcraft.ui.editor.panels.ChromaPick.at != null) {
                io.github.artcraftandroid.capcraft.ui.editor.panels.ChromaSurface(vm, Modifier.fillMaxSize())
            } else if (vm.panel == Panel.Mask) {
                io.github.artcraftandroid.capcraft.ui.editor.panels.MaskSurface(vm, Modifier.fillMaxSize())
            } else if (vm.panel == Panel.CustomCutout) {
                io.github.artcraftandroid.capcraft.ui.editor.panels.CutoutSurface(vm, Modifier.fillMaxSize())
            } else if (!vm.fullscreen) {
                PreviewOverlay(vm, Modifier.fillMaxSize())
            }
        }
        if (t.rows.all { it.clips.isEmpty() }) {
            Text("Add media to start editing", style = Type.Small)
        }
    }
}

/** How long the playhead rests after a scrub before the monitor shows the exact frame, milliseconds. */
private const val SCRUB_REST_MS = 150L

/** Counts the frames a drag of the playhead gets and how long each took, logged when it rests, as playback logs its rate. */
private class ScrubMeter {
    private var frames = 0
    private var busy = 0L
    private var first = 0L
    private var last = 0L
    fun add(started: Long) {
        val now = System.nanoTime()
        if (frames == 0) first = started
        frames++
        busy += now - started
        last = now
    }
    fun rest(width: Int, height: Int) {
        if (frames == 0) return
        val span = (last - first).coerceAtLeast(1L)
        val line = "scrub %d frames, %.1f fps, %.1f ms a frame at %dx%d".format(frames, frames * 1e9 / span, busy / 1e6 / frames, width, height)
        android.util.Log.d("CapCraft", line)
        io.github.artcraftandroid.capcraft.engine.Diagnostics.note(line)
        frames = 0
        busy = 0L
    }
}

/**
 * How many frames are made ahead of the playhead while it plays: a sixth of a second whatever the project's rate. Four
 * were that at 24 a second, but at 60 only a fifteenth, and any cut dearer than that was seen as a jolt.
 */
private fun framesAhead(num: Long, den: Long): Int = (num / (6 * den)).toInt().coerceIn(4, 12)

/**
 * How sharp the monitor plays: the size of the screen while the phone keeps up, and a step or two less where a
 * project asks more than it can give, as every phone editor does. The picture at rest and the export are always
 * whole. It belongs to the project open, so it is learnt once.
 */
class PreviewLoad {
    private val steps = floatArrayOf(1f, 0.78f, 0.6f)
    private var step = 0
    private var ease = 1.0
    val scale: Float get() = steps[step]

    /** A play begins: back up a step if the last one had half its time to spare. */
    fun begin() {
        if (step > 0 && ease < 0.5) step--
        ease = 1.0
    }

    /** Two seconds of play: [load] is the part of its time a frame took to make. Whether the size changed. */
    fun settle(load: Double, skipped: Long, made: Int): Boolean {
        if (made == 0) return false
        ease = load
        if (load < 0.92 || skipped < made / 8 + 2 || step == steps.size - 1) return false
        step++
        return true
    }
}

/**
 * Three bitmaps the engine draws into in turn while the playhead rests or is dragged, so the one on screen is
 * never written mid-frame.
 */
private class FrameBuffers {
    private val bitmaps = arrayOfNulls<Bitmap>(3)
    private var next = 0
    fun take(): Bitmap? = bitmaps[next]
    fun put(b: Bitmap) {
        bitmaps[next] = b
        next = (next + 1) % bitmaps.size
    }
}

@Composable
private fun rememberFrames(vm: EditorViewModel, width: Int, height: Int): ImageBitmap? {
    var image by remember { mutableStateOf<ImageBitmap?>(null) }
    val buffers = remember { FrameBuffers() }
    val meter = remember { ScrubMeter() }
    val session = vm.session
    val revision = vm.timeline?.revision
    LaunchedEffect(session, revision, width, height, vm.playing) {
        val s = session ?: return@LaunchedEffect
        if (vm.playing) {
            // which frame of the timeline an instant falls in, and the instant a frame is made for: a quarter of the way
            // in, as the engine takes the frame nearest the time it is asked for, and the middle was a tie that
            // rounding settled both ways, so one frame in three came back as the one before it
            val num = (vm.timeline?.fpsNum ?: 30L).coerceAtLeast(1L)
            val den = (vm.timeline?.fpsDen ?: 1L).coerceAtLeast(1L)
            fun frameAt(us: Long) = us * num / (den * 1_000_000L)
            fun timeOf(frame: Long) = (4 * frame + 1) * den * 1_000_000L / (4 * num)
            val period = den * 1_000_000_000.0 / num
            val lead = framesAhead(num, den)
            val end = vm.timeline?.durationUs ?: 0L
            // a play that ran with time to spare lets the next one try a step sharper
            vm.previewLoad.begin()
            var w = width
            var h = height
            fun resize() {
                w = ((width * vm.previewLoad.scale).roundToInt() / 2 * 2).coerceAtLeast(2)
                h = ((height * vm.previewLoad.scale).roundToInt() / 2 * 2).coerceAtLeast(2)
            }
            resize()
            // bitmaps nobody is looking at, to draw the next frames into
            val free = ArrayDeque<Bitmap>()
            // the frames made and not shown yet, in order
            val ahead = ArrayDeque<Pair<Long, Bitmap>>()
            var spent = 0L
            suspend fun make(frame: Long): Bitmap? {
                val into = free.removeLastOrNull()
                return withContext(Threads.preview) {
                    val started = System.nanoTime()
                    val b = runCatching { s.frame(timeOf(frame), w.toUInt(), h.toUInt(), Motion.PLAYING) }.getOrNull()?.intoBitmap(into)
                    spent = System.nanoTime() - started
                    b
                }
            }
            val pressedAt = System.nanoTime()
            var skipped = 0L
            var made = 0
            var busy = 0L
            withContext(AndroidUiDispatcher.Main) {
                // One hand makes the frames, a few ahead of the playhead, and the other shows each when its time
                // comes: a frame dear to make - a cut, a word slamming in - is paid for with the time the easy
                // ones before it left over, and is not seen. When the engine cannot keep up at all, the frames it
                // will be late for are skipped and not caught up on, so the picture keeps time with the sound.
                val maker = launch {
                    var last = -1L
                    var usual = 0.0
                    while (isActive && vm.playing) {
                        val now = frameAt(vm.playhead)
                        if (last > now + lead + 1) {
                            // the playhead went back: what is waiting is from another place
                            while (ahead.isNotEmpty()) free.addLast(ahead.removeFirst().second)
                            last = now - 1
                        }
                        val late = if (last < 0) 0L else (usual / period).toLong().coerceIn(0L, 30L)
                        val next = if (last >= now) last + 1 else maxOf(last + 1, now + late)
                        if (ahead.size >= lead || (end > 0 && timeOf(next) >= end)) {
                            androidx.compose.runtime.withFrameNanos { }
                            continue
                        }
                        val b = make(next) ?: break
                        if (last >= 0) skipped += next - last - 1
                        last = next
                        ahead.addLast(next to b)
                        made++
                        busy += spent
                        usual = if (usual == 0.0) spent.toDouble() else usual * 0.8 + spent * 0.2
                    }
                }
                val seen = ArrayDeque<Bitmap>()
                var shown = 0
                var since = System.nanoTime()
                while (isActive && vm.playing) {
                    androidx.compose.runtime.withFrameNanos { }
                    val now = frameAt(vm.playhead)
                    var due: Bitmap? = null
                    while (ahead.isNotEmpty() && ahead.first().first <= now) {
                        due?.let(free::addLast)
                        due = ahead.removeFirst().second
                    }
                    if (due != null) {
                        image = due.asImageBitmap()
                        if (shown == 0 && seen.isEmpty()) io.github.artcraftandroid.capcraft.engine.Diagnostics.note("play: first frame after %.0f ms".format((System.nanoTime() - pressedAt) / 1e6))
                        shown++
                        // the one it takes the place of may still be on its way to the glass
                        seen.addLast(due)
                        if (seen.size > 3) free.addLast(seen.removeFirst())
                    } else if (maker.isCompleted) {
                        break
                    }
                    val at = System.nanoTime()
                    if (at - since >= 2_000_000_000L) {
                        val each = if (made > 0) busy / 1e6 / made else 0.0
                        val line = "preview %.1f fps at %dx%d, %d frames skipped, %.1f ms a frame".format(shown * 1e9 / (at - since), w, h, skipped, each)
                        android.util.Log.d("CapCraft", line)
                        io.github.artcraftandroid.capcraft.engine.Diagnostics.note(line)
                        if (vm.previewLoad.settle(each * 1e6 / period, skipped, made)) resize()
                        shown = 0
                        skipped = 0
                        made = 0
                        busy = 0
                        since = at
                    }
                }
                maker.cancel()
            }
        } else {
            suspend fun show(at: Long, motion: Motion) {
                val started = System.nanoTime()
                val pic = withContext(Threads.preview) {
                    runCatching { s.frame(at, width.toUInt(), height.toUInt(), motion) }.getOrNull()
                } ?: return
                if (motion == Motion.SCRUBBING) meter.add(started)
                val b = pic.intoBitmap(buffers.take()) ?: return
                buffers.put(b)
                vm.lastFrame = b
                image = b.asImageBitmap()
            }
            var rest: Job? = null
            // every frame made is shown, and the next is made for wherever the playhead is by then:
            // a drag moves it faster than frames are made, and waiting for it to hold still showed few
            snapshotFlow { vm.playhead }.conflate().collect { playhead ->
                rest?.cancel()
                // the last frame, not the black just past it, at the very end
                val end = vm.timeline?.durationUs ?: 0L
                val at = if (end > 0 && playhead >= end) (end - 34_000).coerceAtLeast(0) else playhead
                if (SystemClock.uptimeMillis() - vm.scrubbedAt < SCRUB_REST_MS) {
                    // under a finger, the light scrub copy; once the playhead rests, the exact frame
                    show(at, Motion.SCRUBBING)
                    rest = launch {
                        delay(SCRUB_REST_MS)
                        meter.rest(width, height)
                        show(at, Motion.STILL)
                    }
                } else {
                    show(at, Motion.STILL)
                }
            }
        }
    }
    return image
}

@Composable
private fun PlayBar(vm: EditorViewModel, usual: Float, tallest: Float) {
    val t = vm.timeline
    val density = LocalDensity.current.density
    val haptics = androidx.compose.ui.platform.LocalHapticFeedback.current
    // where the finger has the edge, before it catches on the usual height
    val pulled = remember { floatArrayOf(0f) }
    val pull = androidx.compose.foundation.gestures.rememberDraggableState { dy ->
        pulled[0] = (pulled[0] - dy / density).coerceIn(150f, maxOf(150f, tallest))
        val next = if (kotlin.math.abs(pulled[0] - usual) < 10f) 0f else pulled[0]
        if (next == 0f && vm.timelineUser != 0f) haptics.performHapticFeedback(androidx.compose.ui.hapticfeedback.HapticFeedbackType.TextHandleMove)
        vm.timelineUser = next
    }
    Row(
        Modifier
            // dragged up or down, the bar gives the timeline more room or less
            .draggable(
                pull,
                androidx.compose.foundation.gestures.Orientation.Vertical,
                onDragStarted = {
                    pulled[0] = if (vm.timelineUser > 0f) vm.timelineUser else usual
                    vm.resizing = true
                },
                onDragStopped = {
                    vm.resizing = false
                    vm.keepTimelineHeight()
                },
            )
            .drawBehind {
                val w = 30.dp.toPx()
                drawRoundRect(
                    Palette.Disabled,
                    Offset((size.width - w) / 2, 1.dp.toPx()),
                    androidx.compose.ui.geometry.Size(w, 3.dp.toPx()),
                    androidx.compose.ui.geometry.CornerRadius(1.5f.dp.toPx()),
                )
            }
            .fillMaxWidth().height(EditorMetrics.PlayBarHeight).padding(horizontal = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Row(Modifier.weight(1f), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(40.dp).clickable { vm.fullscreen = true }, contentAlignment = Alignment.Center) {
                Glyph(LucideIcons.Expand, Palette.DockText, size = 24.dp, description = "Full screen")
            }
            // para proyectos pesados: qué tan nítido se ve aquí mientras se edita
            Text(
                if (vm.lightPreview) "Rápida" else "Nítida",
                style = Type.Small.copy(color = if (vm.lightPreview) Palette.Accent else Palette.TextSecondary, fontSize = 12.sp),
                modifier = Modifier.clip(RoundedCornerShape(6.dp)).background(Palette.Chip).clickable { vm.toggleLightPreview() }.padding(horizontal = 9.dp, vertical = 5.dp),
            )
        }
        Box(Modifier.size(44.dp).clickable { vm.togglePlay() }, contentAlignment = Alignment.Center) {
            if (vm.playing) PauseBars() else Glyph(LucideIcons.Play, Palette.DockText, size = 25.dp, description = "Play")
        }
        Row(Modifier.weight(1f), horizontalArrangement = androidx.compose.foundation.layout.Arrangement.End, verticalAlignment = Alignment.CenterVertically) {
            val canUndo = t?.canUndo == true
            val canRedo = t?.canRedo == true
            val sel = vm.selectedClip
            if (sel == null) {
                // the linkage switch: what sits over a main clip follows it, or stays put
                Box(Modifier.size(36.dp).clickable { vm.toggleLinkage() }, contentAlignment = Alignment.Center) {
                    LinkageGlyph(vm.linkageOn)
                }
            }
            if (sel != null && sel.kind != "layer") {
                // only their changes redraw the bar, not every step of the playhead
                val onKey by remember(sel) { androidx.compose.runtime.derivedStateOf { sel.keysUs.any { kotlin.math.abs(sel.startUs + it - vm.playhead) <= 34_000 } } }
                val inside by remember(sel) { androidx.compose.runtime.derivedStateOf { vm.playhead >= sel.startUs && vm.playhead <= sel.startUs + sel.durationUs } }
                Box(
                    Modifier.size(36.dp).clickable(enabled = inside) { vm.stop(); vm.edit { toggleKeyframe(sel.id, vm.playhead) } },
                    contentAlignment = Alignment.Center,
                ) {
                    Glyph(
                        if (onKey) LucideIcons.DiamondMinus else LucideIcons.DiamondPlus,
                        if (!inside) Palette.Disabled else if (onKey) Palette.Accent else Palette.DockText,
                        size = 24.dp,
                        description = if (onKey) "Remove keyframe" else "Add keyframe",
                    )
                }
            }
            Box(Modifier.size(36.dp).clickable(enabled = canUndo) { vm.stop(); vm.step(back = true) }, contentAlignment = Alignment.Center) {
                Glyph(LucideIcons.Undo2, if (canUndo) Palette.DockText else Palette.Disabled, size = 23.dp, description = "Undo")
            }
            Box(Modifier.size(36.dp).clickable(enabled = canRedo) { vm.stop(); vm.step(back = false) }, contentAlignment = Alignment.Center) {
                Glyph(LucideIcons.Redo2, if (canRedo) Palette.DockText else Palette.Disabled, size = 23.dp, description = "Redo")
            }
        }
    }
}

/** Pause as two slim bars: the outlined icon read as a pair of boxes. */
@Composable
private fun PauseBars() {
    androidx.compose.foundation.Canvas(
        Modifier.size(25.dp).semantics { contentDescription = "Pause" },
    ) {
        val w = 2.2f.dp.toPx()
        val half = 4.6f.dp.toPx()
        val tall = 7.5f.dp.toPx()
        for (x in listOf(center.x - half, center.x + half)) {
            drawLine(Palette.DockText, Offset(x, center.y - tall), Offset(x, center.y + tall), w, androidx.compose.ui.graphics.StrokeCap.Round)
        }
    }
}

/**
 * The linkage switch's mark: a frame with a second, open one over its corner - what sits over a
 * clip, held to it - and ON or OFF in that corner.
 */
@Composable
private fun LinkageGlyph(on: Boolean) {
    val measurer = androidx.compose.ui.text.rememberTextMeasurer()
    val label = if (on) "ON" else "OFF"
    androidx.compose.foundation.Canvas(Modifier.size(26.dp)) {
        val stroke = androidx.compose.ui.graphics.drawscope.Stroke(1.6.dp.toPx())
        val tint = Palette.DockText
        val r = androidx.compose.ui.geometry.CornerRadius(2.5.dp.toPx())
        drawRoundRect(tint, Offset(1.dp.toPx(), 1.dp.toPx()), androidx.compose.ui.geometry.Size(12.dp.toPx(), 13.dp.toPx()), r, style = stroke)
        // the second frame: its left edge a bracket, open where the first one shows through
        val x0 = 9.dp.toPx()
        val y0 = 7.dp.toPx()
        val x1 = 23.dp.toPx()
        val y1 = 22.dp.toPx()
        val w = 1.6.dp.toPx()
        // the front frame hides the back one where they overlap
        drawRect(Palette.EditorTop, Offset(x0 - w / 2, y0 - w / 2), androidx.compose.ui.geometry.Size(x1 - x0 + w, y1 - y0 + w))
        drawLine(tint, Offset(x0 + 3.dp.toPx(), y0), Offset(x1, y0), w)
        drawLine(tint, Offset(x1, y0), Offset(x1, y1 - 7.dp.toPx()), w)
        drawLine(tint, Offset(x0, y0 + 3.dp.toPx()), Offset(x0, y1), w)
        drawLine(tint, Offset(x0, y1), Offset(x0 + 3.dp.toPx(), y1), w)
        val text = measurer.measure(
            label,
            androidx.compose.ui.text.TextStyle(color = tint, fontSize = 7.5.sp, fontWeight = androidx.compose.ui.text.font.FontWeight.Bold),
        )
        drawText(text, topLeft = Offset(x1 - text.size.width + 1.dp.toPx(), y1 - text.size.height + 2.dp.toPx()))
    }
}

@Composable
private fun FullscreenPreview(vm: EditorViewModel) {
    Column(Modifier.fillMaxSize().background(Palette.Black).statusBarsPadding().navigationBarsPadding()) {
        Box(Modifier.weight(1f).fillMaxWidth()) { Preview(vm, Modifier.fillMaxSize()) }
        Row(Modifier.fillMaxWidth().height(56.dp).padding(horizontal = 12.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(40.dp).clickable { vm.togglePlay() }, contentAlignment = Alignment.Center) {
                Glyph(if (vm.playing) LucideIcons.Pause else LucideIcons.Play, Palette.Text, size = 26.dp)
            }
            Text(clock(vm.playhead), style = Type.Small.copy(color = Palette.Text))
            Box(Modifier.weight(1f).padding(horizontal = 12.dp)) { Scrubber(vm) }
            Text(clock(vm.timeline?.durationUs ?: 0), style = Type.Small)
            Box(Modifier.size(40.dp).clickable { vm.fullscreen = false }, contentAlignment = Alignment.Center) {
                Glyph(LucideIcons.Minimize, Palette.Text, size = 20.dp, description = "Exit full screen")
            }
        }
    }
}

/** The full-screen player's scrubber: a thin line, white as far as the playhead, and a ring there. */
@Composable
private fun Scrubber(vm: EditorViewModel) {
    val end = (vm.timeline?.durationUs ?: 0L).coerceAtLeast(1L)
    val fraction = (vm.playhead.toFloat() / end).coerceIn(0f, 1f)
    androidx.compose.foundation.Canvas(
        Modifier.fillMaxWidth().height(32.dp).pointerInput(end) {
            val r = 8.dp.toPx()
            fun at(x: Float) = ((x - r) / (size.width - 2 * r)).coerceIn(0f, 1f)
            awaitEachGesture {
                val down = awaitFirstDown()
                vm.scrub((at(down.position.x) * end).toLong())
                while (true) {
                    val e = awaitPointerEvent()
                    val c = e.changes.firstOrNull { it.id == down.id } ?: break
                    if (!c.pressed) break
                    vm.scrub((at(c.position.x) * end).toLong())
                    c.consume()
                }
            }
        },
    ) {
        val r = 8.dp.toPx()
        val cy = size.height / 2
        val x = r + (size.width - 2 * r) * fraction
        drawLine(Color(0xFF5A5A5A), Offset(r, cy), Offset(size.width - r, cy), 1.5.dp.toPx())
        drawLine(Color.White, Offset(r, cy), Offset(x, cy), 1.5.dp.toPx())
        drawCircle(Palette.Black, r - 1.dp.toPx(), Offset(x, cy))
        drawCircle(Color.White, r - 1.dp.toPx(), Offset(x, cy), style = androidx.compose.ui.graphics.drawscope.Stroke(2.dp.toPx()))
    }
}

@Composable
private fun Busy(label: String) {
    Box(
        Modifier.fillMaxSize().background(Color(0x88000000)).clickable(enabled = true, onClick = {}),
        contentAlignment = Alignment.Center,
    ) {
        Column(
            Modifier.clip(RoundedCornerShape(12.dp)).background(Palette.Panel).padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            CircularProgressIndicator(color = Palette.Accent, modifier = Modifier.size(32.dp), strokeWidth = 2.5.dp)
            Spacer(Modifier.height(12.dp))
            Text(label, style = Type.Body)
        }
    }
}

/** The project's cover: its first frame, small, saved beside the document for the home screen. */
private suspend fun saveCover(vm: EditorViewModel) {
    // a picture from the album, chosen in the cover editor, is kept as it is
    if (vm.coverAt < 0) return
    val s = vm.session ?: return
    val t = vm.timeline ?: return
    if (t.durationUs <= 0) return
    withContext(Threads.preview) {
        runCatching {
            val w = 480
            val h = (w * t.height.toFloat() / t.width.toFloat()).roundToInt() / 2 * 2
            val last = (t.durationUs - 1).coerceAtLeast(0)
            fun at(us: Long) = s.frame(us.coerceIn(0, last), w.toUInt(), h.coerceAtLeast(2).toUInt(), Motion.STILL).intoBitmap(null)
            val chosen = java.io.File(vm.path, "cover-time.txt").isFile
            val first = at(vm.coverAt)
            // a video that opens in black would be a black square in the list: a later frame says more
            val pic = if (chosen || first == null || !Media.nearlyBlack(first)) first
            else listOf(t.durationUs / 10, t.durationUs / 4, t.durationUs / 2).mapNotNull(::at).plus(first).maxBy(Media::lit)
            pic?.let { Media.saveCover(vm.path, it) }
        }
    }
}

@Suppress("unused")
private fun Modifier.fullHeight() = this.fillMaxHeight()

/** The teleprompter: the script in a dark band over the top of the picture, rolling up slowly. */
@Composable
private fun Teleprompter(script: String) {
    val scroll = androidx.compose.foundation.rememberScrollState()
    LaunchedEffect(script) {
        // about four words a second, as people read aloud
        val words = script.split(Regex("\\s+")).size
        kotlinx.coroutines.delay(800)
        scroll.animateScrollTo(scroll.maxValue, androidx.compose.animation.core.tween(durationMillis = words * 250, easing = androidx.compose.animation.core.LinearEasing))
    }
    Box(Modifier.fillMaxSize().statusBarsPadding().padding(top = EditorMetrics.TopBarHeight + 8.dp, start = 16.dp, end = 16.dp)) {
        Box(
            Modifier.fillMaxWidth().height(180.dp).clip(RoundedCornerShape(10.dp)).background(Color(0xCC000000))
                .verticalScroll(scroll, enabled = false).padding(horizontal = 16.dp, vertical = 12.dp),
        ) {
            Text(script, style = Type.Title.copy(fontSize = 22.sp, lineHeight = 30.sp, color = Color.White))
        }
    }
}

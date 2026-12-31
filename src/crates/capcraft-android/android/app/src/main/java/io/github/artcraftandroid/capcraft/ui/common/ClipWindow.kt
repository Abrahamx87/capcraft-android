package io.github.artcraftandroid.capcraft.ui.common

import android.content.Context
import android.graphics.SurfaceTexture
import android.media.MediaMetadataRetriever
import android.media.MediaPlayer
import android.net.Uri
import android.view.Surface
import android.view.TextureView
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.rememberScrollableState
import androidx.compose.foundation.gestures.scrollable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.viewinterop.AndroidView
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import java.util.Locale
import kotlin.math.abs
import kotlin.math.floor
import kotlin.math.roundToInt
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.withContext

/** El video de un tramo, que se repite, y salta a donde se le pida sin amontonar saltos. */
private class LoopPlayer(private val muted: Boolean) {
    private val player = MediaPlayer()
    private var ready = false
    private var seeking = false
    private var next: Int? = null
    private var playing = true
    private var released = false
    var aspect by mutableFloatStateOf(0f)
    var failed by mutableStateOf(false)

    fun open(context: Context, uri: Uri, startMs: () -> Int) {
        player.setOnVideoSizeChangedListener { _, w, h -> if (w > 0 && h > 0) aspect = w.toFloat() / h }
        player.setOnPreparedListener {
            ready = true
            if (muted) it.setVolume(0f, 0f)
            seek(startMs())
        }
        player.setOnSeekCompleteListener {
            seeking = false
            val to = next
            next = null
            if (to != null) seek(to) else if (playing) runCatching { it.start() }
        }
        player.setOnCompletionListener { if (playing) seek(startMs()) }
        player.setOnErrorListener { _, _, _ -> ready = false; failed = true; true }
        runCatching { player.setDataSource(context, uri); player.prepareAsync() }.onFailure { failed = true }
    }

    fun surface(surface: Surface?) { if (!released) runCatching { player.setSurface(surface) } }

    /** Donde va, en milésimas; null mientras salta. */
    val position: Int? get() = if (ready && !seeking && playing) runCatching { player.currentPosition }.getOrNull() else null

    fun seek(ms: Int) {
        if (!ready) return
        if (seeking) { next = ms; return }
        seeking = true
        runCatching { player.seekTo(ms.toLong(), MediaPlayer.SEEK_CLOSEST) }.onFailure { seeking = false }
    }

    fun pause() {
        playing = false
        if (ready) runCatching { player.pause() }
    }

    fun play(fromMs: Int) {
        playing = true
        seek(fromMs)
    }

    fun release() {
        released = true
        ready = false
        runCatching { player.release() }
    }
}

/** Cuántos cuadros caben en el marco. */
private const val TILES = 5

/**
 * Al sustituir un clip, qué pedazo del video nuevo entra en su lugar, como en CapCut: el video en grande repitiendo
 * el pedazo, y debajo su tira, que se desliza bajo un marco del largo del clip. [clipUs] es lo que dura el clip y
 * [spanUs] lo que toma del video, que no es lo mismo si el clip va acelerado o lento.
 */
@Composable
fun ClipWindow(uri: Uri, clipUs: Long, spanUs: Long, muted: Boolean, onBack: () -> Unit, onConfirm: (startUs: Long) -> Unit) {
    val context = LocalContext.current
    val density = LocalDensity.current
    BackHandler(onBack = onBack)
    val span = spanUs.coerceAtLeast(1L)
    var startUs by remember(uri) { mutableDoubleStateOf(0.0) }
    var headUs by remember(uri) { mutableDoubleStateOf(0.0) }
    var totalUs by remember(uri) { mutableLongStateOf(0L) }
    val frames = remember(uri) { mutableStateMapOf<Int, ImageBitmap>() }
    // de qué cuadros ya se tiene el exacto
    val sharp = remember(uri) { mutableSetOf<Int>() }
    val player = remember(uri) { LoopPlayer(muted) }
    val lastStart = (totalUs - span).coerceAtLeast(0L).toDouble()

    DisposableEffect(uri) {
        player.open(context, uri) { (startUs / 1000).toInt() }
        onDispose { player.release() }
    }

    Column(
        Modifier.fillMaxSize().background(Color.Black)
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {}
            .statusBarsPadding().navigationBarsPadding(),
    ) {
        Box(Modifier.fillMaxWidth().weight(1f).padding(top = 8.dp), contentAlignment = Alignment.Center) {
            if (player.failed) Text("Este video no se puede ver aquí, pero sí se puede usar", style = Type.Small.copy(color = Palette.TextSecondary), modifier = Modifier.padding(24.dp))
            else AndroidView(
                factory = { ctx ->
                    TextureView(ctx).apply {
                        surfaceTextureListener = object : TextureView.SurfaceTextureListener {
                            var held: Surface? = null
                            override fun onSurfaceTextureAvailable(texture: SurfaceTexture, w: Int, h: Int) {
                                held = Surface(texture).also(player::surface)
                            }
                            override fun onSurfaceTextureSizeChanged(texture: SurfaceTexture, w: Int, h: Int) {}
                            override fun onSurfaceTextureUpdated(texture: SurfaceTexture) {}
                            override fun onSurfaceTextureDestroyed(texture: SurfaceTexture): Boolean {
                                player.surface(null)
                                held?.release()
                                return true
                            }
                        }
                    }
                },
                modifier = if (player.aspect > 0f) Modifier.aspectRatio(player.aspect) else Modifier.size(1.dp),
            )
        }
        Spacer(Modifier.height(20.dp))
        BoxWithConstraints(Modifier.fillMaxWidth().height(70.dp)) {
            val wide = constraints.maxWidth.toFloat()
            // el marco, al centro, con un poco de tira a cada lado
            val frame = wide * 0.69f
            val left = (wide - frame) / 2f
            val perUs = frame / span.toDouble()
            val tileUs = span.toDouble() / TILES
            fun visible(): IntRange {
                if (totalUs <= 0L) return IntRange.EMPTY
                val first = floor((startUs - left / perUs) / tileUs).toInt().coerceAtLeast(0)
                val last = floor((startUs + (wide - left) / perUs) / tileUs).toInt()
                return first..minOf(last, ((totalUs - 1) / tileUs).toInt())
            }

            // los cuadros de la tira, solo los que se ven, uno tras otro
            LaunchedEffect(uri, wide) {
                val reader = MediaMetadataRetriever()
                try {
                    withContext(Dispatchers.IO) {
                        runCatching {
                            reader.setDataSource(context, uri)
                            totalUs = (reader.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L) * 1000
                        }
                    }
                    val side = with(density) { 90.dp.roundToPx() }
                    snapshotFlow { visible() }.collectLatest { range ->
                        // los de dentro del marco primero; de cada uno, el cuadro clave (sale enseguida) y luego el exacto
                        val middle = (startUs / tileUs).toInt() + TILES / 2
                        val order = range.sortedBy { abs(it - middle) }
                        for (exact in listOf(false, true)) for (i in order) {
                            if (i in sharp || (!exact && i in frames)) continue
                            currentCoroutineContext().ensureActive()
                            val at = (i * tileUs + tileUs / 2).toLong().coerceIn(0L, (totalUs - 1).coerceAtLeast(0L))
                            val how = if (exact) MediaMetadataRetriever.OPTION_CLOSEST else MediaMetadataRetriever.OPTION_CLOSEST_SYNC
                            // el que ya se empezó se termina y se guarda, aunque la tira se siga moviendo
                            withContext(Dispatchers.IO + NonCancellable) {
                                runCatching { reader.getScaledFrameAtTime(at, how, side, side) }.getOrNull()
                            }?.let { frames[i] = it.asImageBitmap() }
                            if (exact) sharp += i
                            // de un video largo se quedan los cuadros cercanos nada más
                            if (frames.size > 160) frames.keys.sortedByDescending { abs(it - i) }.take(60).forEach { far -> frames.remove(far); sharp -= far }
                        }
                    }
                } finally {
                    runCatching { reader.release() }
                }
            }

            val strip = rememberScrollableState { delta ->
                val before = startUs
                startUs = (before - delta / perUs).coerceIn(0.0, lastStart)
                ((before - startUs) * perUs).toFloat()
            }
            // al deslizar se ve el cuadro donde empieza; al soltar, el pedazo se repite desde ahí
            LaunchedEffect(player) {
                snapshotFlow { strip.isScrollInProgress }.collectLatest { moving ->
                    if (moving) {
                        player.pause()
                        snapshotFlow { startUs }.collect { headUs = it; player.seek((it / 1000).toInt()) }
                    } else {
                        player.play((startUs / 1000).toInt())
                        while (true) {
                            withFrameNanos { }
                            val at = (player.position ?: continue) * 1000.0
                            headUs = at.coerceIn(startUs, startUs + span)
                            if (at >= startUs + span) player.seek((startUs / 1000).toInt())
                        }
                    }
                }
            }

            Canvas(
                Modifier.fillMaxSize().clipToBounds()
                    .scrollable(strip, Orientation.Horizontal)
                    .semantics { contentDescription = "Desliza para elegir qué parte usar" },
            ) {
                val over = 4.dp.toPx()
                val high = size.height - over * 2
                val tile = frame / TILES
                fun x(us: Double) = left + ((us - startUs) * perUs).toFloat()
                val end = x(totalUs.toDouble())
                for (i in visible()) {
                    val image = frames[i] ?: frames.keys.minByOrNull { abs(it - i) }?.let { frames[it] }
                    val at = x(i * tileUs)
                    val long = minOf(tile, end - at)
                    if (long <= 0f) continue
                    if (image == null) {
                        drawRect(Color(0xFF1F1F1F), Offset(at, over), Size(long, high))
                        continue
                    }
                    // el centro del cuadro, del tamaño del hueco
                    val scale = maxOf(tile / image.width, high / image.height)
                    val w = (long / scale).roundToInt().coerceIn(1, image.width)
                    val h = (high / scale).roundToInt().coerceIn(1, image.height)
                    drawImage(
                        image,
                        srcOffset = IntOffset(((image.width - tile / scale) / 2).roundToInt().coerceIn(0, image.width - w), (image.height - h) / 2),
                        srcSize = IntSize(w, h),
                        dstOffset = IntOffset(floor(at).toInt(), over.roundToInt()),
                        dstSize = IntSize(long.roundToInt() + 1, high.roundToInt()),
                    )
                }
                val dim = Color(0x99000000)
                drawRect(dim, Offset(0f, over), Size(left, high))
                drawRect(dim, Offset(left + frame, over), Size(wide - left - frame, high))
                val line = 2.dp.toPx()
                drawRoundRect(Color.White, Offset(left, over), Size(frame, high), CornerRadius(4.dp.toPx()), style = Stroke(line))
                val head = x(headUs).coerceIn(left, left + frame)
                drawRect(Color.White, Offset(head - line / 2, 0f), Size(line, size.height))
            }
        }
        Text(
            "%.1fs".format(Locale.US, clipUs / 1e6),
            style = Type.Small.copy(color = Palette.TextSecondary, fontSize = 13.sp, textAlign = TextAlign.Center),
            modifier = Modifier.fillMaxWidth().padding(top = 12.dp),
        )
        if (totalUs in 1 until span) {
            Text(
                "Este video es más corto que el clip: al final se queda quieto en su último cuadro",
                style = Type.Small.copy(color = Palette.TextSecondary, fontSize = 12.sp, textAlign = TextAlign.Center),
                modifier = Modifier.fillMaxWidth().padding(horizontal = 24.dp, vertical = 4.dp),
            )
        }
        Row(Modifier.fillMaxWidth().height(72.dp).padding(start = 4.dp, end = 16.dp), verticalAlignment = Alignment.CenterVertically) {
            Box(Modifier.size(48.dp).clickable(onClick = onBack), contentAlignment = Alignment.Center) {
                Glyph(LucideIcons.ChevronLeft, Color.White, size = 26.dp, description = "Back")
            }
            Spacer(Modifier.weight(1f))
            Box(
                Modifier.clip(RoundedCornerShape(8.dp)).background(Palette.Accent).clickable { onConfirm(startUs.toLong()) }
                    .padding(horizontal = 20.dp, vertical = 11.dp),
            ) { Text("CONFIRMAR", style = Type.BodyStrong.copy(color = Color.White, fontSize = 14.sp)) }
        }
    }
}

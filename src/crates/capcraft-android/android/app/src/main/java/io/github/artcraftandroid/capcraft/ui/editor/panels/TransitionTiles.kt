package io.github.artcraftandroid.capcraft.ui.editor.panels

import android.graphics.Bitmap
import android.util.LruCache
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import io.github.artcraftandroid.capcraft.core.Picture
import io.github.artcraftandroid.capcraft.core.effectPreview
import io.github.artcraftandroid.capcraft.core.transitionPreview
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.toBitmap
import java.nio.ByteBuffer
import java.util.concurrent.ConcurrentHashMap
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * The transition picker's tiles, drawn by the transitions themselves: the engine runs each
 * package's own shader over two sample pictures and hands back the pictures
 * from one side to the other, which a tile plays in a loop. One at a time, the top of the grid
 * first; [version] changes as each arrives, so the grid redraws.
 */
object TransitionTiles {
    val version = mutableIntStateOf(0)

    /** The side of the square pictures the shaders draw, and how many pictures a tile plays. */
    private const val SIDE = 128
    private const val STEPS = 18

    /**
     * The two pictures every tile goes between: a bright day and a city at night. The project's own frames
     * hid what each one does - from one dark shot to another, seventy tiles looked the same - and had to be
     * drawn again for every cut; these are drawn once.
     */
    val day: Bitmap by lazy {
        paint { c, p ->
            val s = SIDE.toFloat()
            p.shader = android.graphics.LinearGradient(0f, 0f, 0f, s * 0.75f, 0xFF3FA9F5.toInt(), 0xFFFFE3B0.toInt(), android.graphics.Shader.TileMode.CLAMP)
            c.drawRect(0f, 0f, s, s, p)
            p.shader = null
            p.color = 0xFFFFF6D8.toInt(); c.drawCircle(s * 0.70f, s * 0.30f, s * 0.11f, p)
            fun hill(colour: Int, vararg at: Float) {
                p.color = colour
                val path = android.graphics.Path().apply {
                    moveTo(0f, s)
                    for (i in at.indices step 2) lineTo(at[i] * s, at[i + 1] * s)
                    lineTo(s, s); close()
                }
                c.drawPath(path, p)
            }
            hill(0xFF6C8FB8.toInt(), 0f, 0.62f, 0.22f, 0.40f, 0.42f, 0.60f, 0.62f, 0.46f, 1f, 0.70f)
            hill(0xFF3E7F62.toInt(), 0f, 0.78f, 0.30f, 0.62f, 0.60f, 0.76f, 1f, 0.60f)
            hill(0xFF25563F.toInt(), 0f, 0.86f, 0.45f, 0.82f, 1f, 0.90f)
        }
    }
    val night: Bitmap by lazy {
        paint { c, p ->
            val s = SIDE.toFloat()
            p.shader = android.graphics.LinearGradient(0f, 0f, 0f, s, 0xFF2B1055.toInt(), 0xFFE0447C.toInt(), android.graphics.Shader.TileMode.CLAMP)
            c.drawRect(0f, 0f, s, s, p)
            p.shader = null
            p.color = 0xFFFFD9A0.toInt(); c.drawCircle(s * 0.28f, s * 0.26f, s * 0.08f, p)
            val heights = floatArrayOf(0.42f, 0.60f, 0.34f, 0.70f, 0.50f, 0.38f, 0.58f)
            val w = s / heights.size
            heights.forEachIndexed { i, h ->
                p.color = if (i % 2 == 0) 0xFF1B1238.toInt() else 0xFF251A4A.toInt()
                c.drawRect(i * w, s * (1 - h), (i + 1) * w, s, p)
                p.color = 0xFFFFC857.toInt()
                var y = s * (1 - h) + s * 0.05f
                var n = i
                while (y < s * 0.96f) {
                    if (n % 3 != 0) c.drawRect(i * w + w * 0.2f, y, i * w + w * 0.4f, y + s * 0.03f, p)
                    if (n % 2 == 0) c.drawRect(i * w + w * 0.6f, y, i * w + w * 0.8f, y + s * 0.03f, p)
                    y += s * 0.08f; n++
                }
            }
        }
    }

    private fun paint(draw: (android.graphics.Canvas, android.graphics.Paint) -> Unit): Bitmap =
        Bitmap.createBitmap(SIDE, SIDE, Bitmap.Config.ARGB_8888).also {
            draw(android.graphics.Canvas(it), android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG))
        }

    private val scope = CoroutineScope(SupervisorJob() + Threads.thumbnails)
    private val cache = object : LruCache<String, List<ImageBitmap>>(96 * 1024 * 1024) {
        override fun sizeOf(key: String, value: List<ImageBitmap>) = value.size * SIDE * SIDE * 4
    }
    private val pending = ConcurrentHashMap.newKeySet<String>()
    private val broken = ConcurrentHashMap.newKeySet<String>()

    private fun key(id: String, from: Bitmap, to: Bitmap) = "$id|${System.identityHashCode(from)}|${System.identityHashCode(to)}"

    /** The tile's pictures once drawn; null while they are being made (or if they cannot be). */
    fun frames(id: String, from: Bitmap, to: Bitmap): List<ImageBitmap>? {
        val k = key(id, from, to)
        cache.get(k)?.let { return it }
        if (k !in broken && pending.add(k)) {
            scope.launch {
                runCatching {
                    val pictures = transitionPreview(id, square(from).toPicture(), square(to).toPicture(), STEPS.toUInt())
                    val drawn = pictures.mapNotNull { it.toBitmap()?.asImageBitmap() }
                    if (drawn.size == STEPS) cache.put(k, drawn) else broken.add(k)
                }.onFailure { broken.add(k) }
                pending.remove(k)
                version.intValue++
            }
        }
        return null
    }

    /** An effect's tile: its first moments over the sample day, looped. Null while made, or if it cannot be. */
    fun effect(id: String): List<ImageBitmap>? {
        val k = "fx|$id"
        cache.get(k)?.let { return it }
        if (k !in broken && pending.add(k)) {
            scope.launch {
                runCatching {
                    val drawn = effectPreview(id, day.toPicture(), EFFECT_STEPS.toUInt(), EFFECT_SECONDS).mapNotNull { it.toBitmap()?.asImageBitmap() }
                    if (drawn.size == EFFECT_STEPS) cache.put(k, drawn) else broken.add(k)
                }.onFailure { broken.add(k) }
                pending.remove(k)
                version.intValue++
            }
        }
        return null
    }

    fun effectFailed(id: String) = "fx|$id" in broken

    private const val EFFECT_STEPS = 16
    const val EFFECT_SECONDS = 1.6

    /** Whether the engine could not draw this tile, so it should fall back to the sketch. */
    fun failed(id: String, from: Bitmap, to: Bitmap) = key(id, from, to) in broken

    /** The middle of a frame as a square of the size the shaders draw. */
    private fun square(b: Bitmap): Bitmap {
        val s = minOf(b.width, b.height)
        val cut = Bitmap.createBitmap(b, (b.width - s) / 2, (b.height - s) / 2, s, s)
        return Bitmap.createScaledBitmap(cut, SIDE, SIDE, true)
    }

    private fun Bitmap.toPicture(): Picture {
        val bytes = ByteBuffer.allocate(width * height * 4)
        copyPixelsToBuffer(bytes)
        return Picture(width.toUInt(), height.toUInt(), bytes.array())
    }
}

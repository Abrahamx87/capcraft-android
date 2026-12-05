package io.github.artcraftandroid.capcraft.ui.editor.panels

import android.graphics.Bitmap
import android.util.LruCache
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import io.github.artcraftandroid.capcraft.core.Picture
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
 * package's own shader over the two frames either side of the cut and hands back the pictures
 * from one side to the other, which a tile plays in a loop. One at a time, the top of the grid
 * first; [version] changes as each arrives, so the grid redraws.
 */
object TransitionTiles {
    val version = mutableIntStateOf(0)

    /** The side of the square pictures the shaders draw, and how many pictures a tile plays. */
    private const val SIDE = 144
    private const val STEPS = 16

    private val scope = CoroutineScope(SupervisorJob() + Threads.thumbnails)
    private val cache = object : LruCache<String, List<ImageBitmap>>(40 * 1024 * 1024) {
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

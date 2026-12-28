package io.github.artcraftandroid.capcraft.engine

import android.content.ContentResolver
import android.content.Context
import android.graphics.Bitmap
import android.net.Uri
import android.provider.OpenableColumns
import io.github.artcraftandroid.capcraft.core.mediaFolder
import java.io.File
import java.io.FileOutputStream

/** Picked files copied into a project, so the project keeps working whatever happens to the originals. */
object Media {
    /** Copies [uri] into the project's media folder and returns the copy. */
    fun importUri(context: Context, projectPath: String, uri: Uri): File {
        val resolver = context.contentResolver
        val dir = File(mediaFolder(projectPath))
        val name = safeName(displayName(resolver, uri))
        val out = uniqueFile(dir, name)
        resolver.openInputStream(uri)?.use { input -> FileOutputStream(out).use { input.copyTo(it, 1 shl 16) } }
            ?: throw IllegalStateException("Could not read the file.")
        // kept so the picker can mark what is in this project already
        runCatching { File(projectPath, IMPORTED).appendText(uri.toString() + "\n") }
        return out
    }

    /** The file in a project's folder listing the phone's media brought into it, a URI a line. */
    const val IMPORTED = "imported.txt"

    /** The media brought into the project at [projectPath], by URI. */
    fun imported(projectPath: String): Set<String> =
        runCatching { File(projectPath, IMPORTED).readLines().filter { it.isNotBlank() }.toSet() }.getOrDefault(emptySet())

    /** Saves a project's cover picture (a JPEG beside its document). */
    fun saveCover(projectPath: String, bitmap: Bitmap) {
        runCatching {
            val file = File(projectPath, "cover.jpg")
            val tmp = File(projectPath, "cover.jpg.tmp")
            FileOutputStream(tmp).use { bitmap.compress(Bitmap.CompressFormat.JPEG, 85, it) }
            tmp.renameTo(file)
        }
    }

    /**
     * A cover for a project that was never opened here: a frame a third into its longest video, or its
     * first picture. The editor's own cover takes its place the first time the project is left.
     */
    fun coverFromMedia(projectPath: String): Boolean {
        if (File(projectPath, "cover.jpg").isFile) return false
        val files = File(projectPath, "media").listFiles { f -> f.isFile }.orEmpty().sortedByDescending { it.length() }
        fun type(f: File) = f.extension.lowercase()
        for (f in files.filter { type(it) in setOf("mp4", "mov", "mkv", "webm", "m4v", "3gp") }.take(3)) {
            val reader = android.media.MediaMetadataRetriever()
            val frame = runCatching {
                reader.setDataSource(f.path)
                val ms = reader.extractMetadata(android.media.MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: 0L
                reader.getScaledFrameAtTime(ms * 1000 / 3, android.media.MediaMetadataRetriever.OPTION_CLOSEST_SYNC, 480, 480)
            }.getOrNull()
            runCatching { reader.release() }
            if (frame != null) {
                saveCover(projectPath, frame)
                return true
            }
        }
        for (f in files.filter { type(it) in setOf("jpg", "jpeg", "png", "webp", "heic") }.take(3)) {
            val picture = runCatching {
                val size = android.graphics.BitmapFactory.Options().apply { inJustDecodeBounds = true }
                android.graphics.BitmapFactory.decodeFile(f.path, size)
                android.graphics.BitmapFactory.decodeFile(f.path, android.graphics.BitmapFactory.Options().apply { inSampleSize = (minOf(size.outWidth, size.outHeight) / 480).coerceAtLeast(1) })
            }.getOrNull() ?: continue
            saveCover(projectPath, picture)
            return true
        }
        return false
    }

    /** Whether a picture is so dark that it says nothing of the video it stands for. */
    fun nearlyBlack(bitmap: Bitmap): Boolean {
        return lit(bitmap) < 90
    }

    /** How much there is to see in a picture: its lit points, of the 9216 it is looked at with. */
    fun lit(bitmap: Bitmap): Int {
        val small = Bitmap.createScaledBitmap(bitmap, 96, 96, true)
        val all = IntArray(96 * 96)
        small.getPixels(all, 0, 96, 0, 0, 96, 96)
        return all.count { c -> maxOf(android.graphics.Color.red(c), android.graphics.Color.green(c), android.graphics.Color.blue(c)) > 60 }
    }

    /**
     * Gives a project a cover that can be told from the others when it has none or a black one: the
     * moment of it with the most to see. A cover the person chose is theirs. Tried once for each state
     * of the project, as one that is all black stays so. Whether the cover changed.
     */
    fun mendCover(projectPath: String): Boolean {
        val folder = File(projectPath)
        if (File(folder, "cover-time.txt").isFile) return false
        val document = File(folder, "concat.json").lastModified().toString()
        val tried = File(folder, "cover-tried.txt")
        if (runCatching { tried.readText() }.getOrNull() == document) return false
        val file = File(folder, "cover.jpg")
        val now = if (file.isFile) runCatching { android.graphics.BitmapFactory.decodeFile(file.path) }.getOrNull() else null
        if (now != null && !nearlyBlack(now)) return false
        val picture = runCatching { io.github.artcraftandroid.capcraft.core.projectPicture(projectPath, 480u)?.toBitmap() }.getOrNull()
        runCatching { tried.writeText(document) }
        if (picture != null && lit(picture) > (now?.let(::lit) ?: 0)) {
            saveCover(projectPath, picture)
            return true
        }
        return now == null && coverFromMedia(projectPath)
    }

    fun displayName(resolver: ContentResolver, uri: Uri): String {
        runCatching {
            resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) return c.getString(0) ?: "media"
            }
        }
        return uri.lastPathSegment?.substringAfterLast('/') ?: "media"
    }

    fun safeName(name: String): String =
        name.replace(Regex("[^A-Za-z0-9._ -]"), "_").trim().ifBlank { "media" }.take(80)

    fun uniqueFile(dir: File, name: String): File {
        dir.mkdirs()
        var f = File(dir, name)
        var i = 1
        val stem = name.substringBeforeLast('.')
        val ext = name.substringAfterLast('.', "")
        while (f.exists()) {
            f = File(dir, if (ext.isEmpty()) "$stem ($i)" else "$stem ($i).$ext")
            i++
        }
        return f
    }
}

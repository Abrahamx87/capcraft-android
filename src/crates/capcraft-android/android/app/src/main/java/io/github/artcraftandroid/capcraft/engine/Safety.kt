package io.github.artcraftandroid.capcraft.engine

import android.content.Context
import android.os.StatFs
import java.io.File
import java.util.Locale
import org.json.JSONObject

/**
 * Protections against what makes video editors stall, fail or lose work: an export started without
 * the room to finish, a project document left broken, and files piling up in the cache.
 */
object Safety {
    /** How many copies of a project's document are kept aside. */
    private const val KEEP_BACKUPS = 8

    /** Copies are made at most this often, unless forced. */
    private const val BACKUP_EVERY_MS = 3 * 60 * 1000L

    private const val MANIFEST = "concat.json"

    /** Free bytes on the phone's own storage, where exports are written before they reach the gallery. */
    fun freeBytes(context: Context): Long =
        runCatching { StatFs(context.cacheDir.absolutePath).availableBytes }.getOrDefault(Long.MAX_VALUE)

    /**
     * Null when there is room to export a video of [durationUs] at [kbps]; otherwise what to tell the
     * user. The file exists twice for a moment (in the cache and in Movies) and the encoder needs room
     * to work, so the check asks for two copies and a margin.
     */
    fun exportRoomProblem(context: Context, durationUs: Long, kbps: Int): String? {
        val seconds = durationUs / 1_000_000.0
        val fileBytes = (seconds * kbps * 1000 / 8).toLong()
        val needed = fileBytes * 2 + 300L * 1024 * 1024
        val free = freeBytes(context)
        if (free >= needed) return null
        return String.format(
            Locale.forLanguageTag("es"),
            "No hay espacio suficiente para exportar: se necesitan unos %d MB libres y hay %d MB. Libera espacio o baja la calidad de exportación.",
            needed / 1_048_576,
            free / 1_048_576,
        )
    }

    private fun copies(projectPath: String): List<File> =
        File(projectPath, "backups").listFiles { f -> f.isFile && f.name.startsWith("concat-") && f.name.endsWith(".json") }
            .orEmpty()
            .sortedBy { it.name }

    /**
     * Keeps a copy of the project's document aside, at most one every few minutes (or now, when
     * [force]d), and only the last few. Never throws: a backup must not get in the way of editing.
     */
    fun snapshot(projectPath: String, force: Boolean = false) {
        runCatching {
            val manifest = File(projectPath, MANIFEST)
            if (!manifest.isFile || manifest.length() == 0L) return
            val last = copies(projectPath).lastOrNull()
            if (!force && last != null && System.currentTimeMillis() - last.lastModified() < BACKUP_EVERY_MS) return
            // nothing changed since the last copy
            if (last != null && last.length() == manifest.length() && last.readBytes().contentEquals(manifest.readBytes())) return
            val dir = File(projectPath, "backups").apply { mkdirs() }
            val name = "concat-%013d.json".format(System.currentTimeMillis())
            val partial = File(dir, "$name.partial")
            manifest.copyTo(partial, overwrite = true)
            if (!partial.renameTo(File(dir, name))) partial.delete()
            copies(projectPath).dropLast(KEEP_BACKUPS).forEach { it.delete() }
        }
    }

    private fun readsAsJson(file: File): Boolean =
        runCatching { file.length() > 0 && JSONObject(file.readText()).length() >= 0 }.getOrDefault(false)

    /**
     * When the project's document no longer reads (cut short or empty), puts the newest backup that
     * does read in its place, keeping the broken one beside it. True when it did.
     */
    fun recoverIfBroken(projectPath: String): Boolean = runCatching {
        val manifest = File(projectPath, MANIFEST)
        if (!manifest.isFile || readsAsJson(manifest)) return@runCatching false
        val good = copies(projectPath).asReversed().firstOrNull { readsAsJson(it) } ?: return@runCatching false
        runCatching { manifest.copyTo(File(projectPath, "concat.broken.json"), overwrite = true) }
        good.copyTo(manifest, overwrite = true)
        true
    }.getOrDefault(false)

    /** Export files left in the cache for a day are given back to the phone. */
    fun sweepExports(cacheDir: File) {
        runCatching {
            val cutoff = System.currentTimeMillis() - 24L * 60 * 60 * 1000
            File(cacheDir, "exports").listFiles().orEmpty()
                .filter { it.isFile && it.lastModified() < cutoff }
                .forEach { it.delete() }
        }
    }
}

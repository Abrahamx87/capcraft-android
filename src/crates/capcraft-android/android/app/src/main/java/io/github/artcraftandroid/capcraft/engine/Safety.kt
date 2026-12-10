package io.github.artcraftandroid.capcraft.engine

import android.content.Context
import android.os.PowerManager
import android.os.StatFs
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalContext
import java.io.File
import java.util.Locale
import org.json.JSONArray
import org.json.JSONObject

/**
 * How hot the phone is, as Android's thermal status (0 none ... 3 severe ... 6 shutdown), kept up
 * to date while the caller is on screen. Used to ease the preview's load before the phone slows down.
 */
@Composable
fun rememberThermalStatus(): Int {
    val context = LocalContext.current
    var status by remember { mutableIntStateOf(PowerManager.THERMAL_STATUS_NONE) }
    DisposableEffect(Unit) {
        val power = context.getSystemService(PowerManager::class.java)
        status = runCatching { power?.currentThermalStatus ?: PowerManager.THERMAL_STATUS_NONE }
            .getOrDefault(PowerManager.THERMAL_STATUS_NONE)
        val watcher = PowerManager.OnThermalStatusChangedListener { now -> status = now }
        runCatching { power?.addThermalStatusListener(watcher) }
        onDispose { runCatching { power?.removeThermalStatusListener(watcher) } }
    }
    return status
}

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

    /**
     * A project's document names its files by path. A copy made by an older build kept naming the
     * folder it was copied from, so deleting or moving that one left the copy with nothing to open
     * (no picture, no waveform, no captions) though its own media folder holds every file. Each
     * path to another project's folder that no longer leads to a file, while the same file is in
     * this project's folder, is pointed at this one. The document as it was is kept beside it.
     * Returns how many paths it changed.
     */
    fun repairMediaPaths(projectPath: String): Int = runCatching {
        val manifest = File(projectPath, MANIFEST)
        if (!manifest.isFile) return@runCatching 0
        val doc = JSONObject(manifest.readText())
        val here = File(projectPath).absolutePath.trimEnd('/')
        val marker = Regex("^(.*/projects)/[^/]+(/.*)$")
        var changed = 0
        fun fixed(text: String): String? {
            if (!text.startsWith("/") || text.startsWith("$here/")) return null
            val parts = marker.matchEntire(text) ?: return null
            if (File(text).exists()) return null
            val candidate = here + parts.groupValues[2]
            return if (File(candidate).exists()) candidate else null
        }
        fun walk(node: Any?) {
            when (node) {
                is JSONObject -> {
                    val keys = node.keys().asSequence().toList()
                    for (key in keys) {
                        val value = node.opt(key)
                        if (value is String) fixed(value)?.let { node.put(key, it); changed++ } else walk(value)
                    }
                }
                is JSONArray -> for (i in 0 until node.length()) {
                    val value = node.opt(i)
                    if (value is String) fixed(value)?.let { node.put(i, it); changed++ } else walk(value)
                }
            }
        }
        walk(doc)
        if (changed > 0) {
            runCatching { manifest.copyTo(File(projectPath, "concat.before-repair.json"), overwrite = true) }
            val partial = File(projectPath, "$MANIFEST.part")
            partial.writeText(doc.toString())
            if (!partial.renameTo(manifest)) partial.delete()
        }
        changed
    }.getOrDefault(0)

    /**
     * The names of files the timelines use that are no longer on the phone (moved, deleted, or on a
     * card that was taken out). Files in the bin that no clip uses do not count.
     */
    fun missingMedia(projectPath: String): List<String> = runCatching {
        val manifest = File(projectPath, MANIFEST)
        if (!manifest.isFile) return@runCatching emptyList<String>()
        val doc = JSONObject(manifest.readText())
        val used = HashSet<String>()
        fun walk(node: Any?) {
            when (node) {
                is JSONObject -> {
                    val keys = node.keys()
                    while (keys.hasNext()) {
                        val key = keys.next()
                        val value = node.opt(key)
                        if (key == "mediaId" && value is String) {
                            if (value.isNotEmpty()) used.add(value)
                        } else {
                            walk(value)
                        }
                    }
                }
                is JSONArray -> for (i in 0 until node.length()) walk(node.opt(i))
            }
        }
        walk(doc)
        val bin = doc.optJSONArray("media") ?: return@runCatching emptyList<String>()
        val missing = mutableListOf<String>()
        for (i in 0 until bin.length()) {
            val item = bin.optJSONObject(i) ?: continue
            if (item.optString("id") !in used) continue
            val path = item.optString("path")
            if (path.startsWith("/") && !File(path).exists()) {
                missing += item.optString("name").ifEmpty { File(path).name }
            }
        }
        missing
    }.getOrDefault(emptyList())

    /**
     * Marks the project as being edited and tells whether the last session never closed it (the app
     * was killed, crashed or lost power). [markClosed] removes the mark on a clean exit.
     */
    fun markOpen(projectPath: String): Boolean = runCatching {
        val mark = File(projectPath, "editing.lock")
        val crashed = mark.exists()
        mark.writeText(System.currentTimeMillis().toString())
        crashed
    }.getOrDefault(false)

    fun markClosed(projectPath: String) {
        runCatching { File(projectPath, "editing.lock").delete() }
    }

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

package io.github.artcraftandroid.capcraft.capcut

import android.content.Context
import android.net.Uri
import android.provider.DocumentsContract
import io.github.artcraftandroid.capcraft.core.MediaInfo
import io.github.artcraftandroid.capcraft.core.MobileSession
import io.github.artcraftandroid.capcraft.core.TimelineView
import io.github.artcraftandroid.capcraft.core.createProject
import io.github.artcraftandroid.capcraft.engine.Media
import io.github.artcraftandroid.capcraft.engine.Threads
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.util.zip.ZipInputStream

/**
 * (También abre un ZIP de proyecto de Exynos: ver cloud/ExynosImport.kt.)
 * Brings a CapCut project from a computer into CapCraft: the person picks the project's folder
 * (the one with draft_content.json, copied to the phone), its clips are read with [CapCutDraft],
 * the files copied into a new project, and each clip placed with its cut, speed, volume and
 * position as CapCut had them.
 */
object CapCutImport {
    /** What the import made, and what it could not bring. */
    class Imported(
        val path: String,
        val summary: String,
        /** Things CapCut had that CapCraft does not bring over. */
        val skipped: List<String>,
        /** Files the project uses that were not in the folder. */
        val missing: List<String>,
    )

    /** An import that cannot go on, with what to tell the person. */
    class Refused(message: String) : Exception(message)

    private class Entry(val id: String, val name: String, val folder: Boolean)

    /** A folder of files, however it is reached: what the person picked, or a ZIP taken out into the cache. */
    private abstract class Source {
        abstract fun rootId(): String
        abstract fun uri(id: String): Uri
        abstract fun children(id: String): List<Entry>

        /** The entry at [path] (folders then a file, any letter case) under [from]. */
        fun find(path: List<String>, from: String = rootId()): Entry? {
            var at = from
            var found: Entry? = null
            for (part in path) {
                found = children(at).firstOrNull { it.name.equals(part, ignoreCase = true) } ?: return null
                at = found.id
            }
            return found
        }

        /** A file by [name] alone, looked for in [from] and the folders under it, a few levels deep. */
        fun findAnywhere(name: String, from: String = rootId(), depth: Int = 3): Entry? {
            val here = children(from)
            here.firstOrNull { !it.folder && it.name.equals(name, ignoreCase = true) }?.let { return it }
            if (depth <= 0) return null
            for (folder in here.filter { it.folder }) findAnywhere(name, folder.id, depth - 1)?.let { return it }
            return null
        }

        /** The folders (this one and up to [depth] levels under it) that hold a draft_content.json. */
        fun drafts(from: String = rootId(), depth: Int = 3): List<String> {
            val here = children(from)
            val out = ArrayList<String>()
            if (here.any { !it.folder && it.name.equals("draft_content.json", true) }) out.add(from)
            if (depth > 0) for (folder in here.filter { it.folder }) out.addAll(drafts(folder.id, depth - 1))
            return out
        }
    }

    /** A folder the person picked, walked with the system's document calls (no extra library). */
    private class Tree(val context: Context, val root: Uri) : Source() {
        private val resolver = context.contentResolver

        override fun rootId(): String = DocumentsContract.getTreeDocumentId(root)

        override fun uri(id: String): Uri = DocumentsContract.buildDocumentUriUsingTree(root, id)

        override fun children(id: String): List<Entry> {
            val out = ArrayList<Entry>()
            val uri = DocumentsContract.buildChildDocumentsUriUsingTree(root, id)
            runCatching {
                resolver.query(
                    uri,
                    arrayOf(
                        DocumentsContract.Document.COLUMN_DOCUMENT_ID,
                        DocumentsContract.Document.COLUMN_DISPLAY_NAME,
                        DocumentsContract.Document.COLUMN_MIME_TYPE,
                    ),
                    null, null, null,
                )?.use { c ->
                    while (c.moveToNext()) {
                        out.add(Entry(c.getString(0), c.getString(1) ?: "", c.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR))
                    }
                }
            }
            return out
        }
    }

    /** A folder in the app's own storage, where a ZIP was taken out. */
    private class Disk(val dir: File) : Source() {
        override fun rootId(): String = dir.absolutePath
        override fun uri(id: String): Uri = Uri.fromFile(File(id))
        override fun children(id: String): List<Entry> =
            File(id).listFiles().orEmpty().map { Entry(it.absolutePath, it.name, it.isDirectory) }
    }

    /**
     * Makes a project from the CapCut folder at [tree]. [say] hears what is going on, for the
     * person to read. Runs on the engine's own thread.
     */
    suspend fun import(context: Context, tree: Uri, say: (String) -> Unit): Imported = withContext(Threads.commands) {
        build(context, Tree(context, tree), say)
    }

    /** The same from a ZIP of the project's folder: taken out into the cache, used, and cleared away. */
    suspend fun importZip(context: Context, zip: Uri, say: (String) -> Unit): Imported = withContext(Threads.commands) {
        val dir = File(context.cacheDir, "capcut-import-${System.currentTimeMillis()}")
        try {
            say("Abriendo el ZIP…")
            dir.mkdirs()
            val root = dir.canonicalFile
            var count = 0
            context.contentResolver.openInputStream(zip)?.use { raw ->
                ZipInputStream(raw.buffered(1 shl 16)).use { z ->
                    while (true) {
                        val e = z.nextEntry ?: break
                        val out = File(root, e.name).canonicalFile
                        // nothing is written outside the folder made for it
                        if (!out.path.startsWith(root.path + File.separator)) continue
                        if (e.isDirectory) {
                            out.mkdirs()
                        } else {
                            out.parentFile?.mkdirs()
                            FileOutputStream(out).use { z.copyTo(it, 1 shl 16) }
                            if (++count % 5 == 0) say("Abriendo el ZIP… ($count archivos)")
                        }
                    }
                }
            } ?: throw Refused("No pude leer el ZIP.")
            if (count == 0) throw Refused("Ese ZIP está vacío.")
            // un proyecto de Exynos (concat.json en la raíz) se abre tal cual, con sus textos
            if (io.github.artcraftandroid.capcraft.cloud.ExynosImport.isProject(root)) {
                io.github.artcraftandroid.capcraft.cloud.ExynosImport.build(context, root, say)
            } else {
                build(context, Disk(root), say)
            }
        } finally {
            runCatching { dir.deleteRecursively() }
        }
    }

    private fun build(context: Context, folder: Source, say: (String) -> Unit): Imported {
        // the folder with draft_content.json: the one picked, or the only project inside it
        say("Buscando el proyecto…")
        val found = folder.drafts()
        val base = when {
            found.size == 1 -> found[0]
            found.size > 1 -> throw Refused("Ahí hay varios proyectos. Elige la carpeta de uno solo (por ejemplo 1125-01).")
            else -> throw Refused("No encontré draft_content.json. Elige la carpeta (o el ZIP) del proyecto de CapCut.")
        }
        val draftFile = folder.children(base).first { !it.folder && it.name.equals("draft_content.json", true) }
        val text = context.contentResolver.openInputStream(folder.uri(draftFile.id))?.use { it.readBytes().toString(Charsets.UTF_8) }
            ?: throw Refused("No pude leer el proyecto.")
        val draft = try {
            CapCutDraft.parse(text)
        } catch (e: IllegalArgumentException) {
            throw Refused(e.message ?: "No pude leer el proyecto.")
        }
        if (draft.items.isEmpty()) throw Refused("El proyecto no tiene videos, fotos ni audio que traer.")

        val title = draft.name.ifBlank { "CapCut" }
        val summary = createProject("$title (CapCut)", draft.width.toUInt(), draft.height.toUInt(), draft.fps.toUInt())
        val session = MobileSession.open(summary.path)
        val missing = ArrayList<String>()
        val skipped = ArrayList(draft.skipped)
        try {
            // each file is copied into the project once, however many clips use it
            val bin = HashMap<String, MediaInfo>()
            fun bring(item: CapCutDraft.Item, index: Int, total: Int): MediaInfo? {
                val key = item.kind + ":" + item.file
                bin[key]?.let { return it }
                say("Copiando ${index + 1} de $total…")
                val entry = folder.find(item.file.split('/').filter { it.isNotBlank() }, base)
                    ?: folder.findAnywhere(item.fileName, base)
                if (entry == null || entry.folder) {
                    missing.add(item.fileName.ifBlank { item.file })
                    return null
                }
                val copy = Media.importUri(context, summary.path, folder.uri(entry.id))
                val info = if (item.kind == "audio") session.importSound(copy.absolutePath) else session.`import`(copy.absolutePath)
                bin[key] = info
                return info
            }

            fun clipIds(view: TimelineView) = view.rows.flatMap { it.clips }.map { it.id }.toSet()
            fun clipOf(view: TimelineView, id: String) = view.rows.flatMap { it.clips }.firstOrNull { it.id == id }

            // the main row first, in order, then the rows over it, then the sound
            val order = draft.items.sortedWith(compareBy({ if (it.row == 0) 0 else if (it.row > 0) 1 else 2 }, { it.row }, { it.startUs }))
            var view = session.view()
            var done = 0
            for (item in order) {
                done++
                val info = bring(item, done - 1, order.size) ?: continue
                say("Colocando $done de ${order.size}…")
                val before = clipIds(view)
                view = when {
                    item.row == 0 -> session.addToMain(listOf(info.id), view.durationUs)
                    item.kind == "audio" -> session.addAudio(info.id, item.startUs)
                    else -> session.addOverlay(info.id, item.startUs)
                }
                val id = view.createdId.ifEmpty { null } ?: clipIds(view).minus(before).firstOrNull() ?: continue

                // the part of the file CapCut played: from its in-point, as long as it played (still at full speed)
                if (item.sourceStartUs > 1_000) view = session.trim(id, true, item.sourceStartUs)
                val now = clipOf(view, id)
                if (now != null) {
                    val wanted = item.sourceDurationUs
                    val delta = wanted - now.durationUs
                    // photos can be stretched to any length; a video only cut shorter
                    if (kotlin.math.abs(delta) > 1_000 && (delta < 0 || info.kind == "image")) view = session.trim(id, false, delta)
                }
                val batch = org.json.JSONArray()
                if (kotlin.math.abs(item.speed - 1.0) > 0.001 && item.kind != "image") {
                    batch.put(JSONObject().put("op", "setClipSpeed").put("clipId", id).put("speed", item.speed))
                }
                val patch = JSONObject()
                if (item.kind != "image") patch.put("volume", item.volume.coerceIn(0.0, 4.0))
                if (item.kind != "audio") {
                    if (item.opacity < 0.999) patch.put("opacity", item.opacity.coerceIn(0.0, 1.0))
                    if (item.flipH) patch.put("flipH", true)
                    if (item.flipV) patch.put("flipV", true)
                }
                if (patch.length() > 0) batch.put(JSONObject().put("op", "updateClip").put("clipId", id).put("patch", patch))
                if (item.kind != "audio" &&
                    (kotlin.math.abs(item.scale - 1.0) > 0.001 || item.offsetX != 0.0 || item.offsetY != 0.0 || item.rotation != 0.0)
                ) {
                    batch.put(
                        JSONObject().put("op", "setClipTransform").put("clipId", id)
                            .put("scale", item.scale).put("offsetX", item.offsetX).put("offsetY", item.offsetY).put("rotation", item.rotation),
                    )
                }
                if (batch.length() > 0) view = session.applyBatch(batch.toString())
                if (item.reverse && !skipped.contains("clips en reversa")) skipped.add("clips en reversa")
                // a clip on its own row went to the head of its place when trimmed: put it back where CapCut had it
                if (item.row != 0) clipOf(view, id)?.let { c -> if (kotlin.math.abs(c.startUs - item.startUs) > 1_000) view = session.moveClip(id, c.trackId, item.startUs) }
            }
            // the first clip sets the frame of a new project: CapCut's own is the one to keep
            runCatching { session.setCanvas(draft.width.toUInt(), draft.height.toUInt()) }
            say("Guardando…")
            session.save()
        } finally {
            runCatching { session.close() }
        }
        return Imported(summary.path, draft.summary(), skipped, missing.distinct())
    }
}

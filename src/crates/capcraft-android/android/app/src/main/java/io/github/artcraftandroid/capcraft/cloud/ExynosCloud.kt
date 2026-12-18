package io.github.artcraftandroid.capcraft.cloud

import android.content.Context
import android.util.Base64
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder

/**
 * La nube de Exynos: un repositorio PRIVADO de GitHub donde se guarda el proyecto completo: el
 * documento (concat.json: cortes, textos, estilos, tiempos), sus fuentes y sus archivos (audios,
 * imágenes y videos de la carpeta media/, hasta [LARGEST_FILE] cada uno). Así Claude (u otra persona) puede editar el documento desde la nube y, al "Bajar cambios",
 * esos cambios aparecen dentro de la app.
 *
 * En la nube cada proyecto vive en `proyectos/<carpeta>/concat.json`, con las rutas del celular
 * cambiadas por [HERE] para que valgan en cualquier teléfono.
 */
object ExynosCloud {
    /** Lo que ocupa el lugar de la carpeta del proyecto dentro del documento. */
    const val HERE = "@PROYECTO@"
    const val DEFAULT_REPO = "Abrahamx87/lyric-render"

    private const val PREFS = "nube"
    private const val MANIFEST = "concat.json"
    private const val BRANCH = "main"

    /** GitHub no guarda archivos de más de 100 MB; los más grandes se quedan solo en el celular. */
    const val LARGEST_FILE = 95L * 1024 * 1024

    /** Lo que pasó, para decírselo a la persona. */
    class Result(val message: String, val changed: Boolean = true)

    /** Algo que se puede explicar tal cual a la persona. */
    class Refused(message: String) : Exception(message)

    class Credentials(val repo: String, val token: String)

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun credentials(context: Context): Credentials? {
        val p = prefs(context)
        val token = p.getString("token", "").orEmpty().trim()
        if (token.isEmpty()) return null
        return Credentials(p.getString("repo", DEFAULT_REPO).orEmpty().trim().ifEmpty { DEFAULT_REPO }, token)
    }

    fun repo(context: Context): String = prefs(context).getString("repo", DEFAULT_REPO).orEmpty().ifBlank { DEFAULT_REPO }

    /** Guarda el repositorio y el token. Un token vacío deja el que ya estaba guardado. */
    fun save(context: Context, repo: String, token: String) {
        val edit = prefs(context).edit().putString("repo", repo.trim().ifEmpty { DEFAULT_REPO })
        if (token.isNotBlank()) edit.putString("token", token.trim())
        edit.apply()
    }

    /** Si ya hay un token guardado. */
    fun configured(context: Context): Boolean = credentials(context) != null

    /** Una pista del token guardado que no lo revela: solo sus últimos 4 caracteres. */
    fun tokenHint(context: Context): String? = credentials(context)?.token?.let { "••••" + it.takeLast(4) }

    fun forget(context: Context) {
        prefs(context).edit().remove("token").apply()
    }

    private fun folderName(project: String) = File(project).name

    private fun remotePath(project: String) = "proyectos/${folderName(project)}/$MANIFEST"

    private fun manifestFile(project: String): File {
        val root = File(project)
        return File(root, MANIFEST).takeIf { it.isFile } ?: File(root, "wolfcut.json").takeIf { it.isFile } ?: File(root, MANIFEST)
    }

    // ── HTTP ──

    private class Reply(val code: Int, val bytes: ByteArray) {
        val body: String get() = String(bytes, Charsets.UTF_8)
    }

    private fun call(c: Credentials, method: String, path: String, accept: String = "application/vnd.github+json", body: String? = null): Reply {
        val url = URL("https://api.github.com/repos/${c.repo}/contents/" + path.split('/').joinToString("/") { URLEncoder.encode(it, "UTF-8").replace("+", "%20") } +
            if (method == "GET") "?ref=$BRANCH" else "")
        val conn = url.openConnection() as HttpURLConnection
        try {
            conn.requestMethod = method
            conn.connectTimeout = 15_000
            conn.readTimeout = 60_000
            conn.setRequestProperty("Accept", accept)
            conn.setRequestProperty("Authorization", "Bearer ${c.token}")
            conn.setRequestProperty("X-GitHub-Api-Version", "2022-11-28")
            conn.setRequestProperty("User-Agent", "Exynos-nube")
            if (body != null) {
                conn.doOutput = true
                conn.setRequestProperty("Content-Type", "application/json")
                conn.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
            }
            val code = conn.responseCode
            val stream = if (code in 200..299) conn.inputStream else conn.errorStream
            return Reply(code, stream?.use { it.readBytes() } ?: ByteArray(0))
        } finally {
            conn.disconnect()
        }
    }

    /** Sube un archivo grande sin cargarlo entero en memoria: el base64 se escribe directo a la conexión. */
    private fun putFile(c: Credentials, path: String, message: String, file: File, sha: String?): Reply {
        val url = URL("https://api.github.com/repos/${c.repo}/contents/" + path.split('/').joinToString("/") { URLEncoder.encode(it, "UTF-8").replace("+", "%20") })
        val head = "{\"message\":" + JSONObject.quote(message) + ",\"branch\":\"$BRANCH\"" +
            (if (!sha.isNullOrEmpty()) ",\"sha\":\"$sha\"" else "") + ",\"content\":\""
        val tail = "\"}"
        val encoded = (file.length() + 2) / 3 * 4
        val conn = url.openConnection() as HttpURLConnection
        try {
            conn.requestMethod = "PUT"
            conn.connectTimeout = 15_000
            conn.readTimeout = 300_000
            conn.setRequestProperty("Accept", "application/vnd.github+json")
            conn.setRequestProperty("Authorization", "Bearer ${c.token}")
            conn.setRequestProperty("X-GitHub-Api-Version", "2022-11-28")
            conn.setRequestProperty("User-Agent", "Exynos-nube")
            conn.setRequestProperty("Content-Type", "application/json")
            conn.doOutput = true
            val headBytes = head.toByteArray(Charsets.UTF_8)
            val tailBytes = tail.toByteArray(Charsets.UTF_8)
            conn.setFixedLengthStreamingMode(headBytes.size + encoded + tailBytes.size)
            val out = conn.outputStream
            out.write(headBytes)
            val keepOpen = object : java.io.FilterOutputStream(out) {
                override fun write(b: ByteArray, off: Int, len: Int) = out.write(b, off, len)
                override fun close() = flush()
            }
            android.util.Base64OutputStream(keepOpen, Base64.NO_WRAP).use { b64 -> file.inputStream().use { it.copyTo(b64, 64 * 1024) } }
            out.write(tailBytes)
            out.flush()
            val code = conn.responseCode
            val stream = if (code in 200..299) conn.inputStream else conn.errorStream
            return Reply(code, stream?.use { it.readBytes() } ?: ByteArray(0))
        } finally {
            conn.disconnect()
        }
    }

    /** Baja un archivo de la nube directo a disco (sin pasar todo por la memoria). */
    private fun getFile(c: Credentials, path: String, into: File): Int {
        val url = URL("https://api.github.com/repos/${c.repo}/contents/" + path.split('/').joinToString("/") { URLEncoder.encode(it, "UTF-8").replace("+", "%20") } + "?ref=$BRANCH")
        val conn = url.openConnection() as HttpURLConnection
        try {
            conn.connectTimeout = 15_000
            conn.readTimeout = 300_000
            conn.setRequestProperty("Accept", "application/vnd.github.raw+json")
            conn.setRequestProperty("Authorization", "Bearer ${c.token}")
            conn.setRequestProperty("X-GitHub-Api-Version", "2022-11-28")
            conn.setRequestProperty("User-Agent", "Exynos-nube")
            val code = conn.responseCode
            if (code != 200) return code
            into.parentFile?.mkdirs()
            val tmp = File(into.parentFile, into.name + ".bajando")
            conn.inputStream.use { input -> tmp.outputStream().use { input.copyTo(it, 64 * 1024) } }
            if (!tmp.renameTo(into)) { tmp.copyTo(into, overwrite = true); tmp.delete() }
            return code
        } finally {
            conn.disconnect()
        }
    }

    /**
     * Sube los archivos de una subcarpeta del proyecto (fonts/, media/) que falten o hayan cambiado
     * de tamaño. Devuelve los nombres que no subieron por ser demasiado grandes.
     */
    private fun uploadFolder(c: Credentials, project: String, sub: String, onProgress: (String) -> Unit): List<String> {
        val files = File(project, sub).listFiles { f -> f.isFile && !f.name.endsWith(".bajando") }?.sortedBy { it.name } ?: return emptyList()
        val skipped = mutableListOf<String>()
        files.forEachIndexed { i, f ->
            if (f.length() > LARGEST_FILE) { skipped += f.name; return@forEachIndexed }
            uploadOne(c, "proyectos/${folderName(project)}/$sub/${f.name}", f, f.name, "${i + 1} de ${files.size}", onProgress)
        }
        return skipped
    }

    /** Sube un archivo si en la nube falta o tiene otro tamaño. */
    private fun uploadOne(c: Credentials, remote: String, f: File, label: String, count: String, onProgress: (String) -> Unit) {
        val there = call(c, "GET", remote)
        if (there.code == 200 && JSONObject(there.body).optLong("size", -1) == f.length()) return
        if (there.code != 200 && there.code != 404) explain(there, c)
        onProgress("Subiendo $label ($count, ${"%.1f".format(f.length() / 1048576.0)} MB)…")
        val sha = if (there.code == 200) JSONObject(there.body).optString("sha") else null
        val sent = putFile(c, remote, "Exynos: archivo ${f.name}", f, sha)
        if (sent.code !in 200..201) explain(sent, c)
    }

    /**
     * Las copias ligeras (H.264) que Exynos ya hizo de cada video, en media/proxy/<nombre del video>:
     * Exynos Web las reproduce cuando el navegador no puede con el original (HEVC de celular).
     */
    private fun uploadPlaybackCopies(c: Credentials, project: String, onProgress: (String) -> Unit) {
        val copies = runCatching { io.github.artcraftandroid.capcraft.core.playbackCopies(project) }.getOrDefault(emptyList())
            .filter { File(it.copyPath).isFile && File(it.copyPath).length() <= LARGEST_FILE }
        copies.forEachIndexed { i, copy ->
            runCatching {
                uploadOne(c, "proyectos/${folderName(project)}/media/proxy/${copy.fileName}", File(copy.copyPath),
                    "copia ligera de ${copy.fileName}", "${i + 1} de ${copies.size}", onProgress)
            }
        }
    }

    private fun explain(r: Reply, c: Credentials): Nothing = throw Refused(
        when (r.code) {
            401 -> "GitHub no aceptó el token. Revisa que lo hayas copiado completo y que no haya caducado."
            403 -> "GitHub dice que ese token no puede escribir aquí. Necesita el permiso \"Contents: Read and write\" sobre ${c.repo}."
            404 -> "No encontré el repositorio ${c.repo} (o el token no tiene acceso a él)."
            else -> "GitHub respondió ${r.code}: ${runCatching { JSONObject(r.body).optString("message") }.getOrDefault("")}"
        },
    )

    private fun lastSha(context: Context, project: String): String? = prefs(context).getString("sha:" + folderName(project), null)

    private fun remember(context: Context, project: String, sha: String) {
        prefs(context).edit().putString("sha:" + folderName(project), sha).apply()
    }

    // ── Subir y bajar ──

    /** Sube el documento del proyecto. Corre fuera del hilo principal. */
    suspend fun upload(context: Context, project: String, name: String, onProgress: (String) -> Unit = {}): Result = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta configurar la nube (token de GitHub).")
        val file = manifestFile(project)
        if (!file.isFile) throw Refused("Ese proyecto no tiene documento.")
        val text = file.readText(Charsets.UTF_8)
        val portable = text.replace(File(project).absolutePath, HERE).replace(project, HERE)
        val path = remotePath(project)
        // la versión que ya está en la nube, si hay
        val current = call(c, "GET", path)
        val sha = when (current.code) {
            200 -> JSONObject(current.body).optString("sha")
            404 -> null
            else -> explain(current, c)
        }
        val put = JSONObject()
            .put("message", "Exynos: subir \"$name\"")
            .put("branch", BRANCH)
            .put("content", Base64.encodeToString(portable.toByteArray(Charsets.UTF_8), Base64.NO_WRAP))
        if (!sha.isNullOrEmpty()) put.put("sha", sha)
        val sent = call(c, "PUT", path, body = put.toString())
        if (sent.code !in 200..201) explain(sent, c)
        // un pequeño archivo con el nombre, para reconocer la carpeta en GitHub
        runCatching {
            val metaPath = "proyectos/${folderName(project)}/proyecto.json"
            val old = call(c, "GET", metaPath)
            val meta = JSONObject().put("nombre", name).put("subido", System.currentTimeMillis()).put("carpeta", folderName(project))
            val m = JSONObject().put("message", "Exynos: datos de \"$name\"").put("branch", BRANCH)
                .put("content", Base64.encodeToString(meta.toString(2).toByteArray(), Base64.NO_WRAP))
            if (old.code == 200) m.put("sha", JSONObject(old.body).optString("sha"))
            call(c, "PUT", metaPath, body = m.toString())
        }
        // las fuentes y los archivos (audio, imágenes, videos) viajan también, para que el proyecto
        // se pueda armar completo en la nube
        uploadFolder(c, project, "fonts", onProgress)
        val tooBig = uploadFolder(c, project, "media", onProgress)
        uploadPlaybackCopies(c, project, onProgress)
        remember(context, project, JSONObject(sent.body).getJSONObject("content").getString("sha"))
        Result(
            "Listo: \"$name\" está en la nube completo (${c.repo})." +
                if (tooBig.isEmpty()) "" else " Estos archivos pesan más de 95 MB y se quedaron solo en el celular: ${tooBig.joinToString()}.",
        )
    }

    /** Baja el documento de la nube y lo pone en el proyecto (guarda una copia de lo anterior). */
    suspend fun download(context: Context, project: String, force: Boolean = false, onProgress: (String) -> Unit = {}): Result = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta configurar la nube (token de GitHub).")
        val path = remotePath(project)
        val info = call(c, "GET", path)
        if (info.code == 404) throw Refused("Ese proyecto todavía no está en la nube. Primero súbelo.")
        if (info.code != 200) explain(info, c)
        val sha = JSONObject(info.body).optString("sha")
        if (!force && sha == lastSha(context, project)) return@withContext Result("Todavía no hay cambios nuevos en la nube.", changed = false)
        val raw = call(c, "GET", path, accept = "application/vnd.github.raw+json")
        if (raw.code != 200) explain(raw, c)
        val folder = File(project).absolutePath
        val text = raw.body.replace(HERE, folder)
        // lo que llegó tiene que ser un documento de proyecto, o no se toca nada
        val ok = runCatching { JSONObject(text).let { it.has("timelines") || it.has("clips") } }.getOrDefault(false)
        if (!ok) throw Refused("Lo que hay en la nube no es un proyecto válido; no cambié nada.")
        val file = manifestFile(project)
        if (file.isFile) file.copyTo(File(file.parentFile, file.name + ".antes-de-la-nube"), overwrite = true)
        val tmp = File(file.parentFile, file.name + ".nube")
        tmp.writeText(text, Charsets.UTF_8)
        if (!tmp.renameTo(file)) {
            file.writeText(text, Charsets.UTF_8)
            tmp.delete()
        }
        // las fuentes y archivos que aún no están en el celular (por ejemplo, en otro teléfono)
        for (sub in listOf("fonts", "media")) {
            val listing = call(c, "GET", "proyectos/${folderName(project)}/$sub")
            if (listing.code != 200) continue
            val items = org.json.JSONArray(listing.body)
            for (i in 0 until items.length()) {
                val item = items.getJSONObject(i)
                if (item.optString("type") != "file") continue
                val local = File(project, sub + "/" + File(item.getString("name")).name)
                if (local.isFile && local.length() == item.optLong("size", -1)) continue
                onProgress("Bajando ${local.name} (${i + 1} de ${items.length()}, ${"%.1f".format(item.optLong("size", 0) / 1048576.0)} MB)…")
                val code = getFile(c, item.getString("path"), local)
                if (code != 200) explain(Reply(code, ByteArray(0)), c)
            }
        }
        remember(context, project, sha)
        Result("Listo: bajé los cambios de la nube. Ábrelo para verlos.")
    }

    // ── Traer un proyecto que todavía no está en este aparato ──

    /** Un proyecto guardado en la nube: su carpeta, su nombre y si ya está en este aparato. */
    class RemoteProject(val folder: String, val name: String, val local: Boolean)

    /** Donde viven los proyectos de la app (la misma carpeta que lista el motor). */
    private fun projectsRoot(context: Context) = File(context.filesDir, "projects")

    /** La carpeta local que le toca a un proyecto de la nube (la misma carpeta, para que queden enlazados). */
    fun localFolder(context: Context, folder: String): File = File(projectsRoot(context), folder)

    /** Una carpeta de la nube que se puede usar tal cual como carpeta local. */
    private fun safeFolder(folder: String) =
        folder.isNotBlank() && folder != "." && folder != ".." && folder.none { it == '/' || it == '\\' || it.isISOControl() }

    /** Los proyectos que hay en `proyectos/` del repositorio de la nube. */
    suspend fun listRemote(context: Context): List<RemoteProject> = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta configurar la nube (token de GitHub).")
        val listing = call(c, "GET", "proyectos")
        if (listing.code == 404) return@withContext emptyList()
        if (listing.code != 200) explain(listing, c)
        val items = runCatching { org.json.JSONArray(listing.body) }.getOrElse { throw Refused("La carpeta proyectos/ de la nube no se pudo leer.") }
        (0 until items.length()).map { items.getJSONObject(it) }
            .filter { it.optString("type") == "dir" && safeFolder(it.optString("name")) }
            .map { item ->
                val folder = item.getString("name")
                RemoteProject(folder, remoteName(c, folder) ?: folder, File(localFolder(context, folder), MANIFEST).isFile || File(localFolder(context, folder), "wolfcut.json").isFile)
            }
            .sortedBy { it.name.lowercase() }
    }

    /** El nombre de un proyecto de la nube: de su proyecto.json o, si no hay, de su concat.json. */
    private fun remoteName(c: Credentials, folder: String): String? {
        runCatching {
            val meta = call(c, "GET", "proyectos/$folder/proyecto.json", accept = "application/vnd.github.raw+json")
            if (meta.code == 200) JSONObject(meta.body).optString("nombre").takeIf { it.isNotBlank() }?.let { return it }
        }
        return runCatching {
            val doc = call(c, "GET", "proyectos/$folder/$MANIFEST", accept = "application/vnd.github.raw+json")
            if (doc.code == 200) JSONObject(doc.body).optString("name").takeIf { it.isNotBlank() } else null
        }.getOrNull()
    }

    /**
     * Trae a este aparato un proyecto de la nube: crea su carpeta (con el mismo nombre que en la
     * nube, así "Subir" y "Bajar cambios" siguen enlazados) y baja documento, fuentes y archivos.
     * Devuelve la carpeta local.
     */
    suspend fun fetch(context: Context, folder: String, onProgress: (String) -> Unit = {}): String = withContext(Dispatchers.IO) {
        if (!safeFolder(folder)) throw Refused("Ese nombre de carpeta no es válido.")
        val local = localFolder(context, folder)
        val existed = local.isDirectory
        local.mkdirs()
        try {
            download(context, local.absolutePath, force = true, onProgress = onProgress)
        } catch (e: Throwable) {
            // si la carpeta la hice yo y no llegó nada útil, no dejo un proyecto a medias
            if (!existed && !File(local, MANIFEST).isFile) local.deleteRecursively()
            throw e
        }
        local.absolutePath
    }
}

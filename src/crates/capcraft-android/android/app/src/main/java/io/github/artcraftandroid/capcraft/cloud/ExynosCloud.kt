package io.github.artcraftandroid.capcraft.cloud

import android.content.Context
import android.util.Base64
import io.github.artcraftandroid.capcraft.engine.Threads
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder

/**
 * La nube de Exynos: un repositorio PRIVADO de GitHub donde se guarda el documento de un proyecto
 * (concat.json: cortes, textos, estilos, tiempos). Los videos y audios se quedan en el celular, no
 * viajan. Así Claude (u otra persona) puede editar el documento desde la nube y, al "Bajar cambios",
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

    fun save(context: Context, repo: String, token: String) {
        prefs(context).edit().putString("repo", repo.trim().ifEmpty { DEFAULT_REPO }).putString("token", token.trim()).apply()
    }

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
    suspend fun upload(context: Context, project: String, name: String): Result = withContext(Threads.commands) {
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
        // las fuentes del proyecto (carpeta fonts/) viajan también, para que el texto se vea igual en la nube
        File(project, "fonts").listFiles { f -> f.isFile }?.forEach { font ->
            val fontPath = "proyectos/${folderName(project)}/fonts/${font.name}"
            val there = call(c, "GET", fontPath)
            if (there.code == 200 && JSONObject(there.body).optLong("size", -1) == font.length()) return@forEach
            val body = JSONObject().put("message", "Exynos: fuente ${font.name}").put("branch", BRANCH)
                .put("content", Base64.encodeToString(font.readBytes(), Base64.NO_WRAP))
            if (there.code == 200) body.put("sha", JSONObject(there.body).optString("sha"))
            val put2 = call(c, "PUT", fontPath, body = body.toString())
            if (put2.code !in 200..201) explain(put2, c)
        }
        remember(context, project, JSONObject(sent.body).getJSONObject("content").getString("sha"))
        Result("Listo: \"$name\" está en la nube (${c.repo}).")
    }

    /** Baja el documento de la nube y lo pone en el proyecto (guarda una copia de lo anterior). */
    suspend fun download(context: Context, project: String, force: Boolean = false): Result = withContext(Threads.commands) {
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
        // las fuentes que el documento pide y que aún no están en el celular
        val listing = call(c, "GET", "proyectos/${folderName(project)}/fonts")
        if (listing.code == 200) {
            val items = org.json.JSONArray(listing.body)
            for (i in 0 until items.length()) {
                val item = items.getJSONObject(i)
                if (item.optString("type") != "file") continue
                val local = File(project, "fonts/" + item.getString("name"))
                if (local.isFile && local.length() == item.optLong("size", -1)) continue
                val got = call(c, "GET", item.getString("path"), accept = "application/vnd.github.raw+json")
                if (got.code != 200) explain(got, c)
                local.parentFile?.mkdirs()
                local.writeBytes(got.bytes)
            }
        }
        remember(context, project, sha)
        Result("Listo: bajé los cambios de la nube. Ábrelo para verlos.")
    }
}

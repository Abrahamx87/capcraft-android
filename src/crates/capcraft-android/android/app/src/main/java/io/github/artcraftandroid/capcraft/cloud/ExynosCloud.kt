package io.github.artcraftandroid.capcraft.cloud

import android.content.Context
import android.util.Base64
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.ensureActive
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

    class Credentials(val repo: String, val token: String, internal val api: String = "https://api.github.com")

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun credentials(context: Context): Credentials? {
        val p = prefs(context)
        val token = p.getString("token", "").orEmpty().trim()
        if (token.isEmpty()) return null
        return Credentials(p.getString("repo", DEFAULT_REPO).orEmpty().trim().ifEmpty { DEFAULT_REPO }, token, p.getString("api", null) ?: "https://api.github.com")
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

    /** El documento con la carpeta del proyecto cambiada por [HERE] (Android la nombra de dos formas). */
    private fun portable(project: String): String = portable(project, manifestFile(project).readText(Charsets.UTF_8))

    private fun portable(project: String, document: String): String {
        val here = File(project)
        val names = linkedSetOf(here.absolutePath, project)
        runCatching { names += here.canonicalPath }
        names.toList().forEach {
            names += it.replaceFirst("/data/user/0/", "/data/data/")
            names += it.replaceFirst("/data/data/", "/data/user/0/")
        }
        return names.fold(document) { text, name -> text.replace(name, HERE) }
    }

    /** La huella con la que GitHub reconoce un archivo: así se sabe si dos copias son iguales sin bajarlas. */
    private fun blobSha(bytes: ByteArray): String {
        val md = java.security.MessageDigest.getInstance("SHA-1")
        md.update("blob ${bytes.size}\u0000".toByteArray(Charsets.UTF_8))
        return md.digest(bytes).joinToString("") { "%02x".format(it) }
    }

    // ── HTTP ──

    private class Reply(val code: Int, val bytes: ByteArray) {
        val body: String get() = String(bytes, Charsets.UTF_8)
    }

    private fun call(c: Credentials, method: String, path: String, accept: String = "application/vnd.github+json", body: String? = null): Reply {
        val url = URL("${c.api}/repos/${c.repo}/contents/" + path.split('/').joinToString("/") { URLEncoder.encode(it, "UTF-8").replace("+", "%20") } +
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

    /** Una pregunta a GitHub fuera de los archivos (el árbol del repositorio, sus cambios). */
    private fun ask(c: Credentials, path: String): Reply {
        val conn = URL("${c.api}/repos/${c.repo}/$path").openConnection() as HttpURLConnection
        try {
            conn.connectTimeout = 15_000
            conn.readTimeout = 60_000
            conn.setRequestProperty("Accept", "application/vnd.github+json")
            conn.setRequestProperty("Authorization", "Bearer ${c.token}")
            conn.setRequestProperty("X-GitHub-Api-Version", "2022-11-28")
            conn.setRequestProperty("User-Agent", "Exynos-nube")
            val code = conn.responseCode
            val stream = if (code in 200..299) conn.inputStream else conn.errorStream
            return Reply(code, stream?.use { it.readBytes() } ?: ByteArray(0))
        } finally {
            conn.disconnect()
        }
    }

    private class Item(val sha: String, val size: Long)

    /** Todo lo que hay en la nube, de una sola pregunta: cada archivo con su huella y lo que pesa. */
    private fun tree(c: Credentials): Map<String, Item> {
        val r = ask(c, "git/trees/$BRANCH?recursive=1")
        // un repositorio recién creado todavía no tiene rama
        if (r.code == 409) return emptyMap()
        if (r.code != 200) explain(r, c)
        val list = JSONObject(r.body).getJSONArray("tree")
        val out = HashMap<String, Item>()
        for (i in 0 until list.length()) {
            val e = list.getJSONObject(i)
            val path = e.optString("path")
            if (e.optString("type") == "blob" && path.startsWith("proyectos/")) out[path] = Item(e.optString("sha"), e.optLong("size"))
        }
        return out
    }

    /** Copia avisando cuánto va, y se detiene si la persona canceló. */
    private fun pump(from: java.io.InputStream, to: java.io.OutputStream, moved: (Long) -> Unit) {
        val buffer = ByteArray(64 * 1024)
        while (true) {
            val n = from.read(buffer)
            if (n < 0) return
            to.write(buffer, 0, n)
            moved(n.toLong())
        }
    }

    /** Sube un archivo grande sin cargarlo entero en memoria: el base64 se escribe directo a la conexión. */
    private fun putFile(c: Credentials, path: String, message: String, file: File, sha: String?, moved: (Long) -> Unit): Reply {
        val url = URL("${c.api}/repos/${c.repo}/contents/" + path.split('/').joinToString("/") { URLEncoder.encode(it, "UTF-8").replace("+", "%20") })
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
            android.util.Base64OutputStream(keepOpen, Base64.NO_WRAP).use { b64 -> file.inputStream().use { pump(it, b64, moved) } }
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
    private fun getFile(c: Credentials, path: String, into: File, moved: (Long) -> Unit): Int {
        val url = URL("${c.api}/repos/${c.repo}/contents/" + path.split('/').joinToString("/") { URLEncoder.encode(it, "UTF-8").replace("+", "%20") } + "?ref=$BRANCH")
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
            try {
                conn.inputStream.use { input -> tmp.outputStream().use { pump(input, it, moved) } }
            } catch (e: Throwable) {
                tmp.delete()
                throw e
            }
            if (!tmp.renameTo(into)) { tmp.copyTo(into, overwrite = true); tmp.delete() }
            return code
        } finally {
            conn.disconnect()
        }
    }

    /**
     * Las direcciones directas de los archivos, en los servidores de GitHub hechos para bajar (los de la
     * API van más lento y no dan pedazos). Una pregunta por carpeta; caducan, y entonces se piden otra vez.
     */
    private class Addresses(private val c: Credentials) {
        private val known = HashMap<String, String>()
        private var asked = HashMap<String, Long>()

        @Synchronized
        fun of(path: String, stale: Boolean): String {
            val folder = path.substringBeforeLast('/')
            val last = asked[folder]
            // si otra conexión acaba de pedirlas, esas sirven
            if (last == null || (stale && System.currentTimeMillis() - last > 5_000)) {
                val r = call(c, "GET", folder)
                if (r.code != 200) throw Pieces.NoPieces()
                val list = org.json.JSONArray(r.body)
                for (i in 0 until list.length()) {
                    val e = list.getJSONObject(i)
                    if (!e.isNull("download_url")) known[e.optString("path")] = e.optString("download_url")
                }
                asked[folder] = System.currentTimeMillis()
            }
            return known[path] ?: throw java.io.IOException("GitHub no dio la dirección de ${path.substringAfterLast('/')}")
        }
    }

    private fun explain(r: Reply, c: Credentials): Nothing = throw Refused(
        when (r.code) {
            401 -> "Tu llave de GitHub ya no sirve: caducó o se copió incompleta. Ponla de nuevo en Yo › Nube."
            403 -> "Tu llave de GitHub no tiene permiso para guardar aquí. Necesita \"Contents: Read and write\" sobre ${c.repo}."
            409, 422 -> "La nube cambió mientras subía. Vuelve a intentarlo."
            404 -> "No encontré tu espacio ${c.repo}, o tu llave no tiene acceso a él."
            else -> "GitHub respondió ${r.code}: ${runCatching { JSONObject(r.body).optString("message") }.getOrDefault("")}"
        },
    )

    private fun lastSha(context: Context, project: String): String? = prefs(context).getString("sha:" + folderName(project), null)

    /** Si este proyecto del celular ya se guardó alguna vez en la nube. */
    fun linked(context: Context, project: String): Boolean = lastSha(context, project) != null

    /** El documento tal como quedó la última vez que el celular y la nube fueron iguales. */
    private fun baseFile(context: Context, folder: String) = File(File(context.filesDir, "nube"), "$folder.json")

    private fun remember(context: Context, project: String, sha: String, document: String) {
        prefs(context).edit().putString("sha:" + folderName(project), sha).apply()
        runCatching {
            val base = baseFile(context, folderName(project))
            base.parentFile?.mkdirs()
            base.writeText(document, Charsets.UTF_8)
        }
    }

    // ── En qué está cada proyecto ──

    /** Cómo va un proyecto entre el celular y la nube. */
    enum class Sync {
        /** Igual en los dos lados. */
        SAME,
        /** El celular tiene cambios que la nube no. */
        PHONE_NEWER,
        /** La nube tiene cambios que el celular no. */
        CLOUD_NEWER,
        /** Cambió en los dos lados: hay que elegir. */
        BOTH,
        /** Solo está en la nube. */
        ONLY_CLOUD,
        /** Solo está en el celular. */
        ONLY_PHONE,
    }

    private fun hollow(v: Any?): Boolean = when (v) {
        null, JSONObject.NULL, false, "" -> true
        is Number -> v.toDouble() == 0.0
        is org.json.JSONArray -> v.length() == 0
        is JSONObject -> v.length() == 0
        else -> false
    }

    /** Si dos documentos dicen lo mismo, aunque uno lleve escritos los valores vacíos que el otro omite. */
    private fun sameDocument(a: Any?, b: Any?): Boolean = when {
        a is JSONObject && b is JSONObject ->
            (a.keys().asSequence() + b.keys().asSequence()).toSet().all { key ->
                val x = a.opt(key)
                val y = b.opt(key)
                if (x == null || y == null) hollow(x) && hollow(y) else sameDocument(x, y)
            }
        a is org.json.JSONArray && b is org.json.JSONArray ->
            a.length() == b.length() && (0 until a.length()).all { sameDocument(a.opt(it), b.opt(it)) }
        a is Number && b is Number -> kotlin.math.abs(a.toDouble() - b.toDouble()) < 1e-6
        else -> a == b
    }

    /** Compara el proyecto del celular con la huella [remote] del que hay en la nube (null si no está). */
    private fun sync(context: Context, project: String, remote: String?): Sync {
        if (remote == null) return Sync.ONLY_PHONE
        val text = portable(project)
        val mine = blobSha(text.toByteArray(Charsets.UTF_8))
        if (mine == remote) return Sync.SAME
        val last = lastSha(context, project)
        val cloudMoved = remote != last
        // abrir y cerrar un proyecto lo vuelve a escribir: solo cuenta como cambio si dice algo distinto
        val phoneMoved = mine != last && !runCatching {
            val base = baseFile(context, folderName(project))
            base.isFile && sameDocument(JSONObject(base.readText(Charsets.UTF_8)), JSONObject(text))
        }.getOrDefault(false)
        return when {
            phoneMoved && cloudMoved -> Sync.BOTH
            phoneMoved -> Sync.PHONE_NEWER
            cloudMoved -> Sync.CLOUD_NEWER
            else -> Sync.SAME
        }
    }

    /** Cómo va un proyecto del celular, preguntándole a la nube en este momento. */
    suspend fun check(context: Context, project: String): Sync = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta conectar tu nube.")
        sync(context, project, tree(c)[remotePath(project)]?.sha)
    }

    // ── Subir y bajar ──

    /** Cuánto lleva una subida o bajada: qué hace y qué parte va (0 a 1). */
    private class Meter(private val total: Long, private val say: (String, Float) -> Unit, private val alive: () -> Unit) {
        private var done = 0L
        private var told = 0L
        var label = ""

        /** Que diga también cuántos megas lleva. */
        var counted = false

        /** Lo llaman varias conexiones a la vez. */
        @Synchronized
        fun move(n: Long) {
            alive()
            done += n
            if (done - told >= 256 * 1024 || done >= total) tell()
        }

        @Synchronized
        fun restart() {
            done = 0L
            tell()
        }

        @Synchronized
        fun tell() {
            told = done
            say(if (counted) "$label · ${done / 1_000_000} de ${total / 1_000_000} MB" else label, if (total <= 0) 0f else (done.toFloat() / total).coerceIn(0f, 1f))
        }
    }

    /**
     * Guarda el proyecto completo en la nube. Los archivos van primero y el documento al final: si se
     * corta a la mitad, en la nube sigue la versión anterior entera y no una a medias.
     * Si la nube tiene cambios que el celular no conoce y no se pidió [force], no toca nada.
     */
    suspend fun upload(context: Context, project: String, name: String, durationUs: Long, force: Boolean = false, onProgress: (String, Float) -> Unit = { _, _ -> }): Result = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta conectar tu nube.")
        if (!manifestFile(project).isFile) throw Refused("Ese proyecto está vacío.")
        val job = coroutineContext
        onProgress("Preparando", 0f)
        val there = tree(c)
        val root = "proyectos/${folderName(project)}"
        val path = remotePath(project)
        val state = sync(context, project, there[path]?.sha)
        if (!force && (state == Sync.CLOUD_NEWER || state == Sync.BOTH)) throw Clash()

        class Load(val from: File, val to: String, val label: String)
        val loads = ArrayList<Load>()
        val tooBig = ArrayList<String>()
        val refused = LinkedHashSet<String>()
        for (sub in listOf("fonts", "media")) {
            File(project, sub).listFiles { f -> f.isFile && !f.name.endsWith(".bajando") }?.sortedBy { it.name }?.forEach { f ->
                if (f.length() > LARGEST_FILE) tooBig += f.name else loads += Load(f, "$root/$sub/${f.name}", f.name)
            }
        }
        // las copias ligeras (H.264) que Exynos ya hizo de cada video: Exynos Web las reproduce cuando el
        // navegador no puede con el original
        runCatching { io.github.artcraftandroid.capcraft.core.playbackCopies(project) }.getOrDefault(emptyList()).forEach {
            val f = File(it.copyPath)
            if (f.isFile && f.length() <= LARGEST_FILE) loads += Load(f, "$root/media/proxy/${it.fileName}", it.fileName)
        }
        val pending = loads.filter { there[it.to]?.size != it.from.length() }
        val meter = Meter(pending.sumOf { it.from.length() }, onProgress) { job.ensureActive() }
        pending.forEachIndexed { i, l ->
            meter.label = "Subiendo archivo ${i + 1} de ${pending.size}"
            meter.tell()
            var sent = putFile(c, l.to, "Exynos: archivo ${l.from.name}", l.from, there[l.to]?.sha, meter::move)
            // 409: alguien guardó algo en la nube en ese instante; con la huella de ahora sí entra
            if (sent.code == 409) {
                Thread.sleep(1_500)
                sent = putFile(c, l.to, "Exynos: archivo ${l.from.name}", l.from, tree(c)[l.to]?.sha) {}
            }
            // un archivo que GitHub no acepta (422, 413) no detiene lo demás: la edición y la letra se guardan igual
            if (sent.code == 422 || sent.code == 413) {
                val why = runCatching { JSONObject(sent.body).optString("message") }.getOrDefault("")
                android.util.Log.w("ExynosNube", "GitHub no aceptó un archivo de ${l.from.length()} bytes: ${sent.code} $why")
                refused += l.label
            } else if (sent.code !in 200..201) {
                explain(sent, c)
            }
        }
        job.ensureActive()
        onProgress("Guardando la edición", 1f)
        // la portada, para reconocer el proyecto en la lista de la nube
        File(project, "cover.jpg").takeIf { it.isFile && it.length() > 0 }?.let { cover ->
            val bytes = cover.readBytes()
            val old = there["$root/portada.jpg"]
            if (old?.sha != blobSha(bytes)) runCatching { put(c, "$root/portada.jpg", "Exynos: portada de \"$name\"", bytes, old?.sha) }
        }
        val document = portable(project)
        val sent = put(c, path, "Exynos: subir \"$name\"", document.toByteArray(Charsets.UTF_8), there[path]?.sha)
        if (sent.code !in 200..201) explain(sent, c)
        // un pequeño archivo con lo que dice la lista: nombre, duración y cuándo se guardó
        runCatching {
            val meta = JSONObject().put("nombre", name).put("subido", System.currentTimeMillis()).put("carpeta", folderName(project)).put("duracionUs", durationUs)
            put(c, "$root/proyecto.json", "Exynos: datos de \"$name\"", meta.toString(2).toByteArray(), there["$root/proyecto.json"]?.sha)
        }
        remember(context, project, JSONObject(sent.body).getJSONObject("content").getString("sha"), document)
        Result(
            "\"$name\" ya está guardado en tu nube." +
                (if (tooBig.isEmpty()) "" else " Pesan demasiado y se quedaron solo en el celular: ${tooBig.joinToString()}.") +
                (if (refused.isEmpty()) "" else " GitHub no aceptó: ${refused.joinToString()}. Lo demás sí se guardó."),
        )
    }

    /** La nube tiene cambios que el celular no conoce: guardar encima los borraría. */
    class Clash : Exception("La nube tiene cambios más nuevos.")

    private fun put(c: Credentials, path: String, message: String, bytes: ByteArray, sha: String?): Reply {
        val body = JSONObject().put("message", message).put("branch", BRANCH).put("content", Base64.encodeToString(bytes, Base64.NO_WRAP))
        if (!sha.isNullOrEmpty()) body.put("sha", sha)
        return call(c, "PUT", path, body = body.toString())
    }

    /**
     * Trae la versión de la nube. Los archivos que faltan van primero y el documento al final, así el
     * proyecto nunca queda señalando archivos que no llegaron. Guarda una copia del documento anterior.
     */
    suspend fun download(context: Context, project: String, onProgress: (String, Float) -> Unit = { _, _ -> }): Result = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta conectar tu nube.")
        val job = coroutineContext
        onProgress("Preparando", 0f)
        val there = tree(c)
        val root = "proyectos/${folderName(project)}"
        val path = remotePath(project)
        val doc = there[path] ?: throw Refused("Ese proyecto todavía no está en tu nube. Primero guárdalo ahí.")
        val raw = call(c, "GET", path, accept = "application/vnd.github.raw+json")
        if (raw.code != 200) explain(raw, c)
        // lo que llegó tiene que ser un documento de proyecto, o no se toca nada
        val ok = runCatching { JSONObject(raw.body).let { it.has("timelines") || it.has("clips") } }.getOrDefault(false)
        if (!ok) throw Refused("Lo que hay en la nube está dañado; no cambié nada.")

        val pending = there.entries.filter { (name, item) ->
            val sub = name.removePrefix("$root/").substringBefore('/')
            val file = name.substringAfterLast('/')
            name == "$root/$sub/$file" && (sub == "fonts" || sub == "media") && File(project, "$sub/$file").let { !it.isFile || it.length() != item.size }
        }.sortedBy { it.key }
        val bytes = pending.sumOf { it.value.size }
        val free = File(project).apply { mkdirs() }.usableSpace
        if (free < bytes + 100L * 1024 * 1024) {
            throw Refused("No cabe en tu celular: faltan ${(bytes + 100L * 1024 * 1024 - free) / 1048576 + 1} MB. Libera espacio y vuelve a intentarlo.")
        }
        val meter = Meter(bytes, onProgress) { job.ensureActive() }
        meter.counted = true
        meter.label = if (pending.size == 1) "Descargando 1 archivo" else "Descargando ${pending.size} archivos"
        meter.tell()
        if (pending.isNotEmpty()) {
            val wants = pending.map { (name, item) -> Pieces.Want(name, File(project, name.removePrefix("$root/")), item.size, item.sha) }
            val parts = File(cacheFolder(context), "partes")
            // lo que alguien dejó a medias hace días ya no le sirve a nadie
            parts.listFiles()?.filter { System.currentTimeMillis() - it.lastModified() > 3 * 24 * 3600_000L }?.forEach { it.delete() }
            val addresses = Addresses(c)
            try {
                Pieces(parts, { w, stale -> addresses.of(w.path, stale) }).fetch(wants, { job.ensureActive() }, meter::move)
            } catch (_: Pieces.NoPieces) {
                // sin pedazos, como antes: uno por uno
                parts.deleteRecursively()
                meter.restart()
                pending.forEach { (name, _) ->
                    val code = getFile(c, name, File(project, name.removePrefix("$root/")), meter::move)
                    if (code != 200) explain(Reply(code, ByteArray(0)), c)
                }
            }
        }
        job.ensureActive()
        onProgress("Abriendo la edición", 1f)
        val cover = File(project, "cover.jpg")
        if (there.containsKey("$root/portada.jpg")) runCatching { getFile(c, "$root/portada.jpg", cover) {} }
        val file = manifestFile(project)
        if (file.isFile) file.copyTo(File(file.parentFile, file.name + ".antes-de-la-nube"), overwrite = true)
        val text = raw.body.replace(HERE, File(project).absolutePath)
        val tmp = File(file.parentFile, file.name + ".nube")
        tmp.writeText(text, Charsets.UTF_8)
        if (!tmp.renameTo(file)) {
            file.writeText(text, Charsets.UTF_8)
            tmp.delete()
        }
        // el editor escribe los proyectos a su manera: se guarda cómo quedará este al abrirlo, para que
        // solo verlo no parezca un cambio
        val settled = runCatching { portable(project, io.github.artcraftandroid.capcraft.core.settledDocument(project)) }.getOrDefault(raw.body)
        remember(context, project, doc.sha, settled)
        Result("Listo, ya tienes la versión de tu nube.")
    }

    // ── La lista de la nube ──

    /** Un proyecto guardado en la nube, con lo que hace falta para reconocerlo de un vistazo. */
    class RemoteProject(
        val folder: String,
        val name: String,
        val sync: Sync,
        val sizeBytes: Long,
        val durationUs: Long,
        /** Cuándo cambió por última vez en la nube; 0 si no se sabe. */
        val changedMs: Long,
        /** Su portada, ya en el celular; null si no tiene. */
        val cover: String?,
    )

    /** Donde viven los proyectos de la app (la misma carpeta que lista el motor). */
    private fun projectsRoot(context: Context) = File(context.filesDir, "projects")

    /** La carpeta local que le toca a un proyecto de la nube (la misma carpeta, para que queden enlazados). */
    fun localFolder(context: Context, folder: String): File = File(projectsRoot(context), folder)

    /** Una carpeta de la nube que se puede usar tal cual como carpeta local. */
    private fun safeFolder(folder: String) =
        folder.isNotBlank() && folder != "." && folder != ".." && folder.none { it == '/' || it == '\\' || it.isISOControl() }

    /** Los proyectos que hay en la nube, el más nuevo primero. */
    suspend fun listRemote(context: Context): List<RemoteProject> = withContext(Dispatchers.IO) {
        val c = credentials(context) ?: throw Refused("Falta conectar tu nube.")
        val there = tree(c)
        val folders = there.keys.mapNotNull { Regex("^proyectos/([^/]+)/$MANIFEST$").find(it)?.groupValues?.get(1) }.filter(::safeFolder)
        coroutineScope {
            folders.map { folder -> async { remote(context, c, folder, there) } }.awaitAll()
        }.sortedByDescending { it.changedMs }
    }

    private fun remote(context: Context, c: Credentials, folder: String, there: Map<String, Item>): RemoteProject {
        val root = "proyectos/$folder"
        val doc = there.getValue("$root/$MANIFEST")
        val facts = facts(context, c, folder, doc.sha, there["$root/proyecto.json"]?.sha)
        val local = localFolder(context, folder)
        val here = manifestFile(local.absolutePath).isFile
        val cover = there["$root/portada.jpg"]?.let { item ->
            val file = File(cacheFolder(context), "$folder-${item.sha.take(12)}.jpg")
            if (file.isFile || runCatching { getFile(c, "$root/portada.jpg", file) {} == 200 }.getOrDefault(false)) file.path else null
        }
        return RemoteProject(
            folder = folder,
            name = facts.optString("name").ifBlank { "Proyecto sin nombre" },
            sync = if (!here) Sync.ONLY_CLOUD else runCatching { sync(context, local.absolutePath, doc.sha) }.getOrDefault(Sync.BOTH),
            // las copias ligeras son para la web: el celular no las baja
            sizeBytes = there.entries.filter { it.key.startsWith("$root/") && !it.key.startsWith("$root/media/proxy/") }.sumOf { it.value.size },
            durationUs = facts.optLong("duration"),
            changedMs = facts.optLong("changed"),
            cover = File(local, "cover.jpg").takeIf { here && it.isFile }?.path ?: cover,
        )
    }

    private fun cacheFolder(context: Context) = File(context.cacheDir, "nube").apply { mkdirs() }

    /** Nombre, duración y fecha: se averiguan una vez por versión y se guardan, para que la lista abra rápido. */
    private fun facts(context: Context, c: Credentials, folder: String, docSha: String, metaSha: String?): JSONObject {
        val file = File(cacheFolder(context), "$folder.json")
        val key = "$docSha/$metaSha"
        runCatching { JSONObject(file.readText()) }.getOrNull()?.takeIf { it.optString("key") == key }?.let { return it }
        val root = "proyectos/$folder"
        val raw = "application/vnd.github.raw+json"
        val meta = if (metaSha == null) null else runCatching { JSONObject(call(c, "GET", "$root/proyecto.json", accept = raw).body) }.getOrNull()
        var name = meta?.optString("nombre").orEmpty()
        var duration = meta?.optLong("duracionUs") ?: 0L
        if (name.isBlank() || duration <= 0) {
            runCatching {
                val doc = JSONObject(call(c, "GET", "$root/$MANIFEST", accept = raw).body)
                if (name.isBlank()) name = doc.optString("name")
                if (duration <= 0) duration = durationOf(doc)
            }
        }
        val changed = runCatching {
            val last = org.json.JSONArray(ask(c, "commits?sha=$BRANCH&per_page=1&path=" + URLEncoder.encode("$root/$MANIFEST", "UTF-8")).body)
            java.time.Instant.parse(last.getJSONObject(0).getJSONObject("commit").getJSONObject("committer").getString("date")).toEpochMilli()
        }.getOrDefault(meta?.optLong("subido") ?: 0L)
        val out = JSONObject().put("key", key).put("name", name).put("duration", duration).put("changed", changed)
        // a medias por falta de señal no se guarda: la próxima vez se pregunta otra vez
        if (name.isNotBlank() && changed > 0) runCatching { file.writeText(out.toString()) }
        return out
    }

    private fun durationOf(doc: JSONObject): Long {
        val all = doc.optJSONArray("timelines") ?: return 0
        val active = doc.optString("activeTimelineId")
        val timeline = (0 until all.length()).map { all.getJSONObject(it) }.let { l -> l.firstOrNull { it.optString("id") == active } ?: l.firstOrNull() }
        val clips = timeline?.optJSONArray("clips") ?: return 0
        return ((0 until clips.length()).maxOfOrNull { i -> clips.getJSONObject(i).let { it.optDouble("start", 0.0) + it.optDouble("duration", 0.0) } } ?: 0.0).times(1_000_000).toLong()
    }

    /**
     * Trae a este aparato un proyecto que solo está en la nube, en una carpeta con el mismo nombre, para
     * que los dos queden enlazados. Devuelve la carpeta local.
     */
    suspend fun fetch(context: Context, folder: String, onProgress: (String, Float) -> Unit = { _, _ -> }): String = withContext(Dispatchers.IO) {
        if (!safeFolder(folder)) throw Refused("Ese proyecto tiene un nombre que no se puede usar.")
        val local = localFolder(context, folder)
        val existed = local.isDirectory
        local.mkdirs()
        try {
            download(context, local.absolutePath, onProgress)
        } catch (e: Throwable) {
            // si la carpeta la hice yo y no llegó nada útil, no dejo un proyecto a medias
            if (!existed && !File(local, MANIFEST).isFile) local.deleteRecursively()
            throw e
        }
        local.absolutePath
    }
}

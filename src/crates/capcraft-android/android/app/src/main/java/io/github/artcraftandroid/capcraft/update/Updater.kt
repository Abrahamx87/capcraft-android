package io.github.artcraftandroid.capcraft.update

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import java.io.File
import java.io.RandomAccessFile
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.delay
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.joinAll
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.withContext
import org.json.JSONArray

/** A release newer than the installed app. */
data class UpdateInfo(
    val versionName: String,
    /** The release's version code before the ABI digit (see app/build.gradle.kts). */
    val versionBase: Long,
    val apkUrl: String,
    val size: Long,
    val notes: String,
    /** The APK's SHA-256 as GitHub lists it, hex (null when it does not say). */
    val sha256: String? = null,
    /** A small patch from the installed version to this one, when the release has one. */
    val deltaUrl: String? = null,
    val deltaSize: Long = 0,
)

sealed interface UpdateState {
    data object Idle : UpdateState
    data class Available(val info: UpdateInfo) : UpdateState
    /** [speed] is in bytes per second (0 until it is known). */
    data class Downloading(val info: UpdateInfo, val progress: Float, val speed: Long = 0) : UpdateState
    data class Installing(val info: UpdateInfo) : UpdateState
    data class Failed(val info: UpdateInfo, val message: String) : UpdateState
}

/**
 * Updates CapCraft from inside the app: asks GitHub for the newest release, downloads its APK and
 * hands it to Android's package installer. The same signing key must sign every release.
 *
 * The download uses many connections at once, each taking a piece of the file: where a network
 * path to GitHub limits every single connection, the pieces add up. A cut download resumes where
 * it was.
 */
object Updater {
    const val REPO = "Abrahamx87/capcraft-android"
    const val ACTION_RESULT = "io.github.artcraftandroid.capcraft.UPDATE_RESULT"

    // Some networks limit every connection to GitHub's file servers on its own (one gets 40 KB/s, six
    // got 380): more connections, in smaller pieces, add up to more speed.
    private const val CONNECTIONS = 24
    private const val PIECE = 1L * 1024 * 1024

    /** The last stretch of a download is cut finer, so the last connections finish together instead of one slow piece holding it all up. */
    private const val TAIL_PIECE = 192L * 1024
    private const val TAIL_SHARE = 0.12
    private const val TRIES = 5

    private val _state = MutableStateFlow<UpdateState>(UpdateState.Idle)
    val state: StateFlow<UpdateState> = _state.asStateFlow()

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private var job: Job? = null

    private val busy = Mutex()
    private var etag: String? = null
    private var lastReleases: JSONArray? = null

    /** A version the person chose to postpone, until the app is next started. */
    @Volatile
    private var postponed: Long = -1

    /** Version codes: "0.0.5-beta" → 501, "0.1.0" → 10099, as in app/build.gradle.kts. */
    fun versionBase(name: String): Long? {
        val m = Regex("""(\d+)\.(\d+)\.(\d+)(-[0-9A-Za-z-]+?(\.(\d+))?)?""").matchEntire(name.trim().removePrefix("v"))
            ?: return null
        val (major, minor, patch) = m.groupValues.subList(1, 4).map { it.toLong() }
        val pre = if (m.groupValues[4].isEmpty()) 99L else m.groupValues[6].toLongOrNull() ?: 1L
        return ((major * 100 + minor) * 100 + patch) * 100 + pre
    }

    private fun installedBase(context: Context): Long {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        // the last digit of the version code is the ABI
        return info.longVersionCode / 10
    }

    /** The person asked: forget postponing and the cache, look again, and say whether GitHub could be asked. */
    suspend fun checkNow(context: Context): Boolean {
        postponed = -1
        etag = null
        return check(context)
    }

    /**
     * Looks for a newer release. Cheap enough to call every minute: GitHub answers 304 when nothing
     * changed. False when GitHub could not be asked (no network, busy).
     */
    suspend fun check(context: Context): Boolean {
        val s = _state.value
        if (s is UpdateState.Downloading || s is UpdateState.Installing || s is UpdateState.Failed) return true
        if (!busy.tryLock()) return true
        try {
            val app = context.applicationContext
            val releases = withContext(Dispatchers.IO) { fetchReleases() } ?: return false
            val mine = installedBase(app)
            val mineName = app.packageManager.getPackageInfo(app.packageName, 0).versionName.orEmpty()
            var best: UpdateInfo? = null
            for (i in 0 until releases.length()) {
                val r = releases.getJSONObject(i)
                if (r.optBoolean("draft")) continue
                val name = r.optString("tag_name")
                val base = versionBase(name) ?: continue
                if (base <= mine || (best != null && base <= best.versionBase)) continue
                val assets = r.optJSONArray("assets") ?: continue
                var apk: org.json.JSONObject? = null
                for (j in 0 until assets.length()) {
                    val a = assets.getJSONObject(j)
                    if (a.optString("name").endsWith(".apk")) { apk = a; break }
                }
                apk ?: continue
                val newName = name.removePrefix("v")
                // capcraft-android-<installed>-to-<new>.delta, made by the release workflow
                var delta: org.json.JSONObject? = null
                for (j in 0 until assets.length()) {
                    val a = assets.getJSONObject(j)
                    if (a.optString("name") == "capcraft-android-$mineName-to-$newName.delta") { delta = a; break }
                }
                best = UpdateInfo(
                    versionName = newName,
                    versionBase = base,
                    apkUrl = apk.getString("browser_download_url"),
                    size = apk.optLong("size"),
                    notes = cleanNotes(r.optString("body")),
                    sha256 = apk.optString("digest").removePrefix("sha256:").takeIf { it.length == 64 },
                    deltaUrl = delta?.optString("browser_download_url")?.takeIf { it.isNotEmpty() },
                    deltaSize = delta?.optLong("size") ?: 0,
                )
            }
            val cur = _state.value
            when {
                cur is UpdateState.Downloading || cur is UpdateState.Installing || cur is UpdateState.Failed -> {}
                best == null -> if (cur is UpdateState.Available) _state.value = UpdateState.Idle
                best.versionBase == postponed -> {}
                cur is UpdateState.Available && cur.info.versionBase == best.versionBase -> {}
                else -> _state.value = UpdateState.Available(best)
            }
            return true
        } catch (_: Exception) {
            // no network, GitHub busy: try again at the next check
            return false
        } finally {
            busy.unlock()
        }
    }

    private fun fetchReleases(): JSONArray? {
        val c = URL("https://api.github.com/repos/$REPO/releases?per_page=10").openConnection() as HttpURLConnection
        try {
            c.connectTimeout = 10_000
            c.readTimeout = 15_000
            c.setRequestProperty("Accept", "application/vnd.github+json")
            c.setRequestProperty("User-Agent", "CapCraft-updater")
            etag?.let { c.setRequestProperty("If-None-Match", it) }
            return when (c.responseCode) {
                304 -> lastReleases
                200 -> {
                    val body = c.inputStream.bufferedReader().use { it.readText() }
                    etag = c.getHeaderField("ETag")
                    JSONArray(body).also { lastReleases = it }
                }
                else -> null
            }
        } finally {
            c.disconnect()
        }
    }

    /** GitHub's empty "What's Changed" heading is not news; headings lose their #. */
    private fun cleanNotes(body: String): String {
        val lines = body.lines().map { it.trim().trimStart('#').trim() }
            .filter { it.isNotEmpty() && !it.equals("What's Changed", true) && !it.startsWith("**Full Changelog**") }
        return lines.joinToString("\n").take(600)
    }

    /** Not now: the box goes away until the app is next started. */
    fun postpone() {
        val s = _state.value
        if (s is UpdateState.Available) {
            postponed = s.info.versionBase
            _state.value = UpdateState.Idle
        }
    }

    /** Stops a download. What was downloaded stays, so the next try goes on from there. */
    fun cancel() {
        val s = _state.value
        job?.cancel()
        if (s is UpdateState.Downloading) _state.value = UpdateState.Available(s.info)
    }

    /** Downloads the APK and installs it. Goes on while the app is open, whatever screen is showing. */
    fun install(context: Context) {
        val info = when (val s = _state.value) {
            is UpdateState.Available -> s.info
            is UpdateState.Failed -> s.info
            else -> return
        }
        if (job?.isActive == true) return
        val app = context.applicationContext
        job = scope.launch {
            try {
                _state.value = UpdateState.Downloading(info, 0f)
                val file = viaPatch(app, info) ?: download(app, info)
                _state.value = UpdateState.Installing(info)
                withContext(Dispatchers.IO) { commit(app, file) }
            } catch (e: CancellationException) {
                if (_state.value is UpdateState.Downloading) _state.value = UpdateState.Available(info)
                throw e
            } catch (e: Exception) {
                _state.value = UpdateState.Failed(info, e.message ?: "No se pudo actualizar.")
            }
        }
    }

    private class RangesNotSupported : Exception()

    /**
     * The new APK rebuilt from the installed one and the release's small patch: a few hundred KB
     * on the network instead of the whole APK. Null when there is no patch or anything about it
     * fails; the whole APK is downloaded then.
     */
    private suspend fun viaPatch(context: Context, info: UpdateInfo): File? {
        val url = info.deltaUrl ?: return null
        return try {
            val dir = File(context.cacheDir, "updates").apply { mkdirs() }
            val apkName = "capcraft-${info.versionName}.apk"
            dir.listFiles()?.filter { !it.name.startsWith(apkName) }?.forEach { it.delete() }
            val out = File(dir, apkName)
            out.delete()
            val patch = fetchFile(dir, "$apkName.delta", url, info.deltaSize, info)
            withContext(Dispatchers.IO) {
                val header = DeltaPatch.readHeader(patch)
                val made = header.newSha256.joinToString("") { "%02x".format(it) }
                // the patch must make the APK GitHub lists, not just some APK
                if (info.sha256 != null && !info.sha256.equals(made, ignoreCase = true)) {
                    throw java.io.IOException("the patch does not make the released APK")
                }
                DeltaPatch.apply(File(context.applicationInfo.sourceDir), patch, out)
            }
            patch.delete()
            out
        } catch (e: CancellationException) {
            throw e
        } catch (_: Exception) {
            null
        }
    }

    private suspend fun fetchFile(dir: File, name: String, url: String, size: Long, info: UpdateInfo): File =
        try {
            if (size <= 0) throw RangesNotSupported()
            downloadInPieces(dir, name, url, size, info)
        } catch (_: RangesNotSupported) {
            File(dir, "$name.part").delete()
            File(dir, "$name.done").delete()
            val whole = File(dir, name)
            whole.delete()
            downloadWhole(whole, url, size, info)
        }

    private suspend fun download(context: Context, info: UpdateInfo): File {
        val dir = File(context.cacheDir, "updates").apply { mkdirs() }
        val name = "capcraft-${info.versionName}.apk"
        // anything left from another version goes; this version's partial download stays
        dir.listFiles()?.filter { !it.name.startsWith(name) }?.forEach { it.delete() }
        val finished = File(dir, name)
        if (info.size > 0 && finished.isFile && finished.length() == info.size) return finished
        finished.delete()
        return fetchFile(dir, name, info.apkUrl, info.size, info)
    }

    private suspend fun downloadInPieces(dir: File, name: String, url: String, total: Long, info: UpdateInfo): File = coroutineScope {
        val part = File(dir, "$name.part")
        val doneFile = File(dir, "$name.done")
        // big pieces first, then small ones for the last stretch
        val bodyEnd = (total * (1 - TAIL_SHARE)).toLong() / PIECE * PIECE
        val starts = ArrayList<Long>()
        var at = 0L
        while (at < total) {
            starts.add(at)
            at += if (at < bodyEnd) PIECE else TAIL_PIECE
        }
        val count = starts.size
        fun startOf(i: Int) = starts[i]
        fun sizeOf(i: Int) = minOf(if (starts[i] < bodyEnd) PIECE else TAIL_PIECE, total - starts[i])

        // pieces already downloaded by an earlier try
        val done = ConcurrentHashMap.newKeySet<Int>()
        if (part.isFile && part.length() == total && doneFile.isFile) {
            doneFile.readLines().mapNotNull { it.trim().toIntOrNull() }.filter { it in 0 until count }.forEach { done.add(it) }
        } else {
            part.delete()
            doneFile.delete()
            RandomAccessFile(part, "rw").use { it.setLength(total) }
        }
        val fetched = AtomicLong(done.sumOf { sizeOf(it) })
        val next = AtomicInteger(0)
        val noteDone = Any()

        val ticker = launch {
            var last = fetched.get()
            var lastTime = System.nanoTime()
            var speed = 0.0
            while (isActive) {
                delay(500)
                val now = fetched.get()
                val t = System.nanoTime()
                val instant = (now - last) * 1e9 / (t - lastTime)
                speed = if (speed == 0.0) instant else speed * 0.6 + instant * 0.4
                last = now
                lastTime = t
                _state.value = UpdateState.Downloading(info, (now.toFloat() / total).coerceIn(0f, 1f), speed.toLong())
            }
        }

        val workers = (1..CONNECTIONS).map {
            launch(Dispatchers.IO) {
                while (true) {
                    val i = next.getAndIncrement()
                    if (i >= count) break
                    if (i in done) continue
                    fetchPiece(url, part, startOf(i), sizeOf(i), fetched)
                    synchronized(noteDone) {
                        done.add(i)
                        doneFile.appendText("$i\n")
                    }
                }
            }
        }
        workers.joinAll()
        ticker.cancel()

        if (done.size != count) error("La descarga quedó incompleta. Intenta de nuevo.")
        val finished = File(dir, name)
        if (!part.renameTo(finished)) error("No se pudo guardar la descarga.")
        doneFile.delete()
        finished
    }

    /** One piece of the file, with retries; what a failed try had added to [fetched] is taken back. */
    private suspend fun fetchPiece(url: String, part: File, start: Long, length: Long, fetched: AtomicLong) {
        var attempt = 0
        while (true) {
            var written = 0L
            try {
                val c = URL(url).openConnection() as HttpURLConnection
                try {
                    c.connectTimeout = 15_000
                    c.readTimeout = 20_000
                    c.setRequestProperty("User-Agent", "CapCraft-updater")
                    c.setRequestProperty("Accept-Encoding", "identity")
                    c.setRequestProperty("Range", "bytes=$start-${start + length - 1}")
                    when (c.responseCode) {
                        206 -> {}
                        200 -> throw RangesNotSupported()
                        else -> error("GitHub respondió ${c.responseCode}")
                    }
                    RandomAccessFile(part, "rw").use { file ->
                        file.seek(start)
                        c.inputStream.use { input ->
                            val buf = ByteArray(64 * 1024)
                            while (written < length) {
                                currentCoroutineContext().ensureActive()
                                val n = input.read(buf, 0, minOf(buf.size.toLong(), length - written).toInt())
                                if (n < 0) break
                                file.write(buf, 0, n)
                                written += n
                                fetched.addAndGet(n.toLong())
                            }
                        }
                    }
                } finally {
                    c.disconnect()
                }
                if (written != length) error("Descarga incompleta")
                return
            } catch (e: CancellationException) {
                throw e
            } catch (e: RangesNotSupported) {
                throw e
            } catch (e: Exception) {
                fetched.addAndGet(-written)
                if (++attempt >= TRIES) throw e
                delay(700L * attempt)
            }
        }
    }

    /** A server that ignores Range gets one plain download. */
    private suspend fun downloadWhole(out: File, url: String, size: Long, info: UpdateInfo): File = withContext(Dispatchers.IO) {
        val c = URL(url).openConnection() as HttpURLConnection
        try {
            c.connectTimeout = 15_000
            c.readTimeout = 30_000
            c.setRequestProperty("User-Agent", "CapCraft-updater")
            if (c.responseCode != 200) error("GitHub respondió ${c.responseCode}")
            val total = c.contentLengthLong.takeIf { it > 0 } ?: size
            var done = 0L
            var shown = -1
            c.inputStream.use { input ->
                out.outputStream().use { output ->
                    val buf = ByteArray(64 * 1024)
                    while (true) {
                        currentCoroutineContext().ensureActive()
                        val n = input.read(buf)
                        if (n < 0) break
                        output.write(buf, 0, n)
                        done += n
                        if (total > 0) {
                            val pct = (done * 100 / total).toInt()
                            if (pct != shown) {
                                shown = pct
                                _state.value = UpdateState.Downloading(info, pct / 100f)
                            }
                        }
                    }
                }
            }
            if (total > 0 && done != total) error("La descarga quedó incompleta. Intenta de nuevo.")
        } finally {
            c.disconnect()
        }
        out
    }

    private fun commit(context: Context, apk: File) {
        val installer = context.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(context.packageName)
        if (Build.VERSION.SDK_INT >= 31) {
            // after the first update (CapCraft is then the installer of record) Android applies it without asking again
            params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        }
        val id = installer.createSession(params)
        installer.openSession(id).use { session ->
            apk.inputStream().use { input ->
                session.openWrite("capcraft.apk", 0, apk.length()).use { output ->
                    input.copyTo(output)
                    session.fsync(output)
                }
            }
            val intent = Intent(context, InstallResultReceiver::class.java).setAction(ACTION_RESULT)
            val pending = PendingIntent.getBroadcast(
                context, id, intent, PendingIntent.FLAG_MUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            session.commit(pending.intentSender)
        }
    }

    internal fun failed(message: String) {
        val info = when (val s = _state.value) {
            is UpdateState.Installing -> s.info
            is UpdateState.Downloading -> s.info
            is UpdateState.Failed -> s.info
            is UpdateState.Available -> s.info
            else -> return
        }
        _state.value = UpdateState.Failed(info, message)
    }

    internal fun dismissFailure() {
        if (_state.value is UpdateState.Failed) _state.value = UpdateState.Idle
    }
}

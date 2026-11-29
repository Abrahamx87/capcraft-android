package io.github.artcraftandroid.capcraft.update

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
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
)

sealed interface UpdateState {
    data object Idle : UpdateState
    data class Available(val info: UpdateInfo) : UpdateState
    data class Downloading(val info: UpdateInfo, val progress: Float) : UpdateState
    data class Installing(val info: UpdateInfo) : UpdateState
    data class Failed(val info: UpdateInfo, val message: String) : UpdateState
}

/**
 * Updates CapCraft from inside the app: asks GitHub for the newest release, downloads its APK and
 * hands it to Android's package installer. The same signing key must sign every release.
 */
object Updater {
    const val REPO = "Abrahamx87/capcraft-android"
    const val ACTION_RESULT = "io.github.artcraftandroid.capcraft.UPDATE_RESULT"

    private val _state = MutableStateFlow<UpdateState>(UpdateState.Idle)
    val state: StateFlow<UpdateState> = _state.asStateFlow()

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

    /** Looks for a newer release. Cheap enough to call every minute: GitHub answers 304 when nothing changed. */
    suspend fun check(context: Context) {
        val s = _state.value
        if (s is UpdateState.Downloading || s is UpdateState.Installing) return
        if (!busy.tryLock()) return
        try {
            val app = context.applicationContext
            val releases = withContext(Dispatchers.IO) { fetchReleases() } ?: return
            val mine = installedBase(app)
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
                best = UpdateInfo(
                    versionName = name.removePrefix("v"),
                    versionBase = base,
                    apkUrl = apk.getString("browser_download_url"),
                    size = apk.optLong("size"),
                    notes = cleanNotes(r.optString("body")),
                )
            }
            val cur = _state.value
            when {
                best == null -> if (cur is UpdateState.Available) _state.value = UpdateState.Idle
                best.versionBase == postponed -> {}
                cur is UpdateState.Available && cur.info.versionBase == best.versionBase -> {}
                else -> _state.value = UpdateState.Available(best)
            }
        } catch (_: Exception) {
            // no network, GitHub busy: try again at the next check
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

    /** Downloads the APK and installs it. */
    suspend fun install(context: Context) {
        val info = when (val s = _state.value) {
            is UpdateState.Available -> s.info
            is UpdateState.Failed -> s.info
            else -> return
        }
        val app = context.applicationContext
        try {
            _state.value = UpdateState.Downloading(info, 0f)
            val file = withContext(Dispatchers.IO) { download(app, info) }
            _state.value = UpdateState.Installing(info)
            withContext(Dispatchers.IO) { commit(app, file) }
        } catch (e: Exception) {
            _state.value = UpdateState.Failed(info, e.message ?: "No se pudo actualizar.")
        }
    }

    private fun download(context: Context, info: UpdateInfo): File {
        val dir = File(context.cacheDir, "updates").apply { mkdirs() }
        dir.listFiles()?.forEach { it.delete() }
        val out = File(dir, "capcraft-${info.versionName}.apk")
        val c = URL(info.apkUrl).openConnection() as HttpURLConnection
        try {
            c.connectTimeout = 15_000
            c.readTimeout = 30_000
            c.setRequestProperty("User-Agent", "CapCraft-updater")
            if (c.responseCode != 200) error("GitHub respondió ${c.responseCode}")
            val total = c.contentLengthLong.takeIf { it > 0 } ?: info.size
            var done = 0L
            var shown = -1
            c.inputStream.use { input ->
                out.outputStream().use { output ->
                    val buf = ByteArray(64 * 1024)
                    while (true) {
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
        return out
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

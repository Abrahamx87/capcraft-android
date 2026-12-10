package io.github.artcraftandroid.capcraft.engine

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.app.Application
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.StatFs
import android.view.PixelCopy
import androidx.core.content.FileProvider
import com.google.firebase.crashlytics.FirebaseCrashlytics
import java.io.File
import org.json.JSONObject
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlin.coroutines.resume

/**
 * What it takes to find out why the app misbehaved without being there: each crash the app itself
 * catches is written to a file, the system's own record of how earlier runs ended (crashes in the
 * engine, "not responding", killed for memory) is read, and all of it goes with the phone's state
 * and the recent log into one report the person can send on. Nothing leaves the phone by itself:
 * the report is only made when asked, and shared where the person chooses.
 */
@android.annotation.SuppressLint("NewApi")
object Diagnostics {
    private const val PREFS = "diagnostics"
    private const val SEEN = "seen"
    private const val KEEP = 5

    /** How far back an unseen problem is worth bringing up. */
    private val RECENT_MS = TimeUnit.DAYS.toMillis(3)

    private fun crashes(context: Context) = File(context.filesDir, "crashes")

    private const val REPORTS_FILE = "reports"
    private const val AUTO = "auto_reports"

    /** Crash reports go to the app's Firebase project on their own unless the person turns this off. */
    fun autoReports(context: Context): Boolean =
        context.getSharedPreferences(REPORTS_FILE, Context.MODE_PRIVATE).getBoolean(AUTO, true)

    fun setAutoReports(context: Context, on: Boolean) {
        context.getSharedPreferences(REPORTS_FILE, Context.MODE_PRIVATE).edit().putBoolean(AUTO, on).apply()
        apply(context)
    }

    /** Collection starts switched off in the manifest; this turns it on only when the person allows it. */
    fun apply(context: Context) {
        runCatching {
            val crashlytics = FirebaseCrashlytics.getInstance()
            crashlytics.setCrashlyticsCollectionEnabled(autoReports(context))
            if (autoReports(context)) crashlytics.setCustomKey("build", versionLabel(context))
        }
    }

    private fun versionLabel(context: Context): String = runCatching {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        "${info.versionName} (${androidx.core.content.pm.PackageInfoCompat.getLongVersionCode(info)})"
    }.getOrDefault("?")

    /** A harmless error sent on purpose, to see in the console that reports arrive. */
    fun sendTest(context: Context): Boolean {
        if (!autoReports(context)) return false
        return runCatching {
            val crashlytics = FirebaseCrashlytics.getInstance()
            crashlytics.log("Error de prueba enviado desde Ayuda y diagnóstico")
            crashlytics.recordException(IllegalStateException("Error de prueba (no es un fallo real)"))
            crashlytics.sendUnsentReports()
        }.isSuccess
    }

    private fun stamp(ms: Long) = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date(ms))

    /** Called once, as the app starts: from now on an error that would close the app is written down first. */
    fun install(app: Application) {
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            runCatching { write(app, thread, error) }
            previous?.uncaughtException(thread, error)
        }
    }

    private fun write(context: Context, thread: Thread, error: Throwable) {
        val dir = crashes(context).apply { mkdirs() }
        val now = System.currentTimeMillis()
        val job = Jobs.active?.let { "${it.kind} ${(it.shown * 100).toInt()} %" } ?: "ninguna"
        // the same context goes with the report that Crashlytics sends
        runCatching {
            FirebaseCrashlytics.getInstance().apply {
                setCustomKey("tarea_larga", job)
                setCustomKey("app_al_frente", Jobs.appInFront)
            }
        }
        File(dir, "crash-$now.txt").writeText(
            buildString {
                appendLine("Hora: ${stamp(now)}")
                appendLine("Hilo: ${thread.name}")
                appendLine("App al frente: ${Jobs.appInFront}")
                appendLine("Tarea larga en curso: $job")
                appendLine()
                append(android.util.Log.getStackTraceString(error))
            },
        )
        // the newest few are kept
        dir.listFiles().orEmpty().sortedByDescending { it.name }.drop(KEEP).forEach { it.delete() }
    }

    private fun savedCrashes(context: Context): List<File> =
        crashes(context).listFiles().orEmpty().filter { it.name.startsWith("crash-") }.sortedByDescending { it.name }

    private fun savedAt(file: File): Long = file.name.removePrefix("crash-").removeSuffix(".txt").toLongOrNull() ?: file.lastModified()

    /** How the system says earlier runs of the app ended (Android 11 and later), newest first. */
    private fun exits(context: Context): List<ApplicationExitInfo> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
        return runCatching {
            context.getSystemService(ActivityManager::class.java).getHistoricalProcessExitReasons(context.packageName, 0, 8)
        }.getOrDefault(emptyList())
    }

    /** The system's reasons that mean something went wrong, not that the person or the system chose to end the app. */
    private fun problem(info: ApplicationExitInfo): Boolean = when (info.reason) {
        ApplicationExitInfo.REASON_CRASH, ApplicationExitInfo.REASON_CRASH_NATIVE,
        ApplicationExitInfo.REASON_ANR, ApplicationExitInfo.REASON_INITIALIZATION_FAILURE,
        -> true
        // killed for memory while the person was using it, not while it sat in the background
        ApplicationExitInfo.REASON_LOW_MEMORY -> info.importance <= ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND_SERVICE
        else -> false
    }

    private fun reasonName(reason: Int): String = when (reason) {
        ApplicationExitInfo.REASON_CRASH -> "error de la app"
        ApplicationExitInfo.REASON_CRASH_NATIVE -> "fallo del motor (nativo)"
        ApplicationExitInfo.REASON_ANR -> "la app dejó de responder"
        ApplicationExitInfo.REASON_LOW_MEMORY -> "sin memoria"
        ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "falló al iniciar"
        ApplicationExitInfo.REASON_SIGNALED -> "terminada por señal"
        ApplicationExitInfo.REASON_EXIT_SELF -> "salió por sí misma"
        ApplicationExitInfo.REASON_USER_REQUESTED -> "cerrada por el usuario"
        ApplicationExitInfo.REASON_USER_STOPPED -> "detenida por el usuario"
        ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "uso excesivo de recursos"
        ApplicationExitInfo.REASON_PERMISSION_CHANGE -> "cambio de permisos"
        ApplicationExitInfo.REASON_DEPENDENCY_DIED -> "murió una dependencia"
        ApplicationExitInfo.REASON_PACKAGE_UPDATED -> "actualización"
        else -> "otra (${reason})"
    }

    /**
     * A line about the newest problem the person has not been told of: the app closed on its own
     * since they last looked, or null. Looked up off the main thread.
     */
    fun pendingProblem(context: Context): String? {
        val seen = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getLong(SEEN, 0L)
        val limit = maxOf(seen, System.currentTimeMillis() - RECENT_MS)
        val crash = savedCrashes(context).firstOrNull()?.takeIf { savedAt(it) > limit }
        val exit = exits(context).firstOrNull { problem(it) && it.timestamp > limit }
        val at = maxOf(crash?.let(::savedAt) ?: 0L, exit?.timestamp ?: 0L)
        if (at == 0L) return null
        val what = exit?.takeIf { it.timestamp == at }?.let { reasonName(it.reason) } ?: "error de la app"
        return "${stamp(at).substring(0, 16)} · $what"
    }

    /** The person has been told of everything so far. */
    fun markSeen(context: Context) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putLong(SEEN, System.currentTimeMillis()).apply()
    }

    private fun sizeOf(file: File): Long = if (file.isDirectory) file.listFiles().orEmpty().sumOf { sizeOf(it) } else file.length()

    private fun gb(bytes: Long) = "%.1f GB".format(Locale.US, bytes / 1_073_741_824.0)

    private fun mb(bytes: Long) = "${bytes / 1_048_576} MB"

    /** The facts a diagnosis starts from, as label and value: what the Help page lists. Off the main thread. */
    fun facts(context: Context): List<Pair<String, String>> {
        val info = runCatching { context.packageManager.getPackageInfo(context.packageName, 0) }.getOrNull()
        val code = info?.let { androidx.core.content.pm.PackageInfoCompat.getLongVersionCode(it) }
        val memory = ActivityManager.MemoryInfo().also { context.getSystemService(ActivityManager::class.java).getMemoryInfo(it) }
        val disk = StatFs(context.filesDir.absolutePath)
        val projects = File(context.filesDir, "projects").listFiles().orEmpty()
        val cache = context.cacheDir.listFiles().orEmpty().filter { it.name != "exports" }.sumOf { sizeOf(it) } +
            projects.sumOf { sizeOf(File(it, "cache")) }
        val proxies = projects.sumOf { File(it, "cache/proxy").listFiles { f -> f.name.endsWith(".mp4") && !f.name.contains(".part.") }?.size ?: 0 }
        val thermal = if (Build.VERSION.SDK_INT >= 29) {
            when (context.getSystemService(PowerManager::class.java).currentThermalStatus) {
                PowerManager.THERMAL_STATUS_NONE -> "normal"
                PowerManager.THERMAL_STATUS_LIGHT -> "tibio"
                PowerManager.THERMAL_STATUS_MODERATE -> "caliente"
                else -> "muy caliente"
            }
        } else {
            "?"
        }
        val last = pendingOrLast(context)
        return listOf(
            "Versión" to "${info?.versionName ?: "?"} ($code)",
            "Teléfono" to "${Build.MANUFACTURER} ${Build.MODEL}",
            "Android" to "${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
            "Memoria libre" to "${mb(memory.availMem)} de ${mb(memory.totalMem)}",
            "Espacio libre" to "${gb(disk.availableBytes)} de ${gb(disk.totalBytes)}",
            "Proyectos" to projects.size.toString(),
            "Caché (se puede borrar)" to mb(cache),
            "Copias ligeras (proxies)" to proxies.toString(),
            "Temperatura" to thermal,
            "Último cierre inesperado" to (last ?: "Ninguno"),
        )
    }

    /** The newest problem on record, told or not. */
    private fun pendingOrLast(context: Context): String? {
        val crash = savedCrashes(context).firstOrNull()
        val exit = exits(context).firstOrNull { problem(it) }
        val at = maxOf(crash?.let(::savedAt) ?: 0L, exit?.timestamp ?: 0L)
        if (at == 0L) return null
        val what = exit?.takeIf { it.timestamp == at }?.let { reasonName(it.reason) } ?: "error de la app"
        return "${stamp(at).substring(0, 16)} · $what"
    }

    /** Lines the phone's video decoder and window system write by the hundred a second: they drowned the log. */
    private val NOISE = Regex(
        "Codec2Buffer|AidlBufferPool|CCodec|MediaCodec|Codec2Client|VRI\\[|View    :|Insets|BLASTBuffer|HWUI|InputTransport|" +
            "ImeTracker|ImeFocus|InputMethod|WindowOnBackDispatcher|Surface |SurfaceComposer|BufferQueue|perf_hint|Kumiho|BBA2|" +
            "Choreographer|Bundle|InteractionJank|FirebaseSessions",
    )

    /** The app's own recent log lines (the phone shows an app only its own), without the noise. */
    private fun log(lines: Int): String = runCatching {
        val process = ProcessBuilder("logcat", "-d", "-v", "threadtime", "-t", "6000").redirectErrorStream(true).start()
        val text = process.inputStream.bufferedReader().readLines().filterNot { NOISE.containsMatchIn(it) }.takeLast(lines).joinToString("\n")
        process.waitFor(2, TimeUnit.SECONDS)
        text.takeLast(60_000)
    }.getOrDefault("(no se pudo leer el registro)")

    /** The engine's own log file: what its GPU and decoders complained about, which logcat does not always hold. */
    private fun engineWarnings(context: Context): String = runCatching {
        val newest = java.io.File(context.filesDir, "engine/logs").listFiles { f -> f.name.endsWith(".log") }
            ?.maxByOrNull { it.lastModified() } ?: return@runCatching ""
        val mark = Regex("WARN|ERROR|refused|lost|failed|transition|proxy|playback copies", RegexOption.IGNORE_CASE)
        newest.readLines().filter { mark.containsMatchIn(it) }.takeLast(60).joinToString("\n") { it.take(300) }
    }.getOrDefault("")

    private val perf = java.util.ArrayDeque<String>()

    /** One line about how the preview is doing, kept for the report whatever the log holds by then. */
    fun note(line: String) {
        synchronized(perf) {
            perf.addLast("${SimpleDateFormat("HH:mm:ss.SSS", Locale.US).format(Date())} $line")
            while (perf.size > 80) perf.removeFirst()
        }
    }

    /** The whole report as text: facts, how earlier runs ended, crashes written down, recent log. Off the main thread. */
    fun report(context: Context, note: String? = null): String = buildString {
        appendLine("=== Reporte de CapCraft ===")
        appendLine("Hecho: ${stamp(System.currentTimeMillis())}")
        if (!note.isNullOrBlank()) appendLine("Nota: $note")
        appendLine()
        appendLine("--- Estado ---")
        facts(context).forEach { (k, v) -> appendLine("$k: $v") }
        val job = Jobs.active
        appendLine("Tarea larga en curso: ${if (job == null) "ninguna" else "${job.kind} ${(job.shown * 100).toInt()} % (${job.label})"}")
        appendLine("App al frente: ${Jobs.appInFront}")
        val power = context.getSystemService(PowerManager::class.java)
        appendLine("Ahorro de batería: ${power.isPowerSaveMode}")
        appendLine()

        val past = exits(context)
        if (past.isNotEmpty()) {
            appendLine("--- Cómo terminaron las últimas ejecuciones (más reciente primero) ---")
            past.forEach { e ->
                appendLine("${stamp(e.timestamp)} · ${reasonName(e.reason)} · ${e.description ?: ""} · prioridad ${e.importance} · memoria ${mb(e.rss)}")
            }
            // a "not responding" comes with where each thread was stuck
            past.firstOrNull { it.reason == ApplicationExitInfo.REASON_ANR }?.let { anr ->
                runCatching { anr.traceInputStream?.bufferedReader()?.readText()?.take(6000) }.getOrNull()?.let {
                    appendLine()
                    appendLine("--- Dónde se atoró (ANR) ---")
                    appendLine(it)
                }
            }
            appendLine()
        }

        val saved = savedCrashes(context).take(3)
        if (saved.isNotEmpty()) {
            appendLine("--- Errores guardados ---")
            saved.forEach { f ->
                appendLine("# ${f.name}")
                appendLine(f.readLines().take(70).joinToString("\n"))
                appendLine()
            }
        }

        val speed = synchronized(perf) { perf.toList() }
        if (speed.isNotEmpty()) {
            appendLine("--- Rendimiento de la vista previa (lo más reciente al final) ---")
            speed.forEach { appendLine(it) }
            appendLine()
        }

        val engine = engineWarnings(context)
        if (engine.isNotBlank()) {
            appendLine("--- Avisos y errores del motor (GPU, transiciones, copias ligeras) ---")
            appendLine(engine)
            appendLine()
        }

        appendLine("--- Archivos de los proyectos (los 6 más recientes) ---")
        appendLine(projectFiles(context))
        appendLine()

        appendLine("--- Registro reciente ---")
        append(log(400))
    }

    /**
     * For each recent project: the files its document names (is each there, and how big), and what its
     * media folder holds, to tell a file that is gone from one the engine cannot open.
     */
    private fun projectFiles(context: Context): String = runCatching {
        val folders = File(context.filesDir, "projects").listFiles { f -> f.isDirectory }.orEmpty()
            .sortedByDescending { File(it, "concat.json").lastModified() }.take(6)
        buildString {
            for (folder in folders) {
                val doc = runCatching { JSONObject(File(folder, "concat.json").readText()) }.getOrNull()
                appendLine("# ${folder.name} · ${doc?.optString("name").orEmpty()} · documento ${stamp(File(folder, "concat.json").lastModified())}")
                val bin = doc?.optJSONArray("media")
                for (i in 0 until (bin?.length() ?: 0)) {
                    val item = bin?.optJSONObject(i) ?: continue
                    val path = item.optString("path")
                    val file = File(path)
                    val state = if (file.exists()) "está, ${file.length()} bytes" else "NO ESTÁ"
                    appendLine("  ${item.optString("name")} → ${path.removePrefix(context.filesDir.path)} · $state")
                }
                val held = File(folder, "media").listFiles().orEmpty()
                appendLine("  carpeta media: ${if (held.isEmpty()) "vacía o no existe" else held.joinToString { "${it.name} (${it.length()})" }}")
            }
        }
    }.getOrElse { "no se pudo leer: ${it.message}" }

    /** Copies the report to the clipboard, to paste where it is wanted. */
    fun copy(context: Context, text: String) {
        context.getSystemService(ClipboardManager::class.java).setPrimaryClip(ClipData.newPlainText("Reporte de CapCraft", text))
    }

    /** The window as it looks now, or null when the phone will not say. Main thread. */
    suspend fun capture(activity: android.app.Activity): Bitmap? = suspendCancellableCoroutine { cont ->
        val view = activity.window.decorView
        if (view.width == 0 || view.height == 0) {
            cont.resume(null)
            return@suspendCancellableCoroutine
        }
        val bitmap = Bitmap.createBitmap(view.width, view.height, Bitmap.Config.ARGB_8888)
        runCatching {
            PixelCopy.request(activity.window, bitmap, { result -> if (cont.isActive) cont.resume(if (result == PixelCopy.SUCCESS) bitmap else null) }, Handler(Looper.getMainLooper()))
        }.onFailure { if (cont.isActive) cont.resume(null) }
    }

    /**
     * Makes the report (with [screenshot] when there is one) and opens the phone's share sheet, so
     * it goes by whatever the person likes: a chat, mail, a file. Nothing is sent from here.
     */
    suspend fun share(context: Context, screenshot: Bitmap?, note: String? = null) {
        val files = withContext(Dispatchers.IO) {
            val dir = File(context.cacheDir, "exports").apply { mkdirs() }
            val name = SimpleDateFormat("yyyyMMdd_HHmmss", Locale.US).format(Date())
            val out = mutableListOf(File(dir, "reporte-capcraft-$name.txt").apply { writeText(report(context, note)) })
            if (screenshot != null) {
                out += File(dir, "captura-capcraft-$name.png").also { f -> FileOutputStream(f).use { screenshot.compress(Bitmap.CompressFormat.PNG, 90, it) } }
            }
            out
        }
        val uris = ArrayList<Uri>(files.map { FileProvider.getUriForFile(context, "${context.packageName}.files", it) })
        val send = Intent(Intent.ACTION_SEND_MULTIPLE).setType("*/*")
            .putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
            .putExtra(Intent.EXTRA_SUBJECT, "Reporte de CapCraft")
            .putExtra(Intent.EXTRA_TEXT, "Reporte de CapCraft: datos técnicos y registro reciente" + if (screenshot != null) ", con captura." else ".")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        runCatching { context.startActivity(Intent.createChooser(send, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
    }
}

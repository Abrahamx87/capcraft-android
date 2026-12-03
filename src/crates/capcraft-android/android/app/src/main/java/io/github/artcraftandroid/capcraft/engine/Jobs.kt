package io.github.artcraftandroid.capcraft.engine

import android.app.Application
import android.os.SystemClock
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

/**
 * The one long job the engine is running for the person (captions, a model download, voice
 * isolation) and how far along it is, kept apart from any sheet so it goes on when the sheet is
 * closed or the app is put away. While it runs a foreground service keeps the app alive and shows
 * its progress in a notification; when it ends and the app is not in front, another says so.
 *
 * The engine reports in steps (a model's download chunk, a minute of sound cleaned), which looks
 * like 0, then 8, then 16. [Running.shown] is what to draw instead: it moves on between the reports
 * at the pace the last ones had, never past where the next is expected, never backwards, and
 * [Running.etaSeconds] is the time left that pace gives.
 */
object Jobs {
    /** A job in progress. Its numbers are read by the screens, so they are Compose state. */
    class Running internal constructor(val kind: String, val title: String, internal val onCancel: () -> Unit) {
        /** What it is doing now, in English like the app's other texts (they are translated when drawn). */
        var label by mutableStateOf("")
            internal set

        /** How far along to draw it, 0 to 1: the engine's last report moved on by the pace so far. */
        var shown by mutableFloatStateOf(0f)
            internal set

        /** About how many seconds are left, once enough has been done to tell. */
        var etaSeconds by mutableStateOf<Long?>(null)
            internal set

        /** Set when the person stopped it, so the engine's "cancelled" is not shown as a failure. */
        @Volatile var cancelled = false
            internal set

        internal var raw = 0f
        internal var rawAt = SystemClock.elapsedRealtime()
        internal var firstRaw = -1f
        internal var firstAt = 0L
        internal var rate = 0f
        internal var step = 0f
        internal var reports = 0
        internal var notified = 0L
    }

    /** The job in progress, if one is. */
    var active by mutableStateOf<Running?>(null)
        private set

    /** Where the engine's reports are handled: the main thread, whatever screen is showing. */
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    @Volatile var appInFront = false

    private lateinit var app: Application
    private var ticker: Job? = null

    /** Called once, as the app starts. */
    fun init(application: Application) {
        app = application
        application.registerActivityLifecycleCallbacks(object : android.app.Application.ActivityLifecycleCallbacks {
            private var started = 0
            override fun onActivityStarted(activity: android.app.Activity) { started++; appInFront = true }
            override fun onActivityStopped(activity: android.app.Activity) { started--; appInFront = started > 0 }
            override fun onActivityCreated(activity: android.app.Activity, savedInstanceState: android.os.Bundle?) {}
            override fun onActivityResumed(activity: android.app.Activity) {}
            override fun onActivityPaused(activity: android.app.Activity) {}
            override fun onActivitySaveInstanceState(activity: android.app.Activity, outState: android.os.Bundle) {}
            override fun onActivityDestroyed(activity: android.app.Activity) {}
        })
    }

    /** Starts a job. [cancel] asks the engine to stop it. Call on the main thread. */
    fun begin(kind: String, title: String, label: String, cancel: () -> Unit): Running {
        val job = Running(kind, title, cancel)
        job.label = label
        active = job
        runCatching { JobService.start(app, title, io.github.artcraftandroid.capcraft.ui.i18n.Es.t(label)) }
        ticker?.cancel()
        ticker = scope.launch {
            while (isActive) {
                delay(100)
                tick(job)
            }
        }
        return job
    }

    /** What the engine says: how far along ([fraction], 0 to 1, never going back) and doing what. Main thread. */
    fun report(job: Running, fraction: Float, label: String) {
        if (active !== job) return
        job.label = label
        val now = SystemClock.elapsedRealtime()
        val f = fraction.coerceIn(0f, 1f)
        if (f <= job.raw + 1e-4f) return
        if (job.reports == 0) {
            // the first move says nothing of the pace: the time before it went to loading
            job.firstRaw = f
            job.firstAt = now
        } else {
            val seconds = (now - job.rawAt) / 1000f
            if (seconds > 0.05f) {
                val step = f - job.raw
                val rate = step / seconds
                job.rate = if (job.rate == 0f) rate else job.rate * 0.6f + rate * 0.4f
                job.step = if (job.step == 0f) step else job.step * 0.6f + step * 0.4f
            }
        }
        job.raw = f
        job.rawAt = now
        job.reports++
        if (f > job.shown) job.shown = f
    }

    /** Ten times a second: moves what is drawn on, and now and then the notification. */
    private fun tick(job: Running) {
        if (active !== job) return
        val now = SystemClock.elapsedRealtime()
        val since = (now - job.rawAt) / 1000f
        val next = when {
            // the pace is known: on at that pace, but not past where the next report is expected
            job.rate > 0f -> minOf(job.raw + job.rate * since, job.raw + job.step * 0.92f)
            // nothing to go by yet: a slow crawl, enough to show it is alive
            else -> job.raw + minOf(since * 0.002f, 0.015f)
        }.coerceAtMost(0.995f)
        if (next > job.shown) job.shown = next

        // the time left, from the pace over everything since the first move: steadier than the last step's
        if (job.reports >= 3 && now - job.firstAt >= 3000) {
            val average = (job.raw - job.firstRaw) / ((job.rawAt - job.firstAt) / 1000f)
            if (average > 0f) job.etaSeconds = ((1f - job.shown) / average).toLong().coerceIn(0, 99 * 3600L)
        }

        if (now - job.notified >= 1000) {
            job.notified = now
            val eta = job.etaSeconds?.let { " · faltan ${etaText(it)}" } ?: ""
            val text = "${io.github.artcraftandroid.capcraft.ui.i18n.Es.t(job.label)} · ${(job.shown * 100).toInt()} %$eta"
            runCatching { JobService.progress(app, job.title, text, (job.shown * 100).toInt()) }
        }
    }

    /**
     * Ends the job. With [done] the notification says that; with [failure] it says it failed;
     * with neither (it was stopped) it just goes away. A notification is left only when the app is
     * not in front: with the app open the screen already says it. With [openUri] (a file made, of type
     * [mime]) the notification opens that file when touched and has a Share button. With [always] it
     * is left even with the app in front (when the screen that would say it is not showing).
     */
    fun end(job: Running, done: String? = null, failure: String? = null, openUri: android.net.Uri? = null, mime: String? = null, always: Boolean = false) {
        if (active !== job) return
        active = null
        ticker?.cancel()
        ticker = null
        val away = always || !appInFront
        runCatching {
            JobService.finish(
                app,
                if (away) done else null,
                if (away) failure else null,
                openUri,
                mime,
            )
        }
    }

    /** Stops the job in hand, as the person asked. */
    fun cancelActive() {
        val job = active ?: return
        job.cancelled = true
        runCatching { job.onCancel() }
        end(job)
    }

    /** A time left in words: "unos segundos", "~45 s", "~1 min 20 s". */
    fun etaText(seconds: Long): String = when {
        seconds < 5 -> "unos segundos"
        seconds < 60 -> "~${(seconds + 2) / 5 * 5} s"
        seconds < 3600 -> "~${seconds / 60} min ${(seconds % 60) / 5 * 5} s"
        else -> "~${seconds / 3600} h ${(seconds % 3600) / 60} min"
    }
}

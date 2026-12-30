package io.github.artcraftandroid.capcraft.engine

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import kotlinx.coroutines.launch

/**
 * Keeps the app alive while a long job (captions, a model download, voice isolation) goes on with
 * the app put away, as a foreground service whose notification shows the job's progress and has a
 * Cancel button. It does no work of its own: the engine works on its own threads, and [Jobs] says
 * what to show. Started with the job, stopped when it ends.
 */
class JobService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == CANCEL) {
            Jobs.scope.launch { Jobs.cancelActive() }
            // a notification left from before: with no job there is nothing to keep alive
            if (!wanted) stopSelf(startId)
            return START_NOT_STICKY
        }
        val notification = running(this, intent?.getStringExtra(TITLE) ?: "Tarea en curso", intent?.getStringExtra(TEXT) ?: "", 0)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
        } else {
            startForeground(ID, notification)
        }
        // the job ended before the service was up: Android wanted it in the foreground first, and now it can go
        starting = false
        if (!wanted) {
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
        }
        return START_NOT_STICKY
    }

    /** Android 15 gives this kind of service six hours a day; past them it has to stop by itself, or the app is closed. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    companion object {
        private const val ID = 51
        private const val DONE_ID = 52
        private const val CHANNEL = "jobs"
        private const val CHANNEL_DONE = "jobs-done"
        private const val CANCEL = "io.github.artcraftandroid.capcraft.CANCEL_JOB"
        private const val TITLE = "title"
        private const val TEXT = "text"

        /** Whether a job goes on, and whether the service was asked for and has not come up yet. Main thread. */
        private var wanted = false
        private var starting = false

        private fun channels(context: Context) {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return
            if (manager.getNotificationChannel(CHANNEL) == null) {
                manager.createNotificationChannel(NotificationChannel(CHANNEL, "Tareas en segundo plano", NotificationManager.IMPORTANCE_LOW))
            }
            if (manager.getNotificationChannel(CHANNEL_DONE) == null) {
                manager.createNotificationChannel(NotificationChannel(CHANNEL_DONE, "Tareas terminadas", NotificationManager.IMPORTANCE_DEFAULT))
            }
        }

        /** Opens the app where it was, from a notification. */
        private fun opening(context: Context): PendingIntent? {
            val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
            launch.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
            return PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }

        /** Opens a file made, in the phone's own player or gallery, from a notification. */
        private fun viewing(context: Context, uri: android.net.Uri, mime: String?): PendingIntent {
            val view = Intent(Intent.ACTION_VIEW).setDataAndType(uri, mime ?: "video/mp4")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            return PendingIntent.getActivity(context, 2, view, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }

        /** Offers a file made to whatever app the person shares with, from a notification. */
        private fun sharing(context: Context, uri: android.net.Uri, mime: String?): PendingIntent {
            val send = Intent(Intent.ACTION_SEND).setType(mime ?: "video/mp4")
                .putExtra(Intent.EXTRA_STREAM, uri)
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            val chooser = Intent.createChooser(send, null).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            return PendingIntent.getActivity(context, 3, chooser, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }

        private fun running(context: Context, title: String, text: String, percent: Int): Notification {
            channels(context)
            val cancel = PendingIntent.getService(
                context, 1, Intent(context, JobService::class.java).setAction(CANCEL),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            return NotificationCompat.Builder(context, CHANNEL)
                .setSmallIcon(android.R.drawable.stat_sys_download)
                .setContentTitle(title)
                .setContentText(text)
                .setProgress(100, percent.coerceIn(0, 100), false)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setSilent(true)
                .setContentIntent(opening(context))
                .addAction(0, "Cancelar", cancel)
                .build()
        }

        /** Starts keeping the app alive for a job. */
        fun start(context: Context, title: String, text: String) {
            wanted = true
            if (starting) return
            starting = true
            runCatching {
                ContextCompat.startForegroundService(
                    context,
                    Intent(context, JobService::class.java).putExtra(TITLE, title).putExtra(TEXT, text),
                )
            }.onFailure { starting = false }
        }

        /** Shows how far the job has got. */
        fun progress(context: Context, title: String, text: String, percent: Int) {
            runCatching { NotificationManagerCompat.from(context).notify(ID, running(context, title, text, percent)) }
        }

        /** Stops keeping the app alive; with [done] or [failure], leaves a notification saying how it ended. */
        fun finish(context: Context, done: String?, failure: String?, openUri: android.net.Uri? = null, mime: String? = null) {
            wanted = false
            // Stopping it while it is still coming up closes the whole app ("did not then call startForeground"):
            // a job that ends at once leaves that to the service itself, as soon as it is up.
            if (!starting) runCatching { context.stopService(Intent(context, JobService::class.java)) }
            runCatching { NotificationManagerCompat.from(context).cancel(ID) }
            val (title, text, icon) = when {
                done != null -> Triple(done, if (openUri != null) "Toca para verlo" else "Toca para volver al proyecto", android.R.drawable.stat_sys_download_done)
                failure != null -> Triple("No se pudo terminar", io.github.artcraftandroid.capcraft.ui.i18n.Es.t(failure), android.R.drawable.stat_notify_error)
                else -> return
            }
            runCatching {
                channels(context)
                val note = NotificationCompat.Builder(context, CHANNEL_DONE)
                    .setSmallIcon(icon)
                    .setContentTitle(title)
                    .setContentText(text)
                    .setAutoCancel(true)
                    .setContentIntent(if (openUri != null && done != null) viewing(context, openUri, mime) else opening(context))
                if (openUri != null && done != null) note.addAction(0, "Compartir", sharing(context, openUri, mime))
                NotificationManagerCompat.from(context).notify(DONE_ID, note.build())
            }
        }
    }
}

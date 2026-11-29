package io.github.artcraftandroid.capcraft.update

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import androidx.core.app.NotificationCompat
import io.github.artcraftandroid.capcraft.MainActivity
import io.github.artcraftandroid.capcraft.R

/**
 * Android closes the app while it replaces it. When the new version is in, this tells the person
 * so, and one tap opens it again.
 */
class UpdatedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
        if (context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel("updates", "Actualizaciones", NotificationManager.IMPORTANCE_DEFAULT),
        )
        val open = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val version = context.packageManager.getPackageInfo(context.packageName, 0).versionName
        manager.notify(
            7001,
            NotificationCompat.Builder(context, "updates")
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("CapCraft se actualizó")
                .setContentText("Ya tienes la versión $version. Toca para abrirla.")
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
    }
}

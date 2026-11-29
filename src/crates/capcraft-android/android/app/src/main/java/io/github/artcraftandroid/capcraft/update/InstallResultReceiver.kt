package io.github.artcraftandroid.capcraft.update

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import androidx.core.content.IntentCompat

/** What Android's package installer says about the update. */
class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            // Android wants the person's OK (the first update, or when the phone insists)
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirm = IntentCompat.getParcelableExtra(intent, Intent.EXTRA_INTENT, Intent::class.java)
                if (confirm != null) {
                    confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    runCatching { context.startActivity(confirm) }
                        .onFailure { Updater.failed("Abre CapCraft para confirmar la actualización.") }
                }
            }
            // the app is replaced and closed by Android itself; UpdatedReceiver opens the door again
            PackageInstaller.STATUS_SUCCESS -> {}
            PackageInstaller.STATUS_FAILURE_ABORTED -> Updater.failed("Cancelaste la actualización.")
            PackageInstaller.STATUS_FAILURE_CONFLICT, PackageInstaller.STATUS_FAILURE_INCOMPATIBLE ->
                Updater.failed(
                    "Esta versión está firmada con otra clave y Android no la deja instalar encima. " +
                        "Desinstala CapCraft una vez e instala la nueva.",
                )
            PackageInstaller.STATUS_FAILURE_STORAGE -> Updater.failed("No hay espacio suficiente para actualizar.")
            else -> Updater.failed(
                intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE) ?: "No se pudo actualizar.",
            )
        }
    }
}

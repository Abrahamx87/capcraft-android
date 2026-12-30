package io.github.artcraftandroid.capcraft.lyrics

import android.content.Context
import android.graphics.pdf.PdfRenderer
import android.graphics.pdf.PdfRendererPreV
import android.os.Build
import android.os.ParcelFileDescriptor
import android.os.ext.SdkExtensions
import java.io.File

/** El texto de un PDF, con el lector que trae Android (15 en adelante, o 12 en adelante puesto al día). */
object LyricPdf {
    /** Si este celular sabe sacar el texto de un PDF. */
    val able: Boolean
        get() = Build.VERSION.SDK_INT >= 35 || (Build.VERSION.SDK_INT >= 31 && SdkExtensions.getExtensionVersion(Build.VERSION_CODES.S) >= 13)

    /** Lo que dice el PDF, página por página; vacío si son fotos de la letra. */
    fun read(context: Context, bytes: ByteArray): String {
        // el lector pide un archivo de verdad, y el que da el selector puede venir de la nube
        val file = File.createTempFile("letra", ".pdf", context.cacheDir)
        try {
            file.writeBytes(bytes)
            return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY).use(::pages)
        } finally {
            file.delete()
        }
    }

    private fun pages(from: ParcelFileDescriptor): String {
        val out = StringBuilder()
        if (Build.VERSION.SDK_INT >= 35) {
            PdfRenderer(from).use { pdf ->
                for (i in 0 until pdf.pageCount) pdf.openPage(i).use { page -> page.textContents.forEach { out.append(it.text).append('\n') } }
            }
        } else if (Build.VERSION.SDK_INT >= 31 && SdkExtensions.getExtensionVersion(Build.VERSION_CODES.S) >= 13) {
            PdfRendererPreV(from).use { pdf ->
                for (i in 0 until pdf.pageCount) pdf.openPage(i).use { page -> page.textContents.forEach { out.append(it.text).append('\n') } }
            }
        }
        return out.toString()
    }
}

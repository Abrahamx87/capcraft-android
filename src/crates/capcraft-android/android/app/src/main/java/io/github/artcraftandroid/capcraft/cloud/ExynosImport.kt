package io.github.artcraftandroid.capcraft.cloud

import android.content.Context
import io.github.artcraftandroid.capcraft.capcut.CapCutImport
import io.github.artcraftandroid.capcraft.core.createProject
import org.json.JSONObject
import java.io.File

/**
 * Un proyecto de Exynos hecho en otro lado (por ejemplo, el lyric con la letra como capas de texto):
 * un ZIP con `concat.json` en la raíz, y `media/` y `fonts/` con lo que usa. Las rutas del documento
 * llevan [ExynosCloud.HERE] donde va la carpeta del proyecto; aquí se cambia por la carpeta nueva.
 * Todo lo que el documento tenga (textos, estilos, fundidos, cortes) llega tal cual.
 */
object ExynosImport {
    /** ¿La carpeta donde se abrió el ZIP es un proyecto de Exynos? */
    fun isProject(root: File): Boolean = File(root, "concat.json").isFile

    fun build(context: Context, root: File, say: (String) -> Unit): CapCutImport.Imported {
        say("Leyendo el proyecto…")
        val text = File(root, "concat.json").readText(Charsets.UTF_8)
        val doc = try {
            JSONObject(text)
        } catch (e: Exception) {
            throw CapCutImport.Refused("El concat.json de ese ZIP no se puede leer.")
        }
        val timeline = doc.optJSONArray("timelines")?.optJSONObject(0)
        val video = timeline?.optJSONObject("video") ?: doc.optJSONObject("video")
        val width = video?.optInt("width", 1920)?.takeIf { it > 0 } ?: 1920
        val height = video?.optInt("height", 1080)?.takeIf { it > 0 } ?: 1080
        val fps = video?.optInt("rateNum", 30)?.takeIf { it > 0 } ?: 30
        val name = doc.optString("name").ifBlank { "Proyecto de Exynos" }

        val summary = createProject(name, width.toUInt(), height.toUInt(), fps.toUInt())
        val dest = File(summary.path)
        for (folder in listOf("media", "fonts")) {
            val from = File(root, folder)
            if (!from.isDirectory) continue
            say("Copiando $folder…")
            from.copyRecursively(File(dest, folder), overwrite = true)
        }
        say("Guardando…")
        val manifest = File(dest, "concat.json")
        val fixed = text.replace(ExynosCloud.HERE, dest.absolutePath)
        val tmp = File(dest, "concat.json.importando")
        tmp.writeText(fixed, Charsets.UTF_8)
        if (!tmp.renameTo(manifest)) {
            manifest.writeText(fixed, Charsets.UTF_8)
            tmp.delete()
        }

        // lo que trae, para decírselo a la persona
        val clips = timeline?.optJSONArray("clips")
        var texts = 0
        var media = 0
        if (clips != null) {
            for (i in 0 until clips.length()) {
                val kind = clips.optJSONObject(i)?.optString("kind")
                if (kind == "text") texts++ else if (kind == "video" || kind == "audio" || kind == "image") media++
            }
        }
        val missing = ArrayList<String>()
        doc.optJSONArray("media")?.let { items ->
            for (i in 0 until items.length()) {
                val path = items.optJSONObject(i)?.optString("path").orEmpty().replace(ExynosCloud.HERE, dest.absolutePath)
                if (path.isNotEmpty() && !File(path).isFile) missing.add(File(path).name)
            }
        }
        return CapCutImport.Imported(dest.absolutePath, "$media clips y $texts capas de texto editables", emptyList(), missing)
    }
}

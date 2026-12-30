package io.github.artcraftandroid.capcraft.ui.editor.panels

import io.github.artcraftandroid.capcraft.core.SpeechModel
import io.github.artcraftandroid.capcraft.core.TranscriptLine
import io.github.artcraftandroid.capcraft.core.TranscriptListener
import io.github.artcraftandroid.capcraft.core.cancelSpeech
import io.github.artcraftandroid.capcraft.core.downloadSpeechModel
import io.github.artcraftandroid.capcraft.core.setCaptionLanguage
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.userMessage
import io.github.artcraftandroid.capcraft.lyrics.LyricFiles
import io.github.artcraftandroid.capcraft.lyrics.LyricGuide
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import java.io.File
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** La clase de trabajo con que [Jobs] conoce el acomodo de una letra. */
internal const val TIMING_JOB = "guide"

private fun stageName(name: String) = when (name) {
    "download" -> "Descargando el oído de Exynos"
    "unpack", "load" -> "Preparando"
    "read" -> "Abriendo la canción"
    else -> "Oyendo la canción"
}

/**
 * Oye la canción del proyecto y le pone tiempo a cada palabra de [lyric], una letra que no los traía. Al
 * acabar deja la letra lista en el proyecto, esté la Guía abierta o no: el trabajo sigue aunque se cierre.
 */
internal fun timeLyric(vm: EditorViewModel, model: SpeechModel, lyric: String) {
    if (Jobs.active != null) return
    val session = vm.session ?: return
    val project = vm.path
    val run = Jobs.begin(TIMING_JOB, "Acomodando la letra", stageName(if (model.downloaded) "read" else "download")) { runCatching { cancelSpeech() } }

    fun failed(message: String) {
        val said = when {
            "do not match" in message -> "Esa letra no parece ser de esta canción"
            "no sound" in message -> "Agrega la canción al proyecto para acomodar la letra"
            else -> message
        }
        if (!run.cancelled) vm.message = said
        Jobs.end(run, failure = if (run.cancelled) null else said)
    }

    val listener = object : TranscriptListener {
        override fun onProgress(fraction: Float, stage: String) {
            Jobs.scope.launch { Jobs.report(run, fraction, stageName(stage)) }
        }

        override fun onDone(lines: List<TranscriptLine>) {
            Jobs.scope.launch {
                // se canceló justo al acabar: se respeta, y no se cambia la letra
                if (run.cancelled) return@launch Jobs.end(run)
                val words = lines.map { LyricGuide.Word(it.startUs, it.text) }
                val saved = withContext(Dispatchers.IO) {
                    runCatching {
                        File(project, LRC_FILE).writeText(LyricFiles.lrcOf(words.chunked(8)))
                        File(project, FIXES_FILE).delete()
                        File(project, UNTIMED_FILE).delete()
                    }.isSuccess
                }
                if (!saved) return@launch failed("No se pudo guardar la letra")
                if (vm.path == project) {
                    vm.guideChanged++
                    vm.message = "Letra acomodada con la canción. Revisa cada frase"
                }
                Jobs.end(run, done = "Tu letra ya tiene sus tiempos")
            }
        }

        override fun onFailed(message: String) {
            Jobs.scope.launch { failed(message) }
        }
    }

    fun listen() {
        Jobs.scope.launch(Threads.commands) {
            runCatching {
                // el idioma se toma al empezar; después vuelve al de siempre
                setCaptionLanguage(LyricFiles.language(lyric))
                try { session.timeLyric(model.id, lyric, listener) } finally { setCaptionLanguage("es") }
            }.onFailure { e -> launch(Dispatchers.Main) { failed(e.userMessage) } }
        }
    }

    if (model.downloaded) return listen()
    val fetch = object : io.github.artcraftandroid.capcraft.core.SpeechListener {
        override fun onProgress(fraction: Float, stage: String) {
            Jobs.scope.launch { Jobs.report(run, fraction * 0.5f, stageName(stage)) }
        }

        override fun onDone(result: io.github.artcraftandroid.capcraft.core.TimelineView?) {
            Jobs.scope.launch { if (run.cancelled) Jobs.end(run) else listen() }
        }

        override fun onFailed(message: String) {
            Jobs.scope.launch { failed(message) }
        }
    }
    runCatching { downloadSpeechModel(model.id, model.family, fetch) }.onFailure { failed(it.userMessage) }
}

package io.github.artcraftandroid.capcraft.cloud

import java.io.File
import java.io.IOException
import java.io.RandomAccessFile
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicReference
import kotlin.concurrent.thread

/**
 * Baja muchos archivos a la vez, cada uno en pedazos y por muchas conexiones. Hay redes que limitan
 * cada conexión con GitHub por separado: una sola va lenta aunque el internet sea muy bueno, y muchas
 * juntas suman (es lo mismo que hace el actualizador de la app).
 *
 * Lo que se corta a la mitad se queda guardado por su huella, y el siguiente intento sigue de ahí.
 * No usa nada de Android, para poder probarlo en cualquier computadora.
 */
internal class Pieces(
    /** Dónde se guardan los pedazos mientras llegan. */
    private val parts: File,
    /** La dirección de un archivo; con `true`, pide otra porque la anterior caducó. */
    private val address: (Want, Boolean) -> String,
    private val connections: Int = CONNECTIONS,
    private val piece: Long = PIECE,
) {
    /** Un archivo por bajar: su nombre en la nube, a dónde va, lo que pesa y su huella de git. */
    class Want(val path: String, val into: File, val size: Long, val sha: String)

    private class Load(val want: Want, val temp: File, val log: File, val done: File) {
        var left = 0L
    }

    private class Span(val load: Load, val from: Long, val to: Long)

    /** Los baja todos o lanza lo que falló. [moved] avisa los bytes que van llegando; [alive] lanza si se canceló. */
    fun fetch(wants: List<Want>, alive: () -> Unit, moved: (Long) -> Unit) {
        parts.mkdirs()
        val spans = ArrayList<Span>()
        for (w in wants) {
            val load = Load(w, File(parts, w.sha + ".parte"), File(parts, w.sha + ".va"), ready(w))
            // el mismo archivo dos veces se baja una
            if (wants.first { it.sha == w.sha } !== w) { moved(w.size); continue }
            val gaps = if (load.done.isFile && load.done.length() == w.size) emptyList() else gaps(load)
            load.left = gaps.sumOf { it.second - it.first }
            if (load.left < w.size) moved(w.size - load.left)
            if (load.left == 0L) { if (!load.done.isFile) finish(load) } else gaps.forEach { (a, b) -> spans += Span(load, a, b) }
        }
        // el último tramo va en pedazos más chicos: así todas terminan casi juntas
        val total = spans.sumOf { it.to - it.from }
        val queue = ConcurrentLinkedQueue<Span>()
        var seen = 0L
        for (s in spans) {
            var at = s.from
            while (at < s.to) {
                val size = if (seen > total * (1 - TAIL_SHARE)) piece / 4 else piece
                val end = minOf(at + size.coerceAtLeast(1), s.to)
                queue += Span(s.load, at, end)
                seen += end - at
                at = end
            }
        }
        val failure = AtomicReference<Throwable?>(null)
        val workers = List(minOf(connections, queue.size)) {
            thread(name = "nube-$it", isDaemon = true) {
                try {
                    while (failure.get() == null) {
                        val s = queue.poll() ?: break
                        take(s, { alive(); failure.get()?.let { e -> throw e } }, moved)
                    }
                } catch (e: Throwable) {
                    failure.compareAndSet(null, e)
                }
            }
        }
        try {
            workers.forEach { w ->
                while (w.isAlive) {
                    w.join(200)
                    if (failure.get() == null) alive()
                }
            }
        } catch (e: Throwable) {
            failure.compareAndSet(null, e)
            throw e
        }
        failure.get()?.let { throw it }
        // hasta que están todos no se toca el proyecto: si se corta antes, sigue como estaba
        for (w in wants) place(w, last = wants.last { it.sha == w.sha } === w)
    }

    private fun ready(w: Want) = File(parts, w.sha + ".lista")

    /** Un pedazo, con varios intentos: cada uno sigue donde se quedó el anterior. */
    private fun take(s: Span, alive: () -> Unit, moved: (Long) -> Unit) {
        var at = s.from
        var tries = 0
        var stale = false
        try {
            RandomAccessFile(s.load.temp, "rw").use { file ->
                while (at < s.to) {
                    alive()
                    val before = at
                    try {
                        val conn = URL(address(s.load.want, stale)).openConnection() as HttpURLConnection
                        stale = false
                        try {
                            conn.connectTimeout = 15_000
                            conn.readTimeout = 30_000
                            conn.useCaches = false
                            conn.setRequestProperty("Range", "bytes=$at-${s.to - 1}")
                            conn.setRequestProperty("Accept-Encoding", "identity")
                            conn.setRequestProperty("User-Agent", "Exynos-nube")
                            when (val code = conn.responseCode) {
                                206 -> {}
                                401, 403, 404 -> { stale = true; throw IOException("GitHub contestó $code") }
                                // un 200 traería el archivo entero en cada pedazo
                                200 -> throw NoPieces()
                                else -> throw IOException("GitHub contestó $code")
                            }
                            val buffer = ByteArray(64 * 1024)
                            file.seek(at)
                            conn.inputStream.use { input ->
                                while (at < s.to) {
                                    val n = input.read(buffer, 0, minOf(buffer.size.toLong(), s.to - at).toInt())
                                    if (n < 0) throw IOException("La conexión se cortó")
                                    file.write(buffer, 0, n)
                                    at += n
                                    moved(n.toLong())
                                    alive()
                                }
                            }
                        } catch (e: IOException) {
                            conn.disconnect()
                            throw e
                        }
                    } catch (e: NoPieces) {
                        throw e
                    } catch (e: IOException) {
                        // mientras avance, no cuenta como fallo
                        tries = if (at > before) 1 else tries + 1
                        if (tries >= TRIES) throw e
                        Thread.sleep(400L * tries)
                    }
                }
            }
        } catch (e: Throwable) {
            // lo que sí llegó de este pedazo también cuenta para el siguiente intento
            if (at > s.from) synchronized(s.load) { s.load.log.appendText("${s.from} $at\n") }
            throw e
        }
        synchronized(s.load) {
            s.load.log.appendText("${s.from} ${s.to}\n")
            s.load.left -= s.to - s.from
            if (s.load.left > 0) return
        }
        finish(s.load)
    }

    /** Lo que falta de un archivo, según lo que ya había llegado antes. */
    private fun gaps(load: Load): List<Pair<Long, Long>> {
        val size = load.want.size
        if (!load.temp.isFile || !load.log.isFile) {
            load.temp.delete()
            load.log.delete()
        }
        RandomAccessFile(load.temp, "rw").use { if (it.length() != size) { it.setLength(size); load.log.delete() } }
        val have = if (!load.log.isFile) emptyList() else load.log.readLines().mapNotNull { line ->
            val p = line.split(' ').mapNotNull { it.toLongOrNull() }
            if (p.size == 2 && p[0] >= 0 && p[1] <= size && p[0] < p[1]) p[0] to p[1] else null
        }.sortedBy { it.first }
        val out = ArrayList<Pair<Long, Long>>()
        var at = 0L
        for ((a, b) in have) {
            if (a > at) out += at to a
            at = maxOf(at, b)
        }
        if (at < size) out += at to size
        return out
    }

    /** Ya llegó todo: se revisa que sea exactamente el archivo de la nube. */
    private fun finish(load: Load) {
        load.log.delete()
        if (sha(load.temp) != load.want.sha) {
            load.temp.delete()
            throw IOException("Un archivo llegó dañado (${load.want.into.name})")
        }
        load.done.delete()
        if (!load.temp.renameTo(load.done)) throw IOException("No se pudo guardar ${load.want.into.name}")
    }

    private fun place(w: Want, last: Boolean) {
        val from = ready(w)
        w.into.parentFile?.mkdirs()
        if (last && from.renameTo(w.into)) return
        val near = File(w.into.parentFile, w.into.name + ".bajando")
        from.copyTo(near, overwrite = true)
        if (!near.renameTo(w.into)) throw IOException("No se pudo guardar ${w.into.name}")
        if (last) from.delete()
    }

    /** GitHub no quiso dar el archivo en pedazos. */
    class NoPieces : IOException("Sin pedazos")

    companion object {
        const val CONNECTIONS = 24
        const val PIECE = 1L * 1024 * 1024
        private const val TAIL_SHARE = 0.10
        private const val TRIES = 6

        /** La huella con la que git conoce a un archivo. */
        fun sha(file: File): String {
            val md = MessageDigest.getInstance("SHA-1")
            md.update("blob ${file.length()}\u0000".toByteArray(Charsets.UTF_8))
            file.inputStream().use {
                val buffer = ByteArray(256 * 1024)
                while (true) {
                    val n = it.read(buffer)
                    if (n < 0) break
                    md.update(buffer, 0, n)
                }
            }
            return md.digest().joinToString("") { "%02x".format(it) }
        }
    }
}

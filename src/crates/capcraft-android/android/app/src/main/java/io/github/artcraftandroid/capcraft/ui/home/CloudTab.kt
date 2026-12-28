package io.github.artcraftandroid.capcraft.ui.home

import android.content.Context
import android.graphics.BitmapFactory
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.cloud.ExynosCloud
import io.github.artcraftandroid.capcraft.cloud.ExynosCloud.RemoteProject
import io.github.artcraftandroid.capcraft.cloud.ExynosCloud.Sync
import io.github.artcraftandroid.capcraft.core.ProjectSummary
import io.github.artcraftandroid.capcraft.core.duplicateProject
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.clock
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.common.EmptyState
import io.github.artcraftandroid.capcraft.ui.common.FriendlyDialog
import io.github.artcraftandroid.capcraft.ui.common.ProgressLine
import io.github.artcraftandroid.capcraft.ui.common.Tint
import io.github.artcraftandroid.capcraft.ui.common.WideButton
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Un proyecto del celular con el que la nube va a hacer algo. */
internal class CloudTarget(val path: String, val name: String, val durationUs: Long, val sizeBytes: Long)

internal fun ProjectSummary.target() = CloudTarget(path, name, durationUs, sizeBytes)

/**
 * Lo que la nube está haciendo, aparte de la pantalla: sigue aunque se cambie de pestaña o se salga
 * de la app (el trabajo es uno de [Jobs], con su aviso y su botón de cancelar).
 */
internal object CloudDesk {
    /** Lo que hay en la nube; null mientras no se ha preguntado. */
    var list by mutableStateOf<List<RemoteProject>?>(null)
        private set
    var loading by mutableStateOf(false)
        private set
    /** Por qué no se pudo leer la nube, en palabras. */
    var problem by mutableStateOf<String?>(null)
        private set
    /** Lo último que hay que decirle a la persona; Inicio lo muestra y lo borra. */
    var message by mutableStateOf<String?>(null)
    /** Sube cada vez que un proyecto del celular cambió, para que Inicio vuelva a leerlos. */
    var changes by mutableIntStateOf(0)
        private set
    /** La nube tiene una versión más nueva de este: falta preguntar si se trae. */
    var newer by mutableStateOf<CloudTarget?>(null)
    /** Este cambió en los dos lados: falta elegir con cuál quedarse. */
    var both by mutableStateOf<CloudTarget?>(null)

    private var asking: Job? = null

    fun refresh(context: Context) {
        val app = context.applicationContext
        if (!ExynosCloud.configured(app)) {
            list = null
            problem = null
            return
        }
        asking?.cancel()
        loading = true
        asking = Jobs.scope.launch {
            try {
                list = ExynosCloud.listRemote(app)
                problem = null
            } catch (e: CancellationException) {
                throw e
            } catch (e: Throwable) {
                problem = say(e)
            }
            loading = false
        }
    }

    /** Se olvidó la llave o se cambió de espacio: lo que se sabía ya no vale. */
    fun forget() {
        asking?.cancel()
        loading = false
        list = null
        problem = null
    }

    private fun say(e: Throwable): String = when (e) {
        is ExynosCloud.Refused -> e.message.orEmpty()
        is java.net.UnknownHostException, is java.net.ConnectException -> "No hay internet. Revisa tu conexión y vuelve a intentarlo."
        is java.net.SocketTimeoutException, is java.io.InterruptedIOException -> "La conexión está muy lenta. Vuelve a intentarlo."
        is java.io.IOException -> "Se cortó la conexión. Vuelve a intentarlo."
        else -> "No se pudo: ${e.message ?: e.javaClass.simpleName}"
    }

    private fun work(context: Context, title: String, target: CloudTarget?, done: String, doing: suspend ((String, Float) -> Unit) -> String) {
        if (Jobs.active != null) {
            message = "Espera a que termine lo que está en marcha."
            return
        }
        var job: Job? = null
        val run = Jobs.begin("cloud", title, "Preparando") { job?.cancel() }
        job = Jobs.scope.launch {
            try {
                message = doing { label, part -> Jobs.scope.launch { Jobs.report(run, part, label) } }
                Jobs.end(run, done = done)
            } catch (e: CancellationException) {
                message = "Cancelado. No se cambió nada de tu proyecto."
                Jobs.end(run)
            } catch (e: ExynosCloud.Clash) {
                Jobs.end(run)
                both = target
            } catch (e: Throwable) {
                val why = say(e)
                message = why
                Jobs.end(run, failure = why)
            }
            changes++
            refresh(context)
        }
    }

    fun save(context: Context, t: CloudTarget, force: Boolean = false) =
        work(context, "Guardando \"${t.name}\"", t, "\"${t.name}\" ya está en tu nube") { say ->
            ExynosCloud.upload(context, t.path, t.name, t.durationUs, force, say).message
        }

    fun update(context: Context, t: CloudTarget, keepMine: Boolean = false) =
        work(context, "Actualizando \"${t.name}\"", t, "\"${t.name}\" ya está actualizado") { say ->
            if (keepMine) {
                say("Guardando tu versión aparte", 0f)
                withContext(Threads.commands) { duplicateProject(t.path, "${t.name} (mi versión)".takeLast(50)) }
            }
            ExynosCloud.download(context, t.path, say).message
        }

    fun bring(context: Context, r: RemoteProject) =
        work(context, "Descargando \"${r.name}\"", null, "\"${r.name}\" ya está en tu celular") { say ->
            ExynosCloud.fetch(context, r.folder, say)
            "\"${r.name}\" ya está en tu celular."
        }

    /** Una sola orden, "guardar en la nube", que averigua sola qué hace falta. */
    fun settle(context: Context, t: CloudTarget) {
        if (Jobs.active != null) {
            message = "Espera a que termine lo que está en marcha."
            return
        }
        message = "Revisando tu nube…"
        Jobs.scope.launch {
            runCatching { ExynosCloud.check(context, t.path) }
                .onSuccess {
                    message = null
                    when (it) {
                        Sync.SAME -> message = "\"${t.name}\" ya está al día en tu nube."
                        Sync.CLOUD_NEWER -> newer = t
                        Sync.BOTH -> both = t
                        else -> save(context, t)
                    }
                }
                .onFailure { message = say(it) }
        }
    }
}

/** Cómo se dice cada estado: su color, sus palabras y lo que ofrece hacer. */
private class SyncLook(val tint: Color, val words: String, val action: String?, val icon: ImageVector)

private fun look(s: Sync) = when (s) {
    Sync.SAME -> SyncLook(Tint.Good, "Al día", null, LucideIcons.CircleCheck)
    Sync.PHONE_NEWER -> SyncLook(Tint.Warn, "Tienes cambios sin guardar", "Guardar", LucideIcons.CloudUpload)
    Sync.CLOUD_NEWER -> SyncLook(Tint.Cloud, "Hay una versión nueva", "Actualizar", LucideIcons.RefreshCw)
    Sync.BOTH -> SyncLook(Tint.Danger, "Cambió en los dos lados", "Elegir", LucideIcons.TriangleAlert)
    Sync.ONLY_CLOUD -> SyncLook(Tint.Cloud, "Solo en la nube", "Descargar", LucideIcons.CloudDownload)
    Sync.ONLY_PHONE -> SyncLook(Tint.Plain, "Solo en este celular", "Guardar", LucideIcons.CloudUpload)
}

/** La pestaña Nube: qué hay guardado, en qué está cada proyecto y un solo botón para ponerlo al día. */
@Composable
internal fun CloudShelf(projects: List<ProjectSummary>, query: String, connected: Boolean, onConnect: () -> Unit, onOpen: (ProjectSummary) -> Unit) {
    val context = LocalContext.current
    LaunchedEffect(connected) { if (connected) CloudDesk.refresh(context) }
    if (!connected) {
        EmptyState(
            LucideIcons.Cloud,
            "Tus proyectos, a salvo",
            "Conecta tu nube una vez y guarda ahí tus proyectos completos. Si cambias de celular, los recuperas igual que estaban.",
            tint = Tint.Cloud,
            button = "Conectar mi nube",
            onClick = onConnect,
        )
        return
    }
    val list = CloudDesk.list
    if (list == null) {
        val problem = CloudDesk.problem
        if (problem != null) {
            EmptyState(LucideIcons.CloudOff, "No pude abrir tu nube", problem, tint = Tint.Warn, button = "Reintentar", onClick = { CloudDesk.refresh(context) })
        } else {
            Column(Modifier.fillMaxWidth().padding(top = 80.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                CircularProgressIndicator(color = Palette.Accent, modifier = Modifier.size(30.dp), strokeWidth = 2.5.dp)
                Spacer(Modifier.height(14.dp))
                Text("Abriendo tu nube…", style = ink(14f, color = Home.Muted))
            }
        }
        return
    }
    fun matches(name: String) = query.isBlank() || name.contains(query.trim(), ignoreCase = true)
    val here = projects.associateBy { java.io.File(it.path).name }
    // lo que pide algo de la persona va primero
    val saved = list.filter { matches(it.name) }.sortedBy { if (it.sync == Sync.SAME) 2 else if (it.sync == Sync.ONLY_CLOUD) 1 else 0 }
    val loose = projects.filter { p -> matches(p.name) && list.none { it.folder == java.io.File(p.path).name } }
    LazyColumn(Modifier.fillMaxSize(), contentPadding = PaddingValues(bottom = 88.dp)) {
        item(key = "arriba") {
            Row(Modifier.fillMaxWidth().padding(start = 16.dp, end = 6.dp, top = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text("Guardados en tu nube", style = ink(16f, FontWeight.SemiBold))
                    val wait = saved.count { it.sync != Sync.SAME && it.sync != Sync.ONLY_CLOUD }
                    Text(
                        when {
                            CloudDesk.problem != null -> CloudDesk.problem.orEmpty()
                            wait == 0 -> "Todo está al día"
                            wait == 1 -> "1 proyecto por poner al día"
                            else -> "$wait proyectos por poner al día"
                        },
                        style = ink(13f, color = if (CloudDesk.problem != null) Tint.Warn else Home.Muted),
                    )
                }
                Box(Modifier.size(44.dp).clip(CircleShape).clickable { CloudDesk.refresh(context) }, contentAlignment = Alignment.Center) {
                    if (CloudDesk.loading) CircularProgressIndicator(color = Palette.Accent, modifier = Modifier.size(20.dp), strokeWidth = 2.dp)
                    else Glyph(LucideIcons.RefreshCw, Home.Muted, size = 20.dp, description = "Revisar la nube")
                }
            }
        }
        if (saved.isEmpty()) {
            item(key = "vacia") {
                Text(
                    if (query.isBlank()) "Todavía no guardas ningún proyecto. Toca Guardar en uno de los de abajo." else "Ningún proyecto se llama así.",
                    style = ink(14f, color = Home.Muted),
                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp),
                )
            }
        }
        items(saved, key = { "nube:" + it.folder }) { r ->
            val p = here[r.folder]
            fun act() {
                when (r.sync) {
                    Sync.ONLY_CLOUD -> CloudDesk.bring(context, r)
                    Sync.PHONE_NEWER -> p?.let { CloudDesk.save(context, it.target()) }
                    Sync.CLOUD_NEWER -> CloudDesk.newer = p?.target()
                    Sync.BOTH -> CloudDesk.both = p?.target()
                    else -> p?.let(onOpen)
                }
            }
            CloudRow(r.name, r.cover, r.changedMs, r.sizeBytes, r.durationUs, look(r.sync), onRow = { if (p != null) onOpen(p) else act() }, onAct = ::act)
        }
        if (loose.isNotEmpty()) {
            item(key = "sueltos") {
                Column(Modifier.padding(start = 16.dp, end = 16.dp, top = 18.dp, bottom = 2.dp)) {
                    Text("Solo en este celular", style = ink(16f, FontWeight.SemiBold))
                    Text("Si lo pierdes, estos se pierden con él", style = ink(13f, color = Home.Muted))
                }
            }
            items(loose, key = { "aqui:" + it.path }) { p ->
                CloudRow(p.name, p.cover, p.modifiedMs, p.sizeBytes, p.durationUs, look(Sync.ONLY_PHONE), onRow = { onOpen(p) }, onAct = { CloudDesk.save(context, p.target()) })
            }
        }
    }
}

@Composable
private fun CloudRow(name: String, cover: String?, changedMs: Long, bytes: Long, durationUs: Long, look: SyncLook, onRow: () -> Unit, onAct: () -> Unit) {
    val picture by produceState<android.graphics.Bitmap?>(null, cover, changedMs, coverStamp(cover)) {
        value = cover?.let { path -> withContext(Threads.thumbnails) { runCatching { BitmapFactory.decodeFile(path) }.getOrNull() } }
    }
    Row(Modifier.fillMaxWidth().clickable(onClick = onRow).padding(horizontal = 12.dp, vertical = 9.dp), verticalAlignment = Alignment.Top) {
        Box(Modifier.size(74.dp).clip(RoundedCornerShape(10.dp)).background(Home.Tile), contentAlignment = Alignment.Center) {
            val b = picture
            if (b != null) Image(b.asImageBitmap(), contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
            else Glyph(LucideIcons.Film, Home.Muted, size = 24.dp)
        }
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            // el nombre completo, en los renglones que ocupe: es lo que distingue un proyecto de otro
            Text(name.ifBlank { "Untitled" }, style = ink(15f, FontWeight.SemiBold).copy(lineHeight = 19.sp))
            Spacer(Modifier.height(3.dp))
            Text(listOfNotNull(clock(durationUs), sizeWords(bytes), friendlyDate(changedMs).takeIf { changedMs > 0 }).joinToString(" · "), style = ink(12.5f, color = Home.Muted))
            Row(Modifier.fillMaxWidth().padding(top = 4.dp), verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(7.dp).clip(CircleShape).background(look.tint))
                Spacer(Modifier.width(6.dp))
                Text(look.words, style = ink(12.5f, FontWeight.Medium, look.tint).copy(lineHeight = 15.sp), modifier = Modifier.weight(1f))
                Spacer(Modifier.width(8.dp))
                if (look.action == null) {
                    Glyph(look.icon, look.tint, size = 20.dp, modifier = Modifier.padding(end = 6.dp))
                } else {
                    val tint = if (look.tint == Tint.Plain) Home.Ink else look.tint
                    Row(
                        Modifier.height(34.dp).clip(RoundedCornerShape(17.dp)).background(look.tint.copy(alpha = 0.18f)).clickable(onClick = onAct).padding(horizontal = 12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Glyph(look.icon, tint, size = 16.dp)
                        Spacer(Modifier.width(6.dp))
                        Text(look.action, style = ink(13f, FontWeight.SemiBold, tint), maxLines = 1)
                    }
                }
            }
        }
    }
}

/** Las preguntas de la nube y su avance, sobre cualquier pestaña de Inicio. */
@Composable
internal fun CloudAsks() {
    val context = LocalContext.current
    CloudDesk.newer?.let { t ->
        FriendlyDialog(
            LucideIcons.RefreshCw,
            "Hay una versión más nueva",
            "\"${t.name}\" cambió en tu nube. Al actualizar, este celular se queda igual que la nube.",
            tint = Tint.Cloud,
            onDismiss = { CloudDesk.newer = null },
        ) {
            WideButton("Actualizar") { CloudDesk.newer = null; CloudDesk.update(context, t) }
            Spacer(Modifier.height(8.dp))
            WideButton("Ahora no", main = false) { CloudDesk.newer = null }
        }
    }
    CloudDesk.both?.let { t ->
        FriendlyDialog(
            LucideIcons.TriangleAlert,
            "Cambió en los dos lados",
            "\"${t.name}\" tiene cambios en este celular y otros distintos en tu nube. ¿Con cuál te quedas?",
            tint = Tint.Warn,
            onDismiss = { CloudDesk.both = null },
        ) {
            WideButton("Guardar las dos") { CloudDesk.both = null; CloudDesk.update(context, t, keepMine = true) }
            Spacer(Modifier.height(4.dp))
            Text("Tu versión queda aparte como copia (${sizeWords(t.sizeBytes)} más)", style = ink(12f, color = Home.Muted))
            Spacer(Modifier.height(10.dp))
            WideButton("Solo la de este celular", main = false) { CloudDesk.both = null; CloudDesk.save(context, t, force = true) }
            Spacer(Modifier.height(8.dp))
            WideButton("Solo la de la nube", main = false) { CloudDesk.both = null; CloudDesk.update(context, t) }
            Spacer(Modifier.height(8.dp))
            Text("Decidir después", style = ink(14f, FontWeight.Medium, Home.Muted), modifier = Modifier.clickable { CloudDesk.both = null }.padding(8.dp))
        }
    }
    Jobs.active?.takeIf { it.kind == "cloud" }?.let { job ->
        FriendlyDialog(LucideIcons.Cloud, job.title, tint = Tint.Cloud, onDismiss = {}, canDismiss = false, content = {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(job.label, style = ink(14f, color = Home.Muted), modifier = Modifier.weight(1f), maxLines = 1, overflow = TextOverflow.Ellipsis)
                Text("${(job.shown * 100).toInt()}%", style = ink(14f, FontWeight.SemiBold))
            }
            Spacer(Modifier.height(8.dp))
            ProgressLine(job.shown)
            Spacer(Modifier.height(10.dp))
            Text(
                (job.etaSeconds?.let { "Faltan ${Jobs.etaText(it)}. " } ?: "") + "Puedes salir de Exynos: esto sigue solo.",
                style = ink(12.5f, color = Home.Muted).copy(textAlign = androidx.compose.ui.text.style.TextAlign.Center),
            )
        }) { WideButton("Cancelar", main = false) { Jobs.cancelActive() } }
    }
}

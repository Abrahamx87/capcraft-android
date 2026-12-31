package io.github.artcraftandroid.capcraft.ui.editor.panels

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import io.github.artcraftandroid.capcraft.core.ClipView
import io.github.artcraftandroid.capcraft.core.RowKind
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import org.json.JSONArray
import org.json.JSONObject

/** Cómo se ve algo, sin lo que dice ni cuándo sale. */
class ClipLook(
    /** Texto con texto, imagen con imagen. */
    val text: JSONObject?,
    val effects: JSONArray,
    val transform: JSONObject?,
    val blend: String,
    val opacity: Double,
    /** Las animaciones de entrada, salida y demás, como las anota la línea de tiempo. */
    val animations: JSONObject?,
)

/** El estilo copiado. Vive mientras la app esté abierta, así que también sirve de un proyecto a otro. */
object CopiedLook {
    var look: ClipLook? by mutableStateOf(null)
}

/** Más largo que esto no es una frase: es una marca de agua. */
private const val LONGEST_PHRASE_US = 15_000_000L

/** Lo que es de cada texto y no de su estilo. */
private val OWN_WORDS = setOf("content", "runs")

internal fun lookOf(vm: EditorViewModel, clip: ClipView): ClipLook? {
    val json = vm.clipJson(clip.id) ?: return null
    val text = json.optJSONObject("text")?.let { JSONObject(it.toString()) }?.apply { OWN_WORDS.forEach(::remove) }
    return ClipLook(
        text = text,
        effects = JSONArray((json.optJSONArray("videoEffects") ?: JSONArray()).toString()),
        // de una imagen no se copia dónde está ni su tamaño: cada toma tiene su encuadre
        transform = if (text == null) null else JSONObject().apply {
            for ((key, usual) in listOf("scale" to 1.0, "offsetX" to 0.0, "offsetY" to 0.0, "rotation" to 0.0)) put(key, json.optDouble(key, usual))
        },
        blend = json.optString("blend"),
        opacity = json.optDouble("opacity", 1.0),
        animations = animationNotes(vm).optJSONObject(clip.id)?.takeIf { it.length() > 0 }?.let { JSONObject(it.toString()) },
    )
}

/** Si el estilo copiado le queda a [clip]. */
internal fun fits(look: ClipLook?, clip: ClipView): Boolean = when {
    look == null -> false
    look.text != null -> clip.kind == "text"
    else -> clip.kind == "video" || clip.kind == "image"
}

/** Los demás textos de la fila de [clip], sin marcas de agua. */
internal fun sameRowTexts(vm: EditorViewModel, clip: ClipView): List<String> =
    vm.rowOf(clip.id)?.clips.orEmpty().filter { it.kind == "text" && it.id != clip.id && it.durationUs <= LONGEST_PHRASE_US }.map { it.id }

/** El último texto que no es marca de agua: el que mejor dice qué estilo lleva este proyecto. */
internal fun lastPhrase(vm: EditorViewModel): ClipView? =
    vm.timeline?.rows.orEmpty().filter { it.kind == RowKind.TEXT }.flatMap { it.clips }
        .filter { it.kind == "text" && it.durationUs <= LONGEST_PHRASE_US }.maxByOrNull { it.startUs }

/** Los cambios que ponen [look] en [ids], sin las animaciones: esas se calculan ya con el tamaño y el lugar nuevos. */
internal fun lookOps(vm: EditorViewModel, look: ClipLook, ids: List<String>): JSONArray {
    val batch = JSONArray()
    for (id in ids) {
        val mine = vm.clipJson(id) ?: continue
        val patch = JSONObject().put("videoEffects", JSONArray(look.effects.toString())).put("blend", look.blend.ifEmpty { "normal" }).put("opacity", look.opacity)
        if (look.text != null) {
            val words = mine.optJSONObject("text") ?: continue
            patch.put("text", JSONObject(look.text.toString()).put("content", words.optString("content")))
        }
        batch.put(JSONObject().put("op", "updateClip").put("clipId", id).put("patch", patch))
        look.transform?.let { batch.put(JSONObject(it.toString()).put("op", "setClipTransform").put("clipId", id)) }
    }
    return batch
}

/** Las animaciones de [look] en [ids], cada una tan larga como quepa. Nulo si no trae ninguna. */
internal fun lookAnimations(vm: EditorViewModel, look: ClipLook, ids: List<String>): JSONArray? {
    val notes = look.animations ?: return null
    val batch = JSONArray()
    val all = animationNotes(vm)
    for (id in ids) {
        val clip = vm.clip(id) ?: continue
        val room = (clip.durationUs / 1e6).toFloat().coerceAtLeast(0.1f)
        val both = notes.has("in") && notes.has("out")
        fun part(name: String) = notes.optJSONObject(name)?.let {
            // en una frase muy corta, la entrada y la salida se reparten el tiempo
            Chosen(it.optString("name"), minOf(it.optDouble("seconds", 0.5).toFloat(), if (both) room * 0.4f else room))
        }
        animationOps(vm, id, room, part("in"), part("out"), part("combo"), part("loop"), all, batch)
    }
    if (batch.length() > 0) batch.put(animationNotesOp(all))
    return batch
}

/** El estilo con que nacen las letras si el proyecto todavía no tiene textos: Spire blanca al centro, con las
 * medidas de CapCut (letras y palabras más juntas que en la fuente), con aparecer y desaparecer. */
internal fun firstLook(): ClipLook = ClipLook(
    text = JSONObject()
        .put("fontFamily", "Spire").put("fontSize", 0.102).put("tracking", -0.00128).put("wordSpacing", -0.0117).put("fontWeight", 400).put("color", "#ffffff")
        .put("align", "center").put("textCase", "upper").put("shadow", false).put("maxWidth", 0.0),
    effects = JSONArray(),
    transform = JSONObject().put("scale", 1.0).put("offsetX", 0.0).put("offsetY", 0.0).put("rotation", 0.0),
    blend = "",
    opacity = 1.0,
    animations = JSONObject()
        .put("in", JSONObject().put("name", "Fade in").put("seconds", 0.1))
        .put("out", JSONObject().put("name", "Fade out").put("seconds", 0.12)),
)

package io.github.artcraftandroid.capcraft.ui.editor.panels

import android.content.Context
import androidx.compose.runtime.mutableIntStateOf

/** Lo último que se usó de cada estante (transiciones, filtros, efectos), lo más nuevo primero: sale adelante sin buscarlo. */
object Recents {
    private const val FILE = "capcraft-recents"
    private const val KEEP = 8

    val version = mutableIntStateOf(0)

    private fun prefs(context: Context) = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun of(context: Context, kind: String): List<String> =
        prefs(context).getString(kind, null)?.split('\n')?.filter { it.isNotEmpty() }.orEmpty()

    fun used(context: Context, kind: String, id: String) {
        prefs(context).edit().putString(kind, (listOf(id) + of(context, kind).filter { it != id }).take(KEEP).joinToString("\n")).apply()
        version.intValue++
    }

    /** Cuánto duró la última transición que se puso. */
    fun seconds(context: Context): Float = prefs(context).getFloat("transition-seconds", 0.5f)

    fun seconds(context: Context, value: Float) = prefs(context).edit().putFloat("transition-seconds", value).apply()

    /** Si los filtros nuevos cubren todo el video. */
    fun whole(context: Context): Boolean = prefs(context).getBoolean("filter-whole", true)

    fun whole(context: Context, on: Boolean) = prefs(context).edit().putBoolean("filter-whole", on).apply()

    /** [list] con lo reciente adelante, en el orden en que se usó. */
    fun <T> first(list: List<T>, recent: List<String>, id: (T) -> String): List<T> {
        if (recent.isEmpty()) return list
        val lead = recent.mapNotNull { r -> list.firstOrNull { id(it) == r } }
        return lead + list.filter { it !in lead }
    }
}

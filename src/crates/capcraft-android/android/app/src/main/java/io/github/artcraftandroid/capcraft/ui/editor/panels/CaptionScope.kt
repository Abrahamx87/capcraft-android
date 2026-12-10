package io.github.artcraftandroid.capcraft.ui.editor.panels

import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import org.json.JSONArray
import org.json.JSONObject

/** Where the timeline keeps the captions given a style of their own, by clip id. */
private const val OWN_CAPTIONS = "capcraftCaptionOwn"

/** The captions that were styled alone, with Apply to all captions off. */
internal fun ownCaptions(vm: EditorViewModel): Set<String> =
    runCatching { vm.session?.extra(OWN_CAPTIONS)?.takeIf { it.isNotBlank() }?.let(::JSONArray) }.getOrNull()
        ?.let { ids -> (0 until ids.length()).map { ids.optString(it) }.toSet() }
        .orEmpty()

/**
 * The clips a style change made on [target] reaches. A caption with Apply to all captions on
 * reaches every caption except those styled alone, which keep what they were given; with it off,
 * or for a clip that is no caption, only [target]. With [placement] (a move, a scale or a turn) the
 * words that Auto captions made one clip each are left out, and a word reaches only itself.
 */
internal fun captionReach(vm: EditorViewModel, target: String, placement: Boolean = false): List<String> {
    if (target !in vm.captions || !vm.captionsToAll) return listOf(target)
    val own = ownCaptions(vm)
    // a caption styled alone is edited alone, until Apply to all is on and it is given the common look again
    if (target in own) return listOf(target)
    val words = wordClipIds(vm)
    // where a title stands and how large it is stays its own: the words of a lyric each have a place of
    // their own, so a word moved or scaled moves alone, and a sentence moved leaves the words where they are
    if (placement) return if (target in words) listOf(target) else captionIds(vm).filter { (it !in own && it !in words) || it == target }
    return captionIds(vm).filter { it !in own || it == target }
}

/**
 * The op that notes [target] has a style of its own: a caption changed with Apply to all captions
 * off. Null when it is on, for a clip that is no caption, or when it is noted already.
 */
internal fun ownMark(vm: EditorViewModel, target: String): JSONObject? {
    if (vm.captionsToAll || target !in vm.captions) return null
    val own = ownCaptions(vm)
    if (target in own) return null
    return JSONObject().put("op", "setTimelineExtra").put("key", OWN_CAPTIONS).put("value", JSONArray((own + target).toList()))
}

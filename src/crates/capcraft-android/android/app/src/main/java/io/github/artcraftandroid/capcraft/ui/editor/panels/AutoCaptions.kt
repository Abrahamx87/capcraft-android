package io.github.artcraftandroid.capcraft.ui.editor.panels

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import io.github.artcraftandroid.capcraft.core.SpeechListener
import io.github.artcraftandroid.capcraft.core.SpeechModel
import io.github.artcraftandroid.capcraft.core.TimelineView
import io.github.artcraftandroid.capcraft.core.captionModels
import io.github.artcraftandroid.capcraft.core.cancelSpeech
import io.github.artcraftandroid.capcraft.core.deleteCaptionModel
import io.github.artcraftandroid.capcraft.core.setCaptionLanguage
import io.github.artcraftandroid.capcraft.core.downloadSpeechModel
import io.github.artcraftandroid.capcraft.engine.Jobs
import io.github.artcraftandroid.capcraft.engine.Threads
import io.github.artcraftandroid.capcraft.engine.userMessage
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import io.github.artcraftandroid.capcraft.ui.editor.EditorViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject

/** A look for the captions about to be made: fill, outline, plate and shadow, and a face. */
internal class CaptionLook(
    val name: String,
    val color: String = "#ffffff",
    val stroke: String? = null,
    val plate: String? = null,
    val shadow: Boolean = false,
    val family: String? = null,
    val weight: Int = 700,
    /** A soft light round the words, in this colour. */
    val glow: String? = null,
    /** Set out as an Instagram lyric: capitals at the top left, a size to each line, words coming in grey. */
    val lyrics: Boolean = false,
)

private val CAPTION_LOOKS = listOf(
    CaptionLook("Default"),
    // Inter at 800 is the face closest to the one Instagram's lyrics are set in; the Font control changes it
    CaptionLook("Instagram", family = "Inter", weight = 800, lyrics = true),
)

/** The clips that hold one word each, made by More control of the words. */
internal fun wordClipIds(vm: EditorViewModel): Set<String> =
    runCatching { vm.session?.extra("capcraftWordCaptions")?.takeIf { it.isNotBlank() }?.let(::JSONArray) }.getOrNull()
        ?.let { ids -> (0 until ids.length()).map { ids.optString(it) }.toSet() }
        .orEmpty()

/** The timeline's captions, as Auto captions and the caption files keep their ids. */
internal fun captionIds(vm: EditorViewModel): List<String> =
    runCatching { vm.session?.extra("capcraftCaptions")?.takeIf { it.isNotBlank() }?.let(::JSONArray) }.getOrNull()
        ?.let { ids -> (0 until ids.length()).map { ids.optString(it) } }
        ?.filter { vm.clipJson(it) != null }
        .orEmpty()

/**
 * What a caption can be given on top of a look: a glow, how opaque the words are, a font and an
 * In animation. Each is read from the first caption when the panel opens, and put on every
 * caption when changed.
 */
internal class CaptionExtras {
    var glow by mutableStateOf<String?>(null)
    var glowStrength by mutableIntStateOf(70)
    var opacity by mutableIntStateOf(100)
    var font by mutableStateOf<String?>(null)
    var anim by mutableStateOf<String?>(null)

    /** The parts changed since the panel opened, so only those are put on the captions. */
    val touched = mutableSetOf<String>()

    companion object {
        /** The extras the timeline's first caption already has. */
        fun read(vm: EditorViewModel): CaptionExtras {
            val e = CaptionExtras()
            val first = captionIds(vm).firstOrNull() ?: return e
            val clip = vm.clipJson(first) ?: return e
            clip.optJSONObject("text")?.let { t ->
                e.opacity = (t.optDouble("opacity", 1.0) * 100).toInt().coerceIn(0, 100)
                e.font = t.optString("fontFamily").trim('"').takeIf { it.isNotBlank() }
            }
            val chain = clip.optJSONArray("videoEffects")
            if (chain != null) {
                for (i in 0 until chain.length()) {
                    val link = chain.getJSONObject(i)
                    if (link.optString("id") == GLOW) {
                        val params = link.optJSONObject("params") ?: JSONObject()
                        e.glow = "#%06x".format((params.optDouble("color", 255.0).toLong() shr 8) and 0xFFFFFF)
                        e.glowStrength = params.optInt("strength", 70)
                    }
                }
            }
            val note = animationNotes(vm)
            e.anim = storedAnimations(note, first)[0]?.name?.takeIf { it in CAPTION_ANIMATIONS }
            return e
        }
    }
}

/** The glow package's settings for a colour, or null for none. */
private fun glowParams(colour: String?, strength: Int): JSONObject? =
    colour?.let { JSONObject().put("color", packedColour(it)).put("strength", strength).put("range", 45) }

/**
 * Every caption restyled in one step (one undo): [look] first when given, then the [parts] of
 * [extras] ("glow", "opacity", "font", "anim"). Each caption keeps its own words and timing.
 * True when there were any captions.
 */
internal fun styleCaptions(vm: EditorViewModel, look: CaptionLook?, extras: CaptionExtras?, parts: Set<String>): Boolean {
    // the captions styled alone keep what they were given
    val own = ownCaptions(vm)
    val ids = captionIds(vm).filter { it !in own }
    if (ids.isEmpty()) return false
    val batch = JSONArray()
    val notes = animationNotes(vm)
    val words = wordClipIds(vm)
    val heightOverWidth = vm.timeline?.let { it.height.toDouble() / it.width.toDouble().coerceAtLeast(1.0) } ?: (16.0 / 9.0)
    for (id in ids) {
        val placed = JSONArray()
        val clip = vm.clip(id) ?: continue
        val json = vm.clipJson(id) ?: continue
        val text = json.optJSONObject("text") ?: continue
        var chain = JSONArray((json.optJSONArray("videoEffects") ?: JSONArray()).toString())
        if (look != null) {
            text.put("color", look.color)
            if (look.stroke != null) {
                text.put("strokeWidth", 0.004)
                text.put("strokeColor", look.stroke)
            } else {
                text.put("strokeWidth", 0.0)
            }
            text.put("background", look.plate ?: "")
            text.put("shadow", look.shadow)
            look.family?.let { text.put("fontFamily", it) }
            text.put("fontWeight", look.weight)
            chain = chainWith(chain, mapOf(GLOW to glowParams(look.glow, 70)))
            if (id in words) {
                // a clip to a word is already where it belongs in its sentence: only its letters follow the look
                text.put("textCase", if (look.lyrics) "upper" else "original")
            } else if (look.lyrics) {
                val (layout, dressed) = dressLyric(text, chain, clip.durationUs / 1e6, heightOverWidth)
                chain = dressed
                placed.put(JSONObject().put("op", "setClipTransform").put("clipId", id).put("offsetX", layout.offsetX).put("offsetY", layout.offsetY).put("scale", 1.0).put("rotation", 0.0))
            } else if (lyricDressed(chain)) {
                chain = undressLyric(text, chain)
                placed.put(JSONObject().put("op", "setClipTransform").put("clipId", id).put("offsetX", 0.0).put("offsetY", 0.32).put("scale", 1.0).put("rotation", 0.0))
            }
        }
        if (extras != null) {
            if ("opacity" in parts) text.put("opacity", extras.opacity / 100.0)
            if ("font" in parts) extras.font?.let { text.put("fontFamily", it) }
            if ("glow" in parts) chain = chainWith(chain, mapOf(GLOW to glowParams(extras.glow, extras.glowStrength)))
        }
        val later = JSONArray()
        var wrote = false
        if (extras != null && "anim" in parts) {
            val seconds = (clip.durationUs / 1e6).toFloat().coerceAtLeast(0.1f)
            val (_, out, combo, loop) = storedAnimations(notes, id)
            val inA = captionIn(extras.anim, seconds)
            // an In replaces a Combo or a Loop, as choosing one does
            wrote = animationOps(vm, id, seconds, inA, out, if (inA != null) null else combo, if (inA != null) null else loop, notes, later, chain)
        }
        val patch = JSONObject().put("text", text)
        if (!wrote) patch.put("videoEffects", chain)
        batch.put(JSONObject().put("op", "updateClip").put("clipId", id).put("patch", patch))
        for (i in 0 until placed.length()) batch.put(placed.get(i))
        for (i in 0 until later.length()) batch.put(later.get(i))
    }
    if (extras != null && "anim" in parts) batch.put(animationNotesOp(notes))
    if (batch.length() > 0) vm.edit { applyBatch(batch.toString()) }
    return batch.length() > 0
}

/** [look] put on every caption, in one step; true when there were any. */
private fun dressCaptions(vm: EditorViewModel, look: CaptionLook): Boolean = styleCaptions(vm, look, null, emptySet())

/** The glow colours offered for the captions. */
private val GLOW_COLOURS = listOf("#ffffff", "#00b4ff", "#ff2fb9", "#39ff14", "#ffd60a", "#ff6a00")

/**
 * Glow, Opacity, Font and Animation for the captions: with [live] a change goes on every caption
 * at once (the Caption templates sheet); otherwise it is kept in [extras] for when they are made
 * (the Auto captions sheet). A long press on a font keeps it, as the text panel's does.
 */
@OptIn(ExperimentalFoundationApi::class)
@Composable
internal fun CaptionExtrasControls(vm: EditorViewModel, extras: CaptionExtras, live: Boolean) {
    val context = androidx.compose.ui.platform.LocalContext.current
    fun changed(part: String) {
        extras.touched.add(part)
        if (live) styleCaptions(vm, null, extras, setOf(part))
    }
    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        // glow: none, then a colour, then how strong
        Text("Glow", style = Type.Small.copy(color = Palette.TextSecondary), modifier = Modifier.padding(start = 16.dp))
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(horizontal = 12.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            Box(
                Modifier.size(36.dp).clip(CircleShape).background(Color(0xFF3A3A3A))
                    .then(if (extras.glow == null) Modifier.border(2.dp, Color.White, CircleShape) else Modifier)
                    .clickable { extras.glow = null; changed("glow") },
                contentAlignment = Alignment.Center,
            ) { Glyph(LucideIcons.CircleSlash, Palette.TextSecondary, size = 18.dp, description = "None") }
            GLOW_COLOURS.forEach { hex ->
                val colour = Color(android.graphics.Color.parseColor(hex))
                Box(
                    Modifier.size(36.dp).clip(CircleShape).background(colour)
                        .then(if (extras.glow == hex) Modifier.border(2.dp, Color.White, CircleShape) else Modifier.border(1.dp, Color(0x55FFFFFF), CircleShape))
                        .clickable { extras.glow = hex; changed("glow") },
                )
            }
        }
        if (extras.glow != null) {
            ValueSlider(
                value = extras.glowStrength.toFloat(),
                range = 10f..100f,
                label = { "${it.toInt()}" },
                onChange = { extras.glowStrength = it.toInt() },
                onDone = { changed("glow") },
                title = "Strength",
            )
        }
        ValueSlider(
            value = extras.opacity.toFloat(),
            range = 0f..100f,
            label = { "${it.toInt()}" },
            onChange = { extras.opacity = it.toInt() },
            onDone = { changed("opacity") },
            title = "Opacity",
        )
        // fonts: the kept ones first, each name in its own face
        Text("Font", style = Type.Small.copy(color = Palette.TextSecondary), modifier = Modifier.padding(start = 16.dp))
        val faces = rememberFontFaces()
        val keptFonts = remember(Favorites.version.intValue) { Favorites.of(context, "font") }
        val ordered = remember(faces, keptFonts) { faces.sortedByDescending { it.first in keptFonts } }
        LazyRow(contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 12.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            items(ordered, key = { it.first }) { (name, family) ->
                val selected = extras.font == name
                Box(
                    Modifier.height(40.dp).clip(RoundedCornerShape(8.dp)).background(Color(0xFF3A3A3A))
                        .then(if (selected) Modifier.border(2.dp, Color.White, RoundedCornerShape(8.dp)) else Modifier)
                        .combinedClickable(
                            onClick = { extras.font = name; changed("font") },
                            onLongClick = {
                                vm.message = if (Favorites.toggle(context, "font", name)) "Added to favorites" else "Removed from favorites"
                            },
                        )
                        .padding(horizontal = 14.dp),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(name, style = Type.Body.copy(color = Palette.Text, fontSize = 14.sp), fontFamily = family, maxLines = 1)
                    if (name in keptFonts) Glyph(LucideIcons.Bookmark, Color.White, Modifier.align(Alignment.TopEnd), size = 10.dp)
                }
            }
        }
        // animation: how each caption comes in
        Text("Animation", style = Type.Small.copy(color = Palette.TextSecondary), modifier = Modifier.padding(start = 16.dp))
        Row(Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(horizontal = 12.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            (listOf<String?>(null) + CAPTION_ANIMATIONS).forEach { name ->
                val selected = extras.anim == name
                Box(
                    Modifier.height(40.dp).clip(RoundedCornerShape(8.dp)).background(Color(0xFF3A3A3A))
                        .then(if (selected) Modifier.border(2.dp, Color.White, RoundedCornerShape(8.dp)) else Modifier)
                        .clickable { extras.anim = name; changed("anim") }
                        .padding(horizontal = 14.dp),
                    contentAlignment = Alignment.Center,
                ) { Text(name ?: "None", style = Type.Body.copy(color = Palette.Text, fontSize = 14.sp), maxLines = 1) }
            }
        }
    }
}

/**
 * Caption templates: our looks for captions, four across, one tap putting a look on every caption
 * at once, as the reference's Captions group offers its own.
 */
@Composable
fun CaptionTemplatesPanel(vm: EditorViewModel) {
    var chosen by remember { mutableIntStateOf(-1) }
    val any = remember(vm.timeline?.revision) { captionIds(vm).isNotEmpty() }
    // what the captions have already, read once as the sheet opens
    val extras = remember { CaptionExtras.read(vm) }
    PanelFrame("Caption templates", vm, tall = true) {
        if (!any) {
            Text(
                "Make captions first - with Auto captions, Enter captions or a caption file - then give them all a look here.",
                style = Type.Small,
                modifier = Modifier.padding(24.dp),
            )
            return@PanelFrame
        }
        Column(
            Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).padding(horizontal = 12.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            CAPTION_LOOKS.chunked(4).forEachIndexed { row, looks ->
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                    looks.forEachIndexed { i, l ->
                        val index = row * 4 + i
                        LookChip(l, index == chosen) {
                            chosen = index
                            dressCaptions(vm, l)
                            // a look has its own glow and face: the controls show them
                            extras.glow = l.glow
                            l.family?.let { extras.font = it }
                        }
                    }
                }
            }
            Spacer(Modifier.height(4.dp))
            CaptionExtrasControls(vm, extras, live = true)
            Spacer(Modifier.height(8.dp))
        }
    }
}

/** The models the caption sheet offers, best first: the first is what Generate uses unless another is picked. */
internal val CAPTION_MODEL_ORDER = listOf("large-v3-turbo-q5_0", "medium-q5_0", "small-q5_1", "base", "tiny")

/** The languages a caption can be heard in: whisper's code and its name. Spanish first, and the default. */
private val CAPTION_LANGUAGES = listOf(
    "es" to "Spanish", "en" to "English", "pt" to "Portuguese", "fr" to "French", "de" to "German",
    "it" to "Italian", "ja" to "Japanese", "ko" to "Korean", "zh" to "Chinese", "auto" to "Auto detect",
)

/** How good a caption model is, as the sheet names it. */
private fun qualityOf(m: SpeechModel): String = when (m.id) {
    "tiny" -> "Fast draft"
    "base" -> "Basic"
    "small-q5_1" -> "Good"
    "medium-q5_0" -> "Very good"
    "large-v3-turbo-q5_0" -> "Professional"
    else -> m.label
}

/**
 * Auto captions, laid out as the reference's sheet over a dimmed preview: what is heard, the
 * spoken language, a look for the captions, and one Generate button. Everything runs on the
 * phone; a model is downloaded the first time it is chosen. With [lyrics] it is Auto lyrics: the
 * voice is cleaned out of the music first, so what is sung is heard.
 */
@Composable
fun AutoCaptionsSheet(vm: EditorViewModel, lyrics: Boolean = false) {
    val scope = rememberCoroutineScope()
    var models by remember { mutableStateOf<List<SpeechModel>>(emptyList()) }
    var model by remember { mutableIntStateOf(0) }
    var choosing by remember { mutableStateOf(false) }
    // Spanish every time the sheet opens; another language is for one run only
    var lang by remember { mutableStateOf("es") }
    var choosingLang by remember { mutableStateOf(false) }
    var choosingFrom by remember { mutableStateOf(false) }
    // over music, the singing is parted from the music before it is heard: far fewer invented lines.
    // It is kept from one time to the next.
    val captionPrefs = androidx.compose.ui.platform.LocalContext.current.getSharedPreferences("captions", android.content.Context.MODE_PRIVATE)
    var voiceOnly by remember { mutableStateOf(captionPrefs.getBoolean("voice_only", false)) }
    // each word its own clip, with its own coming in and place; or a clip to each sentence. Kept from one time to the next.
    var wordControl by remember { mutableStateOf(captionPrefs.getBoolean("word_control", false)) }
    var look by remember { mutableIntStateOf(0) }
    // a song's words are set in capitals, as Instagram's lyrics are: that look is the one the sheet starts from
    // for lyrics, until another is chosen. A caption for speech starts from the plain one
    var lookChosen by remember { mutableStateOf(false) }
    // the lyric the person pastes: the words come out as written, timed against what is sung
    var lyricText by remember { mutableStateOf("") }
    // a glow, opacity, font and animation for the captions about to be made
    val extras = remember { CaptionExtras() }
    // the job in hand lives apart from this sheet (Jobs): it goes on when the sheet is closed
    val job = Jobs.active?.takeIf { it.kind == "captions" }
    val otherJob = Jobs.active != null && job == null
    var refresh by remember { mutableIntStateOf(0) }
    val context = androidx.compose.ui.platform.LocalContext.current
    val askNotifications = androidx.activity.compose.rememberLauncherForActivityResult(
        androidx.activity.result.contract.ActivityResultContracts.RequestPermission(),
    ) {}
    val existing = remember(vm.timeline?.revision) { runCatching { vm.session?.captionCount()?.toInt() }.getOrNull() ?: 0 }
    // asked each time there are captions already: delete them first, or keep them and add the new ones
    var replace by remember { mutableStateOf(true) }
    var asking by remember { mutableStateOf(false) }

    LaunchedEffect(lyrics, voiceOnly) {
        if (!lookChosen) {
            val wanted = if (lyrics || voiceOnly) CAPTION_LOOKS.indexOfFirst { it.lyrics }.coerceAtLeast(0) else 0
            look = wanted
            CAPTION_LOOKS.getOrNull(wanted)?.let { l ->
                extras.glow = l.glow
                extras.font = l.family
                if (l.glow != null) extras.touched.add("glow")
            }
        }
    }

    LaunchedEffect(refresh) {
        models = withContext(Threads.thumbnails) {
            runCatching { captionModels().filter { it.id in CAPTION_MODEL_ORDER }.sortedBy { CAPTION_MODEL_ORDER.indexOf(it.id) } }.getOrDefault(emptyList())
        }
    }
    // closing the sheet does not stop the job: the language goes back to Spanish when it ends
    DisposableEffect(Unit) { onDispose { if (Jobs.active?.kind != "captions") runCatching { setCaptionLanguage("es") } } }

    /** The chosen look put on every caption the timeline lists. */
    fun dress() {
        if (look != 0 || extras.touched.isNotEmpty()) {
            styleCaptions(vm, CAPTION_LOOKS.getOrNull(look)?.takeIf { look != 0 }, extras, extras.touched.toSet())
        }
    }

    /** What the engine says during one run, handled whatever screen is showing by then. */
    fun listenerFor(run: Jobs.Running, panelAtStart: Any?, onDownloaded: (() -> Unit)?) = object : SpeechListener {
        override fun onProgress(fraction: Float, stage: String) {
            Jobs.scope.launch {
                val label = when (stage) {
                    "download" -> "Downloading"
                    "unpack" -> "Unpacking"
                    "read" -> "Reading the sound"
                    "load" -> "Loading"
                    "paint" -> "Preparing the captions"
                    else -> "Recognizing"
                }
                Jobs.report(run, fraction, label)
            }
        }

        override fun onDone(result: TimelineView?) {
            Jobs.scope.launch {
                if (result != null) {
                    runCatching { setCaptionLanguage("es") }
                    vm.applyView(result)
                    dress()
                    // more control of the words: a clip to each, each coming in on its own
                    if (wordControl && (lyrics || voiceOnly)) {
                        val split = withContext(Threads.commands) { runCatching { vm.session?.splitCaptionsIntoWords() }.getOrNull() }
                        if (split != null) {
                            vm.applyView(split)
                            val wordIn = CaptionExtras()
                            wordIn.anim = extras.anim ?: "Fade in"
                            styleCaptions(vm, null, wordIn, setOf("anim"))
                        }
                    }
                    // only this sheet is closed: another panel opened meanwhile stays
                    if (vm.panel == panelAtStart) vm.panel = null
                    vm.message = "Captions added"
                    Jobs.end(run, done = if (lyrics) "Letra automática lista" else "Subtítulos listos")
                } else if (onDownloaded != null) {
                    refresh++
                    onDownloaded()
                } else {
                    refresh++
                    Jobs.end(run)
                }
            }
        }

        override fun onFailed(message: String) {
            Jobs.scope.launch {
                runCatching { setCaptionLanguage("es") }
                if (!run.cancelled) vm.message = message
                Jobs.end(run, failure = if (run.cancelled) null else message)
            }
        }
    }

    /** Hears the sound and writes the captions, for a model that is on the phone. */
    fun transcribe(run: Jobs.Running, m: SpeechModel, listener: SpeechListener) {
        val s = vm.session
        if (s == null) {
            Jobs.end(run, failure = "The project is not open.")
            return
        }
        Jobs.report(run, 0f, "Reading the sound")
        Jobs.scope.launch(Threads.commands) {
            runCatching {
                setCaptionLanguage(lang)
                if ((lyrics || voiceOnly) && lyricText.isNotBlank()) s.autoLyricsFrom(m.id, replace && existing > 0, lyricText, listener)
                else if (lyrics || voiceOnly) s.autoLyrics(m.id, replace && existing > 0, listener)
                else s.autoCaptions(m.id, replace && existing > 0, listener)
            }
                .onFailure { e -> launch(Dispatchers.Main) { Jobs.end(run, failure = e.userMessage); vm.message = e.userMessage } }
        }
    }

    fun generate() {
        val m = models.getOrNull(model) ?: return
        if (Jobs.active != null) return
        // the notification of its progress needs the person's yes, asked once
        if (android.os.Build.VERSION.SDK_INT >= 33 &&
            androidx.core.content.ContextCompat.checkSelfPermission(context, android.Manifest.permission.POST_NOTIFICATIONS) !=
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) runCatching { askNotifications.launch(android.Manifest.permission.POST_NOTIFICATIONS) }
        val run = Jobs.begin(
            "captions",
            if (lyrics) "Letra automática" else "Subtítulos automáticos",
            if (m.downloaded) "Reading the sound" else "Downloading",
        ) { runCatching { cancelSpeech() } }
        val panelAtStart = vm.panel
        if (!m.downloaded) {
            // the download, and then the captions follow on their own, even with the sheet closed
            val listener = listenerFor(run, panelAtStart) { transcribe(run, m, listenerFor(run, panelAtStart, null)) }
            runCatching { downloadSpeechModel(m.id, m.family, listener) }.onFailure { Jobs.end(run, failure = it.userMessage); vm.message = it.userMessage }
            return
        }
        transcribe(run, m, listenerFor(run, panelAtStart, null))
    }

    if (asking) {
        io.github.artcraftandroid.capcraft.ui.common.ConfirmDialog(
            "There are captions already. Delete them before making these?",
            "Delete them",
            destructive = true,
            onDismiss = { asking = false },
            content = {
                Box(
                    Modifier.fillMaxWidth().height(44.dp).clip(RoundedCornerShape(8.dp)).background(Color(0xFF3A3A3A))
                        .clickable {
                            asking = false
                            replace = false
                            generate()
                        },
                    contentAlignment = Alignment.Center,
                ) { Text("Keep them and add the new ones", style = Type.Body.copy(fontSize = 15.sp, color = Palette.Text)) }
            },
        ) {
            asking = false
            replace = true
            generate()
        }
    }
    Box(Modifier.fillMaxSize()) {
        // the dimmed picture behind; a tap there closes the sheet
        Box(
            Modifier.fillMaxSize().background(Color(0x99000000))
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { vm.panel = null },
        )
        Column(
            // taller than the screen when the controls are many: the sheet stops short of the top and scrolls
            Modifier.align(Alignment.BottomCenter).padding(top = 56.dp).fillMaxWidth()
                .clip(RoundedCornerShape(topStart = 14.dp, topEnd = 14.dp)).background(Palette.DockSelected)
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {}
                .verticalScroll(rememberScrollState())
                .navigationBarsPadding().padding(horizontal = 16.dp).padding(bottom = 14.dp),
        ) {
            Box(Modifier.fillMaxWidth().height(54.dp), contentAlignment = Alignment.Center) {
                Text(if (lyrics) "Auto lyrics" else "Auto captions", style = Type.BodyStrong.copy(fontSize = 17.sp, color = Palette.Text))
                Box(
                    Modifier.align(Alignment.CenterEnd).size(40.dp).clickable { vm.panel = null },
                    contentAlignment = Alignment.CenterEnd,
                ) { Glyph(LucideIcons.X, Palette.Text, size = 24.dp, description = "Close") }
            }
            Card {
                SheetRow(LucideIcons.ScanText, "Generate from", if (lyrics || voiceOnly) "Only the voice" else "All sound", chevron = !lyrics, open = choosingFrom) {
                    choosingFrom = !choosingFrom; choosing = false; choosingLang = false
                }
                if (choosingFrom && !lyrics) {
                    listOf(false to "All sound", true to "Only the voice").forEach { (voice, name) ->
                        Column(
                            Modifier.fillMaxWidth().clickable {
                                voiceOnly = voice
                                captionPrefs.edit().putBoolean("voice_only", voice).apply()
                                choosingFrom = false
                            }.padding(start = 48.dp, end = 14.dp, top = 8.dp, bottom = 8.dp),
                        ) {
                            Text(name, style = Type.Body.copy(color = if (voice == voiceOnly) Palette.Accent else Palette.Text))
                            Text(
                                if (voice) "Made for songs: each word knows when it is sung" else "Hears everything as it sounds: faster",
                                style = Type.Body.copy(fontSize = 12.sp, color = Palette.TextSecondary),
                            )
                        }
                    }
                }
            }
            if (lyrics || voiceOnly) {
                Spacer(Modifier.height(12.dp))
                Card {
                    Text("Control of the words", style = Type.Small.copy(color = Palette.TextSecondary), modifier = Modifier.padding(start = 14.dp, top = 12.dp, bottom = 2.dp))
                    listOf(
                        false to ("Less control" to "A clip for each sentence that is sung"),
                        true to ("More control" to "A clip for each word: its own coming in, time and place"),
                    ).forEach { (more, text) ->
                        Column(
                            Modifier.fillMaxWidth().clickable {
                                wordControl = more
                                captionPrefs.edit().putBoolean("word_control", more).apply()
                            }.padding(start = 14.dp, end = 14.dp, top = 8.dp, bottom = 8.dp),
                        ) {
                            Text(text.first, style = Type.Body.copy(color = if (more == wordControl) Palette.Accent else Palette.Text))
                            Text(text.second, style = Type.Body.copy(fontSize = 12.sp, color = Palette.TextSecondary))
                        }
                    }
                    Spacer(Modifier.height(4.dp))
                }
                Spacer(Modifier.height(12.dp))
                Card {
                    Text("Lyrics (optional)", style = Type.Small.copy(color = Palette.TextSecondary), modifier = Modifier.padding(start = 14.dp, top = 12.dp, bottom = 2.dp))
                    Text(
                        "Paste the lyrics, one verse per line: the words come out just as you wrote them and are timed to the song",
                        style = Type.Body.copy(fontSize = 12.sp, color = Palette.TextSecondary),
                        modifier = Modifier.padding(start = 14.dp, end = 14.dp, bottom = 8.dp),
                    )
                    androidx.compose.foundation.text.BasicTextField(
                        value = lyricText,
                        onValueChange = { lyricText = it.take(20000) },
                        textStyle = Type.Body.copy(color = Palette.Text),
                        cursorBrush = androidx.compose.ui.graphics.SolidColor(Palette.Accent),
                        decorationBox = { inner ->
                            Box {
                                if (lyricText.isEmpty()) Text("Paste the lyrics here", style = Type.Body.copy(color = Palette.TextSecondary))
                                inner()
                            }
                        },
                        modifier = Modifier.padding(start = 14.dp, end = 14.dp, bottom = 12.dp).fillMaxWidth().height(120.dp)
                            .clip(RoundedCornerShape(8.dp)).background(Color(0xFF3A3A3A)).padding(12.dp),
                    )
                }
            }
            Spacer(Modifier.height(12.dp))
            Card {
                SheetRow(LucideIcons.Languages, "Spoken language", CAPTION_LANGUAGES.firstOrNull { it.first == lang }?.second ?: lang, chevron = true, open = choosingLang) { choosingLang = !choosingLang; choosing = false; choosingFrom = false }
                if (choosingLang) {
                    CAPTION_LANGUAGES.forEach { (code, name) ->
                        Row(
                            Modifier.fillMaxWidth().height(44.dp).clickable { lang = code; choosingLang = false }.padding(start = 48.dp, end = 14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Text(name, style = Type.Body.copy(color = if (code == lang) Palette.Accent else Palette.Text), modifier = Modifier.weight(1f))
                        }
                    }
                }
            }
            Spacer(Modifier.height(12.dp))
            Card {
                val m = models.getOrNull(model)
                SheetRow(LucideIcons.ScanText, "Quality", m?.let(::qualityOf) ?: "…", chevron = true, open = choosing) { choosing = !choosing; choosingLang = false; choosingFrom = false }
                if (choosing) {
                    models.forEachIndexed { i, option ->
                        Row(
                            Modifier.fillMaxWidth().height(44.dp).clickable { model = i; choosing = false }.padding(start = 48.dp, end = 14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Text(qualityOf(option), style = Type.Body.copy(color = if (i == model) Palette.Accent else Palette.Text), modifier = Modifier.weight(1f))
                            Text(
                                mb(option.sizeBytes) + if (option.downloaded) "" else "  ↓",
                                style = Type.Small.copy(color = Palette.TextSecondary),
                            )
                            if (option.downloaded && job == null) {
                                Spacer(Modifier.width(12.dp))
                                // frees the model's space; it is downloaded again the next time it is chosen
                                Text(
                                    "Delete",
                                    style = Type.Small.copy(color = Palette.Danger),
                                    modifier = Modifier.clickable {
                                        scope.launch(Threads.thumbnails) {
                                            runCatching { deleteCaptionModel(option.id) }
                                                .onSuccess { launch(Dispatchers.Main) { refresh++ } }
                                                .onFailure { e -> launch(Dispatchers.Main) { vm.message = e.userMessage } }
                                        }
                                    },
                                )
                            }
                        }
                    }
                }
            }
            Spacer(Modifier.height(12.dp))
            Card {
                Row(Modifier.fillMaxWidth().padding(start = 14.dp, end = 14.dp, top = 14.dp, bottom = 10.dp), verticalAlignment = Alignment.CenterVertically) {
                    Glyph(LucideIcons.Captions, Palette.Text, size = 20.dp)
                    Spacer(Modifier.width(12.dp))
                    Text("Style", style = Type.Body.copy(fontSize = 16.sp, color = Palette.Text))
                }
                Row(
                    Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()).padding(start = 12.dp, end = 12.dp, bottom = 14.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    CAPTION_LOOKS.forEachIndexed { i, l ->
                        LookChip(l, i == look) {
                            look = i
                            lookChosen = true
                            // the glow and face a look has are what the controls below start from
                            extras.glow = l.glow
                            l.family?.let { extras.font = it }
                            if (l.glow != null) extras.touched.add("glow")
                        }
                    }
                }
                Spacer(Modifier.height(4.dp))
                CaptionExtrasControls(vm, extras, live = false)
                Spacer(Modifier.height(14.dp))
            }
            Spacer(Modifier.height(16.dp))
            val running = job
            Box(
                Modifier.fillMaxWidth().height(46.dp).clip(RoundedCornerShape(8.dp)).background(if (running == null) Palette.Accent else Color(0xFF3A3A3A))
                    .clickable(enabled = running == null && !otherJob && models.isNotEmpty()) { if (existing > 0) asking = true else generate() },
                contentAlignment = Alignment.Center,
            ) {
                if (running != null) {
                    // the share done fills the button from the left
                    Box(Modifier.align(Alignment.CenterStart).fillMaxWidth(running.shown.coerceIn(0f, 1f)).height(46.dp).background(Palette.Accent.copy(alpha = 0.55f)))
                }
                val m = models.getOrNull(model)
                Text(
                    when {
                        running != null -> "${running.label} ${(running.shown * 100).toInt()}%"
                        m != null && !m.downloaded -> "Descargar y generar (${mb(m.sizeBytes)})"
                        else -> "Generate"
                    },
                    style = Type.BodyStrong.copy(fontSize = 16.sp, color = if (running == null) Palette.OnAccent else Palette.Text),
                )
            }
            Spacer(Modifier.height(8.dp))
            if (running != null) {
                // how long is left, and that closing the sheet does not stop it
                Row(Modifier.align(Alignment.CenterHorizontally), verticalAlignment = Alignment.CenterVertically) {
                    Text(
                        (running.etaSeconds?.let { "Faltan ${Jobs.etaText(it)} · " } ?: "Calculando el tiempo · ") + "sigue en segundo plano",
                        style = Type.Tiny.copy(color = Palette.TextSecondary),
                    )
                    Text(
                        "Cancelar",
                        style = Type.Tiny.copy(color = Palette.Accent),
                        modifier = Modifier.clickable { Jobs.cancelActive() }.padding(start = 10.dp, top = 6.dp, bottom = 6.dp, end = 4.dp),
                    )
                }
            } else {
                Text(
                    if (otherJob) "Otra tarea está en curso: espera a que termine" else "Made on this phone; nothing is uploaded.",
                    style = Type.Tiny.copy(color = Palette.TextSecondary),
                    modifier = Modifier.align(Alignment.CenterHorizontally),
                )
            }
        }
    }
}

/** A rounded card on the sheet. */
@Composable
private fun Card(content: @Composable () -> Unit) {
    Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(10.dp)).background(Color(0xFF2E2E2E))) { content() }
}

/** One setting on the sheet: an icon, its name, and what it is set to, with a chevron when it opens. */
@Composable
private fun SheetRow(icon: androidx.compose.ui.graphics.vector.ImageVector, label: String, value: String, chevron: Boolean, open: Boolean = false, onClick: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().height(54.dp).clickable(enabled = chevron, onClick = onClick).padding(horizontal = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Glyph(icon, Palette.Text, size = 20.dp)
        Spacer(Modifier.width(12.dp))
        Text(label, style = Type.Body.copy(fontSize = 16.sp, color = Palette.Text), modifier = Modifier.weight(1f))
        Text(value, style = Type.Body.copy(color = Palette.TextSecondary))
        if (chevron) {
            Spacer(Modifier.width(4.dp))
            Glyph(if (open) LucideIcons.ChevronDown else LucideIcons.ChevronRight, Palette.TextSecondary, size = 18.dp)
        }
    }
}

/** A caption look's tile: sample words drawn in it, ringed when chosen. */
@Composable
private fun LookChip(l: CaptionLook, selected: Boolean, onClick: () -> Unit) {
    val faces = rememberFontFaces().toMap()
    Box(
        Modifier.size(78.dp).clip(RoundedCornerShape(8.dp)).background(Color(0xFF3A3A3A))
            .then(if (selected) Modifier.border(2.dp, Color.White, RoundedCornerShape(8.dp)) else Modifier)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        if (l.name == "Default") {
            // "Predeterminado" is long: one line, a little smaller, so it stays inside its tile
            Text("Default", style = Type.Body.copy(color = Palette.Text, fontSize = 11.sp), maxLines = 1, softWrap = false)
            return@Box
        }
        if (l.lyrics) {
            // a phrase as it will be set: a small line, a big one, a medium one
            Column(horizontalAlignment = Alignment.Start) {
                val face = l.family?.let { faces[it] }
                Text("VOY A", style = Type.BodyStrong.copy(fontSize = 8.sp, fontWeight = FontWeight(l.weight), fontFamily = face, color = Color.White))
                Text("VOLVER", style = Type.BodyStrong.copy(fontSize = 17.sp, fontWeight = FontWeight(l.weight), fontFamily = face, color = Color.White, lineHeight = 17.sp))
                Text("A TI", style = Type.BodyStrong.copy(fontSize = 11.sp, fontWeight = FontWeight(l.weight), fontFamily = face, color = Color(0xFF9A9A9A)))
            }
            return@Box
        }
        val colour = runCatching { Color(android.graphics.Color.parseColor(l.color)) }.getOrDefault(Color.White)
        Box(
            Modifier.clip(RoundedCornerShape(3.dp)).background(l.plate?.let { runCatching { Color(android.graphics.Color.parseColor(it)) }.getOrNull() } ?: Color.Transparent)
                .padding(horizontal = 4.dp, vertical = 1.dp),
        ) {
            val base = Type.BodyStrong.copy(
                fontSize = 15.sp,
                fontWeight = FontWeight(l.weight),
                fontFamily = l.family?.let { faces[it] },
                shadow = if (l.shadow) androidx.compose.ui.graphics.Shadow(Color(0xCC000000), androidx.compose.ui.geometry.Offset(2f, 3f), 6f) else null,
            )
            if (l.stroke != null) {
                Text("Hi there", style = base.copy(color = Color(android.graphics.Color.parseColor(l.stroke)), drawStyle = Stroke(width = 5f), shadow = null))
            }
            Text("Hi there", style = base.copy(color = colour))
        }
    }
}

/** A small on/off switch drawn as the editor's others are. */
@Composable
private fun Switch(on: Boolean) {
    Box(
        Modifier.size(40.dp, 24.dp).clip(RoundedCornerShape(12.dp)).background(if (on) Palette.Accent else Color(0xFF555555)).padding(3.dp),
        contentAlignment = if (on) Alignment.CenterEnd else Alignment.CenterStart,
    ) { Box(Modifier.size(18.dp).clip(CircleShape).background(Color.White)) }
}

private fun mb(bytes: ULong): String = "%.0f MB".format(bytes.toLong() / 1_048_576.0)

package io.github.artcraftandroid.capcraft.ui.common

import androidx.activity.compose.BackHandler
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.Orientation
import androidx.compose.foundation.gestures.draggable
import androidx.compose.foundation.gestures.rememberDraggableState
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import io.github.artcraftandroid.capcraft.ui.Glyph
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import kotlinx.coroutines.launch

/*
 * Las piezas con las que se hacen todos los menús, hojas y avisos de Exynos, para que se vean y se
 * usen igual en cualquier parte: una hoja que sube desde abajo, tarjetas que dicen con un icono y una
 * línea qué hace cada opción, y avisos con un botón principal claro.
 */

/** Los colores de una hoja: los del editor, siempre negros, o los de Inicio, claros u oscuros. */
class SheetTone(val sheet: Color, val card: Color, val ink: Color, val muted: Color, val line: Color, val grabber: Color)

private val EditorTone = SheetTone(Palette.Panel, Palette.Card, Palette.Text, Palette.TextSecondary, Palette.Line, Palette.DockBack)

val LocalSheetTone = staticCompositionLocalOf { EditorTone }

/** Los colores de los iconos: cada tipo de acción tiene el suyo en toda la app. */
object Tint {
    val Main = Palette.Accent
    val Cloud = Color(0xFF4C9DFF)
    val Good = Color(0xFF3DD68C)
    val Warn = Color(0xFFFFB020)
    val Danger = Palette.Danger
    val Violet = Color(0xFF9B7BFF)
    val Pink = Color(0xFFFF6FA5)
    val Plain = Color(0xFF8E8E93)
}

@Composable
private fun words(size: Float, weight: FontWeight = FontWeight.Normal, color: Color = LocalSheetTone.current.ink) =
    TextStyle(color = color, fontSize = size.sp, fontWeight = weight, lineHeight = (size * 1.32f).sp)

/** Un icono en un cuadro de su mismo color, suave. */
@Composable
fun IconTile(icon: ImageVector, tint: Color, side: Int = 42) {
    Box(Modifier.size(side.dp).clip(RoundedCornerShape((side * 0.3f).dp)).background(tint.copy(alpha = 0.16f)), contentAlignment = Alignment.Center) {
        Glyph(icon, tint, size = (side * 0.5f).dp)
    }
}

/**
 * Una hoja que sube desde abajo sobre la pantalla atenuada. Se cierra tocando fuera, con Atrás o
 * arrastrándola hacia abajo desde su cabecera.
 */
@Composable
fun FriendlySheet(
    title: String?,
    line: String? = null,
    onDismiss: () -> Unit,
    header: (@Composable () -> Unit)? = null,
    /** Lo que se queda siempre a la vista al pie, aunque el contenido se deslice. */
    footer: (@Composable () -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit,
) {
    val tone = LocalSheetTone.current
    val scope = rememberCoroutineScope()
    val shown = remember { Animatable(0f) }
    var tall by remember { mutableIntStateOf(0) }
    var pulled by remember { mutableFloatStateOf(0f) }
    LaunchedEffect(Unit) { shown.animateTo(1f, tween(260, easing = FastOutSlowInEasing)) }
    fun close() {
        scope.launch {
            shown.animateTo(0f, tween(170))
            onDismiss()
        }
    }
    BackHandler(onBack = ::close)
    Box(
        Modifier.fillMaxSize().graphicsLayer { alpha = shown.value.coerceAtLeast(0.01f) }.background(Color(0x99000000))
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = ::close),
        contentAlignment = Alignment.BottomCenter,
    ) {
        Column(
            Modifier
                .statusBarsPadding()
                .fillMaxWidth()
                .onSizeChanged { tall = it.height }
                .graphicsLayer { translationY = (1f - shown.value) * tall + pulled }
                .clip(RoundedCornerShape(topStart = 22.dp, topEnd = 22.dp))
                .background(tone.sheet)
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) {}
                .navigationBarsPadding().imePadding(),
        ) {
            Column(
                Modifier.fillMaxWidth().draggable(
                    rememberDraggableState { pulled = (pulled + it).coerceAtLeast(0f) },
                    Orientation.Vertical,
                    onDragStopped = { speed ->
                        if (pulled > tall * 0.22f || speed > 1400f) close()
                        else scope.launch { Animatable(pulled).animateTo(0f, tween(180)) { pulled = value } }
                    },
                ),
            ) {
                Box(Modifier.align(Alignment.CenterHorizontally).padding(top = 10.dp, bottom = 10.dp).size(38.dp, 4.dp).clip(RoundedCornerShape(2.dp)).background(tone.grabber))
                if (header != null) header()
                if (title != null) {
                    Column(Modifier.fillMaxWidth().padding(start = 20.dp, end = 20.dp, top = 4.dp, bottom = 14.dp)) {
                        Text(title, style = words(20f, FontWeight.Bold))
                        if (line != null) {
                            Spacer(Modifier.height(4.dp))
                            Text(line, style = words(14f, color = tone.muted))
                        }
                    }
                }
            }
            Column(
                Modifier.fillMaxWidth().weight(1f, fill = false).heightIn(max = 560.dp).verticalScroll(rememberScrollState())
                    .padding(start = 16.dp, end = 16.dp, bottom = if (footer == null) 16.dp else 4.dp),
                content = content,
            )
            if (footer != null) Box(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, top = 10.dp, bottom = 16.dp)) { footer() }
        }
    }
}

/** Una opción: su icono, qué es y, en una línea, qué pasa al tocarla. */
@Composable
fun OptionCard(
    icon: ImageVector,
    title: String,
    line: String? = null,
    tint: Color = Tint.Main,
    danger: Boolean = false,
    chevron: Boolean = false,
    value: String? = null,
    onClick: (() -> Unit)?,
) {
    val tone = LocalSheetTone.current
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(tone.card)
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier)
            .heightIn(min = 64.dp).padding(horizontal = 12.dp, vertical = 11.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconTile(icon, if (danger) Tint.Danger else tint)
        Spacer(Modifier.width(14.dp))
        Column(Modifier.weight(1f)) {
            Text(title, style = words(16f, FontWeight.Medium, if (danger) Tint.Danger else tone.ink))
            if (line != null) {
                Spacer(Modifier.height(2.dp))
                Text(line, style = words(13f, color = tone.muted))
            }
        }
        if (!value.isNullOrEmpty()) {
            Spacer(Modifier.width(10.dp))
            Text(value, style = words(14f, color = tone.muted), maxLines = 1)
        }
        if (chevron) {
            Spacer(Modifier.width(4.dp))
            Glyph(LucideIcons.ChevronRight, tone.muted, size = 18.dp)
        }
    }
}

@Composable
fun CardGap() = Spacer(Modifier.height(8.dp))

/** Un botón a todo lo ancho: lleno el que hace lo principal, gris el otro. */
@Composable
fun WideButton(label: String, main: Boolean = true, danger: Boolean = false, enabled: Boolean = true, icon: ImageVector? = null, onClick: () -> Unit) {
    val tone = LocalSheetTone.current
    val fill = when {
        !main -> tone.card
        danger -> Tint.Danger
        else -> Palette.Accent
    }
    val ink = when {
        !main -> tone.ink
        danger -> Color.White
        else -> Palette.OnAccent
    }
    Row(
        Modifier.fillMaxWidth().height(50.dp).clip(RoundedCornerShape(14.dp)).background(if (enabled) fill else fill.copy(alpha = 0.35f))
            .clickable(enabled = enabled, onClick = onClick),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = androidx.compose.foundation.layout.Arrangement.Center,
    ) {
        if (icon != null) {
            Glyph(icon, ink, size = 19.dp)
            Spacer(Modifier.width(8.dp))
        }
        Text(label, style = words(16f, FontWeight.SemiBold, ink), maxLines = 1)
    }
}

/** Un aviso en el centro: un icono que dice de qué va, la pregunta, y sus botones de arriba abajo. */
@Composable
fun FriendlyDialog(
    icon: ImageVector,
    title: String,
    line: String? = null,
    tint: Color = Tint.Main,
    onDismiss: () -> Unit,
    canDismiss: Boolean = true,
    content: (@Composable ColumnScope.() -> Unit)? = null,
    buttons: @Composable ColumnScope.() -> Unit,
) {
    val tone = LocalSheetTone.current
    Dialog(
        onDismissRequest = { if (canDismiss) onDismiss() },
        properties = DialogProperties(dismissOnBackPress = canDismiss, dismissOnClickOutside = canDismiss, usePlatformDefaultWidth = false),
    ) {
        Column(
            Modifier.padding(horizontal = 32.dp).widthIn(max = 380.dp).fillMaxWidth().clip(RoundedCornerShape(24.dp)).background(tone.sheet).padding(20.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Box(Modifier.size(56.dp).clip(CircleShape).background(tint.copy(alpha = 0.16f)), contentAlignment = Alignment.Center) {
                Glyph(icon, tint, size = 27.dp)
            }
            Spacer(Modifier.height(14.dp))
            Text(title, style = words(18f, FontWeight.Bold).copy(textAlign = TextAlign.Center))
            if (line != null) {
                Spacer(Modifier.height(8.dp))
                Text(line, style = words(14f, color = tone.muted).copy(textAlign = TextAlign.Center))
            }
            if (content != null) {
                Spacer(Modifier.height(16.dp))
                content()
            }
            Spacer(Modifier.height(20.dp))
            buttons()
        }
    }
}

/** La barra de avance de un trabajo largo. */
@Composable
fun ProgressLine(fraction: Float) {
    val tone = LocalSheetTone.current
    Box(Modifier.fillMaxWidth().height(6.dp).clip(RoundedCornerShape(3.dp)).background(tone.card)) {
        Box(Modifier.fillMaxWidth(fraction.coerceIn(0f, 1f)).height(6.dp).clip(RoundedCornerShape(3.dp)).background(Palette.Accent))
    }
}

/** Una pantalla o lista sin nada todavía: un dibujo, qué falta y el botón para empezar. */
@Composable
fun EmptyState(icon: ImageVector, title: String, line: String, tint: Color = Tint.Main, button: String? = null, onClick: () -> Unit = {}) {
    val tone = LocalSheetTone.current
    Column(Modifier.fillMaxWidth().padding(horizontal = 40.dp, vertical = 48.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(84.dp).clip(CircleShape).background(tint.copy(alpha = 0.14f)), contentAlignment = Alignment.Center) {
            Glyph(icon, tint, size = 38.dp)
        }
        Spacer(Modifier.height(18.dp))
        Text(title, style = words(18f, FontWeight.Bold).copy(textAlign = TextAlign.Center))
        Spacer(Modifier.height(6.dp))
        Text(line, style = words(14f, color = tone.muted).copy(textAlign = TextAlign.Center))
        if (button != null) {
            Spacer(Modifier.height(20.dp))
            WideButton(button, onClick = onClick)
        }
    }
}

/** El título de un grupo de tarjetas. */
@Composable
fun GroupTitle(text: String, modifier: Modifier = Modifier) {
    Text(text, style = words(13f, FontWeight.SemiBold, LocalSheetTone.current.muted), modifier = modifier.padding(start = 4.dp, top = 18.dp, bottom = 8.dp), maxLines = 1, overflow = TextOverflow.Ellipsis)
}

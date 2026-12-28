package io.github.artcraftandroid.capcraft.ui.common

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.MutableTransitionState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import io.github.artcraftandroid.capcraft.ui.i18n.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import io.github.artcraftandroid.capcraft.ui.LucideIcons
import io.github.artcraftandroid.capcraft.ui.Palette
import io.github.artcraftandroid.capcraft.ui.Type
import kotlinx.coroutines.delay

@Composable
fun Divider(modifier: Modifier = Modifier) {
    Box(modifier.fillMaxWidth().height(0.5.dp).background(Palette.Divider))
}

/** A question in the middle of the screen: an icon that says how serious it is, and its buttons one over the other. */
@Composable
fun ConfirmDialog(
    text: String,
    confirm: String,
    destructive: Boolean = false,
    onDismiss: () -> Unit,
    content: (@Composable () -> Unit)? = null,
    onConfirm: () -> Unit,
) {
    FriendlyDialog(
        if (destructive) LucideIcons.Trash2 else LucideIcons.CircleHelp,
        text,
        tint = if (destructive) Tint.Danger else Tint.Main,
        onDismiss = onDismiss,
        content = if (content == null) null else ({ content() }),
    ) {
        WideButton(confirm, danger = destructive, onClick = onConfirm)
        Spacer(Modifier.height(8.dp))
        WideButton("Cancel", main = false, onClick = onDismiss)
    }
}

/** A short message near the bottom of the screen that goes away by itself. */
@Composable
fun Toast(message: String?, bottom: androidx.compose.ui.unit.Dp = 120.dp, onGone: () -> Unit) {
    if (message == null) return
    LaunchedEffect(message) {
        delay(2200)
        onGone()
    }
    Box(Modifier.fillMaxSize().padding(bottom = bottom, start = 24.dp, end = 24.dp), contentAlignment = Alignment.BottomCenter) {
        AnimatedVisibility(visible = true, enter = fadeIn(), exit = fadeOut()) {
            Box(
                Modifier
                    .clip(RoundedCornerShape(20.dp))
                    .background(Color(0xF02A2A2A))
                    .padding(horizontal = 16.dp, vertical = 10.dp),
            ) { Text(message, style = Type.Body) }
        }
    }
}

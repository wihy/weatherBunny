package com.weatherbunny.core.ui

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import kotlin.math.abs
import kotlin.math.floor
import kotlin.math.sin

/**
 * Animated per-condition atmosphere layer painted behind the Hero content.
 * White, low opacity so it reads on any hero gradient (design/INTERACTION.md §1).
 *
 * @param condition wire string; @param isDay day/night variant.
 */
@Composable
fun WeatherBackdrop(condition: String, isDay: Boolean, modifier: Modifier = Modifier) {
    val transition = rememberInfiniteTransition(label = "weather")
    // ~continuous time in seconds (wraps every 100s).
    val time by transition.animateFloat(
        initialValue = 0f, targetValue = 100f,
        animationSpec = infiniteRepeatable(
            tween(durationMillis = 100_000, easing = LinearEasing), RepeatMode.Restart,
        ),
        label = "t",
    )

    Canvas(modifier = modifier) {
        when (condition) {
            "clear" -> if (isDay) sunGlow(time) else stars(time)
            "partly_cloudy" -> {
                if (isDay) sunGlow(time) else stars(time)
                clouds(time, count = 2, alpha = 0.16f)
            }
            "cloudy" -> clouds(time, count = 3, alpha = 0.20f)
            "fog" -> fog(time)
            "rain" -> { clouds(time, count = 2, alpha = 0.16f); rain(time, heavy = false) }
            "storm" -> { clouds(time, count = 2, alpha = 0.18f); rain(time, heavy = true); lightning(time) }
            "snow" -> snow(time)
            else -> clouds(time, count = 3, alpha = 0.20f)
        }
    }
}

private fun rnd(i: Int, salt: Int): Float {
    val x = sin(i * 12.9898f + salt * 78.233f) * 43758.5453f
    return x - floor(x)
}

private fun DrawScope.rain(time: Float, heavy: Boolean) {
    val n = if (heavy) 46 else 32
    val speed = if (heavy) 380f else 300f
    val span = size.height + 40f
    for (i in 0 until n) {
        val x = rnd(i, 1) * size.width
        val len = 9f + rnd(i, 2) * 8f
        val y = ((time * speed + rnd(i, 3) * span) % span) - 20f
        drawLine(
            color = Color.White.copy(alpha = 0.35f),
            start = Offset(x, y), end = Offset(x - 4f, y + len),
            strokeWidth = 1.6f, cap = StrokeCap.Round,
        )
    }
}

private fun DrawScope.snow(time: Float) {
    val span = size.height + 20f
    for (i in 0 until 30) {
        val x = rnd(i, 1) * size.width + sin(time * 1.1f + i) * 10f
        val speed = 46f + rnd(i, 2) * 40f
        val y = ((time * speed + rnd(i, 3) * span) % span) - 10f
        val r = 2f + rnd(i, 4) * 2.2f
        drawCircle(Color.White.copy(alpha = 0.85f), radius = r, center = Offset(x, y))
    }
}

private fun DrawScope.clouds(time: Float, count: Int, alpha: Float) {
    for (i in 0 until count) {
        val w = 120f + rnd(i, 5) * 70f
        val speed = 12f + i * 7f
        val span = size.width + w + 80f
        val x = ((time * speed + rnd(i, 1) * span + i * 150f) % span) - w
        val y = 18f + rnd(i, 2) * 66f
        cloudShape(Offset(x, y), w, Color.White.copy(alpha = alpha))
    }
}

private fun DrawScope.cloudShape(o: Offset, w: Float, color: Color) {
    val h = w * 0.42f
    drawOval(color, topLeft = Offset(o.x, o.y + h * 0.35f), size = Size(w * 0.55f, h * 0.7f))
    drawOval(color, topLeft = Offset(o.x + w * 0.22f, o.y), size = Size(w * 0.5f, h))
    drawOval(color, topLeft = Offset(o.x + w * 0.48f, o.y + h * 0.28f), size = Size(w * 0.52f, h * 0.72f))
}

private fun DrawScope.fog(time: Float) {
    for (i in 0 until 4) {
        val y = size.height * (i + 0.7f) / 5.2f
        val dx = sin(time * 0.35f + i * 1.3f) * 26f
        drawRoundRect(
            color = Color.White.copy(alpha = 0.13f),
            topLeft = Offset(-40f + dx, y), size = Size(size.width + 80f, 16f),
            cornerRadius = androidx.compose.ui.geometry.CornerRadius(8f, 8f),
        )
    }
}

private fun DrawScope.sunGlow(time: Float) {
    for (i in 0 until 7) {
        val x = rnd(i, 1) * size.width
        val drift = (time * (8f + rnd(i, 2) * 10f)) % (size.height + 30f)
        val y = size.height - drift
        val r = 3f + rnd(i, 3) * 5f
        drawCircle(Color.White.copy(alpha = 0.14f), radius = r, center = Offset(x, y))
    }
}

private fun DrawScope.stars(time: Float) {
    for (i in 0 until 22) {
        val x = rnd(i, 1) * size.width
        val y = rnd(i, 2) * size.height * 0.8f
        val tw = 0.35f + 0.65f * abs(sin(time * (0.8f + rnd(i, 3)) + i))
        val r = 1.2f + rnd(i, 4) * 1.6f
        drawCircle(Color.White.copy(alpha = 0.7f * tw), radius = r, center = Offset(x, y))
    }
}

private fun DrawScope.lightning(time: Float) {
    val cycle = time % 3.6f
    if (cycle >= 0.2f) return
    val flash = if (cycle < 0.09f) 0.42f else 0.16f
    drawRect(Color.White.copy(alpha = flash))
    val bx = size.width * 0.7f
    val bolt = Path().apply {
        moveTo(bx, 8f)
        lineTo(bx - 14f, size.height * 0.45f)
        lineTo(bx - 2f, size.height * 0.45f)
        lineTo(bx - 18f, size.height * 0.9f)
    }
    drawPath(bolt, color = WB.Sun.copy(alpha = 0.9f), style = androidx.compose.ui.graphics.drawscope.Stroke(width = 3f))
}

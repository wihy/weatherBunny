package com.weatherbunny.core.ui

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

/** Design tokens — see DESIGN_SYSTEM.md (§5). */
object WB {
    val Ink = Color(0xFF1A1633)
    val Slate = Color(0xFF6B6588)
    val Muted = Color(0xFF7C7596)
    val Lilac = Color(0xFFF1ECFF)
    val LilacDeep = Color(0xFFE7E0FF)
    val Sun = Color(0xFFFFC93C)
    val SunDeep = Color(0xFFFF9E2C)
    val Coral = Color(0xFFFF7E6B)
    val Mint = Color(0xFF36D6A0)
    val Sky = Color(0xFF36C5FF)
    val SkyDeep = Color(0xFF1FA9F6)
    val Violet = Color(0xFF8B6BFF)
    val VioletDeep = Color(0xFF6B4BE6)
    val Rain = Color(0xFF5566B5)
    val Snow = Color(0xFFBFE9FF)

    val RadiusS = RoundedCornerShape(14.dp)
    val RadiusM = RoundedCornerShape(22.dp)
    val RadiusL = RoundedCornerShape(30.dp)
    val RadiusXL = RoundedCornerShape(40.dp)

    /** Hero gradient for clear sky: sky → violet, vertical. */
    val HeroClear = Brush.verticalGradient(listOf(Sky, Violet))
    val HeroRain = Brush.verticalGradient(listOf(Rain, VioletDeep))
}

private val LightColors = lightColorScheme(
    primary = WB.Violet,
    secondary = WB.Sky,
    background = WB.Lilac,
    surface = Color.White,
    onBackground = WB.Ink,
    onSurface = WB.Ink,
)

@Composable
fun WBTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = LightColors, content = content)
}

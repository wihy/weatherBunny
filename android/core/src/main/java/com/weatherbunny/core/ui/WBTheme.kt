package com.weatherbunny.core.ui

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.weatherbunny.core.R

/** Design tokens — see DESIGN_SYSTEM.md §5 and design/mockups/index.html (v0.7 Bunny Lilac). */
object WB {
    val Ink = Color(0xFF1A1633)
    val Slate = Color(0xFF6B6588)
    val Muted = Color(0xFF7C7596)
    val Lilac = Color(0xFFF1ECFF)
    val LilacDeep = Color(0xFFE7E0FF)
    val Sun = Color(0xFFFFC93C)
    val SunDeep = Color(0xFFFF9E2C)
    val Coral = Color(0xFFFF7E6B)
    val CoralSoft = Color(0xFFFFE9E4)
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
    val RadiusPill = RoundedCornerShape(999.dp)

    val HeroClear = Brush.verticalGradient(listOf(Sky, Violet))
    val HeroPartly = Brush.verticalGradient(listOf(SkyDeep, Violet))
    val HeroCloudy = Brush.verticalGradient(listOf(Slate, VioletDeep))
    val HeroRain = Brush.verticalGradient(listOf(Rain, VioletDeep))
    val HeroSnow = Brush.verticalGradient(listOf(Snow, Sky))
    val HeroStorm = Brush.verticalGradient(listOf(Color(0xFF3E3A66), VioletDeep))
    val HeroFog = Brush.verticalGradient(listOf(Color(0xFF9A98B4), Color(0xFF6E6A92)))
    val HeroNight = Brush.verticalGradient(listOf(Ink, VioletDeep))

    /** condition × isDay → hero gradient (all 7 conditions distinct; design/INTERACTION.md §1). */
    fun heroFor(condition: String, isDay: Boolean = true): Brush {
        if (!isDay) return HeroNight
        return when (condition) {
            "clear" -> HeroClear
            "partly_cloudy" -> HeroPartly
            "cloudy" -> HeroCloudy
            "fog" -> HeroFog
            "rain" -> HeroRain
            "storm" -> HeroStorm
            "snow" -> HeroSnow
            else -> HeroCloudy
        }
    }

    /** Foreground on hero: daytime snow is light → ink; otherwise white. */
    fun heroForeground(condition: String, isDay: Boolean = true): Color =
        if (isDay && condition == "snow") Ink else Color.White

    /** Bunny slice drawable per variant (res/drawable-*, from design/assets). */
    fun bunnyDrawable(variant: String): Int = when (variant) {
        "Sunny" -> R.drawable.bunny_sunny
        "Cloudy" -> R.drawable.bunny_cloudy
        "Rainy" -> R.drawable.bunny_rainy
        "Snowy" -> R.drawable.bunny_snowy
        else -> R.drawable.bunny_sunny
    }

    /** Custom weather icon slice per condition (res/drawable-*, from design/assets/icon-*.svg). */
    fun weatherDrawable(condition: String): Int = when (condition) {
        "clear" -> R.drawable.ic_weather_clear
        "partly_cloudy" -> R.drawable.ic_weather_partly_cloudy
        "cloudy" -> R.drawable.ic_weather_cloudy
        "rain" -> R.drawable.ic_weather_rain
        "storm" -> R.drawable.ic_weather_storm
        "snow" -> R.drawable.ic_weather_snow
        else -> R.drawable.ic_weather_fog
    }

    /** Bunny mascot per variant (emoji fallback, e.g. Glance widget). */
    fun bunnyEmoji(variant: String): String = when (variant) {
        "Sunny" -> "☀️🐰"
        "Cloudy" -> "☁️🐰"
        "Rainy" -> "🌧️🐰"
        "Snowy" -> "⛄️🐰"
        else -> "🐰"
    }

    /** Weather-driven outfit add-ons → coral warn chips. */
    val WarnItems = setOf("雨伞", "保暖靴", "防风外套", "夜间反光挂饰")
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

package com.weatherbunny.core.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * WeatherBunny mascot slice.
 * @param variant one of "Sunny" / "Cloudy" / "Rainy" / "Snowy".
 * Art source: design/assets/bunny-*.svg → core res/drawable-*.
 */
@Composable
fun BunnyMascot(variant: String, size: Dp = 120.dp, modifier: Modifier = Modifier) {
    Image(
        painter = painterResource(id = WB.bunnyDrawable(variant)),
        contentDescription = "WeatherBunny $variant",
        modifier = modifier.size(size),
    )
}

package com.weatherbunny.core.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * Unified custom weather icon (replaces emoji across hourly / daily / detail).
 * @param condition wire string: clear / partly_cloudy / cloudy / rain / storm / snow / fog.
 * Art source: design/assets/icon-*.svg → core res/drawable-*.
 */
@Composable
fun WeatherIcon(condition: String, size: Dp = 26.dp, modifier: Modifier = Modifier) {
    Image(
        painter = painterResource(id = WB.weatherDrawable(condition)),
        contentDescription = condition,
        modifier = modifier.size(size),
    )
}

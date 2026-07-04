package com.weatherbunny.feature.home

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.weatherbunny.core.ui.BunnyMascot
import com.weatherbunny.core.ui.WB
import com.weatherbunny.core.ui.WeatherBackdrop
import com.weatherbunny.core.ui.WeatherIcon
import kotlin.math.roundToInt

@Composable
fun HomeScreen(viewModel: HomeViewModel = viewModel()) {
    val state by viewModel.state.collectAsState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(WB.Lilac)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        HeroCard(state = state, onRetry = viewModel::load)

        (state as? HomeUiState.Ready)?.let { s ->
            OutfitCard(
                bunnyVariant = s.weather.outfit.bunnyVariant,
                titleZh = s.weather.outfit.titleZh,
                items = s.weather.outfit.items,
            )
            HourlyStrip(hourly = s.hourly, hourlyIsReal = s.hourlyIsReal)
        }
    }
}

@Composable
fun HeroCard(state: HomeUiState, onRetry: () -> Unit) {
    val condition = (state as? HomeUiState.Ready)?.weather?.condition ?: "clear"
    val isDay = (state as? HomeUiState.Ready)?.weather?.isDay ?: true
    val fg = WB.heroForeground(condition, isDay)

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(WB.RadiusXL)
            .background(WB.heroFor(condition, isDay)),
    ) {
        if (state is HomeUiState.Ready) {
            // Animated atmosphere layer + mascot (design/INTERACTION.md §1-2).
            WeatherBackdrop(condition, isDay, Modifier.matchParentSize())
            BunnyMascot(
                variant = state.weather.outfit.bunnyVariant,
                size = 88.dp,
                modifier = Modifier
                    .align(Alignment.BottomEnd)
                    .padding(end = 6.dp, bottom = 2.dp),
            )
        }
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 34.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            when (state) {
                is HomeUiState.Loading -> CircularProgressIndicator(color = Color.White)
                is HomeUiState.Error -> {
                    Text(state.message, color = Color.White)
                    Button(
                        onClick = onRetry,
                        shape = WB.RadiusPill,
                        colors = ButtonDefaults.buttonColors(
                            containerColor = Color.White,
                            contentColor = WB.VioletDeep,
                        ),
                    ) { Text("重试", fontWeight = FontWeight.Bold) }
                }
                is HomeUiState.Ready -> {
                    Text(state.weather.city, color = fg.copy(alpha = 0.95f),
                        style = MaterialTheme.typography.titleMedium)
                    Text("${state.weather.temp.roundToInt()}°", color = fg,
                        fontSize = 80.sp, fontWeight = FontWeight.SemiBold)
                    Text(
                        "${conditionLabel(state.weather.condition)} · 风 ${state.weather.windKph.roundToInt()} km/h",
                        color = fg.copy(alpha = 0.9f),
                        style = MaterialTheme.typography.bodySmall,
                    )
                    val high = state.weather.high
                    val low = state.weather.low
                    if (high != null && low != null) {
                        Row(
                            modifier = Modifier
                                .clip(WB.RadiusPill)
                                .background(fg.copy(alpha = 0.18f))
                                .padding(horizontal = 12.dp, vertical = 5.dp),
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            Text("↑${high.roundToInt()}°", color = fg,
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = FontWeight.Bold)
                            Text("↓${low.roundToInt()}°", color = fg,
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun OutfitCard(bunnyVariant: String, titleZh: String, items: List<String>) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(WB.RadiusM)
            .background(Color.White)
            .padding(16.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        BunnyMascot(variant = bunnyVariant, size = 52.dp)
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text(titleZh, style = MaterialTheme.typography.titleMedium, color = WB.Ink)
            LazyRow(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                items(items) { item -> OutfitChip(item) }
            }
        }
    }
}

@Composable
fun OutfitChip(item: String) {
    val warn = item in WB.WarnItems
    Text(
        item,
        modifier = Modifier
            .clip(WB.RadiusPill)
            .background(if (warn) WB.CoralSoft else WB.Lilac)
            .padding(horizontal = 10.dp, vertical = 4.dp),
        style = MaterialTheme.typography.labelMedium,
        fontWeight = FontWeight.Bold,
        color = if (warn) WB.Coral else WB.VioletDeep,
    )
}

@Composable
fun HourlyStrip(hourly: List<com.weatherbunny.core.net.HourlyDto>, hourlyIsReal: Boolean) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(WB.RadiusM)
            .background(Color.White)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Row(modifier = Modifier.fillMaxWidth()) {
            Text("逐时预报", style = MaterialTheme.typography.titleSmall, color = WB.Ink)
        }
        LazyRow(horizontalArrangement = Arrangement.spacedBy(14.dp)) {
            itemsIndexed(hourly) { index, point ->
                val isNow = index == 0 && hourlyIsReal
                Column(
                    modifier = if (isNow) {
                        Modifier
                            .clip(WB.RadiusS)
                            .background(WB.Lilac)
                            .padding(horizontal = 8.dp, vertical = 6.dp)
                    } else {
                        Modifier
                    },
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(4.dp),
                ) {
                    Text(
                        if (isNow) "现在" else point.time.takeLast(5),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = if (isNow) WB.Violet else WB.Muted,
                    )
                    WeatherIcon(condition = point.condition, size = 26.dp)
                    Text("${point.tempC.roundToInt()}°",
                        style = MaterialTheme.typography.titleSmall, color = WB.Ink)
                }
            }
        }
    }
}

fun conditionLabel(condition: String): String = when (condition) {
    "clear" -> "晴"
    "partly_cloudy" -> "多云转晴"
    "cloudy" -> "多云"
    "rain" -> "雨"
    "storm" -> "雷暴"
    "snow" -> "雪"
    else -> "雾"
}

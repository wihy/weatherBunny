package com.weatherbunny.feature.home

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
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
import com.weatherbunny.core.ui.WB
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
        // Hero card
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(WB.RadiusXL)
                .background(WB.HeroClear)
                .padding(vertical = 36.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            when (val s = state) {
                is HomeUiState.Loading -> CircularProgressIndicator(color = Color.White)
                is HomeUiState.Error -> Text(s.message, color = Color.White)
                is HomeUiState.Ready -> {
                    Text(s.weather.city, color = Color.White,
                        style = MaterialTheme.typography.titleMedium)
                    Text("${s.weather.temp.roundToInt()}°", color = Color.White,
                        fontSize = 80.sp, fontWeight = FontWeight.Bold)
                    Text(conditionLabel(s.weather.condition),
                        color = Color.White.copy(alpha = 0.9f))
                }
            }
        }

        // Outfit card
        (state as? HomeUiState.Ready)?.let { s ->
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(WB.RadiusM)
                    .background(Color.White)
                    .padding(20.dp),
            ) {
                Text("🐰 ${s.weather.outfit.titleZh}",
                    style = MaterialTheme.typography.titleMedium, color = WB.Ink)
                Text(s.weather.outfit.items.joinToString(" · "),
                    style = MaterialTheme.typography.bodyMedium, color = WB.Slate)
            }

            // Hourly strip (real data with synthesized fallback)
            LazyRow(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(WB.RadiusM)
                    .background(Color.White)
                    .padding(16.dp),
                horizontalArrangement = Arrangement.spacedBy(18.dp),
            ) {
                items(s.hourly) { point ->
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(point.time.takeLast(5),
                            style = MaterialTheme.typography.labelSmall, color = WB.Muted)
                        Text("${point.tempC.roundToInt()}°",
                            style = MaterialTheme.typography.titleSmall, color = WB.Ink)
                    }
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

package com.weatherbunny.feature.cities

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.weatherbunny.core.ui.WB
import com.weatherbunny.feature.home.HomeUiState
import com.weatherbunny.feature.home.HomeViewModel
import com.weatherbunny.feature.home.conditionLabel
import kotlin.math.roundToInt

@Composable
fun CityDetailScreen(city: String, onBack: () -> Unit) {
    val viewModel = remember(city) { HomeViewModel(city = city) }
    val state by viewModel.state.collectAsState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(WB.Lilac)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        TextButton(onClick = onBack) { Text("← 返回") }
        (state as? HomeUiState.Ready)?.let { s ->
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(WB.RadiusL)
                    .background(WB.HeroClear)
                    .padding(vertical = 30.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(s.weather.city, color = Color.White,
                    style = MaterialTheme.typography.titleMedium)
                Text("${s.weather.temp.roundToInt()}°", color = Color.White,
                    fontSize = 60.sp, fontWeight = FontWeight.Bold)
                Text(conditionLabel(s.weather.condition),
                    color = Color.White.copy(alpha = 0.9f))
                Text("🐰 ${s.weather.outfit.titleZh}", color = Color.White)
            }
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

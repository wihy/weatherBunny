package com.weatherbunny.feature.cities

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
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
import com.weatherbunny.feature.home.HourlyStrip
import com.weatherbunny.feature.home.OutfitCard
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
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        TextButton(onClick = onBack) { Text("← 城市", color = WB.Violet) }

        (state as? HomeUiState.Ready)?.let { s ->
            val fg = WB.heroForeground(s.weather.condition, s.weather.isDay)
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(WB.RadiusL)
                    .background(WB.heroFor(s.weather.condition, s.weather.isDay))
                    .padding(vertical = 28.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(4.dp),
            ) {
                Text(s.weather.city, color = fg.copy(alpha = 0.95f),
                    style = MaterialTheme.typography.titleMedium)
                Text("${s.weather.temp.roundToInt()}°", color = fg,
                    fontSize = 60.sp, fontWeight = FontWeight.SemiBold)
                Text(conditionLabel(s.weather.condition), color = fg.copy(alpha = 0.9f))
                val high = s.weather.high
                val low = s.weather.low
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
            OutfitCard(
                bunnyVariant = s.weather.outfit.bunnyVariant,
                titleZh = s.weather.outfit.titleZh,
                items = s.weather.outfit.items,
            )
            HourlyStrip(hourly = s.hourly, hourlyIsReal = s.hourlyIsReal)
        }
    }
}

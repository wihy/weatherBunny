package com.weatherbunny.feature.settings

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.weatherbunny.core.ui.WB

@Composable
fun SettingsScreen() {
    var fahrenheit by remember { mutableStateOf(false) }
    var dailyPush by remember { mutableStateOf(true) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(WB.Lilac)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Text("设置", style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold, color = WB.Ink)

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(WB.RadiusM)
                .background(Color.White)
                .padding(horizontal = 16.dp, vertical = 4.dp),
        ) {
            SettingRow(icon = "°", iconBg = WB.Sky, label = "使用华氏度") {
                Switch(checked = fahrenheit, onCheckedChange = { fahrenheit = it })
            }
            SettingRow(icon = "🔔", iconBg = WB.Coral, label = "每日穿搭提醒") {
                Switch(checked = dailyPush, onCheckedChange = { dailyPush = it })
            }
        }

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(WB.RadiusM)
                .background(Color.White)
                .padding(horizontal = 16.dp, vertical = 4.dp),
        ) {
            SettingRow(icon = "🐰", iconBg = WB.Mint, label = "关于 WeatherBunny") {
                Text("0.7.0", style = MaterialTheme.typography.labelMedium, color = WB.Muted)
            }
        }
    }
}

@Composable
private fun SettingRow(
    icon: String,
    iconBg: Color,
    label: String,
    trailing: @Composable () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 9.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Box(
            modifier = Modifier
                .size(28.dp)
                .clip(RoundedCornerShape(9.dp))
                .background(iconBg),
            contentAlignment = Alignment.Center,
        ) {
            Text(icon, color = Color.White, style = MaterialTheme.typography.labelMedium)
        }
        Text(label, style = MaterialTheme.typography.bodyLarge,
            fontWeight = FontWeight.SemiBold, color = WB.Ink)
        Spacer(modifier = Modifier.weight(1f))
        trailing()
    }
}

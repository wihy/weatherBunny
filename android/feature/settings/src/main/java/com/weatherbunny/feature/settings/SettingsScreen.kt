package com.weatherbunny.feature.settings

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.weight
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.weatherbunny.core.ui.WB

@Composable
fun SettingsScreen() {
    var fahrenheit by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(WB.Lilac)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(WB.RadiusM)
                .background(Color.White)
                .padding(20.dp),
        ) {
            Row {
                Text("使用华氏度", style = MaterialTheme.typography.bodyLarge, color = WB.Ink)
                Spacer(modifier = Modifier.weight(1f))
                Switch(checked = fahrenheit, onCheckedChange = { fahrenheit = it })
            }
        }
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(WB.RadiusM)
                .background(Color.White)
                .padding(20.dp),
        ) {
            Text("版本 0.6.0", style = MaterialTheme.typography.bodyMedium, color = WB.Muted)
        }
    }
}

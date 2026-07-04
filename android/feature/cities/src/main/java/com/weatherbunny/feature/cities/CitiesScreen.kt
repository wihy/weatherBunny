package com.weatherbunny.feature.cities

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.weight
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.weatherbunny.core.ui.WB

/** Cities tab: search + in-tab navigation to a city detail. */
@Composable
fun CitiesScreen(viewModel: CitiesViewModel = viewModel()) {
    val state by viewModel.state.collectAsState()

    val selected = state.selectedCity
    if (selected != null) {
        CityDetailScreen(city = selected, onBack = { viewModel.select(null) })
        return
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(WB.Lilac)
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        OutlinedTextField(
            value = state.query,
            onValueChange = viewModel::search,
            modifier = Modifier.fillMaxWidth(),
            placeholder = { Text("搜索城市(中/英文)") },
            shape = WB.RadiusPill,
        )
        if (state.results.isEmpty() && state.query.isNotBlank()) {
            Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text("☁️🐰", fontSize = 48.sp)
                    Text("没找到「${state.query}」",
                        style = MaterialTheme.typography.titleSmall, color = WB.Ink)
                    Text("试试中文名或完整英文名",
                        style = MaterialTheme.typography.bodySmall, color = WB.Muted)
                }
            }
        } else {
            LazyColumn {
                items(state.results) { city ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { viewModel.select(city.name) }
                            .padding(vertical = 14.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                    ) {
                        Text(city.nameZh.ifEmpty { city.name },
                            style = MaterialTheme.typography.bodyLarge,
                            fontWeight = FontWeight.Bold, color = WB.Ink)
                        Text(city.name,
                            style = MaterialTheme.typography.labelSmall, color = WB.Muted)
                        Spacer(modifier = Modifier.weight(1f))
                        Text(
                            city.country,
                            modifier = Modifier
                                .clip(WB.RadiusPill)
                                .background(WB.LilacDeep)
                                .padding(horizontal = 8.dp, vertical = 3.dp),
                            style = MaterialTheme.typography.labelSmall,
                            color = WB.Muted,
                        )
                    }
                }
            }
        }
    }
}

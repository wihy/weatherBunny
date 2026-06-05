package com.weatherbunny.feature.cities

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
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
    ) {
        OutlinedTextField(
            value = state.query,
            onValueChange = viewModel::search,
            modifier = Modifier.fillMaxWidth(),
            placeholder = { Text("搜索城市") },
        )
        LazyColumn {
            items(state.results) { city ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { viewModel.select(city.name) }
                        .padding(vertical = 14.dp),
                ) {
                    Text(city.nameZh.ifEmpty { city.name },
                        style = MaterialTheme.typography.bodyLarge, color = WB.Ink)
                    Spacer(modifier = Modifier.weight(1f))
                    Text(city.country,
                        style = MaterialTheme.typography.bodySmall, color = WB.Muted)
                }
            }
        }
    }
}

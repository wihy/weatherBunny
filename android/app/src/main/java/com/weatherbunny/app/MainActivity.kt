package com.weatherbunny.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.LocationCity
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Timeline
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import com.weatherbunny.core.ui.WBTheme
import com.weatherbunny.feature.cities.CitiesScreen
import com.weatherbunny.feature.forecast.ForecastScreen
import com.weatherbunny.feature.home.HomeScreen
import com.weatherbunny.feature.settings.SettingsScreen

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            WBTheme {
                WeatherBunnyApp()
            }
        }
    }
}

private data class Tab(val label: String, val icon: @Composable () -> Unit)

@Composable
fun WeatherBunnyApp() {
    var selected by remember { mutableIntStateOf(0) }
    val tabs = listOf(
        Tab("今天") { Icon(Icons.Filled.WbSunny, contentDescription = null) },
        Tab("预报") { Icon(Icons.Filled.Timeline, contentDescription = null) },
        Tab("城市") { Icon(Icons.Filled.LocationCity, contentDescription = null) },
        Tab("设置") { Icon(Icons.Filled.Settings, contentDescription = null) },
    )

    Scaffold(
        bottomBar = {
            NavigationBar {
                tabs.forEachIndexed { index, tab ->
                    NavigationBarItem(
                        selected = selected == index,
                        onClick = { selected = index },
                        icon = tab.icon,
                        label = { Text(tab.label) },
                    )
                }
            }
        },
    ) { padding ->
        val modifier = Modifier.padding(padding)
        when (selected) {
            0 -> HomeScreen()
            1 -> ForecastScreen()
            2 -> CitiesScreen()
            else -> SettingsScreen()
        }
    }
}

package com.weatherbunny.widget

import android.content.Context
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Column
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.padding
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.weatherbunny.core.data.WeatherRepository
import kotlin.math.roundToInt

class WeatherGlanceWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = WeatherGlanceWidget()
}

class WeatherGlanceWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val weather = WeatherRepository().weather("Beijing").getOrNull()
        provideContent {
            Column(
                modifier = GlanceModifier
                    .fillMaxSize()
                    .background(Color(0xFF8B6BFF))
                    .padding(16.dp),
            ) {
                if (weather != null) {
                    Text(weather.city,
                        style = TextStyle(color = ColorProvider(Color.White), fontSize = 12.sp))
                    Text("${weather.temp.roundToInt()}°",
                        style = TextStyle(color = ColorProvider(Color.White), fontSize = 34.sp))
                    Text("🐰 ${weather.outfit.titleZh}",
                        style = TextStyle(color = ColorProvider(Color.White), fontSize = 12.sp))
                } else {
                    Text("WeatherBunny",
                        style = TextStyle(color = ColorProvider(Color.White), fontSize = 14.sp))
                }
            }
        }
    }
}

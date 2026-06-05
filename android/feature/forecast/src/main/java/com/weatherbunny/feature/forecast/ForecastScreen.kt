package com.weatherbunny.feature.forecast

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.weight
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.weatherbunny.core.net.HourlyDto
import com.weatherbunny.core.ui.WB
import kotlin.math.roundToInt

@Composable
fun ForecastScreen(viewModel: ForecastViewModel = viewModel()) {
    val state by viewModel.state.collectAsState()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(WB.Lilac)
            .verticalScroll(rememberScrollState())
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
            Text("24 小时温度", style = MaterialTheme.typography.titleMedium, color = WB.Ink)
            TemperatureCurve(points = state.hourly,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(200.dp))
        }

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(WB.RadiusM)
                .background(Color.White)
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Text("7 日预报", style = MaterialTheme.typography.titleMedium, color = WB.Ink)
            if (state.daily.isEmpty()) {
                Text("此数据源暂不提供 7 日预报",
                    style = MaterialTheme.typography.bodySmall, color = WB.Muted)
            }
            state.daily.forEach { day ->
                Row(modifier = Modifier.fillMaxWidth()) {
                    Text(day.date, style = MaterialTheme.typography.bodyMedium, color = WB.Slate)
                    Spacer(modifier = Modifier.weight(1f))
                    Text("${day.lowC.roundToInt()}° ~ ${day.highC.roundToInt()}°",
                        style = MaterialTheme.typography.bodyMedium, color = WB.Ink)
                }
            }
        }
    }
}

/** Smooth temperature curve drawn on a Canvas. */
@Composable
fun TemperatureCurve(points: List<HourlyDto>, modifier: Modifier = Modifier) {
    Canvas(modifier = modifier) {
        if (points.size < 2) return@Canvas
        val temps = points.map { it.tempC }
        val minT = temps.min()
        val maxT = temps.max()
        val span = (maxT - minT).takeIf { it > 0.01 } ?: 1.0
        val stepX = size.width / (points.size - 1)
        val coords = points.mapIndexed { index, point ->
            Offset(
                x = index * stepX,
                y = (size.height * (1 - 0.8 * (point.tempC - minT) / span) - size.height * 0.1f)
                    .toFloat(),
            )
        }
        val path = Path().apply {
            moveTo(coords.first().x, coords.first().y)
            for (i in 1 until coords.size) {
                val previous = coords[i - 1]
                val current = coords[i]
                val midX = (previous.x + current.x) / 2
                cubicTo(midX, previous.y, midX, current.y, current.x, current.y)
            }
        }
        drawPath(path, color = WB.Violet, style = Stroke(width = 6f))
    }
}

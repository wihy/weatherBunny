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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.weatherbunny.core.net.HourlyDto
import com.weatherbunny.core.ui.WB
import com.weatherbunny.core.ui.WeatherIcon
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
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
                .padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Row(modifier = Modifier.fillMaxWidth()) {
                Text("24 小时温度", style = MaterialTheme.typography.titleMedium, color = WB.Ink)
                Spacer(modifier = Modifier.weight(1f))
                if (state.hourly.isNotEmpty()) {
                    val high = state.hourly.maxOf { it.tempC }.roundToInt()
                    val low = state.hourly.minOf { it.tempC }.roundToInt()
                    Text("↑${high}° ↓${low}°",
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.Bold, color = WB.Violet)
                }
            }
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
                .padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Text("7 日预报", style = MaterialTheme.typography.titleMedium, color = WB.Ink)
            if (state.daily.isEmpty()) {
                Text("此数据源暂不提供 7 日预报,切换 open-meteo 后可用",
                    style = MaterialTheme.typography.bodySmall, color = WB.Muted)
            }
            state.daily.forEachIndexed { index, day ->
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        if (index == 0) "今天" else weekdayLabel(day.date),
                        modifier = Modifier.width(48.dp),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Bold, color = WB.Slate,
                    )
                    WeatherIcon(condition = day.condition, size = 24.dp)
                    Spacer(modifier = Modifier.weight(1f))
                    Text("${day.lowC.roundToInt()}° ~ ${day.highC.roundToInt()}°",
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.SemiBold, color = WB.Ink)
                }
            }
        }
    }
}

/** "2026-06-06" → "周六". */
fun weekdayLabel(date: String): String = try {
    val parsed = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(date)
    val names = arrayOf("周日", "周一", "周二", "周三", "周四", "周五", "周六")
    val cal = Calendar.getInstance().apply { time = parsed!! }
    names[cal.get(Calendar.DAY_OF_WEEK) - 1]
} catch (e: Exception) {
    date.takeLast(5)
}

/** Smooth temperature curve with a violet gradient fill underneath. */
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
            val ratio = ((point.tempC - minT) / span).toFloat() // 0..1
            Offset(
                x = index * stepX,
                y = size.height * (0.9f - 0.8f * ratio),
            )
        }
        val line = Path().apply {
            moveTo(coords.first().x, coords.first().y)
            for (i in 1 until coords.size) {
                val previous = coords[i - 1]
                val current = coords[i]
                val midX = (previous.x + current.x) / 2
                cubicTo(midX, previous.y, midX, current.y, current.x, current.y)
            }
        }
        val area = Path().apply {
            addPath(line)
            lineTo(coords.last().x, size.height)
            lineTo(coords.first().x, size.height)
            close()
        }
        drawPath(
            area,
            brush = Brush.verticalGradient(
                listOf(WB.Violet.copy(alpha = 0.35f), WB.Violet.copy(alpha = 0f)),
            ),
        )
        drawPath(line, color = WB.Violet, style = Stroke(width = 8f))
    }
}

package com.weatherbunny.feature.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.weatherbunny.core.data.WeatherRepository
import com.weatherbunny.core.net.HourlyDto
import com.weatherbunny.core.net.WeatherDto
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch
import kotlin.math.PI
import kotlin.math.sin

sealed interface HomeUiState {
    data object Loading : HomeUiState
    data class Error(val message: String) : HomeUiState
    data class Ready(
        val weather: WeatherDto,
        val hourly: List<HourlyDto>,
        /** false when hourly is the synthesized fallback (no "now" highlight). */
        val hourlyIsReal: Boolean = true,
    ) : HomeUiState
}

class HomeViewModel(
    private val repository: WeatherRepository = WeatherRepository(),
    var city: String = "Beijing",
) : ViewModel() {

    private val _state = MutableStateFlow<HomeUiState>(HomeUiState.Loading)
    val state: StateFlow<HomeUiState> = _state

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            _state.value = HomeUiState.Loading
            val weatherDeferred = async { repository.weather(city) }
            val forecastDeferred = async { repository.forecast(city) }
            val weather = weatherDeferred.await().getOrNull()
            if (weather == null) {
                _state.value = HomeUiState.Error("天气加载失败,请稍后再试")
                return@launch
            }
            val real = forecastDeferred.await().getOrNull()?.hourly
            _state.value = HomeUiState.Ready(
                weather = weather,
                hourly = real ?: fallbackHourly(weather),
                hourlyIsReal = real != null,
            )
        }
    }

    /** Synthesized hourly curve when /v1/forecast returns 501 (fake provider). */
    private fun fallbackHourly(weather: WeatherDto): List<HourlyDto> =
        (0 until 24).map { hour ->
            HourlyDto(
                time = "T%02d:00".format(hour),
                tempC = weather.temp + 3 * sin((hour - 6) / 24.0 * 2 * PI),
                condition = weather.condition,
            )
        }
}

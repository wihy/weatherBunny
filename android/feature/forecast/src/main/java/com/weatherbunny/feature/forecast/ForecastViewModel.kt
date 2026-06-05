package com.weatherbunny.feature.forecast

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.weatherbunny.core.data.WeatherRepository
import com.weatherbunny.core.net.DailyDto
import com.weatherbunny.core.net.HourlyDto
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

data class ForecastUiState(
    val hourly: List<HourlyDto> = emptyList(),
    val daily: List<DailyDto> = emptyList(),
)

class ForecastViewModel(
    private val repository: WeatherRepository = WeatherRepository(),
    var city: String = "Beijing",
) : ViewModel() {

    private val _state = MutableStateFlow(ForecastUiState())
    val state: StateFlow<ForecastUiState> = _state

    init {
        viewModelScope.launch {
            repository.forecast(city).getOrNull()?.let {
                _state.value = ForecastUiState(hourly = it.hourly, daily = it.daily)
            }
        }
    }
}

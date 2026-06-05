package com.weatherbunny.feature.cities

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.weatherbunny.core.data.WeatherRepository
import com.weatherbunny.core.net.CityDto
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class CitiesUiState(
    val query: String = "",
    val results: List<CityDto> = emptyList(),
    val selectedCity: String? = null,
)

class CitiesViewModel(
    private val repository: WeatherRepository = WeatherRepository(),
) : ViewModel() {

    private val _state = MutableStateFlow(CitiesUiState())
    val state: StateFlow<CitiesUiState> = _state
    private var searchJob: Job? = null

    fun search(query: String) {
        _state.update { it.copy(query = query) }
        searchJob?.cancel()
        if (query.isBlank()) {
            _state.update { it.copy(results = emptyList()) }
            return
        }
        searchJob = viewModelScope.launch {
            delay(250) // debounce
            val results = repository.searchCities(query).getOrDefault(emptyList())
            _state.update { it.copy(results = results) }
        }
    }

    fun select(city: String?) {
        _state.update { it.copy(selectedCity = city) }
    }
}

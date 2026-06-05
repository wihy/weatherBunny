package com.weatherbunny.core.data

import com.weatherbunny.core.net.ForecastDto
import com.weatherbunny.core.net.WeatherApi
import com.weatherbunny.core.net.WeatherDto

class WeatherRepository(private val api: WeatherApi = WeatherApi.create()) {

    suspend fun weather(city: String, unit: String = "c"): Result<WeatherDto> =
        runCatching { api.weather(city, unit) }

    /** Forecast may legitimately be unavailable (fake provider → HTTP 501). */
    suspend fun forecast(city: String): Result<ForecastDto> =
        runCatching { api.forecast(city) }

    suspend fun searchCities(q: String) = runCatching { api.searchCities(q).results }
}

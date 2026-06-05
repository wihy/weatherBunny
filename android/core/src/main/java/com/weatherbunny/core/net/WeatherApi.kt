package com.weatherbunny.core.net

import com.google.gson.annotations.SerializedName
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.http.GET
import retrofit2.http.Query

data class OutfitDto(
    @SerializedName("bunny_variant") val bunnyVariant: String,
    @SerializedName("title_zh") val titleZh: String,
    @SerializedName("title_en") val titleEn: String,
    val items: List<String>,
)

data class WeatherDto(
    val city: String,
    val temp: Double,
    val unit: String,
    val condition: String,
    @SerializedName("wind_kph") val windKph: Double,
    @SerializedName("is_day") val isDay: Boolean,
    val high: Double?,
    val low: Double?,
    val outfit: OutfitDto,
)

data class HourlyDto(
    val time: String,
    @SerializedName("temp_c") val tempC: Double,
    val condition: String,
)

data class DailyDto(
    val date: String,
    @SerializedName("high_c") val highC: Double,
    @SerializedName("low_c") val lowC: Double,
    val condition: String,
)

data class ForecastDto(val city: String, val hourly: List<HourlyDto>, val daily: List<DailyDto>)

data class CityDto(
    val name: String,
    @SerializedName("name_zh") val nameZh: String,
    val country: String,
)

data class CitySearchDto(val results: List<CityDto>)

interface WeatherApi {
    @GET("v1/weather")
    suspend fun weather(@Query("city") city: String, @Query("unit") unit: String = "c"): WeatherDto

    @GET("v1/forecast")
    suspend fun forecast(@Query("city") city: String): ForecastDto

    @GET("v1/cities/search")
    suspend fun searchCities(@Query("q") q: String, @Query("limit") limit: Int = 8): CitySearchDto

    companion object {
        // 10.0.2.2 = host loopback from the Android emulator
        fun create(baseUrl: String = "http://10.0.2.2:8000/"): WeatherApi =
            Retrofit.Builder()
                .baseUrl(baseUrl)
                .addConverterFactory(GsonConverterFactory.create())
                .build()
                .create(WeatherApi::class.java)
    }
}

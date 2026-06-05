package com.weatherbunny.core.domain

/** 1:1 port of server/app/domain/outfit.py — keep both in sync. */

enum class Condition(val wire: String) {
    CLEAR("clear"),
    PARTLY_CLOUDY("partly_cloudy"),
    CLOUDY("cloudy"),
    RAIN("rain"),
    STORM("storm"),
    SNOW("snow"),
    FOG("fog");

    companion object {
        fun fromWire(value: String): Condition =
            entries.firstOrNull { it.wire == value } ?: CLOUDY
    }
}

enum class BunnyVariant(val wire: String) {
    SUNNY("Sunny"), CLOUDY("Cloudy"), RAINY("Rainy"), SNOWY("Snowy")
}

data class OutfitRecommendation(
    val bunnyVariant: BunnyVariant,
    val titleZh: String,
    val titleEn: String,
    val items: List<String>,
)

object OutfitEngine {
    const val WINDY_KPH = 30.0

    fun bunnyFor(condition: Condition): BunnyVariant = when (condition) {
        Condition.CLEAR -> BunnyVariant.SUNNY
        Condition.PARTLY_CLOUDY, Condition.CLOUDY, Condition.FOG -> BunnyVariant.CLOUDY
        Condition.RAIN, Condition.STORM -> BunnyVariant.RAINY
        Condition.SNOW -> BunnyVariant.SNOWY
    }

    fun recommend(
        tempC: Double,
        condition: Condition,
        windKph: Double = 0.0,
        isDay: Boolean = true,
    ): OutfitRecommendation {
        val (titleZh, titleEn, base) = when {
            tempC <= 0 -> Triple("厚羽绒服天", "Heavy down jacket day",
                listOf("羽绒服", "围巾", "手套", "毛线帽"))
            tempC <= 10 -> Triple("外套天", "Coat day", listOf("外套", "长裤", "薄围巾"))
            tempC <= 18 -> Triple("薄外套天", "Light jacket day", listOf("薄外套", "长袖", "长裤"))
            tempC <= 25 -> Triple("长袖T恤天", "Long sleeve day", listOf("长袖或T恤", "休闲裤"))
            else -> Triple("短袖短裤天", "Shorts day", listOf("短袖", "短裤", "防晒霜"))
        }
        val items = base.toMutableList()
        if (condition == Condition.RAIN || condition == Condition.STORM) items += "雨伞"
        if (condition == Condition.SNOW) items += "保暖靴"
        if (windKph >= WINDY_KPH) items += "防风外套"
        if (!isDay) items += "夜间反光挂饰"
        return OutfitRecommendation(bunnyFor(condition), titleZh, titleEn, items)
    }
}

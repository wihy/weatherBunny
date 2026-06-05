"""Pure outfit recommendation engine."""
from dataclasses import dataclass
from enum import Enum


class Condition(str, Enum):
    CLEAR = "clear"
    PARTLY_CLOUDY = "partly_cloudy"
    CLOUDY = "cloudy"
    RAIN = "rain"
    STORM = "storm"
    SNOW = "snow"
    FOG = "fog"


SEVERITY = {
    Condition.CLEAR: 0,
    Condition.PARTLY_CLOUDY: 1,
    Condition.CLOUDY: 2,
    Condition.FOG: 3,
    Condition.RAIN: 4,
    Condition.SNOW: 5,
    Condition.STORM: 6,
}


class BunnyVariant(str, Enum):
    SUNNY = "Sunny"
    CLOUDY = "Cloudy"
    RAINY = "Rainy"
    SNOWY = "Snowy"


_BUNNY_BY_CONDITION = {
    Condition.CLEAR: BunnyVariant.SUNNY,
    Condition.PARTLY_CLOUDY: BunnyVariant.CLOUDY,
    Condition.CLOUDY: BunnyVariant.CLOUDY,
    Condition.FOG: BunnyVariant.CLOUDY,
    Condition.RAIN: BunnyVariant.RAINY,
    Condition.STORM: BunnyVariant.RAINY,
    Condition.SNOW: BunnyVariant.SNOWY,
}


@dataclass(frozen=True)
class OutfitRecommendation:
    bunny_variant: BunnyVariant
    title_zh: str
    title_en: str
    items: tuple


def bunny_for(condition: Condition) -> BunnyVariant:
    return _BUNNY_BY_CONDITION[condition]


WINDY_KPH = 30.0


def recommend(temp_c: float, condition: Condition, wind_kph: float = 0.0,
              is_day: bool = True) -> OutfitRecommendation:
    if temp_c <= 0:
        title_zh, title_en = "厚羽绒服天", "Heavy down jacket day"
        items = ["羽绒服", "围巾", "手套", "毛线帽"]
    elif temp_c <= 10:
        title_zh, title_en = "外套天", "Coat day"
        items = ["外套", "长裤", "薄围巾"]
    elif temp_c <= 18:
        title_zh, title_en = "薄外套天", "Light jacket day"
        items = ["薄外套", "长袖", "长裤"]
    elif temp_c <= 25:
        title_zh, title_en = "长袖T恤天", "Long sleeve day"
        items = ["长袖或T恤", "休闲裤"]
    else:
        title_zh, title_en = "短袖短裤天", "Shorts day"
        items = ["短袖", "短裤", "防晒霜"]

    if condition in (Condition.RAIN, Condition.STORM):
        items.append("雨伞")
    if condition is Condition.SNOW:
        items.append("保暖靴")
    if wind_kph >= WINDY_KPH:
        items.append("防风外套")
    if not is_day:
        items.append("夜间反光挂饰")

    return OutfitRecommendation(
        bunny_variant=bunny_for(condition),
        title_zh=title_zh,
        title_en=title_en,
        items=tuple(items),
    )

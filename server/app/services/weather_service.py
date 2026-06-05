from ..domain.models import CurrentWeather
from ..domain.outfit import recommend


def c_to_f(temp_c: float) -> float:
    return round(temp_c * 9.0 / 5.0 + 32.0, 1)


def _convert(value: float | None, unit: str) -> float | None:
    if value is None:
        return None
    return value if unit == "c" else c_to_f(value)


def build_snapshot(provider, cache, city: str, unit: str = "c") -> dict:
    key = f"weather:{city.strip().lower()}"
    current: CurrentWeather | None = cache.get(key)
    if current is None:
        current = provider.get_current(city)
        cache.set(key, current)

    outfit = recommend(current.temp_c, current.condition,
                       current.wind_kph, current.is_day)
    return {
        "city": current.city,
        "temp": _convert(current.temp_c, unit),
        "unit": unit,
        "condition": current.condition.value,
        "wind_kph": current.wind_kph,
        "is_day": current.is_day,
        "high": _convert(current.high_c, unit),
        "low": _convert(current.low_c, unit),
        "outfit": {
            "bunny_variant": outfit.bunny_variant.value,
            "title_zh": outfit.title_zh,
            "title_en": outfit.title_en,
            "items": list(outfit.items),
        },
    }

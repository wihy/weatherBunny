"""Deterministic provider used as the default (and in tests)."""
from ..domain.models import CurrentWeather
from ..domain.outfit import Condition
from .errors import CityNotFound

_TABLE = {
    "beijing": (22.0, Condition.CLEAR, 12.0, True, 26.0, 18.0),
    "shanghai": (18.0, Condition.RAIN, 20.0, True, 21.0, 15.0),
    "shenzhen": (28.0, Condition.PARTLY_CLOUDY, 14.0, True, 31.0, 25.0),
    "harbin": (-8.0, Condition.SNOW, 25.0, True, -4.0, -12.0),
    "london": (12.0, Condition.CLOUDY, 18.0, False, 14.0, 9.0),
    "tokyo": (20.0, Condition.PARTLY_CLOUDY, 8.0, True, 23.0, 17.0),
}


class FakeProvider:
    def get_current(self, city: str) -> CurrentWeather:
        key = city.strip().lower()
        if key not in _TABLE:
            raise CityNotFound(city)
        temp, cond, wind, is_day, high, low = _TABLE[key]
        return CurrentWeather(city=city.strip().title(), temp_c=temp, condition=cond,
                              wind_kph=wind, is_day=is_day, high_c=high, low_c=low)

    def get_forecast(self, city: str):
        raise NotImplementedError("fake provider does not support forecasts")

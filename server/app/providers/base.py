from typing import Protocol

from ..domain.models import CurrentWeather, Forecast


class WeatherProvider(Protocol):
    def get_current(self, city: str) -> CurrentWeather: ...

    def get_forecast(self, city: str) -> Forecast: ...

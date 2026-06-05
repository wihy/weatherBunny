import os

from .fake import FakeProvider
from .open_meteo import OpenMeteoProvider
from .openweather import OpenWeatherProvider


def make_provider(name: str | None = None):
    name = (name or os.environ.get("WEATHER_PROVIDER", "fake")).strip().lower()
    if name == "fake":
        return FakeProvider()
    if name in ("open-meteo", "open_meteo", "openmeteo"):
        return OpenMeteoProvider()
    if name == "openweather":
        return OpenWeatherProvider()
    raise ValueError(f"unknown WEATHER_PROVIDER: {name}")

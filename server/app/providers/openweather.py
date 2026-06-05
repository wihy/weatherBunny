"""OpenWeather provider (requires OPENWEATHER_API_KEY)."""
import os

import httpx

from ..domain.models import CurrentWeather
from ..domain.outfit import Condition
from .errors import AuthError, CityNotFound, ProviderUnavailable

BASE_URL = "https://api.openweathermap.org/data/2.5/weather"


def _map_owm(weather_id: int) -> Condition:
    if 200 <= weather_id < 300:
        return Condition.STORM
    if 300 <= weather_id < 600:
        return Condition.RAIN
    if 600 <= weather_id < 700:
        return Condition.SNOW
    if 700 <= weather_id < 800:
        return Condition.FOG
    if weather_id == 800:
        return Condition.CLEAR
    if weather_id in (801, 802):
        return Condition.PARTLY_CLOUDY
    return Condition.CLOUDY


class OpenWeatherProvider:
    def __init__(self, api_key: str | None = None, client: httpx.Client | None = None):
        self._api_key = api_key or os.environ.get("OPENWEATHER_API_KEY")
        if not self._api_key:
            raise AuthError("OPENWEATHER_API_KEY is required for the openweather provider")
        self._client = client or httpx.Client(timeout=10.0)

    def get_current(self, city: str) -> CurrentWeather:
        try:
            resp = self._client.get(BASE_URL, params={
                "q": city, "appid": self._api_key, "units": "metric",
            })
        except httpx.HTTPError as exc:
            raise ProviderUnavailable(str(exc)) from exc
        if resp.status_code == 401:
            raise AuthError("invalid OpenWeather API key")
        if resp.status_code == 404:
            raise CityNotFound(city)
        if resp.status_code >= 500:
            raise ProviderUnavailable(f"upstream error {resp.status_code}")
        data = resp.json()
        weather_list = data.get("weather") or []
        # Guard against empty weather list (fixed IndexError bug).
        condition = _map_owm(int(weather_list[0]["id"])) if weather_list else Condition.CLOUDY
        main = data.get("main") or {}
        if "temp" not in main:
            raise ProviderUnavailable("provider returned empty weather payload")
        wind_ms = float((data.get("wind") or {}).get("speed", 0.0))
        return CurrentWeather(
            city=data.get("name", city),
            temp_c=float(main["temp"]),
            condition=condition,
            wind_kph=round(wind_ms * 3.6, 1),
            is_day=True,
            high_c=main.get("temp_max"),
            low_c=main.get("temp_min"),
        )

    def get_forecast(self, city: str):
        raise NotImplementedError("forecast is not implemented for the openweather provider")

"""Open-Meteo provider (no API key required)."""
from collections import Counter, defaultdict

import httpx

from ..domain.models import CurrentWeather, DailyPoint, Forecast, HourlyPoint
from ..domain.outfit import SEVERITY, Condition
from .errors import AuthError, CityNotFound, ProviderUnavailable

GEOCODE_URL = "https://geocoding-api.open-meteo.com/v1/search"
FORECAST_URL = "https://api.open-meteo.com/v1/forecast"

CURRENT_FIELDS = "temperature_2m,weather_code,wind_speed_10m,is_day"
DAILY_FIELDS = "temperature_2m_max,temperature_2m_min"
HOURLY_FIELDS = "temperature_2m,weather_code"


def _map_wmo(code: int) -> Condition:
    if code == 0:
        return Condition.CLEAR
    if code in (1, 2):
        return Condition.PARTLY_CLOUDY
    if code == 3:
        return Condition.CLOUDY
    if code in (45, 48):
        return Condition.FOG
    if 51 <= code <= 67 or 80 <= code <= 82:
        return Condition.RAIN
    if 71 <= code <= 77 or code in (85, 86):
        return Condition.SNOW
    if code in (95, 96, 99):
        return Condition.STORM
    return Condition.CLOUDY


def parse_current(payload: dict, city: str) -> CurrentWeather:
    current = payload.get("current") or {}
    if "temperature_2m" not in current:
        raise ProviderUnavailable("provider returned empty current weather")
    daily = payload.get("daily") or {}
    highs = daily.get("temperature_2m_max") or [None]
    lows = daily.get("temperature_2m_min") or [None]
    return CurrentWeather(
        city=city,
        temp_c=float(current["temperature_2m"]),
        condition=_map_wmo(int(current.get("weather_code", 3))),
        wind_kph=float(current.get("wind_speed_10m", 0.0)),
        is_day=bool(current.get("is_day", 1)),
        high_c=highs[0],
        low_c=lows[0],
    )


def aggregate_daily(points) -> list:
    """Group hourly points by date: max/min temps + dominant condition
    (most frequent; ties broken by higher severity)."""
    by_date = defaultdict(list)
    for p in points:
        by_date[p.time[:10]].append(p)
    out = []
    for date in sorted(by_date):
        pts = by_date[date]
        temps = [p.temp_c for p in pts]
        counts = Counter(p.condition for p in pts)
        dominant = max(counts.items(), key=lambda kv: (kv[1], SEVERITY[kv[0]]))[0]
        out.append(DailyPoint(date=date, high_c=max(temps), low_c=min(temps),
                              condition=dominant))
    return out


def parse_forecast(payload: dict, city: str) -> Forecast:
    hourly = payload.get("hourly") or {}
    times = hourly.get("time") or []
    temps = hourly.get("temperature_2m") or []
    codes = hourly.get("weather_code") or []
    points = [
        HourlyPoint(time=t, temp_c=float(temps[i]), condition=_map_wmo(int(codes[i])))
        for i, t in enumerate(times)
    ]
    if not points:
        raise ProviderUnavailable("provider returned empty forecast")
    return Forecast(city=city, hourly=tuple(points[:24]),
                    daily=tuple(aggregate_daily(points)[:7]))


class OpenMeteoProvider:
    def __init__(self, client: httpx.Client | None = None):
        self._client = client or httpx.Client(timeout=10.0)

    def _get(self, url: str, params: dict) -> dict:
        try:
            resp = self._client.get(url, params=params)
        except httpx.HTTPError as exc:
            raise ProviderUnavailable(str(exc)) from exc
        if resp.status_code in (401, 403):
            raise AuthError(f"upstream auth error {resp.status_code}")
        if resp.status_code >= 500:
            raise ProviderUnavailable(f"upstream error {resp.status_code}")
        if resp.status_code >= 400:
            raise ProviderUnavailable(f"upstream error {resp.status_code}")
        return resp.json()

    def _geocode(self, city: str):
        data = self._get(GEOCODE_URL, {"name": city, "count": 1})
        results = data.get("results") or []
        if not results:
            raise CityNotFound(city)
        top = results[0]
        return float(top["latitude"]), float(top["longitude"]), top.get("name", city)

    def get_current(self, city: str) -> CurrentWeather:
        lat, lon, name = self._geocode(city)
        data = self._get(FORECAST_URL, {
            "latitude": lat, "longitude": lon,
            "current": CURRENT_FIELDS, "daily": DAILY_FIELDS,
            "wind_speed_unit": "kmh", "timezone": "auto",
        })
        return parse_current(data, name)

    def get_forecast(self, city: str) -> Forecast:
        lat, lon, name = self._geocode(city)
        data = self._get(FORECAST_URL, {
            "latitude": lat, "longitude": lon,
            "hourly": HOURLY_FIELDS, "daily": DAILY_FIELDS,
            "forecast_days": 7, "wind_speed_unit": "kmh", "timezone": "auto",
        })
        return parse_forecast(data, name)

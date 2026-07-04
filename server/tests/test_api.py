import httpx
import pytest
from fastapi.testclient import TestClient

from app.cache import InMemoryCache
from app.db import memory_session_factory
from app.domain.models import DailyPoint, Forecast, HourlyPoint
from app.domain.outfit import Condition
from app.main import create_app
from app.providers.errors import ProviderUnavailable


def test_health(client):
    resp = client.get("/health")
    assert resp.status_code == 200
    body = resp.json()
    assert body["status"] == "ok"
    assert body["version"] == "0.7.0"


def test_weather_celsius(client):
    resp = client.get("/v1/weather", params={"city": "Beijing"})
    assert resp.status_code == 200
    body = resp.json()
    assert body["temp"] == 22.0
    assert body["unit"] == "c"
    assert body["condition"] == "clear"
    assert body["outfit"]["bunny_variant"] == "Sunny"


def test_weather_fahrenheit(client):
    resp = client.get("/v1/weather", params={"city": "Beijing", "unit": "f"})
    assert resp.status_code == 200
    assert resp.json()["temp"] == 71.6


def test_weather_unknown_city_404(client):
    resp = client.get("/v1/weather", params={"city": "Atlantis"})
    assert resp.status_code == 404


def test_outfit_endpoint(client):
    resp = client.get("/v1/outfit", params={
        "temp_c": 5, "condition": "rain", "wind_kph": 35, "is_day": False,
    })
    assert resp.status_code == 200
    body = resp.json()
    assert body["title_zh"] == "外套天"
    for item in ("雨伞", "防风外套", "夜间反光挂饰"):
        assert item in body["items"]


def test_cities_search(client):
    resp = client.get("/v1/cities/search", params={"q": "bei", "limit": 8})
    assert resp.status_code == 200
    names = [c["name"] for c in resp.json()["results"]]
    assert "Beijing" in names


def test_forecast_fake_provider_501(client):
    resp = client.get("/v1/forecast", params={"city": "Beijing"})
    assert resp.status_code == 501


class StubForecastProvider:
    def get_current(self, city):  # pragma: no cover - unused
        raise NotImplementedError

    def get_forecast(self, city):
        hourly = tuple(HourlyPoint(time=f"2026-06-05T{h:02d}:00", temp_c=20.0 + h % 3,
                                   condition=Condition.CLEAR) for h in range(24))
        daily = (DailyPoint(date="2026-06-05", high_c=24.0, low_c=15.0,
                            condition=Condition.CLEAR),)
        return Forecast(city=city, hourly=hourly, daily=daily)


class BrokenForecastProvider:
    def get_forecast(self, city):
        raise ProviderUnavailable("upstream down")


def _client_with(provider):
    app = create_app(provider=provider, cache=InMemoryCache(),
                     session_factory=memory_session_factory(), rate_limiter=None)
    return TestClient(app)


def test_forecast_ok_200():
    resp = _client_with(StubForecastProvider()).get("/v1/forecast",
                                                    params={"city": "Beijing"})
    assert resp.status_code == 200
    body = resp.json()
    assert len(body["hourly"]) == 24
    assert body["daily"][0]["condition"] == "clear"


def test_forecast_provider_error_502():
    resp = _client_with(BrokenForecastProvider()).get("/v1/forecast",
                                                      params={"city": "Beijing"})
    assert resp.status_code == 502

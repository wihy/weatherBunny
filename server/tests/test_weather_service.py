import pytest

from app.cache import InMemoryCache
from app.domain.models import CurrentWeather
from app.domain.outfit import Condition
from app.services.weather_service import build_snapshot, c_to_f


class CountingProvider:
    def __init__(self):
        self.calls = 0

    def get_current(self, city):
        self.calls += 1
        return CurrentWeather(city=city, temp_c=20.0, condition=Condition.CLEAR,
                              wind_kph=5.0, is_day=True, high_c=24.0, low_c=15.0)


@pytest.mark.parametrize("c,f", [(0.0, 32.0), (100.0, 212.0), (-40.0, -40.0)])
def test_c_to_f(c, f):
    assert c_to_f(c) == f


def test_snapshot_celsius():
    snap = build_snapshot(CountingProvider(), InMemoryCache(), "Beijing", "c")
    assert snap["temp"] == 20.0
    assert snap["unit"] == "c"
    assert snap["condition"] == "clear"
    assert snap["outfit"]["bunny_variant"] == "Sunny"


def test_snapshot_fahrenheit():
    snap = build_snapshot(CountingProvider(), InMemoryCache(), "Beijing", "f")
    assert snap["temp"] == 68.0
    assert snap["high"] == 75.2
    assert snap["low"] == 59.0
    assert snap["unit"] == "f"


def test_snapshot_uses_cache():
    provider = CountingProvider()
    cache = InMemoryCache()
    build_snapshot(provider, cache, "Beijing", "c")
    build_snapshot(provider, cache, "Beijing", "f")
    assert provider.calls == 1


def test_cache_expires_with_clock():
    t = [0.0]
    provider = CountingProvider()
    cache = InMemoryCache(ttl_seconds=10, clock=lambda: t[0])
    build_snapshot(provider, cache, "Beijing")
    t[0] = 11.0
    build_snapshot(provider, cache, "Beijing")
    assert provider.calls == 2

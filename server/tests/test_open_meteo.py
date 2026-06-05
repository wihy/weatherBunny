import httpx
import pytest

from app.domain.models import HourlyPoint
from app.domain.outfit import Condition
from app.providers.errors import CityNotFound, ProviderUnavailable
from app.providers.open_meteo import (OpenMeteoProvider, _map_wmo,
                                      aggregate_daily, parse_current)


@pytest.mark.parametrize("code,expected", [
    (0, Condition.CLEAR),
    (1, Condition.PARTLY_CLOUDY),
    (2, Condition.PARTLY_CLOUDY),
    (3, Condition.CLOUDY),
    (45, Condition.FOG),
    (48, Condition.FOG),
    (51, Condition.RAIN),
    (61, Condition.RAIN),
    (80, Condition.RAIN),
    (71, Condition.SNOW),
    (85, Condition.SNOW),
    (95, Condition.STORM),
    (96, Condition.STORM),
    (99, Condition.STORM),
])
def test_map_wmo(code, expected):
    assert _map_wmo(code) is expected


def _pt(time, temp, cond):
    return HourlyPoint(time=time, temp_c=temp, condition=cond)


def test_aggregate_daily_max_min():
    pts = [_pt("2026-06-05T00:00", 10.0, Condition.CLEAR),
           _pt("2026-06-05T12:00", 24.0, Condition.CLEAR),
           _pt("2026-06-05T18:00", 17.0, Condition.CLEAR)]
    [day] = aggregate_daily(pts)
    assert day.date == "2026-06-05"
    assert day.high_c == 24.0
    assert day.low_c == 10.0


def test_aggregate_daily_dominant_condition():
    pts = [_pt("2026-06-05T00:00", 10.0, Condition.RAIN),
           _pt("2026-06-05T06:00", 12.0, Condition.RAIN),
           _pt("2026-06-05T12:00", 15.0, Condition.CLEAR)]
    [day] = aggregate_daily(pts)
    assert day.condition is Condition.RAIN


def test_aggregate_daily_tie_breaks_by_severity():
    pts = [_pt("2026-06-05T00:00", 10.0, Condition.CLEAR),
           _pt("2026-06-05T12:00", 15.0, Condition.STORM)]
    [day] = aggregate_daily(pts)
    assert day.condition is Condition.STORM


def test_parse_current_empty_payload_raises():
    with pytest.raises(ProviderUnavailable):
        parse_current({"current": {}}, "Beijing")


GEOCODE_OK = {"results": [{"latitude": 39.9, "longitude": 116.4, "name": "Beijing"}]}
CURRENT_OK = {
    "current": {"temperature_2m": 21.5, "weather_code": 61,
                "wind_speed_10m": 14.0, "is_day": 1},
    "daily": {"temperature_2m_max": [25.0], "temperature_2m_min": [16.0]},
}


def _forecast_payload():
    times, temps, codes = [], [], []
    for day in (5, 6):
        for hour in range(24):
            times.append(f"2026-06-{day:02d}T{hour:02d}:00")
            temps.append(15.0 + (hour % 12))
            codes.append(61 if day == 6 else 0)
    return {"hourly": {"time": times, "temperature_2m": temps,
                       "weather_code": codes}}


def _provider(handler):
    transport = httpx.MockTransport(handler)
    return OpenMeteoProvider(client=httpx.Client(transport=transport))


def test_get_current_with_mock_transport():
    def handler(request):
        if request.url.host == "geocoding-api.open-meteo.com":
            return httpx.Response(200, json=GEOCODE_OK)
        return httpx.Response(200, json=CURRENT_OK)

    cw = _provider(handler).get_current("Beijing")
    assert cw.city == "Beijing"
    assert cw.temp_c == 21.5
    assert cw.condition is Condition.RAIN
    assert cw.high_c == 25.0 and cw.low_c == 16.0


def test_get_forecast_with_mock_transport():
    payload = _forecast_payload()

    def handler(request):
        if request.url.host == "geocoding-api.open-meteo.com":
            return httpx.Response(200, json=GEOCODE_OK)
        return httpx.Response(200, json=payload)

    fc = _provider(handler).get_forecast("Beijing")
    assert len(fc.hourly) == 24
    assert len(fc.daily) == 2
    assert fc.daily[0].condition is Condition.CLEAR
    assert fc.daily[1].condition is Condition.RAIN


def test_geocode_no_results_raises_city_not_found():
    def handler(request):
        return httpx.Response(200, json={"results": []})

    with pytest.raises(CityNotFound):
        _provider(handler).get_current("Atlantis")


def test_server_error_raises_provider_unavailable():
    def handler(request):
        return httpx.Response(500, json={"error": "boom"})

    with pytest.raises(ProviderUnavailable):
        _provider(handler).get_current("Beijing")

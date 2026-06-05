import pytest

from app.domain.outfit import BunnyVariant, Condition, recommend


@pytest.mark.parametrize("temp_c,expected_title", [
    (-5, "厚羽绒服天"),
    (0, "厚羽绒服天"),
    (5, "外套天"),
    (10, "外套天"),
    (15, "薄外套天"),
    (20, "长袖T恤天"),
    (25, "长袖T恤天"),
    (30, "短袖短裤天"),
])
def test_temp_band(temp_c, expected_title):
    rec = recommend(temp_c, Condition.CLEAR)
    assert rec.title_zh == expected_title
    assert rec.items


def test_rain_adds_umbrella():
    assert "雨伞" in recommend(20, Condition.RAIN).items


def test_storm_adds_umbrella():
    assert "雨伞" in recommend(20, Condition.STORM).items


def test_snow_adds_warm_boots():
    assert "保暖靴" in recommend(-2, Condition.SNOW).items


def test_strong_wind_adds_windproof():
    assert "防风外套" in recommend(15, Condition.CLOUDY, wind_kph=35).items


def test_calm_wind_no_windproof():
    assert "防风外套" not in recommend(15, Condition.CLOUDY, wind_kph=10).items


def test_night_adds_accessory():
    assert "夜间反光挂饰" in recommend(20, Condition.CLEAR, is_day=False).items


def test_day_has_no_night_accessory():
    assert "夜间反光挂饰" not in recommend(20, Condition.CLEAR, is_day=True).items


@pytest.mark.parametrize("condition,variant", [
    (Condition.CLEAR, BunnyVariant.SUNNY),
    (Condition.PARTLY_CLOUDY, BunnyVariant.CLOUDY),
    (Condition.CLOUDY, BunnyVariant.CLOUDY),
    (Condition.FOG, BunnyVariant.CLOUDY),
    (Condition.RAIN, BunnyVariant.RAINY),
    (Condition.STORM, BunnyVariant.RAINY),
    (Condition.SNOW, BunnyVariant.SNOWY),
])
def test_bunny_variant(condition, variant):
    assert recommend(18, condition).bunny_variant is variant

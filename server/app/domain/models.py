from dataclasses import dataclass, field

from .outfit import Condition


@dataclass(frozen=True)
class City:
    name: str
    name_zh: str = ""
    country: str = ""
    lat: float = 0.0
    lon: float = 0.0


@dataclass(frozen=True)
class CurrentWeather:
    city: str
    temp_c: float
    condition: Condition
    wind_kph: float = 0.0
    is_day: bool = True
    high_c: float | None = None
    low_c: float | None = None


@dataclass(frozen=True)
class HourlyPoint:
    time: str
    temp_c: float
    condition: Condition


@dataclass(frozen=True)
class DailyPoint:
    date: str
    high_c: float
    low_c: float
    condition: Condition


@dataclass(frozen=True)
class Forecast:
    city: str
    hourly: tuple = field(default_factory=tuple)
    daily: tuple = field(default_factory=tuple)


@dataclass
class DeviceRegistration:
    device_id: str
    platform: str
    push_token: str
    city: str
    push_hour_local: int = 8
    tz: str = "UTC"

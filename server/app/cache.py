import json
import time


class InMemoryCache:
    """TTL cache with injectable clock (monotonic seconds)."""

    def __init__(self, ttl_seconds: float = 300.0, clock=time.monotonic):
        self._ttl = ttl_seconds
        self._clock = clock
        self._store: dict = {}

    def get(self, key: str):
        item = self._store.get(key)
        if item is None:
            return None
        value, expires_at = item
        if self._clock() >= expires_at:
            del self._store[key]
            return None
        return value

    def set(self, key: str, value) -> None:
        self._store[key] = (value, self._clock() + self._ttl)


class RedisCache:
    """Redis-backed cache; the client is created lazily on first use."""

    def __init__(self, url: str, ttl_seconds: int = 300):
        self._url = url
        self._ttl = ttl_seconds
        self._client = None

    @property
    def client(self):
        if self._client is None:
            import redis

            self._client = redis.Redis.from_url(self._url, decode_responses=True)
        return self._client

    def get(self, key: str):
        raw = self.client.get(key)
        if raw is None:
            return None
        from .domain.models import CurrentWeather
        from .domain.outfit import Condition

        data = json.loads(raw)
        data["condition"] = Condition(data["condition"])
        return CurrentWeather(**data)

    def set(self, key: str, value) -> None:
        from dataclasses import asdict

        data = asdict(value)
        data["condition"] = value.condition.value
        self.client.setex(key, self._ttl, json.dumps(data))

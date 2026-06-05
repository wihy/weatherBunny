import time


class TokenBucket:
    """Token bucket with injectable clock for deterministic tests."""

    def __init__(self, capacity: int = 120, refill_per_second: float = 2.0,
                 clock=time.monotonic):
        self._capacity = float(capacity)
        self._refill = refill_per_second
        self._clock = clock
        self._tokens = float(capacity)
        self._last = clock()

    def allow(self) -> bool:
        now = self._clock()
        elapsed = max(0.0, now - self._last)
        self._last = now
        self._tokens = min(self._capacity, self._tokens + elapsed * self._refill)
        if self._tokens >= 1.0:
            self._tokens -= 1.0
            return True
        return False


class RateLimiter:
    """Per-key (per-IP) token buckets."""

    def __init__(self, capacity: int = 120, refill_per_second: float = 2.0,
                 clock=time.monotonic):
        self._capacity = capacity
        self._refill = refill_per_second
        self._clock = clock
        self._buckets: dict[str, TokenBucket] = {}

    def allow(self, key: str) -> bool:
        bucket = self._buckets.get(key)
        if bucket is None:
            bucket = TokenBucket(self._capacity, self._refill, self._clock)
            self._buckets[key] = bucket
        return bucket.allow()

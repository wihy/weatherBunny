from fastapi.testclient import TestClient

from app.cache import InMemoryCache
from app.db import memory_session_factory
from app.main import create_app
from app.providers.fake import FakeProvider
from app.ratelimit import RateLimiter, TokenBucket


def test_bucket_allows_within_capacity():
    t = [0.0]
    bucket = TokenBucket(capacity=3, refill_per_second=0.0, clock=lambda: t[0])
    assert [bucket.allow() for _ in range(3)] == [True, True, True]


def test_bucket_blocks_when_empty():
    t = [0.0]
    bucket = TokenBucket(capacity=2, refill_per_second=0.0, clock=lambda: t[0])
    bucket.allow()
    bucket.allow()
    assert bucket.allow() is False


def test_bucket_refills_over_time():
    t = [0.0]
    bucket = TokenBucket(capacity=2, refill_per_second=1.0, clock=lambda: t[0])
    bucket.allow()
    bucket.allow()
    assert bucket.allow() is False
    t[0] = 2.0
    assert bucket.allow() is True


def test_rate_limit_integration_429():
    limiter = RateLimiter(capacity=2, refill_per_second=0.0)
    app = create_app(provider=FakeProvider(), cache=InMemoryCache(),
                     session_factory=memory_session_factory(),
                     rate_limiter=limiter)
    client = TestClient(app)
    assert client.get("/v1/weather", params={"city": "Beijing"}).status_code == 200
    assert client.get("/v1/weather", params={"city": "Beijing"}).status_code == 200
    resp = client.get("/v1/weather", params={"city": "Beijing"})
    assert resp.status_code == 429
    # /health is never rate limited
    assert client.get("/health").status_code == 200

import os
from contextlib import contextmanager
from typing import Literal

import jwt
from fastapi import FastAPI, Header, HTTPException, Query, Response
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field
from sqlalchemy.exc import IntegrityError

from .auth import device_from_token
from .cache import InMemoryCache, RedisCache
from .db import make_session_factory
from .domain.models import DeviceRegistration
from .domain.outfit import Condition, recommend
from .providers.errors import AuthError, CityNotFound, ProviderUnavailable
from .providers.factory import make_provider
from .ratelimit import RateLimiter
from .repositories.sql_repo import SqlDeviceRepository, SqlSubscriptionRepository
from .services.city_service import search_cities
from .services.weather_service import build_snapshot

VERSION = "0.7.0"


class PushRegisterBody(BaseModel):
    device_id: str
    platform: Literal["ios", "android"]
    push_token: str
    city: str
    push_hour_local: int = Field(default=8, ge=0, le=23)
    tz: str = "UTC"


class SubscriptionBody(BaseModel):
    device_id: str
    city: str


def _default_cache():
    url = os.environ.get("REDIS_URL")
    return RedisCache(url) if url else InMemoryCache()


_UNSET = object()


def create_app(provider=None, cache=None, session_factory=None,
               rate_limiter=_UNSET) -> FastAPI:
    provider = provider or make_provider()
    cache = cache or _default_cache()
    session_factory = session_factory or make_session_factory()
    if rate_limiter is _UNSET:
        rate_limiter = RateLimiter(
            capacity=int(os.environ.get("RATE_LIMIT_CAPACITY", "120")),
            refill_per_second=float(os.environ.get("RATE_LIMIT_REFILL", "2.0")),
        )

    app = FastAPI(title="WeatherBunny API", version=VERSION)
    app.state.provider = provider
    app.state.cache = cache
    app.state.session_factory = session_factory
    app.state.rate_limiter = rate_limiter

    @contextmanager
    def session_scope():
        session = session_factory()
        try:
            yield session
        finally:
            session.close()

    def require_device(authorization: str | None, device_id: str) -> None:
        if not authorization or not authorization.lower().startswith("bearer "):
            raise HTTPException(status_code=401, detail="missing bearer token")
        token = authorization.split(" ", 1)[1].strip()
        try:
            subject = device_from_token(token)
        except jwt.ExpiredSignatureError:
            raise HTTPException(status_code=401, detail="token expired")
        except jwt.PyJWTError:
            raise HTTPException(status_code=401, detail="invalid token")
        if subject != device_id:
            raise HTTPException(status_code=403, detail="token subject mismatch")

    @app.middleware("http")
    async def rate_limit_middleware(request, call_next):
        limiter = app.state.rate_limiter
        if limiter is not None and request.url.path.startswith("/v1"):
            client_ip = request.client.host if request.client else "unknown"
            if not limiter.allow(client_ip):
                return JSONResponse(status_code=429,
                                    content={"detail": "rate limit exceeded"})
        return await call_next(request)

    @app.get("/health")
    def health():
        return {"status": "ok", "version": VERSION}

    @app.get("/v1/weather")
    def get_weather(city: str = Query(..., min_length=1),
                    unit: Literal["c", "f"] = "c"):
        try:
            return build_snapshot(app.state.provider, app.state.cache, city, unit)
        except CityNotFound:
            raise HTTPException(status_code=404, detail=f"city not found: {city}")
        except AuthError as exc:
            raise HTTPException(status_code=502, detail=str(exc))
        except ProviderUnavailable as exc:
            raise HTTPException(status_code=502, detail=str(exc))

    @app.get("/v1/forecast")
    def get_forecast(city: str = Query(..., min_length=1)):
        try:
            forecast = app.state.provider.get_forecast(city)
        except NotImplementedError:
            raise HTTPException(status_code=501,
                                detail="forecast not supported by configured provider")
        except CityNotFound:
            raise HTTPException(status_code=404, detail=f"city not found: {city}")
        except (ProviderUnavailable, AuthError) as exc:
            raise HTTPException(status_code=502, detail=str(exc))
        return {
            "city": forecast.city,
            "hourly": [{"time": h.time, "temp_c": h.temp_c,
                        "condition": h.condition.value} for h in forecast.hourly],
            "daily": [{"date": d.date, "high_c": d.high_c, "low_c": d.low_c,
                       "condition": d.condition.value} for d in forecast.daily],
        }

    @app.get("/v1/outfit")
    def get_outfit(temp_c: float, condition: Condition = Condition.CLEAR,
                   wind_kph: float = 0.0, is_day: bool = True):
        rec = recommend(temp_c, condition, wind_kph, is_day)
        return {
            "bunny_variant": rec.bunny_variant.value,
            "title_zh": rec.title_zh,
            "title_en": rec.title_en,
            "items": list(rec.items),
        }

    @app.get("/v1/cities/search")
    def cities_search(q: str = Query(..., min_length=1),
                      limit: int = Query(8, ge=1, le=20)):
        results = search_cities(q, limit)
        return {"results": [{"name": c.name, "name_zh": c.name_zh,
                             "country": c.country, "lat": c.lat, "lon": c.lon}
                            for c in results]}

    @app.post("/v1/push/register", status_code=201)
    def push_register(body: PushRegisterBody,
                      authorization: str | None = Header(default=None)):
        require_device(authorization, body.device_id)
        with session_scope() as session:
            SqlDeviceRepository(session).register(DeviceRegistration(
                device_id=body.device_id, platform=body.platform,
                push_token=body.push_token, city=body.city,
                push_hour_local=body.push_hour_local, tz=body.tz,
            ))
        return {"ok": True}

    @app.get("/v1/subscriptions")
    def list_subscriptions(device_id: str = Query(..., min_length=1)):
        with session_scope() as session:
            cities = SqlSubscriptionRepository(session).cities_for(device_id)
        return {"cities": cities}

    @app.post("/v1/subscriptions", status_code=201)
    def add_subscription(body: SubscriptionBody,
                         authorization: str | None = Header(default=None)):
        require_device(authorization, body.device_id)
        with session_scope() as session:
            try:
                SqlSubscriptionRepository(session).add(body.device_id, body.city)
            except IntegrityError:
                raise HTTPException(status_code=409, detail="already subscribed")
        return {"ok": True}

    @app.delete("/v1/subscriptions", status_code=204)
    def remove_subscription(device_id: str = Query(..., min_length=1),
                            city: str = Query(..., min_length=1)):
        with session_scope() as session:
            SqlSubscriptionRepository(session).remove(device_id, city)
        return Response(status_code=204)

    return app


app = create_app()

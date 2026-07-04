# API(版本 0.7.0)

Base URL: `http://localhost:8000`。错误响应统一 `{"detail": "..."}`。

## GET /health
`{"status":"ok","version":"0.7.0"}`

## GET /v1/weather?city=&unit=c|f
当前天气 + 穿搭。404 城市未找到;502 上游不可用。
```json
{
  "city": "Beijing", "temp": 22.0, "unit": "c", "condition": "clear",
  "wind_kph": 12.0, "is_day": true, "high": 26.0, "low": 18.0,
  "outfit": {"bunny_variant": "Sunny", "title_zh": "长袖T恤天",
             "title_en": "Long sleeve day", "items": ["长袖或T恤", "休闲裤"]}
}
```

## GET /v1/forecast?city=
`{"city", "hourly": [24 × {time, temp_c, condition}], "daily": [≤7 × {date, high_c, low_c, condition}]}`
fake 数据源 → **501**;上游错误 → **502**。

## GET /v1/outfit?temp_c=&condition=&wind_kph=&is_day=
纯穿搭引擎,无需城市。

## GET /v1/cities/search?q=&limit=8
`{"results": [{name, name_zh, country, lat, lon}]}`(中英文均可搜)

## POST /v1/push/register 🔒
Body: `{device_id, platform: ios|android, push_token, city, push_hour_local: 0-23, tz}` → 201

## GET /v1/subscriptions?device_id=
`{"cities": [...]}`

## POST /v1/subscriptions 🔒
Body: `{device_id, city}` → 201;重复订阅 → **409**(`uq_device_city`)

## DELETE /v1/subscriptions?device_id=&city=
→ 204

## 鉴权与限流

🔒 端点需要 `Authorization: Bearer <JWT>`(HS256,env `JWT_SECRET`)。
JWT `sub` 必须等于请求中的 `device_id`:缺失/过期/篡改 → **401**;不匹配 → **403**。
限流:per-IP 令牌桶(`RATE_LIMIT_CAPACITY` / `RATE_LIMIT_REFILL`),超限 → **429**。

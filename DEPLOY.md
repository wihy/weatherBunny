# 部署

## Docker Compose(推荐)

```bash
docker compose up --build
# api: http://localhost:8000  (postgres + redis 自动就绪后启动)
```

api 容器入口:`alembic upgrade head && uvicorn app.main:app`。

## 环境变量

| 变量 | 默认 | 说明 |
|---|---|---|
| `WEATHER_PROVIDER` | `fake` | `fake` / `open-meteo` / `openweather` |
| `DATABASE_URL` | `sqlite:///./weatherbunny.db` | compose 中为 Postgres |
| `REDIS_URL` | (空 → 内存缓存) | `redis://redis:6379/0` |
| `JWT_SECRET` | `dev-secret` | **生产必须更换** |
| `OPENWEATHER_API_KEY` | — | 仅 openweather 数据源需要 |
| `RATE_LIMIT_CAPACITY` / `RATE_LIMIT_REFILL` | 120 / 2.0 | per-IP 令牌桶 |

## 裸机

```bash
cd server && pip install -r requirements.txt
alembic upgrade head
uvicorn app.main:app --host 0.0.0.0 --port 8000
```

## 数据库迁移

```bash
cd server
alembic upgrade head      # 0001: devices + subscriptions(含 tz)
alembic downgrade base
```

## CI / Release

- `ci.yml`:backend pytest(75)/ iOS xcodegen+swift test+xcodebuild / Android assembleDebug。
- `release.yml`:打 `v*` tag → 构建并推送 ghcr.io API 镜像 + GitHub Release。

## 推送链路

`push_orchestrator.build_push_batch_tz(registrations, now_utc)` 按每台设备的 `tz` 把 UTC 时间换算为当地时间,当地整点等于 `push_hour_local` 的设备进入推送批次。灵动岛更新走 APNs `aps.content-state`(`event=update`)。

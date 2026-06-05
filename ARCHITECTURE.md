# 架构

## 总览

```
iOS (SwiftUI) ─┐
Android        ├──HTTP──> FastAPI (server/) ──> WeatherProvider (fake | open-meteo | openweather)
watchOS ←WC────┘              │
灵动岛 ←APNs content-state    ├──> Cache (InMemory | Redis)
                              └──> SQLAlchemy (sqlite | Postgres) + Alembic
```

## 后端分层

- **domain/** — 纯逻辑,无 IO。`outfit.py` 穿搭引擎(温度分档 + 天气叠加),`models.py` 数据类。
- **providers/** — `WeatherProvider` 协议;`fake`(确定性,默认)、`open_meteo`(免 key,geocode→forecast、WMO 映射、`aggregate_daily`)、`openweather`(需 key)。错误统一为 `CityNotFound / ProviderUnavailable / AuthError`。
- **services/** — `weather_service.build_snapshot`(缓存 + 单位换算 + 穿搭),`city_service`,`push_orchestrator.build_push_batch_tz`(按设备时区决定推送批次)。
- **repositories/** — SQLAlchemy;`subscriptions` 有 `uq_device_city` 唯一约束。
- **main.py** — 路由、per-IP 令牌桶限流中间件、JWT 鉴权(`sub` 必须等于 `device_id`,否则 403)。

依赖均可注入(provider、cache、session_factory、rate_limiter、clock),测试不联网(httpx.MockTransport)。

## 穿搭引擎(三端 1:1)

温度分档:≤0 厚羽绒;1–10 外套;11–18 薄外套;19–25 长袖/T恤;>25 短袖短裤。
叠加:雨/雷→雨伞;雪→保暖靴;风≥30kph→防风外套;夜间→反光挂饰。
兔子变体:clear→Sunny;partly_cloudy/cloudy/fog→Cloudy;rain/storm→Rainy;snow→Snowy。
实现位于 `server/app/domain/outfit.py`、`ios/WeatherBunnyCore/.../OutfitEngine.swift`、`android/core/.../OutfitEngine.kt`,改动必须三处同步。

## iOS

MVVM。`WeatherBunnyCore`(SPM)承载模型/引擎/网络/Watch 载荷,可独立 `swift test`。
Home VM 并行拉 weather + forecast,forecast 失败时合成逐时兜底曲线。
手机经 `WCSession.updateApplicationContext` 推快照;手表缓存优先、超时回退直连。
灵动岛:`WeatherActivityAttributes.ContentState{temp,condition,outfitTitle,rainAlert}`;
App Intents:`RefreshWeatherIntent`(后台拉取并 update,不开 app)、`OpenCityIntent`(深链 `weatherbunny://city/<city>`)。
APNs 以 `aps.content-state` + `event=update` 更新灵动岛。

## Android

多模块:`core`(net/data/ui/domain)+ `feature/{home,forecast,cities,settings}` + `widget`(Glance)。
版本钉:Kotlin 2.0.0、Compose BOM 2024.06.00、compileSdk 34、minSdk 24、Gradle 8.7。

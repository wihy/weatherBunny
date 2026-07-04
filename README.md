# WeatherBunny 🐰

可爱风天气 App:天气 + 兔兔穿搭建议。FastAPI 后端 + SwiftUI(iOS / watchOS / 灵动岛)+ Jetpack Compose(Android / Glance 小组件)。

设计真源:[Figma](https://www.figma.com/design/vvZcgYYhmVNH80YovjT0VY)

> 本仓库按 REBUILD_SPEC 重建。后端测试套件 75 项全部通过;iOS / Android 代码按规格编写,需在本地 Xcode / Android Studio 验证编译。

## 结构

| 目录 | 内容 |
|---|---|
| `server/` | FastAPI 后端(Python 3.12),穿搭引擎、多数据源、JWT、限流、Alembic |
| `ios/` | SwiftUI app + watchOS + WidgetKit/灵动岛 + SPM core(XcodeGen) |
| `android/` | Compose 多模块 app + Glance widget(Kotlin 2.0 / BOM 2024.06) |
| `design/` | 设计稿(HTML)、切图(SVG/PNG)、交互稿 |
| `docker-compose.yml` | postgres + redis + api(默认 open-meteo 数据源) |

## 快速开始

```bash
# 后端(默认 fake 数据源,零配置)
cd server
pip install -r requirements.txt
python -m pytest -q          # 75 passed
uvicorn app.main:app --reload

# 真实天气数据(免 key)
WEATHER_PROVIDER=open-meteo uvicorn app.main:app --reload

# 整套服务
docker compose up --build
```

```bash
# iOS
cd ios && xcodegen generate && open WeatherBunny.xcodeproj
cd WeatherBunnyCore && swift test

# Android(首次需生成 wrapper jar)
cd android && gradle wrapper --gradle-version 8.7 && ./gradlew assembleDebug
```

## 文档

[ARCHITECTURE.md](ARCHITECTURE.md) · [API.md](API.md) · [DEPLOY.md](DEPLOY.md) · [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · [IMPLEMENTATION.md](IMPLEMENTATION.md)

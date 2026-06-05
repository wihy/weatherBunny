# 实现笔记

## 重建状态(诚实声明)

本仓库由 REBUILD_SPEC 重新推导生成,非原文件逐字还原。

| 层 | 验证状态 |
|---|---|
| server/ | ✅ pytest **75 passed**(本环境实跑) |
| ios/ | ⚠️ 按规格编写,本环境无 Xcode,需 `xcodegen generate && swift test` 验证 |
| android/ | ⚠️ 按规格编写,本环境无 Gradle/SDK,需 `./gradlew assembleDebug` 验证 |

## 后端要点

- 依赖全部可注入:provider / cache / session_factory / rate_limiter / clock。
- 集成测试用 `httpx.MockTransport`,全程不联网。
- 已知并已修复的历史 bug(spec §1):单位换算、空 weather 列表 IndexError(见 `openweather.py` 对空列表的防御)、订阅唯一约束(`uq_device_city` → 409)。
- 测试覆盖:穿搭分档、C/F 换算、WMO 映射(参数化)、`aggregate_daily`(频次 + 并列取高 severity)、限流 429、JWT 过期/篡改/缺失/403、forecast 501·200·502、Alembic upgrade/downgrade。

## 三端一致性

穿搭引擎在 Python / Swift / Kotlin 三处 1:1 实现,各自有同构单测;任何分档或叠加规则改动必须三处同步。

## 已知差异 / 待办

- iOS 规格中 app 内的 `Models/Networking/Core` 已合并进 `WeatherBunnyCore`(SPM),app 直接 import,避免双份实现。
- `android/gradle/wrapper/gradle-wrapper.jar` 是二进制,未入库;首次构建前 `gradle wrapper --gradle-version 8.7` 生成(CI 已自动处理)。
- watchOS complication 与 widget 的城市暂硬编码 Beijing,待接入 App Group 共享设置。
- 灵动岛的 `LiveActivityAPI` baseURL 为 localhost,真机联调需改为可达地址。

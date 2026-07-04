# 设计系统

设计真源:[Figma](https://www.figma.com/design/vvZcgYYhmVNH80YovjT0VY)

## 颜色

| Token | Hex | 用途 |
|---|---|---|
| ink | `#1A1633` | 主文字 |
| slate | `#6B6588` | 次级文字 |
| muted | `#7C7596` | 弱化文字 |
| lilac | `#F1ECFF` / `#E7E0FF` | 页面底色 |
| sun / sun-deep | `#FFC93C` / `#FF9E2C` | 晴 |
| coral | `#FF7E6B` | 强调/警示 |
| mint | `#36D6A0` | 成功 |
| sky / sky-deep | `#36C5FF` / `#1FA9F6` | 天空 |
| violet / violet-deep | `#8B6BFF` / `#6B4BE6` | 品牌主色 |
| rain | `#5566B5` | 雨 |
| snow | `#BFE9FF` | 雪 |

Hero 渐变(晴):sky → violet,竖向。

## 圆角

14 / 22 / 30 / 40 / 999(pill)

## 字体

- Fredoka — 数字 / 标题
- Noto Sans SC / Nunito — 正文
- ZCOOL KuaiLe — 中文 display

## 设计交付物(design/)

- `design/mockups/index.html` — 设计稿 v0.7「Bunny Lilac」:tokens 板 + Home(晴/雨夜)/ Forecast / Cities(含空态)/ 详情 / Settings / Watch / 灵动岛
- `design/assets/` — 切图:兔子 4 变体、7 天气条件图标、图标总表、App 图标(SVG 源 + png/ 导出)
- `design/INTERACTION.md` — 交互稿:hero 渐变状态机、页面状态、空态/错误态、动效与可达性

## Hero 渐变状态机

condition × is_day → 渐变(竖向):clear=sky→violet;partly=sky-deep→violet;
cloudy/fog=slate→violet-deep;rain/storm=rain→violet-deep;snow=snow→sky(文字 ink);夜间统一 ink→violet-deep。

## 代码映射

iOS `ios/WeatherBunny/DesignSystem/WBTheme.swift`;Android `android/core/.../ui/WBTheme.kt`。

## Figma 节点索引

屏:Home 4:2 / Forecast 4:13 / Cities 4:24 / Widgets 4:35 / Settings 4:46;
CN+Dark 23–35:*;天气动效 29–32:*;细节 39:374/396/423/452;
watch 44:525/563/591/613;
灵动岛:展示台 47:584;晴→雨 48:644;App Intents 50:704;锁屏合成 晴 52:719 / 雨 54:734;
组件集(16 变体)55:891;实例 57:929;状态库 58:1197;原型 60:1228→1237→1267;评审看板 61:1257。

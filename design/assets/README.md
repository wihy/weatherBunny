# WeatherBunny 切图清单 (Asset Slices)

主题 **Bunny Lilac 兔兔淡紫** · 设计真源 Figma vvZcgYYh · 交互见 `../INTERACTION.md` · 视觉见 `../mockups/index.html`。

矢量为准(SVG),`png/` 为 @2–3x 位图预览。所有色值取自 `DESIGN_SYSTEM.md §5`,与 `WBTheme.swift` / `WBTheme.kt` 1:1。

## 吉祥物 Bunny(4 变体)

| 文件 | 变体 | 用途 |
|---|---|---|
| `bunny-sunny.svg` | Sunny | condition=clear |
| `bunny-cloudy.svg` | Cloudy | partly_cloudy / cloudy / fog |
| `bunny-rainy.svg` | Rainy | rain / storm |
| `bunny-snowy.svg` | Snowy | snow |

透明底,200×200,柔和描边(lilac-deep)+ 粉色内耳 + 珊瑚小嘴,便于叠加在 Hero 渐变上。

## 天气图标 Weather Icons(7)

`icon-{clear,partly_cloudy,cloudy,rain,storm,snow,fog}.svg` — 圆润统一风格,用于逐时/7 日/灵动岛 compact。
已接入两端(替换 SF Symbol / emoji):iOS `Assets.xcassets/Icon*` + `WeatherIcon`;Android `res/drawable-*/ic_weather_*` + `WeatherIcon`。

## 全天气样式总览

`../mockups/weather-states.png` — 7 条件 + 夜间,每格 = 独立渐变 + Hero 氛围层 + 天气图标 + 对应兔兔。
Hero 氛围动效(白色低透,叠在渐变上,双端 `WeatherBackdrop`):
晴=光晕微粒 / 晴夜=星星+月牙 · 多云=飘云 · 雾=横向雾带 · 雨=云+雨丝 · 雷暴=雨+闪电+瞬闪 · 雪=飘雪。
7 条件独立渐变(含 storm/fog 专属 + 夜间)见 `WBTheme` 的 `hero(for:)` / `heroFor()`。

## App 图标

`app-icon.svg`(512,含圆角与品牌渐变 sky→violet→violet-deep)。

## 代码接入(已落地)

- **iOS**:`ios/WeatherBunny/Assets.xcassets/Bunny{Sunny,Cloudy,Rainy,Snowy}.imageset`(@1/2/3x)。
  取用:`BunnyMascot(variant:)` / `WBTheme.bunnyImageName(for:)`。Hero 右下角 + 穿搭卡。
- **Android**:`android/core/src/main/res/drawable-*/bunny_*.png`(mdpi–xxxhdpi)。
  取用:`BunnyMascot(variant=)` / `WB.bunnyDrawable(variant)`。穿搭卡。
- 位图重生成:`cairosvg bunny-*.svg`(仓库脚本已用 200/300/400/600/800 生成密度桶)。

保持三端穿搭引擎与 tokens 同步:改配色或变体映射时,同时更新 SVG、两端主题与本清单。

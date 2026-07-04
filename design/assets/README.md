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

## App 图标

`app-icon.svg`(512,含圆角与品牌渐变 sky→violet→violet-deep)。

## 代码接入(已落地)

- **iOS**:`ios/WeatherBunny/Assets.xcassets/Bunny{Sunny,Cloudy,Rainy,Snowy}.imageset`(@1/2/3x)。
  取用:`BunnyMascot(variant:)` / `WBTheme.bunnyImageName(for:)`。Hero 右下角 + 穿搭卡。
- **Android**:`android/core/src/main/res/drawable-*/bunny_*.png`(mdpi–xxxhdpi)。
  取用:`BunnyMascot(variant=)` / `WB.bunnyDrawable(variant)`。穿搭卡。
- 位图重生成:`cairosvg bunny-*.svg`(仓库脚本已用 200/300/400/600/800 生成密度桶)。

保持三端穿搭引擎与 tokens 同步:改配色或变体映射时,同时更新 SVG、两端主题与本清单。

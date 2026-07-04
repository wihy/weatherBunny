# WeatherBunny 交互稿 v0.7

配套:`design/mockups/index.html`(视觉)· `design/assets/`(切图)。
主题:Bunny Lilac 兔兔淡紫;tokens 与 `WBTheme.swift` / `WBTheme.kt` 1:1。

## 1. Hero 渐变状态机(双端一致)

输入 `condition × is_day` → 渐变(竖向 180°):

| 条件 | 白天 | 夜间 |
|---|---|---|
| clear | sky→violet | ink→violet-deep |
| partly_cloudy | sky-deep→violet | ink→violet-deep |
| cloudy / fog | slate→violet-deep | ink→violet-deep |
| rain / storm | rain→violet-deep | ink→violet-deep |
| snow | snow→sky(文字用 ink) | ink→violet-deep |

切换动效:数据到达后 300ms easeOut 交叉过渡(iOS `.animation(.easeOut(0.3), value: snapshot)`;Compose 由重组自然过渡)。

## 2. Home「今天」

状态机:`loading → ready | error`。

- **loading**:hero 内白色 ProgressView,占位高度与 ready 一致(防跳动)。
- **ready**:hero(城市/大温度 Fredoka/条件/↑↓胶囊 + 右下角兔子切图)→ 穿搭卡 → 逐时条。
- **error**:hero 内文案「天气加载失败,请稍后再试」+ **「重试」按钮**(白底 pill,点击重新 load;iOS 亦可下拉刷新)。
- 穿搭卡:兔子变体切图(Sunny/Cloudy/Rainy/Snowy)+ 标题 + items chips;
  叠加项(雨伞/保暖靴/防风外套/反光挂饰)用 coral 警示 chip,基础项用 lilac chip。
- 逐时条:横向滚动,首格高亮底 lilac + 「现在」角标(仅真实 forecast 数据时;合成兜底曲线不标注)。
- 手势:下拉刷新(iOS refreshable;Android 可后续接 pullRefresh)。
- 单位/默认城市:读取本地偏好(iOS AppStorage / Android SharedPreferences 预留),
  Settings 修改后返回本页自动按新偏好加载。

## 3. Forecast「预报」

- 曲线:Catmull-Rom 平滑;线 violet 3.5;下方渐变填充 violet 35%→0。
- 峰值点:白描边圆点 + Fredoka 温度标注;卡片标题右侧展示全天 ↑↓。
- 7 日列表:星期几(首行「今天」)+ 条件图标 + 温度带 + `低°~高°`。
  温度带:当日 [low,high] 映射到 7 日全局 [min,max] 区间的相对位置,sky→coral 渐变。
- 数据缺失(fake 源 501):显示「此数据源暂不提供 7 日预报」+ 引导切换 open-meteo。

## 4. Cities「城市」

- 搜索:250ms 防抖;支持中/英文。
- 结果行:中文名(粗)+ 英文名(muted)+ 国家码胶囊;点击 → 详情。
- **空态**:云朵兔插画 + 「没找到「{q}」,试试中文名或完整英文名」。
- 详情:复用 Home 结构;hero 按该城市条件着色;iOS NavigationStack push / Android tab 内导航,返回保留搜索词。

## 5. Settings「设置」

- 分组白卡;行首彩色圆角图标位(sky/violet/coral/sun/mint)。
- 温度单位:分段控件,立即写入偏好;Home/详情下次加载生效。
- 每日提醒开关 + 时间(对应后端 `push_hour_local`,注册经 `/v1/push/register`)。

## 6. Watch(3 页横滑)

页 1 当前:城市/大温度/兔子;页 2 穿搭:标题 + items 列表;页 3 逐时(carousel)。
数据:缓存优先(手机 applicationContext ≤60min)→ 直连回退。
Complication:circular=温度;inline=🐰+温度;rectangular=城市+温度。

## 7. 灵动岛 Live Activity

- compact:leading 条件图标 / trailing Fredoka 温度;minimal:图标。
- expanded:leading 兔子+城市+温度;trailing rainAlert(sky 色);bottom 穿搭 + 按钮行:
  - 「↻ 刷新」= `RefreshWeatherIntent`(**不打开 app**,后台拉 /v1/weather → activity.update)
  - 「打开 ↗」= `OpenCityIntent` → 深链 `weatherbunny://city/{city}`
- 锁屏:紫底横幅(城市/温度左,穿搭+rainAlert 右)。
- 远程更新:APNs `aps.content-state` `{temp,condition,outfitTitle,rainAlert}`,event=update。

## 8. 动效与可达性

- 数值变化:温度数字 300ms easeOut;卡片入场 fade+8px 上移(可选)。
- 触达:所有可点击区域 ≥44pt;chips 仅展示不可点。
- 对比度:snow hero 上文字用 ink;其余 hero 白字(≥4.5:1)。
- Dynamic Type / fontScale:数字用相对字号,布局可伸缩;逐时条横向滚动不换行。

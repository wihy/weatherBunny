import Charts
import SwiftUI
import WeatherBunnyCore

struct ForecastView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                temperatureChart
                dailyList
            }
            .padding()
        }
        .background(WBTheme.lilac.ignoresSafeArea())
        .task { await viewModel.load() }
    }

    private var extremes: (high: Double, low: Double)? {
        guard let hourly = viewModel.forecast?.hourly, !hourly.isEmpty else { return nil }
        let temps = hourly.map(\.tempC)
        return (temps.max()!, temps.min()!)
    }

    private var temperatureChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("24 小时温度").font(.headline).foregroundStyle(WBTheme.ink)
                Spacer()
                if let ext = extremes {
                    Text("↑\(Int(ext.high.rounded()))° ↓\(Int(ext.low.rounded()))°")
                        .font(.caption.bold()).foregroundStyle(WBTheme.violet)
                }
            }
            if let hourly = viewModel.forecast?.hourly, !hourly.isEmpty {
                Chart(hourly) { point in
                    AreaMark(x: .value("时间", String(point.time.suffix(5))),
                             y: .value("温度", point.tempC))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(colors: [WBTheme.violet.opacity(0.35),
                                                WBTheme.violet.opacity(0.0)],
                                       startPoint: .top, endPoint: .bottom))
                    LineMark(x: .value("时间", String(point.time.suffix(5))),
                             y: .value("温度", point.tempC))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(WBTheme.violet)
                    .lineStyle(StrokeStyle(lineWidth: 3.5, lineCap: .round))
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 6))
                }
                .frame(height: 200)
            } else {
                ProgressView().frame(height: 200)
            }
        }
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
    }

    private var dailyList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("7 日预报").font(.headline).foregroundStyle(WBTheme.ink)
            if let daily = viewModel.forecast?.daily, !daily.isEmpty {
                ForEach(Array(daily.enumerated()), id: \.element.id) { index, day in
                    HStack(spacing: 10) {
                        Text(index == 0 ? "今天" : weekdayLabel(day.date))
                            .font(.subheadline.bold())
                            .foregroundStyle(WBTheme.slate)
                            .frame(width: 44, alignment: .leading)
                        Image(systemName: symbol(for: day.condition))
                            .foregroundStyle(WBTheme.violet)
                        Spacer()
                        Text("\(Int(day.lowC.rounded()))° ~ \(Int(day.highC.rounded()))°")
                            .font(.system(.subheadline, design: .rounded).bold())
                            .foregroundStyle(WBTheme.ink)
                    }
                    .padding(.vertical, 5)
                    if index < daily.count - 1 {
                        Divider().overlay(WBTheme.lilac)
                    }
                }
            } else {
                Text("此数据源暂不提供 7 日预报,切换 open-meteo 后可用")
                    .font(.footnote).foregroundStyle(WBTheme.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
    }
}

/// "2026-06-06" → "周六"; falls back to the raw string suffix.
func weekdayLabel(_ dateString: String) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    guard let date = formatter.date(from: dateString) else {
        return String(dateString.suffix(5))
    }
    let names = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
    let weekday = Calendar.current.component(.weekday, from: date)
    return names[weekday - 1]
}

import Charts
import SwiftUI
import WeatherBunnyCore

struct ForecastView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                temperatureChart
                dailyList
            }
            .padding()
        }
        .background(WBTheme.lilac.ignoresSafeArea())
        .task { await viewModel.load() }
    }

    private var temperatureChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("24 小时温度").font(.headline).foregroundStyle(WBTheme.ink)
            if let hourly = viewModel.forecast?.hourly, !hourly.isEmpty {
                Chart(hourly) { point in
                    LineMark(x: .value("时间", String(point.time.suffix(5))),
                             y: .value("温度", point.tempC))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(WBTheme.violet)
                    AreaMark(x: .value("时间", String(point.time.suffix(5))),
                             y: .value("温度", point.tempC))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(WBTheme.violet.opacity(0.15))
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 6))
                }
                .frame(height: 220)
            } else {
                ProgressView().frame(height: 220)
            }
        }
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
    }

    private var dailyList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("7 日预报").font(.headline).foregroundStyle(WBTheme.ink)
            if let daily = viewModel.forecast?.daily, !daily.isEmpty {
                ForEach(daily) { day in
                    HStack {
                        Text(day.date).font(.subheadline).foregroundStyle(WBTheme.slate)
                        Spacer()
                        Image(systemName: symbol(for: day.condition))
                            .foregroundStyle(WBTheme.violet)
                        Text("\(Int(day.lowC))° ~ \(Int(day.highC))°")
                            .font(.subheadline.bold()).foregroundStyle(WBTheme.ink)
                    }
                    .padding(.vertical, 4)
                }
            } else {
                Text("此数据源暂不提供 7 日预报")
                    .font(.footnote).foregroundStyle(WBTheme.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
    }
}

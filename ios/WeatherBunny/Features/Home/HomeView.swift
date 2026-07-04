import SwiftUI
import WeatherBunnyCore

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                heroCard
                outfitCard
                hourlyStrip
            }
            .padding()
            .animation(.easeOut(duration: 0.3), value: viewModel.snapshot)
        }
        .background(WBTheme.lilac.ignoresSafeArea())
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    // MARK: Hero

    private var heroCard: some View {
        let condition = viewModel.snapshot?.condition ?? .clear
        let isDay = viewModel.snapshot?.isDay ?? true
        let fg = WBTheme.heroForeground(for: condition, isDay: isDay)
        return VStack(spacing: 6) {
            if let snapshot = viewModel.snapshot {
                Text(snapshot.city).font(.headline).foregroundStyle(fg.opacity(0.95))
                Text("\(Int(snapshot.temp.rounded()))°")
                    .font(.system(size: 84, weight: .semibold, design: .rounded))
                    .foregroundStyle(fg)
                    .contentTransition(.numericText())
                Text("\(conditionLabel(snapshot.condition)) · 风 \(Int(snapshot.wind_kphRounded)) km/h")
                    .font(.footnote).foregroundStyle(fg.opacity(0.9))
                if let high = snapshot.high, let low = snapshot.low {
                    HStack(spacing: 8) {
                        Text("↑\(Int(high.rounded()))°")
                        Text("↓\(Int(low.rounded()))°")
                    }
                    .font(.caption.bold())
                    .padding(.horizontal, 12).padding(.vertical, 5)
                    .background(fg.opacity(0.18), in: Capsule())
                    .foregroundStyle(fg)
                }
            } else if viewModel.isLoading {
                ProgressView().tint(.white).padding(.vertical, 70)
            } else if let message = viewModel.errorMessage {
                Text(message).foregroundStyle(.white)
                Button("重试") {
                    Task { await viewModel.load() }
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 22).padding(.vertical, 8)
                .background(.white, in: Capsule())
                .foregroundStyle(WBTheme.violetDeep)
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .background {
            ZStack {
                WBTheme.hero(for: condition, isDay: isDay)
                if viewModel.snapshot != nil {
                    WeatherBackdrop(condition: condition, isDay: isDay)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if let variant = viewModel.snapshot?.outfit.bunnyVariant {
                BunnyMascot(variant: variant, size: 92)
                    .padding(.trailing, 4)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusXL))
    }

    // MARK: Outfit

    private var outfitCard: some View {
        Group {
            if let outfit = viewModel.snapshot?.outfit {
                HStack(alignment: .top, spacing: 12) {
                    Image(WBTheme.bunnyImageName(for: outfit.bunnyVariant))
                        .resizable().scaledToFit().frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(outfit.titleZh).font(.headline).foregroundStyle(WBTheme.ink)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(outfit.items, id: \.self) { item in
                                    OutfitChip(item: item)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
            }
        }
    }

    // MARK: Hourly

    private var hourlyStrip: some View {
        Group {
            if let hourly = viewModel.forecast?.hourly, !hourly.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("逐时预报").font(.subheadline.bold()).foregroundStyle(WBTheme.ink)
                        Spacer()
                        Text("未来 24 小时").font(.caption2.bold()).foregroundStyle(WBTheme.violet)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(Array(hourly.enumerated()), id: \.element.id) { index, point in
                                HourCell(point: point,
                                         isNow: index == 0 && viewModel.hourlyIsReal)
                            }
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
            }
        }
    }
}

// MARK: - Components

struct OutfitChip: View {
    let item: String

    var body: some View {
        let warn = WBTheme.warnItems.contains(item)
        Text(item)
            .font(.caption.bold())
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(warn ? WBTheme.coralSoft : WBTheme.lilac, in: Capsule())
            .foregroundStyle(warn ? WBTheme.coral : WBTheme.violetDeep)
    }
}

struct HourCell: View {
    let point: HourlyPoint
    var isNow = false

    var body: some View {
        VStack(spacing: 5) {
            Text(isNow ? "现在" : String(point.time.suffix(5)))
                .font(.caption2.bold())
                .foregroundStyle(isNow ? WBTheme.violet : WBTheme.muted)
            WeatherIcon(condition: point.condition, size: 26)
            Text("\(Int(point.tempC.rounded()))°")
                .font(.system(.callout, design: .rounded).bold())
                .foregroundStyle(WBTheme.ink)
        }
        .padding(.horizontal, isNow ? 8 : 0).padding(.vertical, isNow ? 6 : 0)
        .background(isNow ? WBTheme.lilac : .clear,
                    in: RoundedRectangle(cornerRadius: WBTheme.radiusS))
    }
}

// MARK: - Labels

private extension WeatherSnapshot {
    var wind_kphRounded: Double { windKph.rounded() }
}

func conditionLabel(_ condition: Condition) -> String {
    switch condition {
    case .clear: return "晴"
    case .partlyCloudy: return "多云转晴"
    case .cloudy: return "多云"
    case .rain: return "雨"
    case .storm: return "雷暴"
    case .snow: return "雪"
    case .fog: return "雾"
    }
}

func symbol(for condition: Condition) -> String {
    switch condition {
    case .clear: return "sun.max.fill"
    case .partlyCloudy: return "cloud.sun.fill"
    case .cloudy: return "cloud.fill"
    case .rain: return "cloud.rain.fill"
    case .storm: return "cloud.bolt.rain.fill"
    case .snow: return "cloud.snow.fill"
    case .fog: return "cloud.fog.fill"
    }
}

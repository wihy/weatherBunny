import SwiftUI
import WeatherBunnyCore

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                heroCard
                outfitCard
                hourlyStrip
            }
            .padding()
        }
        .background(WBTheme.lilac.ignoresSafeArea())
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var heroCard: some View {
        VStack(spacing: 8) {
            if let snapshot = viewModel.snapshot {
                Text(snapshot.city).font(.title2.bold()).foregroundStyle(.white)
                Text("\(Int(snapshot.temp.rounded()))°")
                    .font(.system(size: 88, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(conditionLabel(snapshot.condition))
                    .foregroundStyle(.white.opacity(0.9))
                if let high = snapshot.high, let low = snapshot.low {
                    Text("最高 \(Int(high))° / 最低 \(Int(low))°")
                        .font(.footnote).foregroundStyle(.white.opacity(0.8))
                }
            } else if viewModel.isLoading {
                ProgressView().tint(.white).padding(60)
            } else if let message = viewModel.errorMessage {
                Text(message).foregroundStyle(.white).padding(40)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .background(WBTheme.heroClear)
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusXL))
    }

    private var outfitCard: some View {
        Group {
            if let outfit = viewModel.snapshot?.outfit {
                VStack(alignment: .leading, spacing: 10) {
                    Text("🐰 \(outfit.titleZh)").font(.headline).foregroundStyle(WBTheme.ink)
                    Text(outfit.items.joined(separator: " · "))
                        .font(.subheadline).foregroundStyle(WBTheme.slate)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
            }
        }
    }

    private var hourlyStrip: some View {
        Group {
            if let hourly = viewModel.forecast?.hourly, !hourly.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(hourly) { point in
                            VStack(spacing: 6) {
                                Text(point.time.suffix(5)).font(.caption2)
                                    .foregroundStyle(WBTheme.muted)
                                Image(systemName: symbol(for: point.condition))
                                    .foregroundStyle(WBTheme.violet)
                                Text("\(Int(point.tempC.rounded()))°")
                                    .font(.callout.bold()).foregroundStyle(WBTheme.ink)
                            }
                        }
                    }
                    .padding(16)
                }
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusM))
            }
        }
    }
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

import SwiftUI
import WeatherBunnyCore

struct CityDetailView: View {
    let city: String
    @StateObject private var viewModel: HomeViewModel

    init(city: String) {
        self.city = city
        _viewModel = StateObject(wrappedValue: HomeViewModel(city: city))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                hero
                outfit
                hourly
            }
            .padding()
            .animation(.easeOut(duration: 0.3), value: viewModel.snapshot)
        }
        .background(WBTheme.lilac.ignoresSafeArea())
        .navigationTitle(city)
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var hero: some View {
        let condition = viewModel.snapshot?.condition ?? .clear
        let isDay = viewModel.snapshot?.isDay ?? true
        let fg = WBTheme.heroForeground(for: condition, isDay: isDay)
        return VStack(spacing: 6) {
            if let snapshot = viewModel.snapshot {
                Text("\(Int(snapshot.temp.rounded()))°")
                    .font(.system(size: 64, weight: .semibold, design: .rounded))
                    .foregroundStyle(fg)
                Text(conditionLabel(snapshot.condition)).foregroundStyle(fg.opacity(0.9))
                if let high = snapshot.high, let low = snapshot.low {
                    Text("↑\(Int(high.rounded()))°  ↓\(Int(low.rounded()))°")
                        .font(.caption.bold())
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(fg.opacity(0.18), in: Capsule())
                        .foregroundStyle(fg)
                }
            } else {
                ProgressView().tint(.white).padding(.vertical, 40)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(WBTheme.hero(for: condition, isDay: isDay))
        .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusL))
    }

    private var outfit: some View {
        Group {
            if let outfit = viewModel.snapshot?.outfit {
                HStack(alignment: .top, spacing: 12) {
                    Image(WBTheme.bunnyImageName(for: outfit.bunnyVariant))
                        .resizable().scaledToFit().frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(outfit.titleZh).font(.headline).foregroundStyle(WBTheme.ink)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(outfit.items, id: \.self) { OutfitChip(item: $0) }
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

    private var hourly: some View {
        Group {
            if let points = viewModel.forecast?.hourly, !points.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
                            HourCell(point: point,
                                     isNow: index == 0 && viewModel.hourlyIsReal)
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

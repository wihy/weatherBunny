import SwiftUI
import WeatherBunnyCore

struct CityDetailView: View {
    let city: String
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let snapshot = viewModel.snapshot {
                    VStack(spacing: 6) {
                        Text("\(Int(snapshot.temp.rounded()))°")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text(conditionLabel(snapshot.condition))
                            .foregroundStyle(.white.opacity(0.9))
                        Text("🐰 \(snapshot.outfit.titleZh)")
                            .font(.subheadline).foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                    .background(WBTheme.heroClear)
                    .clipShape(RoundedRectangle(cornerRadius: WBTheme.radiusL))
                }
                if let hourly = viewModel.forecast?.hourly, !hourly.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(hourly) { point in
                                VStack(spacing: 6) {
                                    Text(point.time.suffix(5)).font(.caption2)
                                        .foregroundStyle(WBTheme.muted)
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
            .padding()
        }
        .background(WBTheme.lilac.ignoresSafeArea())
        .navigationTitle(city)
        .task {
            viewModel.city = city
            await viewModel.load()
        }
    }
}

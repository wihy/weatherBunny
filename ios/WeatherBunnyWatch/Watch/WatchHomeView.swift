import SwiftUI
import WeatherBunnyCore

struct WatchHomeView: View {
    @StateObject private var viewModel = WatchViewModel()

    var body: some View {
        TabView {
            currentPage
            outfitPage
            hourlyPage
        }
        .tabViewStyle(.page)
        .task { await viewModel.load() }
    }

    private var currentPage: some View {
        VStack(spacing: 4) {
            if let payload = viewModel.payload {
                Text(payload.city).font(.caption2)
                Text("\(Int(payload.tempC.rounded()))°")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                Text("🐰").font(.title3)
            } else {
                ProgressView()
            }
        }
    }

    private var outfitPage: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("今日穿搭").font(.caption2).foregroundStyle(.secondary)
            if let payload = viewModel.payload {
                Text(payload.outfitTitle).font(.headline)
                ForEach(payload.outfitItems, id: \.self) { item in
                    Text("· \(item)").font(.caption)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }

    private var hourlyPage: some View {
        List(viewModel.hourly) { point in
            HStack {
                Text(point.time.suffix(5)).font(.caption2)
                Spacer()
                Text("\(Int(point.tempC.rounded()))°").font(.caption.bold())
            }
        }
        .listStyle(.carousel)
    }
}

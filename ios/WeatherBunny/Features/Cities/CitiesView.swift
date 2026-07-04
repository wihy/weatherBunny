import SwiftUI
import WeatherBunnyCore

struct CitiesView: View {
    @StateObject private var viewModel = CitiesViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.results.isEmpty && !viewModel.query.isEmpty && !viewModel.isSearching {
                    emptyState
                } else {
                    resultList
                }
            }
            .background(WBTheme.lilac)
            .navigationTitle("城市")
            .navigationDestination(for: String.self) { name in
                CityDetailView(city: name)
            }
            .searchable(text: $viewModel.query, prompt: "搜索城市(中/英文)")
            .onChange(of: viewModel.query) { _ in viewModel.search() }
        }
    }

    private var resultList: some View {
        List(viewModel.results) { city in
            NavigationLink(value: city.name) {
                HStack(spacing: 8) {
                    Text(city.nameZh.isEmpty ? city.name : city.nameZh)
                        .font(.body.bold()).foregroundStyle(WBTheme.ink)
                    Text(city.name).font(.caption).foregroundStyle(WBTheme.muted)
                    Spacer()
                    Text(city.country)
                        .font(.caption2.bold())
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(WBTheme.lilac, in: Capsule())
                        .foregroundStyle(WBTheme.muted)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Text("☁️🐰").font(.system(size: 54))
            Text("没找到「\(viewModel.query)」")
                .font(.subheadline.bold()).foregroundStyle(WBTheme.ink)
            Text("试试中文名或完整英文名")
                .font(.footnote).foregroundStyle(WBTheme.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

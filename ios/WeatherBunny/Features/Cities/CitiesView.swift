import SwiftUI
import WeatherBunnyCore

struct CitiesView: View {
    @StateObject private var viewModel = CitiesViewModel()

    var body: some View {
        NavigationStack {
            List(viewModel.results) { city in
                NavigationLink(value: city.name) {
                    HStack {
                        Text(city.nameZh.isEmpty ? city.name : city.nameZh)
                            .foregroundStyle(WBTheme.ink)
                        Text(city.name).font(.caption).foregroundStyle(WBTheme.muted)
                        Spacer()
                        Text(city.country).font(.caption2).foregroundStyle(WBTheme.muted)
                    }
                }
            }
            .navigationTitle("城市")
            .navigationDestination(for: String.self) { name in
                CityDetailView(city: name)
            }
            .searchable(text: $viewModel.query, prompt: "搜索城市")
            .onChange(of: viewModel.query) { _ in viewModel.search() }
        }
    }
}

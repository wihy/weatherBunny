import Foundation
import WeatherBunnyCore

@MainActor
final class CitiesViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [CitySearchResult] = []
    @Published var isSearching = false

    private let client: WeatherAPIClient
    private var searchTask: Task<Void, Never>?

    init(client: WeatherAPIClient = WeatherAPIClient()) {
        self.client = client
    }

    func search() {
        searchTask?.cancel()
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else {
            results = []
            return
        }
        searchTask = Task {
            isSearching = true
            defer { isSearching = false }
            try? await Task.sleep(nanoseconds: 250_000_000) // debounce
            guard !Task.isCancelled else { return }
            results = (try? await client.searchCities(q)) ?? []
        }
    }
}

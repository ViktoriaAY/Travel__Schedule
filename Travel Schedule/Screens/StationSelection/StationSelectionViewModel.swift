import Foundation
import Combine

@MainActor
final class StationSelectionViewModel: ObservableObject {
    let city: CityModel
    @Published var searchText: String = ""
    @Published var networkError: NetworkErrorType?
    @Published var isLoading: Bool = false
    
    var filteredStations: [StationModel] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return city.stations }
        return city.stations.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }
    
    init(city: CityModel) {
        self.city = city
    }
}

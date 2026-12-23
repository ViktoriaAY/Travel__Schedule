import Foundation
import Combine

@MainActor
final class CitySelectionViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var cities: [CityModel] = []
    @Published var selectedCity: CityModel?
    @Published var networkError: NetworkErrorType?
    @Published var isLoading: Bool = false
    
    var filteredCities: [CityModel] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return cities }
        return cities.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }
    
    func loadCities() async {
        guard cities.isEmpty else { return }
        isLoading = true
        networkError = nil
        
        do {
            cities = try await NetworkClient.shared.fetchCities()
        } catch is CancellationError {
        } catch {
            networkError = error.asNetworkErrorType
        }
        
        isLoading = false
    }
}

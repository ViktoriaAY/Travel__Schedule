import Foundation
import Combine

final class CitySelectionViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var searchText: String = ""
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false
    @Published private(set) var filteredCities: [CityModel] = []
    @Published var selectedCity: CityModel?
    
    // MARK: - Private Properties
    private let allCities: [CityModel] = [
        CityModel(id: UUID(), title: "Москва"),
        CityModel(id: UUID(), title: "Санкт Петербург"),
        CityModel(id: UUID(), title: "Сочи"),
        CityModel(id: UUID(), title: "Горный воздух"),
        CityModel(id: UUID(), title: "Краснодар"),
        CityModel(id: UUID(), title: "Казань"),
        CityModel(id: UUID(), title: "Омск")
    ]
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    init() {
        filteredCities = allCities
        setupSearchBinding()
    }
    
    // MARK: - Private Methods
    private func setupSearchBinding() {
        $searchText
            .removeDuplicates()
            .map { [weak self] query -> [CityModel] in
                guard let self else { return [] }
                let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmedQuery.isEmpty {
                    return self.allCities
                }
                return self.allCities.filter {
                    $0.title.localizedCaseInsensitiveContains(trimmedQuery)
                }
            }
            .assign(to: \.filteredCities, on: self)
            .store(in: &cancellables)
    }
}


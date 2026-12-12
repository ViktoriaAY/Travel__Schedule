import Foundation
import Combine

final class StationSelectionViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var searchText: String = ""
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false
    @Published private(set) var filteredStations: [StationModel] = []
    
    let city: CityModel
    
    // MARK: - Private Properties
    private let allStations: [StationModel] = [
        StationModel(id: UUID(), title: "Киевский вокзал"),
        StationModel(id: UUID(), title: "Курский вокзал"),
        StationModel(id: UUID(), title: "Ярославский вокзал"),
        StationModel(id: UUID(), title: "Белорусский вокзал"),
        StationModel(id: UUID(), title: "Савеловский вокзал"),
        StationModel(id: UUID(), title: "Ленинградский вокзал")
    ]
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Init
    init(city: CityModel) {
        self.city = city
        self.filteredStations = allStations
        setupSearchBinding()
    }
    
    // MARK: - Private Methods
    private func setupSearchBinding() {
        $searchText
            .removeDuplicates()
            .map { [weak self] query -> [StationModel] in
                guard let self else { return [] }
                let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmedQuery.isEmpty {
                    return self.allStations
                }
                return self.allStations.filter {
                    $0.title.localizedCaseInsensitiveContains(trimmedQuery)
                }
            }
            .assign(to: \.filteredStations, on: self)
            .store(in: &cancellables)
    }
}

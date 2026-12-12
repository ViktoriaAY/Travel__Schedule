import Foundation
import Combine

final class ScheduleViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published private(set) var routes: [RouteModel] = []
    @Published var selectedRoute: RouteModel?
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false
    @Published var isShowingFilters: Bool = false
    @Published var filterState = RouteFilterState()
    var hasActiveFilters: Bool {
        !filterState.isEmpty
    }
    private var allRoutes: [RouteModel] = []
    private var cancellables = Set<AnyCancellable>()
    let fromTitle: String
    let toTitle: String
    
    var routeHeaderTitle: String {
        "\(fromTitle) → \(toTitle)"
    }
    
    // MARK: - Init
    init(fromTitle: String, toTitle: String) {
        self.fromTitle = fromTitle
        self.toTitle = toTitle
        loadMockRoutes()
        setupFilterBinding()
    }
    
    // MARK: - Mock Data
    private func loadMockRoutes() {
        let rzd = CarrierModel(
            id: UUID(),
            name: "РЖД",
            logoName: "Schelude1",
            email: "info@rzd.ru",
            phone: "+7 (800) 775-00-00"
        )
        let fgk = CarrierModel(
            id: UUID(),
            name: "ФГК",
            logoName: "Schelude2",
            email: "info@railfgk.ru",
            phone: "+7 (495) 663-04-04"
        )
        let ural = CarrierModel(
            id: UUID(),
            name: "Урал логистика",
            logoName: "Schelude3",
            email: "info@urallogistics.ru",
            phone: "+7 (495) 780-00-00"
        )
        
        allRoutes = [
            RouteModel(
                id: UUID(),
                carrier: rzd,
                date: "14 января",
                departureTime: "22:30",
                arrivalTime: "08:15",
                duration: "20 часов",
                transferInfo: "С пересадкой в Костроме"
            ),
            RouteModel(
                id: UUID(),
                carrier: fgk,
                date: "15 января",
                departureTime: "01:15",
                arrivalTime: "09:00",
                duration: "9 часов",
                transferInfo: nil
            ),
            RouteModel(
                id: UUID(),
                carrier: ural,
                date: "16 января",
                departureTime: "12:30",
                arrivalTime: "21:00",
                duration: "9 часов",
                transferInfo: nil
            ),
            RouteModel(
                id: UUID(),
                carrier: rzd,
                date: "17 января",
                departureTime: "22:30",
                arrivalTime: "08:15",
                duration: "20 часов",
                transferInfo: "С пересадкой в Костроме"
            )
        ]
    }
    
    private func setupFilterBinding() {
        $filterState
            .map { [weak self] state -> [RouteModel] in
                guard let self else { return [] }
                return self.allRoutes.filter { route in
                    let matchesTime: Bool
                    if state.selectedTimes.isEmpty {
                        matchesTime = true
                    } else {
                        matchesTime = state.selectedTimes.contains { $0.contains(timeString: route.departureTime) }
                    }
                    
                    let matchesTransfer: Bool
                    if let transferOption = state.showTransfers {
                        switch transferOption {
                        case .yes:
                            matchesTransfer = true
                        case .no:
                            matchesTransfer = (route.transferInfo == nil) 
                        }
                    } else {
                        matchesTransfer = true
                    }
                    
                    return matchesTime && matchesTransfer
                }
            }
            .assign(to: \.routes, on: self)
            .store(in: &cancellables)
    }
}

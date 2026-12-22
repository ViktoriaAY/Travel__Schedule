import Foundation
import Combine

@MainActor
final class ScheduleViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published private(set) var routes: [RouteModel] = []
    @Published var selectedRoute: RouteModel?
    @Published var networkError: NetworkErrorType?
    @Published var isLoading: Bool = false
    @Published var isShowingFilters: Bool = false
    @Published var filterState = RouteFilterState() {
        didSet {
            applyFilters()
        }
    }
    
    var hasActiveFilters: Bool {
        !filterState.isEmpty
    }
    
    private var allRoutes: [RouteModel] = []
    let fromTitle: String
    let toTitle: String
    let fromCode: String
    let toCode: String
    
    var routeHeaderTitle: String {
        "\(fromTitle) → \(toTitle)"
    }
    
    // MARK: - Init
    init(fromTitle: String, toTitle: String, fromCode: String, toCode: String) {
        self.fromTitle = fromTitle
        self.toTitle = toTitle
        self.fromCode = fromCode
        self.toCode = toCode
    }
    
    // MARK: - Network
    func loadRoutes() async {
        guard allRoutes.isEmpty else { return }
        isLoading = true
        networkError = nil
        
        do {
            allRoutes = try await NetworkClient.shared.fetchRoutes(
                fromCode: fromCode,
                toCode: toCode
            )
            applyFilters()
        } catch is CancellationError {
            // Игнорируем отмену при уходе с экрана
        } catch {
            networkError = error.asNetworkErrorType
        }
        
        isLoading = false
    }
    
    // MARK: - Filtering
    private func applyFilters() {
        let state = filterState
        routes = allRoutes.filter { route in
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
}

import Foundation
import Combine

final class FiltersViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var selectedTimes: Set<DepartureTimePeriod>
    @Published var showTransfers: TransferOption?
    
    var isApplyButtonVisible: Bool {
        !selectedTimes.isEmpty || showTransfers != nil
    }
    
    var currentFilterState: RouteFilterState {
        RouteFilterState(selectedTimes: selectedTimes, showTransfers: showTransfers)
    }
    
    // MARK: - Init
    init(initialState: RouteFilterState) {
        self.selectedTimes = initialState.selectedTimes
        self.showTransfers = initialState.showTransfers
    }
    
    // MARK: - Actions
    func toggleTime(_ period: DepartureTimePeriod) {
        if selectedTimes.contains(period) {
            selectedTimes.remove(period)
        } else {
            selectedTimes.insert(period)
        }
    }
    
    func selectTransferOption(_ option: TransferOption) {
        showTransfers = option
    }
}

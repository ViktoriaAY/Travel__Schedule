import Foundation

enum DepartureTimePeriod: String, CaseIterable, Identifiable, Hashable, Sendable {
    case morning = "Утро 06:00 - 12:00"
    case afternoon = "День 12:00 - 18:00"
    case evening = "Вечер 18:00 - 00:00"
    case night = "Ночь 00:00 - 06:00"
    
    var id: String { rawValue }
    
    func contains(timeString: String) -> Bool {
        let components = timeString.split(separator: ":")
        guard let hour = Int(components.first ?? "") else { return false }
        
        switch self {
        case .morning:
            return (6..<12).contains(hour)
        case .afternoon:
            return (12..<18).contains(hour)
        case .evening:
            return (18..<24).contains(hour)
        case .night:
            return (0..<6).contains(hour)
        }
    }
}

enum TransferOption: String, CaseIterable, Identifiable, Hashable, Sendable {
    case yes = "Да"
    case no = "Нет"
    
    var id: String { rawValue }
}

struct RouteFilterState: Equatable, Sendable {
    var selectedTimes: Set<DepartureTimePeriod> = []
    var showTransfers: TransferOption? = nil
    
    var isEmpty: Bool {
        selectedTimes.isEmpty && showTransfers == nil
    }
}

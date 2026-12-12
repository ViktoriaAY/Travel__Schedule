import Foundation
import Combine

final class CarrierInfoViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published private(set) var carrier: CarrierModel
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false
    
    var emailURL: URL? {
        URL(string: "mailto:\(carrier.email)")
    }
    
    var phoneURL: URL? {
        let cleanedPhone = carrier.phone.components(separatedBy: CharacterSet(charactersIn: "0123456789+").inverted).joined()
        return URL(string: "tel:\(cleanedPhone)")
    }
    
    // MARK: - Init
    init(carrier: CarrierModel) {
        self.carrier = carrier
    }
}


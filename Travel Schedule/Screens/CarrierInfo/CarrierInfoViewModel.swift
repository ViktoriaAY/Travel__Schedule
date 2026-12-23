import Foundation
import Combine

@MainActor
final class CarrierInfoViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published private(set) var carrier: CarrierModel
    @Published var networkError: NetworkErrorType?
    @Published var isLoading: Bool = false
    
    var emailURL: URL? {
        guard carrier.email != "Нет данных" else { return nil }
        return URL(string: "mailto:\(carrier.email)")
    }
    
    var phoneURL: URL? {
        guard carrier.phone != "Нет данных" else { return nil }
        let cleanedPhone = carrier.phone.components(separatedBy: CharacterSet(charactersIn: "0123456789+").inverted).joined()
        return URL(string: "tel:\(cleanedPhone)")
    }
    
    // MARK: - Init
    init(carrier: CarrierModel) {
        self.carrier = carrier
    }
    
    // MARK: - Network
    func loadCarrierDetails() async {
        guard let code = carrier.code, !code.isEmpty else { return }
        isLoading = true
        networkError = nil
        
        do {
            carrier = try await NetworkClient.shared.fetchCarrierInfo(
                code: code,
                fallback: carrier
            )
        } catch is CancellationError {
        } catch {
            networkError = error.asNetworkErrorType
        }
        
        isLoading = false
    }
}

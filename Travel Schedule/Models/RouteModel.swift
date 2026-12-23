import Foundation

struct CarrierModel: Identifiable, Hashable, Sendable {
    let id: UUID
    let code: String?
    let name: String
    let logoName: String
    let logoURL: URL?
    let email: String
    let phone: String
}

struct RouteModel: Identifiable, Hashable, Sendable {
    let id: UUID
    let carrier: CarrierModel
    let date: String
    let departureTime: String
    let arrivalTime: String
    let duration: String
    let transferInfo: String?
}

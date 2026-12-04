import Foundation

struct CarrierModel: Identifiable, Hashable {
    let id: UUID
    let name: String
    let logoName: String
    let email: String
    let phone: String
}

struct RouteModel: Identifiable, Hashable {
    let id: UUID
    let carrier: CarrierModel
    let date: String
    let departureTime: String
    let arrivalTime: String
    let duration: String
    let transferInfo: String?
}


import Foundation

struct CityModel: Identifiable, Hashable, Sendable {
    let id: UUID
    let title: String
    let stations: [StationModel]
}

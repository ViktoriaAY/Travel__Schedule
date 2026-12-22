import Foundation

struct StationModel: Identifiable, Hashable, Sendable {
    let id: UUID
    let title: String
    let code: String
}

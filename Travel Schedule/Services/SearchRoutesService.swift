import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

typealias Segments = Components.Schemas.Segments

protocol SearchRoutesServiceProtocol {
    func getScheduleBetweenStations(from: String, to: String, date: String?) async throws -> Segments
}

final class SearchRoutesService: APIService, SearchRoutesServiceProtocol {
    func getScheduleBetweenStations(from: String, to: String, date: String? = nil) async throws -> Segments {
        let response = try await client.getSchedualBetweenStations(
            query: .init(
                apikey: apikey,
                from: from,
                to: to,
                date: date
            )
        )
        return try response.ok.body.json
    }
}

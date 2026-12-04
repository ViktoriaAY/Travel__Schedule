import Foundation
import OSLog
import OpenAPIRuntime
import OpenAPIURLSession

final class NetworkTestRunner {
    private let apiKey = "46b89c07-6640-4648-8a1c-b0e4c963a4c6"
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "TravelSchedule",
        category: "NetworkTests"
    )
    
    func runAllTests() async {
        do {
            let client = Client(
                serverURL: try Servers.Server1.url(),
                transport: URLSessionTransport()
            )
            
            let copyrightService = CopyrightService(client: client, apikey: apiKey)
            let copyright = try await copyrightService.getCopyright()
            let copyrightText = copyright.copyright?.text ?? "нет данных"
            logger.info("1. Copyright: \(copyrightText, privacy: .public)")
            
            let nearestStationsService = NearestStationsService(client: client, apikey: apiKey)
            let stations = try await nearestStationsService.getNearestStations(lat: 59.864177, lng: 30.319163, distance: 50)
            let stationsCount = stations.stations?.count ?? 0
            logger.info("2. Nearest stations count: \(stationsCount, privacy: .public)")
            
            let searchService = SearchRoutesService(client: client, apikey: apiKey)
            let segments = try await searchService.getScheduleBetweenStations(from: "c213", to: "c2", date: "2026-12-05")
            let segmentsCount = segments.segments?.count ?? 0
            logger.info("3. Segments count: \(segmentsCount, privacy: .public)")
            
            let scheduleService = StationScheduleService(client: client, apikey: apiKey)
            let schedule = try await scheduleService.getStationSchedule(station: "s9600213", date: "2026-12-05")
            let scheduleCount = schedule.schedule?.count ?? 0
            logger.info("4. Station schedule count: \(scheduleCount, privacy: .public)")
            
            if let uid = schedule.schedule?.first?.thread?.uid {
                let routeService = RouteStationsService(client: client, apikey: apiKey)
                let thread = try await routeService.getRouteStations(uid: uid)
                let stopsCount = thread.stops?.count ?? 0
                logger.info("5. Route stops count: \(stopsCount, privacy: .public)")
            }
            
            let cityService = NearestCityService(client: client, apikey: apiKey)
            let city = try await cityService.getNearestCity(lat: 59.864177, lng: 30.319163)
            let cityTitle = city.title ?? "нет данных"
            logger.info("6. Nearest city: \(cityTitle, privacy: .public)")
            
            if let carrierCode = segments.segments?.first?.thread?.carrier?.code {
                let carrierService = CarrierService(client: client, apikey: apiKey)
                let carrier = try await carrierService.getCarrierInfo(code: "\(carrierCode)")
                let carrierTitle = carrier.carriers?.first?.title ?? "нет данных"
                logger.info("7. Carrier: \(carrierTitle, privacy: .public)")
            }
            
            let allStationsService = AllStationsService(client: client, apikey: apiKey)
            let allStations = try await allStationsService.getAllStations()
            let countriesCount = allStations.countries?.count ?? 0
            logger.info("8. Countries count: \(countriesCount, privacy: .public)")
            
        } catch {
            logger.error("Ошибка при выполнении сетевого запроса: \(error.localizedDescription, privacy: .public)")
        }
    }
}

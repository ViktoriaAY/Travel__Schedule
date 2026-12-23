import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

actor NetworkClient {
    static let shared = NetworkClient()
    
    private let apiKey = "46b89c07-6640-4648-8a1c-b0e4c963a4c6"
    private var cachedCities: [CityModel]?
    
    private func makeClient() throws -> Client {
        Client(
            serverURL: try Servers.Server1.url(),
            transport: URLSessionTransport()
        )
    }

    func fetchCities() async throws -> [CityModel] {
        if let cachedCities {
            return cachedCities
        }
        
        let client = try makeClient()
        let service = AllStationsService(client: client, apikey: apiKey)
        
        let response = try await service.getAllStations()
        var citiesDict: [String: [StationModel]] = [:]
        
        for country in response.countries ?? [] {
            for region in country.regions ?? [] {
                for settlement in region.settlements ?? [] {
                    guard
                        let cityTitle = settlement.title?.trimmingCharacters(in: .whitespacesAndNewlines),
                        !cityTitle.isEmpty
                    else { continue }
                    
                    let mappedStations = mapStations(settlement.stations ?? [])
                    if !mappedStations.isEmpty {
                        citiesDict[cityTitle, default: []].append(contentsOf: mappedStations)
                    }
                }
            }
        }
        
        var sortedCities: [CityModel] = []
        for (title, stations) in citiesDict {
            let uniqueStations = Array(
                Dictionary(grouping: stations, by: \.code).compactMap { $0.value.first }
            ).sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            
            sortedCities.append(
                CityModel(
                    id: UUID(),
                    title: title,
                    stations: uniqueStations
                )
            )
        }
        
        sortedCities.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        cachedCities = sortedCities
        return sortedCities
    }
    
    func fetchRoutes(fromCode: String, toCode: String, date: String? = nil) async throws -> [RouteModel] {
        let client = try makeClient()
        let service = SearchRoutesService(client: client, apikey: apiKey)
        
        let queryDate = date ?? Self.todayDateString()
        let response = try await service.getScheduleBetweenStations(
            from: fromCode,
            to: toCode,
            date: queryDate
        )
        
        let segments = response.segments ?? []
        return segments.compactMap { mapSegmentToRoute($0) }
    }
    
    func fetchCarrierInfo(code: String, fallback: CarrierModel) async throws -> CarrierModel {
        let client = try makeClient()
        let service = CarrierService(client: client, apikey: apiKey)
        
        let response = try await service.getCarrierInfo(code: code)
        guard let apiCarrier = response.carriers?.first else {
            return fallback
        }
        
        let logoURL = apiCarrier.logo.flatMap { URL(string: $0) }
        let email = (apiCarrier.email?.isEmpty == false ? apiCarrier.email : nil) ?? fallback.email
        let phone = (apiCarrier.phone?.isEmpty == false ? apiCarrier.phone : nil) ?? fallback.phone
        
        return CarrierModel(
            id: fallback.id,
            code: code,
            name: apiCarrier.title ?? fallback.name,
            logoName: fallback.logoName,
            logoURL: logoURL ?? fallback.logoURL,
            email: email,
            phone: phone
        )
    }
    
    func fetchCopyright() async throws -> String? {
        let client = try makeClient()
        let service = CopyrightService(client: client, apikey: apiKey)
        let response = try await service.getCopyright()
        return response.copyright?.text
    }
    
    func fetchNearestStations(lat: Double, lng: Double, distance: Int) async throws -> [StationModel] {
        let client = try makeClient()
        let service = NearestStationsService(client: client, apikey: apiKey)
        let response = try await service.getNearestStations(lat: lat, lng: lng, distance: distance)
        
        return (response.stations ?? []).compactMap { station in
            guard
                let title = station.title,
                !title.isEmpty,
                let code = station.code,
                !code.isEmpty
            else { return nil }
            
            return StationModel(id: UUID(), title: title, code: code)
        }
    }
    
    func fetchStationSchedule(station: String, date: String? = nil) async throws -> Int {
        let client = try makeClient()
        let service = StationScheduleService(client: client, apikey: apiKey)
        let response = try await service.getStationSchedule(station: station, date: date)
        return response.schedule?.count ?? 0
    }
    
    func fetchRouteStations(uid: String) async throws -> [String] {
        let client = try makeClient()
        let service = RouteStationsService(client: client, apikey: apiKey)
        let response = try await service.getRouteStations(uid: uid)
        return (response.stops ?? []).compactMap { $0.station?.title }
    }
    
    func fetchNearestCity(lat: Double, lng: Double) async throws -> String? {
        let client = try makeClient()
        let service = NearestCityService(client: client, apikey: apiKey)
        let response = try await service.getNearestCity(lat: lat, lng: lng)
        return response.title
    }
    
    // MARK: - Private Mapping Helpers
    private func mapStations(_ rawStations: [Components.Schemas.Station]) -> [StationModel] {
        var result: [StationModel] = []
        for station in rawStations {
            guard
                let stationTitle = station.title?.trimmingCharacters(in: .whitespacesAndNewlines),
                !stationTitle.isEmpty,
                let yandexCode = station.codes?.yandex_code,
                !yandexCode.isEmpty
            else { continue }
            
            if let transport = station.transport_type,
               transport != "train" && transport != "suburban" {
                continue
            }
            
            result.append(
                StationModel(
                    id: UUID(),
                    title: stationTitle,
                    code: yandexCode
                )
            )
        }
        return result
    }
    
    private func mapSegmentToRoute(_ segment: Components.Schemas.Segment) -> RouteModel? {
        let carrierSchema = segment.thread?.carrier
        let carrierCode = carrierSchema?.code.map { String($0) }
        let carrierName = carrierSchema?.title ?? "Перевозчик"
        let logoURL = carrierSchema?.logo.flatMap { URL(string: $0) }
        let email = (carrierSchema?.email?.isEmpty == false ? carrierSchema?.email : nil) ?? "Нет данных"
        let phone = (carrierSchema?.phone?.isEmpty == false ? carrierSchema?.phone : nil) ?? "Нет данных"
        
        let carrier = CarrierModel(
            id: UUID(),
            code: carrierCode,
            name: carrierName,
            logoName: "CarrierLogoPlaceholder",
            logoURL: logoURL,
            email: email,
            phone: phone
        )
        
        let departureTime = Self.extractTime(from: segment.departure) ?? "--:--"
        let arrivalTime = Self.extractTime(from: segment.arrival) ?? "--:--"
        let formattedDate = Self.extractDate(from: segment.departure) ?? ""
        let durationText = Self.formatDuration(seconds: segment.duration)
        
        return RouteModel(
            id: UUID(),
            carrier: carrier,
            date: formattedDate,
            departureTime: departureTime,
            arrivalTime: arrivalTime,
            duration: durationText,
            transferInfo: nil
        )
    }
    
    private static func todayDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: Date())
    }
    
    private static func extractTime(from isoString: String?) -> String? {
        guard let isoString else { return nil }
        if let tIndex = isoString.firstIndex(of: "T") {
            let afterT = isoString[isoString.index(after: tIndex)...]
            return String(afterT.prefix(5))
        }
        return String(isoString.prefix(5))
    }
    
    private static func extractDate(from isoString: String?) -> String? {
        guard let isoString, isoString.count >= 10 else { return nil }
        let datePart = String(isoString.prefix(10))
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let date = inputFormatter.date(from: datePart) else { return nil }
        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "ru_RU")
        outputFormatter.dateFormat = "d MMMM"
        return outputFormatter.string(from: date)
    }
    
    private static func formatDuration(seconds: Int?) -> String {
        guard let seconds, seconds > 0 else { return "" }
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 && minutes > 0 {
            return "\(hours) ч \(minutes) мин"
        } else if hours > 0 {
            return "\(hours) часов"
        } else {
            return "\(minutes) мин"
        }
    }
}

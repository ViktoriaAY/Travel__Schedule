import Foundation
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var fromText: String = ""
    @Published var toText: String = ""
    @Published var fromStation: StationModel?
    @Published var toStation: StationModel?
    @Published var networkError: NetworkErrorType?
    @Published var isLoading: Bool = false
    @Published var stories: [StoryModel] = StoryModel.mockStories
    @Published var selectedStoryIndex: Int?
    @Published var isSelectingFromCity: Bool = false
    @Published var isSelectingToCity: Bool = false
    @Published var isShowingSchedule: Bool = false
    
    var isSearchButtonVisible: Bool {
        fromStation != nil && toStation != nil
    }
    
    // MARK: - Actions
    func selectFromLocation(cityTitle: String, station: StationModel) {
        fromStation = station
        fromText = "\(cityTitle) (\(station.title))"
        isSelectingFromCity = false
    }
    
    func selectToLocation(cityTitle: String, station: StationModel) {
        toStation = station
        toText = "\(cityTitle) (\(station.title))"
        isSelectingToCity = false
    }
    
    func swapCities() {
        let tempText = fromText
        fromText = toText
        toText = tempText
        
        let tempStation = fromStation
        fromStation = toStation
        toStation = tempStation
    }
    
    func selectStory(at index: Int) {
        guard stories.indices.contains(index) else { return }
        stories[index].isViewed = true
        selectedStoryIndex = index
    }
}

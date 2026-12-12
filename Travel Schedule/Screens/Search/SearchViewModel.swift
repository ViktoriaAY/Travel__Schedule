import Foundation
import Combine

final class SearchViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var fromText: String = ""
    @Published var toText: String = ""
    @Published var networkError: NetworkErrorType?
    @Published var isLoading: Bool = false
    @Published var stories: [StoryModel] = StoryModel.mockStories
    @Published var selectedStoryIndex: Int?
    @Published var isSelectingFromCity: Bool = false
    @Published var isSelectingToCity: Bool = false
    @Published var isShowingSchedule: Bool = false
    
    var isSearchButtonVisible: Bool {
        !fromText.trimmingCharacters(in: .whitespaces).isEmpty &&
        !toText.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Actions
    func swapCities() {
        let temp = fromText
        fromText = toText
        toText = temp
    }
    
    func selectStory(at index: Int) {
        guard stories.indices.contains(index) else { return }
        stories[index].isViewed = true
        selectedStoryIndex = index
    }
}

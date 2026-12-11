import Foundation
import Combine

final class SearchViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var fromText: String = ""
    @Published var toText: String = ""
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false
    @Published var stories: [StoryModel] = []
    @Published var selectedStoryIndex: Int?
    @Published var isSelectingFromCity: Bool = false
    @Published var isSelectingToCity: Bool = false
    @Published var isShowingSchedule: Bool = false
    
    var isSearchButtonVisible: Bool {
        !fromText.trimmingCharacters(in: .whitespaces).isEmpty &&
        !toText.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Init
    init() {
        loadMockStories()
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
    
    private func loadMockStories() {
        let sampleSlides = [
            StorySlideModel(
                id: UUID(),
                imageName: "StoryImage1",
                title: "Text Text Text Text Text Text Text Text Text Text",
                description: "Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text"
            ),
            StorySlideModel(
                id: UUID(),
                imageName: "StoryImage2",
                title: "Text Text Text Text Text Text Text Text Text Text",
                description: "Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text"
            ),
            StorySlideModel(
                id: UUID(),
                imageName: "StoryImage3",
                title: "Text Text Text Text Text Text Text Text Text Text",
                description: "Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text"
            )
        ]
        
        stories = [
            StoryModel(
                id: UUID(),
                previewImageName: "StoryImage1",
                previewTitle: "Text Text Text Text Text Text",
                isViewed: false,
                slides: sampleSlides
            ),
            StoryModel(
                id: UUID(),
                previewImageName: "StoryImage2",
                previewTitle: "Text Text Text Text Text Text",
                isViewed: false,
                slides: sampleSlides
            ),
            StoryModel(
                id: UUID(),
                previewImageName: "StoryImage3",
                previewTitle: "Text Text Text Text Text Text",
                isViewed: true,
                slides: sampleSlides
            ),
            StoryModel(
                id: UUID(),
                previewImageName: "StoryImage4",
                previewTitle: "Text Text Text Text Text Text",
                isViewed: true,
                slides: sampleSlides
            )
        ]
    }
}

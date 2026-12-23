import Foundation

struct StorySlideModel: Identifiable, Hashable, Sendable {
    let id = UUID()
    let imageName: String
    let title: String
    let description: String
}

struct StoryModel: Identifiable, Hashable, Sendable {
    let id = UUID()
    let previewImageName: String
    let previewTitle: String
    var isViewed: Bool = false
    let slides: [StorySlideModel]
    
    static let mockStories: [StoryModel] = stride(from: 1, through: 18, by: 3).map { start in
        StoryModel(
            previewImageName: "StoryImage\(start)",
            previewTitle: "Text Text Text Text Text Text Text",
            slides: (start..<(start + 3)).map { index in
                StorySlideModel(
                    imageName: "StoryImage\(index)",
                    title: "Text Text Text Text Text Text Text Text Text Text",
                    description: "Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text Text"
                )
            }
        )
    }
}

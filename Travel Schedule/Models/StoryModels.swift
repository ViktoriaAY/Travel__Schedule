import Foundation

struct StorySlideModel: Identifiable, Hashable {
    let id: UUID
    let imageName: String
    let title: String
    let description: String
}

struct StoryModel: Identifiable, Hashable {
    let id: UUID
    let previewImageName: String
    let previewTitle: String
    var isViewed: Bool
    let slides: [StorySlideModel]
}

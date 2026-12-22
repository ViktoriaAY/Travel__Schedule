import Foundation
@preconcurrency import Combine

@MainActor
final class StoriesViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var stories: [StoryModel]
    @Published var currentStoryIndex: Int
    @Published var currentSlideIndex: Int = 0
    @Published var progress: CGFloat = 0.0
    @Published var shouldDismiss: Bool = false
    
    var currentStory: StoryModel {
        stories[currentStoryIndex]
    }
    
    var currentSlide: StorySlideModel {
        currentStory.slides[currentSlideIndex]
    }
    
    // MARK: - Private Properties
    private let slideDuration: TimeInterval = 5.0
    private let timerInterval: TimeInterval = 0.05
    nonisolated(unsafe) private var timerCancellable: AnyCancellable?
    
    // MARK: - Init
    init(stories: [StoryModel], initialStoryIndex: Int) {
        self.stories = stories
        self.currentStoryIndex = initialStoryIndex
        markCurrentStoryAsViewed()
        startTimer()
    }
    
    deinit {
        timerCancellable?.cancel()
    }
    
    // MARK: - Navigation Actions
    func nextSlide() {
        if currentSlideIndex < currentStory.slides.count - 1 {
            currentSlideIndex += 1
            progress = 0.0
        } else if currentStoryIndex < stories.count - 1 {
            currentStoryIndex += 1
            currentSlideIndex = 0
            progress = 0.0
            markCurrentStoryAsViewed()
        } else {
            closeStories()
        }
    }
    
    func previousSlide() {
        if currentSlideIndex > 0 {
            currentSlideIndex -= 1
            progress = 0.0
        } else if currentStoryIndex > 0 {
            currentStoryIndex -= 1
            currentSlideIndex = stories[currentStoryIndex].slides.count - 1
            progress = 0.0
            markCurrentStoryAsViewed()
        } else {
            progress = 0.0
        }
    }
    
    func handleStorySwipe(to newIndex: Int) {
        guard stories.indices.contains(newIndex), newIndex != currentStoryIndex else { return }
        currentStoryIndex = newIndex
        currentSlideIndex = 0
        progress = 0.0
        markCurrentStoryAsViewed()
    }
    
    func closeStories() {
        timerCancellable?.cancel()
        shouldDismiss = true
    }
    
    // MARK: - Private Methods
    private func markCurrentStoryAsViewed() {
        stories[currentStoryIndex].isViewed = true
    }
    
    private func startTimer() {
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: timerInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                let step = CGFloat(self.timerInterval / self.slideDuration)
                if self.progress + step >= 1.0 {
                    self.nextSlide()
                } else {
                    self.progress += step
                }
            }
    }
}

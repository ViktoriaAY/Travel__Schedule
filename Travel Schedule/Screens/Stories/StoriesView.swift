import SwiftUI

struct StoriesView: View {
    @StateObject private var viewModel: StoriesViewModel
    @Environment(\.dismiss) private var dismiss
    
    let onStoriesUpdated: ([StoryModel]) -> Void
    
    init(
        stories: [StoryModel],
        initialIndex: Int,
        onStoriesUpdated: @escaping ([StoryModel]) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: StoriesViewModel(stories: stories, initialStoryIndex: initialIndex))
        self.onStoriesUpdated = onStoriesUpdated
    }
    
    var body: some View {
        ZStack {
            Color.ypBlackUniversal.ignoresSafeArea()
            
            TabView(selection: Binding(
                get: { viewModel.currentStoryIndex },
                set: { viewModel.handleStorySwipe(to: $0) }
            )) {
                ForEach(Array(viewModel.stories.enumerated()), id: \.element.id) { index, story in
                    storyPage(for: story, isCurrent: index == viewModel.currentStoryIndex)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .bottom)
        }
        .onChange(of: viewModel.shouldDismiss) { _, shouldDismiss in
            if shouldDismiss {
                onStoriesUpdated(viewModel.stories)
                dismiss()
            }
        }
    }
    
    // MARK: - Subviews
    private func storyPage(for story: StoryModel, isCurrent: Bool) -> some View {
        let slideIndex = isCurrent ? viewModel.currentSlideIndex : 0
        let slide = story.slides[min(slideIndex, story.slides.count - 1)]
        
        return GeometryReader { geo in
            ZStack {
                Image(slide.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                
                LinearGradient(
                    colors: [.clear, Color.ypBlackUniversal.opacity(0.65)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                
                HStack(spacing: 0) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.previousSlide()
                        }
                    
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.nextSlide()
                        }
                }
                
                VStack(alignment: .leading, spacing: 0) {
                    progressBar(totalSlides: story.slides.count, activeSlideIndex: slideIndex)
                        .padding(.top, 28)
                        .padding(.horizontal, 12)
                    HStack {
                        Spacer()
                        Button {
                            viewModel.closeStories()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Color.ypWhiteUniversal)
                                .frame(width: 30, height: 30)
                                .background(Color.ypBlackUniversal)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 16)
                    .padding(.trailing, 12)
                    
                    Spacer()
                    VStack(alignment: .leading, spacing: 16) {
                        Text(slide.title)
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(Color.ypWhiteUniversal)
                            .lineLimit(2)
                        
                        Text(slide.description)
                            .font(.system(size: 20))
                            .foregroundStyle(Color.ypWhiteUniversal)
                            .lineLimit(3)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .clipShape(RoundedRectangle(cornerRadius: 40))
        }
        .padding(.top, 7)
        .padding(.bottom, 17)
    }

    
    private func progressBar(totalSlides: Int, activeSlideIndex: Int) -> some View {
        HStack(spacing: 6) {
            ForEach(0..<totalSlides, id: \.self) { index in
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.ypWhiteUniversal)
                        
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.ypBlue)
                            .frame(width: fillWidth(for: index, activeIndex: activeSlideIndex, totalWidth: geo.size.width))
                    }
                }
                .frame(height: 6)
            }
        }
    }
    
    private func fillWidth(for index: Int, activeIndex: Int, totalWidth: CGFloat) -> CGFloat {
        if index < activeIndex {
            return totalWidth
        } else if index == activeIndex {
            return totalWidth * viewModel.progress
        } else {
            return 0
        }
    }
}

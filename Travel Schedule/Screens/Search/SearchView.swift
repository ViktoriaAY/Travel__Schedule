import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                storiesSection
                searchCardSection
                if viewModel.isSearchButtonVisible {
                    searchButton
                        .transition(.opacity.combined(with: .scale))
                }
                
                Spacer()
            }
            .padding(.top, 24)
            .background(Color.ypWhite)
            .networkErrorOverlay(viewModel.networkError)
            .loadingOverlay(viewModel.isLoading)
            .animation(.easeInOut(duration: 0.2), value: viewModel.isSearchButtonVisible)
            .navigationDestination(isPresented: $viewModel.isSelectingFromCity) {
                CitySelectionView { cityTitle, station in
                    viewModel.selectFromLocation(cityTitle: cityTitle, station: station)
                }
                .toolbar(.hidden, for: .tabBar)
            }
            .navigationDestination(isPresented: $viewModel.isSelectingToCity) {
                CitySelectionView { cityTitle, station in
                    viewModel.selectToLocation(cityTitle: cityTitle, station: station)
                }
                .toolbar(.hidden, for: .tabBar)
            }
            .navigationDestination(isPresented: $viewModel.isShowingSchedule) {
                if let fromStation = viewModel.fromStation, let toStation = viewModel.toStation {
                    ScheduleView(
                        fromTitle: viewModel.fromText,
                        toTitle: viewModel.toText,
                        fromCode: fromStation.code,
                        toCode: toStation.code
                    )
                    .toolbar(.hidden, for: .tabBar)
                }
            }
            .fullScreenCover(isPresented: Binding(
                get: { viewModel.selectedStoryIndex != nil },
                set: { if !$0 { viewModel.selectedStoryIndex = nil } }
            )) {
                if let index = viewModel.selectedStoryIndex {
                    StoriesView(
                        stories: viewModel.stories,
                        initialIndex: index
                    ) { updatedStories in
                        viewModel.stories = updatedStories
                    }
                }
            }
        }
    }
    
    // MARK: - Subviews
    private var storiesSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 12) {
                ForEach(Array(viewModel.stories.enumerated()), id: \.element.id) { index, story in
                    StoryCardView(story: story)
                        .onTapGesture {
                            viewModel.selectStory(at: index)
                        }
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 140)
    }
    
    private var searchCardSection: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    viewModel.isSelectingFromCity = true
                } label: {
                    Text(viewModel.fromText.isEmpty ? "Откуда" : viewModel.fromText)
                        .lineLimit(1)
                        .foregroundStyle(viewModel.fromText.isEmpty ? Color.ypGray : Color.ypBlackUniversal)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: 48)
                        .padding(.horizontal, 16)
                }
                
                Button {
                    viewModel.isSelectingToCity = true
                } label: {
                    Text(viewModel.toText.isEmpty ? "Куда" : viewModel.toText)
                        .lineLimit(1)
                        .foregroundStyle(viewModel.toText.isEmpty ? Color.ypGray : Color.ypBlackUniversal)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: 48)
                        .padding(.horizontal, 16)
                }
            }
            .background(Color.ypWhiteUniversal)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            Button {
                viewModel.swapCities()
            } label: {
                Image(systemImage: .swapArrows)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.ypBlue)
                    .frame(width: 36, height: 36)
                    .background(Color.ypWhiteUniversal)
                    .clipShape(Circle())
            }
        }
        .padding(16)
        .background(Color.ypBlue)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 16)
    }
    
    private var searchButton: some View {
        Button {
            viewModel.isShowingSchedule = true
        } label: {
            Text("Найти")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.ypWhiteUniversal)
                .frame(width: 150, height: 60)
                .background(Color.ypBlue)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

struct StoryCardView: View {
    let story: StoryModel
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(story.previewImageName)
                .resizable()
                .scaledToFill()
                .frame(width: 92, height: 140)
                .clipped()
            
            Text(story.previewTitle)
                .font(.system(size: 12))
                .foregroundStyle(Color.ypWhiteUniversal)
                .lineLimit(3)
                .padding(.horizontal, 8)
                .padding(.bottom, 12)
        }
        .frame(width: 92, height: 140)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .opacity(story.isViewed ? 0.5 : 1.0)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(story.isViewed ? Color.clear : Color.ypBlue, lineWidth: 4)
        )
    }
}

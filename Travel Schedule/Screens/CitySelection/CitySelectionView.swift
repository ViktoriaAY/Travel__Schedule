import SwiftUI

struct CitySelectionView: View {
    @StateObject private var viewModel = CitySelectionViewModel()
    @Environment(\.dismiss) private var dismiss
    let onSelectLocation: (String) -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            searchBar
                .padding(.horizontal, 16)
                .padding(.top, 8)
            
            if viewModel.filteredCities.isEmpty {
                Spacer()
                Text("Город не найден")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.ypBlack)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.filteredCities) { city in
                            Button {
                                viewModel.selectedCity = city
                            } label: {
                                CityRowView(title: city.title)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .background(Color.ypWhite)
        .networkErrorOverlay(viewModel.networkError)
        .loadingOverlay(viewModel.isLoading)
        .navigationTitle("Выбор города")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.ypBlack)
                }
            }
        }
        .navigationDestination(item: $viewModel.selectedCity) { city in
            StationSelectionView(city: city) { fullLocation in
                onSelectLocation(fullLocation)
            }
        }
    }
    
    // MARK: - Subviews
    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(viewModel.searchText.isEmpty ? Color.ypGray : Color.ypBlack)
            
            TextField("Введите запрос", text: $viewModel.searchText)
                .font(.system(size: 17))
                .foregroundStyle(Color.ypBlack)
                .autocorrectionDisabled()
            
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.ypGray)
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 36)
        .background(Color.ypLightGray)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct CityRowView: View {
    let title: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17))
                .foregroundStyle(Color.ypBlack)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.ypBlack)
        }
        .padding(.horizontal, 16)
        .frame(height: 60)
        .contentShape(Rectangle())
    }
}

import SwiftUI

struct StationSelectionView: View {
    @StateObject private var viewModel: StationSelectionViewModel
    @Environment(\.dismiss) private var dismiss
    
    let onSelectStation: (String) -> Void
    
    init(city: CityModel, onSelectStation: @escaping (String) -> Void) {
        _viewModel = StateObject(wrappedValue: StationSelectionViewModel(city: city))
        self.onSelectStation = onSelectStation
    }
    
    var body: some View {
        VStack(spacing: 16) {
            searchBar
                .padding(.horizontal, 16)
                .padding(.top, 8)
            
            if viewModel.filteredStations.isEmpty {
                Spacer()
                Text("Станция не найдена")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.ypBlack)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.filteredStations) { station in
                            Button {
                                let formattedResult = "\(viewModel.city.title) (\(station.title))"
                                onSelectStation(formattedResult)
                            } label: {
                                CityRowView(title: station.title)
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
        .navigationTitle("Выбор станции")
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

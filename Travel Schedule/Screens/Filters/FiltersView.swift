import SwiftUI

struct FiltersView: View {
    @StateObject private var viewModel: FiltersViewModel
    @Environment(\.dismiss) private var dismiss
    
    let onApply: (RouteFilterState) -> Void
    
    init(currentFilters: RouteFilterState, onApply: @escaping (RouteFilterState) -> Void) {
        _viewModel = StateObject(wrappedValue: FiltersViewModel(initialState: currentFilters))
        self.onApply = onApply
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.ypWhite.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Время отправления")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.ypBlack)
                        .padding(.top, 16)
                    
                    VStack(spacing: 0) {
                        ForEach(DepartureTimePeriod.allCases) { period in
                            Button {
                                viewModel.toggleTime(period)
                            } label: {
                                CheckboxRowView(
                                    title: period.rawValue,
                                    isSelected: viewModel.selectedTimes.contains(period)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Text("Показывать варианты с пересадками")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.ypBlack)
                        .padding(.top, 16)
                    
                    VStack(spacing: 0) {
                        ForEach(TransferOption.allCases) { option in
                            Button {
                                viewModel.selectTransferOption(option)
                            } label: {
                                RadioButtonRowView(
                                    title: option.rawValue,
                                    isSelected: viewModel.showTransfers == option
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
            
            if viewModel.isApplyButtonVisible {
                Button {
                    onApply(viewModel.currentFilterState)
                    dismiss()
                } label: {
                    Text("Применить")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color.ypWhiteUniversal)
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(Color.ypBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .networkErrorOverlay(viewModel.networkError)
        .loadingOverlay(viewModel.isLoading)
        .animation(.easeInOut(duration: 0.2), value: viewModel.isApplyButtonVisible)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemImage: .chevronLeft)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.ypBlack)
                }
            }
        }
    }
}

struct CheckboxRowView: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17))
                .foregroundStyle(Color.ypBlack)
            
            Spacer()
            
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(isSelected ? Color.ypBlack : Color.clear)
                    .frame(width: 24, height: 24)
                
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(Color.ypBlack, lineWidth: 2)
                    .frame(width: 24, height: 24)
                
                if isSelected {
                    Image(systemImage: .checkmark)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.ypWhite)
                }
            }
        }
        .frame(height: 60)
        .contentShape(Rectangle())
    }
}

struct RadioButtonRowView: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 17))
                .foregroundStyle(Color.ypBlack)
            
            Spacer()
            
            ZStack {
                Circle()
                    .strokeBorder(Color.ypBlack, lineWidth: 2)
                    .frame(width: 24, height: 24)
                
                if isSelected {
                    Circle()
                        .fill(Color.ypBlack)
                        .frame(width: 12, height: 12)
                }
            }
        }
        .frame(height: 60)
        .contentShape(Rectangle())
    }
}

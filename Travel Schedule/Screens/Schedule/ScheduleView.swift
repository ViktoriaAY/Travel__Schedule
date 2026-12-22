import SwiftUI

struct ScheduleView: View {
    @StateObject private var viewModel: ScheduleViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(fromTitle: String, toTitle: String, fromCode: String, toCode: String) {
        _viewModel = StateObject(
            wrappedValue: ScheduleViewModel(
                fromTitle: fromTitle,
                toTitle: toTitle,
                fromCode: fromCode,
                toCode: toCode
            )
        )
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.ypWhite.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 16) {
                Text(viewModel.routeHeaderTitle)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.ypBlack)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                
                if !viewModel.isLoading && viewModel.routes.isEmpty {
                    Spacer()
                    Text("Вариантов нет")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.ypBlack)
                        .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(viewModel.routes) { route in
                                Button {
                                    viewModel.selectedRoute = route
                                } label: {
                                    RouteCardView(route: route)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 90)
                    }
                }
            }
            
            Button {
                viewModel.isShowingFilters = true
            } label: {
                HStack(spacing: 4) {
                    Text("Уточнить время")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color.ypWhiteUniversal)
                    if viewModel.hasActiveFilters {
                        Circle()
                            .fill(Color.ypRed)
                            .frame(width: 8, height: 8)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(Color.ypBlue)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .networkErrorOverlay(viewModel.networkError)
        .loadingOverlay(viewModel.isLoading)
        .task {
            await viewModel.loadRoutes()
        }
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
        .navigationDestination(item: $viewModel.selectedRoute) { route in
            CarrierInfoView(carrier: route.carrier)
        }
        .navigationDestination(isPresented: $viewModel.isShowingFilters) {
            FiltersView(currentFilters: viewModel.filterState) { updatedFilters in
                viewModel.filterState = updatedFilters
            }
        }
    }
}

struct RouteCardView: View {
    let route: RouteModel
    
    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.ypWhiteUniversal)
                    
                    if let logoURL = route.carrier.logoURL {
                        AsyncImage(url: logoURL) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .padding(4)
                            } else {
                                Image(systemImage: .tramFill)
                                    .foregroundStyle(Color.ypBlue)
                            }
                        }
                    } else if UIImage(named: route.carrier.logoName) != nil {
                        Image(route.carrier.logoName)
                            .resizable()
                            .scaledToFit()
                            .padding(4)
                    } else {
                        Image(systemImage: .tramFill)
                            .foregroundStyle(Color.ypBlue)
                    }
                }
                .frame(width: 38, height: 38)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(route.carrier.name)
                        .font(.system(size: 17))
                        .foregroundStyle(Color.ypBlack)
                    
                    if let transfer = route.transferInfo {
                        Text(transfer)
                            .font(.system(size: 12))
                            .foregroundStyle(Color.ypRed)
                    }
                }
                
                Spacer()
                
                Text(route.date)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.ypBlack)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            
            HStack(spacing: 8) {
                Text(route.departureTime)
                    .font(.system(size: 17))
                    .foregroundStyle(Color.ypBlack)
                
                Rectangle()
                    .fill(Color.ypGray)
                    .frame(height: 1)
                
                Text(route.duration)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.ypBlack)
                
                Rectangle()
                    .fill(Color.ypGray)
                    .frame(height: 1)
                
                Text(route.arrivalTime)
                    .font(.system(size: 17))
                    .foregroundStyle(Color.ypBlack)
            }
        }
        .padding(14)
        .background(Color.ypLightGray)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

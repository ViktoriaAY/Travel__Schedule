import SwiftUI

struct CarrierInfoView: View {
    @StateObject private var viewModel: CarrierInfoViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(carrier: CarrierModel) {
        _viewModel = StateObject(wrappedValue: CarrierInfoViewModel(carrier: carrier))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                carrierLogoSection
                    .padding(.top, 16)
                Text(viewModel.carrier.name)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.ypBlack)
                VStack(spacing: 0) {
                    contactRow(
                        title: "E-mail",
                        value: viewModel.carrier.email,
                        url: viewModel.emailURL
                    )
                    
                    contactRow(
                        title: "Телефон",
                        value: viewModel.carrier.phone,
                        url: viewModel.phoneURL
                    )
                }
            }
            .padding(.horizontal, 16)
        }
        .background(Color.ypWhite)
        .networkErrorOverlay(viewModel.networkError)
        .loadingOverlay(viewModel.isLoading)
        .task {
            await viewModel.loadCarrierDetails()
        }
        .navigationTitle("Информация о перевозчике")
        .navigationBarTitleDisplayMode(.inline)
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
    
    // MARK: - Subviews
    private var carrierLogoSection: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.ypWhiteUniversal)
            
            if let logoURL = viewModel.carrier.logoURL {
                AsyncImage(url: logoURL) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(height: 104)
                    } else {
                        Image(systemImage: .tramFill)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 64)
                            .foregroundStyle(Color.ypBlue)
                    }
                }
            } else if UIImage(named: viewModel.carrier.logoName) != nil {
                Image(viewModel.carrier.logoName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 104)
            } else {
                Image(systemImage: .tramFill)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 64)
                    .foregroundStyle(Color.ypBlue)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 104)
    }
    
    @ViewBuilder
    private func contactRow(title: String, value: String, url: URL?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 17))
                .foregroundStyle(Color.ypBlack)
            
            if let url {
                Link(value, destination: url)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.ypBlue)
            } else {
                Text(value)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.ypBlue)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 60)
    }
}

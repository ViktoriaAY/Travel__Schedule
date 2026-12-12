import SwiftUI

enum NetworkErrorType: Equatable {
    case noInternet
    case serverError
    
    var imageName: String {
        switch self {
        case .noInternet: return "NoInternetImage"
        case .serverError: return "ServerErrorImage"
        }
    }
    
    var title: String {
        switch self {
        case .noInternet: return "Нет интернета"
        case .serverError: return "Ошибка сервера"
        }
    }
}

struct ErrorView: View {
    let type: NetworkErrorType
    
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(type.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 223, height: 223)
                .clipShape(RoundedRectangle(cornerRadius: 70))
            
            Text(type.title)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.ypBlack)
                .multilineTextAlignment(.center)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.ypWhite)
    }
}

extension Error {
    var asNetworkErrorType: NetworkErrorType {
        if let urlError = self as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                return .noInternet
            default:
                return .serverError
            }
        }
        
        let nsError = self as NSError
        if nsError.domain == NSURLErrorDomain &&
            (nsError.code == NSURLErrorNotConnectedToInternet || nsError.code == NSURLErrorNetworkConnectionLost) {
            return .noInternet
        }
        
        return .serverError
    }
}

extension View {
    func networkErrorOverlay(_ error: NetworkErrorType?) -> some View {
        ZStack {
            self
            if let error {
                ErrorView(type: error)
            }
        }
    }
    
    func loadingOverlay(_ isLoading: Bool) -> some View {
            ZStack {
                self
                if isLoading {
                    Color.ypWhite.opacity(0.6)
                        .ignoresSafeArea()
                    ProgressView()
                        .tint(Color.ypBlack)
                }
            }
        }
}

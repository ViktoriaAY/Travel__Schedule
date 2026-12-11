import SwiftUI
import WebKit

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @Environment(\.colorScheme) private var systemColorScheme
    
    private var isDarkModeBinding: Binding<Bool> {
        Binding(
            get: {
                viewModel.userSelectedDarkMode ?? (systemColorScheme == .dark)
            },
            set: { newValue in
                viewModel.userSelectedDarkMode = newValue
            }
        )
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text("Темная тема")
                        .font(.system(size: 17))
                        .foregroundStyle(Color.ypBlack)
                    
                    Spacer()
                    
                    Toggle("", isOn: isDarkModeBinding)
                        .labelsHidden()
                        .tint(Color.ypBlue)
                }
                .padding(.horizontal, 16)
                .frame(height: 60)
                
                Button {
                    viewModel.isShowingUserAgreement = true
                } label: {
                    HStack {
                        Text("Пользовательское соглашение")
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
                .buttonStyle(.plain)
                
                Spacer()
                
                VStack(spacing: 16) {
                    Text(viewModel.apiDisclaimerText)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.ypBlack)
                        .multilineTextAlignment(.center)
                    
                    Text(viewModel.appVersionText)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.ypBlack)
                }
                .padding(.bottom, 24)
                .padding(.horizontal, 16)
            }
            .padding(.top, 24)
            .background(Color.ypWhite)
            .networkErrorOverlay(viewModel.networkError)
            .loadingOverlay(viewModel.isLoading)
            .navigationDestination(isPresented: $viewModel.isShowingUserAgreement) {
                UserAgreementView(url: viewModel.agreementURL)
                    .toolbar(.hidden, for: .tabBar)
            }
        }
    }
}

struct UserAgreementView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = true
    let url: URL?
    
    var body: some View {
        ZStack {
            Color.ypWhite.ignoresSafeArea()
            
            if let url {
                WebView(url: url, isLoading: $isLoading)
                    .ignoresSafeArea(edges: .bottom)
                
                if isLoading {
                    ProgressView()
                        .tint(Color.ypBlack)
                }
            } else {
                Text("Не удалось загрузить соглашение")
                    .font(.system(size: 17))
                    .foregroundStyle(Color.ypBlack)
            }
        }
        .navigationTitle("Пользовательское соглашение")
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
}

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if uiView.url == nil {
            let request = URLRequest(url: url)
            uiView.load(request)
        }
    }
    
    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        
        init(_ parent: WebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.isLoading = false
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
    }
}

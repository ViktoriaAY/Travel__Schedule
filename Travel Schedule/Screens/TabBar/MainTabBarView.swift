import SwiftUI

struct MainTabView: View {
    @StateObject private var settingsViewModel = SettingsViewModel()
    @Environment(\.colorScheme) private var systemColorScheme

    private var resolvedColorScheme: ColorScheme? {
        guard let userChoice = settingsViewModel.userSelectedDarkMode else {
            return nil // nil означает, что SwiftUI автоматически следует системной теме iPhone
        }
        return userChoice ? .dark : .light
    }

    var body: some View {
        TabView {
            SearchView()
                .tabItem {
                    Image(systemName: "arrow.up.message.fill")
                }

            SettingsView(viewModel: settingsViewModel)
                .tabItem {
                    Image(systemName: "gearshape.fill")
                }
        }
        .tint(Color.ypBlack)
        .preferredColorScheme(resolvedColorScheme)
    }
}


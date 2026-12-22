import SwiftUI

struct MainTabView: View {
    @StateObject private var settingsViewModel = SettingsViewModel()

    var body: some View {
        TabView {
            SearchView()
                .tabItem {
                    Image(systemImage: .searchTab)
                }

            SettingsView(viewModel: settingsViewModel)
                .tabItem {
                    Image(systemImage: .settingsTab)
                }
        }
        .tint(Color.ypBlack)
        .preferredColorScheme(settingsViewModel.isDarkMode ? .dark : .light)
    }
}

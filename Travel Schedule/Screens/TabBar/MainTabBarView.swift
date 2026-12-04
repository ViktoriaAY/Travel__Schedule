import SwiftUI

struct MainTabView: View {
    @StateObject private var settingsViewModel = SettingsViewModel()
    
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.ypWhite)
        appearance.shadowColor = UIColor(Color.ypBlack).withAlphaComponent(0.15)
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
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
        .preferredColorScheme(settingsViewModel.isDarkMode ? .dark : .light)
        .task {
            await NetworkTestRunner().runAllTests()
        }
    }
}

import Foundation
import SwiftUI
import Combine

final class SettingsViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    @Published var isShowingUserAgreement: Bool = false
    
    let apiDisclaimerText = "Приложение использует API «Яндекс.Расписания»"
    let appVersionText = "Версия 1.0 (beta)"
    let agreementURL = URL(string: "https://yandex.ru")
    
    // MARK: - Init
    init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
    }
}

import SwiftUI
import Combine

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    @Published var isShowingUserAgreement: Bool = false
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false

    let agreementURL = URL(string: "https://yandex.ru")
    let apiDisclaimerText = "Приложение использует API «Яндекс.Расписания»"
    let appVersionText = "Версия 1.0 (beta)"

    init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
    }
}

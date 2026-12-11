import SwiftUI
import Combine

final class SettingsViewModel: ObservableObject {
    @Published var userSelectedDarkMode: Bool? = nil
    @Published var isShowingUserAgreement: Bool = false
    @Published var networkError: NetworkErrorType? = nil
    @Published var isLoading: Bool = false

    let agreementURL = URL(string: "https://yandex.ru")
    let apiDisclaimerText = "Приложение использует API «Яндекс.Расписания»"
    let appVersionText = "Версия 1.0 (beta)"
}

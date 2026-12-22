import SwiftUI

enum SystemImages: String {
    case searchTab = "arrow.up.message.fill"
    case settingsTab = "gearshape.fill"
    case chevronLeft = "chevron.left"
    case chevronRight = "chevron.right"
    case close = "xmark"
    case clearText = "xmark.circle.fill"
    case magnifyingGlass = "magnifyingglass"
    case swapArrows = "arrow.2.squarepath"
    case radioOn = "record.circle"
    case radioOff = "circle"
    case checkboxOn = "checkmark.square.fill"
    case checkboxOff = "square"
    case tramFill = "tram.fill"
    case checkmark = "checkmark"
}

extension Image {
    init(systemImage: SystemImages) {
        self.init(systemName: systemImage.rawValue)
    }
}

import Foundation
import SwiftSignalKit
import TelegramCore

/// 12. Disable Story Camera Swipe
public final class AyuGramDisableStorySwipe {
    public static let shared = AyuGramDisableStorySwipe()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.disableStoryCameraSwipe }
        set { AyuGramSettings.shared.updateFeatures { $0.disableStoryCameraSwipe = newValue } }
    }
    
    private init() {}
    
    public func shouldAllowSwipeToCamera() -> Bool {
        return !isEnabled
    }
}

/// Integration: hook into story camera gesture recognizer
public func ayuGramSetupDisableStorySwipeHook() {
    // Disable swipe gesture on story screen
}

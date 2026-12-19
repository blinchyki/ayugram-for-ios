import Foundation
import SwiftSignalKit
import TelegramCore
import AccountContext
import TelegramPresentationData
import Display

/// Main Features Coordinator — initializes and manages all 20 features
public final class AyuGramFeatures {
    public static let shared = AyuGramFeatures()
    
    // Feature instances
    public let antiRevoke = AyuGramAntiRevoke.shared
    public let panicPassword = AyuGramPanicPassword.shared
    public let autoTranslate = AyuGramAutoTranslate.shared
    public let voiceToText = AyuGramVoiceToText.shared
    public let spamFilter = AyuGramSpamFilter.shared
    public let spyMode = AyuGramSpyMode.shared
    public let voiceChanger = AyuGramVoiceChanger.shared
    public let fakeTyping = AyuGramFakeTyping.shared
    public let gravityUI = AyuGramGravityUI.shared
    public let duckMode = AyuGramDuckMode.shared
    public let sessionBackup = AyuGramSessionBackup.shared
    public let dossier = AyuGramDossier.shared
    public let doubleBottom = AyuGramDoubleBottom.shared
    
    private var initialized = false
    
    private init() {}
    
    /// Call once at app startup
    public func initialize(context: AccountContext) {
        guard !initialized else { return }
        initialized = true
        
        // Setup all feature hooks
        ayuGramSetupAntiRevokeHook()
        ayuGramSetupPanicPasswordHook()
        ayuGramSetupAutoTranslateHook()
        ayuGramSetupVoiceToTextHook()
        ayuGramSetupSpamFilterHook()
        ayuGramSetupSpyModeHook()
        ayuGramSetupVoiceChangerHook()
        ayuGramSetupFakeTypingHook()
        ayuGramSetupGravityUIHook()
        ayuGramSetupDuckModeHook()
        ayuGramSetupSessionBackupHook()
        ayuGramSetupDossierHook()
        ayuGramSetupDoubleBottomHook()
        
        // Observe settings changes
        NotificationCenter.default.addObserver(
            forName: AyuGramSettings.didChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.onSettingsChanged()
        }
    }
    
    private func onSettingsChanged() {
        // Features auto-read from settings via computed properties
        // Some need explicit enable/disable:
        if !AyuGramSettings.shared.features.spyModeEnabled {
            spyMode.deactivate()
        }
        if !AyuGramSettings.shared.features.gravityUIEnabled {
            gravityUI.detach()
        }
    }
    
    /// Attach gravity UI to a view (call when view appears)
    public func attachGravityUI(to view: UIView) {
        guard AyuGramSettings.shared.features.gravityUIEnabled else { return }
        gravityUI.attach(to: view)
    }
    
    /// Detach gravity UI (call when view disappears)
    public func detachGravityUI() {
        gravityUI.detach()
    }
}

/// Call from AppDelegate / SceneDelegate didFinishLaunching
public func ayuGramInitializeFeatures(context: AccountContext) {
    AyuGramFeatures.shared.initialize(context: context)
}

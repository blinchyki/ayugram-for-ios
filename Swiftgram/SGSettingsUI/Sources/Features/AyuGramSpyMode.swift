import Foundation
import SwiftSignalKit
import TelegramCore
import TelegramPresentationData
import Display

/// 16. Spy Mode — instant mask names, avatars, previews
public final class AyuGramSpyMode {
    public static let shared = AyuGramSpyMode()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.spyModeEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.spyModeEnabled = newValue } }
    }
    
    public var trigger: SpyTrigger {
        get { SpyTrigger(rawValue: AyuGramSettings.shared.features.spyModeTrigger) ?? .button }
        set { AyuGramSettings.shared.updateFeatures { $0.spyModeTrigger = newValue.rawValue } }
    }
    
    private var isActive = false
    private var originalData: [String: Any] = [:]
    
    private init() {}
    
    public func toggle() {
        isEnabled.toggle()
        if isEnabled { activate() } else { deactivate() }
    }
    
    public func activate() {
        guard !isActive else { return }
        isActive = true
        // Save original state
        NotificationCenter.default.post(name: .AyuGramSpyModeDidActivate, object: nil)
    }
    
    public func deactivate() {
        guard isActive else { return }
        isActive = false
        NotificationCenter.default.post(name: .AyuGramSpyModeDidDeactivate, object: nil)
    }
    
    public func applyMask(to string: String, type: MaskType) -> String {
        guard isActive else { return string }
        switch type {
        case .name: return String(repeating: "•", count: string.count)
        case .username: return "@\(String(repeating: "•", count: max(1, string.count - 1)))"
        case .bio: return String(repeating: "•", count: min(string.count, 20))
        case .preview: return "🔒 " + s("Ayu.Spy.PreviewHidden")
        }
    }
    
    public func shouldMaskAvatar() -> Bool { isActive }
    public func shouldMaskPreview() -> Bool { isActive }
    public func shouldMaskOnline() -> Bool { isActive }
    public func shouldMaskLastSeen() -> Bool { isActive }
}

public enum SpyTrigger: Int {
    case button = 0
    case shake = 1
    case tripleTap = 2
}

public enum MaskType {
    case name, username, bio, preview
}

extension Notification.Name {
    static let AyuGramSpyModeDidActivate = Notification.Name("AyuGram.SpyMode.DidActivate")
    static let AyuGramSpyModeDidDeactivate = Notification.Name("AyuGram.SpyMode.DidDeactivate")
}

/// Integration: hook into UI rendering pipeline
public func ayuGramSetupSpyModeHook() {
    // Swizzle or observe UI updates to apply masks
}

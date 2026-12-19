import Foundation
import AVFoundation
import TelegramCore

/// 8. Video Messages with Back Camera by default
public final class AyuGramVideoBackCamera {
    public static let shared = AyuGramVideoBackCamera()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.videoMessagesBackCamera }
        set { AyuGramSettings.shared.updateFeatures { $0.videoMessagesBackCamera = newValue } }
    }
    
    public var preferredPosition: AVCaptureDevice.Position {
        isEnabled ? .back : .front
    }
    
    private init() {}
    
    public func getPreferredCameraPosition() -> AVCaptureDevice.Position {
        preferredPosition
    }
}

/// Integration: hook into video message recording setup
public func ayuGramSetupVideoBackCameraHook() {
    // Override default camera position in round video recorder
}

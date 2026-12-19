import Foundation
import SwiftSignalKit
import TelegramCore
import MediaPlayer

/// 11. Seek in Mini Player — forward/backward in lock screen / control center
public final class AyuGramMiniPlayerSeek {
    public static let shared = AyuGramMiniPlayerSeek()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.miniPlayerSeekEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.miniPlayerSeekEnabled = newValue } }
    }
    
    public var seekStep: Int32 {
        get { AyuGramSettings.shared.features.miniPlayerSeekStep }
        set { AyuGramSettings.shared.updateFeatures { $0.miniPlayerSeekStep = newValue } }
    }
    
    private let commandCenter = MPRemoteCommandCenter.shared()
    private var playerObserver: Any?
    
    private init() {}
    
    public func setupRemoteCommands(player: AVPlayer) {
        guard isEnabled else { return }
        
        // Remove existing
        commandCenter.skipForwardCommand.isEnabled = false
        commandCenter.skipBackwardCommand.isEnabled = false
        
        // Add custom skip commands
        commandCenter.changePlaybackPositionCommand.isEnabled = true
        
        let interval = seekStep
        commandCenter.skipForwardCommand.preferredIntervals = [NSNumber(value: interval)]
        commandCenter.skipBackwardCommand.preferredIntervals = [NSNumber(value: interval)]
        
        commandCenter.skipForwardCommand.addTarget { [weak player] _ in
            guard let player = player else { return .commandFailed }
            let newTime = player.currentTime() + CMTime(seconds: Double(interval), preferredTimescale: 1)
            player.seek(to: newTime)
            return .success
        }
        
        commandCenter.skipBackwardCommand.addTarget { [weak player] _ in
            guard let player = player else { return .commandFailed }
            let newTime = player.currentTime() - CMTime(seconds: Double(interval), preferredTimescale: 1)
            player.seek(to: newTime)
            return .success
        }
    }
    
    public func cleanup() {
        commandCenter.skipForwardCommand.removeTarget(nil)
        commandCenter.skipBackwardCommand.removeTarget(nil)
        commandCenter.changePlaybackPositionCommand.isEnabled = false
    }
}

/// Integration: hook into audio/video player
public func ayuGramSetupMiniPlayerSeekHook() {
    // Call setupRemoteCommands when player starts
}

import Foundation
import SwiftSignalKit
import TelegramCore

/// 20. Duck Mode — duck instead of fire for dual accounts
public final class AyuGramDuckMode {
    public static let shared = AyuGramDuckMode()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.duckModeEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.duckModeEnabled = newValue } }
    }
    
    private var duckStates: [EnginePeer.Id: DuckState] = [:]
    
    private init() {}
    
    public func updateState(for peerId: EnginePeer.Id, myId: EnginePeer.Id, messagesToday: Int) {
        guard isEnabled else { return }
        
        let state: DuckState
        if messagesToday > 0 {
            state = .happy(day: messagesToday)
        } else {
            state = .sad
        }
        duckStates[peerId] = state
    }
    
    public func getState(for peerId: EnginePeer.Id) -> DuckState {
        return duckStates[peerId] ?? .neutral
    }
    
    public func getEmoji(for state: DuckState) -> String {
        switch state {
        case .happy(let day): return day >= 7 ? "🦆🔥" : "🦆"
        case .sad: return "🦆😢"
        case .neutral: return "🦆"
        }
    }
    
    public func getDescription(for state: DuckState) -> String {
        switch state {
        case .happy(let day):
            return day == 1 ? "Первый день вместе!" : "День \(day) — уточка рада!"
        case .sad: return "Уточка плачет — сегодня ещё не писали"
        case .neutral: return "Уточка ждёт сообщений"
        }
    }
}

public enum DuckState: Equatable {
    case happy(day: Int)
    case sad
    case neutral
}

/// Integration: hook into chat list header / profile header for dual accounts
public func ayuGramSetupDuckModeHook() {
    // Replace fire emoji with duck for dual-account chats
}

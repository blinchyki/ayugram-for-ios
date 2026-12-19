import Foundation
import SwiftSignalKit
import Postbox
import TelegramCore

/// 1. Anti-Revoke / Double Bottom — keep deleted/disappearing messages locally
public final class AyuGramAntiRevoke {
    public static let shared = AyuGramAntiRevoke()
    
    private let queue = DispatchQueue(label: "AyuGramAntiRevoke", qos: .utility)
    private var disabled = false
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.snapshot.antiRevoke }
        set { AyuGramSettings.shared.update { $0.antiRevoke = newValue } }
    }
    
    private init() {}
    
    /// Call when a message is deleted/revoked to save it locally
    public func handleRevokedMessage(_ message: EngineMessage, peerId: EnginePeer.Id) {
        guard isEnabled, !disabled else { return }
        
        queue.async {
            // Store in local database with special flag
            let key = "revoked_\(peerId.id)_\(message.id.id)"
            let data = try? JSONEncoder().encode(RevokedMessage(
                message: message,
                revokedAt: Date().timeIntervalSince1970,
                originalPeerId: peerId.id
            ))
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    /// Get all revoked messages for a peer
    public func getRevokedMessages(peerId: EnginePeer.Id) -> [RevokedMessage] {
        let prefix = "revoked_\(peerId.id)_"
        return UserDefaults.standard.dictionaryRepresentation()
            .compactMap { key, value -> RevokedMessage? in
                guard key.hasPrefix(prefix), let data = value as? Data else { return nil }
                return try? JSONDecoder().decode(RevokedMessage.self, from: data)
            }
            .sorted { $0.revokedAt > $1.revokedAt }
    }
    
    public func clearRevokedMessages(peerId: EnginePeer.Id) {
        let prefix = "revoked_\(peerId.id)_"
        for key in UserDefaults.standard.dictionaryRepresentation().keys where key.hasPrefix(prefix) {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}

private struct RevokedMessage: Codable {
    let message: EngineMessage
    let revokedAt: TimeInterval
    let originalPeerId: Int64
}

/// Integration: hook into message deletion
public func ayuGramSetupAntiRevokeHook() {
    // This would be called from message processing pipeline
    // to intercept MessageRevoke operations
}

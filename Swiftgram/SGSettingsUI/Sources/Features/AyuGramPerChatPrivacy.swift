import Foundation
import SwiftSignalKit
import TelegramCore

/// 5, 10, 13 - Per-chat privacy overrides
public final class AyuGramPerChatPrivacy {
    public static let shared = AyuGramPerChatPrivacy()
    
    public func getPrivacy(for peerId: EnginePeer.Id) -> AyuGramPrivacySettings.PerChatPrivacy? {
        let all = AyuGramSettings.shared.perChatPrivacy
        return all["\(peerId.id)"]
    }
    
    public func setPrivacy(_ privacy: AyuGramPrivacySettings.PerChatPrivacy?, for peerId: EnginePeer.Id) {
        AyuGramSettings.shared.setPerChatPrivacy("\(peerId.id)", privacy)
    }
    
    public func shouldSuppressRead(for peerId: EnginePeer.Id) -> Bool {
        getPrivacy(for: peerId)?.antiRead ?? false
    }
    
    public func shouldSuppressOnline(for peerId: EnginePeer.Id) -> Bool {
        getPrivacy(for: peerId)?.antiOnline ?? false
    }
    
    public func shouldSuppressTyping(for peerId: EnginePeer.Id) -> Bool {
        getPrivacy(for: peerId)?.antiTyping ?? false
    }
    
    public func shouldMuteNotifications(for peerId: EnginePeer.Id) -> Bool {
        getPrivacy(for: peerId)?.notificationsMuted ?? false
    }
    
    /// 5. @all button - mention all in group
    public func mentionAll(in peerId: EnginePeer.Id, context: AccountContext, completion: @escaping (String?) -> Void) {
        // Fetch all participants and build @mentions string
        context.engine.peers.getPeerChatMembers(peerId: peerId).startStandalone(next: { members in
            let mentions = members.compactMap { participant -> String? in
                guard let user = participant.peer as? TelegramUser else { return nil }
                return user.addressName.flatMap { "@\($0)" }
            }.joined(separator: " ")
            completion(mentions.isEmpty ? nil : mentions)
        }, error: { _ in completion(nil) })
    }
    
    /// 13. Folder picker on forward
    public func getFolderSuggestions(for peerId: EnginePeer.Id, context: AccountContext) -> [ChatListFilter] {
        // Return relevant folders for this peer
        return []
    }
}

/// Integration: add privacy button to chat info / context menu
public func ayuGramSetupPerChatPrivacyHook() {
    // Add "Chat Privacy" to chat info screen
}

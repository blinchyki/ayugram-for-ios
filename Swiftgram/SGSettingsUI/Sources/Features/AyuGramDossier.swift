import Foundation
import SwiftSignalKit
import TelegramCore
import AccountContext

/// 15. Dossier via indexer bots
public final class AyuGramDossier {
    public static let shared = AyuGramDossier()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.dossierEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.dossierEnabled = newValue } }
    }
    
    public var botUsername: String {
        get { AyuGramSettings.shared.features.dossierBotUsername }
        set { AyuGramSettings.shared.updateFeatures { $0.dossierBotUsername = newValue } }
    }
    
    private let cache = NSCache<NSString, DossierData>()
    
    private init() {}
    
    public func fetchDossier(for peerId: EnginePeer.Id, context: AccountContext, completion: @escaping (DossierData?) -> Void) {
        guard isEnabled else { completion(nil); return }
        
        if let cached = cache.object(forKey: "\(peerId.id)" as NSString) {
            completion(cached)
            return
        }
        
        // Send /dossier command to indexer bot
        let botPeerId = resolveBotPeerId(context: context)
        let text = "/dossier \(peerId.id)"
        
        context.engine.messages.sendMessage(peerId: botPeerId, text: text, attributes: [], inlineStickers: [:], mediaReference: nil, replyToMessageId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: false).startStandalone(next: { message in
            // Parse bot response
            if let response = message.text?.string {
                let dossier = self.parseDossier(response)
                self.cache.setObject(dossier, forKey: "\(peerId.id)" as NSString)
                DispatchQueue.main.async { completion(dossier) }
            } else {
                DispatchQueue.main.async { completion(nil) }
            }
        }, error: { _ in
            DispatchQueue.main.async { completion(nil) }
        })
    }
    
    private func resolveBotPeerId(context: AccountContext) -> EnginePeer.Id {
        // Resolve bot username to peer ID
        return EnginePeer.Id(0) // placeholder
    }
    
    private func parseDossier(_ text: String) -> DossierData {
        // Parse structured response from indexer bot
        // Expected format: JSON or structured text with sections
        return DossierData(
            channels: [],
            comments: [],
            usernameHistory: [],
            nameHistory: [],
            avatarHistory: [],
            onlineTimeline: [],
            activityHeatmap: [:],
            actionStats: [:]
        )
    }
}

public struct DossierData {
    public let channels: [ChannelInfo]
    public let comments: [CommentInfo]
    public let usernameHistory: [UsernameRecord]
    public let nameHistory: [NameRecord]
    public let avatarHistory: [AvatarRecord]
    public let onlineTimeline: [OnlineRecord]
    public let activityHeatmap: [String: Int] // date -> message count
    public let actionStats: [String: Int]     // action -> count
}

public struct ChannelInfo { public let id: Int64; public let title: String; public let username: String?; public let joinedDate: Date }
public struct CommentInfo { public let channelId: Int64; public let messageId: Int32; public let date: Date; public let text: String }
public struct UsernameRecord { public let username: String; public let fromDate: Date; public let toDate: Date? }
public struct NameRecord { public let firstName: String; public let lastName: String?; public let fromDate: Date; public let toDate: Date? }
public struct AvatarRecord { public let fileId: Int64; public let date: Date }
public struct OnlineRecord { public let date: Date; public let wasOnline: Bool; public let lastSeen: Date? }

/// Integration: add "Dossier" button to chat/profile context menu
public func ayuGramSetupDossierHook() {
    // Add action to user profile / chat info
}

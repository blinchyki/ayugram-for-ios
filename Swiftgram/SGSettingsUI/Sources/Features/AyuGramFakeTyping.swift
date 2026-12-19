import Foundation
import SwiftSignalKit
import TelegramCore
import AccountContext

/// 18. Fake Typing Indicator — show "typing..." without actually typing
public final class AyuGramFakeTyping {
    public static let shared = AyuGramFakeTyping()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.fakeTypingEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.fakeTypingEnabled = newValue } }
    }
    
    public var duration: Int32 {
        get { AyuGramSettings.shared.features.fakeTypingDuration }
        set { AyuGramSettings.shared.updateFeatures { $0.fakeTypingDuration = newValue } }
    }
    
    private var activeChats: Set<EnginePeer.Id> = []
    private var timers: [EnginePeer.Id: Timer] = [:]
    
    private init() {}
    
    public func startFakeTyping(peerId: EnginePeer.Id, context: AccountContext) {
        guard isEnabled, !activeChats.contains(peerId) else { return }
        
        activeChats.insert(peerId)
        
        // Send typing indicator via MTProto
        context.engine.messages.sendChatAction(peerId: peerId, action: .typing).startStandalone()
        
        // Auto-stop after duration
        let timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(duration), repeats: false) { [weak self] _ in
            self?.stopFakeTyping(peerId: peerId, context: context)
        }
        timers[peerId] = timer
    }
    
    public func stopFakeTyping(peerId: EnginePeer.Id, context: AccountContext) {
        guard activeChats.contains(peerId) else { return }
        
        activeChats.remove(peerId)
        timers[peerId]?.invalidate()
        timers.removeValue(forKey: peerId)
        
        // Send cancel typing
        context.engine.messages.sendChatAction(peerId: peerId, action: .cancel).startStandalone()
    }
    
    public func startPrankTimer(peerId: EnginePeer.Id, context: AccountContext, interval: TimeInterval) {
        // Periodic fake typing for prank
        guard isEnabled else { return }
        
        let timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.startFakeTyping(peerId: peerId, context: context)
            // Auto-stop after short duration
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                self?.stopFakeTyping(peerId: peerId, context: context)
            }
        }
        timers[peerId] = timer
    }
    
    public func stopAll(context: AccountContext) {
        for peerId in activeChats {
            stopFakeTyping(peerId: peerId, context: context)
        }
    }
}

/// Integration: hook into chat input bar / long-press menu
public func ayuGramSetupFakeTypingHook() {
    // Add "Fake Typing" action to chat input bar long-press menu
}

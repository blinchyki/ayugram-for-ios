import Foundation
import SwiftSignalKit
import TelegramCore

/// 9. Spam Filter by stop-words
public final class AyuGramSpamFilter {
    public static let shared = AyuGramSpamFilter()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.spamFilterEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.spamFilterEnabled = newValue } }
    }
    
    public var stopWords: [String] {
        get { AyuGramSettings.shared.features.spamFilterWords.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces).lowercased() }.filter { !$0.isEmpty } }
        set { AyuGramSettings.shared.updateFeatures { $0.spamFilterWords = newValue.joined(separator: ", ") } }
    }
    
    public var action: SpamAction {
        get { SpamAction(rawValue: AyuGramSettings.shared.features.spamFilterAction) ?? .dim }
        set { AyuGramSettings.shared.updateFeatures { $0.spamFilterAction = newValue.rawValue } }
    }
    
    private let regexCache = NSCache<NSString, NSRegularExpression>()
    
    private init() {}
    
    public func checkMessage(_ message: EngineMessage) -> SpamResult {
        guard isEnabled, !stopWords.isEmpty else { return .clean }
        
        let text = message.text?.string.lowercased() ?? ""
        guard !text.isEmpty else { return .clean }
        
        for word in stopWords {
            if text.contains(word) {
                return .spam(word: word, action: action)
            }
        }
        return .clean
    }
    
    public func checkMessageRegex(_ message: EngineMessage) -> SpamResult {
        // Extended: support regex patterns in stop words
        let text = message.text?.string ?? ""
        for pattern in stopWords where pattern.hasPrefix("regex:") {
            let regexPattern = String(pattern.dropFirst(6))
            if let regex = try? NSRegularExpression(pattern: regexPattern, options: .caseInsensitive),
               regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) != nil {
                return .spam(word: pattern, action: action)
            }
        }
        return checkMessage(message)
    }
}

public enum SpamAction: Int {
    case dim = 0      // Dim the message
    case hide = 1     // Hide completely
    case notify = 2   // Show notification but keep visible
}

public enum SpamResult {
    case clean
    case spam(word: String, action: SpamAction)
}

/// Integration: hook into chat list / message rendering
public func ayuGramSetupSpamFilterHook() {
    // Called when rendering message in chat list or chat screen
}

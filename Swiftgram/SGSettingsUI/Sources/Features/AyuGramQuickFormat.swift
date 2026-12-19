import Foundation
import UIKit
import TelegramPresentationData

/// 6. Quick Format Toolbar — one-tap text formatting
public final class AyuGramQuickFormat {
    public static let shared = AyuGramQuickFormat()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.quickFormatToolbar }
        set { AyuGramSettings.shared.updateFeatures { $0.quickFormatToolbar = newValue } }
    }
    
    public let formats: [QuickFormat] = [
        QuickFormat(id: "bold", symbol: "bold", title: "Bold", markdown: "**", attributes: [.font: UIFont.boldSystemFont(ofSize: 17)]),
        QuickFormat(id: "italic", symbol: "italic", title: "Italic", markdown: "_", attributes: [.font: UIFont.italicSystemFont(ofSize: 17)]),
        QuickFormat(id: "mono", symbol: "curlybraces", title: "Mono", markdown: "`", attributes: [.font: UIFont.monospacedSystemFont(ofSize: 17, weight: .regular)]),
        QuickFormat(id: "strike", symbol: "strikethrough", title: "Strike", markdown: "~", attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]),
        QuickFormat(id: "underline", symbol: "underline", title: "Underline", markdown: "", attributes: [.underlineStyle: NSUnderlineStyle.single.rawValue]),
        QuickFormat(id: "spoiler", symbol: "eye.slash", title: "Spoiler", markdown: "||", attributes: [:]),
        QuickFormat(id: "link", symbol: "link", title: "Link", markdown: "", attributes: [:]),
        QuickFormat(id: "quote", symbol: "quote.bubble", title: "Quote", markdown: "> ", attributes: [:]),
        QuickFormat(id: "code", symbol: "chevron.left.forwardslash.chevron.right", title: "Code Block", markdown: "```\n\n```", attributes: [:]),
    ]
    
    private init() {}
    
    public func applyFormat(_ format: QuickFormat, to textView: UITextView, selectedRange: NSRange) {
        let text = textView.text as NSString
        let selectedText = text.substring(with: selectedRange)
        
        var newText = ""
        var newRange = selectedRange
        
        if format.id == "link" {
            // Show link input
            return
        } else if format.id == "code" {
            newText = format.markdown
            newRange = NSRange(location: selectedRange.location + 4, length: 0)
        } else if selectedText.isEmpty {
            newText = format.markdown + format.markdown
            newRange = NSRange(location: selectedRange.location + format.markdown.count, length: 0)
        } else {
            newText = format.markdown + selectedText + format.markdown
            newRange = NSRange(location: selectedRange.location, length: newText.count)
        }
        
        textView.textStorage.replaceCharacters(in: selectedRange, with: NSAttributedString(string: newText, attributes: format.attributes))
        textView.selectedRange = newRange
    }
}

public struct QuickFormat {
    public let id: String
    public let symbol: String
    public let title: String
    public let markdown: String
    public let attributes: [NSAttributedString.Key: Any]
}

/// Integration: add toolbar above keyboard in chat input
public func ayuGramSetupQuickFormatHook() {
    // Add inputAccessoryView to chat text view
}

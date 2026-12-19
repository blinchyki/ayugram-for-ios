import Foundation
import SwiftSignalKit
import TelegramCore
import AccountContext

/// 3. Auto-Translate entire chat in real-time
public final class AyuGramAutoTranslate {
    public static let shared = AyuGramAutoTranslate()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.autoTranslateEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.autoTranslateEnabled = newValue } }
    }
    
    public var targetLanguage: String {
        get { AyuGramSettings.shared.features.autoTranslateTargetLang }
        set { AyuGramSettings.shared.updateFeatures { $0.autoTranslateTargetLang = newValue } }
    }
    
    public var provider: TranslateProvider {
        get { TranslateProvider(rawValue: AyuGramSettings.shared.features.autoTranslateProvider) ?? .apple }
        set { AyuGramSettings.shared.updateFeatures { $0.autoTranslateProvider = newValue.rawValue } }
    }
    
    public var apiKey: String {
        get { AyuGramSettings.shared.features.autoTranslateApiKey }
        set { AyuGramSettings.shared.updateFeatures { $0.autoTranslateApiKey = newValue } }
    }
    
    private let cache = NSCache<NSString, NSString>()
    private let queue = DispatchQueue(label: "AyuGramAutoTranslate", qos: .userInitiated)
    
    private init() {}
    
    public func translate(_ text: String, from sourceLang: String? = nil, completion: @escaping (String?) -> Void) {
        guard isEnabled, !text.isEmpty else { completion(nil); return }
        
        let cacheKey = "\(sourceLang ?? "auto"):\(targetLanguage):\(text)" as NSString
        if let cached = cache.object(forKey: cacheKey) {
            completion(cached as String)
            return
        }
        
        queue.async { [weak self] in
            self?.performTranslation(text: text, sourceLang: sourceLang) { result in
                if let result { self?.cache.setObject(result as NSString, forKey: cacheKey) }
                DispatchQueue.main.async { completion(result) }
            }
        }
    }
    
    private func performTranslation(text: String, sourceLang: String?, completion: @escaping (String?) -> Void) {
        switch provider {
        case .apple:
            translateWithApple(text: text, sourceLang: sourceLang, targetLang: targetLanguage, completion: completion)
        case .google:
            translateWithGoogle(text: text, sourceLang: sourceLang, targetLang: targetLanguage, completion: completion)
        case .deepL:
            translateWithDeepL(text: text, sourceLang: sourceLang, targetLang: targetLanguage, completion: completion)
        case .libreTranslate:
            translateWithLibreTranslate(text: text, sourceLang: sourceLang, targetLang: targetLanguage, completion: completion)
        }
    }
    
    private func translateWithApple(text: String, sourceLang: String?, targetLang: String, completion: @escaping (String?) -> Void) {
        if #available(iOS 15.0, *) {
            let request = TranslationSession.Request(sourceText: text, targetLanguage: Locale(identifier: targetLang))
            TranslationSession.shared.translate(request) { result in
                completion(result.targetText)
            }
        } else {
            completion(nil)
        }
    }
    
    private func translateWithGoogle(text: String, sourceLang: String?, targetLang: String, completion: @escaping (String?) -> Void) {
        guard !apiKey.isEmpty else { completion(nil); return }
        let urlString = "https://translation.googleapis.com/language/translate/v2?key=\(apiKey)&q=\(text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&target=\(targetLang)&source=\(sourceLang ?? "auto")"
        guard let url = URL(string: urlString) else { completion(nil); return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let translations = (json["data"] as? [String: Any])?["translations"] as? [[String: Any]],
                  let translated = translations.first?["translatedText"] as? String else {
                completion(nil)
                return
            }
            completion(translated)
        }.resume()
    }
    
    private func translateWithDeepL(text: String, sourceLang: String?, targetLang: String, completion: @escaping (String?) -> Void) {
        guard !apiKey.isEmpty else { completion(nil); return }
        var components = URLComponents(string: "https://api-free.deepl.com/v2/translate")!
        components.queryItems = [
            URLQueryItem(name: "auth_key", value: apiKey),
            URLQueryItem(name: "text", value: text),
            URLQueryItem(name: "target_lang", value: targetLang.uppercased())
        ]
        if let source = sourceLang { components.queryItems?.append(URLQueryItem(name: "source_lang", value: source.uppercased())) }
        guard let url = components.url else { completion(nil); return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let translations = json["translations"] as? [[String: Any]],
                  let translated = translations.first?["text"] as? String else {
                completion(nil)
                return
            }
            completion(translated)
        }.resume()
    }
    
    private func translateWithLibreTranslate(text: String, sourceLang: String?, targetLang: String, completion: @escaping (String?) -> Void) {
        guard let url = URL(string: "\(apiKey)/translate") else { completion(nil); return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = ["q": text, "source": sourceLang ?? "auto", "target": targetLang, "format": "text"]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard let data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let translated = json["translatedText"] as? String else {
                completion(nil)
                return
            }
            completion(translated)
        }.resume()
    }
}

public enum TranslateProvider: Int {
    case apple = 0
    case google = 1
    case deepL = 2
    case libreTranslate = 3
}

/// Integration: hook into message rendering
public func ayuGramSetupAutoTranslateHook() {
    // Called when displaying message text
}

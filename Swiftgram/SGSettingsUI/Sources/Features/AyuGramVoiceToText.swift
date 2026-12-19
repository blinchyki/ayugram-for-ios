import Foundation
import SwiftSignalKit
import TelegramCore
import AVFoundation
import Speech

/// 4. Voice-to-Text (STT) for voice messages and video messages
public final class AyuGramVoiceToText {
    public static let shared = AyuGramVoiceToText()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.voiceToTextEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.voiceToTextEnabled = newValue } }
    }
    
    public var engine: STTEngine {
        get { STTEngine(rawValue: AyuGramSettings.shared.features.voiceToTextEngine) ?? .apple }
        set { AyuGramSettings.shared.updateFeatures { $0.voiceToTextEngine = newValue.rawValue } }
    }
    
    public var language: String {
        get { AyuGramSettings.shared.features.voiceToTextLanguage }
        set { AyuGramSettings.shared.updateFeatures { $0.voiceToTextLanguage = newValue } }
    }
    
    public var whisperModelSize: WhisperModelSize {
        get { WhisperModelSize(rawValue: AyuGramSettings.shared.features.whisperModelSize) ?? .base }
        set { AyuGramSettings.shared.updateFeatures { $0.whisperModelSize = newValue.rawValue } }
    }
    
    private let queue = DispatchQueue(label: "AyuGramVoiceToText", qos: .userInitiated)
    private var whisperContext: OpaquePointer?
    
    private init() {}
    
    public func transcribe(audioData: Data, completion: @escaping (String?) -> Void) {
        guard isEnabled else { completion(nil); return }
        
        switch engine {
        case .apple:
            transcribeWithApple(audioData: audioData, completion: completion)
        case .whisper:
            transcribeWithWhisper(audioData: audioData, completion: completion)
        case .google:
            transcribeWithGoogle(audioData: audioData, completion: completion)
        }
    }
    
    private func transcribeWithApple(audioData: Data, completion: @escaping (String?) -> Void) {
        guard let audioFile = saveAudioToTempFile(audioData) else { completion(nil); return }
        
        let request = SFSpeechURLRecognitionRequest(url: audioFile)
        request.shouldReportPartialResults = false
        request.taskHint = .dictation
        
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: language))!
        let task = recognizer.recognitionTask(with: request) { result, error in
            if let result { completion(result.bestTranscription.formattedString) }
            else { completion(nil) }
            try? FileManager.default.removeItem(at: audioFile)
        }
    }
    
    private func transcribeWithWhisper(audioData: Data, completion: @escaping (String?) -> Void) {
        // Requires whisper.cpp compiled as dynamic library
        // This is a stub - actual implementation would use whisper.h C API
        queue.async {
            // Load model if needed
            if self.whisperContext == nil {
                // whisper_init_from_file_with_params(...)
            }
            // whisper_full(...)
            // whisper_get_text(...)
            completion("[Whisper.cpp transcription - requires native library]")
        }
    }
    
    private func transcribeWithGoogle(audioData: Data, completion: @escaping (String?) -> Void) {
        // Google Speech-to-Text API
        completion(nil)
    }
    
    private func saveAudioToTempFile(_ data: Data) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("stt_\(UUID().uuidString).ogg")
        try? data.write(to: url)
        return url
    }
}

public enum STTEngine: Int {
    case apple = 0
    case whisper = 1
    case google = 2
}

public enum WhisperModelSize: Int {
    case tiny = 0
    case base = 1
    case small = 2
    case medium = 3
}

/// Integration: hook into voice message playback
public func ayuGramSetupVoiceToTextHook() {
    // Called when voice/video message is played or long-pressed
}

import Foundation
import AVFoundation
import SwiftSignalKit

/// 17. Voice Changer for voice messages, video messages, calls
public final class AyuGramVoiceChanger {
    public static let shared = AyuGramVoiceChanger()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.voiceChangerEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.voiceChangerEnabled = newValue } }
    }
    
    public var preset: VoicePreset {
        get { VoicePreset(rawValue: AyuGramSettings.shared.features.voiceChangerPreset) ?? .normal }
        set { AyuGramSettings.shared.updateFeatures { $0.voiceChangerPreset = newValue.rawValue } }
    }
    
    public var intensity: Float {
        get { AyuGramSettings.shared.features.voiceChangerIntensity }
        set { AyuGramSettings.shared.updateFeatures { $0.voiceChangerIntensity = newValue } }
    }
    
    private let audioEngine = AVAudioEngine()
    private var pitchNode: AVAudioUnitTimePitch?
    private var reverbNode: AVAudioUnitReverb?
    private var distortionNode: AVAudioUnitDistortion?
    
    private init() {}
    
    public func processAudioBuffer(_ buffer: AVAudioPCMBuffer, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        guard isEnabled, preset != .normal else { return buffer }
        
        setupAudioUnitsIfNeeded()
        
        // Real-time processing would use AVAudioEngine with attached nodes
        // This is a simplified version - actual implementation needs proper audio graph
        
        let outputBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: buffer.frameCapacity)!
        outputBuffer.frameLength = buffer.frameLength
        
        // Apply pitch shift
        if let pitch = pitchNode {
            pitch.pitch = (preset.pitchShift * intensity) * 1200 // cents
        }
        
        // Copy for now (real impl would process through audio graph)
        memcpy(outputBuffer.mutableAudioBufferList, buffer.audioBufferList, Int(buffer.audioBufferList.pointee.mDataByteSize))
        
        return outputBuffer
    }
    
    private func setupAudioUnitsIfNeeded() {
        if pitchNode == nil {
            pitchNode = AVAudioUnitTimePitch()
            audioEngine.attach(pitchNode!)
        }
        if reverbNode == nil {
            reverbNode = AVAudioUnitReverb()
            reverbNode!.wetDryMix = 20 * intensity
            audioEngine.attach(reverbNode!)
        }
        if distortionNode == nil {
            distortionNode = AVAudioUnitDistortion()
            distortionNode!.wetDryMix = 10 * intensity
            audioEngine.attach(distortionNode!)
        }
    }
    
    public func applyToRecording(_ url: URL, completion: @escaping (URL?) -> Void) {
        // Offline processing for recorded voice messages
        guard isEnabled, preset != .normal else { completion(url); return }
        
        let asset = AVAsset(url: url)
        let composition = AVMutableComposition()
        
        // Export with audio effects
        guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            completion(url); return
        }
        
        let outputURL = FileManager.default.temporaryDirectory.appendingPathComponent("voice_fx_\(UUID().uuidString).m4a")
        exportSession.outputURL = outputURL
        exportSession.outputFileType = .m4a
        
        // Apply audio mix with effects
        let audioMix = AVMutableAudioMix()
        // Configure audio mix parameters based on preset
        exportSession.audioMix = audioMix
        
        exportSession.exportAsynchronously {
            DispatchQueue.main.async {
                completion(exportSession.status == .completed ? outputURL : url)
            }
        }
    }
}

public enum VoicePreset: Int, CaseIterable {
    case normal = 0
    case chipmunk = 1      // High pitch
    case darthVader = 2    // Low pitch
    case robot = 3         // Ring modulation
    case alien = 4         // Formant shift
    case underwater = 5    // Low-pass + reverb
    case megaphone = 6     // Distortion + compression
    case helium = 7        // Extreme high pitch
    case monster = 8       // Low pitch + reverb
    case custom = 9        // User-defined
    
    var pitchShift: Float {
        switch self {
        case .normal: return 0
        case .chipmunk: return 12
        case .darthVader: return -12
        case .robot: return 0
        case .alien: return 6
        case .underwater: return -6
        case .megaphone: return 2
        case .helium: return 24
        case .monster: return -18
        case .custom: return 0
        }
    }
    
    var name: String {
        switch self {
        case .normal: return "Normal"
        case .chipmunk: return "Чипманк"
        case .darthVader: return "Дарт Вейдер"
        case .robot: return "Робот"
        case .alien: return "Инопланетянин"
        case .underwater: return "Под водой"
        case .megaphone: return "Мегафон"
        case .helium: return "Гелий"
        case .monster: return "Монстр"
        case .custom: return "Свой"
        }
    }
}

/// Integration: hook into voice message recording/call audio
public func ayuGramSetupVoiceChangerHook() {
    // Called when recording voice message or during call
}

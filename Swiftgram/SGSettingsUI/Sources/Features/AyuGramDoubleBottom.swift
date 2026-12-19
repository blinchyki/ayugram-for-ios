import Foundation
import SwiftSignalKit
import TelegramCore
import LocalAuthentication

/// 1. Double Bottom — dual password for different profiles
public final class AyuGramDoubleBottom {
    public static let shared = AyuGramDoubleBottom()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.doubleBottomEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.doubleBottomEnabled = newValue } }
    }
    
    public var profileName: String {
        get { AyuGramSettings.shared.features.doubleBottomProfileName }
        set { AyuGramSettings.shared.updateFeatures { $0.doubleBottomProfileName = newValue } }
    }
    
    public var passwordHash: String? {
        get { AyuGramSettings.shared.features.doubleBottomPasswordHash }
        set { AyuGramSettings.shared.updateFeatures { $0.doubleBottomPasswordHash = newValue } }
    }
    
    private var currentProfile: Profile = .main
    private var hiddenData: [String: Data] = [:]
    
    private init() {}
    
    public enum Profile {
        case main
        case hidden
    }
    
    public func switchProfile(to profile: Profile, password: String?, completion: @escaping (Bool) -> Void) {
        guard isEnabled else { completion(false); return }
        
        switch (currentProfile, profile) {
        case (.main, .hidden):
            // Verify hidden password
            guard let hash = passwordHash, let pwd = password, verifyPassword(pwd, hash: hash) else {
                completion(false); return
            }
            hideMainData()
            revealHiddenData()
            currentProfile = .hidden
            completion(true)
            
        case (.hidden, .main):
            // No password needed to return to main
            hideHiddenData()
            revealMainData()
            currentProfile = .main
            completion(true)
            
        default:
            completion(false)
        }
    }
    
    public func setHiddenPassword(_ password: String) {
        let hash = hashPassword(password)
        passwordHash = hash
        AyuGramSettings.shared.updateFeatures { $0.doubleBottomEnabled = true }
    }
    
    public func storeHidden(_ key: String, data: Data) {
        guard currentProfile == .hidden else { return }
        hiddenData[key] = data
    }
    
    public func getHidden(_ key: String) -> Data? {
        guard currentProfile == .hidden else { return nil }
        return hiddenData[key]
    }
    
    public func getCurrentProfile() -> Profile { currentProfile }
    
    private func hideMainData() {
        // Move main chats/contacts to hidden storage
    }
    
    private func revealHiddenData() {
        // Load hidden chats/contacts
    }
    
    private func hideHiddenData() {
        // Save hidden data, restore main
    }
    
    private func revealMainData() {
        // Restore main data
    }
    
    private func verifyPassword(_ password: String, hash: String) -> Bool {
        let inputHash = hashPassword(password)
        return constantTimeCompare(inputHash, hash)
    }
    
    private func hashPassword(_ password: String) -> String {
        let data = Data(password.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    private func constantTimeCompare(_ a: String, _ b: String) -> Bool {
        guard a.count == b.count else { return false }
        var result = 0
        for (ca, cb) in zip(a.utf8, b.utf8) {
            result |= Int(ca) ^ Int(cb)
        }
        return result == 0
    }
}

import CryptoKit

/// Integration: hook into app lock / profile switcher
public func ayuGramSetupDoubleBottomHook() {
    // Add profile switcher to app lock screen or settings
}

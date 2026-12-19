import Foundation
import LocalAuthentication
import SwiftSignalKit
import TelegramCore
import AccountContext

/// 2. Panic Password — emergency wipe/exit on special password
public final class AyuGramPanicPassword {
    public static let shared = AyuGramPanicPassword()
    
    private let context = LAContext()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.snapshot.panicPasswordEnabled }
        set { AyuGramSettings.shared.update { $0.panicPasswordEnabled = newValue } }
    }
    
    public var passwordHash: String? {
        get { AyuGramSettings.shared.snapshot.panicPasswordHash }
        set { AyuGramSettings.shared.update { $0.panicPasswordHash = newValue } }
    }
    
    private init() {}
    
    /// Check if entered password matches panic password
    public func checkPanicPassword(_ password: String) -> Bool {
        guard isEnabled, let hash = passwordHash else { return false }
        let inputHash = sha256(password)
        return constantTimeCompare(inputHash, hash)
    }
    
    /// Set new panic password
    public func setPanicPassword(_ password: String) {
        let hash = sha256(password)
        passwordHash = hash
        AyuGramSettings.shared.update { $0.panicPasswordEnabled = true }
    }
    
    /// Remove panic password
    public func removePanicPassword() {
        passwordHash = nil
        AyuGramSettings.shared.update { $0.panicPasswordEnabled = false }
    }
    
    /// Execute panic action: wipe data / logout / fake crash
    public func executePanicAction(context: AccountContext, mode: PanicMode = .wipeAndLogout) {
        switch mode {
        case .wipeAndLogout:
            ayuGramPanicWipe(context: context)
        case .fakeCrash:
            ayuGramFakeCrash()
        case .logoutOnly:
            ayuGramQuickLogout(context: context)
        }
    }
    
    private func ayuGramPanicWipe(context: AccountContext) {
        // 1. Clear all UserDefaults
        let domain = Bundle.main.bundleIdentifier!
        UserDefaults.standard.removePersistentDomain(forName: domain)
        
        // 2. Clear Keychain items for this app
        clearKeychain()
        
        // 3. Clear caches
        clearCaches()
        
        // 4. Logout from all accounts
        AyuGramSettings.shared.update { $0.ghostMode = true }
        context.engine.auth.logOut().startStandalone()
        
        // 5. Exit app
        exit(0)
    }
    
    private func ayuGramFakeCrash() {
        // Trigger a realistic-looking crash
        fatalError("AyuGram Panic: Security wipe initiated")
    }
    
    private func ayuGramQuickLogout(context: AccountContext) {
        context.engine.auth.logOut().startStandalone()
        exit(0)
    }
    
    private func sha256(_ string: String) -> String {
        let data = Data(string.utf8)
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes { CC_SHA256($0.baseAddress, CC_LONG(data.count), &hash) }
        return hash.map { String(format: "%02x", $0) }.joined()
    }
    
    private func constantTimeCompare(_ a: String, _ b: String) -> Bool {
        guard a.count == b.count else { return false }
        var result = 0
        for (ca, cb) in zip(a.utf8, b.utf8) {
            result |= Int(ca) ^ Int(cb)
        }
        return result == 0
    }
    
    private func clearKeychain() {
        let secItemClasses = [
            kSecClassGenericPassword,
            kSecClassInternetPassword,
            kSecClassCertificate,
            kSecClassKey,
            kSecClassIdentity
        ]
        for itemClass in secItemClasses {
            let query: [String: Any] = [kSecClass as String: itemClass]
            SecItemDelete(query as CFDictionary)
        }
    }
    
    private func clearCaches() {
        let fileManager = FileManager.default
        let cachesURL = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
        try? fileManager.removeItem(at: cachesURL)
        try? fileManager.createDirectory(at: cachesURL, withIntermediateDirectories: true)
    }
}

public enum PanicMode {
    case wipeAndLogout
    case fakeCrash
    case logoutOnly
}

/// Integration: hook into app lock / password entry
public func ayuGramSetupPanicPasswordHook() {
    // Called when user enters password in app lock screen
}

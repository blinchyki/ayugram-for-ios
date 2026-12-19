import Foundation
import SwiftSignalKit
import TelegramCore
import AccountContext
import CryptoKit

/// 14. Encrypted Local Session Backup — restore without login code
public final class AyuGramSessionBackup {
    public static let shared = AyuGramSessionBackup()
    
    public var isEnabled: Bool {
        get { AyuGramSettings.shared.features.sessionBackupEnabled }
        set { AyuGramSettings.shared.updateFeatures { $0.sessionBackupEnabled = newValue } }
    }
    
    public var passwordHash: String? {
        get { AyuGramSettings.shared.features.sessionBackupPasswordHash }
        set { AyuGramSettings.shared.updateFeatures { $0.sessionBackupPasswordHash = newValue } }
    }
    
    private let backupQueue = DispatchQueue(label: "AyuGramSessionBackup", qos: .utility)
    private let fileManager = FileManager.default
    
    private init() {}
    
    /// Create encrypted backup of all sessions
    public func createBackup(password: String, context: AccountContext, completion: @escaping (Result<URL, Error>) -> Void) {
        backupQueue.async { [weak self] in
            guard let self else { completion(.failure(BackupError.cancelled)); return }
            
            do {
                // 1. Collect all session data
                let sessions = try self.collectSessionData(context: context)
                
                // 2. Encrypt with password
                let key = self.deriveKey(from: password)
                let sealedBox = try ChaChaPoly.seal(try JSONEncoder().encode(sessions), using: key)
                let backupData = sealedBox.combined
                
                // 3. Save to file
                let url = self.getBackupURL()
                try backupData.write(to: url, options: .atomic)
                
                // 4. Store password hash for verification
                self.passwordHash = self.hashPassword(password)
                
                DispatchQueue.main.async { completion(.success(url)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }
    
    /// Restore sessions from encrypted backup
    public func restoreBackup(password: String, url: URL, context: AccountContext, completion: @escaping (Result<Void, Error>) -> Void) {
        backupQueue.async { [weak self] in
            guard let self else { completion(.failure(BackupError.cancelled)); return }
            
            do {
                // 1. Verify password
                let key = self.deriveKey(from: password)
                let data = try Data(contentsOf: url)
                let sealedBox = try ChaChaPoly.SealedBox(combined: data)
                let decrypted = try ChaChaPoly.open(sealedBox, using: key)
                
                // 2. Decode sessions
                let sessions = try JSONDecoder().decode([SessionData].self, from: decrypted)
                
                // 3. Apply sessions (requires app restart)
                try self.applySessions(sessions, context: context)
                
                DispatchQueue.main.async { completion(.success(())) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }
    
    /// List available backups
    public func listBackups() -> [BackupInfo] {
        let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let backupDir = docsURL.appendingPathComponent("AyuGramBackups")
        guard let files = try? fileManager.contentsOfDirectory(at: backupDir, includingPropertiesForKeys: [.creationDateKey, .fileSizeKey]) else { return [] }
        
        return files.compactMap { url in
            guard url.pathExtension == "ayugram" else { return nil }
            let attrs = try? url.resourceValues(forKeys: [.creationDateKey, .fileSizeKey])
            return BackupInfo(
                url: url,
                date: attrs?.creationDate ?? Date(),
                size: attrs?.fileSize ?? 0
            )
        }.sorted { $0.date > $1.date }
    }
    
    private func collectSessionData(context: AccountContext) throws -> [SessionData] {
        // This would extract auth keys, server salts, etc. from TelegramCore
        // Implementation depends on internal TelegramCore structure
        return []
    }
    
    private func applySessions(_ sessions: [SessionData], context: AccountContext) throws {
        // Restore auth keys to keychain / database
        // Requires app restart to take effect
    }
    
    private func getBackupURL() -> URL {
        let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let backupDir = docsURL.appendingPathComponent("AyuGramBackups")
        try? fileManager.createDirectory(at: backupDir, withIntermediateDirectories: true)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        return backupDir.appendingPathComponent("session_\(formatter.string(from: Date())).ayugram")
    }
    
    private func deriveKey(from password: String) -> SymmetricKey {
        let salt = "AyuGramSessionBackup".data(using: .utf8)!
        let key = HKDF<SHA256>.deriveKey(inputKeyMaterial: SymmetricKey(data: password.data(using: .utf8)!), salt: salt, info: Data(), outputByteCount: 32)
        return key
    }
    
    private func hashPassword(_ password: String) -> String {
        let input = Data(password.utf8)
        let hash = SHA256.hash(data: input)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}

private struct SessionData: Codable {
    let accountId: Int64
    let authKey: Data
    let serverSalt: Data
    let sessionId: Int64
    let dcId: Int32
    let createdAt: Date
}

private struct BackupInfo {
    let url: URL
    let date: Date
    let size: Int
}

private enum BackupError: Error {
    case cancelled
    case invalidPassword
    case corrupted
}

/// Integration: add "Create Backup" / "Restore Backup" to settings
public func ayuGramSetupSessionBackupHook() {
    // Add UI in settings
}

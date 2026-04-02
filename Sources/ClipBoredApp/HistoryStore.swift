import CryptoKit
import Foundation
import Security

protocol KeyMaterialProvider {
    func fetchOrCreateKeyMaterial() throws -> Data
}

struct KeychainKeyMaterialProvider: KeyMaterialProvider {
    func fetchOrCreateKeyMaterial() throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: AppConfiguration.keychainService,
            kSecAttrAccount as String: AppConfiguration.keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecSuccess, let data = item as? Data {
            return data
        }
        if status != errSecItemNotFound {
            throw HistoryStoreError.keychain(status)
        }

        let keyMaterial = try randomKeyMaterial()
        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: AppConfiguration.keychainService,
            kSecAttrAccount as String: AppConfiguration.keychainAccount,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecValueData as String: keyMaterial
        ]

        let addStatus = SecItemAdd(attributes as CFDictionary, nil)
        guard addStatus == errSecSuccess else {
            throw HistoryStoreError.keychain(addStatus)
        }
        return keyMaterial
    }

    private func randomKeyMaterial() throws -> Data {
        var bytes = [UInt8](repeating: 0, count: 32)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        guard status == errSecSuccess else {
            throw HistoryStoreError.randomBytes(status)
        }
        return Data(bytes)
    }
}

enum HistoryStoreError: Error {
    case applicationSupportUnavailable
    case fileCorrupted
    case keychain(OSStatus)
    case randomBytes(OSStatus)
}

private struct PersistedHistory: Codable {
    let version: Int
    let items: [ClipboardItem]
}

actor HistoryStore {
    private let keyProvider: KeyMaterialProvider
    private let fileManager: FileManager
    private let baseDirectoryURL: URL?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        keyProvider: KeyMaterialProvider = KeychainKeyMaterialProvider(),
        baseDirectoryURL: URL? = nil,
        fileManager: FileManager = .default
    ) {
        self.keyProvider = keyProvider
        self.fileManager = fileManager
        self.baseDirectoryURL = baseDirectoryURL

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        self.decoder = decoder
    }

    func load() throws -> [ClipboardItem] {
        let url = try historyFileURL()
        guard fileManager.fileExists(atPath: url.path) else {
            return []
        }

        let encryptedData = try Data(contentsOf: url)
        let keyData = try keyProvider.fetchOrCreateKeyMaterial()
        let key = SymmetricKey(data: keyData)

        do {
            let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
            let decrypted = try AES.GCM.open(sealedBox, using: key)
            let history = try decoder.decode(PersistedHistory.self, from: decrypted)
            return history.items
        } catch {
            throw HistoryStoreError.fileCorrupted
        }
    }

    func save(items: [ClipboardItem]) throws {
        let directoryURL = try historyDirectoryURL()
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)

        let history = PersistedHistory(version: 1, items: ClipboardHistoryReducer.prune(items: items))
        let serialized = try encoder.encode(history)
        let keyData = try keyProvider.fetchOrCreateKeyMaterial()
        let key = SymmetricKey(data: keyData)
        let sealedBox = try AES.GCM.seal(serialized, using: key)
        guard let combined = sealedBox.combined else {
            throw HistoryStoreError.fileCorrupted
        }

        try combined.write(to: directoryURL.appendingPathComponent(AppConfiguration.historyFilename), options: [.atomic])
    }

    func clear() throws {
        let url = try historyFileURL()
        guard fileManager.fileExists(atPath: url.path) else {
            return
        }
        try fileManager.removeItem(at: url)
    }

    private func historyFileURL() throws -> URL {
        try historyDirectoryURL().appendingPathComponent(AppConfiguration.historyFilename)
    }

    private func historyDirectoryURL() throws -> URL {
        if let baseDirectoryURL {
            return baseDirectoryURL.appendingPathComponent(AppConfiguration.appName, isDirectory: true)
        }

        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw HistoryStoreError.applicationSupportUnavailable
        }
        return base.appendingPathComponent(AppConfiguration.appName, isDirectory: true)
    }
}

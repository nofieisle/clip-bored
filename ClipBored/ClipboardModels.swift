import CryptoKit
import Foundation

struct ClipboardCapture: Equatable {
    let text: String
    let copiedAt: Date
    let sourceBundleID: String?
    let contentHash: String
}

struct ClipboardItem: Codable, Equatable, Hashable, Identifiable {
    let id: UUID
    let text: String
    let copiedAt: Date
    let sourceBundleID: String?
    let contentHash: String

    init(
        id: UUID = UUID(),
        text: String,
        copiedAt: Date = Date(),
        sourceBundleID: String?,
        contentHash: String
    ) {
        self.id = id
        self.text = text
        self.copiedAt = copiedAt
        self.sourceBundleID = sourceBundleID
        self.contentHash = contentHash
    }

    var chooserPreview: String {
        Self.singleLinePreview(for: text, maxLength: AppConfiguration.chooserPreviewLength)
    }

    var menuPreview: String {
        Self.singleLinePreview(for: text, maxLength: AppConfiguration.menuPreviewLength)
    }

    static func makeHash(for text: String) -> String {
        let digest = SHA256.hash(data: Data(text.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func normalizedText(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func singleLinePreview(for text: String, maxLength: Int) -> String {
        let flattened = text
            .components(separatedBy: .newlines)
            .joined(separator: " ")
            .replacingOccurrences(of: "\t", with: " ")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespaces)

        guard flattened.count > maxLength else {
            return flattened
        }

        let cutoff = flattened.index(flattened.startIndex, offsetBy: maxLength)
        return "\(flattened[..<cutoff])…"
    }
}

enum ClipboardHistoryReducer {
    static func insert(
        capture: ClipboardCapture,
        into items: [ClipboardItem],
        now: Date = Date()
    ) -> [ClipboardItem] {
        let normalized = ClipboardItem.normalizedText(capture.text)
        guard normalized.isEmpty == false else {
            return prune(items: items, now: now)
        }

        guard items.first?.contentHash != capture.contentHash else {
            return prune(items: items, now: now)
        }

        var updated = items
        updated.insert(
            ClipboardItem(
                text: capture.text,
                copiedAt: capture.copiedAt,
                sourceBundleID: capture.sourceBundleID,
                contentHash: capture.contentHash
            ),
            at: 0
        )
        return prune(items: updated, now: now)
    }

    static func promote(itemID: ClipboardItem.ID, in items: [ClipboardItem]) -> [ClipboardItem] {
        guard let index = items.firstIndex(where: { $0.id == itemID }) else {
            return items
        }

        var updated = items
        let item = updated.remove(at: index)
        updated.insert(item, at: 0)
        return updated
    }

    static func prune(items: [ClipboardItem], now: Date = Date()) -> [ClipboardItem] {
        let retained = items.filter {
            now.timeIntervalSince($0.copiedAt) <= AppConfiguration.retentionPeriod
        }
        return Array(retained.prefix(AppConfiguration.maximumHistoryItems))
    }
}

import Foundation
import Testing
@testable import ClipBoredApp

struct FixedKeyProvider: KeyMaterialProvider {
    func fetchOrCreateKeyMaterial() throws -> Data {
        Data(repeating: 7, count: 32)
    }
}

struct ClipBoredAppTests {
    @Test
    func emptyTextIsIgnored() {
        let items = ClipboardHistoryReducer.insert(
            capture: ClipboardCapture(
                text: "   ",
                copiedAt: Date(),
                sourceBundleID: nil,
                contentHash: ClipboardItem.makeHash(for: "   ")
            ),
            into: []
        )

        #expect(items.isEmpty)
    }

    @Test
    func consecutiveDuplicateIsIgnored() {
        let now = Date()
        let existing = [
            ClipboardItem(
                text: "hello",
                copiedAt: now,
                sourceBundleID: nil,
                contentHash: ClipboardItem.makeHash(for: "hello")
            )
        ]

        let updated = ClipboardHistoryReducer.insert(
            capture: ClipboardCapture(
                text: "hello",
                copiedAt: now.addingTimeInterval(1),
                sourceBundleID: nil,
                contentHash: ClipboardItem.makeHash(for: "hello")
            ),
            into: existing,
            now: now.addingTimeInterval(1)
        )

        #expect(updated == existing)
    }

    @Test
    func itemsArePrunedByRetentionAndCount() {
        let now = Date()
        let expired = ClipboardItem(
            text: "old",
            copiedAt: now.addingTimeInterval(-(AppConfiguration.retentionPeriod + 1)),
            sourceBundleID: nil,
            contentHash: ClipboardItem.makeHash(for: "old")
        )
        let validItems = (0..<AppConfiguration.maximumHistoryItems + 5).map { index in
            ClipboardItem(
                text: "item-\(index)",
                copiedAt: now.addingTimeInterval(TimeInterval(-index)),
                sourceBundleID: nil,
                contentHash: ClipboardItem.makeHash(for: "item-\(index)")
            )
        }

        let pruned = ClipboardHistoryReducer.prune(items: [expired] + validItems, now: now)

        #expect(pruned.count == AppConfiguration.maximumHistoryItems)
        #expect(pruned.contains(where: { $0.text == "old" }) == false)
    }

    @Test
    func promoteMovesItemToFront() {
        let first = ClipboardItem(
            text: "first",
            copiedAt: Date(),
            sourceBundleID: nil,
            contentHash: ClipboardItem.makeHash(for: "first")
        )
        let second = ClipboardItem(
            text: "second",
            copiedAt: Date(),
            sourceBundleID: nil,
            contentHash: ClipboardItem.makeHash(for: "second")
        )

        let updated = ClipboardHistoryReducer.promote(itemID: second.id, in: [first, second])

        #expect(updated.first?.id == second.id)
    }

    @Test
    func encryptedHistoryRoundTrip() async throws {
        let tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
        let fixedDate = Date(timeIntervalSince1970: floor(Date().timeIntervalSince1970))

        defer {
            try? FileManager.default.removeItem(at: tempDirectory)
        }

        let store = HistoryStore(
            keyProvider: FixedKeyProvider(),
            baseDirectoryURL: tempDirectory
        )
        let items = [
            ClipboardItem(
                text: "secret",
                copiedAt: fixedDate,
                sourceBundleID: "com.apple.TextEdit",
                contentHash: ClipboardItem.makeHash(for: "secret")
            )
        ]

        try await store.save(items: items)
        let reloaded = try await store.load()

        #expect(reloaded == items)
    }

    @Test
    func previewIsSingleLineAndTrimmed() {
        let item = ClipboardItem(
            text: "line1\nline2\tline3",
            copiedAt: Date(),
            sourceBundleID: nil,
            contentHash: ClipboardItem.makeHash(for: "line1\nline2\tline3")
        )

        #expect(item.menuPreview.contains("\n") == false)
        #expect(item.menuPreview.contains("\t") == false)
    }
}

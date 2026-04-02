import AppKit
import Foundation
import OSLog

@MainActor
final class ClipboardMonitor {
    private let pasteboard: NSPasteboard
    private let logger = Logger.clipboard
    private let markerType = NSPasteboard.PasteboardType(AppConfiguration.customPasteboardMarker)
    private var timer: DispatchSourceTimer?
    private var lastChangeCount: Int
    private let excludedBundleIdentifiers: Set<String>

    var onCapture: ((ClipboardCapture) -> Void)?
    var isPausedProvider: (() -> Bool)?

    init(
        pasteboard: NSPasteboard = .general,
        excludedBundleIdentifiers: Set<String> = AppConfiguration.excludedBundleIdentifiers
    ) {
        self.pasteboard = pasteboard
        self.lastChangeCount = pasteboard.changeCount
        self.excludedBundleIdentifiers = excludedBundleIdentifiers
    }

    deinit {
        timer?.cancel()
    }

    func start() {
        guard timer == nil else {
            return
        }

        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.main)
        timer.schedule(deadline: .now() + AppConfiguration.pollingInterval, repeating: AppConfiguration.pollingInterval)
        timer.setEventHandler { [weak self] in
            self?.pollPasteboard()
        }
        timer.resume()
        self.timer = timer
    }

    func stop() {
        timer?.cancel()
        timer = nil
    }

    private func pollPasteboard() {
        if isPausedProvider?() == true {
            return
        }

        let changeCount = pasteboard.changeCount
        guard changeCount != lastChangeCount else {
            return
        }
        lastChangeCount = changeCount

        guard let item = pasteboard.pasteboardItems?.first else {
            return
        }
        guard item.string(forType: markerType) == nil else {
            return
        }

        let sourceBundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        if let sourceBundleID, excludedBundleIdentifiers.contains(sourceBundleID) {
            logger.info("Excluded clipboard capture from \(sourceBundleID, privacy: .public)")
            return
        }

        guard let text = pasteboard.string(forType: .string) else {
            return
        }

        let normalized = ClipboardItem.normalizedText(text)
        guard normalized.isEmpty == false else {
            return
        }

        onCapture?(
            ClipboardCapture(
                text: text,
                copiedAt: Date(),
                sourceBundleID: sourceBundleID,
                contentHash: ClipboardItem.makeHash(for: text)
            )
        )
    }
}

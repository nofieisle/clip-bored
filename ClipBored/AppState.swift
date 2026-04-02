import Combine
import Foundation
import OSLog

@MainActor
final class AppState: ObservableObject {
    @Published private(set) var items: [ClipboardItem] = []
    @Published var chooserQuery = "" {
        didSet { selectionIndex = 0 }
    }
    @Published private(set) var selectionIndex = 0
    @Published private(set) var isPaused = false
    @Published private(set) var lastErrorMessage: String?

    private let historyStore: HistoryStore
    private let clipboardWriter: ClipboardWriter
    private let logger = Logger.app

    private var persistenceTask: Task<Void, Never>?
    private var pauseUntil: Date?
    private var pauseTimer: Timer?

    init(
        historyStore: HistoryStore,
        clipboardWriter: ClipboardWriter = ClipboardWriter()
    ) {
        self.historyStore = historyStore
        self.clipboardWriter = clipboardWriter
    }

    var filteredItems: [ClipboardItem] {
        guard chooserQuery.isEmpty == false else {
            return items
        }

        return items.filter {
            $0.text.localizedCaseInsensitiveContains(chooserQuery)
        }
    }

    var selectedItem: ClipboardItem? {
        guard filteredItems.indices.contains(selectionIndex) else {
            return filteredItems.first
        }
        return filteredItems[selectionIndex]
    }

    var isCapturePaused: Bool {
        refreshPauseState()
        return isPaused
    }

    var pauseMenuTitle: String {
        isPaused ? "監視を再開" : "10分間停止"
    }

    func bootstrap() {
        Task {
            do {
                let loaded = try await historyStore.load()
                let pruned = ClipboardHistoryReducer.prune(items: loaded)
                items = pruned
                if pruned != loaded {
                    schedulePersistence()
                }
            } catch {
                logger.error("Failed to load clipboard history.")
                lastErrorMessage = "履歴の読み込みに失敗しました。暗号化ファイルを初期化して続行できます。"
            }
        }
    }

    func handleCapture(_ capture: ClipboardCapture) {
        let updated = ClipboardHistoryReducer.insert(capture: capture, into: items)
        guard updated != items else {
            return
        }
        items = updated
        selectionIndex = 0
        schedulePersistence()
    }

    @discardableResult
    func copyItem(_ item: ClipboardItem) -> Bool {
        do {
            try clipboardWriter.write(text: item.text)
        } catch {
            logger.error("Failed to write clipboard item.")
            lastErrorMessage = "クリップボードへの書き戻しに失敗しました。"
            return false
        }

        items = ClipboardHistoryReducer.promote(itemID: item.id, in: items)
        chooserQuery = ""
        selectionIndex = 0
        schedulePersistence()
        return true
    }

    func moveSelection(delta: Int) {
        let itemCount = filteredItems.count
        guard itemCount > 0 else {
            selectionIndex = 0
            return
        }

        let nextIndex = selectionIndex + delta
        selectionIndex = min(max(nextIndex, 0), itemCount - 1)
    }

    func selectItem(at index: Int) {
        guard filteredItems.indices.contains(index) else {
            return
        }

        selectionIndex = index
    }

    func activateSelection() -> ClipboardItem? {
        guard let item = selectedItem else {
            return nil
        }
        return copyItem(item) ? item : nil
    }

    func prepareChooser() {
        chooserQuery = ""
        selectionIndex = 0
    }

    func clearHistory() {
        items = []
        chooserQuery = ""
        selectionIndex = 0

        Task {
            do {
                try await historyStore.clear()
            } catch {
                logger.error("Failed to clear clipboard history.")
                lastErrorMessage = "履歴ファイルの削除に失敗しました。"
            }
        }
    }

    func pauseCapture() {
        pauseUntil = Date().addingTimeInterval(AppConfiguration.pauseDuration)
        schedulePauseTimer()
        refreshPauseState()
    }

    func resumeCapture() {
        pauseUntil = nil
        pauseTimer?.invalidate()
        pauseTimer = nil
        refreshPauseState()
    }

    func togglePause() {
        isCapturePaused ? resumeCapture() : pauseCapture()
    }

    func reportError(_ message: String) {
        lastErrorMessage = message
    }

    private func schedulePersistence() {
        let snapshot = items
        persistenceTask?.cancel()
        persistenceTask = Task.detached { [historyStore] in
            do {
                try await historyStore.save(items: snapshot)
            } catch {
                Logger.persistence.error("Failed to save encrypted clipboard history.")
            }
        }
    }

    private func schedulePauseTimer() {
        pauseTimer?.invalidate()
        guard let pauseUntil else {
            return
        }

        let interval = max(0.1, pauseUntil.timeIntervalSinceNow)
        pauseTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.resumeCapture()
            }
        }
    }

    private func refreshPauseState() {
        if let pauseUntil, pauseUntil <= Date() {
            self.pauseUntil = nil
        }
        isPaused = pauseUntil != nil
    }
}

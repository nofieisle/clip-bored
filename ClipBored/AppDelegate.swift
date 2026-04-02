import AppKit
import Foundation
import OSLog

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let logger = Logger.app
    private let appState = AppState(historyStore: HistoryStore())
    private let monitor = ClipboardMonitor()
    private let hotKeyService = HotKeyService()

    private var chooserPanelController: ChooserPanelController?
    private var statusMenuController: StatusMenuController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        appState.bootstrap()

        let chooser = ChooserPanelController(appState: appState)
        chooserPanelController = chooser

        let statusMenu = StatusMenuController(appState: appState) { [weak chooser] in
            chooser?.show()
        }
        statusMenuController = statusMenu

        monitor.isPausedProvider = { [weak appState] in
            appState?.isCapturePaused ?? false
        }
        monitor.onCapture = { [weak appState] capture in
            appState?.handleCapture(capture)
        }
        monitor.start()

        do {
            try hotKeyService.register {
                Task { @MainActor [weak chooser] in
                    chooser?.show()
                }
            }
        } catch {
            logger.error("Failed to register global hot key.")
            appState.reportError("Shift + Command + V の登録に失敗しました。")
        }

        showOnboardingIfNeeded()
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor.stop()
    }

    private func showOnboardingIfNeeded() {
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: AppConfiguration.onboardingDefaultsKey) == false else {
            return
        }

        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "ClipBored を開始します"
        alert.informativeText = """
        Shift + Command + V で履歴パネルを開きます。
        保存対象はテキストのみで、履歴は暗号化してローカルに保持します。
        パスワード管理アプリなど一部の高リスクアプリからのコピーは既定で保存しません。
        一覧から選ぶと内容をクリップボードへ戻します。その後の貼り付けは Command + V で行ってください。
        """
        alert.addButton(withTitle: "OK")
        alert.runModal()

        defaults.set(true, forKey: AppConfiguration.onboardingDefaultsKey)
    }
}

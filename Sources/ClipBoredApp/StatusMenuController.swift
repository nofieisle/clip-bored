import AppKit
import Combine

@MainActor
final class StatusMenuController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let appState: AppState
    private let launchAtLoginService: LaunchAtLoginService
    private let openChooser: () -> Void
    private var cancellables = Set<AnyCancellable>()

    init(
        appState: AppState,
        launchAtLoginService: LaunchAtLoginService = LaunchAtLoginService(),
        openChooser: @escaping () -> Void
    ) {
        self.appState = appState
        self.launchAtLoginService = launchAtLoginService
        self.openChooser = openChooser
        super.init()
        configureStatusItem()
        bindState()
        rebuildMenu()
    }

    private func configureStatusItem() {
        statusItem.button?.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "ClipBored")
        statusItem.button?.imagePosition = .imageOnly
    }

    private func bindState() {
        Publishers.CombineLatest(appState.$items, appState.$isPaused)
            .sink { [weak self] _, _ in
                self?.rebuildMenu()
            }
            .store(in: &cancellables)
    }

    private func rebuildMenu() {
        let menu = NSMenu()
        menu.autoenablesItems = false

        let shortcutItem = NSMenuItem(title: "Shift + Command + V で履歴を開く", action: nil, keyEquivalent: "")
        shortcutItem.isEnabled = false
        menu.addItem(shortcutItem)

        let launchItem = loginItemMenuItem()
        menu.addItem(launchItem)

        menu.addItem(.separator())

        let openItem = NSMenuItem(title: "履歴を開く", action: #selector(openHistory), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)

        let pauseItem = NSMenuItem(title: appState.pauseMenuTitle, action: #selector(togglePause), keyEquivalent: "")
        pauseItem.target = self
        menu.addItem(pauseItem)

        let clearItem = NSMenuItem(title: "履歴を消去", action: #selector(clearHistory), keyEquivalent: "")
        clearItem.target = self
        clearItem.isEnabled = appState.items.isEmpty == false
        menu.addItem(clearItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "終了", action: #selector(quitApp), keyEquivalent: "")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    private func loginItemMenuItem() -> NSMenuItem {
        switch launchAtLoginService.state {
        case .enabled:
            let item = NSMenuItem(title: "ログイン時に起動を無効化", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
            item.target = self
            return item
        case .disabled:
            let item = NSMenuItem(title: "ログイン時に起動を有効化", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
            item.target = self
            return item
        case .requiresApproval:
            let item = NSMenuItem(title: "ログイン項目で承認する…", action: #selector(openLoginItemsSettings), keyEquivalent: "")
            item.target = self
            return item
        case .unsupported:
            let item = NSMenuItem(title: "ログイン時起動は .app 版で利用できます", action: #selector(showLaunchAtLoginUnsupportedAlert), keyEquivalent: "")
            item.target = self
            return item
        }
    }

    @objc private func openHistory() {
        openChooser()
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            let nextState = try launchAtLoginService.toggle()
            if nextState == .requiresApproval {
                showLaunchAtLoginApprovalAlert()
            }
            rebuildMenu()
        } catch LaunchAtLoginError.unsupportedEnvironment {
            showLaunchAtLoginUnsupportedAlert()
        } catch {
            showLaunchAtLoginFailureAlert(error)
        }
    }

    @objc private func openLoginItemsSettings() {
        launchAtLoginService.openLoginItemsSettings()
    }

    @objc private func togglePause() {
        appState.togglePause()
    }

    @objc private func clearHistory() {
        appState.clearHistory()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }

    @objc private func showLaunchAtLoginUnsupportedAlert() {
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "ログイン時起動は .app 版で有効になります"
        alert.informativeText = """
        現在は swift run で起動しているため、SMAppService によるログイン時起動は登録できません。
        Applications 配下の .app として起動した状態で有効化してください。
        """
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    private func showLaunchAtLoginApprovalAlert() {
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "ログイン時起動の承認が必要です"
        alert.informativeText = """
        システム設定のログイン項目で ClipBored を承認すると、ログイン時に自動起動します。
        """
        alert.addButton(withTitle: "設定を開く")
        alert.addButton(withTitle: "あとで")
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            launchAtLoginService.openLoginItemsSettings()
        }
    }

    private func showLaunchAtLoginFailureAlert(_ error: Error) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "ログイン時起動の設定に失敗しました"
        alert.informativeText = error.localizedDescription
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

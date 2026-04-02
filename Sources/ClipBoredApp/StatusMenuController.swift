import AppKit
import Combine

@MainActor
final class StatusMenuController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let appState: AppState
    private let openChooser: () -> Void
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState, openChooser: @escaping () -> Void) {
        self.appState = appState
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

    @objc private func openHistory() {
        openChooser()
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
}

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

        let recentItems = Array(appState.items.prefix(AppConfiguration.menuPreviewCount))
        if recentItems.isEmpty {
            let emptyItem = NSMenuItem(title: "履歴はまだありません", action: nil, keyEquivalent: "")
            emptyItem.isEnabled = false
            menu.addItem(emptyItem)
        } else {
            for item in recentItems {
                let menuItem = NSMenuItem(title: item.menuPreview, action: #selector(copyRecentItem(_:)), keyEquivalent: "")
                menuItem.target = self
                menuItem.representedObject = item.id.uuidString
                menu.addItem(menuItem)
            }
        }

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

    @objc private func copyRecentItem(_ sender: NSMenuItem) {
        guard
            let rawIdentifier = sender.representedObject as? String,
            let identifier = UUID(uuidString: rawIdentifier),
            let item = appState.items.first(where: { $0.id == identifier })
        else {
            return
        }

        appState.copyItem(item)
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

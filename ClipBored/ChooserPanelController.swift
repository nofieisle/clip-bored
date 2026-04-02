import AppKit
import SwiftUI

final class ChooserPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

@MainActor
final class ChooserPanelController {
    private let appState: AppState
    private let panel: ChooserPanel
    private let autoPasteService: AutoPasteService
    private var localEventMonitor: Any?
    private var pasteTargetApplication: NSRunningApplication?

    init(
        appState: AppState,
        autoPasteService: AutoPasteService = AutoPasteService()
    ) {
        self.appState = appState
        self.autoPasteService = autoPasteService

        let panel = ChooserPanel(
            contentRect: NSRect(x: 0, y: 0, width: 560, height: 460),
            styleMask: [.titled, .fullSizeContentView, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isFloatingPanel = true
        panel.level = .statusBar
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = true
        panel.standardWindowButton(.closeButton)?.isHidden = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.hidesOnDeactivate = false

        self.panel = panel
        self.panel.contentView = NSHostingView(
            rootView: ChooserView(
                appState: appState,
                onActivate: { [weak self] item in
                    self?.activate(item)
                },
                onClose: { [weak self] in
                    self?.hide()
                }
            )
        )
        installKeyHandler()
    }

    func show() {
        appState.prepareChooser()
        rememberPasteTarget()
        if let screen = NSScreen.main ?? NSApp.keyWindow?.screen {
            let visibleFrame = screen.visibleFrame
            let origin = NSPoint(
                x: visibleFrame.midX - panel.frame.width / 2,
                y: visibleFrame.midY - panel.frame.height / 2
            )
            panel.setFrameOrigin(origin)
        }

        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
    }

    func hide() {
        panel.orderOut(nil)
    }

    private func installKeyHandler() {
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.panel.isVisible else {
                return event
            }

            if isTextCompositionActive() {
                return event
            }

            switch event.keyCode {
            case 36, 76:
                if let item = appState.selectedItem {
                    activate(item)
                }
                return nil
            case 53:
                hide()
                return nil
            case 125:
                appState.moveSelection(delta: 1)
                return nil
            case 126:
                appState.moveSelection(delta: -1)
                return nil
            default:
                return event
            }
        }
    }

    private func activate(_ item: ClipboardItem) {
        guard appState.copyItem(item) else {
            return
        }

        hide()

        do {
            try autoPasteService.pasteIntoApplication(pasteTargetApplication)
        } catch AutoPasteServiceError.accessibilityPermissionRequired {
            showAccessibilityPermissionAlert()
        } catch {
            appState.reportError("自動貼り付けに失敗しました。")
        }
    }

    private func rememberPasteTarget() {
        let currentProcessID = ProcessInfo.processInfo.processIdentifier
        guard let application = NSWorkspace.shared.frontmostApplication else {
            pasteTargetApplication = nil
            return
        }

        pasteTargetApplication = application.processIdentifier == currentProcessID ? nil : application
    }

    private func isTextCompositionActive() -> Bool {
        if let textView = panel.firstResponder as? NSTextView {
            return textView.hasMarkedText()
        }

        return false
    }

    private func showAccessibilityPermissionAlert() {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "自動貼り付けにはアクセシビリティ許可が必要です"
        alert.informativeText = """
        履歴から選択した内容を元の入力欄へ即座に貼り付けるには、ClipBored にアクセシビリティの許可が必要です。
        システム設定 > プライバシーとセキュリティ > アクセシビリティ で許可してください。
        """
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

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
    private var localEventMonitor: Any?
    private var previousApplication: NSRunningApplication?

    init(appState: AppState) {
        self.appState = appState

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
        rememberPreviousApplication()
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

    func hide(restorePreviousApplication: Bool = false) {
        panel.orderOut(nil)

        guard restorePreviousApplication, let previousApplication else {
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            previousApplication.activate()
        }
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
                hide(restorePreviousApplication: true)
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

        hide(restorePreviousApplication: true)
    }

    private func rememberPreviousApplication() {
        let currentProcessID = ProcessInfo.processInfo.processIdentifier
        guard let frontmostApplication = NSWorkspace.shared.frontmostApplication else {
            previousApplication = nil
            return
        }

        previousApplication = frontmostApplication.processIdentifier == currentProcessID ? nil : frontmostApplication
    }

    private func isTextCompositionActive() -> Bool {
        if let textView = panel.firstResponder as? NSTextView {
            return textView.hasMarkedText()
        }

        return false
    }
}

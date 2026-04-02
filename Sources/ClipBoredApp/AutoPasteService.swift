import AppKit
import ApplicationServices
import Carbon
import Foundation

enum AutoPasteServiceError: Error {
    case accessibilityPermissionRequired
    case eventCreationFailed
}

@MainActor
final class AutoPasteService {
    func pasteIntoApplication(_ application: NSRunningApplication?) throws {
        guard let application else {
            return
        }

        guard AXIsProcessTrusted() else {
            throw AutoPasteServiceError.accessibilityPermissionRequired
        }

        let source = CGEventSource(stateID: .hidSystemState)
        guard
            let keyDown = CGEvent(
                keyboardEventSource: source,
                virtualKey: CGKeyCode(kVK_ANSI_V),
                keyDown: true
            ),
            let keyUp = CGEvent(
                keyboardEventSource: source,
                virtualKey: CGKeyCode(kVK_ANSI_V),
                keyDown: false
            )
        else {
            throw AutoPasteServiceError.eventCreationFailed
        }

        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand

        application.activate()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            keyDown.post(tap: .cghidEventTap)
            keyUp.post(tap: .cghidEventTap)
        }
    }
}

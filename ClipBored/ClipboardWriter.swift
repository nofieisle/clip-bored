import AppKit
import Foundation

enum ClipboardWriterError: Error {
    case pasteboardUnavailable
}

struct ClipboardWriter {
    private let pasteboard: NSPasteboard
    private let markerType = NSPasteboard.PasteboardType(AppConfiguration.customPasteboardMarker)

    init(pasteboard: NSPasteboard = .general) {
        self.pasteboard = pasteboard
    }

    func write(text: String) throws {
        guard pasteboard.clearContents() != 0 else {
            throw ClipboardWriterError.pasteboardUnavailable
        }

        let didWrite = pasteboard.setString(text, forType: .string)
        let didMark = pasteboard.setString("1", forType: markerType)
        guard didWrite, didMark else {
            throw ClipboardWriterError.pasteboardUnavailable
        }
    }
}

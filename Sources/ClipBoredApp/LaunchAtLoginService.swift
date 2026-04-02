import AppKit
import Foundation
import ServiceManagement

enum LaunchAtLoginState: Equatable {
    case enabled
    case disabled
    case requiresApproval
    case unsupported
}

enum LaunchAtLoginError: Error {
    case unsupportedEnvironment
}

@MainActor
final class LaunchAtLoginService {
    private let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    var state: LaunchAtLoginState {
        guard bundle.bundleURL.pathExtension == "app" else {
            return .unsupported
        }

        switch SMAppService.mainApp.status {
        case .enabled:
            return .enabled
        case .requiresApproval:
            return .requiresApproval
        case .notFound, .notRegistered:
            return .disabled
        @unknown default:
            return .disabled
        }
    }

    func toggle() throws -> LaunchAtLoginState {
        guard bundle.bundleURL.pathExtension == "app" else {
            throw LaunchAtLoginError.unsupportedEnvironment
        }

        switch state {
        case .enabled:
            try SMAppService.mainApp.unregister()
        case .disabled, .requiresApproval:
            try SMAppService.mainApp.register()
        case .unsupported:
            throw LaunchAtLoginError.unsupportedEnvironment
        }

        return state
    }

    func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}

import os
import ServiceManagement

/// Abrir no login, registrado pelo próprio app.
enum LoginItem {
    static var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    static func set(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            Logger(subsystem: "dev.mikaeldavid.pulso", category: "login")
                .error("login item: \(error.localizedDescription, privacy: .public)")
        }
    }
}

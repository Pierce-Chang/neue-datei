import Cocoa
import FinderSync

// Die App selbst tut nichts weiter, sie trägt nur die Finder-Erweiterung und führt zum Schalter.
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.activate(ignoringOtherApps: true)

/// Öffnet die Seite mit den Finder-Erweiterungen. Die Anfrage läuft asynchron: beendet sich die App sofort,
/// geht sie verloren. Deshalb warten, bis die Systemeinstellungen laufen, sonst über die URL öffnen.
func einstellungenOeffnen() {
    func laeuft() -> Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.systempreferences").isEmpty
    }
    FIFinderSyncController.showExtensionManagementInterface()
    RunLoop.main.run(until: Date().addingTimeInterval(2))
    let ende = Date().addingTimeInterval(3)
    while !laeuft(), Date() < ende {
        RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    }
    if !laeuft(), let url = URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences"
        + "?extensionPointIdentifier=com.apple.FinderSync") {
        NSWorkspace.shared.open(url)
    }
}

// Direkt zu den Einstellungen, ohne Fenster (auch zum Testen).
if CommandLine.arguments.contains("--einstellungen") {
    einstellungenOeffnen()
    exit(0)
}

let an = FIFinderSyncController.isExtensionEnabled
let fenster = NSAlert()
fenster.messageText = an ? "Neue Datei ist aktiv" : "Neue Datei ist noch ausgeschaltet"
fenster.informativeText = an
    ? "Rechtsklick auf die leere Fläche in einem Finder-Ordner zeigt \"Neue Textdatei\" und \"Neue Markdown-Datei\"."
    : "Bitte die Finder-Erweiterung \"Neue Datei\" in den Systemeinstellungen einschalten."
fenster.addButton(withTitle: an ? "OK" : "Einstellungen öffnen")
fenster.addButton(withTitle: an ? "Einstellungen öffnen" : "Später")

let antwort = fenster.runModal()
if (antwort == .alertFirstButtonReturn) != an {
    einstellungenOeffnen()
}

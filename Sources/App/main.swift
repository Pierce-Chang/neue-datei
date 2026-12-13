import Cocoa
import FinderSync

// Die App selbst tut nichts weiter, sie trägt nur die Finder-Erweiterung und führt zum Schalter.
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.activate(ignoringOtherApps: true)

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
    FIFinderSyncController.showExtensionManagementInterface()
}

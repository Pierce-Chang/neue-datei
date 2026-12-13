import Cocoa
import FinderSync
import os

@objc(FinderSyncErweiterung)
final class FinderSyncErweiterung: FIFinderSync {
    private let log = Logger(subsystem: "local.pierce.neuedatei", category: "finder")

    override init() {
        super.init()
        // "/" deckt alle Ordner ab, auch externe Laufwerke unter /Volumes.
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/", isDirectory: true)]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        // Nur Rechtsklick auf die leere Fläche eines Ordners.
        guard menuKind == .contextualMenuForContainer else { return nil }
        let menu = NSMenu(title: "")
        for art in Dateiart.allCases {
            // Finder kopiert die Einträge: nur Titel, Bild, Tag und Action überleben, kein Target.
            let eintrag = NSMenuItem(title: art.menuTitel, action: #selector(neueDatei(_:)), keyEquivalent: "")
            eintrag.tag = art.rawValue
            eintrag.image = NSImage(systemSymbolName: art == .text ? "doc.text" : "text.document",
                                    accessibilityDescription: nil)
                ?? NSImage(systemSymbolName: "doc", accessibilityDescription: nil)
            menu.addItem(eintrag)
        }
        return menu
    }

    @objc func neueDatei(_ sender: NSMenuItem) {
        guard let art = Dateiart(rawValue: sender.tag),
              let ordner = FIFinderSyncController.default().targetedURL() else { return }
        do {
            let datei = try DateiAnlage.anlegen(art, in: ordner)
            // Auf dem Schreibtisch würde das Markieren ein zusätzliches Fenster öffnen.
            if ordner.lastPathComponent != "Desktop" {
                NSWorkspace.shared.activateFileViewerSelecting([datei])
            }
        } catch {
            log.error("Anlegen fehlgeschlagen: \(error.localizedDescription, privacy: .public)")
            DispatchQueue.main.async {
                let hinweis = NSAlert()
                hinweis.messageText = "Datei konnte nicht angelegt werden"
                hinweis.informativeText = error.localizedDescription
                hinweis.runModal()
            }
        }
    }
}

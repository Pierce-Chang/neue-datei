import Cocoa
import FinderSync
import os

@objc(FinderSyncErweiterung)
final class FinderSyncErweiterung: FIFinderSync {
    private let log = Logger(subsystem: "local.pierce.neuedatei", category: "finder")

    override init() {
        super.init()
        laufwerkeAnmelden()
        let zentrale = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didMountNotification, NSWorkspace.didUnmountNotification,
                     NSWorkspace.didRenameVolumeNotification] {
            zentrale.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                self?.laufwerkeAnmelden()
            }
        }
    }

    /// "/" deckt nur das Startvolume ab. USB-Sticks, externe Platten und Netzlaufwerke muss die Erweiterung
    /// einzeln anmelden, auch solche, die erst später eingesteckt werden.
    private func laufwerkeAnmelden() {
        let laufwerke = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: nil,
                                                              options: .skipHiddenVolumes) ?? []
        FIFinderSyncController.default().directoryURLs =
            Set(laufwerke + [URL(fileURLWithPath: "/", isDirectory: true)])
        log.info("Laufwerke angemeldet: \(laufwerke.count, privacy: .public)")
    }

    override func beginObservingDirectory(at url: URL) {
        log.debug("Ordner sichtbar: \(url.path, privacy: .private)")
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

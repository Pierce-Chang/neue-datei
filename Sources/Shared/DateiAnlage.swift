import Foundation

/// Dateiarten, die das Kontextmenü anbietet. Der Rohwert ist zugleich der Menü-Tag.
enum Dateiart: Int, CaseIterable {
    case text = 1
    case markdown = 2

    var menuTitel: String {
        switch self {
        case .text: return "Neue Textdatei"
        case .markdown: return "Neue Markdown-Datei"
        }
    }

    var endung: String {
        switch self {
        case .text: return "txt"
        case .markdown: return "md"
        }
    }
}

enum DateiAnlage {
    /// Legt eine leere Datei an und gibt ihre URL zurück. Überschreibt nie: ist der Name belegt,
    /// wird hochgezählt ("Neue Textdatei 2.txt").
    static func anlegen(_ art: Dateiart, in ordner: URL) throws -> URL {
        var nummer = 1
        while true {
            let zusatz = nummer == 1 ? "" : " \(nummer)"
            let ziel = ordner.appendingPathComponent("\(art.menuTitel)\(zusatz).\(art.endung)", isDirectory: false)
            do {
                try Data().write(to: ziel, options: .withoutOverwriting)
                return ziel
            } catch CocoaError.fileWriteFileExists {
                nummer += 1
            }
        }
    }
}

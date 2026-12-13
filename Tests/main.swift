import Foundation

// Aufruf: test <ordner>. Prüft Namen, Hochzählen, kein Überschreiben und Fehler bei Schreibschutz.
let basis = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    .appendingPathComponent("Prüfung \(UUID().uuidString)", isDirectory: true)
try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)

func pruefe(_ ok: Bool, _ was: String) {
    print(ok ? "ok    \(was)" : "FEHLER \(was)")
    if !ok { exit(1) }
}

let a = try DateiAnlage.anlegen(.text, in: basis)
pruefe(a.lastPathComponent == "Neue Textdatei.txt", "Name txt")
try Data("Inhalt".utf8).write(to: a)
let b = try DateiAnlage.anlegen(.text, in: basis)
pruefe(b.lastPathComponent == "Neue Textdatei 2.txt", "zählt hoch")
pruefe(try String(contentsOf: a, encoding: .utf8) == "Inhalt", "überschreibt nicht")
let c = try DateiAnlage.anlegen(.markdown, in: basis)
pruefe(c.lastPathComponent == "Neue Markdown-Datei.md", "Name md")
pruefe(try Data(contentsOf: c).isEmpty, "Datei ist leer")

try FileManager.default.setAttributes([.posixPermissions: 0o500], ofItemAtPath: basis.path)
var fehler = false
do { _ = try DateiAnlage.anlegen(.text, in: basis) } catch { fehler = true }
pruefe(fehler, "Schreibschutz meldet Fehler statt Endlosschleife")
try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: basis.path)
print("alle Tests bestanden")

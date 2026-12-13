# Neue Datei

Kleine Finder-Erweiterung für macOS: Rechtsklick auf die leere Fläche eines Ordners zeigt
**Neue Textdatei** (`.txt`) und **Neue Markdown-Datei** (`.md`).

- Legt eine leere Datei im offenen Ordner an und markiert sie. Enter drücken, um sie umzubenennen.
- Überschreibt nie: ist der Name belegt, wird hochgezählt (`Neue Textdatei 2.txt`).
- Kein Netzwerkzugriff, kein Hintergrunddienst, keine Abhängigkeiten.

## Voraussetzungen

macOS 14 oder neuer auf Apple Silicon, Xcode und ein (kostenloses) Zertifikat "Apple Development" im Schlüsselbund.

## Installieren

```bash
./build.sh --install
```

Das baut, testet und signiert die App und kopiert sie nach `~/Applications`. Danach einmalig einschalten:

1. `Neue Datei.app` öffnen und auf "Einstellungen öffnen" klicken.
2. Unter den Finder-Erweiterungen "Neue Datei" einschalten.

Erscheint der Eintrag nicht sofort, den Finder neu starten (`killall Finder`).

## Rechte

Die Erweiterung läuft in der Sandbox, hat aber Schreibrechte auf alle Pfade
(`temporary-exception.files.absolute-path.read-write`), weil sie in jedem Ordner Dateien anlegen soll.
Beim ersten Mal in Schreibtisch, Dokumente oder Downloads kann macOS nach Erlaubnis fragen.

## Entfernen

`~/Applications/Neue Datei.app` in den Papierkorb legen.

## Lizenz

MIT, siehe [LICENSE](LICENSE).

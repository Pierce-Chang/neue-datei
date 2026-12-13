# Neue Datei (Finder-Erweiterung)

Öffentliches Repo: keine persönlichen Daten, Team-IDs oder Schlüssel einchecken. Nutzerdoku: `README.md`.

## Aufbau
- `Sources/Shared/DateiAnlage.swift`: Dateiarten (`Dateiart`) und Anlegen ohne Überschreiben. Neue Dateiart = neuer
  Enum-Fall, das Menü baut sich daraus.
- `Sources/Extension/FinderSync.swift`: `FIFinderSync`, Menü nur für `.contextualMenuForContainer` (leere Fläche).
- `Sources/App/main.swift`: Trägt nur die Erweiterung, zeigt Status und öffnet die Einstellungen.
- `Tests/main.swift`: läuft bei jedem Build mit.

## Bauen
- `./build.sh`, `./build.sh --install`. Reines `swiftc`, kein Xcode-Projekt. Einstiegspunkt der Erweiterung ist
  `_NSExtensionMain` (Linker-Flag), Paket-Typ `XPC!`.
- Status prüfen: `pluginkit -mAv -p com.apple.FinderSync` (`+` davor = eingeschaltet).

## Merkposten
- 2026-12-13: Finder kopiert Menüeinträge, nur Titel, Bild, Tag und Action überleben. Dateiart deshalb über `tag`.
- 2026-12-13: `pluginkit -a` direkt nach `lsregister` lief ins Leere (keine Meldung, exit 0), daher die Schleife.
- 2026-12-13: `showExtensionManagementInterface()` ist asynchron. Endet die App direkt danach, öffnet sich nichts,
  daher wartet `einstellungenOeffnen()`. Testen: App mit `--einstellungen` starten (Systemeinstellungen vorher zu).
- 2026-12-13: `directoryURLs = ["/"]` gilt nur für das Startvolume. Externe Laufwerke einzeln anmelden und bei
  Mount/Unmount/Umbenennen auffrischen (`laufwerkeAnmelden()`).
- 2026-12-13: Finder startet eine beendete Erweiterung nicht neu. `build.sh --install` schaltet sie deshalb kurz aus
  und ein, aber nur, wenn sie vorher eingeschaltet war.
- Testen ohne Stick: `hdiutil create -size 40m -fs "MS-DOS" -volname NDTEST x.dmg`, einhängen, Ordner öffnen, dazu
  `/usr/bin/log stream --level debug --predicate 'subsystem == "local.pierce.neuedatei"'` (in zsh ist `log` ein
  eigener Befehl, daher der volle Pfad).

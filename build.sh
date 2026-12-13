#!/bin/zsh
# Baut, testet und signiert "Neue Datei.app" samt Finder-Erweiterung.
# ./build.sh            nur bauen (build/)
# ./build.sh --install  zusätzlich nach ~/Applications kopieren und anmelden
set -euo pipefail
cd "$(dirname "$0")"
ZIEL=arm64-apple-macos14.0
ID=$(security find-identity -v -p codesigning | awk '/Apple Development/{print $2; exit}')
[[ -n "$ID" ]] || { echo "Kein Apple-Development-Zertifikat gefunden"; exit 1; }

rm -rf build && mkdir -p build
APP="build/Neue Datei.app"; EXT="$APP/Contents/PlugIns/NeueDateiFinder.appex"
mkdir -p "$APP/Contents/MacOS" "$EXT/Contents/MacOS"
cp Resources/App-Info.plist "$APP/Contents/Info.plist"
cp Resources/Extension-Info.plist "$EXT/Contents/Info.plist"

swiftc -O -swift-version 5 -target $ZIEL Sources/Shared/*.swift Tests/main.swift -o build/test
./build/test "$(mktemp -d)"

swiftc -O -swift-version 5 -target $ZIEL Sources/App/main.swift -o "$APP/Contents/MacOS/NeueDatei"
swiftc -O -swift-version 5 -target $ZIEL -parse-as-library -application-extension -module-name NeueDateiFinder \
  -Xlinker -e -Xlinker _NSExtensionMain \
  Sources/Shared/*.swift Sources/Extension/*.swift -o "$EXT/Contents/MacOS/NeueDateiFinder"

codesign --force --options runtime --timestamp=none --entitlements Resources/Extension.entitlements --sign "$ID" "$EXT"
codesign --force --options runtime --timestamp=none --sign "$ID" "$APP"
codesign --verify --deep --strict "$APP" && echo "Signatur ok"

if [[ "${1:-}" == "--install" ]]; then
  INST="$HOME/Applications/Neue Datei.app"
  mkdir -p "$HOME/Applications"
  rsync -a --delete "$APP/" "$INST/"
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$INST"
  # Direkt nach lsregister ignoriert pluginkit die Anmeldung manchmal, deshalb mehrere Versuche.
  for _ in {1..10}; do
    pluginkit -a "$INST/Contents/PlugIns/NeueDateiFinder.appex"
    pluginkit -mA -i local.pierce.neuedatei.finder | grep -q neuedatei && break
    sleep 1
  done
  pluginkit -mA -i local.pierce.neuedatei.finder | grep -q neuedatei \
    || { echo "Erweiterung wurde nicht angemeldet"; exit 1; }
  # Finder startet eine beendete Erweiterung nicht von selbst neu. War sie eingeschaltet, kurz aus- und
  # wieder einschalten. Eine ausgeschaltete bleibt aus.
  pkill -x NeueDateiFinder || true
  if pluginkit -m -i local.pierce.neuedatei.finder | grep -q '^+'; then
    pluginkit -e ignore -i local.pierce.neuedatei.finder; sleep 1
    pluginkit -e use -i local.pierce.neuedatei.finder; sleep 2
    pgrep -x NeueDateiFinder >/dev/null && echo "Erweiterung neu gestartet" \
      || echo "Erweiterung startet nicht von selbst: killall Finder"
  fi
  echo "Installiert: $INST"
fi

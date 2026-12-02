#!/bin/bash
# Install a previously built ASTAROTH bundle. --replace retains the previous app as a backup.
set -euo pipefail
cd "$(dirname "$0")/.."
DESTINATION="${ASTAROTH_INSTALL_DIR:-/Applications}"
TARGET="$DESTINATION/Astaroth.app"
SOURCE="$(cd dist/Astaroth.app && pwd -P)"
/usr/bin/codesign --verify --deep --strict "$SOURCE"
if [ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$SOURCE/Contents/Info.plist")" != cl.sebastianpasten.astaroth ]; then echo 'Identificador de bundle inesperado.' >&2; exit 2; fi
if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    if [ "${1:-}" != --replace ]; then echo 'ASTAROTH ya existe. Cierra la app y usa --replace para conservar una copia de respaldo.' >&2; exit 2; fi
    for ASTAROTH_PID in $(/usr/bin/pgrep -x Astaroth || true); do
        if [ "$(/bin/ps -p "$ASTAROTH_PID" -o comm=)" = "$TARGET/Contents/MacOS/Astaroth" ]; then echo 'Cierra ASTAROTH instalada antes de reemplazarla.' >&2; exit 2; fi
    done
    if [ -L "$TARGET" ] || [ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$TARGET/Contents/Info.plist")" != cl.sebastianpasten.astaroth ]; then echo 'No se reemplazará un destino ajeno o un enlace.' >&2; exit 2; fi
fi
STAGED="$DESTINATION/.Astaroth-install-$$.app"
trap 'rm -rf "$STAGED"' EXIT
/usr/bin/ditto --norsrc --noextattr "$SOURCE" "$STAGED"
/usr/bin/codesign --verify --deep --strict "$STAGED"
if [ -e "$TARGET" ]; then mv "$TARGET" "$DESTINATION/.Astaroth-backup-$(date +%Y%m%d-%H%M%S).app"; fi
mv "$STAGED" "$TARGET"
/usr/bin/codesign --verify --deep --strict "$TARGET"
printf 'Instalada: %s\n' "$TARGET"

#!/bin/bash
# Builds/stages only in dist. No installation, no deletion of user data or other apps.
# --build-only: build + package without launching. RELEASE=1 selects optimized build.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT_DIR="$PWD"
MODE="${1:---run}"
case "$MODE" in --run|--build-only|--verify|--debug|--logs|--telemetry) ;; *) echo 'Usage: script/build_and_run.sh [--build-only|--verify|--debug|--logs|--telemetry]' >&2; exit 2;; esac
if [ -z "${DEVELOPER_DIR:-}" ] && [ -x /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild ]; then export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer; fi
CONFIGURATION=debug
if [ "${RELEASE:-0}" = 1 ]; then CONFIGURATION=release; fi
swift build -c "$CONFIGURATION" -j 4 --product Astaroth
BIN_DIR="$(swift build -c "$CONFIGURATION" --show-bin-path)"
mkdir -p dist
swiftc Sources/AstarothApp/BrandGeometry.swift script/make_brand.swift -o dist/make-brand
dist/make-brand "$ROOT_DIR"
/usr/bin/iconutil -c icns Resources/AppIcon.iconset -o Resources/AppIcon.icns
STAGE_DIR="$(mktemp -d /private/tmp/astaroth-stage.XXXXXX)"
trap 'rm -rf "$STAGE_DIR"' EXIT
BUNDLE="$STAGE_DIR/Astaroth.app"
mkdir -p "$BUNDLE/Contents/MacOS" "$BUNDLE/Contents/Resources"
cp "$BIN_DIR/Astaroth" "$BUNDLE/Contents/MacOS/Astaroth"
cp Resources/AppIcon.icns "$BUNDLE/Contents/Resources/"
cp THIRD_PARTY_LICENSES.md "$BUNDLE/Contents/Resources/"
# SwiftPM accessors locate bundles beside the executable or under Resources.
for RESOURCE_BUNDLE in "$BIN_DIR/ASTAROTH_AstarothApp.bundle" "$BIN_DIR/ZIPFoundation_ZIPFoundation.bundle"; do
    if [ -d "$RESOURCE_BUNDLE" ]; then cp -R "$RESOURCE_BUNDLE" "$BUNDLE/Contents/Resources/"; fi
done
cat > "$BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Astaroth</string>
<key>CFBundleIdentifier</key><string>cl.sebastianpasten.astaroth</string>
<key>CFBundleName</key><string>ASTAROTH</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.6.0</string>
<key>CFBundleVersion</key><string>7</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSPrincipalClass</key><string>NSApplication</string>
<key>CFBundleDevelopmentRegion</key><string>es</string>
<key>CFBundleLocalizations</key><array><string>es</string></array>
<key>CFBundleDocumentTypes</key><array><dict>
<key>CFBundleTypeName</key><string>Proyecto ASTAROTH</string>
<key>CFBundleTypeRole</key><string>Editor</string>
<key>LSItemContentTypes</key><array><string>cl.sebastianpasten.astaroth.project</string></array>
</dict></array>
<key>UTExportedTypeDeclarations</key><array><dict>
<key>UTTypeIdentifier</key><string>cl.sebastianpasten.astaroth.project</string>
<key>UTTypeConformsTo</key><array><string>public.json</string></array>
<key>UTTypeDescription</key><string>Proyecto ASTAROTH</string>
<key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><array><string>astaroth</string></array></dict>
</dict></array>
</dict></plist>
PLIST
/usr/bin/xattr -cr "$BUNDLE"
/usr/bin/codesign --force --sign - --options runtime --entitlements script/Astaroth.entitlements "$BUNDLE"
/usr/bin/codesign --verify --deep --strict "$BUNDLE"
# File Provider adds FinderInfo to bundles on a synced Desktop after signing.
# Keep the signed run copy in /private/tmp and preserve a metadata-free ZIP in dist.
/usr/bin/ditto --norsrc --noextattr -c -k --keepParent "$BUNDLE" "$ROOT_DIR/dist/Astaroth-0.6.0.zip"
rm -rf "$ROOT_DIR/dist/Astaroth.app"
ln -s "$BUNDLE" "$ROOT_DIR/dist/Astaroth.app"
trap - EXIT
APP_BUNDLE="$BUNDLE"
if [ "$MODE" = --build-only ]; then echo "Bundle temporal verificado: $APP_BUNDLE"; echo "Paquete local: $ROOT_DIR/dist/Astaroth-0.6.0.zip"; exit 0; fi
if [ "$MODE" = --debug ]; then /usr/bin/lldb -- "$APP_BUNDLE/Contents/MacOS/Astaroth"; exit; fi
/usr/bin/open -n "$APP_BUNDLE"
case "$MODE" in
--verify) sleep 2; /usr/bin/pgrep -x Astaroth ;;
--logs) /usr/bin/log stream --info --style compact --predicate 'process == "Astaroth"' ;;
--telemetry) /usr/bin/log stream --info --style compact --predicate 'subsystem == "cl.sebastianpasten.astaroth"' ;;
esac

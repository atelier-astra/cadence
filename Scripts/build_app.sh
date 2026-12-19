#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build"
APP_BUNDLE="${BUILD_DIR}/Cadence.app"
ICONSET_DIR="${BUILD_DIR}/AppIcon.iconset"

SIGN_IDENTITY="${CODESIGN_IDENTITY:--}"
INSTALL=false
UNIVERSAL=false

for arg in "$@"; do
    case "$arg" in
        install) INSTALL=true ;;
        --universal) UNIVERSAL=true ;;
        *)
            echo "Usage: $0 [install] [--universal]" >&2
            exit 1
            ;;
    esac
done

export CLANG_MODULE_CACHE_PATH="/tmp/cadence-module-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="/tmp/cadence-module-cache"
mkdir -p "$CLANG_MODULE_CACHE_PATH"

cd "$ROOT_DIR"

if [ "$UNIVERSAL" = true ]; then
    echo "▸ Building Cadence (Release, Universal arm64 + x86_64)…"
    swift build -c release --disable-sandbox --arch arm64 --arch x86_64
    BIN_PATH="$(swift build -c release --disable-sandbox --arch arm64 --arch x86_64 --show-bin-path)/Cadence"
else
    echo "▸ Building Cadence (Release)…"
    swift build -c release --disable-sandbox
    BIN_PATH="$(swift build -c release --disable-sandbox --show-bin-path)/Cadence"
fi

if [ ! -f "$BIN_PATH" ]; then
    echo "Error: Cadence binary not found at $BIN_PATH" >&2
    exit 1
fi

echo "▸ Generating Retina M2 AppIcon.icns…"
mkdir -p "$BUILD_DIR"
swift "${SCRIPT_DIR}/generate_icon.swift" "${BUILD_DIR}/AppIcon.icns"

echo "▸ Assembling ${APP_BUNDLE}…"
rm -rf "$APP_BUNDLE"
mkdir -p "${APP_BUNDLE}/Contents/MacOS" "${APP_BUNDLE}/Contents/Resources"
cp "$BIN_PATH" "${APP_BUNDLE}/Contents/MacOS/Cadence"
cp "${BUILD_DIR}/AppIcon.icns" "${APP_BUNDLE}/Contents/Resources/AppIcon.icns"
chmod +x "${APP_BUNDLE}/Contents/MacOS/Cadence"

cat > "${APP_BUNDLE}/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>Cadence</string>
    <key>CFBundleExecutable</key>
    <string>Cadence</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.atelierastra.cadence</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Cadence</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>2.0.0</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>NSHumanReadableCopyright</key>
    <string>© 2026 Atelier Astra. Calm things, carefully made.</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

if [ "$SIGN_IDENTITY" = "-" ]; then
    echo "▸ Signing Cadence.app (ad-hoc)…"
    codesign --force --deep --sign - "$APP_BUNDLE"
else
    echo "▸ Signing Cadence.app with identity: ${SIGN_IDENTITY}…"
    codesign --force --deep --options runtime --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
fi

codesign --verify --deep --strict "$APP_BUNDLE"
plutil -lint "${APP_BUNDLE}/Contents/Info.plist"

if [ "$INSTALL" = true ]; then
    echo "▸ Installing to /Applications/Cadence.app…"
    if pgrep -x "Cadence" >/dev/null 2>&1; then
        echo "  Stopping running Cadence instance before replacing bundle…"
        osascript -e 'tell application "Cadence" to quit' >/dev/null 2>&1 || true
        sleep 1
    fi
    rm -rf "/Applications/Cadence.app"
    ditto "$APP_BUNDLE" "/Applications/Cadence.app"
    codesign --verify --deep --strict "/Applications/Cadence.app"
    echo "✓ Installed /Applications/Cadence.app"
else
    echo "✓ Built ${APP_BUNDLE}"
fi

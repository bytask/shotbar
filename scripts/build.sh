#!/bin/bash
# ShotBar.app を dist/ に組む（swift build → バンドル → 署名）。
#   VERSION=0.2.0 ./scripts/build.sh
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${VERSION:-$(git describe --tags --abbrev=0 2>/dev/null | sed 's/^v//' || true)}"
VERSION="${VERSION:-0.1.0}"
BUILD="$(git rev-list --count HEAD 2>/dev/null || echo 1)"
APP=dist/ShotBar.app

swift build -c release
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/ShotBar "$APP/Contents/MacOS/ShotBar"
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" Resources/Info.plist > "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"
[ -f Resources/AppIcon.icns ] && cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
# 署名: Apple Development 証明書があればそれで署名する（作り直しても画面収録などの許可が外れない）。
# 無ければ ad hoc。CODESIGN_ID で明示もできる（"-" で ad hoc）。
SIGN_ID="${CODESIGN_ID:-$(security find-identity -v -p codesigning 2>/dev/null | sed -n 's/.*"\(Apple Development: [^"]*\)".*/\1/p' | head -1)}"
codesign --force --sign "${SIGN_ID:--}" --identifier com.bytask.shotbar "$APP"
echo "built $APP ($VERSION build $BUILD)"

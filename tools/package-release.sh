#!/usr/bin/env bash
# Собирает универсальное приложение (arm64 + x86_64), подписывает ad-hoc и пакует zip.
#
# Использование:
#   tools/package-release.sh <версия> [выходная-папка]
#
# Переменные окружения:
#   BUILD_NUMBER  — значение CFBundleVersion (по умолчанию 1)
#   SWIFTPM_FLAGS — дополнительные флаги `swift build`, например для локального scratch-пути
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:?использование: tools/package-release.sh <версия> [папка]}"
OUT="${2:-release}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"

ARM_TRIPLE="arm64-apple-macosx15.0"
X86_TRIPLE="x86_64-apple-macosx15.0"

run_build() {
    local triple="$1"
    shift
    # SWIFTPM_FLAGS — строка флагов, намеренно без кавычек (словоделение нужно).
    # shellcheck disable=SC2086
    if [[ -n "${SWIFTPM_FLAGS:-}" ]]; then
        swift build -c release --triple "$triple" $SWIFTPM_FLAGS "$@"
    else
        swift build -c release --triple "$triple" "$@"
    fi
}

echo "==> Сборка arm64"
run_build "$ARM_TRIPLE"
echo "==> Сборка x86_64"
run_build "$X86_TRIPLE"

ARM_DIR="$(run_build "$ARM_TRIPLE" --show-bin-path | tail -n 1)"
X86_DIR="$(run_build "$X86_TRIPLE" --show-bin-path | tail -n 1)"
ARM_BIN="$ARM_DIR/HumUpThere"
X86_BIN="$X86_DIR/HumUpThere"
for binary in "$ARM_BIN" "$X86_BIN"; do
    if [[ ! -x "$binary" ]]; then
        echo "Не найден собранный бинарник: $binary" >&2
        exit 1
    fi
done

echo "==> Сборка бандла HumUpThere.app"
APP="$OUT/HumUpThere.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
lipo -create "$ARM_BIN" "$X86_BIN" -output "$APP/Contents/MacOS/HumUpThere"
cp Resources/Info.plist "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" "$APP/Contents/Info.plist"
cp Resources/HumUpThere.icns "$APP/Contents/Resources/HumUpThere.icns"
cp Resources/hum.aiff "$APP/Contents/Resources/hum.aiff"
cp Resources/airport.aiff "$APP/Contents/Resources/airport.aiff"
printf 'APPL????' > "$APP/Contents/PkgInfo"
chmod 755 "$APP/Contents/MacOS/HumUpThere"

echo "==> Подпись (ad-hoc)"
xattr -cr "$APP"
codesign --force --sign - "$APP" >/dev/null
codesign --verify --deep --strict "$APP"

ZIP="$OUT/HumUpThere-${VERSION}-macos-universal.zip"
rm -f "$ZIP" "$ZIP.sha256"
ditto -c -k --norsrc --noextattr --keepParent "$APP" "$ZIP"
(cd "$OUT" && shasum -a 256 "$(basename "$ZIP")" > "$(basename "$ZIP").sha256")

echo "==> Готово: $ZIP"
echo "Архитектуры: $(lipo -archs "$APP/Contents/MacOS/HumUpThere")"
echo "Версия: $VERSION ($BUILD_NUMBER)"

#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="ClipBored"
BUNDLE_ID="com.clipbored.app"
SHORT_VERSION="0.1.0"
BUILD_ROOT="${ROOT_DIR}/.scratch-build/app-release"
MODULE_CACHE="${ROOT_DIR}/.scratch-build/clang-module-cache"
SWIFTPM_CACHE="${ROOT_DIR}/.scratch-build/swiftpm-module-cache"
DIST_DIR="${ROOT_DIR}/dist"
APP_DIR="${DIST_DIR}/${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"
EXECUTABLE_NAME="ClipBored"

if [[ -e "${APP_DIR}" ]]; then
  echo "error: ${APP_DIR} already exists. Remove it manually before rebuilding." >&2
  exit 1
fi

mkdir -p "${DIST_DIR}" "${MACOS_DIR}" "${RESOURCES_DIR}"

CLANG_MODULE_CACHE_PATH="${MODULE_CACHE}" \
SWIFTPM_MODULECACHE_OVERRIDE="${SWIFTPM_CACHE}" \
swift build \
  --configuration release \
  --product "${EXECUTABLE_NAME}" \
  --scratch-path "${BUILD_ROOT}"

EXECUTABLE_PATH="$(
  find "${BUILD_ROOT}" -type f -path "*/release/${EXECUTABLE_NAME}" | head -n 1
)"

if [[ -z "${EXECUTABLE_PATH}" ]]; then
  echo "error: built executable not found under ${BUILD_ROOT}" >&2
  exit 1
fi

cp "${EXECUTABLE_PATH}" "${MACOS_DIR}/${EXECUTABLE_NAME}"
chmod +x "${MACOS_DIR}/${EXECUTABLE_NAME}"

BUILD_NUMBER="$(git -C "${ROOT_DIR}" rev-list --count HEAD 2>/dev/null || echo 1)"

cat > "${CONTENTS_DIR}/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>ja</string>
  <key>CFBundleDisplayName</key>
  <string>${APP_NAME}</string>
  <key>CFBundleExecutable</key>
  <string>${EXECUTABLE_NAME}</string>
  <key>CFBundleIdentifier</key>
  <string>${BUNDLE_ID}</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>${APP_NAME}</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${SHORT_VERSION}</string>
  <key>CFBundleVersion</key>
  <string>${BUILD_NUMBER}</string>
  <key>LSMinimumSystemVersion</key>
  <string>14.0</string>
  <key>LSUIElement</key>
  <true/>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

codesign --force --deep --sign - "${APP_DIR}"
codesign --verify --deep --strict "${APP_DIR}"

echo "Built ${APP_DIR}"

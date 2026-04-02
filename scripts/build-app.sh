#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_PATH="${ROOT_DIR}/ClipBored.xcodeproj"
DERIVED_DATA="${ROOT_DIR}/.scratch-xcode"
DIST_DIR="${ROOT_DIR}/dist"
APP_PATH="${DIST_DIR}/ClipBored.app"

if ! xcodebuild -version >/dev/null 2>&1; then
  echo "error: Xcode が見つかりません。App Store 版または developer.apple.com から Xcode をインストールし、xcode-select で選択してください。" >&2
  exit 1
fi

ruby "${ROOT_DIR}/scripts/generate-xcodeproj.rb" >/dev/null

rm -rf "${APP_PATH}"
mkdir -p "${DIST_DIR}"

xcodebuild \
  -project "${PROJECT_PATH}" \
  -scheme "ClipBored" \
  -configuration Release \
  -derivedDataPath "${DERIVED_DATA}" \
  -destination "platform=macOS" \
  build

ditto "${DERIVED_DATA}/Build/Products/Release/ClipBored.app" "${APP_PATH}"

echo "Built ${APP_PATH}"

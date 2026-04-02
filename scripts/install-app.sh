#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE_APP="${ROOT_DIR}/dist/ClipBored.app"
DESTINATION_BASE="${HOME}/Applications"
DESTINATION_APP="${DESTINATION_BASE}/ClipBored.app"

if [[ ! -d "${SOURCE_APP}" ]]; then
  echo "error: ${SOURCE_APP} not found. Run scripts/build-app.sh first." >&2
  exit 1
fi

mkdir -p "${DESTINATION_BASE}"
rm -rf "${DESTINATION_APP}"
ditto "${SOURCE_APP}" "${DESTINATION_APP}"

echo "Installed ${DESTINATION_APP}"
echo "Launch the app once, then enable 'ログイン時に起動' from the menu."

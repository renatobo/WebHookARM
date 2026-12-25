#!/bin/bash

set -euo pipefail

PLUGIN_DIR_NAME="$(basename "$PWD")"
PLUGIN_FILE="webhookarm.php"

if [[ ! -f "$PLUGIN_FILE" ]]; then
  echo "Expected plugin bootstrap file '$PLUGIN_FILE' in $PWD"
  exit 1
fi

VERSION="$(
  sed -n 's/^[[:space:]]*\*[[:space:]]*Version:[[:space:]]*//p' "$PLUGIN_FILE" | head -n 1
)"

if [[ -z "$VERSION" ]]; then
  echo "Could not determine plugin version from $PLUGIN_FILE"
  exit 1
fi

OUTPUT_NAME="${PLUGIN_DIR_NAME}-${VERSION}.zip"
OUTPUT_DIR="${WEBHOOKARM_BUILD_OUTPUT_DIR:-$PWD/dist}"
mkdir -p "$OUTPUT_DIR"
OUTPUT_PATH="$OUTPUT_DIR/$OUTPUT_NAME"
STAGING_DIR="$(mktemp -d)"
PACKAGE_DIR="$STAGING_DIR/$PLUGIN_DIR_NAME"
TEMP_OUTPUT_PATH="$STAGING_DIR/$OUTPUT_NAME"

if [[ ! -d "$OUTPUT_DIR" ]]; then
  echo "Output directory does not exist: $OUTPUT_DIR"
  exit 1
fi

cleanup() {
  rm -rf "$STAGING_DIR"
}

trap cleanup EXIT

mkdir -p "$PACKAGE_DIR"

rsync -a \
  --exclude '.git' \
  --exclude '.review/' \
  --exclude '.tools/' \
  --exclude '/scripts/' \
  --exclude '.github/' \
  --exclude '.agents/' \
  --exclude '.claude/' \
  --exclude '.codex/' \
  --exclude '.serena/' \
  --exclude '.DS_Store' \
  --exclude '/dist' \
  --exclude '/dist/**' \
  --exclude '/release-notes/' \
  --exclude '*.zip' \
  --exclude '.gitignore' \
  --include '/README.md' \
  --exclude '*.md' \
  --exclude '*.sh' \
  --exclude 'example.txt' \
  --exclude 'psalm.xml' \
  --exclude 'tests/' \
  ./ "$PACKAGE_DIR/"

(
  cd "$STAGING_DIR"
  zip -rq "$TEMP_OUTPUT_PATH" "$PLUGIN_DIR_NAME"
)

cp "$TEMP_OUTPUT_PATH" "$OUTPUT_PATH"

echo "Created $OUTPUT_PATH"

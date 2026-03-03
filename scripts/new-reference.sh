#!/bin/bash
# ============================================
# new-reference.sh — Create a new reference entry
# Usage: ./scripts/new-reference.sh <account> <post-name>
# ============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TEMPLATE_DIR="$PROJECT_DIR/reference/_template"
REF_DIR="$PROJECT_DIR/reference"

if [ -z "$1" ] || [ -z "$2" ]; then
  echo "Usage: $0 <account> <post-name>"
  echo "Example: $0 skinandout stat-48-percent"
  exit 1
fi

ACCOUNT="$1"
NAME="$2"
TARGET="$REF_DIR/$ACCOUNT/$NAME"

if [ -d "$TARGET" ]; then
  echo "Error: reference '$ACCOUNT/$NAME' already exists"
  exit 1
fi

# Create folder and copy templates
mkdir -p "$TARGET"
cp "$TEMPLATE_DIR/ref.html" "$TARGET/ref.html"
cp "$TEMPLATE_DIR/meta.json" "$TARGET/meta.json"

# Set date, name, and account in meta.json
TODAY=$(date +%Y-%m-%d)
sed -i '' "s/\"date_captured\": \"\"/\"date_captured\": \"$TODAY\"/" "$TARGET/meta.json"
sed -i '' "s/\"name\": \"\"/\"name\": \"$NAME\"/" "$TARGET/meta.json"
sed -i '' "s/\"account\": \"\"/\"account\": \"$ACCOUNT\"/" "$TARGET/meta.json"

# Set name in ref.html
sed -i '' "s/__NAME__/$NAME/g" "$TARGET/ref.html"
sed -i '' "s/__ACCOUNT__/$ACCOUNT/g" "$TARGET/ref.html"

echo "Created reference: $ACCOUNT/$NAME"
echo "  → $TARGET"
echo "  - meta.json  (edit source_url, tags, notes)"
echo "  - ref.html   (viewer page)"
echo "  - Add screenshot.png to the folder"

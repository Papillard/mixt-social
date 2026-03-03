#!/bin/bash
# ============================================
# new-copycat.sh — Create a copycat from a reference
# Usage: ./scripts/new-copycat.sh <account> <post-name> [single|carousel]
# ============================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
COPYCATS_DIR="$PROJECT_DIR/copycats"
REF_DIR="$PROJECT_DIR/reference"

if [ -z "$1" ] || [ -z "$2" ]; then
  echo "Usage: $0 <account> <post-name> [single|carousel]"
  echo "Example: $0 skinandout stat-48-percent single"
  exit 1
fi

ACCOUNT="$1"
POST_NAME="$2"
TYPE="${3:-single}"
TODAY=$(date +%Y-%m-%d)
COPYCAT_NAME="$TODAY-$POST_NAME"
TARGET="$COPYCATS_DIR/$ACCOUNT/$COPYCAT_NAME"

if [ -d "$TARGET" ]; then
  echo "Error: copycat '$ACCOUNT/$COPYCAT_NAME' already exists"
  exit 1
fi

# Create folder structure
mkdir -p "$TARGET/images"

# Copy the appropriate template
if [ "$TYPE" = "carousel" ]; then
  cp "$COPYCATS_DIR/_template-carousel.html" "$TARGET/index.html"
else
  cp "$COPYCATS_DIR/_template-single.html" "$TARGET/index.html"
fi

# Replace placeholders
sed -i '' "s/__NAME__/$COPYCAT_NAME/g" "$TARGET/index.html"

# Create meta.json linking back to reference
cat > "$TARGET/meta.json" << EOF
{
  "name": "$COPYCAT_NAME",
  "reference": "$ACCOUNT/$POST_NAME",
  "type": "$TYPE",
  "date_created": "$TODAY",
  "status": "draft",
  "notes": ""
}
EOF

echo "Created copycat: $ACCOUNT/$COPYCAT_NAME"
echo "  → $TARGET"
echo "  - index.html  (from $TYPE template)"
echo "  - meta.json   (linked to reference: $ACCOUNT/$POST_NAME)"
echo "  - images/     (put downloaded images here)"

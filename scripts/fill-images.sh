#!/bin/bash
# ============================================
# fill-images.sh — Fill image placeholders in HTML files
# Usage: ./scripts/fill-images.sh <html-file>
#
# Scans for data-image-slot attributes and prompts for each:
#   1) Unsplash search term → downloads via source.unsplash.com
#   2) Local file path → copies to images/ folder
#   3) Skip
# ============================================

set -e

if [ -z "$1" ]; then
  echo "Usage: $0 <html-file>"
  echo "Example: $0 copycats/2026-03-01-example/index.html"
  exit 1
fi

HTML_FILE="$1"
HTML_DIR="$(dirname "$HTML_FILE")"
IMAGES_DIR="$HTML_DIR/images"

if [ ! -f "$HTML_FILE" ]; then
  echo "Error: file not found: $HTML_FILE"
  exit 1
fi

mkdir -p "$IMAGES_DIR"

# Find all data-image-slot values
SLOTS=$(grep -oE 'data-image-slot="[^"]*"' "$HTML_FILE" | sed 's/data-image-slot="//;s/"//' | sort -u)

if [ -z "$SLOTS" ]; then
  echo "No data-image-slot attributes found in $HTML_FILE"
  exit 0
fi

echo "Found image slots in $HTML_FILE:"
echo "$SLOTS" | while read -r SLOT; do echo "  - $SLOT"; done
echo ""

echo "$SLOTS" | while read -r SLOT; do
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "Slot: $SLOT"
  echo "  [1] Unsplash search (downloads 1080x1350 image)"
  echo "  [2] Local file path (copies to images/)"
  echo "  [3] Skip"
  echo ""
  printf "  Choice (1/2/3): "
  read -r CHOICE

  case "$CHOICE" in
    1)
      printf "  Search term: "
      read -r TERM
      FILENAME="${SLOT}.jpg"
      DEST="$IMAGES_DIR/$FILENAME"
      echo "  Downloading from Unsplash..."
      ENCODED_TERM=$(echo "$TERM" | sed 's/ /+/g')
      curl -sL "https://source.unsplash.com/1080x1350/?${ENCODED_TERM}" -o "$DEST"
      if [ -s "$DEST" ]; then
        echo "  Saved: $DEST"
        # Update HTML: add background-image to the slot element
        sed -i '' "s|data-image-slot=\"${SLOT}\"|data-image-slot=\"${SLOT}\" style=\"background:url('images/${FILENAME}') center/cover;\"|" "$HTML_FILE"
        echo "  Updated HTML with background-image"
      else
        echo "  Warning: download may have failed (empty file)"
        rm -f "$DEST"
      fi
      ;;
    2)
      printf "  File path: "
      read -r FILEPATH
      if [ ! -f "$FILEPATH" ]; then
        echo "  Error: file not found: $FILEPATH"
      else
        EXT="${FILEPATH##*.}"
        FILENAME="${SLOT}.${EXT}"
        DEST="$IMAGES_DIR/$FILENAME"
        cp "$FILEPATH" "$DEST"
        echo "  Copied: $DEST"
        sed -i '' "s|data-image-slot=\"${SLOT}\"|data-image-slot=\"${SLOT}\" style=\"background:url('images/${FILENAME}') center/cover;\"|" "$HTML_FILE"
        echo "  Updated HTML with background-image"
      fi
      ;;
    3)
      echo "  Skipped."
      ;;
    *)
      echo "  Invalid choice, skipping."
      ;;
  esac
  echo ""
done

echo "Done! Open $HTML_FILE in your browser to check."

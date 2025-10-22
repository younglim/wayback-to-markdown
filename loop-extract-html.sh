#!/bin/bash

# -------------------------
# loop-extract-html.sh
# -------------------------

set -e

# Defaults
SOURCE_FILE="urls_filtered.txt"
TEST_MODE=0
WAYBACK_DIR="wayback_html"
MARKDOWN_DIR="markdown"

# -------------------------
# Parse arguments
# -------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        --test)
            TEST_MODE=1
            shift
            ;;
        --source)
            SOURCE_FILE="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1"
            exit 1
            ;;
    esac
done

# -------------------------
# Prepare directories
# -------------------------
mkdir -p "$WAYBACK_DIR"
mkdir -p "$MARKDOWN_DIR"

# -------------------------
# Read URLs
# -------------------------
if [[ ! -f "$SOURCE_FILE" ]]; then
    echo "Source file not found: $SOURCE_FILE"
    exit 1
fi

URLS=()
while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" =~ ^# ]] && continue
    URLS+=("$line")
done < "$SOURCE_FILE"

# -------------------------
# Helpers
# -------------------------
url_to_path() {
    local url="$1"
    # Remove protocol
    local path="${url#https://}"
    path="${path#http://}"
    # Replace ":" with "_" (for ports if any)
    path="${path//:/_}"
    # Replace "/" with "_" for Markdown filename
    echo "$path"
}

# -------------------------
# Process URLs
# -------------------------
for URL in "${URLS[@]}"; do
    echo "[FETCH] Latest snapshot for $URL"

    # Get the latest timestamp from CDX API
    CDX_JSON=$(curl -s "https://web.archive.org/cdx/search/cdx?url=$URL&limit=1&filter=statuscode:200&output=json")

    # Parse timestamp safely
    TIMESTAMP=$(echo "$CDX_JSON" | jq -r '
        if (.[1] != null and (.[1] | type == "array")) then .[1][1]
        else .[1]
        end
    ')

    if [[ -z "$TIMESTAMP" || "$TIMESTAMP" == "null" ]]; then
        echo "⚠️  No snapshots found for $URL"
        [[ $TEST_MODE -eq 1 ]] && break
        continue
    fi

    ARCHIVE_URL="https://web.archive.org/web/$TIMESTAMP/$URL"

    # Build safe path for HTML
    SAFE_PATH=$(url_to_path "$URL")
    SAFE_PATH=${SAFE_PATH%/}  # Strip trailing slash
    HTML_DIR="$WAYBACK_DIR/$SAFE_PATH"
    mkdir -p "$HTML_DIR"
    HTML_FILE="$HTML_DIR/index.html"

    # Build safe path for Markdown
    MD_FILE="$MARKDOWN_DIR/$SAFE_PATH.md"
    mkdir -p "$(dirname "$MD_FILE")"

    # Download the latest snapshot
    echo "[DOWNLOAD] $ARCHIVE_URL -> $HTML_FILE"
    curl -s "$ARCHIVE_URL" -o "$HTML_FILE"

    # Convert HTML -> Markdown using Python script
    if [[ -f "$HTML_FILE" ]]; then
        echo "[CONVERT] $HTML_FILE -> $MD_FILE"
        python3 html_to_md.py "$HTML_FILE" "$MD_FILE"
    else
        echo "HTML file not found: $HTML_FILE"
    fi

    [[ $TEST_MODE -eq 1 ]] && break
done

echo "✅ Done! HTML snapshots: $WAYBACK_DIR, Markdown dataset: $MARKDOWN_DIR"

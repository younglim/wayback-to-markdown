#!/bin/bash

# -------------------------
# find-urls.sh
# -------------------------

set -e

DOMAIN=""
OUTPUT_FILE="urls_raw.txt"
MAX_PAGES=1000  # Number of CDX pages to fetch

# -------------------------
# Parse arguments
# -------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        --domain)
            DOMAIN="$2"
            shift 2
            ;;
        --output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1"
            exit 1
            ;;
    esac
done

# Ensure a domain was provided
if [[ -z "$DOMAIN" ]]; then
    echo "Usage: $0 --domain <domain> [--output <file>]"
    exit 1
fi

# Clear the output file if it exists
> "$OUTPUT_FILE"

# -------------------------
# Fetch URLs from Wayback CDX
# -------------------------
for i in $(seq 0 "$MAX_PAGES"); do
    echo "Fetching CDX page $i for $DOMAIN"
    curl -s "http://web.archive.org/cdx/search/cdx?url=$DOMAIN/*&output=json&fl=original&collapse=urlkey&page=$i" \
        | jq -r '.[1:] | .[] | .[0]' >> "$OUTPUT_FILE"
done

# Deduplicate the URLs
sort -u "$OUTPUT_FILE" -o "$OUTPUT_FILE"

echo "✅ Found $(wc -l < "$OUTPUT_FILE") URLs for $DOMAIN"
echo "Raw URLs saved to: $OUTPUT_FILE"

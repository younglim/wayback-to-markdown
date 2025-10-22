#!/bin/bash

# -------------------------
# filter-urls.sh
# -------------------------

set -e

# Default input and output files
SOURCE_FILE=""
OUTPUT_FILE="urls_filtered.txt"

# -------------------------
# Parse arguments
# -------------------------
while [[ $# -gt 0 ]]; do
    case "$1" in
        --source)
            SOURCE_FILE="$2"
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

# Ensure a source file was provided
if [[ -z "$SOURCE_FILE" ]]; then
    echo "Usage: $0 --source <input_file.txt> [--output <output_file.txt>]"
    exit 1
fi

# Ensure the source file exists
if [[ ! -f "$SOURCE_FILE" ]]; then
    echo "Source file not found: $SOURCE_FILE"
    exit 1
fi

# -------------------------
# Filter URLs
# -------------------------
# Step 1: Remove unwanted file types
# Step 2: Remove common static asset paths
# Step 3: Remove lines ending with ').'
# Step 4: Strip query strings
# Step 5: Sort and deduplicate
grep -Ev '\.(jpg|jpeg|png|gif|svg|css|js|ico|pdf|zip|rar|xml|txt|mp4|avi|webm)(\?|$)' "$SOURCE_FILE" \
  | grep -Ev '(/wp-content/|/assets/|/fonts/|/images/|/static/)' \
  | grep -Ev '\)\.$' \
  | sed 's/?.*$//' \
  | sort -u \
  > "$OUTPUT_FILE"

# Output result
echo "Filtered URL count: $(wc -l < "$OUTPUT_FILE")"
echo "Filtered URLs saved to: $OUTPUT_FILE"

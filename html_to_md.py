#!/usr/bin/env python3
import sys
from markdownify import markdownify as md

if len(sys.argv) != 3:
    print("Usage: html_to_md.py input.html output.md")
    sys.exit(1)

input_file = sys.argv[1]
output_file = sys.argv[2]

with open(input_file, "r", encoding="utf-8") as f:
    html = f.read()

# Convert HTML → Markdown
markdown = md(html, heading_style="ATX")

with open(output_file, "w", encoding="utf-8") as f:
    f.write(markdown)

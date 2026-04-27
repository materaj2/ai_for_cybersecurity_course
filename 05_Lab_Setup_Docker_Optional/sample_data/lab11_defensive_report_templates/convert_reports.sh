#!/usr/bin/env bash
#
# convert_reports.sh — bulk-convert Lab 11 markdown reports to PDF + HTML + DOCX.
#
# Run after Claude has filled in [REPLACE-ME] tags in each template.
# The 5 finished reports should live in this folder OR an `outputs/` folder.
#
# Usage:
#   chmod +x convert_reports.sh
#   ./convert_reports.sh                  # convert *.md in current dir
#   ./convert_reports.sh ../../outputs    # convert *.md in another folder
#
# Requires: pandoc (brew install pandoc / apt-get install -y pandoc)
# Optional: weasyprint (brew install weasyprint) — fallback PDF engine if no LaTeX

set -e

SRC="${1:-.}"
DEST="${SRC}/exports"
mkdir -p "$DEST"

# Pick a PDF engine: prefer xelatex, fallback to weasyprint, fallback to wkhtmltopdf.
if command -v xelatex >/dev/null 2>&1; then
  PDF_ENGINE="xelatex"
elif command -v weasyprint >/dev/null 2>&1; then
  PDF_ENGINE="weasyprint"
elif command -v wkhtmltopdf >/dev/null 2>&1; then
  PDF_ENGINE="wkhtmltopdf"
else
  echo "⚠  No PDF engine found. Install one:"
  echo "    macOS:  brew install --cask basictex   (xelatex)"
  echo "            brew install weasyprint"
  echo "    Linux:  apt-get install -y texlive-xetex weasyprint"
  echo "  Skipping PDF; HTML + DOCX will still be produced."
  PDF_ENGINE=""
fi

count=0
for f in "$SRC"/*.md; do
  [ -f "$f" ] || continue
  base=$(basename "$f" .md)

  echo "→ $base"

  # HTML — standalone with TOC
  pandoc "$f" -o "$DEST/$base.html" \
      --standalone --toc \
      --metadata title="$base"

  # DOCX — auditors / legal
  pandoc "$f" -o "$DEST/$base.docx"

  # PDF — only if an engine is installed
  if [ -n "$PDF_ENGINE" ]; then
    pandoc "$f" -o "$DEST/$base.pdf" --pdf-engine="$PDF_ENGINE"
  fi

  count=$((count + 1))
done

echo
echo "✓ Converted $count report(s) → $DEST/"
ls -la "$DEST/"

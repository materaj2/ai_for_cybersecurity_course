#!/usr/bin/env bash
#
# fetch_cisa.sh — Pull CISA alerts and the KEV catalog into raw/.
#
# Usage:
#   ./tools/fetch_cisa.sh              # one-shot run, writes to raw/
#   ./tools/fetch_cisa.sh --dry-run    # print what it would do
#
# Requires: agent-browser OR curl (falls back to curl for KEV JSON).
# Agent-browser lets you render the alerts page — some CISA pages are JS-heavy.
#
# This script does NOT push to wiki/. Compilation is a separate step.
# See @workflows/daily-triage-loop.md.
#
# Safety:
#   - Pulls PUBLIC CISA content only.
#   - Does not follow outbound links from advisories.
#   - Saves raw HTML/JSON untouched; never edits raw/ after write.

set -euo pipefail

DATE="$(date +%F)"
RAW_DIR="raw"
DRY_RUN="${1:-}"

mkdir -p "${RAW_DIR}"

CISA_ALERTS_URL="https://www.cisa.gov/news-events/alerts"
CISA_KEV_JSON_URL="https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json"

ALERTS_OUT="${RAW_DIR}/cisa_alerts_${DATE}.md"
KEV_OUT="${RAW_DIR}/cisa_kev_${DATE}.json"

if [[ "${DRY_RUN}" == "--dry-run" ]]; then
  echo "DRY RUN — would write:"
  echo "  ${ALERTS_OUT}"
  echo "  ${KEV_OUT}"
  exit 0
fi

# --- 1. CISA Alerts page ---------------------------------------------------
if command -v agent-browser >/dev/null 2>&1; then
  echo "[fetch_cisa] Using agent-browser for alerts page..."
  agent-browser open "${CISA_ALERTS_URL}"
  agent-browser get text "main" > "${ALERTS_OUT}"
else
  echo "[fetch_cisa] agent-browser not found; falling back to curl."
  curl -fsSL -A "Mozilla/5.0 SECPlayground-fetch" "${CISA_ALERTS_URL}" \
    -o "${ALERTS_OUT}.html"
  # No HTML-to-markdown conversion here — leave raw HTML, compile prompt
  # will extract structure.
  mv "${ALERTS_OUT}.html" "${ALERTS_OUT}"
fi

# --- 2. CISA KEV JSON feed -------------------------------------------------
echo "[fetch_cisa] Pulling KEV JSON..."
curl -fsSL -A "Mozilla/5.0 SECPlayground-fetch" "${CISA_KEV_JSON_URL}" \
  -o "${KEV_OUT}"

# --- 3. Summary ------------------------------------------------------------
ALERTS_BYTES=$(wc -c < "${ALERTS_OUT}" | tr -d ' ')
KEV_COUNT=$(python3 -c "import json,sys; d=json.load(open('${KEV_OUT}')); print(len(d.get('vulnerabilities', [])))" 2>/dev/null || echo "?")

echo "[fetch_cisa] Done."
echo "  Alerts:     ${ALERTS_OUT} (${ALERTS_BYTES} bytes)"
echo "  KEV entries: ${KEV_OUT} (${KEV_COUNT} vulnerabilities)"
echo ""
echo "Next: paste the Incremental run block from"
echo "      @workflows/wiki-compile-prompt.md into Claude Code."

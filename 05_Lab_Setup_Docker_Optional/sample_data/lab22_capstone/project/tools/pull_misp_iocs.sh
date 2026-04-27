#!/usr/bin/env bash
#
# pull_misp_iocs.sh — Export IOCs from MISP into raw/ as JSON.
#
# Usage:
#   ./tools/pull_misp_iocs.sh [since-days]
#
# Example:
#   ./tools/pull_misp_iocs.sh 7         # last 7 days
#   ./tools/pull_misp_iocs.sh 1         # last 24h (default)
#
# Requires:
#   - MISP_URL        (e.g., https://misp.internal)
#   - MISP_API_KEY    (auth key — DO NOT commit)
#
# Only pulls:
#   - Events tagged "tlp:white" or "tlp:green" (safe-to-share)
#   - Published events only (unpublished may be analyst WIP)
#
# Does NOT pull:
#   - tlp:amber or tlp:red events (out of scope for this second brain)
#   - Events older than the window (keep raw/ lean)
#
# Safety:
#   - Read-only against MISP.
#   - Output is IOC metadata only (hashes, domains, IPs), NOT sample binaries.
#   - If an event attribute is of type "malware-sample", the script
#     skips it — we never pull raw binaries into the second brain.

set -euo pipefail

SINCE_DAYS="${1:-1}"

: "${MISP_URL:?MISP_URL must be set}"
: "${MISP_API_KEY:?MISP_API_KEY must be set — do NOT commit}"

TS="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="raw/misp_iocs_${TS}.json"
mkdir -p raw

echo "[pull_misp_iocs] Pulling last ${SINCE_DAYS}d from ${MISP_URL}"

curl -fsSL \
  -H "Authorization: ${MISP_API_KEY}" \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -X POST \
  -d "{
        \"returnFormat\": \"json\",
        \"published\": true,
        \"tags\": [\"tlp:white\", \"tlp:green\"],
        \"publish_timestamp\": \"${SINCE_DAYS}d\",
        \"excludeAttribute\": [\"malware-sample\", \"attachment\"]
      }" \
  "${MISP_URL}/events/restSearch" \
  -o "${OUT}"

EVENT_COUNT=$(python3 -c "
import json,sys
d = json.load(open('${OUT}'))
events = d.get('response', [])
print(len(events))
" 2>/dev/null || echo "?")

echo "[pull_misp_iocs] Wrote ${OUT} (${EVENT_COUNT} events)"
echo ""
echo "Next: run the Incremental compile block from"
echo "      @workflows/wiki-compile-prompt.md"

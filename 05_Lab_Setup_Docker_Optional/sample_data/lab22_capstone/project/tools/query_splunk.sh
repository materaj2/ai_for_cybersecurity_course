#!/usr/bin/env bash
#
# query_splunk.sh — Run a canned Splunk search and save results to raw/.
#
# Usage:
#   ./tools/query_splunk.sh <search-name> [earliest] [latest]
#
# Examples:
#   ./tools/query_splunk.sh powershell_enc_last_24h -24h now
#   ./tools/query_splunk.sh failed_logins_by_user -7d@d @d
#
# Requires:
#   - SPLUNK_URL        (e.g., https://splunk.internal:8089)
#   - SPLUNK_TOKEN      (bearer token — DO NOT commit; read from env)
#
# Searches are defined in tools/splunk_searches/<search-name>.spl
# so the SPL lives with the repo and is version-controlled.
#
# Safety:
#   - Never writes to Splunk (read-only export).
#   - Output goes to raw/splunk_<search-name>_<timestamp>.json
#   - If Splunk returns sensitive fields (e.g., full CommandLine with
#     credentials), the user is expected to redact BEFORE compilation.
#   - This script refuses to run if SPLUNK_TOKEN is empty.

set -euo pipefail

SEARCH_NAME="${1:-}"
EARLIEST="${2:--24h}"
LATEST="${3:-now}"

if [[ -z "${SEARCH_NAME}" ]]; then
  echo "usage: $0 <search-name> [earliest] [latest]"
  echo "available searches:"
  ls tools/splunk_searches/*.spl 2>/dev/null | sed 's|tools/splunk_searches/||; s|\.spl$||' | sed 's|^|  |'
  exit 2
fi

SPL_FILE="tools/splunk_searches/${SEARCH_NAME}.spl"
if [[ ! -f "${SPL_FILE}" ]]; then
  echo "error: ${SPL_FILE} not found"
  exit 2
fi

: "${SPLUNK_URL:?SPLUNK_URL must be set}"
: "${SPLUNK_TOKEN:?SPLUNK_TOKEN must be set — do NOT commit this}"

TS="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="raw/splunk_${SEARCH_NAME}_${TS}.json"
mkdir -p raw

SPL="$(cat "${SPL_FILE}")"

echo "[query_splunk] Running '${SEARCH_NAME}' (${EARLIEST} .. ${LATEST})"

# Splunk REST API — oneshot export to JSON.
curl -fsSL \
  -H "Authorization: Bearer ${SPLUNK_TOKEN}" \
  --data-urlencode "search=search ${SPL}" \
  --data-urlencode "earliest_time=${EARLIEST}" \
  --data-urlencode "latest_time=${LATEST}" \
  --data-urlencode "output_mode=json" \
  --data-urlencode "exec_mode=oneshot" \
  "${SPLUNK_URL}/services/search/jobs/export" \
  -o "${OUT}"

ROWS=$(wc -l < "${OUT}" | tr -d ' ')
echo "[query_splunk] Wrote ${OUT} (${ROWS} result rows)"
echo ""
echo "REDACT before compiling if result includes command lines or user data."

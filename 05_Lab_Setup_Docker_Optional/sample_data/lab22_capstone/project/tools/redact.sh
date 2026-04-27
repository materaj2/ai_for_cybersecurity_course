#!/usr/bin/env bash
#
# redact.sh — Strip likely-sensitive fields from a raw/ file BEFORE compile.
#
# Usage:
#   ./tools/redact.sh raw/splunk_failed_logins_20260422T120000Z.json
#
# What it redacts (per @docs/threat-model.md):
#   - Email addresses        → <REDACTED_EMAIL>
#   - IPv4 addresses         → <REDACTED_IPV4>
#   - Apparent credentials   → <REDACTED_CRED>  (password=, token=, apikey=)
#   - Apparent secrets       → <REDACTED_SECRET> (40+ char hex/base64 blobs)
#
# This is a SAFETY NET, not a guarantee. Review redactions before
# compiling. Over-redact if unsure.
#
# Usage note: the script writes a new file with suffix .redacted.json —
# it does NOT overwrite the original. Review both, keep only the redacted
# version in raw/ once you're satisfied.

set -euo pipefail

INPUT="${1:-}"
if [[ -z "${INPUT}" || ! -f "${INPUT}" ]]; then
  echo "usage: $0 <path-to-raw-file>"
  exit 2
fi

OUTPUT="${INPUT%.*}.redacted.${INPUT##*.}"

python3 - "${INPUT}" "${OUTPUT}" <<'PY'
import re, sys, pathlib
src = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8", errors="replace")

# Email
src = re.sub(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}",
             "<REDACTED_EMAIL>", src)

# IPv4 (keep CIDR context optional — this is coarse on purpose)
src = re.sub(r"\b(?:\d{1,3}\.){3}\d{1,3}\b", "<REDACTED_IPV4>", src)

# password=, token=, apikey=, secret=
src = re.sub(r"(?i)(password|token|apikey|api[_-]?key|secret)\s*[:=]\s*\S+",
             r"\1=<REDACTED_CRED>", src)

# Long hex or base64 blobs (>=40 chars) — likely keys/hashes
src = re.sub(r"\b[A-Fa-f0-9]{40,}\b", "<REDACTED_SECRET>", src)
src = re.sub(r"\b[A-Za-z0-9+/]{40,}={0,2}\b", "<REDACTED_SECRET>", src)

pathlib.Path(sys.argv[2]).write_text(src, encoding="utf-8")
print(f"wrote {sys.argv[2]}")
PY

echo ""
echo "Review ${OUTPUT}, compare against ${INPUT}, then delete the"
echo "unredacted original before running the compile prompt."

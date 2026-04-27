#!/usr/bin/env bash
# run_fuzz.sh — runs lab18_fuzz with sane defaults.
# Output goes to stdout; crashing inputs land in ./crashes/.
set -eu

BIN=${BIN:-./lab18_fuzz}
TIME=${TIME:-60}            # seconds per run
CORPUS=${CORPUS:-corpus}
CRASHES=${CRASHES:-crashes}
DICT=${DICT:-dictionary.txt}

if [[ ! -x "$BIN" ]]; then
    echo "ERROR: fuzzer binary $BIN not found. Run ./build.sh first."
    exit 1
fi

mkdir -p "$CORPUS" "$CRASHES"

DICT_FLAG=()
[[ -f "$DICT" ]] && DICT_FLAG=(-dict="$DICT")

echo "=== Fuzzing for ${TIME}s ==="
echo "Binary    : $BIN"
echo "Corpus    : $CORPUS"
echo "Crashes   : $CRASHES"
echo "Dictionary: ${DICT_FLAG[*]:-(none)}"
echo

set +e
"$BIN" \
    "$CORPUS" \
    "${DICT_FLAG[@]}" \
    -max_total_time="$TIME" \
    -artifact_prefix="$CRASHES/" \
    -print_final_stats=1
RC=$?
set -e

echo
if [[ $RC -ne 0 ]]; then
    echo "=== Fuzzer reported a crash (good — that's the point) ==="
    NEW=$(ls -t "$CRASHES" | head -3)
    echo "Latest crash artefacts:"
    for f in $NEW; do
        echo "  $CRASHES/$f ($(wc -c < "$CRASHES/$f") bytes)"
    done
    echo
    echo "Replay any crash:"
    echo "  $BIN $CRASHES/<artefact>"
    echo
    echo "Inspect bytes:"
    echo "  xxd $CRASHES/<artefact> | head -3"
else
    echo "=== Fuzzer ran clean for ${TIME}s with no crashes ==="
    echo "If your harness is supposed to have bugs, your corpus may not"
    echo "have hit the right paths yet. Try increasing TIME or expanding"
    echo "your dictionary."
fi

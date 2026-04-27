#!/usr/bin/env bash
# build.sh — bulletproof libFuzzer build for macOS / Linux / Colab.
#
# Apple's clang doesn't ship libFuzzer. Homebrew LLVM does. This script
# detects OS, uses the right clang, and works around the common macOS
# toolchain papercuts (linker mismatch, SDK path, MacPorts conflicts).

set -euo pipefail

TARGET=${1:-../lab18_harness.c}
OUTPUT=${2:-./lab18_fuzz}

red()    { printf "\033[31m%s\033[0m\n" "$*"; }
green()  { printf "\033[32m%s\033[0m\n" "$*"; }
yellow() { printf "\033[33m%s\033[0m\n" "$*"; }

if [[ ! -f "$TARGET" ]]; then
    red "ERROR: target source not found: $TARGET"
    echo "Usage: $0 [path/to/source.c] [output_binary]"
    exit 1
fi

OS=$(uname)
echo "==> OS: $OS"

if [[ "$OS" == "Darwin" ]]; then
    # ---- macOS path ----
    LLVM_BIN=${LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
    if [[ ! -x "$LLVM_BIN/clang" ]]; then
        red "ERROR: Homebrew LLVM not found at $LLVM_BIN/clang"
        echo "    Apple's clang doesn't ship libFuzzer."
        echo "    Install with: brew install llvm"
        exit 1
    fi
    CC="$LLVM_BIN/clang"

    SDKROOT=$(xcrun --show-sdk-path 2>/dev/null || true)
    if [[ -z "$SDKROOT" || ! -d "$SDKROOT" ]]; then
        red "ERROR: Xcode SDK not found via xcrun. Install with:"
        echo "    sudo xcode-select --install"
        exit 1
    fi

    SYSTEM_LD=$(xcrun -find ld 2>/dev/null || true)
    if [[ -z "$SYSTEM_LD" ]]; then
        red "ERROR: Xcode linker not found."
        exit 1
    fi

    # Warn if MacPorts is shadowing Apple ld
    if which ld 2>/dev/null | grep -q "/opt/local"; then
        yellow "WARN: MacPorts ld at /opt/local/bin/ld is on PATH ahead of Xcode."
        yellow "      Forcing Xcode ld via -fuse-ld."
    fi

    EXTRA_FLAGS=( -isysroot "$SDKROOT" -fuse-ld="$SYSTEM_LD" )

    echo "==> CC:        $CC"
    echo "==> SDKROOT:   $SDKROOT"
    echo "==> Linker:    $SYSTEM_LD"
elif [[ "$OS" == "Linux" ]]; then
    # ---- Linux / Colab path ----
    CC=${CC:-clang}
    if ! command -v "$CC" >/dev/null; then
        red "ERROR: clang not found. Install with: apt install clang"
        exit 1
    fi
    EXTRA_FLAGS=()
    echo "==> CC: $CC"
else
    red "ERROR: Unsupported OS: $OS"
    exit 1
fi

# Make sure the output directory is writable
if [[ ! -w "$(dirname "$OUTPUT")" ]]; then
    red "ERROR: $(dirname "$OUTPUT") is not writable by $(whoami)"
    echo "    If it's owned by root from an earlier sudo session, run:"
    echo "    sudo chown -R \"\$(whoami)\":staff ."
    exit 1
fi

# Clean any stale build outputs to avoid permission errors
rm -f "$OUTPUT" "${OUTPUT}.dSYM" 2>/dev/null || true

echo "==> Compiling $TARGET → $OUTPUT"
"$CC" "${EXTRA_FLAGS[@]}" \
    -g -O1 \
    -fsanitize=address,fuzzer \
    -fno-omit-frame-pointer \
    "$TARGET" -o "$OUTPUT"

if [[ -x "$OUTPUT" ]]; then
    green "==> Build OK: $OUTPUT"
    file "$OUTPUT"
    echo
    echo "Next steps:"
    echo "  ./preflight.sh       # verify toolchain + binary integrity"
    echo "  ./run_fuzz.sh        # run the fuzzer for 60s with starter corpus"
    echo "  $OUTPUT corpus/ -max_total_time=60 -artifact_prefix=./crashes/"
else
    red "==> Build FAILED"
    exit 1
fi

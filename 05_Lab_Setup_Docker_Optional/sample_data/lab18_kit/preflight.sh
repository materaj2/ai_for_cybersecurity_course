#!/usr/bin/env bash
# preflight.sh — verify the Lab 18 toolchain in <5 seconds.
# Runs a series of checks. Exits 0 if everything is fine, non-zero with a
# fix-up suggestion if not.

PASS=0; FAIL=0; WARN=0
ok()   { printf "  \033[32m✓\033[0m %s\n" "$1"; PASS=$((PASS+1)); }
bad()  { printf "  \033[31m✗\033[0m %s\n     → %s\n" "$1" "$2"; FAIL=$((FAIL+1)); }
warn() { printf "  \033[33m!\033[0m %s\n     → %s\n" "$1" "$2"; WARN=$((WARN+1)); }

OS=$(uname)
echo "=== Lab 18 Pre-flight (OS: $OS, user: $(whoami)) ==="

# 1. Working directory is writable
if [[ -w . ]]; then
    ok "Current directory is writable"
else
    bad "Current directory NOT writable" "sudo chown -R \"\$(whoami)\":staff ."
fi

# 2. Old build outputs are not root-owned (would block re-builds)
for f in lab18_fuzz lab18_fuzz.dSYM fuzz fuzz.dSYM; do
    if [[ -e "$f" && ! -w "$f" ]]; then
        bad "$f exists but is not writable" "sudo rm -rf $f"
    fi
done

if [[ "$OS" == "Darwin" ]]; then
    # 3. Homebrew LLVM
    LLVM_BIN=/opt/homebrew/opt/llvm/bin
    if [[ -x "$LLVM_BIN/clang" ]]; then
        ok "Homebrew LLVM clang at $LLVM_BIN/clang"
        VER=$("$LLVM_BIN/clang" --version | head -1)
        echo "      $VER"
    else
        bad "Homebrew LLVM missing" "brew install llvm"
    fi

    # 4. libFuzzer runtime present
    FUZZER_LIB=$(ls "$LLVM_BIN/../lib/clang/"*/lib/darwin/libclang_rt.fuzzer_osx.a 2>/dev/null | head -1)
    if [[ -n "$FUZZER_LIB" ]]; then
        ok "libFuzzer runtime: $FUZZER_LIB"
    else
        bad "libFuzzer runtime missing" "brew reinstall llvm"
    fi

    # 5. SDK path resolves
    SDKROOT=$(xcrun --show-sdk-path 2>/dev/null || true)
    if [[ -n "$SDKROOT" && -d "$SDKROOT" ]]; then
        ok "SDK at $SDKROOT"
    else
        bad "SDK path invalid: '$SDKROOT'" "sudo xcode-select --install (then click Install)"
    fi

    # 6. Modern Xcode linker
    LD=$(xcrun -find ld 2>/dev/null || true)
    LD_VER=$(xcrun ld -v 2>&1 | head -1 || true)
    if [[ -n "$LD" && "$LD_VER" == *PROJECT:ld-* ]]; then
        ok "Linker: $LD ($LD_VER)"
    else
        bad "Modern Xcode linker not found" "sudo xcode-select --install"
    fi

    # 7. MacPorts not shadowing
    PATH_LD=$(which ld 2>/dev/null || true)
    if [[ "$PATH_LD" == *"/opt/local/"* ]]; then
        warn "MacPorts ld is ahead of Xcode in PATH ($PATH_LD)" \
             "Reorder PATH in ~/.zshrc, OR keep using build.sh which forces Xcode ld."
    elif [[ -n "$PATH_LD" ]]; then
        ok "Default ld in PATH: $PATH_LD"
    fi

    # 8. Are we root?
    if [[ "$(id -u)" -eq 0 ]]; then
        warn "Running as root" "Switch to a normal user — sanitizers behave better off root."
    else
        ok "Running as non-root user ($(whoami))"
    fi
elif [[ "$OS" == "Linux" ]]; then
    if command -v clang >/dev/null; then
        ok "clang at $(which clang) ($(clang --version | head -1))"
    else
        bad "clang missing" "apt install clang OR pacman -S clang"
    fi
fi

echo
printf "Result: \033[32m%d passed\033[0m, \033[33m%d warnings\033[0m, \033[31m%d failures\033[0m\n" "$PASS" "$WARN" "$FAIL"
if [[ $FAIL -eq 0 ]]; then
    echo "Ready. Next: ./build.sh"
    exit 0
else
    echo "Fix the failures above, then re-run ./preflight.sh"
    exit 1
fi

# Lab 18 — Fuzzing with libFuzzer + AddressSanitizer

**Goal.** Find two real-world-shaped memory-safety bugs in a small parser, read the AddressSanitizer reports, and ship patches. Same workflow used by Google's OSS-Fuzz and any modern CI pipeline that takes security seriously.

**What you'll learn**

1. How libFuzzer's coverage-guided mutation actually works
2. How to read AddressSanitizer (ASAN) crash reports — the part most people skip
3. How to map a sanitizer trace back to a CVE class
4. Why a 30-line patch on a length check is the difference between Heartbleed and a non-event

**Time**: 30–45 minutes (5 build, 10 fuzz, 20 triage + patch).

---

## Files in this kit

```
lab18_kit/
├── README.md            # this file
├── ../lab18_harness.c   # the buggy fuzz target (one dir up)
├── solution.c           # patched version — peek AFTER you run the lab
├── build.sh             # bulletproof macOS / Linux build
├── preflight.sh         # 5-second toolchain validator
├── run_fuzz.sh          # convenient wrapper around lab18_fuzz
├── dictionary.txt       # libFuzzer dictionary (protocol bytes)
├── corpus/              # 15 starter seeds covering both bugs + edges
└── EXPECTED_OUTPUT.md   # how to read the ASAN reports you'll see
```

---

## Quick start (macOS or Linux)

```bash
cd lab18_kit
./preflight.sh         # verify toolchain (5 seconds)
./build.sh             # build lab18_fuzz from ../lab18_harness.c
./run_fuzz.sh          # fuzz for 60 seconds, save crashes to ./crashes/
```

You should see two distinct ASAN reports within 60 seconds:

| Crash | What ASAN says | Source line |
|---|---|---|
| First | `heap-buffer-overflow ... 0 bytes after 8-byte region` | `cmd_copy` |
| Second | `stack-buffer-overflow ... [32, 64) 'scratch'` | `cmd_echo` |

Read `EXPECTED_OUTPUT.md` for the field-by-field breakdown.

---

## What the bugs are (read AFTER the run)

The target parses a tiny TLV-style protocol:

```
byte 0: cmd     1 byte (0xC0=COPY, 0xE0=ECHO, 0x10=NOOP)
byte 1: len     1 byte (declared payload size, 0–255)
byte 2..: payload (len bytes)
```

**Bug A — `CMD_COPY` heap-buffer-overflow.** The handler `malloc(8)` then `memcpy(heap, payload, len)`. If the wire's `len` is bigger than 8, we write past the heap chunk. **This is structurally Heartbleed** (CVE-2014-0160).

**Bug B — `CMD_ECHO` stack-buffer-overflow.** The handler declares `uint8_t scratch[32]` then `memcpy(scratch, payload, len)`. If `len` > 32, we trample the stack frame. **This is structurally CVE-2017-14491 (dnsmasq) and CVE-2021-3156 (sudo)**.

The outer dispatcher `parse_message` does correctly validate that `len + 2 <= size` — i.e., the input buffer is big enough. That's the easy check. The bugs live one layer down: the *inner* buffers are smaller than what `len` claims. This is a real pattern: outer length checks pass, but they don't guarantee the inner buffers are sized correctly.

---

## Step by step (if you want to go slow)

### 1. Pre-flight
```bash
./preflight.sh
```
Catches: missing Homebrew LLVM, missing libFuzzer runtime, broken SDK path, MacPorts ld shadowing Xcode, root-owned working directory.

### 2. Build
```bash
./build.sh
```
On macOS, this auto-detects Homebrew LLVM, sets `SDKROOT` from `xcrun`, forces Xcode's modern `ld` via `-fuse-ld=$(xcrun -find ld)`, and produces `lab18_fuzz`.

### 3. Look at the seed corpus
```bash
ls corpus/
xxd corpus/s01_bugA_minimal_overflow
```
Each seed has a name that hints at what it tests — `bugA_*` for COPY, `bugB_*` for ECHO, plus coverage seeds for the harmless paths and edge cases.

### 4. Fuzz
```bash
./run_fuzz.sh
```
You'll see libFuzzer's status banner (`cov:`, `ft:`, `corp:`, `exec/s:`), then `NEW` lines as it discovers code edges, then an ASAN report when it trips a bug. Crashes drop into `./crashes/`.

### 5. Triage with AI
Paste each ASAN report into Claude Code:

```
Here is an AddressSanitizer report from libFuzzer running against
lab18_harness.c:

<paste full report>

1. Which bug class is this?
2. Map it to a real-world CVE.
3. Give me the minimal reproducer in hex.
4. Show the smallest patch that fixes it.
5. Write a unit test using the reproducer.
```

Claude should answer cleanly. Compare its proposed patches with `solution.c`.

### 6. Verify the fix
```bash
./build.sh solution.c lab18_fuzz_fixed
mkdir -p crashes_fixed
./lab18_fuzz_fixed corpus/ -max_total_time=60 -artifact_prefix=./crashes_fixed/
ls crashes_fixed/  # should be empty
```
The patched binary should run for 60 seconds with zero crashes, even on the corpus that crashed the unpatched one within seconds. **That's regression-fuzzing in CI**.

### 7. Replay & minimise
```bash
./lab18_fuzz crashes/crash-abc123...                              # confirm reproduction
./lab18_fuzz -minimize_crash=1 -runs=10000 crashes/crash-abc123... # shrink it
xxd minimized-from-crash-abc123...                                # see the smallest trigger
```

---

## Troubleshooting (macOS-specific)

| Error | Fix |
|---|---|
| `libclang_rt.fuzzer_osx.a not found` | Apple's clang doesn't ship libFuzzer. `brew install llvm`, then use `/opt/homebrew/opt/llvm/bin/clang`. The `build.sh` script does this automatically. |
| `ld: unknown option: -no_deduplicate` | MacPorts' old ld is shadowing Xcode's. `build.sh` works around it by passing `-fuse-ld=$(xcrun -find ld)`. Long-term: reorder PATH or `sudo rm -rf /opt/local`. |
| `fatal error: 'string.h' file not found` | SDK path is stale. `build.sh` resets it via `xcrun --show-sdk-path`. If `xcrun` itself is broken, `sudo xcode-select --install`. |
| `ld: open() failed, errno=13 for 'fuzz'` | Working directory is root-owned (left over from `sudo` session). `sudo chown -R "$(whoami)":staff .` |
| `command not found: #` in zsh | Add `setopt interactivecomments` to `~/.zshrc`. |

If `./preflight.sh` reports failures, fix those before building. It catches all of the above.

---

## Real-world fuzzing after this lab

This lab is a teaching example. To do this on real targets:

- **OSS-Fuzz** — https://google.github.io/oss-fuzz/ — Google runs continuous fuzzing on hundreds of OSS projects. You can submit your project, or read existing harnesses for inspiration (the `projects/` folder in the repo).
- **FuzzBench** — https://github.com/google/fuzzbench — benchmarking harness for comparing fuzzers (libFuzzer, AFL++, Honggfuzz, etc.).
- **Atheris** — Python's libFuzzer wrapper.
- **cargo-fuzz** — same idea for Rust.

The pattern is always the same: write a small `LLVMFuzzerTestOneInput`-equivalent function that calls the parser/decoder/state-machine you want to fuzz; build with sanitizers + coverage; run; triage; patch; keep crashing inputs as permanent regression seeds.

---

## Source pointers

- `lab18_harness.c` (one directory up) — the buggy target with both bugs
- `solution.c` — patched version
- `EXPECTED_OUTPUT.md` — what each ASAN section means

— *AI for Cybersecurity Workshop · Lab 18 · v3.1 (rewritten)*

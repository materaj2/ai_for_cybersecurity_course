# Lab 18 — Expected ASAN Output Reference

When the fuzzer trips one of the planted bugs, AddressSanitizer prints a long, structured report. Use this file to **read** those reports — what each section means and how to extract the answer.

The reports below are abbreviated and shape-only. Your real numbers (addresses, exec/s, exact bytes) will differ; the structure won't.

---

## Bug A — heap-buffer-overflow (Heartbleed pattern)

Triggered by an input like `\xC0\x09 + 9 bytes` (corpus seed `s01_bugA_minimal_overflow`).

```
==12345==ERROR: AddressSanitizer: heap-buffer-overflow on address 0x6020000000d8
WRITE of size 9 at 0x6020000000d8 thread T0
    #0 0x... in __asan_memcpy
    #1 0x... in cmd_copy lab18_harness.c:62
    #2 0x... in parse_message lab18_harness.c:104
    #3 0x... in LLVMFuzzerTestOneInput lab18_harness.c:114

0x6020000000d8 is located 0 bytes after 8-byte region [0x6020000000d0,0x6020000000d8)
allocated by thread T0 here:
    #0 0x... in malloc
    #1 0x... in cmd_copy lab18_harness.c:60
                                       ^^^^^^
                                       malloc(8) site

SUMMARY: AddressSanitizer: heap-buffer-overflow lab18_harness.c:62 in cmd_copy
==12345==ABORTING
MS: ...                                   ; libFuzzer mutation history
artifact_prefix='./crashes/'; Test unit written to ./crashes/crash-abc123...
```

**How to read this**

| Section | Tells you |
|---|---|
| `WRITE of size N` | How many bytes were written (matches `len` from input) |
| `0 bytes after 8-byte region` | Wrote exactly past an 8-byte heap allocation — confirms COPY_BUF_SIZE = 8 |
| `cmd_copy lab18_harness.c:62` | The exact source line that did the bad memcpy |
| `allocated by thread T0 here ... malloc` | Where the too-small buffer was allocated (line 60) |
| `Test unit written to ./crashes/crash-abc123...` | The reproducer file you can replay later |

**Extract the reproducer**

```bash
xxd crashes/crash-abc123...
# Output:
# 00000000: c009 4141 4141 4141 4141 41
#           ^^   ^^   ^^^^^^^^^^^^^^^^^^^^
#           cmd  len=9  9 'A' bytes
```

**Replay the crash without re-fuzzing**

```bash
./lab18_fuzz crashes/crash-abc123...
```

**Patch (see `solution.c`)**

```c
size_t copy_len = (len < 8) ? len : 8;
memcpy(heap, payload, copy_len);
```

**Real-world parallel — Heartbleed**

OpenSSL CVE-2014-0160 had structurally the same bug: a TLS heartbeat record carried an attacker-controlled length, and `memcpy` blindly read that many bytes past the actual payload buffer, leaking up to 64KB of process memory each request. The patch was the same shape: clamp the copy to the actual record size.

---

## Bug B — stack-buffer-overflow (sudo/dnsmasq pattern)

Triggered by `\xE0\xFF + 255 bytes` (corpus seed `s07_bugB_max_len`).

```
==12345==ERROR: AddressSanitizer: stack-buffer-overflow on address 0x7fffd2a3f720
WRITE of size 255 at 0x7fffd2a3f720 thread T0
    #0 0x... in __asan_memcpy
    #1 0x... in cmd_echo lab18_harness.c:81
    #2 0x... in parse_message lab18_harness.c:105
    #3 0x... in LLVMFuzzerTestOneInput lab18_harness.c:114

Address 0x7fffd2a3f720 is located in stack of thread T0 at offset 32 in frame
    #0 0x... in cmd_echo lab18_harness.c:78

  This frame has 1 object(s):
    [32, 64) 'scratch' (line 79) <== Memory access at offset 32 overflows this variable
HINT: this may be a false positive if your program uses some custom stack unwinding...

SUMMARY: AddressSanitizer: stack-buffer-overflow lab18_harness.c:81 in cmd_echo
==12345==ABORTING
```

**How to read this**

| Section | Tells you |
|---|---|
| `WRITE of size 255` | Length of the buggy memcpy |
| `[32, 64) 'scratch' (line 79)` | The stack array `scratch[32]` at offset 32 in the frame |
| `Memory access at offset 32 overflows this variable` | Wrote starting AT the array's end byte — classic off-by-`scratch_size` |
| `cmd_echo lab18_harness.c:81` | Source line of the bad memcpy |

**Patch (see `solution.c`)**

```c
if (len > 32) return;                   // reject oversize input
memcpy(scratch, payload, len);
```

**Real-world parallels**

- **CVE-2017-14491** (dnsmasq) — heap/stack overflow in DNS reply parser via attacker-controlled length.
- **CVE-2021-3156** (sudo "Baron Samedit") — heap overflow in `sudoedit` argument parsing, attacker-controlled length and content. Slightly different (heap, not stack), same root cause: write a length-prefixed payload into a buffer without bounding the length.

---

## Reading libFuzzer's status banner

Above the ASAN report, you'll see lines like:

```
INFO: Running with entropic power schedule (0xFF, 100).
INFO: Seed: 1234567890
INFO: Loaded 1 modules   (1234 inline 8-bit counters): 1234 [...]
INFO: Loaded 1 PC tables (1234 PCs): ...
INFO: -fuzz: 11 files found in corpus/
#1      INITED cov: 5 ft: 5 corp: 1/1b exec/s: 0 rss: 30Mb
#2      NEW    cov: 7 ft: 9 corp: 2/12b lim: 4 exec/s: 0 rss: 30Mb L: 11/11
#256    REDUCE cov: 7 ft: 9 corp: 2/11b lim: 4 exec/s: 0 rss: 30Mb L: 10/11
==12345==ERROR: AddressSanitizer: ...
```

Quick legend:

| Field | Meaning |
|---|---|
| `cov` | Number of code edges covered |
| `ft` | Number of features (richer than edges) |
| `corp` | Corpus size: count / total bytes |
| `exec/s` | Executions per second |
| `L` | Length of the input that triggered this state |
| `INITED` | First pass through the seed corpus complete |
| `NEW` | Found an input that hits new coverage |
| `REDUCE` | Shrunk an existing corpus entry |
| `pulse` | Periodic status (no new finding) |

If you don't see `NEW` lines for a while and you don't see a crash, the fuzzer is stuck. Check:
- Did you pass the corpus directory? (`./lab18_fuzz corpus/`)
- Is the dictionary loaded? (`-dict=dictionary.txt`)
- Does the binary have ASAN linked? (`otool -L ./lab18_fuzz | grep asan` on macOS)

---

## Replay & minimisation workflow

Once you have a crash artefact:

```bash
# Replay
./lab18_fuzz crashes/crash-abc123...

# Minimise (libFuzzer tries to shrink the reproducer)
./lab18_fuzz -minimize_crash=1 -runs=10000 crashes/crash-abc123...
# Outputs minimized-from-... in the working directory.

# Hex view
xxd minimized-from-crash-abc123...
```

Real RE/security work uses minimisation a lot — you want the **shortest** input that reproduces the bug, both for triage clarity and because it makes a tighter regression test.

---

## Triage prompt template

Once you've seen both reports, paste each into Claude Code with this prompt:

> Here is an AddressSanitizer report from libFuzzer running against
> `lab18_harness.c`:
>
> ```
> <paste full report>
> ```
>
> 1. Which bug class is this (heap-overflow, stack-overflow, UAF, double-free, etc.)?
> 2. Map this bug to a real-world CVE that has the same shape.
> 3. What's the minimal reproducer in hex (read it from the artifact path
>    in the report)?
> 4. Show the smallest patch that fixes the bug without breaking the protocol.
> 5. Write a unit test that uses the reproducer bytes and asserts no crash
>    after the patch.

Claude should produce a clean answer for each section. Compare its proposed patches to `solution.c`.

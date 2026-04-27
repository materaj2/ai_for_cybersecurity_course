/*
 * lab18_harness.c — Lab 18 fuzz target (v3.1, rewritten)
 *
 * SCENARIO
 *   You're handed a binary that parses a small "tagged-value" protocol
 *   (1-byte command, 1-byte length, payload bytes). It has two memory-safety
 *   bugs that mirror real-world CVE patterns. Find them with libFuzzer +
 *   AddressSanitizer, read the ASAN trace, propose patches.
 *
 * REAL-WORLD ANALOGUES
 *   Bug A is structurally identical to OpenSSL CVE-2014-0160 ("Heartbleed"):
 *     read attacker-controlled length, memcpy into a buffer that may be
 *     smaller. The fix is the same: bounds-check length against buffer size
 *     before the copy.
 *   Bug B mirrors the family of stack-buffer-overflow parser bugs you see
 *     in CVE-2017-14491 (dnsmasq), CVE-2021-3156 (sudo), and many others:
 *     a fixed-size scratch buffer with attacker-controlled write length.
 *
 * BUILD (macOS, recommended)
 *   ./build.sh                     # auto-handles Homebrew LLVM + SDK + linker
 *
 * BUILD (Linux / Colab)
 *   clang -g -O1 -fsanitize=address,fuzzer lab18_harness.c -o lab18_fuzz
 *
 * RUN
 *   ./lab18_fuzz corpus/ -max_total_time=60 -artifact_prefix=./crashes/
 *
 * Two ASAN reports follow within ~30 seconds. Paste each into Claude and
 * ask: "Which bug? What's the minimal reproducer? What's the patch?"
 */

#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

/* -------------------------------------------------------------------------
 * Protocol
 *   byte 0      : cmd     (operation code)
 *   byte 1      : len     (declared payload size, 0..255)
 *   bytes 2..   : payload (len bytes)
 *
 * Commands (others are silently ignored — gives the fuzzer noise to chew on)
 *   0xC0  COPY      Heartbleed-style heap copy into an 8-byte buffer
 *   0xE0  ECHO      Stack scratch-buffer (32 bytes) parser
 *   0x10  NOOP      Harmless — exists to give libFuzzer coverage paths
 * -------------------------------------------------------------------------*/

#define CMD_COPY  0xC0
#define CMD_ECHO  0xE0
#define CMD_NOOP  0x10

/* -------------------------------------------------------------------------
 * BUG A — heap-buffer-overflow.
 *   Pattern: malloc(N), memcpy(len) — but len comes from the wire and is
 *   not bounded against N. Identical shape to Heartbleed's payload memcpy.
 * -------------------------------------------------------------------------*/
static void cmd_copy(const uint8_t *payload, uint8_t len) {
    uint8_t *heap = (uint8_t *)malloc(8);
    if (!heap) return;

    /* INTENDED FIX (don't read until after the fuzz run):
     *     if (len > 8) len = 8;
     */
    memcpy(heap, payload, len);

    /* Touch the buffer so the compiler can't optimise the copy away. */
    volatile uint8_t sink = heap[0];
    (void)sink;

    free(heap);
}

/* -------------------------------------------------------------------------
 * BUG B — stack-buffer-overflow.
 *   Pattern: char scratch[N]; memcpy(scratch, attacker_data, len) — classic
 *   parser bug seen in dozens of CVEs. ASAN catches it because the stack
 *   has red-zones around the array.
 * -------------------------------------------------------------------------*/
static void cmd_echo(const uint8_t *payload, uint8_t len) {
    uint8_t scratch[32];

    /* INTENDED FIX:
     *     if (len > sizeof(scratch)) return;   // or truncate
     */
    memcpy(scratch, payload, len);

    /* Force the compiler to keep the write. */
    volatile uint8_t sink = scratch[0];
    (void)sink;
}

/* -------------------------------------------------------------------------
 * Top-level dispatcher.
 *   Note the *correct* length check at the top — this guards the OUTER
 *   buffer (the fuzzer's input) against short reads. The inner bugs are
 *   about the INNER buffers (heap[8] and scratch[32]) — different layer,
 *   easy to miss in code review.
 * -------------------------------------------------------------------------*/
static void parse_message(const uint8_t *data, size_t size) {
    if (size < 2) return;
    uint8_t cmd = data[0];
    uint8_t len = data[1];
    if ((size_t)len + 2 > size) return;       /* short read protection (good) */

    const uint8_t *payload = data + 2;

    switch (cmd) {
        case CMD_COPY: cmd_copy(payload, len); break;
        case CMD_ECHO: cmd_echo(payload, len); break;
        case CMD_NOOP: /* nothing to do */     break;
        default:       /* unknown command */   break;
    }
}

/* libFuzzer entry point. */
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    parse_message(data, size);
    return 0;
}

/* -------------------------------------------------------------------------
 * AFTER libFuzzer crashes — paste the ASAN trace into Claude:
 *
 *   "Here is an AddressSanitizer report from libFuzzer. Tell me:
 *      1. Which bug class (heap / stack overflow, UAF, etc.)?
 *      2. Map the bug to a real-world CVE pattern.
 *      3. Give me the minimal reproducer in hex.
 *      4. Show the patch — keep the protocol working but stop the bug.
 *      5. Write a unit test that fails on the bug and passes on the patch."
 *
 * Expected answers:
 *   Bug A → Heartbleed pattern. Repro: C0 09 00 00 00 00 00 00 00 00.
 *           Patch: cap len at 8 before memcpy, OR realloc to len.
 *   Bug B → sudo/dnsmasq stack-buffer-overflow pattern. Repro:
 *           E0 FF + 0xFF bytes. Patch: reject len > sizeof(scratch).
 * -------------------------------------------------------------------------*/

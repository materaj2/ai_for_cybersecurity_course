/*
 * solution.c — patched version of lab18_harness.c.
 *
 * Same protocol, same shape — but with the two memory-safety bugs fixed.
 * Compare the diffs against lab18_harness.c to see exactly what each
 * patch does.
 *
 * Build the patched binary the same way:
 *   ./build.sh solution.c lab18_fuzz_fixed
 *
 * Then re-run the fuzzer:
 *   ./lab18_fuzz_fixed corpus/ -max_total_time=60 -artifact_prefix=./crashes_fixed/
 *
 * Expected: zero crashes after 60s, even on the corpus that crashed the
 * unpatched build immediately. That's what "regression-fuzzing" looks like
 * in real CI pipelines — every time you patch a CVE, you keep the
 * crashing input as a permanent corpus seed and re-fuzz forever.
 */

#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

#define CMD_COPY  0xC0
#define CMD_ECHO  0xE0
#define CMD_NOOP  0x10

#define COPY_BUF_SIZE   8u
#define ECHO_BUF_SIZE   32u

/* PATCH for BUG A:
 *   Cap the memcpy length at the destination buffer size. Same shape as
 *   the OpenSSL Heartbleed fix in commit 96db902.
 */
static void cmd_copy(const uint8_t *payload, uint8_t len) {
    uint8_t *heap = (uint8_t *)malloc(COPY_BUF_SIZE);
    if (!heap) return;

    size_t copy_len = (len < COPY_BUF_SIZE) ? len : COPY_BUF_SIZE;
    memcpy(heap, payload, copy_len);

    volatile uint8_t sink = heap[0];
    (void)sink;

    free(heap);
}

/* PATCH for BUG B:
 *   Reject payloads larger than the scratch buffer. Truncating would also
 *   work, but for parser hygiene it's better to reject malformed input.
 */
static void cmd_echo(const uint8_t *payload, uint8_t len) {
    if (len > ECHO_BUF_SIZE) return;          /* THE FIX */

    uint8_t scratch[ECHO_BUF_SIZE];
    memcpy(scratch, payload, len);

    volatile uint8_t sink = scratch[0];
    (void)sink;
}

static void parse_message(const uint8_t *data, size_t size) {
    if (size < 2) return;
    uint8_t cmd = data[0];
    uint8_t len = data[1];
    if ((size_t)len + 2 > size) return;

    const uint8_t *payload = data + 2;

    switch (cmd) {
        case CMD_COPY: cmd_copy(payload, len); break;
        case CMD_ECHO: cmd_echo(payload, len); break;
        case CMD_NOOP: break;
        default:       break;
    }
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    parse_message(data, size);
    return 0;
}

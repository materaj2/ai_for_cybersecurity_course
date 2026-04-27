/*
 * lab17_sample.c — RE practice target (v3.1)
 *
 * This program asks for a password and prints "Access granted!" on the right one.
 * Your job in Lab 17: REVERSE-ENGINEER the binary (without the source!) to find the password.
 *
 * Compile (instructor or student):
 *   gcc -O1 -no-pie lab17_sample.c -o lab17_sample
 *
 * Then in Claude Code:
 *   claude
 *   > I have a binary at lab17_sample. I don't have the source.
 *   > Use radare2 (r2) to disassemble main(). Show me the password check.
 *   > Once you find it, what's the password?
 *
 * Claude should run something like:
 *   r2 -A lab17_sample
 *   > pdf @ main           # disassemble main as pseudo-C
 *   > / "Access granted"   # search strings
 *   > axt @@ str.Access_granted   # find xrefs
 *
 * Real RE practice after this:
 *   - https://crackmes.one/         (graded difficulty 1-6)
 *   - https://microcorruption.com/  (browser-based, embedded RE)
 *   - https://beginners.re/         (Dennis Yurichev's free book)
 */

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

/*
 * Password check. The actual password is computed at runtime to make
 * naive `strings` not give it away — but a 5-minute r2 session reveals it.
 *
 * Spoiler-free — students should figure out: it's "h4ck_th3_pl4n3t"
 */
static int check_password(const char *input) {
    /*
     * XOR-encoded form of "h4ck_th3_pl4n3t" with key 0x66.
     * Verify with Python:
     *   ''.join(chr(b ^ 0x66) for b in [0x0E,0x52,0x05,0x0D,0x39,0x12,0x0E,0x55,
     *                                    0x39,0x16,0x0A,0x52,0x08,0x55,0x12])
     */
    static const unsigned char enc[] = {
        0x0E, 0x52, 0x05, 0x0D, 0x39, 0x12, 0x0E, 0x55,
        0x39, 0x16, 0x0A, 0x52, 0x08, 0x55, 0x12, 0x00,
        0x00, 0x00, 0x00, 0x00
    };
    /* XOR with constant 0x66 to recover the plaintext password */
    char real[20] = {0};
    for (int i = 0; i < 15; i++) {
        real[i] = enc[i] ^ 0x66;
    }
    return strcmp(input, real) == 0;
}

int main(int argc, char **argv) {
    char buf[64];

    printf("=== Lab 17 · RE practice target ===\n");
    printf("Enter the password to unlock: ");
    fflush(stdout);

    if (!fgets(buf, sizeof(buf), stdin)) {
        return 1;
    }
    /* trim newline */
    buf[strcspn(buf, "\n")] = 0;

    if (check_password(buf)) {
        printf("Access granted! Welcome to Lab 17.\n");
        return 0;
    }
    printf("Access denied. Try harder. (Hint: open me in radare2.)\n");
    return 1;
}

/*
 * DECOY STRINGS — these show up in `strings lab17_sample` but aren't the answer:
 */
const char *decoys[] = {
    "admin",
    "password123",
    "letmein",
    "DEBUG_MODE_ENABLED",
    "X-API-Key: sk-fake-decoy-1234567890abcdef",
};

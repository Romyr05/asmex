/*
 * Reference driver in C, used only by the per-part tests of the matcher
 * (make check-match, check-star, check-plus, check-question). It does what
 * asmex.asm must do (docs/TRD.md, section 4), so the matcher can be tested
 * before the assembly driver is finished.
 *
 * asm_main is "weak" (see ref_match.c): when a test links asmex.obj, the
 * assembly asm_main replaces this one (make check-driver).
 *
 * getchar() plays the part of asm_io's read_char: one byte per call, -1 (EOF)
 * at the end of input.
 */

#include <stdio.h>

#define FLAG_V 1   /* same flag bits as driver.c and asmex.asm */
#define FLAG_C 2
#define FLAG_N 4
#define FLAG_I 8

#define BUFSIZE 1024
#define NEWLINE 10

int __attribute__((cdecl)) match(char *re, char *text);

static char line[BUFSIZE];
static char lower[BUFSIZE];     /* -i: lowercase copy of line */

/* The match count; driver.c reads it for the exit status. Weak, like
   asm_main: when asmex.obj is linked, its global count is used instead. */
int count __asm__("count") __attribute__((weak));

/*
 * Reads one line into buf: keeps at most BUFSIZE-1 bytes, drops the rest up
 * to the newline (PRD FR6), stores a 0 after the last kept byte.
 * Returns the number of bytes read (kept or dropped); *at_eof is set when the
 * line ended at end of input instead of at a newline.
 */
static int read_line(char *buf, int *at_eof)
{
    int ch, n = 0, kept = 0;

    *at_eof = 0;
    for (;;) {
        ch = getchar();
        if (ch == NEWLINE)
            break;
        if (ch == EOF) {
            *at_eof = 1;
            break;
        }
        if (kept < BUFSIZE - 1)
            buf[kept++] = (char) ch;
        n++;
    }
    buf[kept] = '\0';
    return n;
}

/* Flags and pattern come from the command line (driver.c, which already
   lowercased the pattern for -i); stdin is the input. */
int __attribute__((weak, cdecl)) asm_main(int flags, char *pattern)
{
    int at_eof, n, i, selected, lineno = 0;
    char *text;

    for (;;) {
        n = read_line(line, &at_eof);
        if (at_eof && n == 0)           /* nothing left */
            break;
        lineno++;
        text = line;
        if (flags & FLAG_I) {           /* A-Z -> a-z only, as LC_ALL=C */
            for (i = 0; line[i] != '\0'; i++)
                lower[i] = (line[i] >= 'A' && line[i] <= 'Z')
                           ? line[i] - 'A' + 'a' : line[i];
            lower[i] = '\0';
            text = lower;
        }
        selected = match(pattern, text);
        if (flags & FLAG_V)
            selected = !selected;
        if (selected) {
            count++;
            if (!(flags & FLAG_C)) {
                if (flags & FLAG_N)
                    printf("%d:", lineno);
                printf("%s\n", line);
            }
        }
        if (at_eof)                     /* last line had no newline (FR7) */
            break;
    }
    printf("Matches: %d\n", count);
    return 0;
}

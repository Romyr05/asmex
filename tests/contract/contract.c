/*
 * cdecl contract test for the matcher routines (make check-contract).
 *
 * make check compares printed output only, so a routine that changes ebx,
 * esi, edi or ebp, or leaves the stack unbalanced, can still pass when its
 * caller happens not to rely on that register. This program calls each
 * assembly routine directly through shim.asm, which loads known values into
 * those registers first and reports any that changed (docs/TRD.md, sections
 * 5 and 8). It also checks that no routine writes into the pattern or text.
 *
 * Linked with the real match.obj, matchstar.obj, matchplus.obj and
 * matchquestion.obj (no C reference), so it tests the finished assembly.
 */

#include <stdio.h>
#include <string.h>

int __attribute__((cdecl)) contract_call(void *fn, int a, int b, int c);
extern int contract_result;

int __attribute__((cdecl)) match(char *re, char *text);
int __attribute__((cdecl)) matchhere(char *re, char *text);
int __attribute__((cdecl)) matchstar(int c, char *re, char *text);
int __attribute__((cdecl)) matchplus(int c, char *re, char *text);
int __attribute__((cdecl)) matchquestion(int c, char *re, char *text);

/* Inputs: include the empty pattern and empty text, and enough variety
   that every routine both matches and fails on some of them. */
static const char *patterns[] = {
    "", "cat", "ca*t", "a+b", "colou?r", "^the", "end$", "^a*$", ".*",
    "c.t", "^", "$", "x", "lo?k", "a*ab",
};
static const char *rests[] = {          /* re after c* / c+ / c? */
    "", "b", "t", "ab", "k$", ".*x", "$",
};
static const char *texts[] = {
    "", "cat", "the cat sat", "aaab", "b", "colour", "look", "the end",
    "xyz", "aaa",
};
static const int chars[] = { 'a', 'o', '.', 'z' };

#define N(arr) ((int) (sizeof(arr) / sizeof((arr)[0])))
#define BUF 64

static int calls, failures;
static int seen[5][2];          /* [routine][result]: both results must occur */

static const char *names[] = {
    "match", "matchhere", "matchstar", "matchplus", "matchquestion",
};

/* One checked call. c < 0 means a two-argument routine (re, text). */
static void check(int which, void *fn, int c, const char *re, const char *text)
{
    char rebuf[BUF], textbuf[BUF];
    int bad;

    strcpy(rebuf, re);          /* writable copies, compared afterwards */
    strcpy(textbuf, text);
    if (c < 0)
        bad = contract_call(fn, (int) rebuf, (int) textbuf, 0);
    else
        bad = contract_call(fn, c, (int) rebuf, (int) textbuf);
    calls++;
    seen[which][contract_result != 0] = 1;

    if (strcmp(rebuf, re) != 0)
        bad |= 32;
    if (strcmp(textbuf, text) != 0)
        bad |= 64;
    if (bad == 0)
        return;

    failures++;
    if (c < 0)
        printf("FAIL  %s(\"%s\", \"%s\"):", names[which], re, text);
    else
        printf("FAIL  %s('%c', \"%s\", \"%s\"):", names[which], c, re, text);
    if (bad & 1)  printf(" ebx changed");
    if (bad & 2)  printf(" esi changed");
    if (bad & 4)  printf(" edi changed");
    if (bad & 8)  printf(" ebp changed");
    if (bad & 16) printf(" stack unbalanced");
    if (bad & 32) printf(" wrote to the pattern");
    if (bad & 64) printf(" wrote to the text");
    printf("\n");
}

int main(void)
{
    void *two[] = { (void *) match, (void *) matchhere };
    void *three[] = { (void *) matchstar, (void *) matchplus,
                      (void *) matchquestion };
    int r, i, j, k;

    for (r = 0; r < 2; r++)
        for (i = 0; i < N(patterns); i++)
            for (j = 0; j < N(texts); j++)
                check(r, two[r], -1, patterns[i], texts[j]);

    for (r = 0; r < 3; r++)
        for (k = 0; k < N(chars); k++)
            for (i = 0; i < N(rests); i++)
                for (j = 0; j < N(texts); j++)
                    check(2 + r, three[r], chars[k], rests[i], texts[j]);

    for (r = 0; r < 5; r++)
        if (!seen[r][0] || !seen[r][1]) {
            printf("FAIL  %s never %s: the inputs do not cover both results\n",
                   names[r], seen[r][1] ? "failed to match" : "matched");
            failures++;
        }

    printf("\n");
    if (failures == 0) {
        printf("Contract: all %d calls kept cdecl.\n", calls);
        return 0;
    }
    printf("Contract: %d problem(s) in %d calls.\n", failures, calls);
    return 1;
}

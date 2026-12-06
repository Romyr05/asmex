/*
 * Reference matcher in C, used only by the per-part tests (make check-driver,
 * check-match, check-star, check-plus, check-question). The real program
 * (make, make check) never links this file.
 *
 * It is the C from the header comments of match.asm, matchstar.asm,
 * matchplus.asm and matchquestion.asm (Kernighan 2007, plus + and ?).
 *
 * Every function is "weak": a fallback the linker uses only when no other
 * object defines the same name. A test links this file together with ONE
 * .asm file; the routines in that .asm file are normal (strong) symbols, so
 * they replace their C versions here, and the rest of the matcher stays C.
 * Calls between these functions go through the linker too (a weak function
 * is never inlined), so C match() really calls your assembly matchhere.
 */

#define WEAK __attribute__((weak, cdecl))

int WEAK matchhere(char *re, char *text);
int WEAK matchstar(int c, char *re, char *text);
int WEAK matchplus(int c, char *re, char *text);
int WEAK matchquestion(int c, char *re, char *text);

int WEAK match(char *re, char *text)
{
    if (re[0] == '^')
        return matchhere(re + 1, text);
    do {                        /* must look even if text is empty */
        if (matchhere(re, text))
            return 1;
    } while (*text++ != '\0');
    return 0;
}

int WEAK matchhere(char *re, char *text)
{
    if (re[0] == '\0')
        return 1;
    if (re[1] == '*')
        return matchstar(re[0], re + 2, text);
    if (re[1] == '+')
        return matchplus(re[0], re + 2, text);
    if (re[1] == '?')
        return matchquestion(re[0], re + 2, text);
    if (re[0] == '$' && re[1] == '\0')
        return *text == '\0';
    if (*text != '\0' && (re[0] == '.' || re[0] == *text))
        return matchhere(re + 1, text + 1);
    return 0;
}

int WEAK matchstar(int c, char *re, char *text)
{
    do {                        /* a * matches zero or more instances */
        if (matchhere(re, text))
            return 1;
    } while (*text != '\0' && (*text++ == c || c == '.'));
    return 0;
}

int WEAK matchplus(int c, char *re, char *text)
{
    if (*text != '\0' && (*text == c || c == '.'))
        return matchstar(c, re, text + 1);
    return 0;
}

int WEAK matchquestion(int c, char *re, char *text)
{
    if (*text != '\0' && (*text == c || c == '.') && matchhere(re, text + 1))
        return 1;
    return matchhere(re, text);
}

/*
 * asmex entry point:  asmex [-v] [-c] [-n] [-i] PATTERN [FILE]
 *
 * Only the command line is handled here; the program itself is asm_main in
 * asmex.asm. With a FILE, the file is reopened as standard input: asm_main
 * reads stdin through asm_io's read_char (getchar), so it reads the file
 * without any change. Without a FILE it reads stdin as given.
 *
 * Flags, as grep: each is its own argument or grouped (-nv), before the
 * pattern. "--" ends the flags, so a pattern can start with '-'.
 *
 * Exit status, as grep: 0 if at least one line was selected (counted),
 * 1 if none, 2 for a usage error or a FILE that cannot be opened.
 */

#include <ctype.h>
#include <errno.h>
#include <stdio.h>
#include <string.h>
#include "cdecl.h"

/* Flag bits passed to asm_main (same values as in asmex.asm). */
#define FLAG_V 1   /* -v: select the lines that do NOT match */
#define FLAG_C 2   /* -c: print only "Matches: N", no lines */
#define FLAG_N 4   /* -n: print "N:" (line number) before each line */
#define FLAG_I 8   /* -i: ignore case */

int PRE_CDECL asm_main( int flags, char *pattern ) POST_CDECL;

/* The match count, kept by asmex.asm (global count). asm_main itself always
   returns 0 (the course template's return block), so the exit status is
   decided here from the count. __asm__("count") names the symbol exactly,
   so Windows C does not look for _count. */
extern int count __asm__("count");

static int usage( void )
{
  fprintf(stderr, "usage: asmex [-v] [-c] [-n] [-i] PATTERN [FILE]\n");
  return 2;
}

int main( int argc, char *argv[] )
{
  int flags = 0;
  int i = 1;            /* next argument to look at */
  char *p;

  /* Flags: arguments that start with '-' and are more than just "-". */
  while (i < argc && argv[i][0] == '-' && argv[i][1] != '\0') {
    if (strcmp(argv[i], "--") == 0) {
      i++;
      break;
    }
    for (p = argv[i] + 1; *p != '\0'; p++) {
      switch (*p) {
      case 'v': flags |= FLAG_V; break;
      case 'c': flags |= FLAG_C; break;
      case 'n': flags |= FLAG_N; break;
      case 'i': flags |= FLAG_I; break;
      default:
        fprintf(stderr, "asmex: unknown option -%c\n", *p);
        return usage();
      }
    }
    i++;
  }

  /* What is left: PATTERN, or PATTERN FILE. */
  if (argc - i < 1 || argc - i > 2)
    return usage();
  if (argc - i == 2 && freopen(argv[i + 1], "r", stdin) == NULL) {
    fprintf(stderr, "asmex: %s: %s\n", argv[i + 1], strerror(errno));
    return 2;
  }

  /* -i: lowercase the pattern here; asmex.asm lowercases each line. */
  if (flags & FLAG_I)
    for (p = argv[i]; *p != '\0'; p++)
      *p = (char) tolower((unsigned char) *p);

  asm_main(flags, argv[i]);
  return count > 0 ? 0 : 1;
}

/*
 * asmex entry point:  asmex PATTERN [FILE]
 *
 * Only the command line is handled here; the program itself is asm_main in
 * asmex.asm. With a FILE, the file is reopened as standard input: asm_main
 * reads stdin through asm_io's read_char (getchar), so it reads the file
 * without any change. Without a FILE it reads stdin as given.
 *
 * Exit status, as grep: 0 if at least one line was printed (counted),
 * 1 if none, 2 for a usage error or a FILE that cannot be opened.
 */

#include <errno.h>
#include <stdio.h>
#include <string.h>
#include "cdecl.h"

int PRE_CDECL asm_main( char *pattern ) POST_CDECL;

/* The match count, kept by asmex.asm (global count). asm_main itself always
   returns 0 (the course template's return block), so the exit status is
   decided here from the count. __asm__("count") names the symbol exactly,
   so Windows C does not look for _count. */
extern int count __asm__("count");

int main( int argc, char *argv[] )
{
  if (argc < 2 || argc > 3) {
    fprintf(stderr, "usage: asmex PATTERN [FILE]\n");
    return 2;
  }
  if (argc == 3 && freopen(argv[2], "r", stdin) == NULL) {
    fprintf(stderr, "asmex: %s: %s\n", argv[2], strerror(errno));
    return 2;
  }

  asm_main(argv[1]);
  return count > 0 ? 0 : 1;
}

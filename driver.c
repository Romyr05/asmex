/*
 * asmex entry point:  asmex PATTERN [FILE]
 *
 * Only the command line is handled here; the program itself is asm_main in
 * asmex.asm. With a FILE, the file is reopened as standard input: asm_main
 * reads stdin through asm_io's read_char (getchar), so it reads the file
 * without any change. Without a FILE it reads stdin as given.
 *
 * Exit status: what asm_main returns (0), or 2 for a usage error or a FILE
 * that cannot be opened (as grep does).
 */

#include <errno.h>
#include <stdio.h>
#include <string.h>
#include "cdecl.h"

int PRE_CDECL asm_main( char *pattern ) POST_CDECL;

int main( int argc, char *argv[] )
{
  int ret_status;

  if (argc < 2 || argc > 3) {
    fprintf(stderr, "usage: asmex PATTERN [FILE]\n");
    return 2;
  }
  if (argc == 3 && freopen(argv[2], "r", stdin) == NULL) {
    fprintf(stderr, "asmex: %s: %s\n", argv[2], strerror(errno));
    return 2;
  }

  ret_status = asm_main(argv[1]);
  return ret_status;
}

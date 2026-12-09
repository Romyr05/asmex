# asmex

A small grep-like program in 32-bit x86 assembly (NASM) for Linux, built for CMSC 131 (Section 1). Like grep, it takes a pattern and a file (or standard input), prints every line that matches, then `Matches: N`. It has the flags `-v`, `-c`, `-n` and `-i`.

Patterns support literals, `.`, `*`, `+`, `?`, `^`, `$`. The matcher is a recursive design based on Kernighan (2007), extended with `+` and `?`.

**Members:** John Romyr Lopez, Frederick Renz Banas, EJ Mayor Tolentino, Jared Chua, Andrian Lloyd Maagma

## Quick start

```bash
make                    # build ./asmex
make check              # run the tests
make check-star         # test only your part, e.g. matchstar.asm (see below)
./asmex 'ca*t' tests/inputs/sample.txt
./asmex -nv 'ca*t' tests/inputs/sample.txt
```

Usage: `./asmex [-v] [-c] [-n] [-i] PATTERN [FILE]`. Quote the pattern (`'ca*t'`), so the shell does not expand `*`, `?` or `$` in it. See the [user guide](docs/USER_GUIDE.md).

## Layout

```text
asmex.asm          driver and output (asm_main): read lines, call match, print
match.asm          matcher: match, matchhere
matchstar.asm      matcher: matchstar (*)
matchplus.asm      matcher: matchplus (+), asmex extension
matchquestion.asm  matcher: matchquestion (?), asmex extension
asm_io.asm/.inc    Carter's I/O library, CMSC 131 copy, read_char echo removed
driver.c, cdecl.h  C main(): reads the flags, pattern and FILE, calls asm_main
Makefile           make / make run / make check / make check-<part> / make clean
run_tests.sh       tests: asmex vs stored expected outputs (--update regenerates them from grep -E)
tests/patterns.txt one pattern per line (line 16 is the empty pattern)
tests/inputs/      input files
tests/expected/    <input>.<NN>[.<flags>].expected: expected output of pattern NN on that input
tests/ref/         C reference driver and matcher, used only by make check-<part>
tests/contract/    cdecl contract test (make check-contract)
docs/              proposal PDF, PRD, TRD, user guide
.github/workflows/ CI: expected outputs still match grep -E, make check passes
```

## Testing one part on its own

Each part can be checked without waiting for the others. `make check-<part>` builds a test program with your `.asm` file plus a C reference for everything else, then runs the same cases as `make check`.

| Command | Tests | Routines |
|---|---|---|
| `make check-driver` | `asmex.asm` | `asm_main` (driver and output) |
| `make check-match` | `match.asm` | `match`, `matchhere` |
| `make check-star` | `matchstar.asm` | `matchstar` |
| `make check-plus` | `matchplus.asm` | `matchplus` |
| `make check-question` | `matchquestion.asm` | `matchquestion` |
| `make check-ref` | nothing (all C) | sanity check of the reference: always passes |
| `make check-contract` | all matcher `.asm` files | the cdecl rules: preserved `ebx`/`esi`/`edi`/`ebp`, balanced stack (also run by `make check`) |

Your part is done when its target passes every case. `make check` (everything in assembly) is the final test. The per-part targets need Linux/WSL. See TRD section 8 for how they work.

## Docs

- [docs/PRD.md](docs/PRD.md): what asmex must do (requirements, acceptance criteria)
- [docs/TRD.md](docs/TRD.md): how it is built (flow, function contracts, algorithm, tests, ownership)
- [docs/USER_GUIDE.md](docs/USER_GUIDE.md): how to build and use it
- `docs/CMSC131 SP-2.pdf`: the approved proposal (source of truth)

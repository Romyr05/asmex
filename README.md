# asmex

A small grep-like program in 32-bit x86 assembly (NASM) for Linux, built for CMSC 131 (Section 1). It reads a pattern and then lines of text from standard input. It prints every line that matches, then `Matches: N`.

Patterns support literals, `.`, `*`, `+`, `?`, `^`, `$`. The matcher is a recursive design based on Kernighan (2007), extended with `+` and `?`.

**Members:** John Romyr Lopez, Frederick Renz Banas, EJ Mayor Tolentino, Jared Chua, Andrian Lloyd Maagma

## Quick start

```bash
make                    # build ./asmex
make check              # run the tests (all cases fail until the stubs are filled in)
printf 'ca*t\nthe cat\ndog\n' | ./asmex
```

## Layout

```text
asmex.asm          driver and output (asm_main): read lines, call match, print   [stub]
match.asm          matcher: match, matchhere, matchstar, matchplus, matchquestion [stub]
asm_io.asm/.inc    Carter's I/O library, CMSC 131 copy, read_char echo removed
driver.c, cdecl.h  C main() that calls asm_main
Makefile           make / make run / make check / make clean
run_tests.sh       tests: asmex vs stored expected outputs (--update regenerates them from grep -E)
tests/patterns.txt one pattern per line (line 16 is the empty pattern)
tests/inputs/      input files
tests/expected/    <input>.<NN>.expected: expected output of pattern NN on that input
docs/              proposal PDF, PRD, TRD, user guide
```

## Docs

- [docs/PRD.md](docs/PRD.md): what asmex must do (requirements, acceptance criteria)
- [docs/TRD.md](docs/TRD.md): how it is built (flow, function contracts, algorithm, tests, ownership)
- [docs/USER_GUIDE.md](docs/USER_GUIDE.md): how to build and use it
- `docs/CMSC131 SP-2.pdf`: the approved proposal (source of truth)

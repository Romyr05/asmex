# asmex: Technical Requirements Document (TRD)

Companion to the PRD. The PRD says *what* asmex does; this document says *how* it is built.

## 1. Toolchain and build

| Item | Choice |
|---|---|
| Assembler | NASM, `-f elf32 -d ELF_TYPE` on Linux/WSL (`-f win32` on Windows, bonus goal) |
| Compiler / linker | GCC, `-m32`; link with `-no-pie` on Linux |
| I/O library | Carter's asm_io (CMSC 131 block 8 copy, with one change; see section 2) |
| Entry point | `driver.c` `main()` calls `asm_main` in `asmex.asm` |
| Build | `make` builds `asmex`; `make check` runs the tests; `make clean` removes build output |

Build graph:

```
asmex.asm  --nasm-->  asmex.obj  \
match.asm  --nasm-->  match.obj   \
asm_io.asm --nasm-->  asm_io.obj  ---gcc -m32 -no-pie--> asmex
driver.c   --gcc --> driver.o    /
```

The file layout is in the README.

## 2. asm_io change

The course copy of `read_char` echoes every byte it reads back to stdout whenever stdin is **not** a terminal, that is, when input is piped or redirected from a file. The course added it so that `make check` output looks like a typed run.

For asmex this breaks FR3 and the tests: `printf 'cat\n' | cat - tests/inputs/sample.txt | ./asmex` would print all of `sample.txt` mixed in with the matching lines. Our copy deletes only that echo block from `read_char` (about 15 lines between `mov [ebp-4], eax` and `popf`) and leaves a comment explaining why. Nothing else in asm_io changes:
- typed (terminal) runs behave the same as before;
- the `.note.GNU-stack` fix stays, so builds have no linker warnings;
- `read_int` keeps its echo, since asmex never calls it.

It was checked by linking a small program that only calls `read_char` until EOF against both copies. With input from a file, the course copy prints the file, and ours prints nothing.

## 3. Data layout (`asmex.asm`)

| Label | Section | Size | Contents |
|---|---|---|---|
| `pattern` | `.bss` | 1024 bytes | Pattern line, 0-terminated, newline removed |
| `line` | `.bss` | 1024 bytes | Current input line, 0-terminated, newline removed |
| `count` | `.bss` | 4 bytes (dword) | Number of matching lines |
| `matches_msg` | `.data` | 10 bytes | `"Matches: "`, 0-terminated |

`BUFSIZE` = 1024, so at most 1023 characters are kept per line (FR6). Extra characters are still read, up to the newline, but thrown away. That way the next line starts in the right place.

## 4. Program flow

```
asm_main
  read_line(pattern)                  ; pattern = first line
  if EOF before any byte -> print "Matches: 0", return
  loop:
     read_line(line)
     if EOF and no bytes on this line -> leave loop
     if match(pattern, line) != 0:
          print_string line ; print_nl
          count = count + 1
     if this line ended at EOF -> leave loop   ; last line had no newline
     jump loop
  print_string "Matches: " ; print_int count ; print_nl
  return 0
```

How a line is read: call `read_char` repeatedly. It returns the byte in `eax`, or **-1** at end of input.
- `10` (newline) ends the line.
- `-1` ends the line *and* the input.
- Any other byte is stored if there is room (fewer than 1023 stored so far).

A 0 byte is stored after the last kept character. One helper routine can serve both the pattern and the text lines.

## 5. Function contracts (`match.asm`)

Every routine uses **cdecl**, as in class:

- arguments are pushed right to left: `[ebp+8]` is the first, `[ebp+12]` the second, `[ebp+16]` the third;
- the result is in `eax`: 1 = match, 0 = no match;
- the routine preserves `ebx`, `esi`, `edi`, `ebp` and may change `eax`, `ecx`, `edx`;
- the caller removes the arguments with `add esp, 4*n`.

| Routine | C signature | Meaning |
|---|---|---|
| `match` | `int match(char *re, char *text)` | re matches anywhere in text |
| `matchhere` | `int matchhere(char *re, char *text)` | re matches at the start of text |
| `matchstar` | `int matchstar(int c, char *re, char *text)` | `c*` then re, at the start of text |
| `matchplus` | `int matchplus(int c, char *re, char *text)` | `c+` then re (asmex extension) |
| `matchquestion` | `int matchquestion(int c, char *re, char *text)` | `c?` then re (asmex extension) |

`c == '.'` means "any character" in the last three. Every call builds its own stack frame (`enter`/`leave`), so the arguments of one recursive call never overwrite another's. This is the recursion and stack part of the course.

## 6. Algorithm

Kernighan's recursive matcher (2007), extended with `matchplus` (one `c`, then the same as `matchstar`) and `matchquestion` (try with one `c`, then without). The C for all five routines is in the header comments of `match.asm`, including where the `+` and `?` checks go in `matchhere`. Translate it from there.

The design was checked by writing it in C, outside the repository, and running `run_tests.sh` against it: all 102 cases passed. A correct translation into assembly should pass as well.

Recursion depth grows by about one frame per matched character, so a 1023-character line uses at most around 1000 frames. That fits easily in the default stack.

## 7. Known differences from `grep -E`

asmex follows Kernighan's rules. It agrees with `grep -E` on well-formed patterns: each `*`, `+`, `?` follows a character or `.`, `^` is only first, and `$` is only last. On other patterns it differs. The differences below were measured against GNU grep 3.11:

| Pattern | GNU `grep -E` | asmex (Kernighan) |
|---|---|---|
| `a$b` (`$` not last) | `$` is an anchor, so it matches nothing | `$` is a literal: matches the text `a$b` |
| `x^y` (`^` not first) | `^` is an anchor, so it matches nothing | `^` is a literal: matches the text `x^y` |
| `*a`, `+b`, `?b` (leading quantifier) | Warns and ignores the quantifier | The quantifier is a literal: matches `*a`, `+b`, `?b` |
| `a**`, `a+?` (stacked quantifiers) | Combines them (`a**` = `a*`) | The second quantifier is a literal character |

The test patterns in `tests/patterns.txt` avoid these cases.

## 8. Test strategy

- **Cases:** one case = one pattern (line NN of `tests/patterns.txt`) on one file in `tests/inputs/`. 17 patterns × 6 inputs = 102 cases.
- **Expected outputs** are stored in `tests/expected/<input>.<NN>.expected`. For example, `sample.03.expected` is pattern 3 (`cat$`) on `sample.txt`.
- **How they were made:** `./run_tests.sh --update` generates them from GNU grep:
  - `cut -b1-1023 file | LC_ALL=C grep -E -- "$pat"` followed by `Matches: ` and the same count with `grep -cE`;
  - the `cut` applies FR6 (truncation) *before* grep, so grep's answer is exactly what asmex must print, even for over-long lines.
- **Actual output:** the pattern line followed by the file, piped into `./asmex`. asmex must exit with status 0, and its output must equal the stored file.
- **Inputs:**
  - `sample`, `longlines`, `notrailing` (no final newline, FR7) and `empty` (no lines, FR9), from our CMSC 131 lab 3 corpus;
  - `regex`: lines for `+`, `?`, `*`, `.`, and an empty line;
  - `toolong`: lines of 1023 and 1103 bytes, for FR6.
- **Special patterns:**
  - pattern 16 is the empty pattern (FR8). It is a blank line in the middle of `patterns.txt`; keep it there.
  - pattern 17 (`x$`) matches the second `toolong` line only after truncation.
  - A version without truncation fails exactly the 7 `toolong` cases.
- **Running:** `make check`, or `VERBOSE=1 ./run_tests.sh` to see a diff for each failure.
- **Adding a case:**
  1. Edit `tests/patterns.txt` or add a file to `tests/inputs/`.
  2. Run `./run_tests.sh --update`.
  3. Read the new expected files before committing.

  Use only patterns outside "Known differences from `grep -E`".
- **Starting state:** with the stubs, all 102 cases fail. Week 1 work (driver, literals, `.`, `*`, `^`, `$`) turns most of them green; `+` and `?` finish the rest.

## 9. Ownership

| Part | Files | Owner |
|---|---|---|
| Driver and I/O | `asmex.asm` | TBD |
| Matcher core | `match.asm`: `match`, `matchhere`, `matchstar` | TBD |
| Extensions | `match.asm`: `matchplus`, `matchquestion` | TBD |
| Tests | `run_tests.sh`, `tests/` | TBD |
| Docs and slides | `docs/USER_GUIDE.md`, presentation | TBD |

## 10. Known issues

To be filled in by the team during Week 2.

-

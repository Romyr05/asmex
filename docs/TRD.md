# asmex: Technical Requirements Document (TRD)

Companion to the PRD. The PRD says *what* asmex does; this document says *how* it is built.

## 1. Toolchain and build

| Item | Choice |
|---|---|
| Assembler | NASM, `-f elf32 -d ELF_TYPE` on Linux/WSL (`-f win32` on Windows, bonus goal) |
| Compiler / linker | GCC, `-m32`; link with `-no-pie` on Linux |
| I/O library | Carter's asm_io (CMSC 131 block 8 copy, with one change; see section 2) |
| Entry point | `driver.c` `main()` reads the command line, then calls `asm_main(flags, pattern)` in `asmex.asm` (section 4) |
| Build | `make` builds `asmex`; `make check` runs the tests; `make check-<part>` tests one part (section 8); `make clean` removes build output |

Build graph:

```
asmex.asm         --nasm-->  asmex.obj          \
match.asm         --nasm-->  match.obj           \
matchstar.asm     --nasm-->  matchstar.obj        \
matchplus.asm     --nasm-->  matchplus.obj         ---gcc -m32 -no-pie--> asmex
matchquestion.asm --nasm-->  matchquestion.obj    /
asm_io.asm        --nasm-->  asm_io.obj          /
driver.c          --gcc -->  driver.o           /
```

The file layout is in the README.

## 2. asm_io change

The course copy of `read_char` echoes every byte it reads back to stdout whenever stdin is **not** a terminal, that is, when input is piped or redirected from a file. The course added it so that `make check` output looks like a typed run.

For asmex this breaks FR3 and the tests: `./asmex cat tests/inputs/sample.txt` reads the file as standard input (section 4), so it would print all of `sample.txt` mixed in with the matching lines. Our copy deletes only that echo block from `read_char` (about 15 lines between `mov [ebp-4], eax` and `popf`) and leaves a comment explaining why. Nothing else in asm_io changes:
- typed (terminal) runs behave the same as before;
- the `.note.GNU-stack` fix stays, so builds have no linker warnings;
- `read_int` keeps its echo, since asmex never calls it.

It was checked by linking a small program that only calls `read_char` until EOF against both copies. With input from a file, the course copy prints the file, and ours prints nothing.

## 3. Data layout (`asmex.asm`)

| Label | Section | Size | Contents |
|---|---|---|---|
| `flags` | `.bss` | 4 bytes (dword) | Flag bits from `asm_main`'s 1st argument: `-v`=1, `-c`=2, `-n`=4, `-i`=8 (same values in `driver.c`) |
| `pattern` | `.bss` | 4 bytes (dword) | Address of the pattern (`asm_main`'s 2nd argument, a command-line string) |
| `line` | `.bss` | 1024 bytes | Current input line, 0-terminated, newline removed |
| `lower` | `.bss` | 1024 bytes | `-i` only: lowercase copy of `line`, the text `match` sees |
| `lineno` | `.bss` | 4 bytes (dword) | Number of the current line, from 1 (`-n`) |
| `count` | `.bss` | 4 bytes (dword) | Number of selected lines. `global`: `driver.c` reads it for the exit status |
| `matches_msg` | `.data` | 10 bytes | `"Matches: "`, 0-terminated |

`BUFSIZE` = 1024, so at most 1023 characters are kept per line (FR6). Extra characters are still read, up to the newline, but thrown away. That way the next line starts in the right place.

## 4. Program flow

`driver.c` (C, command line only):

```
main(argc, argv)
  flags: each argument that starts with '-' (and is not just "-"), before
         the pattern; letters v c n i, alone or grouped; "--" ends them
         unknown letter -> usage line on stderr, exit 2
  left: PATTERN [FILE], else usage line, exit 2
  FILE given -> freopen(FILE, "r", stdin); cannot open -> message, exit 2
  -i -> lowercase PATTERN (tolower, C locale: A-Z only)
  asm_main(flags, PATTERN)
  exit 0 if count > 0 else 1           ; count is asmex.asm's global count
```

`freopen` reopens the file *as* standard input. asm_io's `read_char` reads with `getchar`, so `asm_main` reads the file without knowing it is one. `asm_main` always returns 0 (the course template's return block is left as it is), so `driver.c` decides the exit status from `count`. It declares `extern int count __asm__("count")`: the `__asm__` label is the exact linker name, so a Windows build does not look for `_count`.

`asm_main` (`asmex.asm`):

```
asm_main(flags, pattern)
  loop:
     read_line(line)
     if EOF and no bytes on this line -> leave loop
     lineno = lineno + 1
     text = line, or with -i: lowercase(lower, line), text = lower
     selected = match(pattern, text)
     with -v: selected = selected xor 1
     if selected:
          count = count + 1
          unless -c:
              with -n: print_int lineno ; print_char ':'
              print_string line ; print_nl     ; always the original line
     if this line ended at EOF -> leave loop   ; last line had no newline
     jump loop
  print_string "Matches: " ; print_int count ; print_nl
  return 0
```

`lowercase(dst, src)` copies `src` to `dst`, turning `A`-`Z` into `a`-`z` and copying every other byte as it is. That is what `grep -i` does with `LC_ALL=C`, so the tests can compare. The matcher files do not change for any flag.

How a line is read: call `read_char` repeatedly. It returns the byte in `eax`, or **-1** at end of input.
- `10` (newline) ends the line.
- `-1` ends the line *and* the input.
- Any other byte is stored if there is room (fewer than 1023 stored so far).

A 0 byte is stored after the last kept character. One helper routine can serve both the pattern and the text lines.

## 5. Function contracts (matcher files)

Every routine uses **cdecl**, as in class:

- arguments are pushed right to left: `[ebp+8]` is the first, `[ebp+12]` the second, `[ebp+16]` the third;
- the result is in `eax`: 1 = match, 0 = no match;
- the routine preserves `ebx`, `esi`, `edi`, `ebp` and may change `eax`, `ecx`, `edx`;
- the caller removes the arguments with `add esp, 4*n`.

| Routine | File | C signature | Meaning |
|---|---|---|---|
| `match` | `match.asm` | `int match(char *re, char *text)` | re matches anywhere in text |
| `matchhere` | `match.asm` | `int matchhere(char *re, char *text)` | re matches at the start of text |
| `matchstar` | `matchstar.asm` | `int matchstar(int c, char *re, char *text)` | `c*` then re, at the start of text |
| `matchplus` | `matchplus.asm` | `int matchplus(int c, char *re, char *text)` | `c+` then re (asmex extension) |
| `matchquestion` | `matchquestion.asm` | `int matchquestion(int c, char *re, char *text)` | `c?` then re (asmex extension) |

Each file declares the routines it calls from the other files with `extern`. The split is what makes the per-part tests possible (section 8): NASM fixes a call to a routine in the *same* file when it assembles the file, but leaves a call to an `extern` routine for the linker to fill in, so the linker can point it at the assembly version or at the C reference.

`c == '.'` means "any character" in the last three. Every call builds its own stack frame (`enter`/`leave`), so the arguments of one recursive call never overwrite another's. This is the recursion and stack part of the course.

## 6. Algorithm

Kernighan's recursive matcher (2007), extended with `matchplus` (one `c`, then the same as `matchstar`) and `matchquestion` (try with one `c`, then without). The C for each routine is in its header comment (in `match.asm`, `matchstar.asm`, `matchplus.asm`, `matchquestion.asm`), including where the `+` and `?` checks go in `matchhere`. Translate it from there.

The design is checked by the same C, kept in `tests/ref/ref_match.c`: `make check-ref` runs it on every test case, and it passes all of them. A correct translation into assembly should pass as well.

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

- **Cases:** one case = one pattern (line NN of `tests/patterns.txt`) on one file in `tests/inputs/` with one flag set. The 16 flag sets are every combination of `-c`, `-i`, `-n`, `-v`, including none.
  - Every pattern runs with no flags on every input: 38 × 7 = 266 cases. These test the matcher.
  - The other 15 flag sets run on every input with six patterns only (`flagpats` in `run_tests.sh`): 15 × 7 × 6 = 630 cases. The flags change only `asmex.asm`'s loop, not the matcher, so running all 38 patterns with every flag set repeated the same test (it was 4256 cases). The six cover what the flags depend on: `cat` (1: some lines match, some do not), `.*` (7: every line), `^$` (9: only empty lines), `^T` (15) and `Cat` (35) for `-i`, and the empty pattern (16). All 7 inputs stay, since `-n` and the count depend on the input (empty file, no final newline, long lines).
  - Checked: three deliberate flag bugs in `asmex.asm` (`-i` printing the lowercase copy, `-c` printing lines, `-n` counting only selected lines) each fail 36 to 190 of these cases.
  - Plus 45 command-line cases (below): 941 in all.
- **Expected outputs** are stored in `tests/expected/<input>.<NN>.expected` (no flags) or `tests/expected/<input>.<NN>.<flags>.expected`, letters in the order `c i n v`. For example, `sample.03.expected` is pattern 3 (`cat$`) on `sample.txt`, and `sample.01.nv.expected` is pattern 1 (`cat`) with `-nv`. If `patterns.txt` is reordered, update `flagpats` to keep the same six patterns.
- **How they were made:** `./run_tests.sh --update` generates them from GNU grep:
  - `cut -b1-1023 file | LC_ALL=C grep -E [-i] [-v] [-n] -- "$pat"`, then `Matches: ` and the number of lines grep selects (the same command without `-n`, counted with `wc -l`). With `-c`, only the `Matches:` line;
  - the count uses `wc -l`, not `grep -c`: GNU grep 3.11 prints no count at all for `grep -c -v` with the empty pattern (it should print 0);
  - the `cut` applies FR6 (truncation) *before* grep, so grep's answer is exactly what asmex must print, even for over-long lines.
- **Actual output:** `./asmex [-flags] PATTERN FILE`, the flags grouped (`-cinv`), with standard input from `/dev/null`. Its output must equal the stored file, and its exit status must be what grep's would be (FR10): 0 if the stored `Matches:` count is above 0, else 1. So a crash cannot pass.
- **Command-line cases** (FR5, FR10, FR11): no arguments, too many arguments, an unknown flag, flags but no pattern, and a FILE that cannot be opened must exit 2 and print nothing on standard output; `-n -v -i` as separate arguments must equal `-inv`; `-- -x` must treat `-x` as the pattern; and every pattern runs once more on `sample.txt` given on standard input (no FILE), which must print the same as with FILE. Every run that must not read standard input gets `< /dev/null`, so a program that reads it anyway fails instead of waiting for the terminal.
- **Inputs:**
  - `sample`, `longlines`, `notrailing` (no final newline, FR7) and `empty` (no lines, FR9), from our CMSC 131 lab 3 corpus;
  - `regex`: lines for `+`, `?`, `*`, `.`, and an empty line;
  - `toolong`: lines of 1023 and 1103 bytes, for FR6;
  - `edge`: repeated characters for backtracking (`aaab`, `abab`), text that contains pattern characters (`a$b`, `x^y`, `*a`, `a+b`, `what?`, `a.b`), upper and lower case, two empty lines, and a tab.
- **Special patterns:**
  - pattern 16 is the empty pattern (FR8). It is a blank line in the middle of `patterns.txt`; keep it there.
  - pattern 17 (`x$`) matches the second `toolong` line only after truncation.
  - patterns 18–20 (`.+`, `^.?b`, `^a?b`) check `+` and `?` after `.`, and `?` at a fixed start. Without them, a `matchplus` or `matchquestion` that forgets the `c == '.'` case passed every other case.
  - patterns 21–38 were added after the parts were integrated. They cover whole-line forms (`^.*$`, `^.+$`, `^.$`, `^a*$`), backtracking when the quantified character also follows it (`^a?ab`, `a*ab`, `a+ab`), the three quantifiers side by side (`lo*k`, `lo+k`, `lo?k`), an anchor as the whole pattern (`^`, `$`), a literal space (`o w`), case (`Cat`), and `.` against a literal dot in the text (`a.b`).
  - A version without truncation fails exactly 8 `toolong` cases among patterns 1–20 (patterns 1, 3, 5, 6, 7, 16, 17, 18).
- **Running:** `make check`, or `VERBOSE=1 ./run_tests.sh` to see a diff for each failure. A full run takes about 10 seconds. `BIN=./other ./run_tests.sh` tests a different program than `./asmex`.
- **Per-part tests:** `make check-driver`, `check-match`, `check-star`, `check-plus`, `check-question` each build a test program from **one** `.asm` file plus the C reference in `tests/ref/` (`ref_match.c`: all five matcher routines; `ref_driver.c`: `asm_main`, following section 4), then run every case on it. So each part can be finished and checked before the others exist.
  - The C functions are marked `__attribute__((weak))`: a weak symbol is a fallback the linker uses only when no object file defines the same name. The routines in the `.asm` file are normal (strong) symbols, so they replace their C versions, and the rest stays C. Calls between the C functions also go through the linker, so the C `match` really calls your assembly `matchhere`.
  - `ref_driver.c` follows section 4: `asm_main(flags, pattern)` with the same flags, and a weak `count` for `driver.c`.
  - `make check-ref` links no `.asm` part at all; it must always pass. If it fails, the reference or the test data is wrong, not your code.
  - Limits: a C caller may not notice a routine that changes `ebx`, `esi` or `edi` without restoring them; the contract test below catches that. Only `make check` (everything in assembly) is the final proof. The per-part targets are for Linux/WSL; weak symbols are not reliable in a native Windows build.
- **Contract test:** `make check-contract` checks the cdecl rules of section 5 directly, which the output tests cannot: a routine that changes `ebx` without restoring it still prints the right lines whenever its caller does not use `ebx` afterwards. (Measured: a `matchstar` that sets `ebx` passes all output cases and fails this test.)
  - `tests/contract/shim.asm` has one routine, `contract_call(fn, a, b, c)`. It loads fixed values (sentinels) into `ebx`, `esi`, `edi` and `ebp`, calls `fn(a, b, c)`, then reports which of them changed and whether `esp` came back to where it was. It is in assembly because C cannot choose register values before a call.
  - `tests/contract/contract.c` calls `match`, `matchhere`, `matchstar`, `matchplus` and `matchquestion` through the shim on a fixed set of patterns, texts and characters (empty pattern and empty text included, 1140 calls). It also checks that no routine writes to the pattern or the text, and that every routine both matches and fails at least once, so the inputs really exercise it.
  - It links the real assembly matcher, never the C reference. Only the outermost call is checked; a violation in a nested recursive call shows up when it reaches the outer one.
  - `make check` runs it after `run_tests.sh` on Linux/WSL. It calls the routines by their Linux (ELF) names, so it does not run on native Windows.
- **Adding a case:**
  1. Edit `tests/patterns.txt` or add a file to `tests/inputs/`.
  2. Run `./run_tests.sh --update`.
  3. Read the new expected files before committing.

  Use only patterns outside "Known differences from `grep -E`".
- **CI:** `.github/workflows/check.yml` runs on GitHub Actions on every push to `main` and every pull request.
  - It runs `./run_tests.sh --update` on Ubuntu with GNU grep and fails if `git status --porcelain tests/expected` shows any change. So a PR that edits `tests/patterns.txt` or `tests/inputs/` without regenerating the expected files fails, with a message to run `./run_tests.sh --update` and commit the result. The expected files stay stored in the repo (reproducible, no grep needed to run the tests); CI only checks they are current.
  - It then installs NASM and 32-bit GCC and runs `make check` (output tests and contract test) and every `make check-<part>`.
- **Stale files:** a run also fails when `tests/expected/` contains a file that no current case uses, for example after removing a pattern or an input. `./run_tests.sh --update` rewrites the directory to match the current cases, so it is the way to clear them.
- **Starting state:** every part began as a stub that failed all cases. A per-part target fails only the cases that use its routine, since the C reference handles everything else, so each part could be finished and checked on its own.

## 9. Ownership

| Part | Files | Owner |
|---|---|---|
| Driver and I/O | `asmex.asm` | John Romyr Lopez |
| Matcher core | `match.asm` (`match`, `matchhere`) | Andrian Lloyd Maagma |
| Matcher core | `matchstar.asm` (`matchstar`) | Jared Chua |
| Extensions | `matchplus.asm` (`matchplus`) | Renz Banas |
| Extensions | `matchquestion.asm` (`matchquestion`) | EJ Mayor Tolentino |
| Tests | `run_tests.sh`, `tests/` | Renz Banas |
| Docs | `docs/USER_GUIDE.md` | Renz Banas |

## 10. Known issues

- (none)

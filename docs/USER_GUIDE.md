# asmex User Guide

asmex prints the lines of its input that match a simple pattern, then prints how many lines matched.

## Build

You need NASM, GCC with 32-bit support, and make (the CMSC 131 setup). On Windows, use WSL.

```bash
make            # builds ./asmex
make check      # runs the tests
make clean      # removes build output
```

## Run

```
./asmex [-v] [-c] [-n] [-i] PATTERN [FILE]
```

asmex searches FILE for lines that match PATTERN, prints them, then prints `Matches: N`.

```
$ ./asmex 'ca*t' tests/inputs/sample.txt
the cat sat
concatenate
cat
Matches: 3
```

**Quote the pattern** with single quotes. The shell reads the command line before asmex does: unquoted, `*` and `?` are replaced by matching file names, `$` starts a variable, and a space splits the pattern in two. Inside `'...'` the shell changes nothing. A plain word like `cat` works without quotes.

**Without FILE**, asmex reads standard input:

```bash
./asmex 'ca*t' < tests/inputs/sample.txt        # redirect a file
printf 'cat\ndog\n' | ./asmex 'ca*t'             # pipe
./asmex 'ca*t'                                   # type lines, Ctrl-D to finish
```

When you type lines, each matching line appears twice: once as you typed it (the terminal's echo), and once right after it as asmex's output.

**Flags** go before the pattern, each on its own (`-n -v`) or grouped (`-nv`):

| Flag | Effect | Example on `sample.txt` |
|---|---|---|
| `-v` | print the lines that do **not** match | `./asmex -v 'ca*t'` → `The Cat Ran`, `dog`, `Matches: 2` |
| `-c` | print only the count | `./asmex -c 'ca*t'` → `Matches: 3` |
| `-n` | put the line number before each line | `./asmex -n 'ca*t'` → `1:the cat sat`, `3:concatenate`, `5:cat`, `Matches: 3` |
| `-i` | ignore upper/lower case | `./asmex -i 'ca*t'` → also `The Cat Ran`, `Matches: 4` |

With `-v`, `Matches: N` counts the lines printed (the ones that do not match). `-c` wins over `-n`. To search for a pattern that starts with `-`, put `--` first: `./asmex -- '-x' file`.

**Exit status** (`echo $?` after a run), as grep: `0` if at least one line was printed (counted, with `-c`), `1` if none, `2` for a mistake on the command line or a FILE that cannot be opened. In the last case asmex prints a usage line or an error message, for example:

```
$ ./asmex
usage: asmex [-v] [-c] [-n] [-i] PATTERN [FILE]
$ ./asmex cat nosuch.txt
asmex: nosuch.txt: No such file or directory
```

`make run PATTERN='ca*t'` builds asmex and runs it on typed lines.

## Pattern syntax

| Element | Meaning | Example | Matches |
|---|---|---|---|
| any other character | itself | `cat` | `concatenate` |
| `.` | any one character | `c.t` | `cat`, `cut` |
| `*` | zero or more of the previous element | `ca*t` | `ct`, `cat`, `caaat` |
| `+` | one or more of the previous element | `a+b` | `ab`, `aab` |
| `?` | zero or one of the previous element | `colou?r` | `color`, `colour` |
| `^` | start of the line (first character of the pattern only) | `^The` | `The end` |
| `$` | end of the line (last character of the pattern only) | `end$` | `The end` |

An empty pattern matches every line.

## Limitations

- Lines longer than 1023 characters are cut off at 1023 characters before matching and printing.
- Not supported: flags other than `-v`, `-c`, `-n`, `-i`; more than one FILE; `[abc]`, `(ab)`, `a|b`, `\` escapes; and Unicode. `-i` folds only `A`-`Z`.
- `^` that is not first and `$` that is not last are treated as plain characters. So is a `*`, `+`, or `?` with nothing before it. `grep -E` treats these differently.

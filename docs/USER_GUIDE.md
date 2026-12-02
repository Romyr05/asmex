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

The **first line** of input is the pattern. Every line after it is searched. There are three ways to give input.

**1. Type it.** Type the pattern, press Enter, then type lines. Press **Ctrl-D** on an empty line to finish.

```
$ ./asmex
ca*t
the cat sat
the cat sat
a dog
ct scan
ct scan
^D
Matches: 2
```

Each matching line appears twice: once as you typed it (the terminal's echo), and once right after it as asmex's output. Lines that don't match appear once.

**2. Pipe it.** Put the pattern in front of a file:

```
$ printf 'colou?r\n' | cat - tests/inputs/regex.txt | ./asmex
color
colour
Matches: 2
```

**3. Redirect a file.** The file's first line must be the pattern. To make one from an existing text file:

```bash
printf 'colou?r\n' > search.txt            # line 1: the pattern
cat tests/inputs/regex.txt >> search.txt   # then the text to search
./asmex < search.txt                       # same output as above
```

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
- Not supported: flags (`-i`, `-v`, ...), `[abc]`, `(ab)`, `a|b`, `\` escapes, file names as arguments, and Unicode.
- `^` that is not first and `$` that is not last are treated as plain characters. So is a `*`, `+`, or `?` with nothing before it. `grep -E` treats these differently.

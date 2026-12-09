#!/usr/bin/env bash
#
# asmex tests. One case = one pattern from tests/patterns.txt (line NN) run on
# one file from tests/inputs/ with one set of flags. There are 16 flag sets:
# every combination of -c, -i, -n, -v, including none. Every pattern runs with
# no flags; the other 15 sets run only with the patterns in flagpats below.
# Its expected output is stored in tests/expected/<input>.<NN>.expected (no
# flags) or tests/expected/<input>.<NN>.<flags>.expected, e.g.
# sample.01.nv.expected for ./asmex -nv on pattern 1.
#
#   ./run_tests.sh            run asmex on every case, compare with the
#                             stored expected output, print PASS/FAIL
#                             (also fails if tests/expected/ has a file
#                             that no current case uses: a stale file)
#   VERBOSE=1 ./run_tests.sh  also show a diff for each failure
#   BIN=./asmex-star ./run_tests.sh
#                             test another program instead of ./asmex
#                             (the Makefile's check-<part> targets do this)
#   ./run_tests.sh --update   regenerate every expected file from grep -E
#                             (after changing patterns.txt or inputs/)
#
# How expected outputs are made (--update): each input line is cut to 1023
# bytes first, because asmex truncates longer lines (PRD FR6), then GNU grep
# is the reference answer:
#
#   cut -b1-1023 "$file" | LC_ALL=C grep -E -- "$pattern"
#   echo "Matches: <the number of lines that grep -E selects (wc -l)>"
#
# with the case's -i, -v and -n given to grep as well (-n not for the count).
# With -c only the Matches: line is written: asmex prints the count as
# "Matches: N". The count is wc -l, not grep -c, because GNU grep 3.11
# prints nothing for grep -c -v with the empty pattern.
#
# LC_ALL=C makes grep treat text as plain bytes, as asmex does. Every line of
# patterns.txt is a pattern, including an empty line (PRD FR8: an empty
# pattern matches every line). Only use patterns where Kernighan's matcher and
# grep -E agree (see docs/TRD.md, "Known differences from grep -E").
#
# The actual output is: ./asmex [-flags] PATTERN FILE, the flags grouped
# (-cinv). asmex must also exit with the right status, as grep: 0 if the
# expected count is above 0, 1 if it is 0. So a crash cannot pass.
#
# After those cases come the command-line cases: usage errors (no pattern,
# too many arguments, unknown flag) and a FILE that cannot be opened must exit
# with status 2 and print nothing on stdout; flags as separate arguments
# (-n -v) must equal grouped ones; -- must let a pattern start with '-'; and
# every pattern is run once more on sample.txt given on standard input (no
# FILE), which must print the same as with FILE.
#
# Adapted from the CMSC 131 lab 3 run_tests.sh (grep as the oracle, captured
# output, exit status check).

set -uo pipefail
cd "$(dirname "$0")"

expdir="tests/expected"

# The 16 flag sets, letters in this order. The first one, "", is no flags.
flagsets=("" c i n v ci cn cv in iv nv cin civ cnv inv cinv)

# Patterns (line numbers) that also run with the 15 other flag sets. The
# flags only change asmex.asm's loop, not the matcher, so these few cover
# them; running every pattern with every flag set repeated the same test.
#   01 cat   some lines match, some do not (-c, -n, -v counts)
#   07 .*    every line matches (-v selects none)
#   09 ^$    only empty lines match
#   15 ^T    capital at the start (-i)
#   16       the empty pattern (FR8), every line matches
#   35 Cat   capital inside (-i)
# Keep the numbers in step if patterns.txt is reordered.
flagpats=" 01 07 09 15 16 35 "

# True if pattern $1 (NN) runs with flag set $2.
runs_with() {
    [ -z "$2" ] || [[ $flagpats == *" $1 "* ]]
}

# Expected file of input $1 (stem), pattern $2 (NN), flag set $3.
expected_file() {
    echo "$expdir/$1.$2${3:+.$3}.expected"
}

# Prints one "NN<TAB>pattern" line per line of patterns.txt.
cases() {
    local n=0 pat
    while IFS= read -r pat || [ -n "$pat" ]; do
        n=$((n + 1))
        printf '%02d\t%s\n' "$n" "$pat"
    done < tests/patterns.txt
}

if [ "${1:-}" = "--update" ]; then
    rm -rf "$expdir"
    mkdir -p "$expdir"
    count=0
    while IFS=$'\t' read -r nn pat; do
        for file in tests/inputs/*.txt; do
            stem="$(basename "$file" .txt)"
            for f in "${flagsets[@]}"; do
                runs_with "$nn" "$f" || continue
                sel=()                          # flags that change which lines
                [[ $f == *i* ]] && sel+=(-i)
                [[ $f == *v* ]] && sel+=(-v)
                num=()
                [[ $f == *n* ]] && num+=(-n)
                {
                    if [[ $f != *c* ]]; then
                        cut -b1-1023 "$file" | LC_ALL=C grep -E "${sel[@]}" "${num[@]}" -- "$pat"
                    fi
                    # Count with wc -l, not grep -c: GNU grep 3.11 prints no
                    # count at all for grep -c -v with the empty pattern.
                    echo "Matches: $(cut -b1-1023 "$file" | LC_ALL=C grep -E "${sel[@]}" -- "$pat" | wc -l)"
                } > "$(expected_file "$stem" "$nn" "$f")"
                count=$((count + 1))
            done
        done
    done < <(cases)
    echo "Wrote $count expected files to $expdir/."
    exit 0
fi

bin="${BIN:-./asmex}"
if [ ! -x "$bin" ] && [ -x "$bin.exe" ]; then
    bin="$bin.exe"
fi
if [ ! -x "$bin" ]; then
    echo "run_tests.sh: $bin not found. Build it first: make" >&2
    exit 1
fi

# Exit status an expected file implies: 0 if its last line, "Matches: N",
# has N > 0, else 1 (grep's rule: 1 means no line was selected).
want_status() {
    local last
    last=$(tail -n 1 "$1")
    if [ "${last#Matches: }" -gt 0 ]; then echo 0; else echo 1; fi
}

actual="./.asmex.out"
cases_seen="./.asmex.cases"
trap 'rm -f "$actual" "$cases_seen"' EXIT
: > "$cases_seen"

total=0
failures=0

while IFS=$'\t' read -r nn pat; do
    for file in tests/inputs/*.txt; do
    for f in "${flagsets[@]}"; do
        runs_with "$nn" "$f" || continue
        total=$((total + 1))
        stem="$(basename "$file" .txt)"
        expected="$(expected_file "$stem" "$nn" "$f")"
        label="pattern $nn '$pat'${f:+ -$f} on $file"
        printf '%s\n' "$expected" >> "$cases_seen"

        if [ ! -f "$expected" ]; then
            echo "FAIL  $label (no $expected; run ./run_tests.sh --update)"
            failures=$((failures + 1))
            continue
        fi

        "$bin" ${f:+"-$f"} "$pat" "$file" < /dev/null > "$actual" 2>/dev/null
        status=$?
        want=$(want_status "$expected")

        if [ "$status" -ne "$want" ]; then
            echo "FAIL  $label (exit status $status, expected $want)"
            failures=$((failures + 1))
            continue
        fi

        # --strip-trailing-cr: the Windows .exe writes \r\n line endings.
        if diff -q --strip-trailing-cr "$expected" "$actual" > /dev/null; then
            echo "PASS  $label"
        else
            echo "FAIL  $label"
            failures=$((failures + 1))
            if [ -n "${VERBOSE:-}" ]; then
                diff -u --strip-trailing-cr --label "$expected" \
                    --label "asmex (actual)" "$expected" "$actual" | sed 's/^/      /'
            fi
        fi
    done
    done
done < <(cases)

# Command-line cases (PRD FR10). The output just written to $actual must
# have exit status $2 and equal file $3 (/dev/null: print nothing on stdout).
# Every run that must not read standard input gets < /dev/null, so a program
# that wrongly reads it sees no input instead of waiting for the terminal.
cli_case() {
    local label=$1 want=$2 wantout=$3
    total=$((total + 1))
    if [ "$status" -ne "$want" ]; then
        echo "FAIL  $label (exit status $status, expected $want)"
        failures=$((failures + 1))
    elif ! diff -q --strip-trailing-cr "$wantout" "$actual" > /dev/null; then
        echo "FAIL  $label (wrong output)"
        failures=$((failures + 1))
    else
        echo "PASS  $label"
    fi
}

"$bin" < /dev/null > "$actual" 2>/dev/null; status=$?
cli_case "no arguments: usage error" 2 /dev/null
"$bin" cat tests/inputs/sample.txt extra < /dev/null > "$actual" 2>/dev/null; status=$?
cli_case "too many arguments: usage error" 2 /dev/null
"$bin" cat tests/inputs/no-such-file.txt < /dev/null > "$actual" 2>/dev/null; status=$?
cli_case "FILE cannot be opened" 2 /dev/null
"$bin" -x cat tests/inputs/sample.txt < /dev/null > "$actual" 2>/dev/null; status=$?
cli_case "unknown flag -x: usage error" 2 /dev/null
"$bin" -nv < /dev/null > "$actual" 2>/dev/null; status=$?
cli_case "flags but no pattern: usage error" 2 /dev/null

# Flags as separate arguments work like grouped ones (pattern 01, -inv).
"$bin" -n -v -i "$(sed -n 1p tests/patterns.txt)" tests/inputs/sample.txt \
    < /dev/null > "$actual" 2>/dev/null; status=$?
want="$(expected_file sample 01 inv)"
cli_case "separate flags -n -v -i" "$(want_status "$want")" "$want"

# -- ends the flags, so the pattern -x is a pattern, not a flag.
wantfile="./.asmex.want"
trap 'rm -f "$actual" "$cases_seen" "$wantfile"' EXIT
printf 'a-x\nMatches: 1\n' > "$wantfile"
printf 'a-x\nb\n' | "$bin" -- -x > "$actual" 2>/dev/null; status=$?
cli_case "-- then a pattern that starts with -" 0 "$wantfile"

# Without FILE, asmex reads standard input: same output as with FILE.
while IFS=$'\t' read -r nn pat; do
    "$bin" "$pat" < tests/inputs/sample.txt > "$actual" 2>/dev/null; status=$?
    cli_case "pattern $nn '$pat' on standard input" \
        "$(want_status "$expdir/sample.$nn.expected")" "$expdir/sample.$nn.expected"
done < <(cases)

# Every expected file must belong to a current case. --update rewrites the
# whole directory, so a file left over from a removed pattern or input is
# the only way one can go stale; report it instead of ignoring it.
stale=0
for expected in "$expdir"/*.expected; do
    [ -f "$expected" ] || continue
    if ! grep -Fxq -- "$expected" "$cases_seen"; then
        echo "FAIL  stale expected file $expected (no matching case; run ./run_tests.sh --update)"
        stale=$((stale + 1))
    fi
done

echo
if [ "$failures" -eq 0 ] && [ "$stale" -eq 0 ]; then
    echo "All $total cases passed."
    exit 0
fi
if [ "$failures" -ne 0 ]; then
    echo "$failures of $total cases failed."
fi
if [ "$stale" -ne 0 ]; then
    echo "$stale stale expected file(s) in $expdir/."
fi
exit 1

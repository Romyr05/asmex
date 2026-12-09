#!/usr/bin/env bash
#
# asmex tests. One case = one pattern from tests/patterns.txt (line NN) run on
# one file from tests/inputs/. Its expected output is stored in
# tests/expected/<input>.<NN>.expected.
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
#   echo "Matches: <the same, with grep -cE>"
#
# LC_ALL=C makes grep treat text as plain bytes, as asmex does. Every line of
# patterns.txt is a pattern, including an empty line (PRD FR8: an empty
# pattern matches every line). Only use patterns where Kernighan's matcher and
# grep -E agree (see docs/TRD.md, "Known differences from grep -E").
#
# The actual output is: the pattern line, then the file, piped into ./asmex.
# asmex must also exit with status 0, so a crash cannot pass.
#
# Adapted from the CMSC 131 lab 3 run_tests.sh (grep as the oracle, captured
# output, exit status check).

set -uo pipefail
cd "$(dirname "$0")"

expdir="tests/expected"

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
            {
                cut -b1-1023 "$file" | LC_ALL=C grep -E -- "$pat"
                echo "Matches: $(cut -b1-1023 "$file" | LC_ALL=C grep -cE -- "$pat")"
            } > "$expdir/$stem.$nn.expected"
            count=$((count + 1))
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

actual="./.asmex.out"
cases_seen="./.asmex.cases"
trap 'rm -f "$actual" "$cases_seen"' EXIT
: > "$cases_seen"

total=0
failures=0

while IFS=$'\t' read -r nn pat; do
    for file in tests/inputs/*.txt; do
        total=$((total + 1))
        stem="$(basename "$file" .txt)"
        expected="$expdir/$stem.$nn.expected"
        label="pattern $nn '$pat' on $file"
        printf '%s\n' "$expected" >> "$cases_seen"

        if [ ! -f "$expected" ]; then
            echo "FAIL  $label (no $expected; run ./run_tests.sh --update)"
            failures=$((failures + 1))
            continue
        fi

        { printf '%s\n' "$pat"; cat "$file"; } | "$bin" > "$actual" 2>/dev/null
        status=${PIPESTATUS[1]}

        if [ "$status" -ne 0 ]; then
            echo "FAIL  $label (asmex exited with status $status)"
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

#!/bin/sh
# Run from the project root after building exe:kleish.
set -eu

bin=${1:-$(cabal list-bin exe:kleish)}
if [ ! -x "$bin" ]; then
    printf 'Cannot execute %s\n' "$bin" >&2
    exit 1
fi

failed=0
check_status() {
    label=$1
    expected=$2
    input=$3
    actual=0
    printf '%b' "$input" | "$bin" || actual=$?
    if [ "$actual" -eq "$expected" ]; then
        printf 'PASS  %s (%s)\n' "$label" "$actual"
    else
        printf 'FAIL  %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
        failed=1
    fi
}

check_status 'true'                    0   'true\n'
check_status 'false'                   1   'false\n'
check_status 'success after failure'   0   'false\ntrue\n'
check_status 'blank line after failure' 1  'false\n\n'
check_status 'missing command'         127 'kleish-nonexistent-command\n'
check_status 'empty input'             0   ''
check_status 'failure after success'   1   'true\nfalse\n'
check_status 'unterminated last line'  1   'false'
exit "$failed"

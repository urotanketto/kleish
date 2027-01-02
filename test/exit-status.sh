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
    expected_output=${4-}
    actual=0
    output=$(printf '%b' "$input" | "$bin") || actual=$?
    if [ "$actual" -eq "$expected" ] && [ "$output" = "$expected_output" ]; then
        printf 'PASS  %s (%s)\n' "$label" "$actual"
    else
        printf 'FAIL  %s\n' "$label" >&2
        printf '      expected status=%s stdout=<%s>\n' "$expected" "$expected_output" >&2
        printf '      actual   status=%s stdout=<%s>\n' "$actual" "$output" >&2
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

# A status alone cannot prove that the shell stopped reading commands.
check_status 'false continues'           0   'false\necho after\n' 'after'
check_status 'exit 1 stops'              1   'exit 1\necho after\n'
check_status 'exit uses initial status'  0   'exit\nfalse\n'
check_status 'exit keeps last status'    1   'false\n\nexit\ntrue\n'
check_status 'exit 0 overrides failure'  0   'false\nexit 0\necho after\n'
check_status 'exit without final LF'     42  'exit 42'
check_status 'exit upper bound'          255 'exit 255\n'

# Kleish policy for invalid exit arguments in non-interactive mode.
check_status 'exit out of range'         2   'exit 256\necho after\n'
check_status 'exit non-numeric'          2   'exit abc\necho after\n'
check_status 'exit extra argument'       2   'exit 1 2\necho after\n'

# Observe the working directory in a new process, not just the status of cd.
root=$(pwd -P)
check_status 'cd clears failure'       0 'false\ncd src\nexit\n'
check_status 'cd affects next command' 0 'cd src\npwd -P\n' "$root/src"
check_status 'cd relative to new cwd'  0 'cd src\ncd ../test\npwd -P\n' "$root/test"
check_status 'cd to a file fails'      1 'cd kleish.cabal\nexit\n'
check_status 'failed cd keeps cwd'     0 'cd src\ncd Kleish.hs\npwd -P\n' "$root/src"
check_status 'cd extra argument'       2 'cd src test\nexit\n'
HOME="$root/test" check_status 'cd uses HOME'  0 'cd\npwd -P\n' "$root/test"
HOME=''           check_status 'cd empty HOME' 1 'cd\nexit\n'

exit "$failed"

#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/envelope.asm -o out/envelope-test-game
printf '\200\177\377\000\001\376\002\375\003\374\004\373\005\310' |
    cmp - out/envelope-test

for position in 1 2 3 4 5 6 7 8 9 10 11 12 13 14; do
    for value in -129 128; do
        if "$beebasm" -i tests/envelope.asm -o out/envelope-test-game \
            -D "test_position=$position" -D "test_value=$value" \
            >out/envelope-test-error 2>&1; then
            echo "ENVELOPE accepted $value at parameter $position" >&2
            exit 1
        fi
        if ! grep -F 'ENVELOPE requires signed 8-bit parameters' out/envelope-test-error >/dev/null; then
            cat out/envelope-test-error >&2
            exit 1
        fi
    done
done
echo "ENVELOPE tests passed"

#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/sprite_rows.asm -o out/sprite-test-game
{
    printf '\001\004\002\005\003\006\377\010\012\014\011\013\015'
    printf '\000\001\002\003\004\005\006\007\200\201\202\203\204\205\206\207'
    printf '\010\011\012\013\014\015\016\017\210\211\212\213\214\215\216\217'
} | cmp - out/sprite-test

for case_number in 1 2; do
    if "$beebasm" -i tests/sprite_rows.asm -o out/sprite-test-game \
        -D "test_invalid=$case_number" >out/sprite-test-error 2>&1; then
        echo "Graphics macro accepted invalid test case $case_number" >&2
        exit 1
    fi
    if ! grep -F 'Assertion failed' out/sprite-test-error >/dev/null; then
        cat out/sprite-test-error >&2
        exit 1
    fi
done
echo "Sprite scanline tests passed"

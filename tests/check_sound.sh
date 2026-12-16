#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/sound.asm -o out/sound-test-game
printf '\000\200\377\177\377\377\000\000\001\000\375\377\310\000\377\000' |
    cmp - out/sound-test

for case_number in 1 2 3 4 5 6 7 8; do
    if "$beebasm" -i tests/sound.asm -o out/sound-test-game \
        -D "test_invalid=$case_number" >out/sound-test-error 2>&1; then
        echo "SOUND accepted invalid test case $case_number" >&2
        exit 1
    fi
    if ! grep -F 'SOUND requires signed 16-bit parameters' out/sound-test-error >/dev/null; then
        cat out/sound-test-error >&2
        exit 1
    fi
done
echo "SOUND tests passed"

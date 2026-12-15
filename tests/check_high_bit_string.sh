#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/high_bit_string.asm -o out/high-bit-string-test-game
printf '\101\102\303\240\000\377\330' | cmp - out/high-bit-string-test

for case_number in 1 2 3; do
    if "$beebasm" -i tests/high_bit_string.asm -o out/high-bit-string-test-game \
        -D "test_invalid=$case_number" >out/high-bit-string-test-error 2>&1; then
        echo "HIGH_BIT_STRING accepted invalid test case $case_number" >&2
        exit 1
    fi
    if ! grep -F 'HIGH_BIT_STRING requires' out/high-bit-string-test-error >/dev/null; then
        cat out/high-bit-string-test-error >&2
        exit 1
    fi
done
echo "HIGH_BIT_STRING tests passed"

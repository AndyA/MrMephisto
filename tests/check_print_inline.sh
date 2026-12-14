#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/print_inline.asm -o out/inline-test-game

{
    printf '\040\045\017\000'                    # Empty string
    printf '\040\045\017\101\377\102\000'        # One space
    printf '\040\045\017\376\000'                # Two spaces
    printf '\040\045\017\360\000'                # 16 spaces
    printf '\040\045\017\241\000'                # 95 spaces
    printf '\040\045\017\240\000'                # 96 spaces
    printf '\040\045\017\240\377\000'            # 97 spaces
    printf '\040\045\017\240\240\000'            # 192 spaces
    printf '\040\045\017\240\240\377\000'        # 193 spaces
    printf '\040\045\017\001\237Hi\375there\000' # Control bytes and text
    printf '\040\045\017\101\040\040\102\000'    # Literal spaces
    printf '\040\045\017\101\376\102\000'        # Compression restored
} | cmp - out/inline-test

for case_number in 1 2 3 4 5; do
    if "$beebasm" -i tests/print_inline.asm -o out/inline-test-game \
        -D "test_invalid=$case_number" >out/inline-test-error 2>&1; then
        echo "INLINE_TEXT accepted invalid test case $case_number" >&2
        exit 1
    fi
    if ! grep -F 'INLINE_TEXT cannot encode NUL or characters &A0-&FF' out/inline-test-error >/dev/null; then
        cat out/inline-test-error >&2
        exit 1
    fi
done
echo "INLINE_TEXT tests passed"

#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/sprite_rows.asm -o out/sprite-test-game
printf '\001\004\002\005\003\006\377\010\012\014\011\013\015' | cmp - out/sprite-test

if "$beebasm" -i tests/sprite_rows.asm -o out/sprite-test-game \
    -D test_invalid=1 >out/sprite-test-error 2>&1; then
    echo "END_SPRITE accepted an incomplete sprite" >&2
    exit 1
fi
if ! grep -F 'Assertion failed' out/sprite-test-error >/dev/null; then
    cat out/sprite-test-error >&2
    exit 1
fi
echo "Sprite scanline tests passed"

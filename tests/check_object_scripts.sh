#!/bin/sh
set -eu

beebasm=$1
"$beebasm" -i tests/object_scripts.asm -o out/object-scripts-test-game
{
    printf '\000\377\000\007\376\360'
    printf '\001\377\300\000\377\336'
    printf '\002\377\330\000\037\373\300'
    printf '\003\377\333\000\003\377\170'
    printf '\004\377\333\140\000\177\357'
    printf '\005\377\333\154\000\017\375\340'
    printf '\006\377\333\155\200\001\377\274'
    printf '\007\377\333\155\260\000\077\367\200'
    printf '\000\377\001\377\333\155\266'
    printf '\002\000\140\023\374'
    printf '\003\000'
    i=0
    while [ "$i" -lt 85 ]; do
        printf '\333\155\266'
        i=$((i + 1))
    done
} | cmp - out/object-scripts-test

for case_number in 1 2 3 4 5 6 7 8 9; do
    case "$case_number" in
        1|7) message='DEMON_ACTION requires an open sequence and an encodable action' ;;
        2|3|4) message='DEMON_ACTION requires a byte count' ;;
        5|8) message='DEMON_BEGIN requires demon_start at P% and byte coordinates' ;;
        6) message='DEMON_END exceeds 255 packed bytes' ;;
        9) message='DEMON_ACTION exceeds 255 packed bytes' ;;
    esac
    if "$beebasm" -i tests/object_scripts.asm -o out/object-scripts-test-game \
        -D "test_invalid=$case_number" >out/object-scripts-test-error 2>&1; then
        echo "Script encoder accepted invalid test case $case_number" >&2
        exit 1
    fi
    if ! grep -F "$message" out/object-scripts-test-error >/dev/null; then
        cat out/object-scripts-test-error >&2
        exit 1
    fi
done
echo "Object script tests passed"

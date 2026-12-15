INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    HIGH_BIT_STRING "ABC"
    HIGH_BIT_STRING " "
    HIGH_BIT_STRING CHR$(0) + CHR$(&7F)
    HIGH_BIT_STRING "X"
ELIF test_invalid = 1
    HIGH_BIT_STRING ""
ELIF test_invalid = 2
    HIGH_BIT_STRING CHR$(&80) + "A"
ELIF test_invalid = 3
    HIGH_BIT_STRING "A" + CHR$(&FF)
ENDIF
SAVE "out/high-bit-string-test", test_start, P%

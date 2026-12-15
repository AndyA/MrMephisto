INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    HBS "ABC"
    HBS " "
    HBS CHR$(0) + CHR$(&7F)
    HBS "X"
ELIF test_invalid = 1
    HBS ""
ELIF test_invalid = 2
    HBS CHR$(&80) + "A"
ELIF test_invalid = 3
    HBS "A" + CHR$(&FF)
ENDIF
SAVE "out/high-bit-string-test", test_start, P%

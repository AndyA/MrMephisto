INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    SOUND -32768, 32767, -1, 0
    SOUND 1, -3, 200, 255
ELIF test_invalid = 1
    SOUND -32769, 0, 0, 0
ELIF test_invalid = 2
    SOUND 32768, 0, 0, 0
ELIF test_invalid = 3
    SOUND 0, -32769, 0, 0
ELIF test_invalid = 4
    SOUND 0, 32768, 0, 0
ELIF test_invalid = 5
    SOUND 0, 0, -32769, 0
ELIF test_invalid = 6
    SOUND 0, 0, 32768, 0
ELIF test_invalid = 7
    SOUND 0, 0, 0, -32769
ELIF test_invalid = 8
    SOUND 0, 0, 0, 32768
ENDIF
SAVE "out/sound-test", test_start, P%

INCLUDE "Mephis.asm"

test_position =? 0
test_value =? 0
ORG &5000
.test_start
IF test_position = 0
    ENVELOPE -128, 127, -1, 0, 1, -2, 2, -3, 3, -4, 4, -5, 5, -56
ELSE
    ENVELOPE -(test_position = 1) * test_value, -(test_position = 2) * test_value, -(test_position = 3) * test_value, -(test_position = 4) * test_value, -(test_position = 5) * test_value, -(test_position = 6) * test_value, -(test_position = 7) * test_value, -(test_position = 8) * test_value, -(test_position = 9) * test_value, -(test_position = 10) * test_value, -(test_position = 11) * test_value, -(test_position = 12) * test_value, -(test_position = 13) * test_value, -(test_position = 14) * test_value
ENDIF
SAVE "out/envelope-test", test_start, P%

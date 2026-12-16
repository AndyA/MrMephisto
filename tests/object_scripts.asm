INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    FOR prefix_count, 0, 7
        {
            script_start = P%
            SCRIPT_BEGIN prefix_count, 255
            IF prefix_count > 0
                FOR prefix, 1, prefix_count
                    SCRIPT_ACTION act_drop, 0
                NEXT
            ENDIF
            SCRIPT_ACTION act_move_right, 0
            SCRIPT_ACTION act_move_left, 255
            SCRIPT_ACTION act_drop_delayed, 0
            SCRIPT_ACTION act_disappear, 0
            SCRIPT_END
        }
    NEXT
    {
        script_start = P%
        SCRIPT_BEGIN 0, 255
        SCRIPT_END
    }
    {
        script_start = P%
        SCRIPT_BEGIN 1, 255
        FOR action_number, 1, 8
            SCRIPT_ACTION act_drop, 0
        NEXT
        SCRIPT_END
    }
    {
        script_start = P%
        SCRIPT_BEGIN 2, 0
        SCRIPT_ACTION act_nop1, 0
        SCRIPT_ACTION act_nop2, 255
        SCRIPT_END
    }
    {
        script_start = P%
        SCRIPT_BEGIN 3, 0
        FOR action_number, 1, 680
            SCRIPT_ACTION act_drop, 0
        NEXT
        SCRIPT_END
    }
ELIF test_invalid = 1
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        SCRIPT_ACTION act_synchronise, 0
    }
ELIF test_invalid = 2
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        SCRIPT_ACTION act_stand, 256
    }
ELIF test_invalid = 3
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        SCRIPT_ACTION act_stand, -1
    }
ELIF test_invalid = 4
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        SCRIPT_ACTION act_drop, 1
    }
ELIF test_invalid = 5
    {
        script_start = P%
        SCRIPT_BEGIN 256, 0
    }
ELIF test_invalid = 6
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        FOR action_number, 1, 681
            SCRIPT_ACTION act_drop, 0
        NEXT
        SCRIPT_END
    }
ELIF test_invalid = 7
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        SCRIPT_ACTION -1, 0
    }
ELIF test_invalid = 8
    {
        script_start = P%
        SCRIPT_BEGIN 0, -1
    }
ELIF test_invalid = 9
    {
        script_start = P%
        SCRIPT_BEGIN 0, 0
        FOR action_number, 1, 683
            SCRIPT_ACTION act_drop, 0
        NEXT
    }
ENDIF
SAVE "out/object-scripts-test", test_start, P%

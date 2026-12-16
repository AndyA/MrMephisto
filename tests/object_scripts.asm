INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    FOR prefix_count, 0, 7
        {
            demon_start = P%
            DEMON_BEGIN prefix_count, 255
            IF prefix_count > 0
                FOR prefix, 1, prefix_count
                    DEMON_ACTION act_drop, 0
                NEXT
            ENDIF
            DEMON_ACTION act_move_right, 0
            DEMON_ACTION act_move_left, 255
            DEMON_ACTION act_drop_delayed, 0
            DEMON_ACTION act_disappear, 0
            DEMON_END
        }
    NEXT
    {
        demon_start = P%
        DEMON_BEGIN 0, 255
        DEMON_END
    }
    {
        demon_start = P%
        DEMON_BEGIN 1, 255
        FOR action_number, 1, 8
            DEMON_ACTION act_drop, 0
        NEXT
        DEMON_END
    }
    {
        demon_start = P%
        DEMON_BEGIN 2, 0
        DEMON_ACTION act_nop1, 0
        DEMON_ACTION act_nop2, 255
        DEMON_END
    }
    {
        demon_start = P%
        DEMON_BEGIN 3, 0
        FOR action_number, 1, 680
            DEMON_ACTION act_drop, 0
        NEXT
        DEMON_END
    }
ELIF test_invalid = 1
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        DEMON_ACTION act_synchronise, 0
    }
ELIF test_invalid = 2
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        DEMON_ACTION act_stand, 256
    }
ELIF test_invalid = 3
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        DEMON_ACTION act_stand, -1
    }
ELIF test_invalid = 4
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        DEMON_ACTION act_drop, 1
    }
ELIF test_invalid = 5
    {
        demon_start = P%
        DEMON_BEGIN 256, 0
    }
ELIF test_invalid = 6
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        FOR action_number, 1, 681
            DEMON_ACTION act_drop, 0
        NEXT
        DEMON_END
    }
ELIF test_invalid = 7
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        DEMON_ACTION -1, 0
    }
ELIF test_invalid = 8
    {
        demon_start = P%
        DEMON_BEGIN 0, -1
    }
ELIF test_invalid = 9
    {
        demon_start = P%
        DEMON_BEGIN 0, 0
        FOR action_number, 1, 683
            DEMON_ACTION act_drop, 0
        NEXT
    }
ENDIF
SAVE "out/object-scripts-test", test_start, P%

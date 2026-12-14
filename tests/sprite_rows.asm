INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &50FE
.test_start
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &01,&02,&03
    IF test_invalid <> 1
        EQUB &04,&05,&06
    ENDIF
    END_SPRITE sprite_address, 3, 2
}
IF test_invalid = 0
    EQUB &FF
    {
        sprite_address = P%
        ORG sprite_workspace
        EQUB &08,&09
        EQUB &0A,&0B
        EQUB &0C,&0D
        END_SPRITE sprite_address, 2, 3
    }
ENDIF
IF test_invalid <> 1
    {
        sprite_address = P%
        ORG sprite_workspace
        FOR y, 0, 15
            EQUB y, y + &80
        NEXT
        IF test_invalid = 2
            END_SCREEN_BITMAP sprite_address, 2, 15
        ELSE
            END_SCREEN_BITMAP sprite_address, 2, 16
        ENDIF
    }
ENDIF
SAVE "out/sprite-test", test_start, P%

INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    PR ""
    PR "A B"
    PR "  "
    PR STRING$(16, " ")
    PR STRING$(95, " ")
    PR STRING$(96, " ")
    PR STRING$(97, " ")
    PR STRING$(192, " ")
    PR STRING$(193, " ")
    PR CHR$(1) + CHR$(&9F) + "Hi   there"
    {
        inline_text_literal_spaces = TRUE
        PR "A  B"
    }
    PR "A  B"
ELIF test_invalid = 1
    PR CHR$(0)
ELIF test_invalid = 2
    PR CHR$(&A0)
ELIF test_invalid = 3
    PR CHR$(&EF)
ELIF test_invalid = 4
    PR CHR$(&FF)
ELIF test_invalid = 5
    {
        inline_text_literal_spaces = TRUE
        PR " " + CHR$(&A0)
    }
ENDIF
SAVE "out/inline-test", test_start, P%

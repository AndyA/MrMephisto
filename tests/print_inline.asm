INCLUDE "Mephis.asm"

test_invalid =? 0
ORG &5000
.test_start
IF test_invalid = 0
    INLINE_TEXT ""
    INLINE_TEXT "A B"
    INLINE_TEXT "  "
    INLINE_TEXT STRING$(16, " ")
    INLINE_TEXT STRING$(95, " ")
    INLINE_TEXT STRING$(96, " ")
    INLINE_TEXT STRING$(97, " ")
    INLINE_TEXT STRING$(192, " ")
    INLINE_TEXT STRING$(193, " ")
    INLINE_TEXT CHR$(1) + CHR$(&9F) + "Hi   there"
    {
        inline_text_literal_spaces = TRUE
        INLINE_TEXT "A  B"
    }
    INLINE_TEXT "A  B"
ELIF test_invalid = 1
    INLINE_TEXT CHR$(0)
ELIF test_invalid = 2
    INLINE_TEXT CHR$(&A0)
ELIF test_invalid = 3
    INLINE_TEXT CHR$(&EF)
ELIF test_invalid = 4
    INLINE_TEXT CHR$(&FF)
ELIF test_invalid = 5
    {
        inline_text_literal_spaces = TRUE
        INLINE_TEXT " " + CHR$(&A0)
    }
ENDIF
SAVE "out/inline-test", test_start, P%

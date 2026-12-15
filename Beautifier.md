# An opinionated Beautifier for BeebAsm source files

Supports all BeebAsm syntax.

## Comments

Trailing comments on consecutive lines share the same alignment.

## Spacing / Indent

Indent is 4 spaces. Spaces around all binary operators.

## Symbols

In the case of a subroutine like this

```
; Entry: no arguments.
; Exit: sets the game palette/display and initializes staircase drawing
;         state.
.prepare_level_display
    LDX #&0F
.psd1
    TXA
    JSR shift_a_left_four
    ORA #&07
    STA video_ula_palette
    DEX
    BPL psd1
    JSR configure_display_and_clear_playfield
    LDX #&4F
    LDA #&00
.psd2
    STA staircase_step_x_positions, X
    DEX
    BPL psd2
    STA staircase_step_count
    RTS
```

renumbers .psd1 and .psd2 to .psd10, .psd20. All numbered symbols will have steps of 10 to make it easy to insert new symbols.

In addition if out-of-order numbering is found it is corrected.

## EQUS / EQUB

Any runs of printable characters in the range &20 to &7e are converted to the corresponding string literal.

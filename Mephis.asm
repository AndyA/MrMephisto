; Mr Mephisto: disassembly of ref/files/Mephis_.
;
; Build: beebasm -i Mephis.asm -o Mephis-rebuilt
; The original file loads at &1A00, executes at &4D00, and is &3340
; bytes long. The loader selects the tape filing system, copies &3300
; bytes from &1A00-&4CFF to &0A00-&3CFF, then jumps to &0A00.
; The final &40-byte loader is assembled at its execution address; a
; COPYBLOCK places it after the game image for a byte-identical SAVE.
; SAVE records load &1A00 and execution &4D00 when writing a DFS image.
;
; Labels identify understood routines and data descriptively. Branches/calls
; were traced from the entry points, reset/interrupt vectors and &3115 table.
; JSR &0F25 consumes the following zero-terminated inline byte string.
; Untraced bytes are emitted as data, not asserted to be non-executable;
; some tables, graphics and their exact boundaries remain unidentified.
;
; Principal embedded data regions (addresses after relocation):
; &0CC3-&0D99  score heading, OS blocks and key-name table
; &0DAE-&0DCD  initial high-score entry
; &0F8D-&0FFF  unclassified text/data fragment
; &10E5-&209C  graphics and game tables
; &210E-&211B  CRTC register values
; &22F5-&24B6  stairs layout streams
; &2516-&2595  graphics
; &2C30-&2CCF  tables and game data
; &2D90-&2F0F  graphics
; &3115-&3126  indirect dispatch addresses
; &31F5-&3376  sound and other game data
; &33DA-&3621  sound block and game data
; &3883-&3A66  game data, including graphics
; Smaller tables and inline strings are annotated in place.
;
OSFILE = &FFDD
OSRDCH = &FFE0
OSASCI = &FFE3
OSNEWL = &FFE7
OSWRCH = &FFEE
OSWORD = &FFF1
OSBYTE = &FFF4

USERV = &0200
BRKV = &0202
IRQ1V = &0204

; I/O addresses (Sheila)

crtc_register_select = &FE00
crtc_register_data = &FE01
video_ula_palette = &FE21

; User VIA registers.
user_via_port_b = &FE60
user_via_port_a = &FE61
user_via_ddr_b = &FE62
user_via_ddr_a = &FE63
user_via_timer1_counter_low = &FE64
user_via_timer1_counter_high = &FE65
user_via_timer1_latch_low = &FE66
user_via_timer1_latch_high = &FE67
user_via_timer2_counter_low = &FE68
user_via_timer2_counter_high = &FE69
user_via_shift = &FE6A
user_via_aux_control = &FE6B
user_via_peripheral_control = &FE6C
user_via_interrupt_flags = &FE6D
user_via_interrupt_enable = &FE6E
user_via_port_a_no_handshake = &FE6F

load_address = &1A00
high_scores = &0400
high_score_entry_size = &20
screen_base = &4000
screen_row_bytes = &0280
sound_parameter_buffer = &0500
speech_parameter_buffer = &05D0
saved_irq1v = &05F9

; Shared workspace: coordinates, screen address, scratch bytes and pointer.
work_x = &00
work_y = &01
default_vector_ptr = &00
screen_ptr = &02
screen_x_low_bit = &04
scratch_a = &05
scratch_b = &06
dispatch_ptr = &05
frame_count = &07
; The pointer bytes are also used independently as scratch values.
scratch_ptr = &08
staircase_step_draw_base = &0A
staircase_step_width = &0C
staircase_step_index = &0D
stage2_effect_offset = &0E
stage2_effect_direction = &0F
staircase_step_count = &10
staircase_step_initial_y = &11
high_score_ptr = &12
inline_text_ptr = &12

key_up = &14
key_down = &15
key_left = &16
key_right = &17
key_pause = &1B
control_selection = &1C

; Packed BCD score, least significant byte first. The game displays three
; bytes; a fourth is carried into and copied to the high-score table.
score_bcd_0 = &1D
score_bcd_1 = &1E
score_bcd_2 = &1F
score_bcd_3 = &20

score_leading_char = &21
control_state = &22

; Active control_state bits; directions come from the keyboard or joystick.
control_up = &01
control_down = &02
control_left = &04
control_right = &08
control_sound_on = &10
control_sound_off = &20
control_quit = &40

player_x = &23
player_y = &24
stage_animation_phase = &25
current_stage = &27

; Six interleaved script pointers and bit-reader states, followed by
; six-element arrays for each scripted object's position and action.
object_script_pointer = &28
object_script_bits_remaining = &34
object_script_bit_buffer = &35
object_x = &40
object_y = &46
object_script_counter = &4C
object_environment_flag = &52
object_script_action = &53

stage1_object_x = &59
sound_enabled = &5A
stage_set_index = &5B
player_animation_offset = &5C
previous_player_x = &5D
previous_player_y = &5E
stage4_effect_ticks = &5F
stage4_effect_x = &60
stage4_effect_x_index = &61
player_environment_type = &62
player_collision_mask = &63
player_sprite_data = &64
stage4_object_x = &66
stage4_object_y = &67
stage3_object_x = &68
stage3_object_phase = &69
plot_pixel_value = &6A
plot_pixel_mask = &6B         ;   800 mask=FNZP(1)
plot_row_x_step = &6C         ;   810 dir =FNZP(1)

; The loader temporarily reuses &70-&73 as source and destination pointers.
loader_dest_ptr = &70
loader_src_ptr = &72
countdown_bcd_0 = &6D         ;   820 BNUS=FNZP(3)
countdown_bcd_1 = &6E
countdown_bcd_2 = &6F
lives_remaining = &70         ;   830 MEN =FNZP(1)
frame_timer_done = &71        ;   840 time=FNZP(1):REM Timeout
frame_timer_period_low = &72  ;   850 TLO =FNZP(1)
frame_timer_period_high = &73 ;   860 TMD =FNZP   
frame_timer_reload_count = &74
frame_timer_reloads_left = &75
player_background_pixels = &76
movement_start_environment = &77
player_dead = &78
item_collected = &79
stage_exit_target = &7A
joystick_x_high = &7B
joystick_y_high = &7C

mos_error_pointer = &FD

; BBC MOS VDU commands: https://tobylobster.github.io/mos/mos/S-s5.html
CR$ = CHR$(&0D) ; print_inline uses OSASCI, which adds a line feed
CLS$ = CHR$(&0C)
MODE$ = CHR$(&16)
TX_WINDOW$ = CHR$(&1C)
TAB$ = CHR$(&1F)

; Parameters to the preceding VDU commands, not VDU commands themselves.
TELETEXT$ = CHR$(7)
PROMPT_POS$ = CHR$(19) + CHR$(24) ; column 19, row 24
INPUT_POS$ = CHR$(38) + CHR$(24)  ; column 38, row 24
BOUNDS$ = CHR$(1) + CHR$(21) + CHR$(38) + CHR$(3) ; left, bottom, right, top

; PR "text" calls print_inline, compressing each run of spaces
; into counts of up to 96. Use CHR$ for control bytes; &00 and &A0-&FF
; cannot be represented as literals in this encoding. Set
; inline_text_literal_spaces to TRUE in a local scope to emit spaces literally.
inline_text_literal_spaces = FALSE
MACRO PR text
    JSR print_inline
    IF LEN(text) > 0
        padded_text = CHR$(1) + text + CHR$(1)
        FOR pos, 2, LEN(padded_text) - 1
            char = ASC(MID$(padded_text, pos, 1))
            IF char = 0 OR char >= &A0
                ERROR "PR cannot encode NUL or characters &A0-&FF"
            ELIF char <> &20 OR inline_text_literal_spaces
                EQUB char
            ELIF MID$(padded_text, pos - 1, 1) <> " "
                FOR last, pos, LEN(padded_text) - 1
                    IF MID$(padded_text, last + 1, 1) <> " "
                        count = last - pos + 1
                        IF MID$(padded_text, pos, count) = STRING$(count, " ")
                            IF count >= 96
                                FOR chunk, 1, count DIV 96
                                    EQUB &A0
                                NEXT
                            ENDIF
                            IF count MOD 96 <> 0
                                EQUB 256 - (count MOD 96)
                            ENDIF
                        ENDIF
                    ENDIF
                NEXT
            ENDIF
        NEXT
    ENDIF
    EQUB 0
ENDMACRO

; Terminate a non-empty 7-bit string by setting the last byte's high bit.
MACRO HBS text
    IF LEN(text) = 0
        ERROR "HBS requires a non-empty string"
    ENDIF
    FOR pos, 1, LEN(text)
        char = ASC(MID$(text, pos, 1))
        IF char >= &80
            ERROR "HBS requires 7-bit characters"
        ENDIF
        IF pos = LEN(text)
            EQUB char OR &80
        ELSE
            EQUB char
        ENDIF
    NEXT
ENDMACRO

; Graphics EQUBs are written as scanlines in a temporary workspace.
; Emit them in the column-major blocks required by their drawing routines.
; Row comments show each pixel's bits in hex; "." means zero. Displayed
; colours also depend on the palette and any composited background.
sprite_workspace = &8000
MACRO END_GRAPHICS_BLOCKS destination, columns, rows, block_rows
    ASSERT columns > 0 AND rows > 0 AND block_rows > 0
    ASSERT rows MOD block_rows = 0
    ASSERT destination + columns * rows <= sprite_workspace
    ASSERT sprite_workspace + columns * rows <= &10000
    ASSERT P% = sprite_workspace + columns * rows
    FOR block, 0, rows DIV block_rows - 1
        FOR column, 0, columns - 1
            FOR row, 0, block_rows - 1
                COPYBLOCK sprite_workspace + (block * block_rows + row) * columns + column, sprite_workspace + (block * block_rows + row) * columns + column + 1, destination + (block * columns + column) * block_rows + row
            NEXT
        NEXT
    NEXT
    CLEAR sprite_workspace, sprite_workspace + columns * rows
    ORG destination + columns * rows
ENDMACRO

MACRO END_SPRITE destination, columns, rows
    END_GRAPHICS_BLOCKS destination, columns, rows, rows
ENDMACRO

; Screen bitmaps are stored in successive eight-scanline character rows.
MACRO END_SCREEN_BITMAP destination, columns, rows
    END_GRAPHICS_BLOCKS destination, columns, rows, 8
ENDMACRO

ORG &0A00
.game_entry
    JMP initialise_machine       ; &0A00
.record_high_score_and_show_menu
    JSR insert_high_score        ; &0A03
.return_to_main_menu
    JMP show_main_menu           ; &0A06

; Initial key codes and settings.
.initial_control_key_settings
    EQUB &B7, &97, &9E, &BD, &AE, &EF, &8F, &AB                 ; &0A09  ........
; Entry: X is a key code.
; Exit: carry is set if it is down and not a configured control key;
;         registers are restored.
.test_available_key
    CPX #&FE                     ; &0A11
    BCS tak1                     ; &0A13
    CPX #&F6                     ; &0A15
    BCS tak2                     ; &0A17
.tak1
    PHA                          ; &0A19
    TYA                          ; &0A1A
    PHA                          ; &0A1B
    TXA                          ; &0A1C
    PHA                          ; &0A1D
    LDA #&81                     ; &0A1E
    LDY #&FF                     ; &0A20
    JSR OSBYTE                   ; &0A22  &81: test a particular key
    TYA                          ; &0A25
    ASL A                        ; &0A26
    PLA                          ; &0A27
    TAX                          ; &0A28
    PLA                          ; &0A29
    TAY                          ; &0A2A
    PLA                          ; &0A2B
    BCC tak2                     ; &0A2C
    CPX key_up                   ; &0A2E
    BEQ tak2                     ; &0A30
    CPX key_down                 ; &0A32
    BEQ tak2                     ; &0A34
    CPX key_left                 ; &0A36
    BEQ tak2                     ; &0A38
    CPX key_right                ; &0A3A
    BEQ tak2                     ; &0A3C
    SEC                          ; &0A3E
    RTS                          ; &0A3F
.tak2
    CLC                          ; &0A40
    RTS                          ; &0A41
; Entry: no arguments.
; Exit: waits for a key and returns its code in X.
.select_control_key
    LDX #&FF                     ; &0A42
    LDY #&00                     ; &0A44
.sck1
    JSR test_available_key       ; &0A46
    BCC sck4                     ; &0A49
.sck2
    LDA control_key_name_table, Y ; &0A4B
    INY                          ; &0A4E
    PHA                          ; &0A4F
    AND #&7F                     ; &0A50
    JSR OSWRCH                   ; &0A52
    PLA                          ; &0A55
    BPL sck2                     ; &0A56
.sck3
    JSR test_available_key       ; &0A58
    BCS sck3                     ; &0A5B
    RTS                          ; &0A5D
.sck4
    INY                          ; &0A5E
    LDA control_key_name_table-1, Y ; &0A5F
    BPL sck4                     ; &0A62
    DEX                          ; &0A64
    CPX #&85                     ; &0A65
    BNE sck1                     ; &0A67
    JMP select_control_key       ; &0A69
; Entry: no arguments.
; Exit: prompts for and stores all control keys, then restores the
;         control-key display.
.redefine_controls
    PR MODE$ + TELETEXT$ ; &0A6C
    LDA #&E5                     ; &0A72
    LDX #&01                     ; &0A74
    JSR OSBYTE                   ; &0A76  &E5: read/write Escape key interpretation
    LDA #&00                     ; &0A79
    STA key_up                   ; &0A7B
    STA key_down                 ; &0A7D
    STA key_left                 ; &0A7F
    STA key_right                ; &0A81
    LDX #&B9                     ; &0A83
.rdc1
    JSR test_available_key       ; &0A85
    BCS rdc1                     ; &0A88
    JSR play_default_tone        ; &0A8A
    LDX #&02                     ; &0A8D
.rdc2
    TXA                          ; &0A8F
    PHA                          ; &0A90
    PR CHR$(&83) + CHR$(&9D) + CHR$(&84) + CHR$(&8D) + "           Key definer" + CR$ ; &0A91
    PLA                          ; &0AA6
    TAX                          ; &0AA7
    DEX                          ; &0AA8
    BNE rdc2                     ; &0AA9
    PR CR$ + CR$ + CR$ + CHR$(&81) + "  Press key for" + CR$ + CR$ + CHR$(&83) + "    Up    :" + CHR$(&88) ; &0AAB
    JSR select_control_key       ; &0ACA
    STX key_up                   ; &0ACD
    PR CR$ + CR$ + CHR$(&83) + "    Down  :" + CHR$(&88) ; &0ACF
    JSR select_control_key       ; &0ADE
    STX key_down                 ; &0AE1
    PR CR$ + CR$ + CHR$(&83) + "    Left  :" + CHR$(&88) ; &0AE3
    JSR select_control_key       ; &0AF2
    STX key_left                 ; &0AF5
    PR CR$ + CR$ + CHR$(&83) + "    Right :" + CHR$(&88) ; &0AF7
    JSR select_control_key       ; &0B07
    STX key_right                ; &0B0A
    LDA #&0F                     ; &0B0C
    LDX #&01                     ; &0B0E
    JSR OSBYTE                   ; &0B10  &0F: flush current input buffer
    LDA #&E5                     ; &0B13
    LDX #&00                     ; &0B15
    JSR OSBYTE                   ; &0B17  &E5: read/write Escape key interpretation
    RTS                          ; &0B1A
.break_interceptor
    LDA #&F7                     ; &0B1B
    LDX #&00                     ; &0B1D
    LDY #&00                     ; &0B1F
    JSR OSBYTE                   ; &0B21  &F7: set BREAK interception flag
    LDA #&C8                     ; &0B24
    LDX #&03                     ; &0B26
    LDY #&00                     ; &0B28
    JSR OSBYTE                   ; &0B2A  &C8: set BREAK/Escape actions
    JMP (&FFFC)                  ; &0B2D

; BRK error block: error number and zero-terminated Escape message.
.err_escape
    BRK                          ; &0B30
    EQUB &11, "Escape", 0
.display_error_and_wait_for_key
    LDA #&7E                     ; &0B39
    JSR OSBYTE                   ; &0B3B  &7E: acknowledge Escape
    JSR OSNEWL                   ; &0B3E
    LDY #&01                     ; &0B41
    LDA #&81                     ; &0B43
    JSR OSWRCH                   ; &0B45
.deawfk1
    LDA (mos_error_pointer), Y    ; &0B48
    BEQ deawfk2                  ; &0B4A
    JSR OSWRCH                   ; &0B4C
    INY                          ; &0B4F
    BNE deawfk1                  ; &0B50
.deawfk2
    JSR OSRDCH                   ; &0B52
    BCS err_escape               ; &0B55
    JSR OSNEWL                   ; &0B57
    JMP initialise_game_defaults ; &0B5A
.initialise_machine
    CLD                          ; &0B5D
    LDA #&C8                     ; &0B5E
    LDX #&02                     ; &0B60
    LDY #&00                     ; &0B62
    JSR OSBYTE                   ; &0B64  &C8: set BREAK/Escape actions
    LDA &FFB7                    ; &0B67
    STA default_vector_ptr       ; &0B6A
    LDA &FFB8                    ; &0B6C
    STA default_vector_ptr+1     ; &0B6F
    LDY &FFB6                    ; &0B71
    DEY                          ; &0B74
    SEI                          ; &0B75
.im1
    LDA (default_vector_ptr), Y   ; &0B76
    STA USERV, Y                  ; &0B78  Restore the MOS default vector table
    DEY                          ; &0B7B
    BPL im1                      ; &0B7C
    CLI                          ; &0B7E
    LDA #&F7                     ; &0B7F
    LDX #&00                     ; &0B81
    LDY #&00                     ; &0B83
    JSR OSBYTE                   ; &0B85  &F7: set BREAK interception flag
    LDA #&F8                     ; &0B88
    LDX #<break_interceptor      ; &0B8A
    LDY #&00                     ; &0B8C
    JSR OSBYTE                   ; &0B8E  &F8: set low byte of BREAK interceptor address
    LDA #&F9                     ; &0B91
    LDX #>break_interceptor      ; &0B93
    LDY #&00                     ; &0B95
    JSR OSBYTE                   ; &0B97  &F9: set high byte of BREAK interceptor address
    LDA #&8C                     ; &0B9A
    LDX #&00                     ; &0B9C
    LDY #&00                     ; &0B9E
    JSR OSBYTE                   ; &0BA0  &8C: select tape filing system, default speed
.initialise_game_defaults
    JSR define_envelope          ; &0BA3
    JSR initialise_high_scores   ; &0BA6
    LDA #<display_error_and_wait_for_key ; &0BA9
    STA BRKV                     ; &0BAB
    LDA #>display_error_and_wait_for_key ; &0BAE
    STA BRKV+1                   ; &0BB0
    LDX #&07                     ; &0BB3
.igd1
    LDA initial_control_key_settings, X ; &0BB5
    STA key_up, X                 ; &0BB8  Also initialises &18-&1B
    DEX                          ; &0BBA
    BPL igd1                     ; &0BBB
.show_main_menu
    LDA #&0F                     ; &0BBD
    LDX #&00                     ; &0BBF
    JSR OSBYTE                   ; &0BC1  &0F: flush all buffers
    JSR display_high_scores      ; &0BC4
    PR CR$ + CR$ + "     Press" + CHR$(&88) + "SPACE" + CHR$(&89) + "for another game" + CR$ + CHR$(&88) + "K" + CHR$(&89) + "to define keys," + CHR$(&88) + "          Hi Scores" ; &0BC7
.smm1
{
    inline_text_literal_spaces = TRUE
    PR TAB$ + PROMPT_POS$ + "L" + CHR$(&89) + "to load" + TAB$ + INPUT_POS$ ; &0C08
}
    LDA #&00                     ; &0C1B
    STA control_selection        ; &0C1D
    JSR poll_menu_input          ; &0C1F
    BCC smm2                     ; &0C22
{
    inline_text_literal_spaces = TRUE
    PR TAB$ + PROMPT_POS$ + "S" + CHR$(&89) + "to save" + TAB$ + INPUT_POS$ ; &0C24
}
    JSR poll_menu_input          ; &0C37
    BCS smm1                     ; &0C3A
.smm2
    CMP #&02                     ; &0C3C
    BEQ smm3                     ; &0C3E
    TXA                          ; &0C40
    CMP #&20                     ; &0C41
    BEQ smm6                     ; &0C43
    AND #&DF                     ; &0C45
    CMP #&53                     ; &0C47
    BEQ smm4                     ; &0C49
    CMP #&4C                     ; &0C4B
    BEQ smm5                     ; &0C4D
    CMP #&4B                     ; &0C4F
    BNE smm1                     ; &0C51
    JSR redefine_controls        ; &0C53
    JMP show_main_menu           ; &0C56
.smm3
    STX control_selection        ; &0C59
    JMP smm6                     ; &0C5B
.smm4
    LDA #&00                     ; &0C5E
    JSR transfer_high_scores     ; &0C60
    JMP show_main_menu           ; &0C63
.smm5
    LDA #&FF                     ; &0C66
    JSR transfer_high_scores     ; &0C68
    JMP show_main_menu           ; &0C6B
.smm6
    JMP start_game               ; &0C6E
; Entry: no arguments.
; Exit: carry set means timeout; otherwise A identifies keyboard or
;         joystick input.
.poll_menu_input
    LDX #&14                     ; &0C71
.pmi1
    TXA                          ; &0C73
    PHA                          ; &0C74
    LDA #&81                     ; &0C75
    LDX #&0A                     ; &0C77
    LDY #&00                     ; &0C79
    JSR OSBYTE                   ; &0C7B  &81: read a key with a 10-centisecond timeout
    BCC pmi3                     ; &0C7E
    CPY #&1B                     ; &0C80
    BNE pmi2                     ; &0C82
    LDA #&7E                     ; &0C84
    JSR OSBYTE                   ; &0C86  &7E: acknowledge Escape
.pmi2
    LDA #&80                     ; &0C89
    LDX #&00                     ; &0C8B
    LDY #&00                     ; &0C8D
    JSR OSBYTE                   ; &0C8F  &80: read joystick buttons and ADC status
    TXA                          ; &0C92
    BNE pmi4                     ; &0C93
    PLA                          ; &0C95
    TAX                          ; &0C96
    DEX                          ; &0C97
    BNE pmi1                     ; &0C98
    SEC                          ; &0C9A
    RTS                          ; &0C9B
.pmi3
    PLA                          ; &0C9C
    CLC                          ; &0C9D
    LDA #&01                     ; &0C9E
    RTS                          ; &0CA0
.pmi4
    PLA                          ; &0CA1
    CLC                          ; &0CA2
    LDA #&02                     ; &0CA3
    RTS                          ; &0CA5

; Entry: A is the OSFILE operation.
; Exit: passes the high-score file block to OSFILE; status follows
;         OSFILE.
.transfer_high_scores
    PHA                          ; &0CA6
    PR TX_WINDOW$ + BOUNDS$ + CLS$ ; &0CA7
    LDX #&12                     ; &0CB1
.ths1
    LDA score_file_control_block, X ; &0CB3
    STA &0500, X                  ; &0CB6
    DEX                          ; &0CB9
    BPL ths1                     ; &0CBA
    INX                          ; &0CBC
    LDY #&05                     ; &0CBD
    PLA                          ; &0CBF
    JMP OSFILE                   ; &0CC0

; Filename "SCORE<CR>"
.score_filename
    EQUB "SCORE", &0D

; OSFILE control block used to transfer the score file.
.score_file_control_block
    EQUW score_filename
    EQUD high_scores, &0000, high_scores, high_scores + &0100

; The key-name scan increments Y before indexing this table.
.control_key_name_table
    ; Key codes &FF-&F0.
    HBS "Shift"
    HBS "Ctrl"
    FOR unused_key, 1, 14
        HBS " "
    NEXT
    ; Key codes &EF-&E0.
    HBS "Q"
    HBS "3"
    HBS "4"
    HBS "5"
    HBS "f4"
    HBS "8"
    HBS "f7"
    HBS "-"
    HBS "^"
    HBS "Left"
    FOR unused_key, 1, 6
        HBS " "
    NEXT
    ; Key codes &DF-&D0.
    HBS "f0"
    HBS "W"
    HBS "E"
    HBS "T"
    HBS "7"
    HBS "I"
    HBS "9"
    HBS "0"
    HBS "_"
    HBS "Down"
    FOR unused_key, 1, 6
        HBS " "
    NEXT
    ; Key codes &CF-&C0.
    HBS "1"
    HBS "2"
    HBS "D"
    HBS "R"
    HBS "6"
    HBS "U"
    HBS "O"
    HBS "P"
    HBS "["
    HBS "Up"
    FOR unused_key, 1, 6
        HBS " "
    NEXT
    ; Key codes &BF-&B0.
    HBS "Caps Lock"
    HBS "A"
    HBS "X"
    HBS "F"
    HBS "Y"
    HBS "J"
    HBS "K"
    HBS "@"
    HBS ":"
    HBS "Return"
    FOR unused_key, 1, 6
        HBS " "
    NEXT
    ; Key codes &AF-&A0.
    HBS "Shift Lock"
    HBS "S"
    HBS "C"
    HBS "G"
    HBS "H"
    HBS "N"
    HBS "L"
    HBS ";"
    HBS "]"
    HBS "Delete"
    FOR unused_key, 1, 6
        HBS " "
    NEXT
    ; Key codes &9F-&90.
    HBS "Tab"
    HBS "Z"
    HBS "Space"
    HBS "V"
    HBS "B"
    HBS "M"
    HBS ","
    HBS "."
    HBS "/"
    HBS "Copy"
    FOR unused_key, 1, 6
        HBS " "
    NEXT
    ; Key codes &8F-&86.
    HBS "Escape"
    HBS "f1"
    HBS "f2"
    HBS "f3"
    HBS "f5"
    HBS "f6"
    HBS "f8"
    HBS "f9"
    HBS CHR$(&5C)
    HBS "Right"
; Entry: no arguments.
; Exit: copies the default high-score records into the live table.
.initialise_high_scores
    LDX #&00                     ; &0D9A
.ihs1
    LDY #&00                     ; &0D9C
.ihs2
    LDA initial_high_score_entry, Y ; &0D9E
    STA high_scores, X             ; &0DA1
    INX                          ; &0DA4
    INY                          ; &0DA5
    CPY #high_score_entry_size   ; &0DA6
    BCC ihs2                     ; &0DA8
    TXA                          ; &0DAA
    BNE ihs1                     ; &0DAB
    RTS                          ; &0DAD

; Initial high-score entry, copied to high_scores.
.initial_high_score_entry
    EQUD &1000
    EQUS "Euro-Byte Software"
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00      
; Entry: current score is set.
; Exit: inserts qualifying scores and obtains a name when required.
.insert_high_score
    LDA #&0F                     ; &0DCE
    LDX #&00                     ; &0DD0
    JSR OSBYTE                   ; &0DD2  &0F: flush all buffers
    LDY #>high_scores            ; &0DD5
    STY high_score_ptr+1         ; &0DD7
    LDY #<high_scores            ; &0DD9
    STY high_score_ptr           ; &0DDB
.ins1
    SEC                          ; &0DDD
    LDX #&03                     ; &0DDE
    LDY #&00                     ; &0DE0
.ins2
    LDA score_bcd_0, Y            ; &0DE2
    SBC (high_score_ptr), Y       ; &0DE5
    INY                          ; &0DE7
    DEX                          ; &0DE8
    BNE ins2                     ; &0DE9
    BCS ins3                     ; &0DEB
    JMP ins11                    ; &0DED
.ins3
    LDX #&E0                     ; &0DF0
.ins4
    LDA high_scores, X             ; &0DF2
    STA high_scores + high_score_entry_size, X ; &0DF5
    DEX                          ; &0DF8
    CPX high_score_ptr           ; &0DF9
    BNE ins4                     ; &0DFB
    LDA high_scores, X             ; &0DFD
    STA high_scores + high_score_entry_size, X ; &0E00
    LDY #(high_score_entry_size - 1) ; &0E03
    LDA #&00                     ; &0E05
.ins5
    STA (high_score_ptr), Y       ; &0E07
    DEY                          ; &0E09
    BPL ins5                     ; &0E0A
    LDY #&03                     ; &0E0C
.ins6
    LDA score_bcd_0, Y            ; &0E0E
    STA (high_score_ptr), Y       ; &0E11
    DEY                          ; &0E13
    BPL ins6                     ; &0E14
    LDA high_score_ptr           ; &0E16
    PHA                          ; &0E18
    JSR display_high_scores      ; &0E19
    LDA #>high_scores            ; &0E1C
    STA high_score_ptr+1         ; &0E1E
    PLA                          ; &0E20
    STA high_score_ptr           ; &0E21
    LDA #&1F                     ; &0E23
    JSR OSWRCH                   ; &0E25
    LDA #&09                     ; &0E28
    JSR OSWRCH                   ; &0E2A
    LDA high_score_ptr           ; &0E2D
    LSR A                        ; &0E2F
    LSR A                        ; &0E30
    LSR A                        ; &0E31
    LSR A                        ; &0E32
    CLC                          ; &0E33
    ADC #&05                     ; &0E34
    JSR OSWRCH                   ; &0E36
    LDA #&88                     ; &0E39
    JSR OSWRCH                   ; &0E3B
    LDY #&04                     ; &0E3E
.ins7
    JSR OSRDCH                   ; &0E40
    BCC ins8                     ; &0E43
    TYA                          ; &0E45
    PHA                          ; &0E46
    LDA #&7E                     ; &0E47
    JSR OSBYTE                   ; &0E49  &7E: acknowledge Escape
    PLA                          ; &0E4C
    TAY                          ; &0E4D
    BNE ins7                     ; &0E4E
.ins8
    CMP #&0D                     ; &0E50
    BEQ ins10                    ; &0E52
    CMP #&7F                     ; &0E54
    BNE ins9                     ; &0E56
    CPY #&04                     ; &0E58
    BEQ ins7                     ; &0E5A
    JSR OSWRCH                   ; &0E5C
    LDA #&00                     ; &0E5F
    DEY                          ; &0E61
    STA (high_score_ptr), Y       ; &0E62
    BNE ins7                     ; &0E64
.ins9
    CPY #high_score_entry_size   ; &0E66
    BCS ins7                     ; &0E68
    CMP #&20                     ; &0E6A
    BCC ins7                     ; &0E6C
    CMP #&7E                     ; &0E6E
    BCS ins7                     ; &0E70
    STA (high_score_ptr), Y       ; &0E72
    JSR OSWRCH                   ; &0E74
    INY                          ; &0E77
    BNE ins7                     ; &0E78
.ins10
    RTS                          ; &0E7A
.ins11
    LDA high_score_ptr           ; &0E7B
    CLC                          ; &0E7D
    ADC #high_score_entry_size   ; &0E7E
    STA high_score_ptr           ; &0E80
    BCS ins12                    ; &0E82
    JMP ins1                     ; &0E84
.ins12
    RTS                          ; &0E87

; Entry: A is a packed BCD byte.
; Exit: prints its two digits, suppressing leading zeroes as configured.
.print_bcd_byte
    PHA                          ; &0E88
    LSR A                        ; &0E89
    LSR A                        ; &0E8A
    LSR A                        ; &0E8B
    LSR A                        ; &0E8C
    JSR pbb1                     ; &0E8D
    PLA                          ; &0E90
; Entry: A contains a digit nibble.
; Exit: prints the digit or configured leading character via OSWRCH.
.pbb1
    AND #&0F                     ; &0E91
    BNE pbb2                     ; &0E93
    LDA score_leading_char       ; &0E95
    BNE pbb3                     ; &0E97
.pbb2
    PHA                          ; &0E99
    LDA #&30                     ; &0E9A
    STA score_leading_char       ; &0E9C
    PLA                          ; &0E9E
    ORA #&30                     ; &0E9F
.pbb3
    JMP OSWRCH                   ; &0EA1

; Entry: X is a high-score record offset.
; Exit: prints its four score bytes and leaves X at the name field.
.print_high_score_value
    LDA #&20                     ; &0EA4
    STA score_leading_char       ; &0EA6
    LDY #&04                     ; &0EA8
    TXA                          ; &0EAA
    ORA #&03                     ; &0EAB
    TAX                          ; &0EAD
.phsv1
    LDA high_scores, X             ; &0EAE
    JSR print_bcd_byte           ; &0EB1
    DEX                          ; &0EB4
    DEY                          ; &0EB5
    BNE phsv1                    ; &0EB6
    INX                          ; &0EB8
    INX                          ; &0EB9
    INX                          ; &0EBA
    INX                          ; &0EBB
    INX                          ; &0EBC
    RTS                          ; &0EBD

; Entry: no arguments.
; Exit: prints the high-score table and its names.
.display_high_scores
    PR MODE$ + TELETEXT$ ; &0EBE
    JSR play_default_tone        ; &0EC4
    LDX #&02                     ; &0EC7
.dhs1
    TXA                          ; &0EC9
    PHA                          ; &0ECA
    PR CHR$(&83) + CHR$(&9D) + CHR$(&84) + CHR$(&8D) + "         Hi Score Table" + CR$ ; &0ECB
    PLA                          ; &0EE3
    TAX                          ; &0EE4
    DEX                          ; &0EE5
    BNE dhs1                     ; &0EE6
    PR CR$ + CR$ + CR$ ; &0EE8
    LDX #&00                     ; &0EEF
.dhs2
    JSR print_high_score_value   ; &0EF1
    LDA #&20                     ; &0EF4
    JSR OSWRCH                   ; &0EF6
    TXA                          ; &0EF9
    LSR A                        ; &0EFA
    LSR A                        ; &0EFB
    LSR A                        ; &0EFC
    LSR A                        ; &0EFD
    LSR A                        ; &0EFE
    AND #&03                     ; &0EFF
    TAY                          ; &0F01
    LDA teletext_colour_codes, Y  ; &0F02
    JSR OSWRCH                   ; &0F05
    LDY #&1C                     ; &0F08
.dhs3
    LDA high_scores, X             ; &0F0A
    JSR OSWRCH                   ; &0F0D
    INX                          ; &0F10
    DEY                          ; &0F11
    BNE dhs3                     ; &0F12
    JSR OSNEWL                   ; &0F14
    JSR OSNEWL                   ; &0F17
    TXA                          ; &0F1A
    AND #&E0                     ; &0F1B
    TAX                          ; &0F1D
    BNE dhs2                     ; &0F1E
    RTS                          ; &0F20

; Teletext colour lookup table.
.teletext_colour_codes
    EQUB &81, &83, &85, &86                                 ; &0F21  ....
; Entry: inline text follows the JSR return address; zero terminates it
;         and high bytes encode spaces.
; Exit: prints text and returns after the terminator.
.print_inline
    PLA                          ; &0F25
    STA inline_text_ptr          ; &0F26
    PLA                          ; &0F28
    STA inline_text_ptr+1        ; &0F29
    LDY #&00                     ; &0F2B
.pi1
    INC inline_text_ptr          ; &0F2D
    BNE pi2                      ; &0F2F
    INC inline_text_ptr+1        ; &0F31
.pi2
    LDA (inline_text_ptr), Y      ; &0F33
    BEQ pi5                      ; &0F35
    CMP #&A0                     ; &0F37
    BCC pi4                      ; &0F39
    TAX                          ; &0F3B
    LDA #&20                     ; &0F3C
.pi3
    JSR OSWRCH                   ; &0F3E
    INX                          ; &0F41
    BNE pi3                      ; &0F42
    BEQ pi1                      ; &0F44
.pi4
    JSR OSASCI                   ; &0F46
    BNE pi1                      ; &0F49
.pi5
    LDA inline_text_ptr+1        ; &0F4B
    PHA                          ; &0F4D
    LDA inline_text_ptr          ; &0F4E
    PHA                          ; &0F50
    RTS                          ; &0F51

; OSWORD sound/envelope parameter blocks.
.envelope_0f52
    EQUB &01, &01, &00, &00, &00, &00, &00, &00, &64, &FE, &FE, &FE ; &0F52  ........d...
    EQUB &7E, &1E                                         ; &0F5E  ~.
; Entry: no arguments.
; Exit: submits the game envelope definition to OSWORD.
.define_envelope
    LDX #<envelope_0f52          ; &0F60
    LDY #>envelope_0f52          ; &0F62
    LDA #&08                     ; &0F64
    JMP OSWORD                   ; &0F66  &08: define a sound envelope

; OSWORD sound parameter block.
.sound_parameter_template
    EQUB &01, &00, &01, &00, &00, &00, &06, &00                 ; &0F69  ........

.play_tone
    LDX #&07                     ; &0F71
.pt1
    LDA sound_parameter_template, X ; &0F73
    STA sound_parameter_buffer, X ; &0F76
    DEX                          ; &0F79
    BPL pt1                      ; &0F7A
    STY sound_parameter_buffer+4  ; &0F7C
    LDX #<sound_parameter_buffer ; &0F7F
    LDY #>sound_parameter_buffer ; &0F81
    LDA #&07                     ; &0F83
    JMP OSWORD                   ; &0F85  &07: queue a sound

; Entry: no arguments.
; Exit: submits the default tone block to OSWORD.
.play_default_tone
    LDY #&64                     ; &0F88
    JMP play_tone                ; &0F8A

; Unclassified bytes, including text resembling tokenised BASIC.
    EQUB &20, &6D, &61, &73, &6B, &3D, &A4, &5A, &50, &28, &31, &29 ; &0F8D   mask=.ZP(1)
    EQUB &0D, &03, &2A, &10, &20, &64, &69, &72, &20, &3D, &A4, &5A ; &0F99  ..*. dir =.Z
    EQUB &50, &28, &31, &29, &0D, &03, &34, &10, &20, &42, &4E, &55 ; &0FA5  P(1)..4. BNU
    EQUB &53, &3D, &A4, &5A, &50, &28, &33, &29, &0D, &03, &3E, &10 ; &0FB1  S=.ZP(3)..>.
    EQUB &20, &4D, &45, &4E, &20, &3D, &A4, &5A, &50, &28, &31, &29 ; &0FBD   MEN =.ZP(1)
    EQUB &0D, &03, &48, &1A, &20, &74, &69, &6D, &65, &3D, &A4, &5A ; &0FC9  ..H. time=.Z
    EQUB &50, &28, &31, &29, &3A, &F4, &20, &54, &69, &6D, &65, &6F ; &0FD5  P(1):. Timeo
    EQUB &75, &74, &0D, &03, &52, &10, &20, &54, &4C, &4F, &20, &3D ; &0FE1  ut..R. TLO =
    EQUB &A4, &5A, &50, &28, &31, &29, &0D, &03, &5C, &10, &20, &54 ; &0FED  .ZP(1)..\. T
    EQUB &4D, &44, &20, &3D, &A4, &5A, &50                     ; &0FF9  MD =.ZP
; Start a game: install the timer IRQ, initialise lives and score.
.start_game
    JSR install_game_irq         ; &1000
    LDA #&03                     ; &1003
    STA lives_remaining          ; &1005
    LDY #&00                     ; &1007
    STY stage_set_index          ; &1009
    STY score_bcd_0              ; &100B
    STY score_bcd_1              ; &100D
    STY score_bcd_2              ; &100F
    STY score_bcd_3              ; &1011
    DEY                          ; &1013
    STY sound_enabled            ; &1014
    STY player_animation_offset  ; &1016
    JSR queue_stage_start_sound_effects ; &1018
; Start again at stage 1 after completing a set of stages.
.sg1
    LDA #&01                     ; &101B
    STA current_stage            ; &101D
; Initialise the current stage and its scripted objects.
.sg2
    JSR initialise_stage         ; &101F
    JSR handle_controls          ; &1022
    JSR update_player            ; &1025
    JSR initialise_object_scripts ; &1028
    LDY #&00                     ; &102B
    STY stage_animation_phase    ; &102D
    DEY                          ; &102F
    STY player_animation_offset  ; &1030
; Main game loop: arm the frame timer, update the world and player, then
; check for collisions or a stage exit.
.game_loop
    JSR start_frame_timer        ; &1032  Start the timer for this iteration
    JSR update_stage             ; &1035  Update stage and countdown
    JSR update_scripted_objects  ; &1038  Update scripted objects
    JSR handle_controls          ; &103B  Read controls and handle game options
    JSR update_player            ; &103E  Update the player
    JSR process_nearby_objects   ; &1041  Handle nearby interactive objects
    JSR check_player_status      ; &1044  Check for a collision or stage exit
    LDA player_dead              ; &1047
    BEQ gl2                      ; &1049

; A collision or an exhausted countdown costs a life; restart or end.
.gl1
    JSR animate_player_death     ; &104B
    DEC lives_remaining          ; &104E
    BNE sg2                      ; &1050
    JMP gl5                      ; &1052
; Wait for the timer IRQ unless the countdown has reached zero.
.gl2
    LDA countdown_bcd_0          ; &1055
    ORA countdown_bcd_1          ; &1057
    ORA countdown_bcd_2          ; &1059
    BEQ gl1                      ; &105B
    LDA frame_timer_done         ; &105D
    BEQ gl2                      ; &105F
    LDA stage_exit_target        ; &1061  Negative means no stage exit
    BMI game_loop                ; &1063
    STA current_stage            ; &1065
    SED                          ; &1067  Add the remaining BCD countdown to the score
    CLC                          ; &1068
    LDA countdown_bcd_0          ; &1069
    ADC score_bcd_0              ; &106B
    STA score_bcd_0              ; &106D
    LDA countdown_bcd_1          ; &106F
    ADC score_bcd_1              ; &1071
    STA score_bcd_1              ; &1073
    LDA countdown_bcd_2          ; &1075
    ADC score_bcd_2              ; &1077
    STA score_bcd_2              ; &1079
    CLD                          ; &107B
    INC stage_exit_target        ; &107C  &7F marks the end of a stage set
    BPL sg2                      ; &107E
    LDA #&FA                     ; &1080  Award a life, subject to the limit
    CMP lives_remaining          ; &1082
    LDA #&00                     ; &1084
    ADC lives_remaining          ; &1086
    STA lives_remaining          ; &1088
    LDA frame_timer_period_low   ; &108A  Adjust the timer for the next stage set
    SEC                          ; &108C
    SBC #&28                     ; &108D
    STA frame_timer_period_low   ; &108F
    BCS gl3                      ; &1091
    DEC frame_timer_reload_count ; &1093
.gl3
    INC stage_set_index          ; &1095
    LDA stage_set_index          ; &1097
    CMP #&04                     ; &1099
    BCC gl4                      ; &109B
    LDA #&00                     ; &109D
    STA stage_set_index          ; &109F
.gl4
    JMP sg1                      ; &10A1
; Restore the original IRQ handler, then process the score and return to menu.
.gl5
    JSR restore_system_irq       ; &10A4
    JMP record_high_score_and_show_menu ; &10A7
; Entry: no arguments.
; Exit: saves and replaces the IRQ vector with the game handler.
.install_game_irq
    PHP                          ; &10AA
    SEI                          ; &10AB
    LDA IRQ1V                    ; &10AC
    STA saved_irq1v              ; &10AF
    LDA IRQ1V+1                  ; &10B2
    STA saved_irq1v+1            ; &10B5
    LDA #<frame_timer_irq        ; &10B8
    STA IRQ1V                    ; &10BA
    LDA #>frame_timer_irq        ; &10BD
    STA IRQ1V+1                  ; &10BF
    LDA #&90                     ; &10C2
    STA frame_timer_period_low   ; &10C4
    LDA #&5F                     ; &10C6
    STA frame_timer_period_high  ; &10C8
    LDA #&01                     ; &10CA
    STA frame_timer_reload_count ; &10CC
    PLP                          ; &10CE
    RTS                          ; &10CF
; Entry: no arguments.
; Exit: restores the saved system IRQ vector.
.restore_system_irq
    PHP                          ; &10D0
    SEI                          ; &10D1
    LDA #&40                     ; &10D2
    STA user_via_interrupt_enable ; &10D4
    LDA saved_irq1v              ; &10D7
    STA IRQ1V                    ; &10DA
    LDA saved_irq1v+1            ; &10DD
    STA IRQ1V+1                  ; &10E0
    PLP                          ; &10E3
    RTS                          ; &10E4

; Game data: graphics and tables; subregions not fully classified.
.lives_icon_bitmap
; Lives icon: 4x8 pixels, &10E5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &01, &00                                             ; |.1..|
    EQUB &04, &00                                             ; |.2..|
    EQUB &07, &02                                             ; |131.|
    EQUB &07, &02                                             ; |131.|
    EQUB &09, &08                                             ; |212.|
    EQUB &05, &00                                             ; |.3..|
    EQUB &05, &00                                             ; |.3..|
    EQUB &01, &00                                             ; |.1..|
    END_SPRITE sprite_address, 2, 8
}
; These sprites use the low nibble as a background mask; previews show
; only the pixels supplied by the high nibble.
.object_sprite_table
; Object sprite 0: 8x8 pixels, &10F5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &0F, &0F, &0F, &0F                                     ; |........|
    EQUB &00, &00, &00, &05                                     ; |........|
    EQUB &40, &00, &00, &05                                     ; |.8......|
    EQUB &80, &80, &00, &05                                     ; |8.8.....|
    EQUB &80, &C0, &C0, &85                                     ; |8.88888.|
    EQUB &80, &80, &80, &85                                     ; |8.8.8.8.|
    EQUB &40, &00, &80, &85                                     ; |.8..8.8.|
    EQUB &00, &00, &00, &05                                     ; |........|
    END_SPRITE sprite_address, 4, 8
}
; Object sprite 1: 8x8 pixels, &1115.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00                                     ; |........|
    EQUB &00, &40, &80, &00                                     ; |...88...|
    EQUB &00, &80, &40, &00                                     ; |..8..8..|
    EQUB &40, &00, &00, &80                                     ; |.8....8.|
    EQUB &40, &00, &00, &80                                     ; |.8....8.|
    EQUB &00, &80, &40, &00                                     ; |..8..8..|
    EQUB &00, &40, &80, &00                                     ; |...88...|
    EQUB &00, &00, &00, &00                                     ; |........|
    END_SPRITE sprite_address, 4, 8
}
; Object sprite 2: 8x8 pixels, &1135.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    EQUB &40, &C0, &05, &0F                                     ; |.888....|
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    EQUB &00, &80, &05, &0F                                     ; |..8.....|
    END_SPRITE sprite_address, 4, 8
}
; Object sprite 3: 8x8 pixels, &1155.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &30, &30, &00                                     ; |..4444..|
    EQUB &10, &00, &00, &20                                     ; |.4....4.|
    EQUB &20, &00, &00, &10                                     ; |4......4|
    EQUB &20, &10, &20, &10                                     ; |4..44..4|
    EQUB &20, &10, &20, &10                                     ; |4..44..4|
    EQUB &20, &00, &00, &10                                     ; |4......4|
    EQUB &10, &00, &00, &20                                     ; |.4....4.|
    EQUB &00, &30, &30, &00                                     ; |..4444..|
    END_SPRITE sprite_address, 4, 8
}
; Object sprite 4: 8x8 pixels, &1175.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &C0, &C0, &00                                     ; |.88888..|
    EQUB &40, &10, &40, &20                                     ; |.8.4.84.|
    EQUB &40, &30, &60, &20                                     ; |.844484.|
    EQUB &40, &10, &40, &20                                     ; |.8.4.84.|
    EQUB &40, &10, &40, &20                                     ; |.8.4.84.|
    EQUB &40, &10, &40, &20                                     ; |.8.4.84.|
    EQUB &40, &C0, &C0, &20                                     ; |.888884.|
    EQUB &00, &30, &30, &20                                     ; |..44444.|
    END_SPRITE sprite_address, 4, 8
}
.stage4_object_sprite_a
; Stage 4 sprite: 16x48 pixels, &1195.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &00, &01, &03, &00, &00, &00, &00, &00                     ; |...111..........|
    EQUB &00, &03, &03, &02, &00, &00, &00, &00                     ; |..11111.........|
    EQUB &01, &07, &03, &03, &00, &00, &00, &00                     ; |.1131111........|
    EQUB &01, &0F, &03, &03, &02, &00, &00, &00                     ; |.13311111.......|
    EQUB &01, &0E, &03, &03, &02, &00, &00, &00                     ; |.13211111.......|
    EQUB &01, &0C, &03, &03, &03, &00, &00, &00                     ; |.122111111......|
    EQUB &01, &0D, &03, &03, &03, &00, &00, &00                     ; |.123111111......|
    EQUB &01, &0F, &03, &03, &03, &00, &00, &00                     ; |.133111111......|
    EQUB &01, &0F, &03, &03, &03, &00, &00, &00                     ; |.133111111......|
    EQUB &01, &0F, &03, &03, &03, &02, &00, &00                     ; |.1331111111.....|
    EQUB &01, &0F, &03, &03, &03, &02, &00, &00                     ; |.1331111111.....|
    EQUB &01, &0F, &03, &03, &03, &02, &00, &00                     ; |.1331111111.....|
    EQUB &01, &0F, &03, &03, &02, &03, &00, &00                     ; |.13311111.11....|
    EQUB &01, &0B, &03, &03, &02, &01, &02, &00                     ; |.13111111..11...|
    EQUB &01, &0B, &03, &03, &00, &00, &00, &00                     ; |.1311111........|
    EQUB &01, &03, &00, &03, &00, &00, &00, &00                     ; |.111..11........|
    EQUB &01, &02, &03, &01, &02, &00, &00, &00                     ; |.11.11.11.......|
    EQUB &00, &02, &03, &01, &02, &00, &00, &00                     ; |..1.11.11.......|
    EQUB &00, &02, &03, &01, &02, &00, &00, &00                     ; |..1.11.11.......|
    EQUB &00, &02, &03, &01, &02, &00, &00, &00                     ; |..1.11.11.......|
    EQUB &00, &02, &03, &01, &02, &00, &00, &00                     ; |..1.11.11.......|
    EQUB &00, &02, &03, &01, &02, &00, &00, &00                     ; |..1.11.11.......|
    EQUB &00, &01, &02, &03, &02, &00, &00, &00                     ; |...11.111.......|
    EQUB &02, &03, &02, &03, &02, &00, &00, &00                     ; |1.111.111.......|
    EQUB &03, &03, &01, &03, &02, &00, &00, &00                     ; |1111.1111.......|
    EQUB &01, &02, &03, &03, &02, &00, &00, &00                     ; |.11.11111.......|
    EQUB &03, &01, &03, &03, &02, &00, &00, &00                     ; |11.111111.......|
    EQUB &02, &03, &03, &03, &02, &00, &00, &00                     ; |1.1111111.......|
    EQUB &00, &03, &03, &03, &02, &00, &00, &00                     ; |..1111111.......|
    EQUB &00, &03, &03, &03, &02, &00, &00, &00                     ; |..1111111.......|
    EQUB &00, &03, &03, &03, &02, &00, &00, &00                     ; |..1111111.......|
    EQUB &00, &03, &03, &03, &02, &00, &00, &00                     ; |..1111111.......|
    EQUB &00, &03, &03, &03, &02, &00, &00, &00                     ; |..1111111.......|
    EQUB &00, &03, &03, &03, &02, &00, &00, &00                     ; |..1111111.......|
    EQUB &00, &03, &03, &03, &02, &02, &00, &00                     ; |..1111111.1.....|
    EQUB &00, &03, &03, &03, &02, &03, &00, &00                     ; |..1111111.11....|
    EQUB &00, &03, &03, &03, &02, &01, &02, &00                     ; |..1111111..11...|
    EQUB &00, &03, &03, &03, &02, &00, &02, &00                     ; |..1111111...1...|
    EQUB &01, &03, &03, &03, &02, &01, &03, &00                     ; |.11111111..111..|
    EQUB &01, &03, &03, &03, &02, &01, &03, &00                     ; |.11111111..111..|
    EQUB &01, &03, &03, &03, &03, &00, &02, &00                     ; |.111111111..1...|
    EQUB &01, &03, &03, &03, &03, &00, &00, &00                     ; |.111111111......|
    EQUB &01, &03, &03, &03, &03, &00, &00, &00                     ; |.111111111......|
    EQUB &01, &03, &03, &03, &03, &00, &00, &00                     ; |.111111111......|
    EQUB &03, &03, &03, &03, &03, &02, &00, &00                     ; |11111111111.....|
    EQUB &03, &03, &03, &03, &03, &03, &00, &00                     ; |111111111111....|
    EQUB &03, &03, &03, &03, &03, &03, &02, &00                     ; |1111111111111...|
    END_SPRITE sprite_address, 8, 48
}
.stage4_object_sprite_b
; Stage 4 sprite: 16x48 pixels, &1315.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &00, &01, &02, &00, &00, &01, &02, &00                     ; |...11......11...|
    EQUB &00, &01, &02, &00, &00, &01, &02, &00                     ; |...11......11...|
    EQUB &00, &01, &03, &03, &03, &03, &02, &00                     ; |...1111111111...|
    EQUB &00, &00, &03, &03, &03, &03, &00, &00                     ; |....11111111....|
    EQUB &00, &01, &07, &0B, &07, &0B, &02, &00                     ; |...1133113311...|
    EQUB &00, &03, &0F, &0B, &07, &0F, &03, &00                     ; |..113331133311..|
    EQUB &00, &07, &0C, &0B, &07, &0C, &0B, &00                     ; |..132231132231..|
    EQUB &00, &07, &0C, &0B, &07, &0C, &0B, &00                     ; |..132231132231..|
    EQUB &00, &07, &0F, &0B, &07, &0F, &0B, &00                     ; |..133331133331..|
    EQUB &00, &01, &0F, &0F, &0F, &0F, &02, &00                     ; |...1333333331...|
    EQUB &00, &00, &07, &0F, &0F, &0B, &00, &00                     ; |....13333331....|
    EQUB &00, &00, &07, &0C, &0C, &0B, &00, &00                     ; |....13222231....|
    EQUB &00, &00, &06, &0F, &0F, &09, &00, &00                     ; |....12333321....|
    EQUB &01, &02, &07, &0F, &0F, &0B, &01, &02                     ; |.11.13333331.11.|
    EQUB &03, &03, &01, &0B, &07, &02, &03, &03                     ; |1111.131131.1111|
    EQUB &03, &03, &02, &03, &03, &01, &03, &03                     ; |11111.1111.11111|
    EQUB &03, &03, &03, &01, &02, &03, &03, &03                     ; |111111.11.111111|
    EQUB &03, &03, &03, &02, &01, &03, &03, &03                     ; |1111111..1111111|
    EQUB &03, &03, &03, &03, &03, &03, &03, &03                     ; |1111111111111111|
    EQUB &03, &01, &03, &03, &03, &03, &02, &03                     ; |11.1111111111.11|
    EQUB &03, &01, &03, &03, &03, &03, &02, &03                     ; |11.1111111111.11|
    EQUB &03, &01, &03, &07, &0B, &03, &02, &03                     ; |11.1111331111.11|
    EQUB &03, &01, &03, &07, &0B, &03, &02, &03                     ; |11.1111331111.11|
    EQUB &03, &01, &03, &07, &0B, &03, &02, &03                     ; |11.1111331111.11|
    EQUB &03, &01, &03, &07, &0B, &03, &02, &03                     ; |11.1111331111.11|
    EQUB &07, &00, &03, &07, &0B, &03, &00, &0B                     ; |13..11133111..31|
    EQUB &0F, &00, &03, &07, &0B, &03, &00, &0F                     ; |33..11133111..33|
    EQUB &0F, &0A, &03, &07, &0B, &03, &05, &0F                     ; |333.11133111.333|
    EQUB &0F, &0A, &03, &07, &0B, &03, &05, &0F                     ; |333.11133111.333|
    EQUB &0A, &0A, &03, &03, &03, &03, &05, &05                     ; |3.3.11111111.3.3|
    EQUB &0A, &00, &03, &03, &03, &03, &00, &05                     ; |3...11111111...3|
    EQUB &00, &01, &03, &03, &03, &03, &02, &00                     ; |...1111111111...|
    EQUB &00, &01, &03, &02, &01, &03, &02, &00                     ; |...1111..1111...|
    EQUB &00, &01, &03, &02, &01, &03, &02, &00                     ; |...1111..1111...|
    EQUB &00, &01, &03, &00, &00, &03, &02, &00                     ; |...111....111...|
    EQUB &00, &01, &03, &00, &00, &03, &02, &00                     ; |...111....111...|
    EQUB &00, &01, &03, &00, &00, &03, &02, &00                     ; |...111....111...|
    EQUB &00, &01, &03, &00, &00, &03, &02, &00                     ; |...111....111...|
    EQUB &00, &01, &03, &00, &00, &03, &02, &00                     ; |...111....111...|
    EQUB &00, &01, &03, &02, &01, &03, &02, &00                     ; |...1111..1111...|
    EQUB &00, &01, &03, &02, &01, &03, &02, &00                     ; |...1111..1111...|
    EQUB &00, &01, &03, &02, &01, &03, &02, &00                     ; |...1111..1111...|
    EQUB &00, &01, &03, &00, &00, &03, &02, &00                     ; |...111....111...|
    EQUB &01, &03, &03, &00, &00, &03, &03, &02                     ; |.11111....11111.|
    EQUB &03, &03, &02, &00, &00, &01, &03, &03                     ; |11111......11111|
    EQUB &03, &03, &02, &00, &00, &01, &03, &03                     ; |11111......11111|
    EQUB &03, &03, &00, &00, &00, &00, &03, &03                     ; |1111........1111|
    END_SPRITE sprite_address, 8, 48
}
.player_death_palette
    EQUB &07, &16, &22, &33, &41, &51, &61, &71, &80, &90, &A0, &B0 ; &1495  .."3AQaq....
    EQUB &C5, &D5, &E5, &F5                                 ; &14A1  ....
; Packed staircase-step animation: 16 frames per table, 16 bytes per frame.
; unpack_four_staircase_step_scanlines expands each byte into four consecutive scanlines.
.staircase_step_animation_frames_a
; Frame 0: 8x16 pixels, &14A5.
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
; |.8888888|
; |88888888|
    EQUB &00, &00, &00, &00, &AA, &AB, &00, &03, &00, &17, &17, &FF, &FF, &FF, &FF, &FF
; Frame 1: 8x16 pixels, &14B5.
; |....8888|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
; |.8888888|
    EQUB &00, &00, &00, &00, &EA, &AA, &C0, &00, &00, &05, &05, &FF, &FF, &FF, &FF, &FF
; Frame 2: 8x16 pixels, &14C5.
; |.....888|
; |....8888|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
    EQUB &00, &00, &00, &00, &7A, &AA, &F0, &00, &00, &01, &01, &7F, &BF, &FF, &3F, &FF
; Frame 3: 8x16 pixels, &14D5.
; |.....888|
; |.....888|
; |....8888|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
    EQUB &00, &00, &00, &00, &5E, &AA, &FC, &00, &00, &00, &00, &5F, &AF, &FF, &0F, &FF
; Frame 4: 8x16 pixels, &14E5.
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
    EQUB &00, &00, &01, &55, &7F, &00, &FF, &00, &00, &01, &55, &7F, &03, &FF, &03, &FF
; Frame 5: 8x16 pixels, &14F5.
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
    EQUB &00, &00, &00, &55, &5F, &C0, &FF, &C0, &00, &00, &55, &5F, &00, &FF, &00, &FF
; Frame 6: 8x16 pixels, &1505.
; |......88|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...88888|
; |...88888|
; |..888888|
    EQUB &00, &00, &00, &15, &17, &F0, &FF, &F0, &00, &00, &55, &57, &00, &3F, &00, &3F
; Frame 7: 8x16 pixels, &1515.
; |......88|
; |......88|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...88888|
; |...88888|
    EQUB &00, &00, &00, &05, &05, &FC, &FF, &FC, &00, &00, &55, &55, &00, &0F, &00, &0F
; Frame 8: 8x16 pixels, &1525.
; |......88|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..888888|
    EQUB &00, &00, &00, &17, &17, &FF, &FF, &FF, &00, &00, &AA, &AB, &00, &03, &00, &03
; Frame 9: 8x16 pixels, &1535.
; |......88|
; |......88|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
    EQUB &00, &00, &00, &05, &05, &FF, &FF, &FF, &00, &00, &EA, &AA, &C0, &00, &C0, &00
; Frame 10: 8x16 pixels, &1545.
; |......8.|
; |......88|
; |......88|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
    EQUB &00, &00, &00, &01, &01, &7F, &BF, &FF, &00, &00, &7A, &AA, &F0, &00, &F0, &00
; Frame 11: 8x16 pixels, &1555.
; |......8.|
; |......8.|
; |......88|
; |......88|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
    EQUB &00, &00, &00, &00, &00, &5F, &AF, &FF, &00, &00, &5E, &AA, &FC, &00, &FC, &00
; Frame 12: 8x16 pixels, &1565.
; |.....8..|
; |.....8..|
; |.....8..|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
; |.8......|
; |.8......|
; |.8......|
; |.8......|
    EQUB &00, &00, &00, &01, &55, &7F, &03, &FF, &01, &55, &7F, &00, &FF, &00, &FF, &00
; Frame 13: 8x16 pixels, &1575.
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
; |.8......|
; |.8......|
; |.8......|
    EQUB &00, &00, &00, &00, &55, &5F, &00, &FF, &00, &55, &5F, &C0, &FF, &C0, &FF, &C0
; Frame 14: 8x16 pixels, &1585.
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
; |.8......|
; |.8......|
    EQUB &00, &00, &00, &00, &55, &57, &00, &3F, &00, &15, &17, &F0, &FF, &F0, &FF, &F0
; Frame 15: 8x16 pixels, &1595.
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....888|
; |.....888|
; |....8888|
; |....8888|
; |...88888|
; |...88888|
; |..888888|
; |..888888|
; |.8888888|
; |.8......|
    EQUB &00, &00, &00, &00, &55, &55, &00, &0F, &00, &05, &05, &FC, &FF, &FC, &FF, &FC
.staircase_step_animation_frames_b
; Frame 0: 8x16 pixels, &15A5.
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
; |8888888.|
; |88888888|
    EQUB &00, &03, &55, &57, &00, &00, &00, &00, &FF, &FF, &FF, &FF, &2B, &FF, &00, &2B
; Frame 1: 8x16 pixels, &15B5.
; |8888....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
; |8888888.|
    EQUB &C0, &00, &D5, &55, &00, &00, &00, &00, &FF, &FF, &FF, &FF, &0A, &FF, &00, &0A
; Frame 2: 8x16 pixels, &15C5.
; |888.....|
; |8888....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
    EQUB &F0, &00, &B5, &55, &00, &00, &00, &00, &3F, &FF, &7F, &FF, &02, &BF, &00, &02
; Frame 3: 8x16 pixels, &15D5.
; |888.....|
; |888.....|
; |8888....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |...8....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
    EQUB &FC, &00, &AD, &55, &00, &00, &00, &00, &0F, &FF, &5F, &FF, &00, &AF, &00, &00
; Frame 4: 8x16 pixels, &15E5.
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
    EQUB &FF, &00, &BF, &00, &02, &AA, &00, &00, &03, &FF, &03, &FF, &AA, &BF, &00, &02
; Frame 5: 8x16 pixels, &15F5.
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
    EQUB &FF, &C0, &AF, &C0, &00, &AA, &00, &00, &00, &FF, &00, &FF, &AA, &AF, &00, &00
; Frame 6: 8x16 pixels, &1605.
; |88......|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |88888...|
; |88888...|
; |888888..|
    EQUB &FF, &F0, &2B, &F0, &00, &2A, &00, &00, &00, &3F, &00, &3F, &AA, &AB, &00, &00
; Frame 7: 8x16 pixels, &1615.
; |88......|
; |88......|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |....8...|
; |88888...|
; |88888...|
    EQUB &FF, &FC, &0A, &FC, &00, &0A, &00, &00, &00, &0F, &00, &0F, &AA, &AA, &00, &00
; Frame 8: 8x16 pixels, &1625.
; |88......|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |888888..|
    EQUB &FF, &FF, &2B, &FF, &00, &2B, &00, &00, &00, &03, &00, &03, &55, &57, &00, &00
; Frame 9: 8x16 pixels, &1635.
; |88......|
; |88......|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
    EQUB &FF, &FF, &0A, &FF, &00, &0A, &00, &00, &C0, &00, &C0, &00, &D5, &55, &00, &00
; Frame 10: 8x16 pixels, &1645.
; |.8......|
; |88......|
; |88......|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
    EQUB &7F, &FF, &02, &BF, &00, &02, &00, &00, &F0, &00, &F0, &00, &B5, &55, &00, &00
; Frame 11: 8x16 pixels, &1655.
; |.8......|
; |.8......|
; |88......|
; |88......|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
; |.....8..|
    EQUB &5F, &FF, &00, &AF, &00, &00, &00, &00, &FC, &00, &FC, &00, &AD, &55, &00, &00
; Frame 12: 8x16 pixels, &1665.
; |..8.....|
; |..8.....|
; |..8.....|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
; |......8.|
; |......8.|
; |......8.|
; |......8.|
    EQUB &03, &FF, &AA, &BF, &00, &02, &00, &00, &FF, &00, &FF, &00, &BF, &00, &02, &AA
; Frame 13: 8x16 pixels, &1675.
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
; |......8.|
; |......8.|
; |......8.|
    EQUB &00, &FF, &AA, &AF, &00, &00, &00, &00, &FF, &C0, &FF, &C0, &AF, &C0, &00, &AA
; Frame 14: 8x16 pixels, &1685.
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
; |......8.|
; |......8.|
    EQUB &00, &3F, &AA, &AB, &00, &00, &00, &00, &FF, &F0, &FF, &F0, &2B, &F0, &00, &2A
; Frame 15: 8x16 pixels, &1695.
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |..8.....|
; |888.....|
; |888.....|
; |8888....|
; |8888....|
; |88888...|
; |88888...|
; |888888..|
; |888888..|
; |8888888.|
; |......8.|
    EQUB &00, &0F, &AA, &AA, &00, &00, &00, &00, &FF, &FC, &FF, &FC, &0A, &FC, &00, &0A
.stage2_effect_bitmap
; Stage 2 effect: 16x16 pixels, &16A5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &00, &00, &0C, &0C, &0C, &08, &00, &00                     ; |....2222222.....|
    EQUB &00, &04, &0C, &0C, &0C, &0C, &00, &00                     ; |...222222222....|
    EQUB &00, &0C, &00, &04, &00, &04, &08, &00                     ; |..22...2...22...|
    EQUB &04, &08, &00, &04, &00, &00, &0C, &00                     ; |.22....2....22..|
    EQUB &04, &08, &0C, &04, &04, &08, &0C, &00                     ; |.22.22.2.22.22..|
    EQUB &04, &08, &04, &04, &04, &00, &0C, &00                     ; |.22..2.2.2..22..|
    EQUB &04, &0C, &00, &04, &00, &04, &0C, &00                     ; |.222...2...222..|
    EQUB &00, &0C, &0C, &0C, &0C, &0C, &08, &00                     ; |..22222222222...|
    EQUB &00, &0C, &0C, &04, &04, &0C, &08, &00                     ; |..2222.2.2222...|
    EQUB &00, &04, &08, &04, &00, &0C, &00, &00                     ; |...22..2..22....|
    EQUB &00, &04, &0C, &0C, &0C, &0C, &00, &00                     ; |...222222222....|
    EQUB &00, &04, &04, &04, &04, &04, &00, &00                     ; |...2.2.2.2.2....|
    EQUB &00, &04, &00, &00, &00, &04, &00, &00                     ; |...2.......2....|
    EQUB &00, &04, &08, &08, &08, &0C, &00, &00                     ; |...22.2.2.22....|
    EQUB &00, &00, &0C, &0C, &0C, &08, &00, &00                     ; |....2222222.....|
    END_SPRITE sprite_address, 8, 16
}
.game_palette_values
    EQUB &07, &16, &22, &33, &41, &56, &62, &73, &80, &96, &A2, &B3 ; &1725  .."3AVbs....
    EQUB &C5, &D6, &E2, &F3                                 ; &1731  ....
.staircase_step_background_tile
; Stage background tile: 4x8 pixels, &1735.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &10                                             ; |...4|
    EQUB &00, &10                                             ; |...4|
    EQUB &00, &30                                             ; |..44|
    EQUB &00, &30                                             ; |..44|
    EQUB &10, &30                                             ; |.444|
    EQUB &10, &30                                             ; |.444|
    EQUB &30, &30                                             ; |4444|
    EQUB &30, &30                                             ; |4444|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
.staircase_step_end_tile
; Stage background tile 0: 4x8 pixels, &1745.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &20, &00                                             ; |4...|
    EQUB &20, &00                                             ; |4...|
    EQUB &30, &00                                             ; |44..|
    EQUB &30, &00                                             ; |44..|
    EQUB &30, &20                                             ; |444.|
    EQUB &30, &20                                             ; |444.|
    EQUB &30, &30                                             ; |4444|
    EQUB &30, &30                                             ; |4444|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Stage background tile 1: 4x8 pixels, &1755.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &30, &30                                             ; |4444|
    EQUB &30, &30                                             ; |4444|
    EQUB &10, &30                                             ; |.444|
    EQUB &10, &30                                             ; |.444|
    EQUB &00, &30                                             ; |..44|
    EQUB &00, &30                                             ; |..44|
    EQUB &00, &10                                             ; |...4|
    EQUB &00, &10                                             ; |...4|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Stage background tile 2: 4x8 pixels, &1765.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &30, &30                                             ; |4444|
    EQUB &30, &30                                             ; |4444|
    EQUB &30, &20                                             ; |444.|
    EQUB &30, &20                                             ; |444.|
    EQUB &30, &00                                             ; |44..|
    EQUB &30, &00                                             ; |44..|
    EQUB &20, &00                                             ; |4...|
    EQUB &20, &00                                             ; |4...|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
.stage_background_wide_tile_a
; Stage background tile: 8x8 pixels, &1775.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &F0, &F0, &F0, &50                                     ; |CCCCCC.C|
    EQUB &F0, &F0, &F0, &50                                     ; |CCCCCC.C|
    EQUB &F0, &F0, &F0, &50                                     ; |CCCCCC.C|
    EQUB &00, &00, &00, &00                                     ; |........|
    EQUB &F0, &50, &F0, &F0                                     ; |CC.CCCCC|
    EQUB &F0, &50, &F0, &F0                                     ; |CC.CCCCC|
    EQUB &F0, &50, &F0, &F0                                     ; |CC.CCCCC|
    EQUB &00, &00, &00, &00                                     ; |........|
    END_SCREEN_BITMAP sprite_address, 4, 8
}
.stage_background_wide_tile_b
; Stage background tile: 8x8 pixels, &1795.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &F0, &F0, &A0, &F0                                     ; |CCCCC.CC|
    EQUB &F0, &F0, &50, &F0                                     ; |CCCC.CCC|
    EQUB &F0, &A0, &F0, &F0                                     ; |CCC.CCCC|
    EQUB &00, &00, &00, &00                                     ; |........|
    EQUB &F0, &50, &F0, &F0                                     ; |CC.CCCCC|
    EQUB &F0, &50, &F0, &F0                                     ; |CC.CCCCC|
    EQUB &F0, &50, &F0, &F0                                     ; |CC.CCCCC|
    EQUB &00, &00, &00, &00                                     ; |........|
    END_SCREEN_BITMAP sprite_address, 4, 8
}
.stage_background_narrow_tile
; Stage background tile: 4x8 pixels, &17B5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &F0, &A0                                             ; |CCC.|
    EQUB &F0, &00                                             ; |CC..|
    EQUB &A0, &A0                                             ; |C.C.|
    EQUB &50, &A0                                             ; |.CC.|
    EQUB &F0, &A0                                             ; |CCC.|
    EQUB &F0, &00                                             ; |CC..|
    EQUB &A0, &A0                                             ; |C.C.|
    EQUB &50, &A0                                             ; |.CC.|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
.stage_background_narrow_tile_a
; Stage background tile: 4x8 pixels, &17C5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &F0, &A0                                             ; |CCC.|
    EQUB &F0, &00                                             ; |CC..|
    EQUB &A0, &A0                                             ; |C.C.|
    EQUB &50, &A0                                             ; |.CC.|
    EQUB &F0, &A0                                             ; |CCC.|
    EQUB &F0, &00                                             ; |CC..|
    EQUB &A0, &00                                             ; |C...|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
.stage_background_narrow_tile_b
; Stage background tile: 4x8 pixels, &17D5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &50                                             ; |...C|
    EQUB &00, &F0                                             ; |..CC|
    EQUB &50, &A0                                             ; |.CC.|
    EQUB &00, &00                                             ; |....|
    EQUB &F0, &50                                             ; |CC.C|
    EQUB &F0, &50                                             ; |CC.C|
    EQUB &F0, &50                                             ; |CC.C|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
.status_panel_bitmap_a
; Status panel bitmap: 32x8 pixels, &17E5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &80, &00, &C0, &00, &40, &80, &40, &C0, &00, &C0, &C0, &00, &00, &00, &00; |.88...88...88..888..8888........|
    EQUB &80, &40, &40, &00, &80, &80, &40, &40, &00, &80, &80, &00, &00, &80, &00, &00; |8..8.8..8.8..8.8..8.8.....8.....|
    EQUB &80, &00, &40, &00, &00, &80, &40, &40, &00, &80, &80, &00, &00, &00, &00, &00; |8....8....8..8.8..8.8...........|
    EQUB &40, &80, &40, &00, &00, &80, &40, &40, &C0, &00, &C0, &80, &00, &00, &00, &00; |.88..8....8..8.888..888.........|
    EQUB &00, &40, &40, &00, &00, &80, &40, &40, &40, &00, &80, &00, &00, &00, &00, &00; |...8.8....8..8.8.8..8...........|
    EQUB &80, &40, &40, &00, &80, &80, &40, &40, &00, &80, &80, &00, &00, &80, &00, &00; |8..8.8..8.8..8.8..8.8.....8.....|
    EQUB &40, &80, &00, &C0, &00, &40, &80, &40, &00, &80, &C0, &C0, &00, &00, &00, &00; |.88...88...88..8..8.8888........|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00; |................................|
    END_SCREEN_BITMAP sprite_address, 16, 8
}
.status_panel_bitmap_b
; Status panel bitmap: 32x8 pixels, &1865.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &C0, &80, &00, &C0, &00, &80, &40, &40, &00, &80, &40, &80, &00, &00, &00, &00; |888...88..8..8.8..8..88.........|
    EQUB &80, &40, &40, &00, &80, &80, &40, &40, &00, &80, &80, &40, &00, &80, &00, &00; |8..8.8..8.8..8.8..8.8..8..8.....|
    EQUB &80, &40, &40, &00, &80, &80, &40, &40, &00, &80, &80, &00, &00, &00, &00, &00; |8..8.8..8.8..8.8..8.8...........|
    EQUB &C0, &80, &40, &00, &80, &C0, &40, &40, &00, &80, &40, &80, &00, &00, &00, &00; |888..8..8.88.8.8..8..88.........|
    EQUB &80, &40, &40, &00, &80, &80, &C0, &40, &00, &80, &00, &40, &00, &00, &00, &00; |8..8.8..8.8.88.8..8....8........|
    EQUB &80, &40, &40, &00, &80, &80, &40, &40, &00, &80, &80, &40, &00, &80, &00, &00; |8..8.8..8.8..8.8..8.8..8..8.....|
    EQUB &C0, &80, &00, &C0, &00, &80, &40, &00, &C0, &00, &40, &80, &00, &00, &00, &00; |888...88..8..8..88...88.........|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00; |................................|
    END_SCREEN_BITMAP sprite_address, 16, 8
}
.score_digit_bitmap_table
; Score digit 0: 4x8 pixels, &18E5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &80                                             ; |.88.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 1: 4x8 pixels, &18F5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &00                                             ; |.8..|
    EQUB &C0, &00                                             ; |88..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &C0, &80                                             ; |888.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 2: 4x8 pixels, &1905.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &80                                             ; |.88.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &00, &40                                             ; |...8|
    EQUB &00, &80                                             ; |..8.|
    EQUB &40, &00                                             ; |.8..|
    EQUB &80, &00                                             ; |8...|
    EQUB &C0, &C0                                             ; |8888|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 3: 4x8 pixels, &1915.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &80                                             ; |.88.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &00, &40                                             ; |...8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &00, &40                                             ; |...8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 4: 4x8 pixels, &1925.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &80, &00                                             ; |8...|
    EQUB &80, &00                                             ; |8...|
    EQUB &80, &80                                             ; |8.8.|
    EQUB &80, &80                                             ; |8.8.|
    EQUB &C0, &C0                                             ; |8888|
    EQUB &00, &80                                             ; |..8.|
    EQUB &00, &80                                             ; |..8.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 5: 4x8 pixels, &1935.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &C0, &C0                                             ; |8888|
    EQUB &80, &00                                             ; |8...|
    EQUB &C0, &80                                             ; |888.|
    EQUB &00, &40                                             ; |...8|
    EQUB &00, &40                                             ; |...8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 6: 4x8 pixels, &1945.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &80                                             ; |..8.|
    EQUB &40, &00                                             ; |.8..|
    EQUB &80, &00                                             ; |8...|
    EQUB &C0, &80                                             ; |888.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 7: 4x8 pixels, &1955.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &C0, &C0                                             ; |8888|
    EQUB &00, &40                                             ; |...8|
    EQUB &00, &80                                             ; |..8.|
    EQUB &40, &00                                             ; |.8..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &40, &00                                             ; |.8..|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 8: 4x8 pixels, &1965.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &80                                             ; |.88.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &80                                             ; |.88.|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
; Score digit 9: 4x8 pixels, &1975.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &40, &80                                             ; |.88.|
    EQUB &80, &40                                             ; |8..8|
    EQUB &80, &40                                             ; |8..8|
    EQUB &40, &C0                                             ; |.888|
    EQUB &00, &40                                             ; |...8|
    EQUB &00, &80                                             ; |..8.|
    EQUB &40, &00                                             ; |.8..|
    EQUB &00, &00                                             ; |....|
    END_SCREEN_BITMAP sprite_address, 2, 8
}
.stage_background_feature_bitmap
; Stage background bitmap: 16x8 pixels, &1985.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &F0, &50, &F0, &F0, &F0, &50, &F0, &F0                     ; |CC.CCCCCCC.CCCCC|
    EQUB &F0, &50, &F0, &F0, &F0, &50, &F0, &F0                     ; |CC.CCCCCCC.CCCCC|
    EQUB &F0, &50, &00, &00, &00, &00, &F0, &F0                     ; |CC.C........CCCC|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &F0, &A0, &00, &00, &00, &00, &00, &F0                     ; |CCC...........CC|
    EQUB &F0, &00, &00, &00, &00, &00, &00, &50                     ; |CC.............C|
    EQUB &A0, &A0, &00, &00, &00, &00, &00, &50                     ; |C.C............C|
    EQUB &50, &A0, &00, &00, &00, &00, &00, &00                     ; |.CC.............|
    END_SCREEN_BITMAP sprite_address, 8, 8
}
.player_sprite_table
; Player sprite 0: 8x16 pixels, &19C5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &07, &0B, &00                                     ; |..1331..|
    EQUB &00, &07, &0B, &00                                     ; |..1331..|
    EQUB &00, &07, &0B, &00                                     ; |..1331..|
    EQUB &00, &07, &0B, &00                                     ; |..1331..|
    EQUB &00, &09, &06, &00                                     ; |..2112..|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 1: 8x16 pixels, &1A05.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &07, &02, &00                                     ; |..131...|
    EQUB &00, &07, &02, &00                                     ; |..131...|
    EQUB &01, &05, &0B, &08                                     ; |.1.3312.|
    EQUB &01, &05, &0B, &00                                     ; |.1.331..|
    EQUB &08, &01, &02, &00                                     ; |2..11...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0F, &00                                     ; |...333..|
    EQUB &00, &05, &05, &00                                     ; |...3.3..|
    EQUB &00, &05, &05, &00                                     ; |...3.3..|
    EQUB &00, &05, &01, &00                                     ; |...3.1..|
    EQUB &00, &05, &00, &00                                     ; |...3....|
    EQUB &00, &01, &00, &00                                     ; |...1....|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 2: 8x16 pixels, &1A45.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &07, &02, &00                                     ; |..131...|
    EQUB &00, &07, &03, &00                                     ; |..1311..|
    EQUB &01, &05, &0B, &02                                     ; |.1.3311.|
    EQUB &01, &05, &0A, &06                                     ; |.1.33.12|
    EQUB &08, &01, &02, &00                                     ; |2..11...|
    EQUB &00, &05, &0F, &00                                     ; |...333..|
    EQUB &00, &0F, &0F, &00                                     ; |..3333..|
    EQUB &00, &0A, &05, &00                                     ; |..3..3..|
    EQUB &05, &00, &01, &00                                     ; |.3...1..|
    EQUB &05, &00, &00, &00                                     ; |.3......|
    EQUB &01, &00, &00, &00                                     ; |.1......|
    EQUB &00, &00, &00, &00                                     ; |........|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 3: 8x16 pixels, &1A85.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &07, &02, &00                                     ; |..131...|
    EQUB &01, &07, &03, &00                                     ; |.11311..|
    EQUB &01, &05, &0B, &06                                     ; |.1.33112|
    EQUB &00, &07, &0A, &02                                     ; |..133.1.|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &05, &0F, &00                                     ; |...333..|
    EQUB &00, &0F, &0F, &00                                     ; |..3333..|
    EQUB &00, &0A, &00, &0A                                     ; |..3...3.|
    EQUB &05, &00, &00, &0A                                     ; |.3....3.|
    EQUB &05, &00, &00, &02                                     ; |.3....1.|
    EQUB &0A, &00, &00, &00                                     ; |3.......|
    EQUB &02, &00, &00, &00                                     ; |1.......|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 4: 8x16 pixels, &1AC5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &07, &0B, &00                                     ; |..1331..|
    EQUB &01, &07, &0B, &02                                     ; |.113311.|
    EQUB &01, &05, &0A, &02                                     ; |.1.33.1.|
    EQUB &08, &05, &0A, &04                                     ; |2..33..2|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &00, &0A, &00                                     ; |....3...|
    EQUB &00, &00, &0A, &00                                     ; |....3...|
    EQUB &00, &00, &02, &00                                     ; |....1...|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 5: 8x16 pixels, &1B05.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &07, &0B, &00                                     ; |..1331..|
    EQUB &01, &07, &0B, &02                                     ; |.113311.|
    EQUB &01, &05, &0A, &02                                     ; |.1.33.1.|
    EQUB &08, &05, &0A, &04                                     ; |2..33..2|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &05, &00, &00                                     ; |...3....|
    EQUB &00, &05, &00, &00                                     ; |...3....|
    EQUB &00, &01, &00, &00                                     ; |...1....|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 6: 8x16 pixels, &1B45.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &01, &0B, &00                                     ; |...131..|
    EQUB &08, &03, &0B, &02                                     ; |2.11311.|
    EQUB &01, &07, &0A, &02                                     ; |.1133.1.|
    EQUB &00, &05, &0A, &04                                     ; |...33..2|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &00, &0A, &0A, &00                                     ; |..3.3...|
    EQUB &00, &0A, &0A, &00                                     ; |..3.3...|
    EQUB &00, &02, &0A, &00                                     ; |..1.3...|
    EQUB &00, &00, &0A, &00                                     ; |....3...|
    EQUB &00, &00, &02, &00                                     ; |....1...|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 7: 8x16 pixels, &1B85.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &01, &0B, &00                                     ; |...131..|
    EQUB &00, &03, &0B, &02                                     ; |..11311.|
    EQUB &01, &07, &0A, &02                                     ; |.1133.1.|
    EQUB &09, &05, &0A, &02                                     ; |21.33.1.|
    EQUB &00, &01, &02, &08                                     ; |...11.2.|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &00, &0A, &0F, &00                                     ; |..3.33..|
    EQUB &00, &02, &05, &00                                     ; |..1..3..|
    EQUB &00, &00, &00, &0A                                     ; |......3.|
    EQUB &00, &00, &00, &02                                     ; |......1.|
    EQUB &00, &00, &00, &00                                     ; |........|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 8: 8x16 pixels, &1BC5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &01, &0B, &00                                     ; |...131..|
    EQUB &09, &03, &0B, &02                                     ; |2111311.|
    EQUB &01, &07, &0A, &02                                     ; |.1133.1.|
    EQUB &00, &05, &0B, &00                                     ; |...331..|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &05, &0A, &0F, &00                                     ; |.33.33..|
    EQUB &05, &00, &05, &0A                                     ; |.3...33.|
    EQUB &05, &00, &00, &0A                                     ; |.3....3.|
    EQUB &01, &00, &00, &05                                     ; |.1.....3|
    EQUB &00, &00, &00, &01                                     ; |.......1|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 9: 8x16 pixels, &1C05.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &01, &0C, &00                                     ; |...122..|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &01, &03, &00                                     ; |...111..|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 10: 8x16 pixels, &1C45.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &01, &0C, &00                                     ; |...122..|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &07, &03, &00                                     ; |..1311..|
    EQUB &04, &07, &0B, &08                                     ; |.213312.|
    EQUB &04, &01, &02, &08                                     ; |.2.11.2.|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &00, &0A, &0F, &00                                     ; |..3.33..|
    EQUB &05, &00, &05, &00                                     ; |.3...3..|
    EQUB &05, &00, &05, &00                                     ; |.3...3..|
    EQUB &01, &00, &01, &02                                     ; |.1...11.|
    EQUB &00, &02, &00, &00                                     ; |..1.....|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 11: 8x16 pixels, &1C85.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &01, &0C, &00                                     ; |...122..|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &01, &0A, &00                                     ; |...13...|
    EQUB &00, &03, &0A, &00                                     ; |..113...|
    EQUB &04, &07, &0B, &00                                     ; |.21331..|
    EQUB &04, &05, &0B, &08                                     ; |.2.3312.|
    EQUB &00, &01, &02, &08                                     ; |...11.2.|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &00, &0A, &0F, &00                                     ; |..3.33..|
    EQUB &05, &00, &05, &0A                                     ; |.3...33.|
    EQUB &05, &00, &00, &0A                                     ; |.3....3.|
    EQUB &01, &00, &00, &0A                                     ; |.1....3.|
    EQUB &00, &02, &00, &03                                     ; |..1...11|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 12: 8x16 pixels, &1CC5.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &0C, &02, &00                                     ; |..221...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &01, &08, &00                                     ; |...12...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &03, &02, &00                                     ; |..111...|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 13: 8x16 pixels, &1D05.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &0C, &02, &00                                     ; |..221...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &01, &0B, &00                                     ; |...131..|
    EQUB &00, &07, &0B, &08                                     ; |..13312.|
    EQUB &04, &03, &02, &08                                     ; |.2111.2.|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &00, &0A, &0F, &00                                     ; |..3.33..|
    EQUB &05, &0A, &05, &00                                     ; |.33..3..|
    EQUB &05, &00, &00, &0A                                     ; |.3....3.|
    EQUB &05, &00, &00, &02                                     ; |.3....1.|
    EQUB &03, &00, &01, &00                                     ; |11...1..|
    END_SPRITE sprite_address, 4, 16
}
; Player sprite 14: 8x16 pixels, &1D45.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &01, &02, &00                                     ; |...11...|
    EQUB &00, &04, &02, &00                                     ; |...21...|
    EQUB &00, &0C, &02, &00                                     ; |..221...|
    EQUB &00, &04, &08, &00                                     ; |...22...|
    EQUB &00, &05, &02, &00                                     ; |...31...|
    EQUB &00, &07, &03, &00                                     ; |..1311..|
    EQUB &04, &07, &0B, &02                                     ; |.213311.|
    EQUB &04, &05, &0A, &06                                     ; |.2.33.12|
    EQUB &00, &01, &02, &04                                     ; |...11..2|
    EQUB &00, &05, &0A, &00                                     ; |...33...|
    EQUB &00, &0F, &0A, &00                                     ; |..333...|
    EQUB &00, &0A, &0F, &00                                     ; |..3.33..|
    EQUB &05, &0A, &05, &00                                     ; |.33..3..|
    EQUB &05, &00, &00, &0A                                     ; |.3....3.|
    EQUB &05, &00, &00, &02                                     ; |.3....1.|
    EQUB &03, &00, &01, &00                                     ; |11...1..|
    END_SPRITE sprite_address, 4, 16
}
.stage4_background_bitmap_a
; Stage 4 background bitmap: 16x24 pixels, &1D85.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &40, &C0, &C0, &C0, &C0, &C0, &C0, &80                     ; |.88888888888888.|
    EQUB &40, &80, &00, &00, &00, &00, &40, &80                     ; |.88..........88.|
    EQUB &40, &40, &00, &40, &80, &00, &80, &80                     ; |.8.8...88...8.8.|
    EQUB &40, &00, &80, &80, &40, &40, &00, &80                     ; |.8..8.8..8.8..8.|
    EQUB &40, &00, &40, &00, &00, &80, &00, &80                     ; |.8...8....8...8.|
    EQUB &40, &00, &C0, &C0, &C0, &C0, &00, &80                     ; |.8..88888888..8.|
    EQUB &40, &40, &40, &00, &00, &80, &80, &80                     ; |.8.8.8....8.8.8.|
    EQUB &40, &40, &40, &80, &40, &80, &80, &80                     ; |.8.8.88..88.8.8.|
    EQUB &40, &40, &40, &40, &80, &80, &80, &80                     ; |.8.8.8.88.8.8.8.|
    EQUB &40, &40, &40, &40, &80, &80, &80, &80                     ; |.8.8.8.88.8.8.8.|
    EQUB &40, &40, &40, &80, &40, &80, &80, &80                     ; |.8.8.88..88.8.8.|
    EQUB &40, &40, &40, &80, &40, &80, &80, &80                     ; |.8.8.88..88.8.8.|
    EQUB &40, &40, &40, &40, &80, &80, &80, &80                     ; |.8.8.8.88.8.8.8.|
    EQUB &40, &40, &40, &40, &80, &80, &80, &80                     ; |.8.8.8.88.8.8.8.|
    EQUB &40, &40, &40, &80, &40, &80, &80, &80                     ; |.8.8.88..88.8.8.|
    EQUB &40, &40, &40, &00, &00, &80, &80, &80                     ; |.8.8.8....8.8.8.|
    EQUB &40, &00, &C0, &C0, &C0, &C0, &00, &80                     ; |.8..88888888..8.|
    EQUB &40, &00, &40, &00, &00, &80, &00, &80                     ; |.8...8....8...8.|
    EQUB &40, &00, &80, &80, &40, &40, &00, &80                     ; |.8..8.8..8.8..8.|
    EQUB &40, &40, &00, &40, &80, &00, &80, &80                     ; |.8.8...88...8.8.|
    EQUB &40, &80, &00, &00, &00, &00, &40, &80                     ; |.88..........88.|
    EQUB &40, &C0, &C0, &C0, &C0, &C0, &C0, &80                     ; |.88888888888888.|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    END_SCREEN_BITMAP sprite_address, 8, 24
}
.stage4_background_bitmap_b
; Stage 4 background bitmap: 16x24 pixels, &1E45.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &40, &80, &00, &00, &00                     ; |.......88.......|
    EQUB &00, &00, &40, &C0, &C0, &80, &00, &00                     ; |.....888888.....|
    EQUB &00, &00, &C0, &C0, &C0, &C0, &00, &00                     ; |....88888888....|
    EQUB &00, &40, &C0, &C0, &C0, &C0, &80, &00                     ; |...8888888888...|
    EQUB &00, &C0, &80, &40, &80, &40, &C0, &00                     ; |..888..88..888..|
    EQUB &00, &C0, &80, &40, &80, &40, &C0, &00                     ; |..888..88..888..|
    EQUB &40, &C0, &80, &40, &80, &40, &C0, &80                     ; |.8888..88..8888.|
    EQUB &40, &C0, &80, &40, &80, &40, &C0, &80                     ; |.8888..88..8888.|
    EQUB &40, &C0, &80, &00, &00, &40, &C0, &80                     ; |.8888......8888.|
    EQUB &40, &C0, &80, &00, &00, &40, &C0, &80                     ; |.8888......8888.|
    EQUB &40, &C0, &80, &40, &80, &40, &C0, &80                     ; |.8888..88..8888.|
    EQUB &40, &C0, &80, &40, &80, &40, &C0, &80                     ; |.8888..88..8888.|
    EQUB &00, &C0, &80, &40, &80, &40, &C0, &00                     ; |..888..88..888..|
    EQUB &00, &C0, &80, &40, &80, &40, &C0, &00                     ; |..888..88..888..|
    EQUB &00, &40, &C0, &C0, &C0, &C0, &80, &00                     ; |...8888888888...|
    EQUB &00, &00, &C0, &C0, &C0, &C0, &00, &00                     ; |....88888888....|
    EQUB &00, &00, &40, &C0, &C0, &80, &00, &00                     ; |.....888888.....|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &40, &C0, &C0, &C0, &C0, &C0, &C0, &80                     ; |.88888888888888.|
    EQUB &40, &C0, &C0, &C0, &C0, &C0, &C0, &80                     ; |.88888888888888.|
    EQUB &40, &C0, &C0, &C0, &C0, &C0, &C0, &80                     ; |.88888888888888.|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0                     ; |8888888888888888|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    END_SCREEN_BITMAP sprite_address, 8, 24
}
.stage4_background_bitmap_c
; Stage 4 background bitmap: 24x24 pixels, &1F05.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &40, &80, &00, &00, &00, &00, &00     ; |...........88...........|
    EQUB &00, &40, &00, &00, &00, &C0, &C0, &00, &00, &00, &80, &00     ; |...8......8888......8...|
    EQUB &00, &C0, &80, &00, &00, &C0, &C0, &00, &00, &40, &C0, &00     ; |..888.....8888.....888..|
    EQUB &00, &C0, &80, &00, &00, &C0, &C0, &00, &00, &40, &C0, &00     ; |..888.....8888.....888..|
    EQUB &00, &40, &00, &00, &00, &40, &80, &00, &00, &00, &80, &00     ; |...8.......88.......8...|
    EQUB &00, &40, &00, &00, &00, &40, &80, &00, &00, &00, &80, &00     ; |...8.......88.......8...|
    EQUB &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0     ; |888888888888888888888888|
    EQUB &00, &40, &00, &00, &00, &40, &80, &00, &00, &00, &80, &00     ; |...8.......88.......8...|
    EQUB &00, &40, &00, &00, &00, &C0, &C0, &00, &00, &00, &80, &00     ; |...8......8888......8...|
    EQUB &00, &40, &00, &00, &40, &40, &80, &80, &00, &00, &80, &00     ; |...8.....8.88.8.....8...|
    EQUB &00, &40, &00, &00, &80, &40, &80, &40, &00, &00, &80, &00     ; |...8....8..88..8....8...|
    EQUB &00, &40, &00, &40, &00, &40, &80, &00, &80, &00, &80, &00     ; |...8...8...88...8...8...|
    EQUB &80, &40, &00, &80, &00, &40, &80, &00, &40, &00, &80, &40     ; |8..8..8....88....8..8..8|
    EQUB &40, &40, &40, &00, &00, &40, &80, &00, &00, &80, &80, &80     ; |.8.8.8.....88.....8.8.8.|
    EQUB &00, &C0, &80, &00, &00, &40, &80, &00, &00, &40, &C0, &00     ; |..888......88......888..|
    EQUB &40, &40, &40, &00, &00, &40, &80, &00, &00, &80, &80, &80     ; |.8.8.8.....88.....8.8.8.|
    EQUB &80, &40, &00, &80, &00, &40, &80, &00, &40, &00, &80, &40     ; |8..8..8....88....8..8..8|
    EQUB &00, &40, &00, &40, &00, &40, &80, &00, &80, &00, &80, &00     ; |...8...8...88...8...8...|
    EQUB &00, &40, &00, &00, &80, &40, &80, &40, &00, &00, &80, &00     ; |...8....8..88..8....8...|
    EQUB &00, &40, &00, &00, &40, &40, &80, &80, &00, &00, &80, &00     ; |...8.....8.88.8.....8...|
    EQUB &00, &40, &00, &00, &00, &C0, &C0, &00, &00, &00, &80, &00     ; |...8......8888......8...|
    EQUB &00, &40, &00, &00, &00, &40, &80, &00, &00, &00, &80, &00     ; |...8.......88.......8...|
    EQUB &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0, &C0     ; |888888888888888888888888|
    EQUB &00, &40, &00, &00, &00, &40, &80, &00, &00, &00, &80, &00     ; |...8.......88.......8...|
    END_SCREEN_BITMAP sprite_address, 12, 24
}
.stage4_background_tile
; Stage 4 background tile, repeated vertically: 16x8 pixels, &2025.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &40, &C0, &C0, &40, &C0, &C0, &40, &80                     ; |.88888.88888.88.|
    EQUB &40, &C0, &C0, &40, &C0, &C0, &40, &80                     ; |.88888.88888.88.|
    EQUB &40, &C0, &C0, &40, &C0, &C0, &40, &80                     ; |.88888.88888.88.|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00                     ; |................|
    EQUB &40, &80, &C0, &C0, &80, &C0, &C0, &80                     ; |.88.88888.88888.|
    EQUB &40, &80, &C0, &C0, &80, &C0, &C0, &80                     ; |.88.88888.88888.|
    EQUB &40, &80, &C0, &C0, &80, &C0, &C0, &80                     ; |.88.88888.88888.|
    END_SCREEN_BITMAP sprite_address, 8, 8
}
; Embedded copyright text, &2065.
    EQUB &28, &43, &29, &20, &41, &6E, &64, &72, &65, &77, &20, &41
    EQUB &72, &6D, &73, &74, &72, &6F, &6E, &67, &20, &61, &6E, &64
    EQUB &20, &4E, &69, &67, &65, &6C, &20, &57, &61, &6C, &6B, &65
    EQUB &72, &2C, &20, &66, &6F, &72, &20, &45, &75, &72, &6F, &62
    EQUB &79, &74, &65, &20, &31, &39, &38, &34
; Entry: work_x and work_y contain screen coordinates.
; Exit: screen_ptr addresses the pixel byte and screen_x_low_bit records
;         its horizontal position.
.calculate_screen_address
    LDA #&00                     ; &209D
    STA scratch_a                ; &209F
    STA screen_x_low_bit         ; &20A1
    STA screen_ptr+1             ; &20A3
    LSR work_x                   ; &20A5
    ROL screen_x_low_bit         ; &20A7
    LDA work_x                   ; &20A9
    ASL A                        ; &20AB
    ASL A                        ; &20AC
    ROL screen_ptr+1             ; &20AD
    ASL A                        ; &20AF
    ROL screen_ptr+1             ; &20B0
    STA screen_ptr               ; &20B2
    LDA work_y                   ; &20B4
    AND #&07                     ; &20B6
    ORA screen_ptr               ; &20B8
    STA screen_ptr               ; &20BA
    LDA work_y                   ; &20BC
    AND #&F8                     ; &20BE
    LSR A                        ; &20C0
    LSR A                        ; &20C1
    STA scratch_b                ; &20C2
    ADC screen_ptr+1             ; &20C4
    STA screen_ptr+1             ; &20C6
    LSR scratch_b                ; &20C8
    LSR scratch_b                ; &20CA
    ROR scratch_a                ; &20CC
    LDA screen_ptr               ; &20CE
    ADC scratch_a                ; &20D0
    STA screen_ptr               ; &20D2
    LDA screen_ptr+1             ; &20D4
    ADC scratch_b                ; &20D6
    ADC #>screen_base            ; &20D8
    STA screen_ptr+1             ; &20DA
    RTS                          ; &20DC
; Entry: A is the value to scale.
; Exit: A is shifted left six bits; carry is the last bit shifted out.
.shift_a_left_six
    ASL A                        ; &20DD
; Entry: A is the value to scale.
; Exit: A is shifted left five bits; carry is the last bit shifted out.
.shift_a_left_five
    ASL A                        ; &20DE
; Entry: A is the value to scale.
; Exit: A is shifted left four bits; carry is the last bit shifted out.
.shift_a_left_four
    ASL A                        ; &20DF
    ASL A                        ; &20E0
    ASL A                        ; &20E1
    ASL A                        ; &20E2
    RTS                          ; &20E3
; Configure the display and clear screen memory from &4280 to &7FFF.
; Entry: no arguments.
; Exit: configures the display and clears the playfield memory.
.configure_display_and_clear_playfield
    LDX #&0D                     ; &20E4
.cdcp1
    LDA crtc_register_values, X   ; &20E6
    STX crtc_register_select     ; &20E9
    STA crtc_register_data       ; &20EC
    DEX                          ; &20EF
    BPL cdcp1                    ; &20F0
    LDA #&9A                     ; &20F2
    LDX #&14                     ; &20F4
    JSR OSBYTE                   ; &20F6  &9A: write video ULA control register
    LDY #<(screen_base + screen_row_bytes) ; &20F9
    STY screen_ptr               ; &20FB
    LDA #>(screen_base + screen_row_bytes) ; &20FD
    STA screen_ptr+1             ; &20FF
    LDY #&00                     ; &2101
    TYA                          ; &2103
.cdcp2
    STA (screen_ptr), Y           ; &2104
    DEY                          ; &2106
    BNE cdcp2                    ; &2107
    INC screen_ptr+1             ; &2109
    BPL cdcp2                    ; &210B
    RTS                          ; &210D

; Fourteen CRTC register values.
.crtc_register_values
    EQUB &7F, &50, &62, &28, &26, &00, &18, &1F, &00, &07, &67, &08 ; &210E  .Pb(&.....g.
    EQUB &08, &50                                         ; &211A  .P
; Entry: frame_count selects the compressed frame.
; Exit: expands its staircase data into the working buffers.
.unpack_staircase_step_frames
    LDA #>&0500                  ; &211C
    STA scratch_ptr+1            ; &211E
    LDY #&00                     ; &2120
    LDA frame_count              ; &2122
    ASL A                        ; &2124
    ASL A                        ; &2125
    ASL A                        ; &2126
    ASL A                        ; &2127
    TAX                          ; &2128
.ussf1
    LDA #<&0500                  ; &2129
    STA scratch_ptr              ; &212B
    TYA                          ; &212D
    PHA                          ; &212E
    LDA staircase_step_animation_frames_a, X ; &212F
    JSR unpack_four_staircase_step_scanlines ; &2132
    PLA                          ; &2135
    TAY                          ; &2136
    LDA #<&0540                  ; &2137
    STA scratch_ptr              ; &2139
    LDA staircase_step_animation_frames_b, X ; &213B
    JSR unpack_four_staircase_step_scanlines ; &213E
    INX                          ; &2141
    CPY #&40                     ; &2142
    BCC ussf1                    ; &2144
    RTS                          ; &2146
; Entry: A is packed scanline data; X and Y identify source and
;         destination positions.
; Exit: writes four expanded scanlines and advances Y.
.unpack_four_staircase_step_scanlines
    STA scratch_a                ; &2147
    TXA                          ; &2149
    PHA                          ; &214A
    LDX #&04                     ; &214B
.ufsss1
    ASL scratch_a                ; &214D
    ROL A                        ; &214F
    ASL scratch_a                ; &2150
    ROL A                        ; &2152
    JSR shift_a_left_six         ; &2153
    STA (scratch_ptr), Y          ; &2156
    INY                          ; &2158
    DEX                          ; &2159
    BNE ufsss1                   ; &215A
    PLA                          ; &215C
    TAX                          ; &215D
    RTS                          ; &215E
; Entry: work_x/work_y identify the step and screen_ptr is prepared.
; Exit: draws the right end using the right-end buffer.
.draw_staircase_step_right_end
    LDA #<&0540                  ; &215F
    STA scratch_ptr              ; &2161
    LDA #>&0540                  ; &2163
    STA scratch_ptr+1            ; &2165
    BNE draw_staircase_step_end  ; &2167
; Entry: work_x/work_y identify the step and screen_ptr is prepared.
; Exit: draws the left end using the left-end buffer.
.draw_staircase_step_left_end
    LDA #<&0500                  ; &2169
    STA scratch_ptr              ; &216B
    LDA #>&0500                  ; &216D
    STA scratch_ptr+1            ; &216F
.draw_staircase_step_end
    LDY #&1F                     ; &2171
    LDX #&02                     ; &2173
.dsse1
    LDA (screen_ptr), Y           ; &2175
    AND #&3F                     ; &2177
    ORA (scratch_ptr), Y          ; &2179
    STA (screen_ptr), Y           ; &217B
    DEY                          ; &217D
    BPL dsse1                    ; &217E
    LDA #&20                     ; &2180
    CLC                          ; &2182
    ADC scratch_ptr              ; &2183
    STA scratch_ptr              ; &2185
    BCC dsse2                    ; &2187
    INC scratch_ptr+1            ; &2189
.dsse2
    JSR advance_screen_character_row ; &218B
    LDY #&1F                     ; &218E
    DEX                          ; &2190
    BNE dsse1                    ; &2191
    RTS                          ; &2193
; Entry: A is the high-nibble pattern, X is the column count, and
;         screen_ptr is the destination.
; Exit: fills the columns and consumes X.
.fill_screen_high_bits_across_columns
    STA scratch_a                ; &2194
    LDY #&00                     ; &2196
.fshbac1
    LDA (screen_ptr), Y           ; &2198
    AND #&3F                     ; &219A
    ORA scratch_a                ; &219C
    STA (screen_ptr), Y           ; &219E
    CLC                          ; &21A0
    LDA screen_ptr               ; &21A1
    ADC #&08                     ; &21A3
    STA screen_ptr               ; &21A5
    BCC fshbac2                  ; &21A7
    INC screen_ptr+1             ; &21A9
.fshbac2
    DEX                          ; &21AB
    BNE fshbac1                  ; &21AC
    RTS                          ; &21AE
; Entry: staircase step geometry and frame state are set.
; Exit: draws the active step and updates its animation state.
.draw_animated_staircase_step
    JSR calculate_screen_address ; &21AF
    LDA screen_ptr               ; &21B2
    CLC                          ; &21B4
    ADC #&20                     ; &21B5
    STA staircase_step_draw_base ; &21B7
    LDA screen_ptr+1             ; &21B9
    ADC #&00                     ; &21BB
    STA staircase_step_draw_base+1 ; &21BD
    JSR draw_staircase_step_left_end ; &21BF
    LDA staircase_step_width     ; &21C2
    STA scratch_a                ; &21C4
    LDA #&00                     ; &21C6
    STA scratch_b                ; &21C8
    LDX #&03                     ; &21CA
.dass1
    ASL scratch_a                ; &21CC
    ROL scratch_b                ; &21CE
    DEX                          ; &21D0
    BNE dass1                    ; &21D1
    LDA staircase_step_draw_base ; &21D3
    ADC scratch_a                ; &21D5
    STA screen_ptr               ; &21D7
    LDA staircase_step_draw_base+1 ; &21D9
    ADC scratch_b                ; &21DB
    STA screen_ptr+1             ; &21DD
    JSR draw_staircase_step_right_end ; &21DF
    LDA #&06                     ; &21E2
    JSR set_animated_staircase_step_screen_row ; &21E4
    LDX staircase_step_width     ; &21E7
    LDA #&00                     ; &21E9
    JSR fill_screen_high_bits_across_columns ; &21EB
    LDA #&0F                     ; &21EE
    JSR set_animated_staircase_step_screen_row ; &21F0
    LDX staircase_step_width     ; &21F3
    LDA #&C0                     ; &21F5
    JSR fill_screen_high_bits_across_columns ; &21F7
    LDX staircase_step_index     ; &21FA
    LDA &05BC, X                  ; &21FC
    CMP #&01                     ; &21FF
    BNE dass2                    ; &2201
    ASL &05BC, X                  ; &2203
    BCC dass3                    ; &2206
.dass2
    RTS                          ; &2208
; Entry: A is the row phase and staircase-step state is set.
; Exit: positions screen_ptr for that animation row.
.set_animated_staircase_step_screen_row
    CLC                          ; &2209
    ADC frame_count              ; &220A
    AND #&0F                     ; &220C
    PHA                          ; &220E
    AND #&07                     ; &220F
    CLC                          ; &2211
    ADC staircase_step_draw_base ; &2212
    STA screen_ptr               ; &2214
    LDA staircase_step_draw_base+1 ; &2216
    ADC #&00                     ; &2218
    STA screen_ptr+1             ; &221A
    PLA                          ; &221C
    CMP #&08                     ; &221D
    BCC sasssr1                  ; &221F
    JSR advance_screen_character_row ; &2221
.sasssr1
    RTS                          ; &2224
.dass3
    LDX #&07                     ; &2225
.dass4
    TXA                          ; &2227
    PHA                          ; &2228
    JSR set_animated_staircase_step_screen_row ; &2229
    LDX staircase_step_width     ; &222C
    LDA #&C0                     ; &222E
    JSR fill_screen_high_bits_across_columns ; &2230
    PLA                          ; &2233
    TAX                          ; &2234
    INX                          ; &2235
    CPX #&0F                     ; &2236
    BCC dass4                    ; &2238
    RTS                          ; &223A
; Entry: stage state is initialized.
; Exit: advances the stage animation/timers and updates its objects and
;         staircase steps.
.update_stage
    INC stage_animation_phase    ; &223B
    LDA stage_animation_phase    ; &223D
    CMP #&04                     ; &223F
    BNE us1                      ; &2241
    LDA #&00                     ; &2243
    STA stage_animation_phase    ; &2245
.us1
    LDA current_stage            ; &2247
    CMP #&02                     ; &2249
    BNE us2                      ; &224B
    LDA #&2C                     ; &224D
    STA work_x                   ; &224F
    LDA #&7C                     ; &2251
    STA work_y                   ; &2253
    JSR update_stage2_effect     ; &2255
.us2
    LDA current_stage            ; &2258
    CMP #&01                     ; &225A
    BNE us3                      ; &225C
    LDA frame_count              ; &225E
    AND #&03                     ; &2260
    BNE us3                      ; &2262
    LDA stage_animation_phase    ; &2264
    PHA                          ; &2266
    LDA frame_count              ; &2267
    LSR A                        ; &2269
    LSR A                        ; &226A
    AND #&03                     ; &226B
    STA stage_animation_phase    ; &226D
    JSR update_stage1_object     ; &226F
    PLA                          ; &2272
    STA stage_animation_phase    ; &2273
.us3
    LDA current_stage            ; &2275
    CMP #&04                     ; &2277
    BNE us4                      ; &2279
    JSR update_stage4_effect     ; &227B
    JSR update_stage4_object     ; &227E
    JMP us5                      ; &2281
.us4
    LDA current_stage            ; &2284
    CMP #&03                     ; &2286
    BNE us5                      ; &2288
    JSR update_stage3_object     ; &228A
.us5
    JSR unpack_staircase_step_frames ; &228D
    LDX #&00                     ; &2290
    STX staircase_step_index     ; &2292
.us6
    LDA &0580, X                  ; &2294
    STA work_x                   ; &2297
    LDA &0594, X                  ; &2299
    STA work_y                   ; &229C
    LDA &05A8, X                  ; &229E
    STA staircase_step_width     ; &22A1
    LDA &05BC, X                  ; &22A3
    BEQ us7                      ; &22A6
    BMI us7                      ; &22A8
    JSR draw_animated_staircase_step ; &22AA
.us7
    INC staircase_step_index     ; &22AD
    LDX staircase_step_index     ; &22AF
    CPX #&14                     ; &22B1
    BCC us6                      ; &22B3
    INC frame_count              ; &22B5
    LDA current_stage            ; &22B7
    CMP #&04                     ; &22B9
    BNE us10                     ; &22BB
    LDX #&13                     ; &22BD
.us8
    LDA &05BC, X                  ; &22BF
    BPL us9                      ; &22C2
    SEC                          ; &22C4
    LDA &0594, X                  ; &22C5
    SBC player_y                 ; &22C8
    CMP #&10                     ; &22CA
    BCS us9                      ; &22CC
    LDA #&01                     ; &22CE
    STA &05BC, X                  ; &22D0
.us9
    DEX                          ; &22D3
    BPL us8                      ; &22D4
.us10
    JMP update_countdown         ; &22D6
; After advancing 16 scanlines, move to the next column at the original Y.
; Entry: screen_ptr follows a 16-scanline run.
; Exit: moves it to the next screen column at the corresponding row.
.next_screen_column_after_16_scanlines
    SEC                          ; &22D9
    LDA screen_ptr               ; &22DA
    SBC #<(2 * screen_row_bytes - &08) ; &22DC
    STA screen_ptr               ; &22DE
    LDA screen_ptr+1             ; &22E0
    SBC #>(2 * screen_row_bytes - &08) ; &22E2
    STA screen_ptr+1             ; &22E4
    RTS                          ; &22E6
; As above, after advancing eight scanlines.
; Entry: screen_ptr follows an 8-scanline run.
; Exit: moves it to the next screen column at the corresponding row.
.next_screen_column_after_8_scanlines
    SEC                          ; &22E7
    LDA screen_ptr               ; &22E8
    SBC #<(screen_row_bytes - &08) ; &22EA
    STA screen_ptr               ; &22EC
    LDA screen_ptr+1             ; &22EE
    SBC #>(screen_row_bytes - &08) ; &22F0
    STA screen_ptr+1             ; &22F2
    RTS                          ; &22F4

; Levels 1 and 4 share this stairs layout stream. It contains 16 rows of
; three staircase descriptors per row; each descriptor is type, X, width.
; The six-byte metadata trailer is copied to &05FB-&0600; two further
; bytes are copied to &0601-&0602, overlapping the next stream's first
; record (or code after stage 3). For stages 1-3, its first three bytes
; also supply background-feature IDs; the remaining fields feed exit/
; item logic.
.stairs_layout_level1_and_4
    EQUB &04, &00, &4C, &00, &00, &00, &00, &00, &00, &05, &20, &28 ; &22F5  ..L....... (
    EQUB &00, &00, &00, &00, &00, &00, &01, &22, &26, &00, &00, &00 ; &2301  ......."&...
    EQUB &00, &00, &00, &05, &24, &24, &00, &00, &00, &00, &00, &00 ; &230D  ....$$......
    EQUB &01, &26, &22, &00, &00, &00, &00, &00, &00, &05, &28, &20 ; &2319  .&".......(
    EQUB &00, &00, &00, &00, &00, &00, &01, &2A, &1E, &00, &00, &00 ; &2325  .......*....
    EQUB &00, &00, &00, &05, &2C, &1C, &00, &00, &00, &00, &00, &00 ; &2331  ....,.......
    EQUB &01, &2E, &1A, &00, &00, &00, &00, &00, &00, &05, &30, &18 ; &233D  ..........0.
    EQUB &00, &00, &00, &00, &00, &00, &01, &32, &16, &00, &00, &00 ; &2349  .......2....
    EQUB &00, &00, &00, &05, &34, &14, &00, &00, &00, &00, &00, &00 ; &2355  ....4.......
    EQUB &01, &36, &12, &00, &00, &00, &00, &00, &00, &05, &38, &10 ; &2361  .6........8.
    EQUB &00, &00, &00, &00, &00, &00, &01, &3A, &0E, &00, &00, &00 ; &236D  .......:....
    EQUB &00, &00, &00, &04, &00, &4C, &00, &00, &00, &00, &00, &00 ; &2379  .....L......
    EQUB &48, &FF, &FF, &02, &00, &00                             ; &2385  H.....
; Level 2 stairs stream, 150 bytes after the level-1/4 stream.
.stairs_layout_level2
    EQUB &04, &01, &14, &04, &34, &32                             ; &238B  ....42
    EQUB &00, &00, &00, &05, &06, &0A, &05, &3A, &0A, &05, &64, &14 ; &2391  .......:..d.
    EQUB &01, &08, &08, &01, &3C, &08, &01, &66, &12, &05, &0A, &20 ; &239D  ....<..f...
    EQUB &00, &00, &00, &05, &68, &10, &01, &0C, &1E, &00, &00, &00 ; &23A9  ....h.......
    EQUB &01, &6A, &0E, &05, &0E, &1C, &00, &00, &00, &05, &6C, &0C ; &23B5  .j........l.
    EQUB &01, &10, &1A, &00, &00, &00, &01, &6E, &0A, &04, &0E, &20 ; &23C1  .......n...
    EQUB &00, &00, &00, &05, &70, &08, &00, &00, &00, &00, &00, &00 ; &23CD  ....p.......
    EQUB &01, &72, &06, &00, &00, &00, &00, &00, &00, &02, &56, &1D ; &23D9  .r........V.
    EQUB &04, &00, &32, &00, &00, &00, &00, &00, &00, &05, &04, &0E ; &23E5  ..2.........
    EQUB &05, &38, &0E, &00, &00, &00, &01, &06, &0C, &01, &3A, &0C ; &23F1  .8........:.
    EQUB &00, &00, &00, &05, &08, &0A, &05, &3C, &0A, &00, &00, &00 ; &23FD  .......<....
    EQUB &01, &0A, &08, &01, &3E, &08, &00, &00, &00, &04, &00, &15 ; &2409  ....>.......
    EQUB &04, &36, &31, &00, &00, &00, &10, &50, &80, &03, &01, &02 ; &2415  .61....P....
; Level 3 stairs stream, 150 bytes after the level-2 stream.
.stairs_layout_level3
    EQUB &04, &00, &4C, &00, &00, &00, &00, &00, &00, &05, &00, &16 ; &2421  ..L.........
    EQUB &05, &62, &16, &00, &00, &00, &01, &04, &14, &01, &64, &14 ; &242D  .b........d.
    EQUB &00, &00, &00, &05, &06, &12, &05, &66, &12, &00, &00, &00 ; &2439  .......f....
    EQUB &01, &08, &10, &01, &68, &10, &00, &00, &00, &05, &0A, &0E ; &2445  ....h.......
    EQUB &05, &6A, &0E, &00, &00, &00, &01, &0C, &0C, &01, &6C, &0C ; &2451  .j........l.
    EQUB &00, &00, &00, &05, &0E, &0A, &05, &6E, &0A, &00, &00, &00 ; &245D  .......n....
    EQUB &01, &10, &08, &01, &70, &08, &00, &00, &00, &03, &04, &1A ; &2469  ....p.......
    EQUB &02, &58, &1A, &00, &00, &00, &04, &30, &1C, &00, &00, &00 ; &2475  .X.....0....
    EQUB &00, &00, &00, &05, &34, &14, &00, &00, &00, &00, &00, &00 ; &2481  ....4.......
    EQUB &01, &36, &12, &00, &00, &00, &00, &00, &00, &05, &38, &10 ; &248D  .6........8.
    EQUB &00, &00, &00, &00, &00, &00, &01, &3A, &0E, &00, &00, &00 ; &2499  .......:....
    EQUB &00, &00, &00, &04, &00, &4C, &00, &00, &00, &00, &00, &00 ; &24A5  .....L......
    EQUB &10, &38, &80, &04, &02, &01                         ; &24B1  .8....
; Entry: stage-1 object state is initialized.
; Exit: advances and redraws the object for the current frame.
.update_stage1_object
    LDA #&3A                     ; &24B7
    STA work_y                   ; &24B9
    LDA stage1_object_x          ; &24BB
    CMP #&10                     ; &24BD
    BCS us1o1                    ; &24BF
    LDA #&08                     ; &24C1
    STA work_x                   ; &24C3
    LDA stage1_object_x          ; &24C5
    EOR #&0F                     ; &24C7
    SEC                          ; &24C9
    ADC #&00                     ; &24CA
    JSR draw_scripted_object_with_offset ; &24CC
    JMP us1o3                    ; &24CF
.us1o1
    CMP #&90                     ; &24D2
    BCS us1o2                    ; &24D4
    SEC                          ; &24D6
    SBC #&08                     ; &24D7
    TAX                          ; &24D9
    CLC                          ; &24DA
    ADC #&10                     ; &24DB
    STA work_x                   ; &24DD
    JSR clear_low_nibble_16_scanlines ; &24DF
    LDY #&3A                     ; &24E2
    JSR draw_scripted_object_facing_left ; &24E4
    JMP us1o3                    ; &24E7
.us1o2
    CMP #&A0                     ; &24EA
    BCS us1o3                    ; &24EC
    SBC #&8F                     ; &24EE
    LDX #&88                     ; &24F0
    STX work_x                   ; &24F2
    JSR draw_scripted_object_with_offset ; &24F4
.us1o3
    DEC stage1_object_x          ; &24F7
    DEC stage1_object_x          ; &24F9
    LDA stage1_object_x          ; &24FB
    CMP #&FA                     ; &24FD
    BCC us1o4                    ; &24FF
    LDA #&B4                     ; &2501
    STA stage1_object_x          ; &2503
.us1o4
    RTS                          ; &2505
; Entry: A is the vertical drawing offset and work_x/work_y identify the
;         object.
; Exit: draws the scripted object at that position.
.draw_scripted_object_with_offset
    PHA                          ; &2506
    JSR calculate_screen_address ; &2507
    LDA #<scripted_object_sprite ; &250A
    STA scratch_ptr              ; &250C
    LDA #>scripted_object_sprite ; &250E
    STA scratch_ptr+1            ; &2510
    PLA                          ; &2512
    JMP draw_offset_16x16_sprite ; &2513

; Graphics data.
.scripted_object_sprite
; Scripted object sprite: 16x16 pixels, &2516.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &0A, &00, &0A, &02, &00, &02, &00, &00                     ; |3...3.1...1.....|
    EQUB &0A, &00, &0A, &02, &00, &02, &00, &00                     ; |3...3.1...1.....|
    EQUB &0A, &00, &0A, &01, &03, &00, &00, &00                     ; |3...3..111......|
    EQUB &05, &05, &00, &06, &06, &02, &00, &00                     ; |.3.3..12121.....|
    EQUB &00, &0A, &00, &03, &03, &02, &00, &00                     ; |..3...11111.....|
    EQUB &00, &03, &00, &01, &09, &00, &01, &00                     ; |..11...121...1..|
    EQUB &00, &0B, &02, &00, &02, &00, &03, &00                     ; |..311...1...11..|
    EQUB &00, &0A, &03, &03, &03, &03, &02, &00                     ; |..3.111111111...|
    EQUB &00, &0A, &01, &03, &03, &03, &00, &00                     ; |..3..1111111....|
    EQUB &00, &0A, &00, &01, &03, &00, &00, &00                     ; |..3....111......|
    EQUB &00, &0A, &00, &01, &03, &00, &00, &00                     ; |..3....111......|
    EQUB &00, &0A, &00, &03, &01, &02, &00, &00                     ; |..3...11.11.....|
    EQUB &00, &0A, &01, &02, &00, &03, &00, &00                     ; |..3..11...11....|
    EQUB &00, &0A, &01, &02, &00, &03, &00, &00                     ; |..3..11...11....|
    EQUB &00, &0A, &00, &03, &01, &02, &00, &00                     ; |..3...11.11.....|
    EQUB &00, &0A, &01, &02, &00, &03, &00, &00                     ; |..3..11...11....|
    END_SPRITE sprite_address, 8, 16
}
; Entry: work_x/work_y and stage-2 effect state identify the effect
;         position/frame.
; Exit: draws the effect sprite.
.draw_stage2_effect
    LDA #<stage2_effect_bitmap   ; &2596
    STA scratch_ptr              ; &2598
    LDA #>stage2_effect_bitmap   ; &259A
    STA scratch_ptr+1            ; &259C
    LDA stage2_effect_offset     ; &259E
; A specifies how many scanlines to blank at the top of each sprite column.
.draw_offset_16x16_sprite
    STA scratch_b                ; &25A0
    JSR dos16s1                  ; &25A2
; Entry: screen_ptr, scratch_ptr, and scratch_b describe the 16x16
;         sprite.
; Exit: composites its scanlines and advances the drawing pointers.
.dos16s1
    JSR dos16s2                  ; &25A5
; Entry: screen_ptr, scratch_ptr, and scratch_b describe the 16x16
;         sprite.
; Exit: composites its scanlines and advances the drawing pointers.
.dos16s2
    JSR dos16s3                  ; &25A8
; Entry: screen_ptr, scratch_ptr, and scratch_b describe the 16x16
;         sprite.
; Exit: composites its scanlines and advances the drawing pointers.
.dos16s3
    LDX #&00                     ; &25AB
    LDY #&00                     ; &25AD
.dos16s4
    CPX scratch_b                ; &25AF
    BCC dos16s5                  ; &25B1
    LDA (scratch_ptr), Y          ; &25B3
    INC scratch_ptr              ; &25B5
    BNE dos16s6                  ; &25B7
    INC scratch_ptr+1            ; &25B9
    BNE dos16s6                  ; &25BB
.dos16s5
    TYA                          ; &25BD
.dos16s6
    STA scratch_a                ; &25BE
    LDA (screen_ptr), Y           ; &25C0
    AND #&F0                     ; &25C2
    ORA scratch_a                ; &25C4
    STA (screen_ptr), Y           ; &25C6
    INX                          ; &25C8
    JSR advance_screen_scanline  ; &25C9
    CPX #&10                     ; &25CC
    BCC dos16s4                  ; &25CE
    CLC                          ; &25D0
    LDA scratch_b                ; &25D1
    ADC scratch_ptr              ; &25D3
    STA scratch_ptr              ; &25D5
    BCC dos16s7                  ; &25D7
    INC scratch_ptr+1            ; &25D9
.dos16s7
    JSR next_screen_column_after_16_scanlines ; &25DB
.dos16s8
    RTS                          ; &25DE
; Entry: stage-2 effect position and animation state are set.
; Exit: advances the effect frame/direction and draws it.
.update_stage2_effect
    JSR calculate_screen_address ; &25DF
    JSR draw_stage2_effect       ; &25E2
    LDA stage2_effect_direction  ; &25E5
    CLC                          ; &25E7
    ADC stage2_effect_offset     ; &25E8
    STA stage2_effect_offset     ; &25EA
    BEQ us2e1                    ; &25EC
    CMP #&0F                     ; &25EE
    BNE dos16s8                  ; &25F0
    LDA #&FF                     ; &25F2
    STA stage2_effect_direction  ; &25F4
    RTS                          ; &25F6
.us2e1
    LDA #&01                     ; &25F7
    STA stage2_effect_direction  ; &25F9
    RTS                          ; &25FB
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble for 16 scanlines and restores X.
.clear_low_nibble_16_scanlines
    TXA                          ; &25FC
    PHA                          ; &25FD
    JSR calculate_screen_address ; &25FE
    LDX #&10                     ; &2601
    LDY #&00                     ; &2603
.cln16s1
    LDA (screen_ptr), Y           ; &2605
    AND #&F0                     ; &2607
    STA (screen_ptr), Y           ; &2609
    JSR advance_screen_scanline  ; &260B
    DEX                          ; &260E
    BNE cln16s1                  ; &260F
    PLA                          ; &2611
    TAX                          ; &2612
    RTS                          ; &2613
; Clear eight byte-columns on each of two scanlines, preserving X.
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble across the two-line, eight-column region
;         and restores X.
.clear_low_nibble_two_scanlines
    TXA                          ; &2614
    PHA                          ; &2615
    JSR clear_low_nibble_two_scanlines_at_position ; &2616
    PLA                          ; &2619
    TAX                          ; &261A
    RTS                          ; &261B
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble across the two-line, eight-column region.
.clear_low_nibble_two_scanlines_at_position
    JSR calculate_screen_address ; &261C
    JSR cln2sap1                 ; &261F
; Entry: screen_ptr addresses the region to clear.
; Exit: clears its low nibbles over two scanlines and eight columns.
.cln2sap1
    LDX #&08                     ; &2622
    LDY #&00                     ; &2624
.cln2sap2
    LDA (screen_ptr), Y           ; &2626
    AND #&F0                     ; &2628
    STA (screen_ptr), Y           ; &262A
    CLC                          ; &262C
    LDA screen_ptr               ; &262D
    ADC #&08                     ; &262F
    STA screen_ptr               ; &2631
    BCC cln2sap3                 ; &2633
    INC screen_ptr+1             ; &2635
.cln2sap3
    DEX                          ; &2637
    BNE cln2sap2                 ; &2638
    LDA screen_ptr               ; &263A
    SEC                          ; &263C
    SBC #&40                     ; &263D
    STA screen_ptr               ; &263F
    BCS advance_screen_scanline  ; &2641
    DEC screen_ptr+1             ; &2643
; Entry: screen_ptr addresses a screen byte.
; Exit: advances it to the next interleaved scanline at the same column.
.advance_screen_scanline
    INC screen_ptr               ; &2645
    BNE ass1                     ; &2647
    INC screen_ptr+1             ; &2649
.ass1
    LDA #&07                     ; &264B
    BIT screen_ptr               ; &264D
    BNE ass2                     ; &264F
    CLC                          ; &2651
    LDA screen_ptr               ; &2652
    ADC #<(screen_row_bytes - &08) ; &2654
    STA screen_ptr               ; &2656
    LDA screen_ptr+1             ; &2658
    ADC #>(screen_row_bytes - &08) ; &265A
    STA screen_ptr+1             ; &265C
.ass2
    RTS                          ; &265E
.draw_player_sprite_and_collect_background
    LDA #&00                     ; &265F
    STA player_background_pixels ; &2661
    JSR calculate_screen_address ; &2663
    JSR dpsacb1                  ; &2666
; Entry: screen_ptr and scratch_ptr describe the player sprite and
;         destination.
; Exit: draws sprite pixels and accumulates the covered background
;         pixels.
.dpsacb1
    JSR dpsacb2                  ; &2669
; Entry: screen_ptr and scratch_ptr describe the player sprite and
;         destination.
; Exit: draws sprite pixels and accumulates the covered background
;         pixels.
.dpsacb2
    LDX #&10                     ; &266C
    LDY #&00                     ; &266E
.dpsacb3
    LDA (screen_ptr), Y           ; &2670
    PHA                          ; &2672
    ORA (scratch_ptr), Y          ; &2673
    STA (screen_ptr), Y           ; &2675
    PLA                          ; &2677
    ORA player_background_pixels ; &2678
    STA player_background_pixels ; &267A
    INC scratch_ptr              ; &267C
    BNE dpsacb4                  ; &267E
    INC scratch_ptr+1            ; &2680
.dpsacb4
    JSR advance_screen_scanline  ; &2682
    DEX                          ; &2685
    BNE dpsacb3                  ; &2686
    JSR next_screen_column_after_16_scanlines ; &2688
    LDA #&F0                     ; &268B
    AND player_background_pixels ; &268D
    STA player_background_pixels ; &268F
    RTS                          ; &2691
; Entry: no arguments.
; Exit: writes the game palette to the video hardware.
.set_game_palette
    LDX #&0F                     ; &2692
.sgp1
    LDA game_palette_values, X   ; &2694
    STA video_ula_palette        ; &2697
    DEX                          ; &269A
    BPL sgp1                     ; &269B
    RTS                          ; &269D
; Entry: A selects the step style; work_x/work_y and width describe its
;         position.
; Exit: draws the step background.
.draw_staircase_step_background
    PHA                          ; &269E
    PHA                          ; &269F
    JSR calculate_screen_address ; &26A0
    LDX #&10                     ; &26A3
    LDY #&00                     ; &26A5
    PLA                          ; &26A7
    CMP #&02                     ; &26A8
    BNE dssbg1                   ; &26AA
    LDY #&20                     ; &26AC
.dssbg1
    LDA staircase_step_background_tile, Y ; &26AE
    STA (screen_ptr), Y           ; &26B1
    INY                          ; &26B3
    DEX                          ; &26B4
    BNE dssbg1                   ; &26B5
    LDA #&30                     ; &26B7
.dssbg2
    LDX #&08                     ; &26B9
.dssbg3
    STA (screen_ptr), Y           ; &26BB
    INY                          ; &26BD
    BNE dssbg4                   ; &26BE
    INC screen_ptr+1             ; &26C0
.dssbg4
    DEX                          ; &26C2
    BNE dssbg3                   ; &26C3
    DEC staircase_step_width     ; &26C5
    BNE dssbg2                   ; &26C7
    PLA                          ; &26C9
    CMP #&03                     ; &26CA
    BNE dssbg5                   ; &26CC
    LDX #&20                     ; &26CE
.dssbg5
    LDA staircase_step_end_tile, X ; &26D0
    STA (screen_ptr), Y           ; &26D3
    INY                          ; &26D5
    BNE dssbg6                   ; &26D6
    INC screen_ptr+1             ; &26D8
.dssbg6
    INX                          ; &26DA
    TXA                          ; &26DB
    AND #&10                     ; &26DC
    BEQ dssbg5                   ; &26DE
    RTS                          ; &26E0
; Return the byte at scratch_ptr in A and advance the pointer.
; Entry: scratch_ptr addresses the next byte.
; Exit: returns that byte in A and advances scratch_ptr.
.read_next_scratch_byte
    LDY #&00                     ; &26E1
    LDA (scratch_ptr), Y          ; &26E3
    INC scratch_ptr              ; &26E5
    BNE rnsb1                    ; &26E7
    INC scratch_ptr+1            ; &26E9
.rnsb1
    RTS                          ; &26EB
; Entry: Y is the step row and scratch_ptr addresses its data.
; Exit: consumes the record and draws or records the step.
.process_staircase_step
    STY work_y                   ; &26EC
    JSR read_next_scratch_byte   ; &26EE
    PHA                          ; &26F1
    JSR read_next_scratch_byte   ; &26F2
    STA work_x                   ; &26F5
    JSR read_next_scratch_byte   ; &26F7
    STA staircase_step_width     ; &26FA
    PLA                          ; &26FC
    BEQ pss3                     ; &26FD
    CMP #&01                     ; &26FF
    BEQ pss1                     ; &2701
    CMP #&05                     ; &2703
    BEQ pss3                     ; &2705
    JSR draw_staircase_step_background ; &2707
    BNE pss3                     ; &270A
.pss1
    LDX staircase_step_count     ; &270C
    LDA work_x                   ; &270E
    STA &0580, X                  ; &2710
    LDA work_y                   ; &2713
    STA &0594, X                  ; &2715
    LDA staircase_step_width     ; &2718
    STA &05A8, X                  ; &271A
    LDY #&01                     ; &271D
    LDA #&04                     ; &271F
    CMP current_stage            ; &2721
    BNE pss2                     ; &2723
    DEY                          ; &2725
    DEY                          ; &2726
.pss2
    TYA                          ; &2727
    STA &05BC, X                  ; &2728
    INC staircase_step_count     ; &272B
.pss3
    RTS                          ; &272D
; Entry: no arguments.
; Exit: sets the game palette/display and initializes staircase drawing
;         state.
.prepare_stage_display
    LDX #&0F                     ; &272E
.psd1
    TXA                          ; &2730
    JSR shift_a_left_four        ; &2731
    ORA #&07                     ; &2734
    STA video_ula_palette        ; &2736
    DEX                          ; &2739
    BPL psd1                     ; &273A
    JSR configure_display_and_clear_playfield ; &273C
    LDX #&4F                     ; &273F
    LDA #&00                     ; &2741
.psd2
    STA &0580, X                  ; &2743
    DEX                          ; &2746
    BPL psd2                     ; &2747
    STA staircase_step_count     ; &2749
    RTS                          ; &274B
; Entry: scratch_ptr and the initial staircase row are set.
; Exit: processes three step records and advances scratch_ptr.
.process_three_staircase_steps
    LDX #&03                     ; &274C
.ptss1
    TXA                          ; &274E
    PHA                          ; &274F
    LDY staircase_step_initial_y ; &2750
    JSR process_staircase_step   ; &2752
    PLA                          ; &2755
    TAX                          ; &2756
    DEX                          ; &2757
    BNE ptss1                    ; &2758
    RTS                          ; &275A
; Entry: A is the screen row, X is the repeat count, and scratch_ptr
;         addresses the tile.
; Exit: draws the repeated tiles and advances screen_ptr.
.repeat_32_byte_tile_on_screen_row
    STA work_y                   ; &275B
    LDA #&04                     ; &275D
    STA work_x                   ; &275F
    JSR calculate_screen_address ; &2761
.r32btosr1
    LDY #&1F                     ; &2764
    JSR copy_bytes_to_screen     ; &2766
    LDA screen_ptr               ; &2769
    CLC                          ; &276B
    ADC #&20                     ; &276C
    STA screen_ptr               ; &276E
    BCC r32btosr2                ; &2770
    INC screen_ptr+1             ; &2772
.r32btosr2
    DEX                          ; &2774
    BNE r32btosr1                ; &2775
    RTS                          ; &2777
; Entry: scratch_ptr and screen_ptr address source and destination.
; Exit: copies 16 bytes; the pointers are unchanged.
.copy_16_bytes_to_screen
    LDY #&0F                     ; &2778
; Copy Y+1 bytes (Y < &80) without advancing scratch_ptr or screen_ptr.
; Entry: scratch_ptr, screen_ptr, and Y (count minus one) define the
;         copy.
; Exit: copies Y+1 bytes; Y ends at &FF.
.copy_bytes_to_screen
    LDA (scratch_ptr), Y          ; &277A
    STA (screen_ptr), Y           ; &277C
    DEY                          ; &277E
    BPL copy_bytes_to_screen     ; &277F
    RTS                          ; &2781
; Entry: stage background data is selected.
; Exit: draws the standard tiled stage background.
.draw_standard_stage_background
    LDX #&05                     ; &2782
    LDY #&40                     ; &2784
.dssb1
    LDA #<stage_background_wide_tile_a ; &2786
    STA scratch_ptr              ; &2788
    LDA #>stage_background_wide_tile_a ; &278A
    STA scratch_ptr+1            ; &278C
    TXA                          ; &278E
    PHA                          ; &278F
    TYA                          ; &2790
    PHA                          ; &2791
    LDX #&13                     ; &2792
    JSR repeat_32_byte_tile_on_screen_row ; &2794
    LDA #<stage_background_narrow_tile ; &2797
    STA scratch_ptr              ; &2799
    LDA #>stage_background_narrow_tile ; &279B
    STA scratch_ptr+1            ; &279D
    JSR copy_16_bytes_to_screen  ; &279F
    PLA                          ; &27A2
    SEC                          ; &27A3
    SBC #&08                     ; &27A4
    TAY                          ; &27A6
    PLA                          ; &27A7
    TAX                          ; &27A8
    DEX                          ; &27A9
    BNE dssb1                    ; &27AA
    LDA #<stage_background_wide_tile_b ; &27AC
    STA scratch_ptr              ; &27AE
    LDA #>stage_background_wide_tile_b ; &27B0
    STA scratch_ptr+1            ; &27B2
    TYA                          ; &27B4
    LDX #&13                     ; &27B5
    JSR repeat_32_byte_tile_on_screen_row ; &27B7
    LDA #<stage_background_narrow_tile ; &27BA
    STA scratch_ptr              ; &27BC
    LDA #>stage_background_narrow_tile ; &27BE
    STA scratch_ptr+1            ; &27C0
    JSR copy_16_bytes_to_screen  ; &27C2
    LDY #&0F                     ; &27C5
.dssb2
    LDA stage_background_narrow_tile_a, Y ; &27C7
    STA &5670, Y                  ; &27CA
    LDA stage_background_narrow_tile_b, Y ; &27CD
    STA &4790, Y                  ; &27D0
    DEY                          ; &27D3
    BPL dssb2                    ; &27D4
    RTS                          ; &27D6
; Entry: current_stage and stage_set_index identify the level.
; Exit: initializes stage/player state and draws its initial score
;         display.
.initialise_stage
    LDA #&0F                     ; &27D7
    LDX #&00                     ; &27D9
    STX countdown_bcd_0          ; &27DB
    STX countdown_bcd_2          ; &27DD
    LDY #&00                     ; &27DF
    JSR OSBYTE                   ; &27E1  &0F: flush all buffers
    JSR queue_stage_start_sound_effects ; &27E4
    LDA current_stage            ; &27E7
    CLC                          ; &27E9
    ADC stage_set_index          ; &27EA
    JSR shift_a_left_four        ; &27EC
    STA countdown_bcd_1          ; &27EF
    LDA #&FF                     ; &27F1
    STA player_animation_offset  ; &27F3
    LDA #&04                     ; &27F5
    STA player_x                 ; &27F7
    LDA #&B4                     ; &27F9
    STA player_y                 ; &27FB
    LDA #&A0                     ; &27FD
    STA stage1_object_x          ; &27FF
    LDA current_stage            ; &2801
    ORA #&30                     ; &2803
    TAY                          ; &2805
    JSR speak_character_if_enabled ; &2806
    LDA current_stage            ; &2809
    ASL A                        ; &280B
    TAY                          ; &280C
    LDA stairs_layout_pointers-2, Y ; &280D
    STA scratch_ptr              ; &2810
    LDA stairs_layout_pointers-1, Y ; &2812
    STA scratch_ptr+1            ; &2815
    JSR prepare_stage_display    ; &2817
    LDA #&C0                     ; &281A
    STA staircase_step_initial_y ; &281C
    LDA #&01                     ; &281E
    STA stage2_effect_direction  ; &2820
    LDA #&00                     ; &2822
    STA stage2_effect_offset     ; &2824
    LDX #&10                     ; &2826
.is1
    TXA                          ; &2828
    PHA                          ; &2829
    JSR process_three_staircase_steps ; &282A
    PLA                          ; &282D
    TAX                          ; &282E
    LDA staircase_step_initial_y ; &282F
    SEC                          ; &2831
    SBC #&08                     ; &2832
    STA staircase_step_initial_y ; &2834
    DEX                          ; &2836
    BNE is1                      ; &2837
    LDA scratch_ptr              ; &2839
    PHA                          ; &283B
    LDA scratch_ptr+1            ; &283C
    PHA                          ; &283E
    LDA current_stage            ; &283F
    CMP #&04                     ; &2841
    BNE is2                      ; &2843
    LDA #&30                     ; &2845
    JSR draw_stage4_background   ; &2847
    JMP is3                      ; &284A
.is2
    JSR draw_standard_stage_background ; &284D
.is3
    JSR draw_status_panel_bitmaps ; &2850
    PLA                          ; &2853
    STA scratch_ptr+1            ; &2854
    PLA                          ; &2856
    STA scratch_ptr              ; &2857
    LDY #&07                     ; &2859
.is4
    LDA (scratch_ptr), Y          ; &285B
    STA &05FB, Y                  ; &285D
    DEY                          ; &2860
    BPL is4                      ; &2861
    LDA current_stage            ; &2863
    CMP #&04                     ; &2865
    BEQ is5                      ; &2867
    JSR draw_stage_background_feature_if_present ; &2869
    JSR draw_stage_background_feature_if_present ; &286C
    JSR draw_stage_background_feature_if_present ; &286F
.is5
    LDX current_stage            ; &2872
    DEX                          ; &2874
    BNE is6                      ; &2875
.is6
    DEX                          ; &2877
    BNE is7                      ; &2878
.is7
    DEX                          ; &287A
    BNE is8                      ; &287B
    JSR initialise_stage3_object ; &287D
.is8
    DEX                          ; &2880
    BNE is9                      ; &2881
    JSR initialise_stage4_effect ; &2883
    JSR reset_stage4_object_if_due ; &2886
.is9
    JSR draw_stage_items         ; &2889
    JSR draw_lives_remaining     ; &288C
    JSR set_game_palette         ; &288F
    LDA #&00                     ; &2892
    JMP add_score_and_display    ; &2894
; Entry: scratch_ptr addresses the next feature byte.
; Exit: consumes it and draws the feature unless it is the
;         absent-feature marker.
.draw_stage_background_feature_if_present
    JSR read_next_scratch_byte   ; &2897
    CMP #&FF                     ; &289A
    BEQ dsbfip1                  ; &289C
    JMP draw_stage_background_feature ; &289E
.dsbfip1
    RTS                          ; &28A1
; Entry: A is the BCD increment and X is the repetition count.
; Exit: applies the increment and refreshes the displayed score each
;         time.
.add_score_repeated
    STA scratch_a                ; &28A2
    STX scratch_b                ; &28A4
.asr1
    LDA scratch_a                ; &28A6
    JSR add_score_and_display    ; &28A8
    DEC scratch_b                ; &28AB
    BNE asr1                     ; &28AD
    RTS                          ; &28AF

; One-based level pointers into the stairs layouts; levels 1 and 4 share
; the first stream. Lookups use this table's base -2/-1.
.stairs_layout_pointers
    EQUB &F5, &22, &8B, &23, &21, &24, &F5, &22                 ; &28B0  .".#!$."
; Entry: no arguments.
; Exit: copies the status-panel bitmaps to their screen locations.
.draw_status_panel_bitmaps
    LDY #&7F                     ; &28B8
.dspb1
    LDA status_panel_bitmap_a, Y ; &28BA
    STA &4290, Y                  ; &28BD
    LDA status_panel_bitmap_b, Y ; &28C0
    STA &43C0, Y                  ; &28C3
    DEY                          ; &28C6
    BPL dspb1                    ; &28C7
    RTS                          ; &28C9
; Entry: A is a packed BCD score increment.
; Exit: updates the score and redraws it; decimal mode is cleared.
.add_score_and_display
    SED                          ; &28CA
    ADC score_bcd_0              ; &28CB
    STA score_bcd_0              ; &28CD
    LDX #&00                     ; &28CF
.asad1
    INX                          ; &28D1
    LDA #&00                     ; &28D2
    ADC score_bcd_0, X            ; &28D4
    STA score_bcd_0, X            ; &28D6
    BCS asad1                    ; &28D8
    CLD                          ; &28DA
    LDA #<&4310                  ; &28DB
    STA screen_ptr               ; &28DD
    LDA #>&4310                  ; &28DF
    STA screen_ptr+1             ; &28E1
    LDA score_bcd_2              ; &28E3
    JSR draw_bcd_byte            ; &28E5
    LDA score_bcd_1              ; &28E8
    JSR draw_bcd_byte            ; &28EA
    LDA score_bcd_0              ; &28ED
; Entry: A is a packed BCD byte and screen_ptr is the display location.
; Exit: draws both digits and advances screen_ptr.
.draw_bcd_byte
    PHA                          ; &28EF
    JSR draw_bcd_digit           ; &28F0
    PLA                          ; &28F3
    ASL A                        ; &28F4
    ASL A                        ; &28F5
    ASL A                        ; &28F6
    ASL A                        ; &28F7
; Entry: A contains the digit in its high nibble and screen_ptr is the
;         destination.
; Exit: draws the glyph and advances screen_ptr.
.draw_bcd_digit
    AND #&F0                     ; &28F8
    TAX                          ; &28FA
    LDY #&00                     ; &28FB
.dbd1
    LDA score_digit_bitmap_table, X ; &28FD
    STA (screen_ptr), Y           ; &2900
    INX                          ; &2902
    INY                          ; &2903
    CPY #&10                     ; &2904
    BCC dbd1                     ; &2906
    LDA #&18                     ; &2908
    CLC                          ; &290A
    ADC screen_ptr               ; &290B
    STA screen_ptr               ; &290D
    BCC dbd2                     ; &290F
    INC screen_ptr+1             ; &2911
.dbd2
    RTS                          ; &2913
.update_countdown
    PHP                          ; &2914
    SED                          ; &2915
    LDA countdown_bcd_0          ; &2916
    SEC                          ; &2918
    SBC #&01                     ; &2919
    STA countdown_bcd_0          ; &291B
    LDA countdown_bcd_1          ; &291D
    SBC #&00                     ; &291F
    STA countdown_bcd_1          ; &2921
    LDA countdown_bcd_2          ; &2923
    SBC #&00                     ; &2925
    STA countdown_bcd_2          ; &2927
    PLP                          ; &2929
    LDA #<&4440                  ; &292A
    STA screen_ptr               ; &292C
    LDA #>&4440                  ; &292E
    STA screen_ptr+1             ; &2930
    LDA countdown_bcd_2          ; &2932
    JSR draw_bcd_byte            ; &2934
    LDA countdown_bcd_1          ; &2937
    JSR draw_bcd_byte            ; &2939
    LDA countdown_bcd_0          ; &293C
    JMP draw_bcd_byte            ; &293E
.draw_stage_background_feature
    STA work_x                   ; &2941
    LDA #&28                     ; &2943
    STA work_y                   ; &2945
    JSR calculate_screen_address ; &2947
    LDY #&3F                     ; &294A
.dsbf1
    LDA stage_background_feature_bitmap, Y ; &294C
    STA (screen_ptr), Y           ; &294F
    DEY                          ; &2951
    BPL dsbf1                    ; &2952
    LDX #&03                     ; &2954
.dsbf2
    JSR advance_screen_character_row ; &2956
    LDY #&00                     ; &2959
.dsbf3
    LDA stage_background_narrow_tile, Y ; &295B
    STA (screen_ptr), Y           ; &295E
    INY                          ; &2960
    CPY #&10                     ; &2961
    BCC dsbf3                    ; &2963
    LDA #&00                     ; &2965
.dsbf4
    STA (screen_ptr), Y           ; &2967
    INY                          ; &2969
    CPY #&40                     ; &296A
    BCC dsbf4                    ; &296C
    DEX                          ; &296E
    BNE dsbf2                    ; &296F
    RTS                          ; &2971
; Entry: no arguments.
; Exit: samples keyboard/joystick controls and updates control_state.
.read_controls
    LDA #&00                     ; &2972
    STA control_state            ; &2974
    LDX #&06                     ; &2976
.rct1
    TXA                          ; &2978
    PHA                          ; &2979
    LDA key_up, X                 ; &297A  X also selects other control keys
    TAX                          ; &297C
    LDY #&FF                     ; &297D
    LDA #&81                     ; &297F
    JSR OSBYTE                   ; &2981  &81: test a particular key
    TYA                          ; &2984
    ROL A                        ; &2985
    ROL control_state            ; &2986
    PLA                          ; &2988
    TAX                          ; &2989
    DEX                          ; &298A
    BMI rct2                     ; &298B
    CPX #&04                     ; &298D
    BCS rct1                     ; &298F
    LDA control_selection        ; &2991
    BNE rct3                     ; &2993
    TXA                          ; &2995
    BPL rct1                     ; &2996
.rct2
    RTS                          ; &2998
.rct3
    ASL A                        ; &2999
    PHA                          ; &299A
    TAX                          ; &299B
    LDA #&80                     ; &299C
    LDY #&00                     ; &299E
    JSR OSBYTE                   ; &29A0  &80: read an ADC channel
    STY joystick_y_high          ; &29A3
    PLA                          ; &29A5
    TAX                          ; &29A6
    DEX                          ; &29A7
    LDA #&80                     ; &29A8
    LDY #&00                     ; &29AA
    JSR OSBYTE                   ; &29AC  &80: read an ADC channel
    STY joystick_x_high          ; &29AF
    LDA #&32                     ; &29B1
    CMP joystick_x_high          ; &29B3
    ROL control_state            ; &29B5
    LDA joystick_x_high          ; &29B7
    CMP #&CD                     ; &29B9
    ROL control_state            ; &29BB
    LDA #&32                     ; &29BD
    CMP joystick_y_high          ; &29BF
    ROL control_state            ; &29C1
    LDA joystick_y_high          ; &29C3
    CMP #&CD                     ; &29C5
    ROL control_state            ; &29C7
    RTS                          ; &29C9
; Entry: no arguments.
; Exit: processes the current controls; quit may transfer to the main
;         menu instead of returning.
.handle_controls
    JSR read_controls            ; &29CA
    LDA #&81                     ; &29CD
    LDX key_pause                ; &29CF
    LDY #&FF                     ; &29D1
    JSR OSBYTE                   ; &29D3  &81: test a particular key
    CPX #&FF                     ; &29D6
    BNE hc2                      ; &29D8

; Pause loop

.hc1
    JSR read_controls            ; &29DA
    LDA control_state            ; &29DD
    BEQ hc1                      ; &29DF

.hc2
    LDA #control_sound_on        ; &29E1
    BIT control_state            ; &29E3
    BEQ hc3                      ; &29E5
    LDA #&D2                     ; &29E7
    LDX #&00                     ; &29E9
    LDY #&00                     ; &29EB
    JSR OSBYTE                   ; &29ED  &D2: enable sound
    JMP queue_stage_start_sound_effects ; &29F0
.hc3
    LDA #control_sound_off       ; &29F3
    BIT control_state            ; &29F5
    BEQ hc4                      ; &29F7
    LDA #&D2                     ; &29F9
    LDX #&01                     ; &29FB
    LDY #&00                     ; &29FD
    JSR OSBYTE                   ; &29FF  &D2: suppress sound
    LDA #&0F                     ; &2A02
    LDX #&00                     ; &2A04
    JSR OSBYTE                   ; &2A06  &0F: flush all buffers
.hc4
    LDA #control_quit            ; &2A09
    BIT control_state            ; &2A0B
    BEQ hc5                      ; &2A0D
    JSR restore_system_irq       ; &2A0F
    LDA #&7E                     ; &2A12
    LDX #&00                     ; &2A14
    LDY #&00                     ; &2A16
    JSR OSBYTE                   ; &2A18  &7E: acknowledge Escape
    JMP return_to_main_menu      ; &2A1B
.hc5
    RTS                          ; &2A1E
; Entry: A selects the sprite and player_x/player_y give its position.
; Exit: selects and draws the sprite, collecting background pixels.
.draw_player_sprite
    JSR shift_a_left_four        ; &2A1F
    LDX #&00                     ; &2A22
    STX scratch_ptr+1            ; &2A24
    ASL A                        ; &2A26
    ROL scratch_ptr+1            ; &2A27
    ASL A                        ; &2A29
    ROL scratch_ptr+1            ; &2A2A
    STA scratch_ptr              ; &2A2C
    CLC                          ; &2A2E
    ADC #<player_sprite_table   ; &2A2F
    STA scratch_ptr              ; &2A31
    STA player_sprite_data       ; &2A33
    LDA scratch_ptr+1            ; &2A35
    ADC #>player_sprite_table   ; &2A37
    STA scratch_ptr+1            ; &2A39
    STA player_sprite_data+1     ; &2A3B
    LDA player_x                 ; &2A3D
    STA work_x                   ; &2A3F
    LDA player_y                 ; &2A41
    STA work_y                   ; &2A43
    JMP draw_player_sprite_and_collect_background ; &2A45
; X/Y specify the position; carry clear means Y contains a matching type.
; Entry: X/Y give the test position.
; Exit: carry clear and Y is the matching step type; carry set means no
;         match.
.find_staircase_step_at_position
    TXA                          ; &2A48
    CLC                          ; &2A49
    ADC #&04                     ; &2A4A
    STA scratch_a                ; &2A4C
    STY scratch_b                ; &2A4E
    LDA current_stage            ; &2A50
    ASL A                        ; &2A52
    TAY                          ; &2A53
    LDA stairs_layout_pointers-2, Y ; &2A54
    STA scratch_ptr              ; &2A57
    LDA stairs_layout_pointers-1, Y ; &2A59
    STA scratch_ptr+1            ; &2A5C
    SEC                          ; &2A5E
    LDA #&B8                     ; &2A5F
    SBC scratch_b                ; &2A61
    AND #&F8                     ; &2A63
    STA scratch_b                ; &2A65
    LSR A                        ; &2A67
    LSR A                        ; &2A68
    LSR A                        ; &2A69
    CLC                          ; &2A6A
    ADC scratch_b                ; &2A6B
    TAY                          ; &2A6D
    LDX #&00                     ; &2A6E
.fssap1
    LDA (scratch_ptr), Y          ; &2A70
    STA &05E4, X                  ; &2A72
    INY                          ; &2A75
    INX                          ; &2A76
    CPX #&09                     ; &2A77
    BCC fssap1                   ; &2A79
    LDX #&00                     ; &2A7B
.fssap2
    LDA &05E4, X                  ; &2A7D
    TAY                          ; &2A80
    BEQ fssap4                   ; &2A81
    LDA &05E5, X                  ; &2A83
    CMP scratch_a                ; &2A86
    BCS fssap4                   ; &2A88
    LDA #&04                     ; &2A8A
    CLC                          ; &2A8C
    ADC &05E6, X                  ; &2A8D
    ASL A                        ; &2A90
    ADC &05E5, X                  ; &2A91
    CMP scratch_a                ; &2A94
    BCC fssap4                   ; &2A96
    CPY #&01                     ; &2A98
    BEQ fssap3                   ; &2A9A
    CPY #&05                     ; &2A9C
.fssap3
    CLC                          ; &2A9E
    RTS                          ; &2A9F
.fssap4
    INX                          ; &2AA0
    INX                          ; &2AA1
    INX                          ; &2AA2
    CPX #&09                     ; &2AA3
    BCC fssap2                   ; &2AA5
    RTS                          ; &2AA7
; Entry: player position, controls, and animation state are current.
; Exit: updates player movement/state and redraws the player.
.update_player
    LDA player_x                 ; &2AA8
    STA previous_player_x        ; &2AAA
    LDA player_y                 ; &2AAC
    STA previous_player_y        ; &2AAE
    JSR get_player_environment   ; &2AB0
    STA player_environment_type  ; &2AB3
    LDY player_animation_offset  ; &2AB5
    CPY #&FF                     ; &2AB7
    BNE up10                     ; &2AB9
.up1
    LDA player_y                 ; &2ABB
    CMP #&3C                     ; &2ABD
    BCS up2                      ; &2ABF
    INC player_y                 ; &2AC1
    BNE up4                      ; &2AC3
.up2
    LDX #&07                     ; &2AC5
.up3
    LDA control_state            ; &2AC7
    AND movement_direction_masks, X ; &2AC9
    CMP movement_direction_masks, X ; &2ACC
    BEQ up6                      ; &2ACF
    DEX                          ; &2AD1
    BPL up3                      ; &2AD2
.up4
    JSR adjust_player_y_for_environment ; &2AD4
    JSR check_sprite_collision   ; &2AD7
    LDA #&00                     ; &2ADA
    JMP draw_player_sprite       ; &2ADC
.up5
    PLA                          ; &2ADF
    LDX #&01                     ; &2AE0
    BNE up3                      ; &2AE2
.up6
    LDA player_environment_type  ; &2AE4
    STA movement_start_environment ; &2AE6
    LDY player_movement_environment_lookup, X ; &2AE8
    BEQ up9                      ; &2AEB
    TXA                          ; &2AED
    PHA                          ; &2AEE
    CPY #&01                     ; &2AEF
    BNE up7                      ; &2AF1
    LDA player_environment_type  ; &2AF3
    CMP #&02                     ; &2AF5
    BEQ up8                      ; &2AF7
    LDA #&FB                     ; &2AF9
    JSR get_player_environment_at_y_offset ; &2AFB
    CMP #&02                     ; &2AFE
    BNE up8                      ; &2B00
    LDA frame_count              ; &2B02
    AND #&0F                     ; &2B04
    CMP #&0C                     ; &2B06
    BEQ up8                      ; &2B08
    PLA                          ; &2B0A
    JMP up4                      ; &2B0B
.up7
    LDA player_environment_type  ; &2B0E
    CMP #&02                     ; &2B10
    BEQ up5                      ; &2B12
    LDA #&05                     ; &2B14
    JSR get_player_environment_at_y_offset ; &2B16
    CMP #&02                     ; &2B19
    BNE up8                      ; &2B1B
    LDA frame_count              ; &2B1D
    AND #&0F                     ; &2B1F
    CMP #&0C                     ; &2B21
    BEQ up8                      ; &2B23
    PLA                          ; &2B25
    JMP up4                      ; &2B26
.up8
    PLA                          ; &2B29
    TAX                          ; &2B2A
.up9
    LDY player_animation_offsets, X ; &2B2B
    STY player_animation_offset  ; &2B2E
.up10
    JSR stop_player_animation_if_needed ; &2B30
    CMP #&FF                     ; &2B33
    BEQ up1                      ; &2B35
    LDA player_animation_sequences, Y ; &2B37
    BPL up12                     ; &2B3A
    LDA player_animation_sequences-1, Y ; &2B3C
    STA player_animation_offset  ; &2B3F
    CMP #&FF                     ; &2B41
    BNE up11                     ; &2B43
    JMP up1                      ; &2B45
.up11
    TAY                          ; &2B48
    JMP up10                     ; &2B49
.up12
    LDA player_animation_sequences-3, Y ; &2B4C
    CLC                          ; &2B4F
    ADC player_x                 ; &2B50
    STA player_x                 ; &2B52
    LDA player_animation_sequences-2, Y ; &2B54
    LDX player_environment_type  ; &2B57
    CPX #&02                     ; &2B59
    BNE up13                     ; &2B5B
    ASL A                        ; &2B5D
.up13
    CLC                          ; &2B5E
    ADC player_y                 ; &2B5F
    STA player_y                 ; &2B61
    LDA player_animation_sequences-1, Y ; &2B63
    JSR play_player_movement_sound ; &2B66
    JSR adjust_player_y_for_environment ; &2B69
    JSR check_sprite_collision   ; &2B6C
    LDA player_animation_offset  ; &2B6F
    CLC                          ; &2B71
    ADC #&04                     ; &2B72
    STA player_animation_offset  ; &2B74
    TAY                          ; &2B76
    LDA player_animation_sequences-4, Y ; &2B77
    JMP draw_player_sprite       ; &2B7A
; Entry: player position and animation state are current.
; Exit: stops/resets animation when required; A is &FF on the reset
;         path.
.stop_player_animation_if_needed
    LDA player_y                 ; &2B7D
    CMP #&28                     ; &2B7F
    BCC spaik1                   ; &2B81
    LDA movement_start_environment ; &2B83
    CMP #&02                     ; &2B85
    BNE spaik2                   ; &2B87
    LDA player_environment_type  ; &2B89
    CMP #&03                     ; &2B8B
    BNE spaik2                   ; &2B8D
    LDA player_y                 ; &2B8F
    AND #&F8                     ; &2B91
    ORA #&04                     ; &2B93
    STA player_y                 ; &2B95
.spaik1
    LDA #&FF                     ; &2B97
    STA player_animation_offset  ; &2B99
.spaik2
    RTS                          ; &2B9B

; Lookup table.
.player_movement_environment_lookup
    EQUB &00, &00, &01, &02, &01, &01, &02, &02                 ; &2B9C  ........
; Entry: player position is set.
; Exit: increments player_y when the environment requires the
;         adjustment.
.adjust_player_y_for_environment
    JSR get_player_environment   ; &2BA4
    CMP #&02                     ; &2BA7
    BNE apyfe1                   ; &2BA9
    INC player_y                 ; &2BAB
.apyfe1
    RTS                          ; &2BAD
; Entry: player_x/player_y identify the player.
; Exit: returns the environment code in A.
.get_player_environment
    LDA #&FD                     ; &2BAE
    JSR get_player_environment_at_y_offset ; &2BB0
    CMP #&02                     ; &2BB3
    BEQ gpe1                     ; &2BB5
    LDA #&01                     ; &2BB7
    JSR get_player_environment_at_y_offset ; &2BB9
.gpe1
    RTS                          ; &2BBC
; Entry: A identifies the movement action.
; Exit: queues its sound for supported actions; otherwise returns
;         without sound.
.play_player_movement_sound
    CMP #&01                     ; &2BBD
    BNE ppms1                    ; &2BBF
    JMP queue_player_movement_sound_a ; &2BC1
.ppms1
    CMP #&02                     ; &2BC4
    BNE ppms2                    ; &2BC6
    JMP queue_player_movement_sound_b ; &2BC8
.ppms2
    RTS                          ; &2BCB
; Entry: A is a vertical offset from player_y.
; Exit: returns the environment code in A, using 1 when no step is
;         present.
.get_player_environment_at_y_offset
    LDX player_x                 ; &2BCC
    CLC                          ; &2BCE
    ADC player_y                 ; &2BCF
    TAY                          ; &2BD1
    JSR find_staircase_step_at_position ; &2BD2
    LDA #&01                     ; &2BD5
    BCS gpeayo1                  ; &2BD7
    LDA staircase_environment_lookup, Y ; &2BD9
.gpeayo1
    RTS                          ; &2BDC

; Lookup table.
.staircase_environment_lookup
    EQUB &00, &02, &03, &03, &03, &02                         ; &2BDD  ......
; Entry: current/previous player positions and sprite data are set.
; Exit: updates player_collision_mask and restores covered background
;         pixels.
.check_sprite_collision
    LDA previous_player_x        ; &2BE3
    STA work_x                   ; &2BE5
    LDA previous_player_y        ; &2BE7
    STA work_y                   ; &2BE9
    LDA #&00                     ; &2BEB
    STA player_collision_mask    ; &2BED
    JSR calculate_screen_address ; &2BEF
    LDA player_sprite_data       ; &2BF2
    STA scratch_ptr              ; &2BF4
    LDA player_sprite_data+1     ; &2BF6
    STA scratch_ptr+1            ; &2BF8
    JSR csc1                     ; &2BFA
; Entry: collision screen/source pointers and player_collision_mask are
;         initialized.
; Exit: scans/composites the sprite and records collisions.
.csc1
    JSR csc2                     ; &2BFD
; Entry: collision screen/source pointers and player_collision_mask are
;         initialized.
; Exit: scans/composites the sprite and records collisions.
.csc2
    LDX #&10                     ; &2C00
    LDY #&00                     ; &2C02
.csc3
    LDA (scratch_ptr), Y          ; &2C04
    BEQ csc4                     ; &2C06
    EOR (screen_ptr), Y           ; &2C08
    AND #&0F                     ; &2C0A
    CMP (scratch_ptr), Y          ; &2C0C
    BEQ csc4                     ; &2C0E
    ORA player_collision_mask    ; &2C10
    STA player_collision_mask    ; &2C12
    LDA (screen_ptr), Y           ; &2C14
    AND #&F0                     ; &2C16
    STA (screen_ptr), Y           ; &2C18
.csc4
    INC scratch_ptr              ; &2C1A
    BNE csc5                     ; &2C1C
    INC scratch_ptr+1            ; &2C1E
.csc5
    JSR advance_screen_scanline  ; &2C20
    DEX                          ; &2C23
    BNE csc3                     ; &2C24
    JSR next_screen_column_after_16_scanlines ; &2C26
    LDA player_collision_mask    ; &2C29
    AND #&0F                     ; &2C2B
    STA player_collision_mask    ; &2C2D
    RTS                          ; &2C2F

; Movement masks, ordered from single directions to diagonals.
.movement_direction_masks
    EQUB control_right, control_left, control_up, control_down ; &2C30
    EQUB control_right + control_up, control_left + control_up ; &2C34
    EQUB control_right + control_down, control_left + control_down ; &2C36
; Lookup tables and game data.
.player_animation_offsets
    EQUB &00, &14, &28, &3C, &50, &60, &70                     ; &2C38  ..(<P`p
; These four staggered bases precede the action sequence: sprite selection
; uses -4 with Y advanced by four; X, Y, and sound use -3, -2, and -1.
    EQUB &80                                             ; &2C3F  .
    EQUB &02                                             ; &2C40  .
    EQUB &00                                             ; &2C41  .
    EQUB &01                                             ; &2C42  .
.player_animation_sequences
    EQUB &09, &02, &00, &00, &0A, &02, &00, &02, &09, &02, &00, &00 ; &2C43  ............
    EQUB &0B, &00, &00, &FF, &FF, &FE, &00, &01, &0C, &FE, &00, &00 ; &2C4F  ............
    EQUB &0D, &FE, &00, &02, &0C, &FE, &00, &00, &0E, &00, &00, &FF ; &2C5B  ............
    EQUB &FF, &00, &FE, &01, &04, &00, &FE, &00, &05, &00, &FE, &02 ; &2C67  ............
    EQUB &04, &00, &FE, &00, &05, &00, &00, &FF, &FF, &00, &02, &01 ; &2C73  ............
    EQUB &04, &00, &02, &00, &05, &00, &02, &02, &04, &00, &02, &00 ; &2C7F  ............
    EQUB &05, &00, &00, &FF, &FF, &02, &FD, &01, &01, &02, &FE, &01 ; &2C8B  ............
    EQUB &02, &02, &FD, &00, &03, &00, &00, &FF, &FF, &FE, &FD, &01 ; &2C97  ............
    EQUB &06, &FE, &FE, &01, &07, &FE, &FD, &00, &08, &00, &00, &FF ; &2CA3  ............
    EQUB &FF, &02, &03, &01, &01, &02, &02, &01, &02, &02, &03, &00 ; &2CAF  ............
    EQUB &03, &00, &00, &FF, &FF, &FE, &03, &01, &06, &FE, &02, &01 ; &2CBB  ............
    EQUB &07, &FE, &03, &00, &08, &00, &00, &FF, &FF             ; &2CC7  .........
; Entry: A is the starting screen row.
; Exit: draws the stage-4 background from its bitmap data.
.draw_stage4_background
    STA work_y                   ; &2CD0
    LDA #&00                     ; &2CD2
    STA work_x                   ; &2CD4
    JSR calculate_screen_address ; &2CD6
    JSR draw_stage4_24x24_background ; &2CD9
    JSR draw_stage4_24x24_background ; &2CDC
    JSR draw_stage4_repeated_background_tile ; &2CDF
    JSR draw_stage4_16x24_background_a ; &2CE2
    JSR draw_stage4_16x24_background_a ; &2CE5
    JSR draw_stage4_repeated_background_tile ; &2CE8
    JSR draw_stage4_24x24_background ; &2CEB
    JSR draw_stage4_24x24_background ; &2CEE
    LDA work_y                   ; &2CF1
    SEC                          ; &2CF3
    SBC #&18                     ; &2CF4
    STA work_y                   ; &2CF6
    LDA #&30                     ; &2CF8
    STA work_x                   ; &2CFA
    JSR calculate_screen_address ; &2CFC
    JSR draw_stage4_16x24_background_b ; &2CFF
    LDA #&60                     ; &2D02
    STA work_x                   ; &2D04
    JSR calculate_screen_address ; &2D06
    JMP draw_stage4_16x24_background_b ; &2D09
    EQUB &D0, &3A                                         ; &2D0C  .:
; Entry: scratch_ptr/screen_ptr address source/destination and Y is the
;         last byte index.
; Exit: copies Y+1 bytes and advances scratch_ptr.
.copy_graphics_row_to_screen
    TYA                          ; &2D0E
    PHA                          ; &2D0F
.cgrts1
    LDA (scratch_ptr), Y          ; &2D10
    STA (screen_ptr), Y           ; &2D12
    DEY                          ; &2D14
    BPL cgrts1                   ; &2D15
    PLA                          ; &2D17
    SEC                          ; &2D18
    ADC scratch_ptr              ; &2D19
    STA scratch_ptr              ; &2D1B
    BCC cgrts2                   ; &2D1D
    INC scratch_ptr+1            ; &2D1F
.cgrts2
    RTS                          ; &2D21
; Entry: screen_ptr addresses a screen row.
; Exit: advances it by one character row (eight scanlines).
.advance_screen_character_row
    LDA screen_ptr               ; &2D22
    CLC                          ; &2D24
    ADC #<screen_row_bytes       ; &2D25
    STA screen_ptr               ; &2D27
    LDA screen_ptr+1             ; &2D29
    ADC #>screen_row_bytes       ; &2D2B
    STA screen_ptr+1             ; &2D2D
    RTS                          ; &2D2F
; Entry: no arguments.
; Exit: selects and draws the 24x24 stage-4 background graphic.
.draw_stage4_24x24_background
    LDA #<stage4_background_bitmap_c ; &2D30
    STA scratch_ptr              ; &2D32
    LDA #>stage4_background_bitmap_c ; &2D34
    STA scratch_ptr+1            ; &2D36
    LDY #&5F                     ; &2D38
    BNE draw_stage4_bitmap_rows  ; &2D3A
; Entry: no arguments.
; Exit: selects and draws stage-4 background graphic A.
.draw_stage4_16x24_background_a
    LDA #<stage4_background_bitmap_a ; &2D3C
    STA scratch_ptr              ; &2D3E
    LDA #>stage4_background_bitmap_a ; &2D40
    STA scratch_ptr+1            ; &2D42
    LDY #&3F                     ; &2D44
    BNE draw_stage4_bitmap_rows  ; &2D46
; Entry: no arguments.
; Exit: selects and draws stage-4 background graphic B.
.draw_stage4_16x24_background_b
    LDA #<stage4_background_bitmap_b ; &2D48
    STA scratch_ptr              ; &2D4A
    LDA #>stage4_background_bitmap_b ; &2D4C
    STA scratch_ptr+1            ; &2D4E
    LDY #&3F                     ; &2D50
.draw_stage4_bitmap_rows
    TYA                          ; &2D52
    PHA                          ; &2D53
    LDX #&03                     ; &2D54
.ds4br1
    PLA                          ; &2D56
    TAY                          ; &2D57
    PHA                          ; &2D58
    JSR copy_graphics_row_to_screen ; &2D59
    JSR advance_screen_character_row ; &2D5C
    DEX                          ; &2D5F
    BNE ds4br1                   ; &2D60
    BEQ advance_stage4_bitmap_position ; &2D62
; Entry: screen_ptr and work_x identify the tile row/position.
; Exit: repeats the background tile over the configured rows.
.draw_stage4_repeated_background_tile
    LDX #&03                     ; &2D64
    LDA #&3F                     ; &2D66
    PHA                          ; &2D68
.ds4rbt1
    LDA #<stage4_background_tile ; &2D69
    STA scratch_ptr              ; &2D6B
    LDA #>stage4_background_tile ; &2D6D
    STA scratch_ptr+1            ; &2D6F
    LDY #&3F                     ; &2D71
    JSR copy_graphics_row_to_screen ; &2D73
    JSR advance_screen_character_row ; &2D76
    DEX                          ; &2D79
    BNE ds4rbt1                  ; &2D7A
.advance_stage4_bitmap_position
    PLA                          ; &2D7C
    CLC                          ; &2D7D
    ADC #&01                     ; &2D7E
    LSR A                        ; &2D80
    LSR A                        ; &2D81
    ADC work_x                   ; &2D82
    STA work_x                   ; &2D84
    LDA work_x                   ; &2D86
    PHA                          ; &2D88
    JSR calculate_screen_address ; &2D89
    PLA                          ; &2D8C
    STA work_x                   ; &2D8D
    RTS                          ; &2D8F

; Graphics data.
.stage_graphic_tile_table
; Stage graphic tile 0: 8x8 pixels, &2D90.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &0A, &00, &0A, &00                                     ; |3...3...|
    EQUB &0A, &00, &0B, &00                                     ; |3...31..|
    EQUB &0A, &00, &0B, &00                                     ; |3...31..|
    EQUB &05, &05, &00, &03                                     ; |.3.3..11|
    EQUB &00, &0A, &01, &09                                     ; |..3..121|
    EQUB &00, &0A, &01, &03                                     ; |..3..111|
    EQUB &00, &0A, &00, &06                                     ; |..3...12|
    EQUB &00, &0A, &00, &01                                     ; |..3....1|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 1: 8x8 pixels, &2DB0.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00                                     ; |........|
    EQUB &01, &00, &03, &00                                     ; |.1..11..|
    EQUB &01, &00, &00, &02                                     ; |.1....1.|
    EQUB &02, &00, &00, &02                                     ; |1.....1.|
    EQUB &09, &00, &01, &02                                     ; |21...11.|
    EQUB &03, &00, &03, &03                                     ; |11..1111|
    EQUB &03, &03, &03, &03                                     ; |11111111|
    EQUB &01, &03, &03, &03                                     ; |.1111111|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 2: 8x8 pixels, &2DD0.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &02, &00, &00                                     ; |..1.....|
    EQUB &00, &03, &00, &00                                     ; |..11....|
    EQUB &00, &0B, &03, &00                                     ; |..3111..|
    EQUB &00, &0A, &01, &03                                     ; |..3..111|
    EQUB &00, &0A, &00, &03                                     ; |..3...11|
    EQUB &00, &0A, &00, &00                                     ; |..3.....|
    EQUB &00, &0A, &00, &00                                     ; |..3.....|
    EQUB &00, &0A, &00, &00                                     ; |..3.....|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 3: 8x8 pixels, &2DF0.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &01, &02, &03, &03                                     ; |.11.1111|
    EQUB &01, &00, &02, &01                                     ; |.1..1..1|
    EQUB &03, &01, &02, &03                                     ; |11.11.11|
    EQUB &02, &01, &00, &02                                     ; |1..1..1.|
    EQUB &00, &03, &00, &02                                     ; |..11..1.|
    EQUB &00, &02, &00, &02                                     ; |..1...1.|
    EQUB &01, &02, &01, &02                                     ; |.11..11.|
    EQUB &01, &02, &01, &02                                     ; |.11..11.|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 4: 8x8 pixels, &2E10.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &01                                     ; |.......1|
    EQUB &01, &00, &00, &01                                     ; |.1.....1|
    EQUB &01, &00, &00, &02                                     ; |.1....1.|
    EQUB &02, &00, &00, &02                                     ; |1.....1.|
    EQUB &09, &00, &01, &02                                     ; |21...11.|
    EQUB &03, &00, &03, &03                                     ; |11..1111|
    EQUB &03, &03, &03, &03                                     ; |11111111|
    EQUB &01, &03, &03, &03                                     ; |.1111111|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 5: 8x8 pixels, &2E30.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &01, &02, &03, &03                                     ; |.11.1111|
    EQUB &01, &00, &02, &01                                     ; |.1..1..1|
    EQUB &03, &01, &02, &03                                     ; |11.11.11|
    EQUB &02, &01, &00, &02                                     ; |1..1..1.|
    EQUB &00, &03, &01, &02                                     ; |..11.11.|
    EQUB &00, &03, &01, &02                                     ; |..11.11.|
    EQUB &00, &01, &03, &00                                     ; |...111..|
    EQUB &00, &01, &03, &00                                     ; |...111..|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 6: 8x8 pixels, &2E50.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00                                     ; |........|
    EQUB &00, &03, &00, &02                                     ; |..11..1.|
    EQUB &01, &00, &00, &02                                     ; |.1....1.|
    EQUB &01, &00, &00, &01                                     ; |.1.....1|
    EQUB &01, &02, &00, &06                                     ; |.11...12|
    EQUB &03, &03, &00, &03                                     ; |1111..11|
    EQUB &03, &03, &03, &03                                     ; |11111111|
    EQUB &03, &03, &03, &02                                     ; |1111111.|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 7: 8x8 pixels, &2E70.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &05, &00, &05                                     ; |...3...3|
    EQUB &00, &07, &00, &05                                     ; |..13...3|
    EQUB &00, &07, &00, &05                                     ; |..13...3|
    EQUB &03, &00, &0A, &0A                                     ; |11..3.3.|
    EQUB &06, &02, &05, &00                                     ; |121..3..|
    EQUB &03, &02, &05, &00                                     ; |111..3..|
    EQUB &09, &00, &05, &00                                     ; |21...3..|
    EQUB &02, &00, &05, &00                                     ; |1....3..|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 8: 8x8 pixels, &2E90.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &03, &03, &01, &02                                     ; |1111.11.|
    EQUB &02, &01, &00, &02                                     ; |1..1..1.|
    EQUB &03, &01, &02, &03                                     ; |11.11.11|
    EQUB &01, &00, &02, &01                                     ; |.1..1..1|
    EQUB &01, &00, &03, &00                                     ; |.1..11..|
    EQUB &01, &00, &01, &00                                     ; |.1...1..|
    EQUB &01, &02, &01, &02                                     ; |.11..11.|
    EQUB &01, &02, &01, &02                                     ; |.11..11.|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 9: 8x8 pixels, &2EB0.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &01, &00                                     ; |.....1..|
    EQUB &00, &00, &03, &00                                     ; |....11..|
    EQUB &00, &03, &07, &00                                     ; |..1113..|
    EQUB &03, &02, &05, &00                                     ; |111..3..|
    EQUB &03, &00, &05, &00                                     ; |11...3..|
    EQUB &00, &00, &05, &00                                     ; |.....3..|
    EQUB &00, &00, &05, &00                                     ; |.....3..|
    EQUB &00, &00, &05, &00                                     ; |.....3..|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 10: 8x8 pixels, &2ED0.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &03, &03, &01, &02                                     ; |1111.11.|
    EQUB &02, &01, &00, &02                                     ; |1..1..1.|
    EQUB &03, &01, &02, &03                                     ; |11.11.11|
    EQUB &01, &00, &02, &01                                     ; |.1..1..1|
    EQUB &01, &02, &03, &00                                     ; |.11.11..|
    EQUB &01, &02, &03, &00                                     ; |.11.11..|
    EQUB &00, &03, &02, &00                                     ; |..111...|
    EQUB &00, &03, &02, &00                                     ; |..111...|
    END_SPRITE sprite_address, 4, 8
}
; Stage graphic tile 11: 8x8 pixels, &2EF0.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &02, &00, &00, &00                                     ; |1.......|
    EQUB &02, &00, &00, &02                                     ; |1.....1.|
    EQUB &01, &00, &00, &02                                     ; |.1....1.|
    EQUB &01, &00, &00, &01                                     ; |.1.....1|
    EQUB &01, &02, &00, &06                                     ; |.11...12|
    EQUB &03, &03, &00, &03                                     ; |1111..11|
    EQUB &03, &03, &03, &03                                     ; |11111111|
    EQUB &03, &03, &03, &02                                     ; |1111111.|
    END_SPRITE sprite_address, 4, 8
}
; Draw the tile selected by A as four columns of eight scanlines.
; Entry: A selects the tile and screen_ptr is its destination.
; Exit: draws the tile graphic.
.draw_stage_graphic_tile
    LDX #&00                     ; &2F10
    STX scratch_b                ; &2F12
    ASL A                        ; &2F14
    ASL A                        ; &2F15
    ASL A                        ; &2F16
    ASL A                        ; &2F17
    ASL A                        ; &2F18
    ROL scratch_b                ; &2F19
    CLC                          ; &2F1B
    ADC #<stage_graphic_tile_table ; &2F1C
    STA scratch_ptr              ; &2F1E
    LDA #>stage_graphic_tile_table ; &2F20
    ADC scratch_b                ; &2F22
    STA scratch_ptr+1            ; &2F24
    JSR dsgt1                    ; &2F26
; Entry: screen_ptr and scratch_ptr identify the tile
;         destination/source.
; Exit: draws the tile rows and advances the source pointer.
.dsgt1
    JSR dsgt2                    ; &2F29
; Entry: screen_ptr and scratch_ptr identify the tile
;         destination/source.
; Exit: draws the tile rows and advances the source pointer.
.dsgt2
    LDY #&00                     ; &2F2C
.dsgt3
    LDA (screen_ptr, X)           ; &2F2E
    AND #&F0                     ; &2F30
    ORA (scratch_ptr), Y          ; &2F32
    STA (screen_ptr, X)           ; &2F34
    JSR advance_screen_scanline  ; &2F36
    INY                          ; &2F39
    CPY #&08                     ; &2F3A
    BCC dsgt3                    ; &2F3C
    JSR next_screen_column_after_8_scanlines ; &2F3E
    LDA scratch_ptr              ; &2F41
    CLC                          ; &2F43
    ADC #&08                     ; &2F44
    STA scratch_ptr              ; &2F46
    BCC dsgt4                    ; &2F48
    INC scratch_ptr+1            ; &2F4A
.dsgt4
    RTS                          ; &2F4C
; Entry: screen_ptr is after eight tile columns.
; Exit: moves it to the next tile row.
.advance_tile_row_after_8_columns
    LDA screen_ptr               ; &2F4D
    CLC                          ; &2F4F
    ADC #<(screen_row_bytes - &40) ; &2F50
    STA screen_ptr               ; &2F52
    LDA screen_ptr+1             ; &2F54
    ADC #>(screen_row_bytes - &40) ; &2F56
    STA screen_ptr+1             ; &2F58
    RTS                          ; &2F5A
; Entry: X/Y are the object position.
; Exit: draws the scripted object using left-facing graphics.
.draw_scripted_object_facing_left
    STX work_x                   ; &2F5B
    STY work_y                   ; &2F5D
    JSR calculate_screen_address ; &2F5F
    LDA #&00                     ; &2F62
    JSR draw_stage_graphic_tile  ; &2F64
    LDX stage_animation_phase    ; &2F67
    LDA scripted_object_left_top_tiles, X ; &2F69
    JSR draw_stage_graphic_tile  ; &2F6C
    JSR advance_tile_row_after_8_columns ; &2F6F
    LDA #&02                     ; &2F72
    JSR draw_stage_graphic_tile  ; &2F74
    LDX stage_animation_phase    ; &2F77
    LDA scripted_object_left_bottom_tiles, X ; &2F79
    JMP draw_stage_graphic_tile  ; &2F7C
.draw_scripted_object_facing_right
    STX work_x                   ; &2F7F
    STY work_y                   ; &2F81
    JSR calculate_screen_address ; &2F83
    LDX stage_animation_phase    ; &2F86
    LDA scripted_object_right_top_tiles, X ; &2F88
    JSR draw_stage_graphic_tile  ; &2F8B
    LDA #&07                     ; &2F8E
    JSR draw_stage_graphic_tile  ; &2F90
    JSR advance_tile_row_after_8_columns ; &2F93
    LDX stage_animation_phase    ; &2F96
    LDA scripted_object_right_bottom_tiles, X ; &2F98
    JSR draw_stage_graphic_tile  ; &2F9B
    LDA #&09                     ; &2F9E
    JMP draw_stage_graphic_tile  ; &2FA0

; Graphics selection tables.
.scripted_object_left_top_tiles
    EQUB &01, &01, &04, &04                                 ; &2FA3  ....
.scripted_object_left_bottom_tiles
    EQUB &03, &05, &03, &05                                 ; &2FA7  ....
.scripted_object_right_top_tiles
    EQUB &06, &06, &0B, &0B                                 ; &2FAB  ....
.scripted_object_right_bottom_tiles
    EQUB &08, &0A, &08, &0A                                 ; &2FAF  ....
; Entry: X is the object slot.
; Exit: returns the next script bit in A bit 0 and preserves X.
.read_script_bit
    PHA                          ; &2FB3
    TXA                          ; &2FB4
    PHA                          ; &2FB5
    ASL A                        ; &2FB6
    TAX                          ; &2FB7
    LDA object_script_bits_remaining, X ; &2FB8
    BNE rsb1                     ; &2FBA
    LDA #&08                     ; &2FBC
    STA object_script_bits_remaining, X ; &2FBE
    LDA (object_script_pointer, X) ; &2FC0
    STA object_script_bit_buffer, X ; &2FC2
    INC object_script_pointer, X  ; &2FC4
    BNE rsb1                     ; &2FC6
    INC object_script_pointer+1, X ; &2FC8
.rsb1
    LDA #&00                     ; &2FCA
    ASL object_script_bit_buffer, X ; &2FCC
    DEC object_script_bits_remaining, X ; &2FCE
    PLA                          ; &2FD0
    TAX                          ; &2FD1
    PLA                          ; &2FD2
    ROL A                        ; &2FD3
    RTS                          ; &2FD4
; Entry: X is the object slot and Y is the bit count.
; Exit: returns the assembled bits in A.
.read_script_bits
    LDA #&00                     ; &2FD5
.rsbs1
    JSR read_script_bit          ; &2FD7
    DEY                          ; &2FDA
    BNE rsbs1                    ; &2FDB
    RTS                          ; &2FDD
; Entry: X is the object slot.
; Exit: advances its script/state and applies its current action.
.update_scripted_object
    LDA #&00                     ; &2FDE
    STA object_environment_flag  ; &2FE0
    LDA object_y, X               ; &2FE2
    BEQ usobj4                   ; &2FE4
    TAY                          ; &2FE6
    DEY                          ; &2FE7
    DEY                          ; &2FE8
    DEY                          ; &2FE9
    TXA                          ; &2FEA
    PHA                          ; &2FEB
    LDA object_x, X               ; &2FEC
    TAX                          ; &2FEE
    JSR find_staircase_step_at_position ; &2FEF
    CPY #&01                     ; &2FF2
    BEQ usobj1                   ; &2FF4
    CPY #&05                     ; &2FF6
    BNE usobj2                   ; &2FF8
.usobj1
    INC object_environment_flag  ; &2FFA
.usobj2
    PLA                          ; &2FFC
    TAX                          ; &2FFD
    LDA object_script_counter, X  ; &2FFE
    BNE usobj3                   ; &3000
    LDA #&08                     ; &3002
    STA object_script_counter, X  ; &3004
    LDY #&03                     ; &3006
    JSR read_script_bits         ; &3008
    STA object_script_action, X   ; &300B
    CMP #&05                     ; &300D
    BCS usobj3                   ; &300F
    LDY #&08                     ; &3011
    JSR read_script_bits         ; &3013
    STA object_script_counter, X  ; &3016
.usobj3
    LDA object_script_action, X   ; &3018
    ASL A                        ; &301A
    TAY                          ; &301B
    LDA script_action_address_low, Y ; &301C
    STA dispatch_ptr             ; &301F
    LDA script_action_address_high, Y ; &3021
    STA dispatch_ptr+1           ; &3024
    TXA                          ; &3026
    PHA                          ; &3027
    JSR dispatch_script_action   ; &3028
    PLA                          ; &302B
    TAX                          ; &302C
    DEC object_script_counter, X  ; &302D
.usobj4
    RTS                          ; &302F
; Entry: X is the object slot and dispatch_ptr addresses its action
;         routine.
; Exit: transfers to that action routine.
.dispatch_script_action
    JMP (dispatch_ptr)           ; &3030
.script_action_move_right
    LDA object_x, X               ; &3033
    STA work_x                   ; &3035
    LDA object_y, X               ; &3037
    STA work_y                   ; &3039
    JSR clear_low_nibble_16_scanlines ; &303B
    LDA object_environment_flag  ; &303E
    BEQ samr1                    ; &3040
    LDA object_x, X               ; &3042
    STA work_x                   ; &3044
    JSR clear_low_nibble_two_scanlines ; &3046
    INC object_y, X               ; &3049
.samr1
    INC object_x, X               ; &304B
    INC object_x, X               ; &304D
    LDA object_x, X               ; &304F
    LDY object_y, X               ; &3051
    TAX                          ; &3053
    JMP draw_scripted_object_facing_right ; &3054
.script_action_move_left
    LDA object_x, X               ; &3057
    CLC                          ; &3059
    ADC #&0E                     ; &305A
    STA work_x                   ; &305C
    LDA object_y, X               ; &305E
    STA work_y                   ; &3060
    JSR clear_low_nibble_16_scanlines ; &3062
    LDA object_environment_flag  ; &3065
    BEQ saml1                    ; &3067
    LDA object_x, X               ; &3069
    STA work_x                   ; &306B
    JSR clear_low_nibble_two_scanlines ; &306D
    INC object_y, X               ; &3070
.saml1
    DEC object_x, X               ; &3072
    DEC object_x, X               ; &3074
    LDA object_x, X               ; &3076
    LDY object_y, X               ; &3078
    TAX                          ; &307A
    JMP draw_scripted_object_facing_left ; &307B
.script_action_stand
    LDA object_environment_flag  ; &307E
    BEQ sas1                     ; &3080
    LDA object_x, X               ; &3082
    STA work_x                   ; &3084
    LDA object_y, X               ; &3086
    STA work_y                   ; &3088
    JSR clear_low_nibble_two_scanlines ; &308A
    INC object_y, X               ; &308D
.sas1
    LDA object_x, X               ; &308F
    STA work_x                   ; &3091
    LDA object_y, X               ; &3093
    STA work_y                   ; &3095
    JSR calculate_screen_address ; &3097
    LDA #<scripted_object_sprite ; &309A
    STA scratch_ptr              ; &309C
    LDA #>scripted_object_sprite ; &309E
    STA scratch_ptr+1            ; &30A0
    LDA #&00                     ; &30A2
    JMP draw_offset_16x16_sprite ; &30A4
.script_action_drop_delayed
    LDA object_script_counter, X  ; &30A7
    CMP #&08                     ; &30A9
    BNE script_action_drop       ; &30AB
    LDA frame_count              ; &30AD
    AND #&0F                     ; &30AF
    BEQ script_action_drop       ; &30B1
    INC object_script_counter, X  ; &30B3
    RTS                          ; &30B5
.script_action_drop
    LDA object_x, X               ; &30B6
    STA work_x                   ; &30B8
    LDA object_y, X               ; &30BA
    STA work_y                   ; &30BC
    JSR clear_low_nibble_two_scanlines ; &30BE
    INC object_y, X               ; &30C1
    LDA object_x, X               ; &30C3
    STA work_x                   ; &30C5
    LDA object_y, X               ; &30C7
    STA work_y                   ; &30C9
    LDA #&00                     ; &30CB
    JMP draw_scripted_object_with_offset ; &30CD
.script_action_synchronise
    LDA object_script_counter, X  ; &30D0
    CMP #&01                     ; &30D2
    BNE sasy3                    ; &30D4
    TXA                          ; &30D6
    PHA                          ; &30D7
    LDX #&05                     ; &30D8
    LDA #&08                     ; &30DA
    LDY #&64                     ; &30DC
.sasy1
    CMP object_script_action, X   ; &30DE
    BNE sasy2                    ; &30E0
    STY object_script_counter, X  ; &30E2
.sasy2
    DEX                          ; &30E4
    BPL sasy1                    ; &30E5
    PLA                          ; &30E7
    TAX                          ; &30E8
    LDA #&01                     ; &30E9
    STA object_script_counter, X  ; &30EB
.sasy3
    RTS                          ; &30ED
.script_action_disappear
    LDA object_script_counter, X  ; &30EE
    ASL A                        ; &30F0
    SEC                          ; &30F1
    SBC #&01                     ; &30F2
    EOR #&0F                     ; &30F4
    CLC                          ; &30F6
    ADC #&01                     ; &30F7
    STA scratch_a                ; &30F9
    LDA object_x, X               ; &30FB
    STA work_x                   ; &30FD
    LDA object_y, X               ; &30FF
    STA work_y                   ; &3101
    TXA                          ; &3103
    PHA                          ; &3104
    LDA scratch_a                ; &3105
    JSR draw_scripted_object_with_offset ; &3107
    PLA                          ; &310A
    TAX                          ; &310B
    LDA object_script_counter, X  ; &310C
    CMP #&01                     ; &310E
    BNE script_action_synchronise ; &3110
    JMP reset_object_script      ; &3112

; Two interleaved byte views of the indirect script-action dispatch table.
.dispatch_table
.script_action_address_low
    EQUB <script_action_move_right                     ; &3115
.script_action_address_high
    EQUB >script_action_move_right                     ; &3116
    EQUW script_action_move_left, script_action_stand, 0, 0 ; &3117
    EQUW script_action_drop_delayed, script_action_drop ; &311F
    EQUW script_action_disappear, script_action_synchronise ; &3123
; Entry: scripted-object state is initialized.
; Exit: updates all active scripted objects.
.update_scripted_objects
    LDX #&05                     ; &3127
.uso1
    JSR update_scripted_object   ; &3129
    DEX                          ; &312C
    BPL uso1                     ; &312D
    RTS                          ; &312F
; Speak the character in Y when sound and the speech processor are available.
; Entry: Y is the character code.
; Exit: sends it to the speech device when speech is available and
;         enabled.
.speak_character_if_enabled
    STY scratch_a                ; &3130
    LDA #&EB                     ; &3132
    LDY #&FF                     ; &3134
    LDX #&00                     ; &3136
    JSR OSBYTE                   ; &3138  &EB: read speech processor presence
    TXA                          ; &313B
    BEQ psie1                    ; &313C
    LDX #&07                     ; &313E
.scie1
    LDA speech_parameter_template, X ; &3140
    STA speech_parameter_buffer, X ; &3143
    DEX                          ; &3146
    BPL scie1                    ; &3147
    LDY scratch_a                ; &3149
    STY speech_parameter_buffer+2 ; &314B
    LDX #<speech_parameter_buffer ; &314E
    LDY #>speech_parameter_buffer ; &3150
    JMP play_sound_if_enabled    ; &3152

; OSWORD parameter data.
.speech_parameter_template
    EQUB &FF, &FF, &00, &00, &00, &00, &00, &00                 ; &3155  ........
; X and Y contain the caller's sound parameter block address.
; Entry: X/Y address an OSWORD sound block.
; Exit: submits it when sound is enabled; otherwise returns unchanged.
.play_sound_if_enabled
    LDA sound_enabled            ; &315D
    BEQ psie1                    ; &315F
    LDA #&07                     ; &3161
    JMP OSWORD                   ; &3163  &07: queue a sound
.psie1
    RTS                          ; &3166
; Entry: current_stage and stage_set_index identify the scripts.
; Exit: initializes the six object script pointers and states.
.initialise_object_scripts
    LDY current_stage            ; &3167
    DEY                          ; &3169
    TYA                          ; &316A
    ASL A                        ; &316B
    ASL A                        ; &316C
    ORA stage_set_index          ; &316D
    ASL A                        ; &316F
    ASL A                        ; &3170
    STA scratch_ptr              ; &3171
    ASL A                        ; &3173
    CLC                          ; &3174
    ADC scratch_ptr              ; &3175
    CLC                          ; &3177
    ADC #<object_script_data     ; &3178
    STA scratch_ptr              ; &317A
    LDA #>object_script_data     ; &317C
    ADC #&00                     ; &317E
    STA scratch_ptr+1            ; &3180
    LDY #&00                     ; &3182
.ios1
    LDA (scratch_ptr), Y          ; &3184
    STA scratch_a                ; &3186
    CLC                          ; &3188
    ADC #<object_script_data     ; &3189
    STA &05ED, Y                  ; &318B
    INY                          ; &318E
    LDA (scratch_ptr), Y          ; &318F
    ORA scratch_a                ; &3191
    BNE ios2                     ; &3193
    STA &05ED, Y                  ; &3195
    STA &05EC, Y                  ; &3198
    BEQ ios3                     ; &319B
.ios2
    LDA (scratch_ptr), Y          ; &319D
    ADC #>object_script_data     ; &319F
    STA &05ED, Y                  ; &31A1
.ios3
    INY                          ; &31A4
    CPY #&0C                     ; &31A5
    BCC ios1                     ; &31A7
    LDX #&17                     ; &31A9
    LDA #&00                     ; &31AB
.ios4
    STA object_script_bits_remaining, X ; &31AD  Also clears object_x and object_y
    DEX                          ; &31AF
    BPL ios4                     ; &31B0
    LDX #&05                     ; &31B2
.ios5
    JSR reset_object_script      ; &31B4
    DEX                          ; &31B7
    BPL ios5                     ; &31B8
    RTS                          ; &31BA
; Entry: X is the object slot.
; Exit: resets its bit reader, initial position/action, and script
;         timer.
.reset_object_script
    TXA                          ; &31BB
    PHA                          ; &31BC
    ASL A                        ; &31BD
    TAX                          ; &31BE
    LDA &05ED, X                  ; &31BF
    STA object_script_pointer, X  ; &31C2
    LDA &05EE, X                  ; &31C4
    STA object_script_pointer+1, X ; &31C7
    ORA object_script_pointer, X  ; &31C9
    STA scratch_a                ; &31CB
    LDA #&00                     ; &31CD
    STA object_script_bits_remaining, X ; &31CF
    STA object_script_bit_buffer, X ; &31D1
    PLA                          ; &31D3
    TAX                          ; &31D4
    LDA scratch_a                ; &31D5
    BEQ ros1                     ; &31D7
    LDY #&08                     ; &31D9
    JSR read_script_bits         ; &31DB
    STA object_x, X               ; &31DE
    LDY #&08                     ; &31E0
    JSR read_script_bits         ; &31E2
    STA object_y, X               ; &31E5
    LDY #&08                     ; &31E7
    STY object_script_action, X   ; &31E9
    LDA #&46                     ; &31EB
    STA object_script_counter, X  ; &31ED
    RTS                          ; &31EF
.ros1
    LDA #&00                     ; &31F0
    STA object_y, X               ; &31F2
    RTS                          ; &31F4

; Sound and other game data.
.object_script_data
    EQUB &C1, &00, &D5, &00, &C1, &00, &D5, &00, &00, &00, &00, &00 ; &31F5  ............
    EQUB &C1, &00, &D5, &00, &C1, &00, &D5, &00, &00, &00, &00, &00 ; &3201  ............
    EQUB &C1, &00, &D5, &00, &C1, &00, &D5, &00, &00, &00, &00, &00 ; &320D  ............
    EQUB &C1, &00, &D5, &00, &C1, &00, &D5, &00, &00, &00, &00, &00 ; &3219  ............
    EQUB &6A, &01, &6A, &01, &6A, &01, &6A, &01, &52, &01, &00, &00 ; &3225  j.j.j.j.R...
    EQUB &6A, &01, &03, &01, &6A, &01, &6A, &01, &52, &01, &00, &00 ; &3231  j...j.j.R...
    EQUB &EB, &00, &03, &01, &EB, &00, &03, &01, &52, &01, &00, &00 ; &323D  ........R...
    EQUB &EB, &00, &03, &01, &EB, &00, &03, &01, &52, &01, &00, &00 ; &3249  ........R...
    EQUB &38, &01, &38, &01, &1C, &01, &38, &01, &00, &00, &00, &00 ; &3255  8.8...8.....
    EQUB &1C, &01, &38, &01, &1C, &01, &38, &01, &00, &00, &00, &00 ; &3261  ..8...8.....
    EQUB &1C, &01, &38, &01, &1C, &01, &38, &01, &00, &00, &00, &00 ; &326D  ..8...8.....
    EQUB &1C, &01, &38, &01, &1C, &01, &38, &01, &00, &00, &00, &00 ; &3279  ..8...8.....
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00 ; &3285  ............
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00 ; &3291  ............
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00 ; &329D  ............
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00 ; &32A9  ............
    EQUB &00, &08, &3C, &04, &75, &05, &10, &54, &14, &01, &50, &29 ; &32B5  ..<.u..T..P)
    EQUB &06, &01, &08, &50, &86, &20, &A0, &29, &B8, &08, &3C, &04 ; &32C1  ...P. .)..<.
    EQUB &75, &05, &10, &54, &14, &01, &90, &51, &07, &01, &68, &78 ; &32CD  u..T...Q..hx
    EQUB &86, &20, &A0, &14, &45, &37, &00, &08, &3C, &00, &F5, &07 ; &32D9  . ..E7..<...
    EQUB &90, &54, &1E, &01, &90, &78, &22, &C0, &3A, &A1, &42, &0A ; &32E5  .T...x".:.B.
    EQUB &82, &00, &61, &0F, &01, &FB, &80, &90, &3C, &24, &68, &2A ; &32F1  ..a.....<$h*
    EQUB &A0, &A2, &0A, &82, &80, &3A, &0F, &01, &18, &06, &D4, &28 ; &32FD  .....:.....(
    EQUB &41, &50, &40, &0C, &21, &E0, &2B, &70, &08, &3C, &04, &95 ; &3309  AP@.!.+p.<..
    EQUB &05, &10, &64, &18, &02, &10, &49, &12, &C4, &2A, &A0, &A2 ; &3315  ..d...I..*..
    EQUB &0C, &80, &80, &42, &12, &21, &40, &3D, &02, &80, &AD, &C0 ; &3321  ...B.!@=....
    EQUB &08, &3C, &04, &95, &05, &10, &64, &18, &02, &10, &48, &07 ; &332D  .<....d...H.
    EQUB &C0, &36, &A0, &C2, &0E, &80, &80, &4A, &12, &21, &48, &50 ; &3339  .6.....J.!HP
    EQUB &85, &6E, &08, &3C, &00, &F5, &0A, &10, &54, &1E, &01, &90 ; &3345  .n.<....T...
    EQUB &C8, &22, &C0, &3A, &A1, &E2, &0A, &85, &00, &61, &0F, &01 ; &3351  .".:.....a..
    EQUB &FB, &80, &08, &3C, &00, &F5, &11, &90, &54, &46, &01, &90 ; &335D  ...<....TF..
    EQUB &78, &22, &C0, &3A, &A1, &92, &0A, &82, &00, &61, &0F, &01 ; &3369  x".:.....a..
    EQUB &FB, &80                                         ; &3375  ..
; Entry: no arguments.
; Exit: queues the two stage-start sound effects.
.queue_stage_start_sound_effects
    LDA #&0F                     ; &3377
    LDX #&00                     ; &3379
    LDY #&00                     ; &337B
    JSR OSBYTE                   ; &337D  &0F: flush all buffers
    LDX #<sound_block_338e       ; &3380
    LDY #>sound_block_338e       ; &3382
    JSR play_sound_if_enabled    ; &3384
    LDX #<sound_block_3396       ; &3387
    LDY #>sound_block_3396       ; &3389
    JMP play_sound_if_enabled    ; &338B

; OSWORD sound parameter blocks.
.sound_block_338e
    EQUB &01, &00, &FD, &FF, &00, &00, &FF, &00                 ; &338E
.sound_block_3396
    EQUB &02, &00, &FD, &FF, &01, &00, &FF, &00                 ; &3396
.queue_player_movement_sound_a
    LDX #<sound_block_33a5       ; &339E
    LDY #>sound_block_33a5       ; &33A0
    JMP play_sound_if_enabled    ; &33A2

; OSWORD sound parameter block.
.sound_block_33a5
    EQUB &00, &00, &F1, &FF, &05, &00, &01, &00                 ; &33A5  ........
.queue_player_movement_sound_b
    LDX #<sound_block_33b4       ; &33AD
    LDY #>sound_block_33b4       ; &33AF
    JMP play_sound_if_enabled    ; &33B1

; OSWORD sound and envelope parameter blocks.
.sound_block_33b4
    EQUB &00, &00, &F1, &FF, &06, &00, &01, &00                 ; &33B4
.envelope_33bc
    EQUB &01, &01, &00, &00, &00, &00, &00, &00, &7E, &F9, &3C, &FC ; &33BC
    EQUB &C8, &64                                         ; &33C8
.define_game_sound_envelope
    LDX #<envelope_33bc          ; &33CA
    LDY #>envelope_33bc          ; &33CC
    LDA #&08                     ; &33CE
    JMP OSWORD                   ; &33D0  &08: define a sound envelope
; Entry: no arguments.
; Exit: submits the item-collected sound block.
.play_item_collected_sound
    LDX #<sound_block_33da       ; &33D3
    LDY #>sound_block_33da       ; &33D5
    JMP play_sound_if_enabled    ; &33D7

; Sound parameter block and unclassified game data.
.sound_block_33da
    EQUB &03, &00, &01, &00, &C8, &00, &01, &00                 ; &33DA
.stage4_effect_0_bitmap
; Stage 4 effect 0: 24x16 pixels, &33E2.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &01, &02, &00, &00, &00     ; |...............11.......|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &09, &00, &00, &00     ; |................21......|
    EQUB &00, &00, &01, &00, &00, &00, &00, &01, &09, &00, &00, &00     ; |.....1.........121......|
    EQUB &00, &00, &03, &00, &00, &00, &00, &00, &06, &02, &00, &00     ; |....11..........121.....|
    EQUB &00, &01, &09, &00, &00, &01, &00, &01, &09, &00, &00, &00     ; |...121.....1...121......|
    EQUB &00, &00, &06, &02, &00, &03, &00, &06, &08, &00, &00, &00     ; |....121...11..122.......|
    EQUB &00, &00, &04, &03, &00, &01, &00, &01, &09, &00, &00, &00     ; |.....211...1...121......|
    EQUB &00, &00, &06, &02, &00, &06, &02, &00, &04, &09, &00, &00     ; |....121...121....221....|
    EQUB &00, &01, &0C, &00, &01, &09, &00, &00, &03, &02, &00, &00     ; |...122...121....111.....|
    EQUB &00, &00, &06, &02, &00, &06, &02, &00, &01, &09, &00, &00     ; |....121...121....121....|
    EQUB &00, &00, &04, &09, &00, &01, &09, &00, &06, &02, &00, &00     ; |.....221...121..121.....|
    EQUB &00, &01, &0C, &00, &00, &06, &02, &01, &06, &02, &00, &00     ; |...122....121..1121.....|
    EQUB &00, &00, &06, &02, &01, &09, &00, &00, &0C, &02, &00, &00     ; |....121..121....221.....|
    EQUB &00, &01, &0C, &00, &01, &0C, &02, &01, &0C, &02, &00, &00     ; |...122...1221..1221.....|
    EQUB &00, &01, &0C, &09, &03, &06, &03, &03, &06, &0C, &02, &00     ; |...122211112111112221...|
    EQUB &00, &06, &0C, &03, &03, &09, &03, &03, &0C, &06, &09, &00     ; |..12221111211111221221..|
    END_SPRITE sprite_address, 12, 16
}
; Stage 4 effect 1: 24x16 pixels, &34A2.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &01, &00, &00, &00, &00, &00     ; |.............1..........|
    EQUB &00, &00, &00, &00, &00, &00, &01, &00, &00, &00, &00, &00     ; |.............1..........|
    EQUB &00, &02, &00, &00, &00, &00, &04, &02, &00, &00, &00, &00     ; |..1..........21.........|
    EQUB &00, &02, &00, &01, &00, &00, &00, &09, &00, &00, &00, &00     ; |..1....1......21........|
    EQUB &00, &09, &00, &01, &02, &00, &00, &09, &00, &00, &00, &00     ; |..21...11.....21........|
    EQUB &00, &09, &00, &00, &09, &00, &00, &09, &00, &00, &00, &00     ; |..21....21....21........|
    EQUB &00, &04, &02, &00, &01, &02, &00, &04, &02, &00, &00, &00     ; |...21....11....21.......|
    EQUB &00, &04, &03, &00, &04, &02, &00, &00, &09, &00, &00, &00     ; |...211...21.....21......|
    EQUB &00, &00, &0C, &00, &00, &09, &00, &00, &0C, &02, &00, &00     ; |....22....21....221.....|
    EQUB &00, &00, &06, &02, &00, &0C, &02, &00, &06, &09, &00, &00     ; |....121...221...1221....|
    EQUB &00, &00, &04, &09, &00, &06, &09, &00, &06, &03, &00, &00     ; |.....221..1221..1211....|
    EQUB &00, &01, &0C, &00, &00, &06, &02, &01, &06, &02, &00, &00     ; |...122....121..1121.....|
    EQUB &00, &00, &06, &02, &01, &09, &00, &00, &0C, &02, &00, &00     ; |....121..121....221.....|
    EQUB &00, &01, &0C, &00, &01, &0C, &02, &01, &0C, &02, &00, &00     ; |...122...1221..1221.....|
    EQUB &00, &01, &0C, &09, &03, &06, &03, &03, &06, &0C, &02, &00     ; |...122211112111112221...|
    EQUB &00, &06, &0C, &03, &03, &09, &03, &03, &0C, &06, &09, &00     ; |..12221111211111221221..|
    END_SPRITE sprite_address, 12, 16
}
; Stage 4 effect 2: 24x16 pixels, &3562.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00     ; |........................|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00     ; |........................|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00     ; |........................|
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00     ; |........................|
    EQUB &00, &00, &00, &00, &03, &00, &00, &03, &00, &01, &00, &00     ; |........11....11...1....|
    EQUB &00, &00, &00, &01, &02, &00, &01, &08, &00, &03, &00, &00     ; |.......11....12...11....|
    EQUB &00, &00, &00, &06, &08, &01, &0C, &00, &00, &03, &00, &00     ; |......122..122....11....|
    EQUB &00, &00, &01, &06, &00, &00, &06, &02, &01, &0C, &00, &00     ; |.....112....121..122....|
    EQUB &00, &00, &01, &0C, &00, &01, &08, &00, &01, &08, &00, &00     ; |.....122...12....12.....|
    EQUB &00, &00, &06, &08, &00, &06, &08, &00, &06, &08, &00, &00     ; |....122...122...122.....|
    EQUB &00, &00, &06, &02, &00, &06, &09, &00, &06, &02, &00, &00     ; |....121...1221..121.....|
    EQUB &00, &01, &0C, &00, &00, &06, &02, &01, &06, &02, &00, &00     ; |...122....121..1121.....|
    EQUB &00, &00, &06, &02, &01, &09, &00, &01, &0C, &02, &00, &00     ; |....121..121...1221.....|
    EQUB &00, &01, &0C, &00, &01, &0C, &02, &01, &0C, &02, &00, &00     ; |...122...1221..1221.....|
    EQUB &00, &01, &0C, &09, &03, &06, &03, &03, &06, &0C, &02, &00     ; |...122211112111112221...|
    EQUB &00, &06, &0C, &03, &03, &09, &03, &03, &0C, &06, &09, &00     ; |..12221111211111221221..|
    END_SPRITE sprite_address, 12, 16
}
; Entry: A selects the effect/frame and work_x/work_y its position.
; Exit: sets the source and screen pointers for drawing.
.prepare_stage4_effect_sprite
    LDY #&00                     ; &3622
    STY scratch_ptr+1            ; &3624
    ASL A                        ; &3626
    ROL scratch_ptr+1            ; &3627
    ASL A                        ; &3629
    ROL scratch_ptr+1            ; &362A
    STA scratch_ptr              ; &362C
    CLC                          ; &362E
    LDA scratch_ptr              ; &362F
    ADC #<stage4_effect_0_bitmap ; &3631
    STA scratch_ptr              ; &3633
    LDA scratch_ptr+1            ; &3635
    ADC #>stage4_effect_0_bitmap ; &3637
    STA scratch_ptr+1            ; &3639
    JMP calculate_screen_address ; &363B
; Entry: A selects the effect/clear mode and X is its horizontal
;         position.
; Exit: draws or clears the effect at its stage position.
.draw_or_clear_stage4_effect
    STX work_x                   ; &363E
    LDX #&3C                     ; &3640
    STX work_y                   ; &3642
    CMP #&64                     ; &3644
    PHP                          ; &3646
    JSR prepare_stage4_effect_sprite ; &3647
    PLP                          ; &364A
    JSR docs4e1                  ; &364B
    JSR docs4e1                  ; &364E
; Entry: screen_ptr, scratch_ptr, and carry describe the effect
;         draw/clear operation.
; Exit: composites the effect scanlines.
.docs4e1
    JSR docs4e2                  ; &3651
; Entry: screen_ptr, scratch_ptr, and carry describe the effect
;         draw/clear operation.
; Exit: composites the effect scanlines.
.docs4e2
    JSR docs4e3                  ; &3654
; Entry: screen_ptr, scratch_ptr, and carry describe the effect
;         draw/clear operation.
; Exit: composites the effect scanlines.
.docs4e3
    LDX #&10                     ; &3657
    LDY #&00                     ; &3659
.docs4e4
    LDA (screen_ptr), Y           ; &365B
    AND #&F0                     ; &365D
    BCS docs4e5                  ; &365F
    ORA (scratch_ptr), Y          ; &3661
    INC scratch_ptr              ; &3663
    BNE docs4e5                  ; &3665
    INC scratch_ptr+1            ; &3667
.docs4e5
    STA (screen_ptr), Y           ; &3669
    PHP                          ; &366B
    JSR advance_screen_scanline  ; &366C
    PLP                          ; &366F
    DEX                          ; &3670
    BNE docs4e4                  ; &3671
    PHP                          ; &3673
    JSR next_screen_column_after_16_scanlines ; &3674
    PLP                          ; &3677
    RTS                          ; &3678

; Lookup table.
.stage4_effect_frame_patterns
    EQUB &00, &30, &60, &30                                 ; &3679  .0`0
.stage4_effect_x_positions
    EQUB &0A, &3C, &64, &78, &2A, &46, &5A, &6E, &50, &37, &14, &28 ; &367D  .<dx*FZnP7.(
    EQUB &FF                                             ; &3689  .
; Entry: no arguments.
; Exit: initializes the stage-4 effect position and timer.
.initialise_stage4_effect
    LDA #&00                     ; &368A
    STA stage4_effect_x_index    ; &368C
    STA stage4_effect_ticks      ; &368E
.select_next_stage4_effect_position
    INC stage4_effect_x_index    ; &3690
    LDX stage4_effect_x_index    ; &3692
    LDA stage4_effect_x_positions, X ; &3694
    CMP #&FF                     ; &3697
    BNE is4e2                    ; &3699
    LDA #&00                     ; &369B
    STA stage4_effect_x_index    ; &369D
    LDA stage4_effect_x_positions ; &369F
.is4e2
    STA stage4_effect_x          ; &36A2
; Entry: stage-4 effect state is initialized.
; Exit: advances its timing/frame state and draws or clears the effect.
.update_stage4_effect
    INC stage4_effect_ticks      ; &36A4
    LDA stage4_effect_ticks      ; &36A6
    CMP #&10                     ; &36A8
    BEQ us4e1                    ; &36AA
    BCS us4e2                    ; &36AC
    AND #&03                     ; &36AE
    TAX                          ; &36B0
    LDA stage4_effect_frame_patterns, X ; &36B1
    LDX stage4_effect_x          ; &36B4
    JSR draw_or_clear_stage4_effect ; &36B6
    JMP us4e2                    ; &36B9
.us4e1
    LDA #&80                     ; &36BC
    LDX stage4_effect_x          ; &36BE
    JSR draw_or_clear_stage4_effect ; &36C0
.us4e2
    LDA stage4_effect_ticks      ; &36C3
    CMP #&3C                     ; &36C5
    BCC us4e3                    ; &36C7
    LDA #&00                     ; &36C9
    STA stage4_effect_ticks      ; &36CB
    BEQ select_next_stage4_effect_position ; &36CD
.us4e3
    RTS                          ; &36CF
; Entry: player death state is active.
; Exit: animates the fall and restores the game display when the
;         sequence ends.
.animate_player_death
    LDA #&0F                     ; &36D0
    LDX #&00                     ; &36D2
    LDY #&00                     ; &36D4
    JSR OSBYTE                   ; &36D6  &0F: flush all buffers
    LDA player_x                 ; &36D9
    STA previous_player_x        ; &36DB
    LDA player_y                 ; &36DD
    STA previous_player_y        ; &36DF
    JSR check_sprite_collision   ; &36E1
    LDY #>screen_base            ; &36E4
    STY scratch_ptr+1            ; &36E6
    LDY #<screen_base            ; &36E8
    STY scratch_ptr              ; &36EA
.apd1
    LDA (scratch_ptr), Y          ; &36EC
    TAX                          ; &36EE
    AND #&05                     ; &36EF
    BEQ apd2                     ; &36F1
    TXA                          ; &36F3
    AND #&AF                     ; &36F4
    TAX                          ; &36F6
.apd2
    TXA                          ; &36F7
    AND #&0A                     ; &36F8
    BEQ apd3                     ; &36FA
    TXA                          ; &36FC
    AND #&5F                     ; &36FD
    TAX                          ; &36FF
.apd3
    TXA                          ; &3700
    STA (scratch_ptr), Y          ; &3701
    INY                          ; &3703
    BNE apd1                     ; &3704
    INC scratch_ptr+1            ; &3706
    BPL apd1                     ; &3708
    LDX #&0F                     ; &370A
.apd4
    LDA player_death_palette, X   ; &370C
    STA video_ula_palette        ; &370F
    DEX                          ; &3712
    BPL apd4                     ; &3713
.apd5
    LDA player_x                 ; &3715
    STA previous_player_x        ; &3717
    LDA player_y                 ; &3719
    STA previous_player_y        ; &371B
    INC player_y                 ; &371D
    JSR check_sprite_collision   ; &371F
    LDA #&05                     ; &3722
    JSR draw_player_sprite       ; &3724
    LDX #&00                     ; &3727
    LDY #&14                     ; &3729
.apd6
    DEX                          ; &372B
    BNE apd6                     ; &372C
    DEY                          ; &372E
    BNE apd6                     ; &372F
    LDA player_y                 ; &3731
    CMP #&C8                     ; &3733
    BCC apd5                     ; &3735
    RTS                          ; &3737
.draw_16x48_sprite
    JSR calculate_screen_address ; &3738
    JSR d16x48s1                 ; &373B
; Entry: screen_ptr and scratch_ptr describe a 16x48 sprite.
; Exit: composites the sprite scanlines and advances its pointers.
.d16x48s1
    JSR d16x48s2                 ; &373E
; Entry: screen_ptr and scratch_ptr describe a 16x48 sprite.
; Exit: composites the sprite scanlines and advances its pointers.
.d16x48s2
    JSR d16x48s3                 ; &3741
; Entry: screen_ptr and scratch_ptr describe a 16x48 sprite.
; Exit: composites the sprite scanlines and advances its pointers.
.d16x48s3
    LDX #&30                     ; &3744
    LDY #&00                     ; &3746
.d16x48s4
    LDA (screen_ptr), Y           ; &3748
    AND #&F0                     ; &374A
    ORA (scratch_ptr), Y          ; &374C
    STA (screen_ptr), Y           ; &374E
    INC scratch_ptr              ; &3750
    BNE d16x48s5                 ; &3752
    INC scratch_ptr+1            ; &3754
.d16x48s5
    JSR advance_screen_scanline  ; &3756
    DEX                          ; &3759
    BNE d16x48s4                 ; &375A
    SEC                          ; &375C
    LDA screen_ptr               ; &375D
    SBC #<(6 * screen_row_bytes - &08) ; &375F
    STA screen_ptr               ; &3761
    LDA screen_ptr+1             ; &3763
    SBC #>(6 * screen_row_bytes - &08) ; &3765
    STA screen_ptr+1             ; &3767
    RTS                          ; &3769
; Entry: stage-4 object state is initialized.
; Exit: advances and draws the object, resetting it when required.
.update_stage4_object
    LDA stage4_object_x          ; &376A
    CMP #&4A                     ; &376C
    BCC us4o1                    ; &376E
    DEC stage4_object_x          ; &3770
    LDA stage4_object_x          ; &3772
    LSR A                        ; &3774
    BCS stage4_object_done       ; &3775
    LDA #<stage4_object_sprite_a ; &3777
    STA scratch_ptr              ; &3779
    LDA #>stage4_object_sprite_a ; &377B
    STA scratch_ptr+1            ; &377D
    JMP draw_stage4_object       ; &377F
.us4o1
    LDA stage4_object_y          ; &3782
    CMP #&C8                     ; &3784
    BCS reset_stage4_object_if_due ; &3786
    INC stage4_object_y          ; &3788
    LDA #<stage4_object_sprite_b ; &378A
    STA scratch_ptr              ; &378C
    LDA #>stage4_object_sprite_b ; &378E
    STA scratch_ptr+1            ; &3790
    JMP draw_stage4_object       ; &3792
; Entry: stage-4 object state and frame_count are current.
; Exit: resets its position when the reset frame is due.
.reset_stage4_object_if_due
    LDA #&C8                     ; &3795
    STA stage4_object_y          ; &3797
    LDA frame_count              ; &3799
    AND #&0F                     ; &379B
    CMP #&07                     ; &379D
    BNE stage4_object_done       ; &379F
    LDA #&90                     ; &37A1
    STA stage4_object_x          ; &37A3
    LDA #&1C                     ; &37A5
    STA stage4_object_y          ; &37A7
.stage4_object_done
    RTS                          ; &37A9
.draw_stage4_object
    LDA stage4_object_x          ; &37AA
    STA work_x                   ; &37AC
    LDA stage4_object_y          ; &37AE
    STA work_y                   ; &37B0
    JMP draw_16x48_sprite        ; &37B2
; Entry: screen_ptr and scratch_ptr address destination/source data.
; Exit: draws the 24x16 sprite.
.draw_24x16_sprite
    JSR d24x16s1                 ; &37B5
    JSR d24x16s1                 ; &37B8
; Entry: screen_ptr and scratch_ptr describe the 24x16 sprite.
; Exit: composites its scanlines and advances its pointers.
.d24x16s1
    JSR d24x16s2                 ; &37BB
; Entry: screen_ptr and scratch_ptr describe the 24x16 sprite.
; Exit: composites its scanlines and advances its pointers.
.d24x16s2
    JSR d24x16s3                 ; &37BE
; Entry: screen_ptr and scratch_ptr describe the 24x16 sprite.
; Exit: composites its scanlines and advances its pointers.
.d24x16s3
    LDX #&10                     ; &37C1
    LDY #&00                     ; &37C3
.d24x16s4
    LDA (screen_ptr), Y           ; &37C5
    AND #&F0                     ; &37C7
    ORA (scratch_ptr), Y          ; &37C9
    STA (screen_ptr), Y           ; &37CB
    INC scratch_ptr              ; &37CD
    BNE d24x16s5                 ; &37CF
    INC scratch_ptr+1            ; &37D1
.d24x16s5
    JSR advance_screen_scanline  ; &37D3
    DEX                          ; &37D6
    BNE d24x16s4                 ; &37D7
    JSR next_screen_column_after_16_scanlines ; &37D9
    RTS                          ; &37DC
.draw_stage3_object
    LDA stage3_object_phase      ; &37DD
    LSR A                        ; &37DF
    LSR A                        ; &37E0
    AND #&03                     ; &37E1
    TAX                          ; &37E3
    LDA stage3_object_animation_offsets, X ; &37E4
    PHA                          ; &37E7
    LDA stage3_object_x          ; &37E8
    STA work_x                   ; &37EA
    LDA #&34                     ; &37EC
    STA work_y                   ; &37EE
    JSR calculate_screen_address ; &37F0
    LDA #<stage3_object_sprite_bitmap ; &37F3
    STA scratch_ptr              ; &37F5
    LDA #>stage3_object_sprite_bitmap ; &37F7
    STA scratch_ptr+1            ; &37F9
    JSR draw_24x16_sprite        ; &37FB
    PLA                          ; &37FE
    CLC                          ; &37FF
    ADC scratch_ptr              ; &3800
    STA scratch_ptr              ; &3802
    BCC ds3o1                    ; &3804
    INC scratch_ptr+1            ; &3806
.ds3o1
    LDA stage3_object_x          ; &3808
    STA work_x                   ; &380A
    LDA #&44                     ; &380C
    STA work_y                   ; &380E
    JSR calculate_screen_address ; &3810
    JSR ds3o2                    ; &3813
    JSR ds3o2                    ; &3816
; Entry: screen_ptr and scratch_ptr describe the stage-3 object sprite.
; Exit: composites the scanlines and advances its pointers.
.ds3o2
    JSR ds3o3                    ; &3819
; Entry: screen_ptr and scratch_ptr describe the stage-3 object sprite.
; Exit: composites the scanlines and advances its pointers.
.ds3o3
    JSR ds3o4                    ; &381C
; Entry: screen_ptr and scratch_ptr describe the stage-3 object sprite.
; Exit: composites the scanlines and advances its pointers.
.ds3o4
    LDX #&08                     ; &381F
    LDY #&00                     ; &3821
.ds3o5
    LDA (screen_ptr), Y           ; &3823
    AND #&F0                     ; &3825
    ORA (scratch_ptr), Y          ; &3827
    STA (screen_ptr), Y           ; &3829
    INC scratch_ptr              ; &382B
    BNE ds3o6                    ; &382D
    INC scratch_ptr+1            ; &382F
.ds3o6
    JSR advance_screen_scanline  ; &3831
    DEX                          ; &3834
    BNE ds3o5                    ; &3835
    JSR next_screen_column_after_8_scanlines ; &3837
    RTS                          ; &383A
; Entry: stage-3 object state is initialized.
; Exit: advances its animation/position and draws the object.
.update_stage3_object
    LDA frame_count              ; &383B
    LSR A                        ; &383D
    BCC us3o2                    ; &383E
    LDA player_y                 ; &3840
    CMP #&78                     ; &3842
    BCS us3o2                    ; &3844
    SEC                          ; &3846
    LDA player_x                 ; &3847
    SBC stage3_object_x          ; &3849
    BCC us3o1                    ; &384B
    CMP #&10                     ; &384D
    BCC us3o2                    ; &384F
    LDA stage3_object_x          ; &3851
    STA work_x                   ; &3853
    LDA #&34                     ; &3855
    STA work_y                   ; &3857
    JSR clear_low_nibble_24_scanlines ; &3859
    INC stage3_object_x          ; &385C
    INC stage3_object_phase      ; &385E
    JMP draw_stage3_object       ; &3860
.us3o1
    LDA stage3_object_x          ; &3863
    CLC                          ; &3865
    ADC #&16                     ; &3866
    STA work_x                   ; &3868
    LDA #&34                     ; &386A
    STA work_y                   ; &386C
    JSR clear_low_nibble_24_scanlines ; &386E
    DEC stage3_object_x          ; &3871
    INC stage3_object_phase      ; &3873
.us3o2
    JMP draw_stage3_object       ; &3875
; Entry: no arguments.
; Exit: sets the initial stage-3 object position/phase and draws it.
.initialise_stage3_object
    LDA #&01                     ; &3878
    STA stage3_object_phase      ; &387A
    LDA #&48                     ; &387C
    STA stage3_object_x          ; &387E
    JMP draw_stage3_object       ; &3880

; Stage 3 sprite pointer offsets selected by the four-frame animation phase.
.stage3_object_animation_offsets
    EQUB &00, &60, &C0, &60                                 ; &3883
.stage3_object_sprite_bitmap
; Stage 3 object: 24x16 pixels, &3887.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &00, &00, &00, &00, &00, &0A, &00, &00, &00, &00, &00, &00     ; |..........3.............|
    EQUB &00, &00, &00, &00, &05, &0F, &00, &00, &00, &00, &00, &00     ; |.........333............|
    EQUB &00, &00, &00, &00, &0F, &0F, &0A, &00, &00, &00, &00, &00     ; |........33333...........|
    EQUB &00, &00, &00, &05, &00, &00, &05, &00, &00, &00, &00, &00     ; |.......3.....3..........|
    EQUB &05, &00, &00, &0A, &0C, &04, &08, &0A, &00, &05, &00, &00     ; |.3....3.22.22.3....3....|
    EQUB &0A, &0A, &00, &0A, &0C, &04, &08, &0A, &00, &0A, &0A, &00     ; |3.3...3.22.22.3...3.3...|
    EQUB &0A, &05, &00, &0A, &00, &00, &00, &0A, &05, &00, &0A, &00     ; |3..3..3.......3..3..3...|
    EQUB &0A, &05, &00, &0A, &00, &00, &00, &0A, &05, &00, &0A, &00     ; |3..3..3.......3..3..3...|
    EQUB &0A, &05, &0F, &0F, &00, &00, &05, &0F, &0F, &00, &0A, &00     ; |3..33333.....33333..3...|
    EQUB &0A, &05, &0F, &0F, &0A, &00, &0F, &0F, &0F, &00, &0A, &00     ; |3..333333...333333..3...|
    EQUB &0A, &05, &0F, &0F, &0F, &05, &0F, &0F, &0F, &00, &0A, &00     ; |3..3333333.3333333..3...|
    EQUB &0A, &05, &0F, &0F, &0F, &05, &0F, &0F, &0F, &00, &0A, &00     ; |3..3333333.3333333..3...|
    EQUB &0A, &05, &0F, &0F, &0F, &05, &0F, &0F, &0F, &00, &0A, &00     ; |3..3333333.3333333..3...|
    EQUB &0A, &05, &0F, &05, &0F, &05, &0F, &05, &0F, &00, &0A, &00     ; |3..333.333.333.333..3...|
    EQUB &0A, &05, &0A, &05, &0F, &0F, &0F, &00, &0F, &00, &0A, &00     ; |3..33..3333333..33..3...|
    EQUB &0A, &05, &00, &05, &0F, &0F, &0F, &00, &05, &00, &0A, &00     ; |3..3...3333333...3..3...|
    END_SPRITE sprite_address, 12, 16
}
; Stage 3 animation 0: 24x8 pixels, &3947.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &0F, &0F, &00, &05, &0F, &0F, &0F, &00, &05, &0F, &0A, &00     ; |3333...3333333...3333...|
    EQUB &05, &0A, &00, &05, &0F, &0F, &0F, &00, &00, &0F, &00, &00     ; |.33....3333333....33....|
    EQUB &05, &0A, &00, &05, &0F, &0F, &0F, &00, &00, &0F, &00, &00     ; |.33....3333333....33....|
    EQUB &05, &00, &00, &05, &0F, &0F, &0F, &00, &00, &05, &00, &00     ; |.3.....3333333.....3....|
    EQUB &0A, &00, &00, &05, &00, &0A, &05, &00, &00, &0A, &00, &00     ; |3......3..3..3....3.....|
    EQUB &0A, &00, &00, &05, &00, &0A, &05, &00, &00, &0A, &00, &00     ; |3......3..3..3....3.....|
    EQUB &00, &00, &00, &0A, &05, &00, &0A, &00, &00, &00, &00, &00     ; |......3..3..3...........|
    EQUB &00, &00, &05, &00, &0A, &05, &00, &00, &00, &00, &00, &00     ; |.....3..3..3............|
    END_SPRITE sprite_address, 12, 8
}
; Stage 3 animation 1: 24x8 pixels, &39A7.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &0F, &0F, &00, &05, &0F, &0F, &0F, &00, &05, &0F, &0A, &00     ; |3333...3333333...3333...|
    EQUB &05, &0A, &00, &05, &0F, &0F, &0F, &00, &00, &0F, &00, &00     ; |.33....3333333....33....|
    EQUB &05, &0A, &00, &05, &0F, &0F, &0F, &00, &00, &0F, &00, &00     ; |.33....3333333....33....|
    EQUB &05, &00, &00, &05, &0F, &0F, &0F, &00, &00, &05, &00, &00     ; |.3.....3333333.....3....|
    EQUB &05, &00, &00, &05, &00, &0A, &05, &00, &00, &05, &00, &00     ; |.3.....3..3..3.....3....|
    EQUB &05, &00, &00, &05, &00, &0A, &05, &00, &00, &05, &00, &00     ; |.3.....3..3..3.....3....|
    EQUB &00, &00, &00, &05, &00, &0A, &05, &00, &00, &00, &00, &00     ; |.......3..3..3..........|
    EQUB &00, &00, &00, &05, &00, &0A, &05, &00, &00, &00, &00, &00     ; |.......3..3..3..........|
    END_SPRITE sprite_address, 12, 8
}
; Stage 3 animation 2: 24x8 pixels, &3A07.
{
    sprite_address = P%
    ORG sprite_workspace
    EQUB &0F, &0F, &00, &05, &0F, &0F, &0F, &00, &05, &0F, &0A, &00     ; |3333...3333333...3333...|
    EQUB &05, &0A, &00, &05, &0F, &0F, &0F, &00, &00, &0F, &00, &00     ; |.33....3333333....33....|
    EQUB &05, &0A, &00, &05, &0F, &0F, &0F, &00, &00, &0F, &00, &00     ; |.33....3333333....33....|
    EQUB &05, &00, &00, &05, &0F, &0F, &0F, &00, &00, &05, &00, &00     ; |.3.....3333333.....3....|
    EQUB &00, &0A, &00, &05, &00, &0A, &05, &00, &00, &00, &0A, &00     ; |..3....3..3..3......3...|
    EQUB &00, &0A, &00, &05, &00, &0A, &05, &00, &00, &00, &0A, &00     ; |..3....3..3..3......3...|
    EQUB &00, &00, &00, &00, &0A, &05, &00, &0A, &00, &00, &00, &00     ; |........3..3..3.........|
    EQUB &00, &00, &00, &00, &05, &00, &0A, &05, &00, &00, &00, &00     ; |.........3..3..3........|
    END_SPRITE sprite_address, 12, 8
}
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble for 24 scanlines.
.clear_low_nibble_24_scanlines
    JSR calculate_screen_address ; &3A67
    LDX #&18                     ; &3A6A
    LDY #&00                     ; &3A6C
.cln24s1
    LDA (screen_ptr), Y           ; &3A6E
    AND #&F0                     ; &3A70
    STA (screen_ptr), Y           ; &3A72
    JSR advance_screen_scanline  ; &3A74
    DEX                          ; &3A77
    BNE cln24s1                  ; &3A78
    RTS                          ; &3A7A

; Entry: A is the item sprite ID, X/Y are its coordinates.
; Exit: draws the 32-byte item sprite.
.draw_stage_item_sprite
    STX work_x                   ; &3A7B
    STY work_y                   ; &3A7D
    JSR shift_a_left_five        ; &3A7F
    TAX                          ; &3A82
    JSR calculate_screen_address ; &3A83
    LDY #&00                     ; &3A86
.dsis1
    LDA object_sprite_table, X    ; &3A88
    JSR shift_a_left_four        ; &3A8B
    AND (screen_ptr), Y           ; &3A8E
    ORA object_sprite_table, X    ; &3A90
    AND #&F0                     ; &3A93
    STA (screen_ptr), Y           ; &3A95
    INX                          ; &3A97
    INY                          ; &3A98
    CPY #&20                     ; &3A99
    BCC dsis1                    ; &3A9B
    RTS                          ; &3A9D

; Entry: current_stage selects the item records.
; Exit: draws the stage items with visible positions.
.draw_stage_items
    LDX current_stage            ; &3A9E
    DEX                          ; &3AA0
    TXA                          ; &3AA1
    ASL A                        ; &3AA2
    ASL A                        ; &3AA3
    ASL A                        ; &3AA4
    TAX                          ; &3AA5
    JSR dsi1                     ; &3AA6

; Entry: X is an item-record offset.
; Exit: draws that item when present and advances X to the next record.
.dsi1
    TXA                          ; &3AA9
    PHA                          ; &3AAA
    LDY stage_item_y_positions, X ; &3AAB
    BEQ dsi2                     ; &3AAE
    LDA stage_item_sprite_ids, X  ; &3AB0
    PHA                          ; &3AB3
    LDA stage_item_x_positions, X ; &3AB4
    TAX                          ; &3AB7
    PLA                          ; &3AB8
    JSR draw_stage_item_sprite   ; &3AB9
.dsi2
    PLA                          ; &3ABC
    CLC                          ; &3ABD
    ADC #&04                     ; &3ABE
    TAX                          ; &3AC0
    RTS                          ; &3AC1

; Game data.
.stage_item_x_positions
    EQUB &8C                                             ; &3AC2  .
.stage_item_y_positions
    EQUB &30                                             ; &3AC3  0
.stage_item_sprite_ids
    EQUB &01                                             ; &3AC4  .
.stage_item_interaction_data
    EQUB &01, &00, &00, &00, &00, &08, &30, &00, &02, &6E, &30, &02 ; &3AC5  ......0..n0.
    EQUB &05, &08, &68, &04, &02, &90, &68, &04, &05, &90, &38, &03 ; &3AD1  ..h...h...8.
    EQUB &00, &00, &00, &00, &00                             ; &3ADD  .....
; Entry: X/Y are the pixel coordinates.
; Exit: plots the indicator pixel and restores X/Y.
.plot_indicator_pixel
    STX work_x                   ; &3AE2
    TXA                          ; &3AE4
    PHA                          ; &3AE5
    STY work_y                   ; &3AE6
    TYA                          ; &3AE8
    PHA                          ; &3AE9
    JSR calculate_screen_address ; &3AEA
    LDA #&20                     ; &3AED
    STA plot_pixel_value         ; &3AEF
    LDA #&50                     ; &3AF1
    LDX screen_x_low_bit         ; &3AF3
    BEQ pip1                     ; &3AF5
    ASL A                        ; &3AF7
    LSR plot_pixel_value         ; &3AF8
.pip1
    ORA #&0F                     ; &3AFA
    STA plot_pixel_mask          ; &3AFC
    LDY #&00                     ; &3AFE
    LDA (screen_ptr), Y           ; &3B00
    AND plot_pixel_mask          ; &3B02
    ORA plot_pixel_value         ; &3B04
    STA (screen_ptr), Y           ; &3B06
    PLA                          ; &3B08
    TAY                          ; &3B09
    PLA                          ; &3B0A
    TAX                          ; &3B0B
    RTS                          ; &3B0C
; Entry: X is the initial horizontal position and A the horizontal step.
; Exit: draws the rising columns.
.draw_rising_pixel_columns
    STA plot_row_x_step          ; &3B0D
    LDA #&0C                     ; &3B0F
    STA scratch_ptr              ; &3B11
    LDA #&02                     ; &3B13
    STA scratch_ptr+1            ; &3B15
.drpc1
    LDA #&48                     ; &3B17
    SEC                          ; &3B19
    SBC scratch_ptr+1            ; &3B1A
    TAY                          ; &3B1C
.drpc2
    JSR plot_indicator_pixel     ; &3B1D
    INY                          ; &3B20
    CPY #&48                     ; &3B21
    BCC drpc2                    ; &3B23
    INC scratch_ptr+1            ; &3B25
    INC scratch_ptr+1            ; &3B27
    TXA                          ; &3B29
    CLC                          ; &3B2A
    ADC plot_row_x_step          ; &3B2B
    TAX                          ; &3B2D
    DEC scratch_ptr              ; &3B2E
    BNE drpc1                    ; &3B30
    RTS                          ; &3B32
; Entry: no arguments.
; Exit: clears the indicator area and draws the stage-4 item marker.
.draw_stage4_item_indicator
    LDA #<&5000                  ; &3B33
    STA screen_ptr               ; &3B35
    LDA #>&5000                  ; &3B37
    STA screen_ptr+1             ; &3B39
    LDX #&03                     ; &3B3B
.ds4ii1
    LDY #&7F                     ; &3B3D
.ds4ii2
    LDA (screen_ptr), Y           ; &3B3F
    AND #&0F                     ; &3B41
    STA (screen_ptr), Y           ; &3B43
    DEY                          ; &3B45
    BPL ds4ii2                   ; &3B46
    JSR advance_screen_character_row ; &3B48
    DEX                          ; &3B4B
    BNE ds4ii1                   ; &3B4C
    LDX #&44                     ; &3B4E
    LDA #&01                     ; &3B50
    JSR draw_rising_pixel_columns ; &3B52
    LDX #&5B                     ; &3B55
    LDA #&FF                     ; &3B57
    JMP draw_rising_pixel_columns ; &3B59
; Entry: lives_remaining and current_stage are set.
; Exit: draws the available life icons.
.draw_lives_remaining
    LDA #<(screen_base + 4 * screen_row_bytes)                  ; &3B5C
    STA screen_ptr               ; &3B5E
    LDA #>(screen_base + 4 * screen_row_bytes)                  ; &3B60
    STA screen_ptr+1             ; &3B62
    LDX lives_remaining          ; &3B64
    CPX #&05                     ; &3B66
    BCC dlr1                     ; &3B68
    LDX #&04                     ; &3B6A
.dlr1
    LDY #&0F                     ; &3B6C
.dlr2
    LDA lives_icon_bitmap, Y      ; &3B6E
    STA (screen_ptr), Y           ; &3B71
    DEY                          ; &3B73
    BPL dlr2                     ; &3B74
    LDA current_stage            ; &3B76
    CMP #&04                     ; &3B78
    BEQ dlr3                     ; &3B7A
    JSR advance_screen_character_row ; &3B7C
    JMP dlr4                     ; &3B7F
.dlr3
    LDA screen_ptr               ; &3B82
    CLC                          ; &3B84
    ADC #&10                     ; &3B85
    STA screen_ptr               ; &3B87
    BCC dlr4                     ; &3B89
    INC screen_ptr+1             ; &3B8B
.dlr4
    DEX                          ; &3B8D
    BNE dlr1                     ; &3B8E
    RTS                          ; &3B90
.frame_timer_irq
    LDA user_via_interrupt_flags ; &3B91
    AND #&40                     ; &3B94
    BEQ fti2                     ; &3B96
    DEC frame_timer_reloads_left ; &3B98
    BPL fti1                     ; &3B9A
    STA user_via_interrupt_enable ; &3B9C
    STA frame_timer_done         ; &3B9F
    BEQ fti2                     ; &3BA1
.fti1
    LDA #&FF                     ; &3BA3
    STA user_via_timer1_counter_low ; &3BA5
    STA user_via_timer1_counter_high ; &3BA8
.fti2
    JMP (saved_irq1v)            ; &3BAB
; Entry: timer period and reload count are set.
; Exit: arms the VIA timer and clears frame_timer_done.
.start_frame_timer
    LDA frame_timer_period_low   ; &3BAE
    STA user_via_timer1_counter_low ; &3BB0
    LDA frame_timer_period_high  ; &3BB3
    STA user_via_timer1_counter_high ; &3BB5
    LDA frame_timer_reload_count ; &3BB8
    STA frame_timer_reloads_left ; &3BBA
    LDA #&C0                     ; &3BBC
    STA user_via_interrupt_enable ; &3BBE
    LDA #&00                     ; &3BC1
    STA frame_timer_done         ; &3BC3
    RTS                          ; &3BC5
; Entry: player position/collision state are current.
; Exit: updates player_dead and stage_exit_target.
.check_player_status
    LDY #&00                     ; &3BC6
    STY player_dead              ; &3BC8
    DEY                          ; &3BCA
    STY stage_exit_target        ; &3BCB
    LDA player_collision_mask    ; &3BCD
    BNE cps2                     ; &3BCF
    LDA player_y                 ; &3BD1
    CMP #&3C                     ; &3BD3
    BCS cps1                     ; &3BD5
    JSR check_stage_exit         ; &3BD7
    CMP #&01                     ; &3BDA
    BEQ cps3                     ; &3BDC
    CMP #&02                     ; &3BDE
    BEQ cps3                     ; &3BE0
    CMP #&03                     ; &3BE2
    BEQ cps2                     ; &3BE4
.cps1
    LDA #&00                     ; &3BE6
    JSR get_player_environment_at_y_offset ; &3BE8
    CMP #&01                     ; &3BEB
    BEQ cps2                     ; &3BED
    LDA current_stage            ; &3BEF
    CMP #&04                     ; &3BF1
    BEQ cps3                     ; &3BF3
    LDA player_background_pixels ; &3BF5
    BNE cps3                     ; &3BF7
.cps2
    LDA #&FF                     ; &3BF9
    STA player_dead              ; &3BFB
.cps3
    RTS                          ; &3BFD
; Entry: player position and current_stage are set.
; Exit: processes nearby items; carry is clear when none is found.
.process_nearby_objects
    LDX current_stage            ; &3BFE
    DEX                          ; &3C00
    TXA                          ; &3C01
    ASL A                        ; &3C02
    ASL A                        ; &3C03
    ASL A                        ; &3C04
    TAX                          ; &3C05
    LDY #&02                     ; &3C06
.pno1
    LDA stage_item_x_positions, X ; &3C08
    SEC                          ; &3C0B
    SBC player_x                 ; &3C0C
    CLC                          ; &3C0E
    ADC #&04                     ; &3C0F
    CMP #&08                     ; &3C11
    BCS pno2                     ; &3C13
    LDA stage_item_y_positions, X ; &3C15
    SEC                          ; &3C18
    SBC player_y                 ; &3C19
    CLC                          ; &3C1B
    ADC #&06                     ; &3C1C
    CMP #&0A                     ; &3C1E
    BCS pno2                     ; &3C20
    LDA stage_item_interaction_data, X ; &3C22
    JMP pno3                     ; &3C25
.pno2
    INX                          ; &3C28
    INX                          ; &3C29
    INX                          ; &3C2A
    INX                          ; &3C2B
    DEY                          ; &3C2C
    BNE pno1                     ; &3C2D
    CLC                          ; &3C2F
    RTS                          ; &3C30
; Entry: X is the item-record offset.
; Exit: clears that item sprite from the screen.
.clear_stage_item_sprite
    LDA stage_item_x_positions, X ; &3C31
    STA work_x                   ; &3C34
    LDA stage_item_y_positions, X ; &3C36
    STA work_y                   ; &3C39
    JSR calculate_screen_address ; &3C3B
    LDY #&1F                     ; &3C3E
.csis1
    LDA (screen_ptr), Y           ; &3C40
    AND #&0F                     ; &3C42
    STA (screen_ptr), Y           ; &3C44
    DEY                          ; &3C46
    BPL csis1                    ; &3C47
    RTS                          ; &3C49
.pno3
    PHA                          ; &3C4A
    JSR clear_stage_item_sprite  ; &3C4B
    LDX #&00                     ; &3C4E
    STX item_collected           ; &3C50
    PLA                          ; &3C52
    LDX current_stage            ; &3C53
    CPX #&04                     ; &3C55
    BNE pno4                     ; &3C57
    LDA &05FE                    ; &3C59
    BMI pno8                     ; &3C5C
    JSR draw_stage4_item_indicator ; &3C5E
    LDA #&FF                     ; &3C61
    STA &05FE                    ; &3C63
    JSR play_item_collected_sound ; &3C66
    LDX #&64                     ; &3C69
    LDA #&0A                     ; &3C6B
    JSR add_score_repeated       ; &3C6D
    SEC                          ; &3C70
    RTS                          ; &3C71
.pno4
    LDY #&FF                     ; &3C72
.pno5
    LSR A                        ; &3C74
    INY                          ; &3C75
    BCC pno7                     ; &3C76
    PHA                          ; &3C78
    LDA &05FE, Y                  ; &3C79
    BMI pno6                     ; &3C7C
    ORA #&80                     ; &3C7E
    STA &05FE, Y                  ; &3C80
    LDA &05FB, Y                  ; &3C83
    CLC                          ; &3C86
    ADC #&04                     ; &3C87
    TAX                          ; &3C89
    TYA                          ; &3C8A
    PHA                          ; &3C8B
    LDA #&01                     ; &3C8C
    JSR draw_rising_pixel_columns ; &3C8E
    LDX #&0A                     ; &3C91
    LDA #&0A                     ; &3C93
    JSR add_score_repeated       ; &3C95
    PLA                          ; &3C98
    TAY                          ; &3C99
    LDA #&FF                     ; &3C9A
    STA item_collected           ; &3C9C
.pno6
    PLA                          ; &3C9E
.pno7
    TAX                          ; &3C9F
    BNE pno5                     ; &3CA0
.pno8
    LDA item_collected           ; &3CA2
    BEQ pno9                     ; &3CA4
    JSR play_item_collected_sound ; &3CA6
.pno9
    SEC                          ; &3CA9
    RTS                          ; &3CAA
; Entry: player position and stage-exit data are current.
; Exit: A is 1 for no exit, 2 for an available target, or 3 for a
;       matching exit whose objective is incomplete.
.check_stage_exit
    LDA player_y                 ; &3CAB
    CMP #&3C                     ; &3CAD
    BCS cse4                     ; &3CAF
    LDA current_stage            ; &3CB1
    CMP #&04                     ; &3CB3
    BNE cse1                     ; &3CB5
    LDA player_x                 ; &3CB7
    SEC                          ; &3CB9
    SBC #&3E                     ; &3CBA
    CMP #&19                     ; &3CBC
    BCS cse4                     ; &3CBE
    LDY #&00                     ; &3CC0
    LDA &05FE                    ; &3CC2
    BMI cse5                     ; &3CC5
    BPL cse4                     ; &3CC7
.cse1
    LDY #&02                     ; &3CC9
.cse2
    LDA &05FB, Y                  ; &3CCB
    CMP #&FF                     ; &3CCE
    BEQ cse3                     ; &3CD0
    LDA player_x                 ; &3CD2
    SEC                          ; &3CD4
    SBC &05FB, Y                  ; &3CD5
    CLC                          ; &3CD8
    ADC #&02                     ; &3CD9
    CMP #&0E                     ; &3CDB
    BCS cse3                     ; &3CDD
    LDA &05FE, Y                  ; &3CDF
    BMI cse5                     ; &3CE2
    BPL cse6                     ; &3CE4
.cse3
    DEY                          ; &3CE6
    BPL cse2                     ; &3CE7
.cse4
    LDA #&01                     ; &3CE9
    RTS                          ; &3CEB
.cse5
    LDA &05FE, Y                  ; &3CEC
    AND #&7F                     ; &3CEF
    STA stage_exit_target        ; &3CF1
    INY                          ; &3CF3
    LDA #&02                     ; &3CF4
    RTS                          ; &3CF6
.cse6
    INY                          ; &3CF7
    LDA #&03                     ; &3CF8
    RTS                          ; &3CFA

; Padding at the end of the relocated image.
    EQUB &00, &00, &00, &00, &00                             ; &3CFB  .....

ASSERT P% = &3D00

; Loader executes at its original load-time address, not at &3D00.
ORG &4D00
ASSERT <game_entry = <load_address
.loader_entry
    LDA #&8C                     ; &4D00
    LDX #&00                     ; &4D02
    LDY #&00                     ; &4D04
    JSR OSBYTE                   ; &4D06  &8C: select tape filing system, default speed
    LDA #<game_entry             ; &4D09  Both addresses are page-aligned.
    STA loader_dest_ptr          ; &4D0B
    STA loader_src_ptr           ; &4D0D
    LDA #>game_entry             ; &4D0F
    STA loader_dest_ptr+1        ; &4D11
    LDA #>load_address           ; &4D13
    STA loader_src_ptr+1         ; &4D15
    LDY #&00                     ; &4D17
.le1
    LDA (loader_src_ptr), Y       ; &4D19
    STA (loader_dest_ptr), Y      ; &4D1B
    INY                          ; &4D1D
    BNE le1                      ; &4D1E
    INC loader_dest_ptr+1        ; &4D20
    INC loader_src_ptr+1         ; &4D22
    LDA loader_src_ptr+1         ; &4D24
    CMP #&4D                     ; &4D26
    BNE le1                      ; &4D28
    LDA #&E1                     ; &4D2A
    LDX #&00                     ; &4D2C
    JSR OSBYTE                   ; &4D2E  &E1: set function/cursor key interpretation
    JMP game_entry               ; &4D31

; Padding at the end of the load file; not copied by the loader.
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00 ; &4D34  ............

ASSERT P% = &4D40
COPYBLOCK &4D00, &4D40, &3D00
SAVE &0A00, &3D40, &4D00, &1A00

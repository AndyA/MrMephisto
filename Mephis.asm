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

; Page 5 is shared by temporary OS blocks, drawing buffers, and game state.
; These areas overlap by design and are reused at different times.
osfile_control_block_buffer = &0500 ; OSFILE control-block staging area
sound_parameter_buffer = &0500 ; 8-byte OSWORD sound block
staircase_step_left_buffer = &0500 ; 64-byte expanded left-end frame
staircase_step_right_buffer = &0540 ; 64-byte expanded right-end frame

; Twenty-entry parallel arrays, indexed by staircase_step_index.
staircase_step_x_positions = &0580
staircase_step_y_positions = &0594
staircase_step_widths = &05A8
staircase_step_states = &05BC

speech_parameter_buffer = &05D0 ; 8-byte OSWORD speech block
; &05D8-&05E3 is not used by the game.
staircase_step_lookup_buffer = &05E4 ; Three 3-byte step descriptors
object_script_address_table = &05ED ; Six 16-bit script addresses
saved_irq1v = &05F9 ; Saved two-byte IRQ vector
; Eight bytes are copied here; the final two extend beyond page &05.
stage_layout_metadata_buffer = &05FB
; First three metadata bytes are positions; next three are state flags.
stage_object_x_positions = &05FB
stage_object_state_flags = &05FE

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
    JMP initialise_machine
.record_high_score_and_show_menu
    JSR insert_high_score
.return_to_main_menu
    JMP show_main_menu

; Initial key codes and settings.
.initial_control_key_settings
    EQUB &B7, &97, &9E, &BD, &AE, &EF, &8F, &AB                 ; &0A09  ........
; Entry: X is a key code.
; Exit: carry is set if it is down and not a configured control key;
;         registers are restored.
.test_available_key
    CPX #&FE
    BCS tak1
    CPX #&F6
    BCS tak2
.tak1
    PHA
    TYA
    PHA
    TXA
    PHA
    LDA #&81
    LDY #&FF
    JSR OSBYTE ; &81: test a particular key
    TYA
    ASL A
    PLA
    TAX
    PLA
    TAY
    PLA
    BCC tak2
    CPX key_up
    BEQ tak2
    CPX key_down
    BEQ tak2
    CPX key_left
    BEQ tak2
    CPX key_right
    BEQ tak2
    SEC
    RTS
.tak2
    CLC
    RTS
; Entry: no arguments.
; Exit: waits for a key and returns its code in X.
.select_control_key
    LDX #&FF
    LDY #&00
.sck1
    JSR test_available_key
    BCC sck4
.sck2
    LDA control_key_name_table, Y
    INY
    PHA
    AND #&7F
    JSR OSWRCH
    PLA
    BPL sck2
.sck3
    JSR test_available_key
    BCS sck3
    RTS
.sck4
    INY
    LDA control_key_name_table-1, Y
    BPL sck4
    DEX
    CPX #&85
    BNE sck1
    JMP select_control_key
; Entry: no arguments.
; Exit: prompts for and stores all control keys, then restores the
;         control-key display.
.redefine_controls
    PR MODE$ + TELETEXT$ ; &0A6C
    LDA #&E5
    LDX #&01
    JSR OSBYTE ; &E5: read/write Escape key interpretation
    LDA #&00
    STA key_up
    STA key_down
    STA key_left
    STA key_right
    LDX #&B9
.rdc1
    JSR test_available_key
    BCS rdc1
    JSR play_default_tone
    LDX #&02
.rdc2
    TXA
    PHA
    PR CHR$(&83) + CHR$(&9D) + CHR$(&84) + CHR$(&8D) + "           Key definer" + CR$ ; &0A91
    PLA
    TAX
    DEX
    BNE rdc2
    PR CR$ + CR$ + CR$ + CHR$(&81) + "  Press key for" + CR$ + CR$ + CHR$(&83) + "    Up    :" + CHR$(&88) ; &0AAB
    JSR select_control_key
    STX key_up
    PR CR$ + CR$ + CHR$(&83) + "    Down  :" + CHR$(&88) ; &0ACF
    JSR select_control_key
    STX key_down
    PR CR$ + CR$ + CHR$(&83) + "    Left  :" + CHR$(&88) ; &0AE3
    JSR select_control_key
    STX key_left
    PR CR$ + CR$ + CHR$(&83) + "    Right :" + CHR$(&88) ; &0AF7
    JSR select_control_key
    STX key_right
    LDA #&0F
    LDX #&01
    JSR OSBYTE ; &0F: flush current input buffer
    LDA #&E5
    LDX #&00
    JSR OSBYTE ; &E5: read/write Escape key interpretation
    RTS
.break_interceptor
    LDA #&F7
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &F7: set BREAK interception flag
    LDA #&C8
    LDX #&03
    LDY #&00
    JSR OSBYTE ; &C8: set BREAK/Escape actions
    JMP (&FFFC)

; BRK error block: error number and zero-terminated Escape message.
.err_escape
    BRK
    EQUB &11, "Escape", 0
.display_error_and_wait_for_key
    LDA #&7E
    JSR OSBYTE ; &7E: acknowledge Escape
    JSR OSNEWL
    LDY #&01
    LDA #&81
    JSR OSWRCH
.deawfk1
    LDA (mos_error_pointer), Y
    BEQ deawfk2
    JSR OSWRCH
    INY
    BNE deawfk1
.deawfk2
    JSR OSRDCH
    BCS err_escape
    JSR OSNEWL
    JMP initialise_game_defaults
.initialise_machine
    CLD
    LDA #&C8
    LDX #&02
    LDY #&00
    JSR OSBYTE ; &C8: set BREAK/Escape actions
    LDA &FFB7
    STA default_vector_ptr
    LDA &FFB8
    STA default_vector_ptr+1
    LDY &FFB6
    DEY
    SEI
.im1
    LDA (default_vector_ptr), Y
    STA USERV, Y ; Restore the MOS default vector table
    DEY
    BPL im1
    CLI
    LDA #&F7
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &F7: set BREAK interception flag
    LDA #&F8
    LDX #<break_interceptor
    LDY #&00
    JSR OSBYTE ; &F8: set low byte of BREAK interceptor address
    LDA #&F9
    LDX #>break_interceptor
    LDY #&00
    JSR OSBYTE ; &F9: set high byte of BREAK interceptor address
    LDA #&8C
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &8C: select tape filing system, default speed
.initialise_game_defaults
    JSR define_envelope
    JSR initialise_high_scores
    LDA #<display_error_and_wait_for_key
    STA BRKV
    LDA #>display_error_and_wait_for_key
    STA BRKV+1
    LDX #&07
.igd1
    LDA initial_control_key_settings, X
    STA key_up, X ; Also initialises &18-&1B
    DEX
    BPL igd1
.show_main_menu
    LDA #&0F
    LDX #&00
    JSR OSBYTE ; &0F: flush all buffers
    JSR display_high_scores
    PR CR$ + CR$ + "     Press" + CHR$(&88) + "SPACE" + CHR$(&89) + "for another game" + CR$ + CHR$(&88) + "K" + CHR$(&89) + "to define keys," + CHR$(&88) + "          Hi Scores" ; &0BC7
.smm1
{
    inline_text_literal_spaces = TRUE
    PR TAB$ + PROMPT_POS$ + "L" + CHR$(&89) + "to load" + TAB$ + INPUT_POS$ ; &0C08
}
    LDA #&00
    STA control_selection
    JSR poll_menu_input
    BCC smm2
{
    inline_text_literal_spaces = TRUE
    PR TAB$ + PROMPT_POS$ + "S" + CHR$(&89) + "to save" + TAB$ + INPUT_POS$ ; &0C24
}
    JSR poll_menu_input
    BCS smm1
.smm2
    CMP #&02
    BEQ smm3
    TXA
    CMP #&20
    BEQ smm6
    AND #&DF
    CMP #&53
    BEQ smm4
    CMP #&4C
    BEQ smm5
    CMP #&4B
    BNE smm1
    JSR redefine_controls
    JMP show_main_menu
.smm3
    STX control_selection
    JMP smm6
.smm4
    LDA #&00
    JSR transfer_high_scores
    JMP show_main_menu
.smm5
    LDA #&FF
    JSR transfer_high_scores
    JMP show_main_menu
.smm6
    JMP start_game
; Entry: no arguments.
; Exit: carry set means timeout; otherwise A identifies keyboard or
;         joystick input.
.poll_menu_input
    LDX #&14
.pmi1
    TXA
    PHA
    LDA #&81
    LDX #&0A
    LDY #&00
    JSR OSBYTE ; &81: read a key with a 10-centisecond timeout
    BCC pmi3
    CPY #&1B
    BNE pmi2
    LDA #&7E
    JSR OSBYTE ; &7E: acknowledge Escape
.pmi2
    LDA #&80
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &80: read joystick buttons and ADC status
    TXA
    BNE pmi4
    PLA
    TAX
    DEX
    BNE pmi1
    SEC
    RTS
.pmi3
    PLA
    CLC
    LDA #&01
    RTS
.pmi4
    PLA
    CLC
    LDA #&02
    RTS

; Entry: A is the OSFILE operation.
; Exit: passes the high-score file block to OSFILE; status follows
;         OSFILE.
.transfer_high_scores
    PHA
    PR TX_WINDOW$ + BOUNDS$ + CLS$ ; &0CA7
    LDX #&12
.ths1
    LDA score_file_control_block, X
    STA osfile_control_block_buffer, X
    DEX
    BPL ths1
    INX
    LDY #&05
    PLA
    JMP OSFILE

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
    LDX #&00
.ihs1
    LDY #&00
.ihs2
    LDA initial_high_score_entry, Y
    STA high_scores, X
    INX
    INY
    CPY #high_score_entry_size
    BCC ihs2
    TXA
    BNE ihs1
    RTS

; Initial high-score entry, copied to high_scores.
.initial_high_score_entry
    EQUD &1000
    EQUS "Euro-Byte Software"
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00      
; Entry: current score is set.
; Exit: inserts qualifying scores and obtains a name when required.
.insert_high_score
    LDA #&0F
    LDX #&00
    JSR OSBYTE ; &0F: flush all buffers
    LDY #>high_scores
    STY high_score_ptr+1
    LDY #<high_scores
    STY high_score_ptr
.ins1
    SEC
    LDX #&03
    LDY #&00
.ins2
    LDA score_bcd_0, Y
    SBC (high_score_ptr), Y
    INY
    DEX
    BNE ins2
    BCS ins3
    JMP ins11
.ins3
    LDX #&E0
.ins4
    LDA high_scores, X
    STA high_scores + high_score_entry_size, X
    DEX
    CPX high_score_ptr
    BNE ins4
    LDA high_scores, X
    STA high_scores + high_score_entry_size, X
    LDY #(high_score_entry_size - 1)
    LDA #&00
.ins5
    STA (high_score_ptr), Y
    DEY
    BPL ins5
    LDY #&03
.ins6
    LDA score_bcd_0, Y
    STA (high_score_ptr), Y
    DEY
    BPL ins6
    LDA high_score_ptr
    PHA
    JSR display_high_scores
    LDA #>high_scores
    STA high_score_ptr+1
    PLA
    STA high_score_ptr
    LDA #&1F
    JSR OSWRCH
    LDA #&09
    JSR OSWRCH
    LDA high_score_ptr
    LSR A
    LSR A
    LSR A
    LSR A
    CLC
    ADC #&05
    JSR OSWRCH
    LDA #&88
    JSR OSWRCH
    LDY #&04
.ins7
    JSR OSRDCH
    BCC ins8
    TYA
    PHA
    LDA #&7E
    JSR OSBYTE ; &7E: acknowledge Escape
    PLA
    TAY
    BNE ins7
.ins8
    CMP #&0D
    BEQ ins10
    CMP #&7F
    BNE ins9
    CPY #&04
    BEQ ins7
    JSR OSWRCH
    LDA #&00
    DEY
    STA (high_score_ptr), Y
    BNE ins7
.ins9
    CPY #high_score_entry_size
    BCS ins7
    CMP #&20
    BCC ins7
    CMP #&7E
    BCS ins7
    STA (high_score_ptr), Y
    JSR OSWRCH
    INY
    BNE ins7
.ins10
    RTS
.ins11
    LDA high_score_ptr
    CLC
    ADC #high_score_entry_size
    STA high_score_ptr
    BCS ins12
    JMP ins1
.ins12
    RTS

; Entry: A is a packed BCD byte.
; Exit: prints its two digits, suppressing leading zeroes as configured.
.print_bcd_byte
    PHA
    LSR A
    LSR A
    LSR A
    LSR A
    JSR pbb1
    PLA
; Entry: A contains a digit nibble.
; Exit: prints the digit or configured leading character via OSWRCH.
.pbb1
    AND #&0F
    BNE pbb2
    LDA score_leading_char
    BNE pbb3
.pbb2
    PHA
    LDA #&30
    STA score_leading_char
    PLA
    ORA #&30
.pbb3
    JMP OSWRCH

; Entry: X is a high-score record offset.
; Exit: prints its four score bytes and leaves X at the name field.
.print_high_score_value
    LDA #&20
    STA score_leading_char
    LDY #&04
    TXA
    ORA #&03
    TAX
.phsv1
    LDA high_scores, X
    JSR print_bcd_byte
    DEX
    DEY
    BNE phsv1
    INX
    INX
    INX
    INX
    INX
    RTS

; Entry: no arguments.
; Exit: prints the high-score table and its names.
.display_high_scores
    PR MODE$ + TELETEXT$ ; &0EBE
    JSR play_default_tone
    LDX #&02
.dhs1
    TXA
    PHA
    PR CHR$(&83) + CHR$(&9D) + CHR$(&84) + CHR$(&8D) + "         Hi Score Table" + CR$ ; &0ECB
    PLA
    TAX
    DEX
    BNE dhs1
    PR CR$ + CR$ + CR$ ; &0EE8
    LDX #&00
.dhs2
    JSR print_high_score_value
    LDA #&20
    JSR OSWRCH
    TXA
    LSR A
    LSR A
    LSR A
    LSR A
    LSR A
    AND #&03
    TAY
    LDA teletext_colour_codes, Y
    JSR OSWRCH
    LDY #&1C
.dhs3
    LDA high_scores, X
    JSR OSWRCH
    INX
    DEY
    BNE dhs3
    JSR OSNEWL
    JSR OSNEWL
    TXA
    AND #&E0
    TAX
    BNE dhs2
    RTS

; Teletext colour lookup table.
.teletext_colour_codes
    EQUB &81, &83, &85, &86                                 ; &0F21  ....
; Entry: inline text follows the JSR return address; zero terminates it
;         and high bytes encode spaces.
; Exit: prints text and returns after the terminator.
.print_inline
    PLA
    STA inline_text_ptr
    PLA
    STA inline_text_ptr+1
    LDY #&00
.pi1
    INC inline_text_ptr
    BNE pi2
    INC inline_text_ptr+1
.pi2
    LDA (inline_text_ptr), Y
    BEQ pi5
    CMP #&A0
    BCC pi4
    TAX
    LDA #&20
.pi3
    JSR OSWRCH
    INX
    BNE pi3
    BEQ pi1
.pi4
    JSR OSASCI
    BNE pi1
.pi5
    LDA inline_text_ptr+1
    PHA
    LDA inline_text_ptr
    PHA
    RTS

; OSWORD sound/envelope parameter blocks.
.envelope_0f52
    EQUB &01, &01, &00, &00, &00, &00, &00, &00, &64, &FE, &FE, &FE ; &0F52  ........d...
    EQUB &7E, &1E                                         ; &0F5E  ~.
; Entry: no arguments.
; Exit: submits the game envelope definition to OSWORD.
.define_envelope
    LDX #<envelope_0f52
    LDY #>envelope_0f52
    LDA #&08
    JMP OSWORD ; &08: define a sound envelope

; OSWORD sound parameter block.
.sound_parameter_template
    EQUB &01, &00, &01, &00, &00, &00, &06, &00                 ; &0F69  ........

.play_tone
    LDX #&07
.pt1
    LDA sound_parameter_template, X
    STA sound_parameter_buffer, X
    DEX
    BPL pt1
    STY sound_parameter_buffer+4
    LDX #<sound_parameter_buffer
    LDY #>sound_parameter_buffer
    LDA #&07
    JMP OSWORD ; &07: queue a sound

; Entry: no arguments.
; Exit: submits the default tone block to OSWORD.
.play_default_tone
    LDY #&64
    JMP play_tone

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
    JSR install_game_irq
    LDA #&03
    STA lives_remaining
    LDY #&00
    STY stage_set_index
    STY score_bcd_0
    STY score_bcd_1
    STY score_bcd_2
    STY score_bcd_3
    DEY
    STY sound_enabled
    STY player_animation_offset
    JSR queue_stage_start_sound_effects
; Start again at stage 1 after completing a set of stages.
.sg1
    LDA #&01
    STA current_stage
; Initialise the current stage and its scripted objects.
.sg2
    JSR initialise_stage
    JSR handle_controls
    JSR update_player
    JSR initialise_object_scripts
    LDY #&00
    STY stage_animation_phase
    DEY
    STY player_animation_offset
; Main game loop: arm the frame timer, update the world and player, then
; check for collisions or a stage exit.
.game_loop
    JSR start_frame_timer ; Start the timer for this iteration
    JSR update_stage ; Update stage and countdown
    JSR update_scripted_objects ; Update scripted objects
    JSR handle_controls ; Read controls and handle game options
    JSR update_player ; Update the player
    JSR process_nearby_objects ; Handle nearby interactive objects
    JSR check_player_status ; Check for a collision or stage exit
    LDA player_dead
    BEQ gl2

; A collision or an exhausted countdown costs a life; restart or end.
.gl1
    JSR animate_player_death
    DEC lives_remaining
    BNE sg2
    JMP gl5
; Wait for the timer IRQ unless the countdown has reached zero.
.gl2
    LDA countdown_bcd_0
    ORA countdown_bcd_1
    ORA countdown_bcd_2
    BEQ gl1
    LDA frame_timer_done
    BEQ gl2
    LDA stage_exit_target ; Negative means no stage exit
    BMI game_loop
    STA current_stage
    SED ; Add the remaining BCD countdown to the score
    CLC
    LDA countdown_bcd_0
    ADC score_bcd_0
    STA score_bcd_0
    LDA countdown_bcd_1
    ADC score_bcd_1
    STA score_bcd_1
    LDA countdown_bcd_2
    ADC score_bcd_2
    STA score_bcd_2
    CLD
    INC stage_exit_target ; &7F marks the end of a stage set
    BPL sg2
    LDA #&FA ; Award a life, subject to the limit
    CMP lives_remaining
    LDA #&00
    ADC lives_remaining
    STA lives_remaining
    LDA frame_timer_period_low ; Adjust the timer for the next stage set
    SEC
    SBC #&28
    STA frame_timer_period_low
    BCS gl3
    DEC frame_timer_reload_count
.gl3
    INC stage_set_index
    LDA stage_set_index
    CMP #&04
    BCC gl4
    LDA #&00
    STA stage_set_index
.gl4
    JMP sg1
; Restore the original IRQ handler, then process the score and return to menu.
.gl5
    JSR restore_system_irq
    JMP record_high_score_and_show_menu
; Entry: no arguments.
; Exit: saves and replaces the IRQ vector with the game handler.
.install_game_irq
    PHP
    SEI
    LDA IRQ1V
    STA saved_irq1v
    LDA IRQ1V+1
    STA saved_irq1v+1
    LDA #<frame_timer_irq
    STA IRQ1V
    LDA #>frame_timer_irq
    STA IRQ1V+1
    LDA #&90
    STA frame_timer_period_low
    LDA #&5F
    STA frame_timer_period_high
    LDA #&01
    STA frame_timer_reload_count
    PLP
    RTS
; Entry: no arguments.
; Exit: restores the saved system IRQ vector.
.restore_system_irq
    PHP
    SEI
    LDA #&40
    STA user_via_interrupt_enable
    LDA saved_irq1v
    STA IRQ1V
    LDA saved_irq1v+1
    STA IRQ1V+1
    PLP
    RTS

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
    EQUB &07, &16, &22, &33, &41, &56, &62, &73, &80, &96, &A2, &B3
    EQUB &C5, &D6, &E2, &F3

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
.score_panel_bitmap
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
.bonus_panel_bitmap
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
    LDA #&00
    STA scratch_a
    STA screen_x_low_bit
    STA screen_ptr+1
    LSR work_x
    ROL screen_x_low_bit
    LDA work_x
    ASL A
    ASL A
    ROL screen_ptr+1
    ASL A
    ROL screen_ptr+1
    STA screen_ptr
    LDA work_y
    AND #&07
    ORA screen_ptr
    STA screen_ptr
    LDA work_y
    AND #&F8
    LSR A
    LSR A
    STA scratch_b
    ADC screen_ptr+1
    STA screen_ptr+1
    LSR scratch_b
    LSR scratch_b
    ROR scratch_a
    LDA screen_ptr
    ADC scratch_a
    STA screen_ptr
    LDA screen_ptr+1
    ADC scratch_b
    ADC #>screen_base
    STA screen_ptr+1
    RTS
; Entry: A is the value to scale.
; Exit: A is shifted left six bits; carry is the last bit shifted out.
.shift_a_left_six
    ASL A
; Entry: A is the value to scale.
; Exit: A is shifted left five bits; carry is the last bit shifted out.
.shift_a_left_five
    ASL A
; Entry: A is the value to scale.
; Exit: A is shifted left four bits; carry is the last bit shifted out.
.shift_a_left_four
    ASL A
    ASL A
    ASL A
    ASL A
    RTS
; Configure the display and clear screen memory from screen_base +
; screen_row_bytes through screen_base + 16383.
; Entry: no arguments.
; Exit: configures the display and clears the playfield memory.
.configure_display_and_clear_playfield
    LDX #&0D
.cdcp1
    LDA crtc_register_values, X
    STX crtc_register_select
    STA crtc_register_data
    DEX
    BPL cdcp1
    LDA #&9A
    LDX #&14
    JSR OSBYTE ; &9A: write video ULA control register
    LDY #<(screen_base + screen_row_bytes)
    STY screen_ptr
    LDA #>(screen_base + screen_row_bytes)
    STA screen_ptr+1
    LDY #&00
    TYA
.cdcp2
    STA (screen_ptr), Y
    DEY
    BNE cdcp2
    INC screen_ptr+1
    BPL cdcp2
    RTS

; Fourteen CRTC register values.
.crtc_register_values
    EQUB &7F, &50, &62, &28, &26, &00, &18, &1F, &00, &07, &67, &08 ; &210E  .Pb(&.....g.
    EQUB &08, &50                                         ; &211A  .P
; Entry: frame_count selects the compressed frame.
; Exit: expands its staircase data into the working buffers.
.unpack_staircase_step_frames
    LDA #>staircase_step_left_buffer
    STA scratch_ptr+1
    LDY #&00
    LDA frame_count
    ASL A
    ASL A
    ASL A
    ASL A
    TAX
.ussf1
    LDA #<staircase_step_left_buffer
    STA scratch_ptr
    TYA
    PHA
    LDA staircase_step_animation_frames_a, X
    JSR unpack_four_staircase_step_scanlines
    PLA
    TAY
    LDA #<staircase_step_right_buffer
    STA scratch_ptr
    LDA staircase_step_animation_frames_b, X
    JSR unpack_four_staircase_step_scanlines
    INX
    CPY #&40
    BCC ussf1
    RTS
; Entry: A is packed scanline data; X and Y identify source and
;         destination positions.
; Exit: writes four expanded scanlines and advances Y.
.unpack_four_staircase_step_scanlines
    STA scratch_a
    TXA
    PHA
    LDX #&04
.ufsss1
    ASL scratch_a
    ROL A
    ASL scratch_a
    ROL A
    JSR shift_a_left_six
    STA (scratch_ptr), Y
    INY
    DEX
    BNE ufsss1
    PLA
    TAX
    RTS
; Entry: work_x/work_y identify the step and screen_ptr is prepared.
; Exit: draws the right end using the right-end buffer.
.draw_staircase_step_right_end
    LDA #<staircase_step_right_buffer
    STA scratch_ptr
    LDA #>staircase_step_right_buffer
    STA scratch_ptr+1
    BNE draw_staircase_step_end
; Entry: work_x/work_y identify the step and screen_ptr is prepared.
; Exit: draws the left end using the left-end buffer.
.draw_staircase_step_left_end
    LDA #<staircase_step_left_buffer
    STA scratch_ptr
    LDA #>staircase_step_left_buffer
    STA scratch_ptr+1
.draw_staircase_step_end
    LDY #&1F
    LDX #&02
.dsse1
    LDA (screen_ptr), Y
    AND #&3F
    ORA (scratch_ptr), Y
    STA (screen_ptr), Y
    DEY
    BPL dsse1
    LDA #&20
    CLC
    ADC scratch_ptr
    STA scratch_ptr
    BCC dsse2
    INC scratch_ptr+1
.dsse2
    JSR advance_screen_character_row
    LDY #&1F
    DEX
    BNE dsse1
    RTS
; Entry: A is the high-nibble pattern, X is the column count, and
;         screen_ptr is the destination.
; Exit: fills the columns and consumes X.
.fill_screen_high_bits_across_columns
    STA scratch_a
    LDY #&00
.fshbac1
    LDA (screen_ptr), Y
    AND #&3F
    ORA scratch_a
    STA (screen_ptr), Y
    CLC
    LDA screen_ptr
    ADC #&08
    STA screen_ptr
    BCC fshbac2
    INC screen_ptr+1
.fshbac2
    DEX
    BNE fshbac1
    RTS
; Entry: staircase step geometry and frame state are set.
; Exit: draws the active step and updates its animation state.
.draw_animated_staircase_step
    JSR calculate_screen_address
    LDA screen_ptr
    CLC
    ADC #&20
    STA staircase_step_draw_base
    LDA screen_ptr+1
    ADC #&00
    STA staircase_step_draw_base+1
    JSR draw_staircase_step_left_end
    LDA staircase_step_width
    STA scratch_a
    LDA #&00
    STA scratch_b
    LDX #&03
.dass1
    ASL scratch_a
    ROL scratch_b
    DEX
    BNE dass1
    LDA staircase_step_draw_base
    ADC scratch_a
    STA screen_ptr
    LDA staircase_step_draw_base+1
    ADC scratch_b
    STA screen_ptr+1
    JSR draw_staircase_step_right_end
    LDA #&06
    JSR set_animated_staircase_step_screen_row
    LDX staircase_step_width
    LDA #&00
    JSR fill_screen_high_bits_across_columns
    LDA #&0F
    JSR set_animated_staircase_step_screen_row
    LDX staircase_step_width
    LDA #&C0
    JSR fill_screen_high_bits_across_columns
    LDX staircase_step_index
    LDA staircase_step_states, X
    CMP #&01
    BNE dass2
    ASL staircase_step_states, X
    BCC dass3
.dass2
    RTS
; Entry: A is the row phase and staircase-step state is set.
; Exit: positions screen_ptr for that animation row.
.set_animated_staircase_step_screen_row
    CLC
    ADC frame_count
    AND #&0F
    PHA
    AND #&07
    CLC
    ADC staircase_step_draw_base
    STA screen_ptr
    LDA staircase_step_draw_base+1
    ADC #&00
    STA screen_ptr+1
    PLA
    CMP #&08
    BCC sasssr1
    JSR advance_screen_character_row
.sasssr1
    RTS
.dass3
    LDX #&07
.dass4
    TXA
    PHA
    JSR set_animated_staircase_step_screen_row
    LDX staircase_step_width
    LDA #&C0
    JSR fill_screen_high_bits_across_columns
    PLA
    TAX
    INX
    CPX #&0F
    BCC dass4
    RTS
; Entry: stage state is initialized.
; Exit: advances the stage animation/timers and updates its objects and
;         staircase steps.
.update_stage
    INC stage_animation_phase
    LDA stage_animation_phase
    CMP #&04
    BNE us1
    LDA #&00
    STA stage_animation_phase
.us1
    LDA current_stage
    CMP #&02
    BNE us2
    LDA #&2C
    STA work_x
    LDA #&7C
    STA work_y
    JSR update_stage2_effect
.us2
    LDA current_stage
    CMP #&01
    BNE us3
    LDA frame_count
    AND #&03
    BNE us3
    LDA stage_animation_phase
    PHA
    LDA frame_count
    LSR A
    LSR A
    AND #&03
    STA stage_animation_phase
    JSR update_stage1_object
    PLA
    STA stage_animation_phase
.us3
    LDA current_stage
    CMP #&04
    BNE us4
    JSR update_stage4_effect
    JSR update_stage4_object
    JMP us5
.us4
    LDA current_stage
    CMP #&03
    BNE us5
    JSR update_stage3_object
.us5
    JSR unpack_staircase_step_frames
    LDX #&00
    STX staircase_step_index
.us6
    LDA staircase_step_x_positions, X
    STA work_x
    LDA staircase_step_y_positions, X
    STA work_y
    LDA staircase_step_widths, X
    STA staircase_step_width
    LDA staircase_step_states, X
    BEQ us7
    BMI us7
    JSR draw_animated_staircase_step
.us7
    INC staircase_step_index
    LDX staircase_step_index
    CPX #&14
    BCC us6
    INC frame_count
    LDA current_stage
    CMP #&04
    BNE us10
    LDX #&13
.us8
    LDA staircase_step_states, X
    BPL us9
    SEC
    LDA staircase_step_y_positions, X
    SBC player_y
    CMP #&10
    BCS us9
    LDA #&01
    STA staircase_step_states, X
.us9
    DEX
    BPL us8
.us10
    JMP update_countdown
; After advancing 16 scanlines, move to the next column at the original Y.
; Entry: screen_ptr follows a 16-scanline run.
; Exit: moves it to the next screen column at the corresponding row.
.next_screen_column_after_16_scanlines
    SEC
    LDA screen_ptr
    SBC #<(2 * screen_row_bytes - &08)
    STA screen_ptr
    LDA screen_ptr+1
    SBC #>(2 * screen_row_bytes - &08)
    STA screen_ptr+1
    RTS
; As above, after advancing eight scanlines.
; Entry: screen_ptr follows an 8-scanline run.
; Exit: moves it to the next screen column at the corresponding row.
.next_screen_column_after_8_scanlines
    SEC
    LDA screen_ptr
    SBC #<(screen_row_bytes - &08)
    STA screen_ptr
    LDA screen_ptr+1
    SBC #>(screen_row_bytes - &08)
    STA screen_ptr+1
    RTS

; Levels 1 and 4 share this stairs layout stream. It contains 16 rows of
; three staircase descriptors per row; each descriptor is type, X, width.
; The six-byte trailer is copied to stage_object_x_positions and
; stage_object_state_flags; two further bytes are copied to &0601-&0602,
; overlapping the next stream's first record (or code after stage 3).
; For stages 1-3, the source's first three bytes are also consumed as
; background-feature IDs before the copy; the copied fields feed exit/item
; logic.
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
    LDA #&3A
    STA work_y
    LDA stage1_object_x
    CMP #&10
    BCS us1o1
    LDA #&08
    STA work_x
    LDA stage1_object_x
    EOR #&0F
    SEC
    ADC #&00
    JSR draw_scripted_object_with_offset
    JMP us1o3
.us1o1
    CMP #&90
    BCS us1o2
    SEC
    SBC #&08
    TAX
    CLC
    ADC #&10
    STA work_x
    JSR clear_low_nibble_16_scanlines
    LDY #&3A
    JSR draw_scripted_object_facing_left
    JMP us1o3
.us1o2
    CMP #&A0
    BCS us1o3
    SBC #&8F
    LDX #&88
    STX work_x
    JSR draw_scripted_object_with_offset
.us1o3
    DEC stage1_object_x
    DEC stage1_object_x
    LDA stage1_object_x
    CMP #&FA
    BCC us1o4
    LDA #&B4
    STA stage1_object_x
.us1o4
    RTS
; Entry: A is the vertical drawing offset and work_x/work_y identify the
;         object.
; Exit: draws the scripted object at that position.
.draw_scripted_object_with_offset
    PHA
    JSR calculate_screen_address
    LDA #<scripted_object_sprite
    STA scratch_ptr
    LDA #>scripted_object_sprite
    STA scratch_ptr+1
    PLA
    JMP draw_offset_16x16_sprite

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
    LDA #<stage2_effect_bitmap
    STA scratch_ptr
    LDA #>stage2_effect_bitmap
    STA scratch_ptr+1
    LDA stage2_effect_offset
; A specifies how many scanlines to blank at the top of each sprite column.
.draw_offset_16x16_sprite
    STA scratch_b
    JSR dos16s1
; Entry: screen_ptr, scratch_ptr, and scratch_b describe the 16x16
;         sprite.
; Exit: composites its scanlines and advances the drawing pointers.
.dos16s1
    JSR dos16s2
; Entry: screen_ptr, scratch_ptr, and scratch_b describe the 16x16
;         sprite.
; Exit: composites its scanlines and advances the drawing pointers.
.dos16s2
    JSR dos16s3
; Entry: screen_ptr, scratch_ptr, and scratch_b describe the 16x16
;         sprite.
; Exit: composites its scanlines and advances the drawing pointers.
.dos16s3
    LDX #&00
    LDY #&00
.dos16s4
    CPX scratch_b
    BCC dos16s5
    LDA (scratch_ptr), Y
    INC scratch_ptr
    BNE dos16s6
    INC scratch_ptr+1
    BNE dos16s6
.dos16s5
    TYA
.dos16s6
    STA scratch_a
    LDA (screen_ptr), Y
    AND #&F0
    ORA scratch_a
    STA (screen_ptr), Y
    INX
    JSR advance_screen_scanline
    CPX #&10
    BCC dos16s4
    CLC
    LDA scratch_b
    ADC scratch_ptr
    STA scratch_ptr
    BCC dos16s7
    INC scratch_ptr+1
.dos16s7
    JSR next_screen_column_after_16_scanlines
.dos16s8
    RTS
; Entry: stage-2 effect position and animation state are set.
; Exit: advances the effect frame/direction and draws it.
.update_stage2_effect
    JSR calculate_screen_address
    JSR draw_stage2_effect
    LDA stage2_effect_direction
    CLC
    ADC stage2_effect_offset
    STA stage2_effect_offset
    BEQ us2e1
    CMP #&0F
    BNE dos16s8
    LDA #&FF
    STA stage2_effect_direction
    RTS
.us2e1
    LDA #&01
    STA stage2_effect_direction
    RTS
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble for 16 scanlines and restores X.
.clear_low_nibble_16_scanlines
    TXA
    PHA
    JSR calculate_screen_address
    LDX #&10
    LDY #&00
.cln16s1
    LDA (screen_ptr), Y
    AND #&F0
    STA (screen_ptr), Y
    JSR advance_screen_scanline
    DEX
    BNE cln16s1
    PLA
    TAX
    RTS
; Clear eight byte-columns on each of two scanlines, preserving X.
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble across the two-line, eight-column region
;         and restores X.
.clear_low_nibble_two_scanlines
    TXA
    PHA
    JSR clear_low_nibble_two_scanlines_at_position
    PLA
    TAX
    RTS
; Entry: work_x/work_y identify the screen position.
; Exit: clears the low nibble across the two-line, eight-column region.
.clear_low_nibble_two_scanlines_at_position
    JSR calculate_screen_address
    JSR cln2sap1
; Entry: screen_ptr addresses the region to clear.
; Exit: clears its low nibbles over two scanlines and eight columns.
.cln2sap1
    LDX #&08
    LDY #&00
.cln2sap2
    LDA (screen_ptr), Y
    AND #&F0
    STA (screen_ptr), Y
    CLC
    LDA screen_ptr
    ADC #&08
    STA screen_ptr
    BCC cln2sap3
    INC screen_ptr+1
.cln2sap3
    DEX
    BNE cln2sap2
    LDA screen_ptr
    SEC
    SBC #&40
    STA screen_ptr
    BCS advance_screen_scanline
    DEC screen_ptr+1
; Entry: screen_ptr addresses a screen byte.
; Exit: advances it to the next interleaved scanline at the same column.
.advance_screen_scanline
    INC screen_ptr
    BNE ass1
    INC screen_ptr+1
.ass1
    LDA #&07
    BIT screen_ptr
    BNE ass2
    CLC
    LDA screen_ptr
    ADC #<(screen_row_bytes - &08)
    STA screen_ptr
    LDA screen_ptr+1
    ADC #>(screen_row_bytes - &08)
    STA screen_ptr+1
.ass2
    RTS
.draw_player_sprite_and_collect_background
    LDA #&00
    STA player_background_pixels
    JSR calculate_screen_address
    JSR dpsacb1
; Entry: screen_ptr and scratch_ptr describe the player sprite and
;         destination.
; Exit: draws sprite pixels and accumulates the covered background
;         pixels.
.dpsacb1
    JSR dpsacb2
; Entry: screen_ptr and scratch_ptr describe the player sprite and
;         destination.
; Exit: draws sprite pixels and accumulates the covered background
;         pixels.
.dpsacb2
    LDX #&10
    LDY #&00
.dpsacb3
    LDA (screen_ptr), Y
    PHA
    ORA (scratch_ptr), Y
    STA (screen_ptr), Y
    PLA
    ORA player_background_pixels
    STA player_background_pixels
    INC scratch_ptr
    BNE dpsacb4
    INC scratch_ptr+1
.dpsacb4
    JSR advance_screen_scanline
    DEX
    BNE dpsacb3
    JSR next_screen_column_after_16_scanlines
    LDA #&F0
    AND player_background_pixels
    STA player_background_pixels
    RTS
; Entry: no arguments.
; Exit: writes the game palette to the video hardware.
.set_game_palette
    LDX #&0F
.sgp1
    LDA game_palette_values, X
    STA video_ula_palette
    DEX
    BPL sgp1
    RTS
; Entry: A selects the step style; work_x/work_y and width describe its
;         position.
; Exit: draws the step background.
.draw_staircase_step_background
    PHA
    PHA
    JSR calculate_screen_address
    LDX #&10
    LDY #&00
    PLA
    CMP #&02
    BNE dssbg1
    LDY #&20
.dssbg1
    LDA staircase_step_background_tile, Y
    STA (screen_ptr), Y
    INY
    DEX
    BNE dssbg1
    LDA #&30
.dssbg2
    LDX #&08
.dssbg3
    STA (screen_ptr), Y
    INY
    BNE dssbg4
    INC screen_ptr+1
.dssbg4
    DEX
    BNE dssbg3
    DEC staircase_step_width
    BNE dssbg2
    PLA
    CMP #&03
    BNE dssbg5
    LDX #&20
.dssbg5
    LDA staircase_step_end_tile, X
    STA (screen_ptr), Y
    INY
    BNE dssbg6
    INC screen_ptr+1
.dssbg6
    INX
    TXA
    AND #&10
    BEQ dssbg5
    RTS
; Return the byte at scratch_ptr in A and advance the pointer.
; Entry: scratch_ptr addresses the next byte.
; Exit: returns that byte in A and advances scratch_ptr.
.read_next_scratch_byte
    LDY #&00
    LDA (scratch_ptr), Y
    INC scratch_ptr
    BNE rnsb1
    INC scratch_ptr+1
.rnsb1
    RTS
; Entry: Y is the step row and scratch_ptr addresses its data.
; Exit: consumes the record and draws or records the step.
.process_staircase_step
    STY work_y
    JSR read_next_scratch_byte
    PHA
    JSR read_next_scratch_byte
    STA work_x
    JSR read_next_scratch_byte
    STA staircase_step_width
    PLA
    BEQ pss3
    CMP #&01
    BEQ pss1
    CMP #&05
    BEQ pss3
    JSR draw_staircase_step_background
    BNE pss3
.pss1
    LDX staircase_step_count
    LDA work_x
    STA staircase_step_x_positions, X
    LDA work_y
    STA staircase_step_y_positions, X
    LDA staircase_step_width
    STA staircase_step_widths, X
    LDY #&01
    LDA #&04
    CMP current_stage
    BNE pss2
    DEY
    DEY
.pss2
    TYA
    STA staircase_step_states, X
    INC staircase_step_count
.pss3
    RTS
; Entry: no arguments.
; Exit: sets the game palette/display and initializes staircase drawing
;         state.
.prepare_stage_display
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
; Entry: scratch_ptr and the initial staircase row are set.
; Exit: processes three step records and advances scratch_ptr.
.process_three_staircase_steps
    LDX #&03
.ptss1
    TXA
    PHA
    LDY staircase_step_initial_y
    JSR process_staircase_step
    PLA
    TAX
    DEX
    BNE ptss1
    RTS
; Entry: A is the screen row, X is the repeat count, and scratch_ptr
;         addresses the tile.
; Exit: draws the repeated tiles and advances screen_ptr.
.repeat_32_byte_tile_on_screen_row
    STA work_y
    LDA #&04
    STA work_x
    JSR calculate_screen_address
.r32btosr1
    LDY #&1F
    JSR copy_bytes_to_screen
    LDA screen_ptr
    CLC
    ADC #&20
    STA screen_ptr
    BCC r32btosr2
    INC screen_ptr+1
.r32btosr2
    DEX
    BNE r32btosr1
    RTS
; Entry: scratch_ptr and screen_ptr address source and destination.
; Exit: copies 16 bytes; the pointers are unchanged.
.copy_16_bytes_to_screen
    LDY #&0F
; Copy Y+1 bytes (Y < &80) without advancing scratch_ptr or screen_ptr.
; Entry: scratch_ptr, screen_ptr, and Y (count minus one) define the
;         copy.
; Exit: copies Y+1 bytes; Y ends at &FF.
.copy_bytes_to_screen
    LDA (scratch_ptr), Y
    STA (screen_ptr), Y
    DEY
    BPL copy_bytes_to_screen
    RTS
; Entry: stage background data is selected.
; Exit: draws the standard tiled stage background.
.draw_standard_stage_background
    LDX #&05
    LDY #&40
.dssb1
    LDA #<stage_background_wide_tile_a
    STA scratch_ptr
    LDA #>stage_background_wide_tile_a
    STA scratch_ptr+1
    TXA
    PHA
    TYA
    PHA
    LDX #&13
    JSR repeat_32_byte_tile_on_screen_row
    LDA #<stage_background_narrow_tile
    STA scratch_ptr
    LDA #>stage_background_narrow_tile
    STA scratch_ptr+1
    JSR copy_16_bytes_to_screen
    PLA
    SEC
    SBC #&08
    TAY
    PLA
    TAX
    DEX
    BNE dssb1
    LDA #<stage_background_wide_tile_b
    STA scratch_ptr
    LDA #>stage_background_wide_tile_b
    STA scratch_ptr+1
    TYA
    LDX #&13
    JSR repeat_32_byte_tile_on_screen_row
    LDA #<stage_background_narrow_tile
    STA scratch_ptr
    LDA #>stage_background_narrow_tile
    STA scratch_ptr+1
    JSR copy_16_bytes_to_screen
    LDY #&0F
.dssb2
    LDA stage_background_narrow_tile_a, Y
    STA screen_base + 9 * screen_row_bytes - 16, Y
    LDA stage_background_narrow_tile_b, Y
    STA screen_base + 3 * screen_row_bytes + 16, Y
    DEY
    BPL dssb2
    RTS
; Entry: current_stage and stage_set_index identify the level.
; Exit: initializes stage/player state and draws its initial score
;         display.
.initialise_stage
    LDA #&0F
    LDX #&00
    STX countdown_bcd_0
    STX countdown_bcd_2
    LDY #&00
    JSR OSBYTE ; &0F: flush all buffers
    JSR queue_stage_start_sound_effects
    LDA current_stage
    CLC
    ADC stage_set_index
    JSR shift_a_left_four
    STA countdown_bcd_1
    LDA #&FF
    STA player_animation_offset
    LDA #&04
    STA player_x
    LDA #&B4
    STA player_y
    LDA #&A0
    STA stage1_object_x
    LDA current_stage
    ORA #&30
    TAY
    JSR speak_character_if_enabled
    LDA current_stage
    ASL A
    TAY
    LDA stairs_layout_pointers-2, Y
    STA scratch_ptr
    LDA stairs_layout_pointers-1, Y
    STA scratch_ptr+1
    JSR prepare_stage_display
    LDA #&C0
    STA staircase_step_initial_y
    LDA #&01
    STA stage2_effect_direction
    LDA #&00
    STA stage2_effect_offset
    LDX #&10
.is1
    TXA
    PHA
    JSR process_three_staircase_steps
    PLA
    TAX
    LDA staircase_step_initial_y
    SEC
    SBC #&08
    STA staircase_step_initial_y
    DEX
    BNE is1
    LDA scratch_ptr
    PHA
    LDA scratch_ptr+1
    PHA
    LDA current_stage
    CMP #&04
    BNE is2
    LDA #&30
    JSR draw_stage4_background
    JMP is3
.is2
    JSR draw_standard_stage_background
.is3
    JSR draw_status_panel_bitmaps
    PLA
    STA scratch_ptr+1
    PLA
    STA scratch_ptr
    LDY #&07
.is4
    LDA (scratch_ptr), Y
    STA stage_layout_metadata_buffer, Y
    DEY
    BPL is4
    LDA current_stage
    CMP #&04
    BEQ is5
    JSR draw_stage_background_feature_if_present
    JSR draw_stage_background_feature_if_present
    JSR draw_stage_background_feature_if_present
.is5
    LDX current_stage
    DEX
    BNE is6
.is6
    DEX
    BNE is7
.is7
    DEX
    BNE is8
    JSR initialise_stage3_object
.is8
    DEX
    BNE is9
    JSR initialise_stage4_effect
    JSR reset_stage4_object_if_due
.is9
    JSR draw_stage_items
    JSR draw_lives_remaining
    JSR set_game_palette
    LDA #&00
    JMP add_score_and_display
; Entry: scratch_ptr addresses the next feature byte.
; Exit: consumes it and draws the feature unless it is the
;         absent-feature marker.
.draw_stage_background_feature_if_present
    JSR read_next_scratch_byte
    CMP #&FF
    BEQ dsbfip1
    JMP draw_stage_background_feature
.dsbfip1
    RTS
; Entry: A is the BCD increment and X is the repetition count.
; Exit: applies the increment and refreshes the displayed score each
;         time.
.add_score_repeated
    STA scratch_a
    STX scratch_b
.asr1
    LDA scratch_a
    JSR add_score_and_display
    DEC scratch_b
    BNE asr1
    RTS

; One-based level pointers into the stairs layouts; levels 1 and 4 share
; the first stream. Lookups use this table's base -2/-1.
.stairs_layout_pointers
    EQUW stairs_layout_level1_and_4
    EQUW stairs_layout_level2
    EQUW stairs_layout_level3
    EQUW stairs_layout_level1_and_4

; Entry: no arguments.
; Exit: copies the status-panel bitmaps to their screen locations.
.draw_status_panel_bitmaps
    LDY #&7F
.dspb1
    LDA score_panel_bitmap, Y
    STA screen_base + screen_row_bytes + 16, Y
    LDA bonus_panel_bitmap, Y
    STA screen_base + screen_row_bytes + 320, Y
    DEY
    BPL dspb1
    RTS
; Entry: A is a packed BCD score increment.
; Exit: updates the score and redraws it; decimal mode is cleared.
.add_score_and_display
    SED
    ADC score_bcd_0
    STA score_bcd_0
    LDX #&00
.asad1
    INX
    LDA #&00
    ADC score_bcd_0, X
    STA score_bcd_0, X
    BCS asad1
    CLD
    LDA #<(screen_base + screen_row_bytes + 144)
    STA screen_ptr
    LDA #>(screen_base + screen_row_bytes + 144)
    STA screen_ptr+1
    LDA score_bcd_2
    JSR draw_bcd_byte
    LDA score_bcd_1
    JSR draw_bcd_byte
    LDA score_bcd_0
; Entry: A is a packed BCD byte and screen_ptr is the display location.
; Exit: draws both digits and advances screen_ptr.
.draw_bcd_byte
    PHA
    JSR draw_bcd_digit
    PLA
    ASL A
    ASL A
    ASL A
    ASL A
; Entry: A contains the digit in its high nibble and screen_ptr is the
;         destination.
; Exit: draws the glyph and advances screen_ptr.
.draw_bcd_digit
    AND #&F0
    TAX
    LDY #&00
.dbd1
    LDA score_digit_bitmap_table, X
    STA (screen_ptr), Y
    INX
    INY
    CPY #&10
    BCC dbd1
    LDA #&18
    CLC
    ADC screen_ptr
    STA screen_ptr
    BCC dbd2
    INC screen_ptr+1
.dbd2
    RTS
.update_countdown
    PHP
    SED
    LDA countdown_bcd_0
    SEC
    SBC #&01
    STA countdown_bcd_0
    LDA countdown_bcd_1
    SBC #&00
    STA countdown_bcd_1
    LDA countdown_bcd_2
    SBC #&00
    STA countdown_bcd_2
    PLP
    LDA #<(screen_base + screen_row_bytes + 448)
    STA screen_ptr
    LDA #>(screen_base + screen_row_bytes + 448)
    STA screen_ptr+1
    LDA countdown_bcd_2
    JSR draw_bcd_byte
    LDA countdown_bcd_1
    JSR draw_bcd_byte
    LDA countdown_bcd_0
    JMP draw_bcd_byte
.draw_stage_background_feature
    STA work_x
    LDA #&28
    STA work_y
    JSR calculate_screen_address
    LDY #&3F
.dsbf1
    LDA stage_background_feature_bitmap, Y
    STA (screen_ptr), Y
    DEY
    BPL dsbf1
    LDX #&03
.dsbf2
    JSR advance_screen_character_row
    LDY #&00
.dsbf3
    LDA stage_background_narrow_tile, Y
    STA (screen_ptr), Y
    INY
    CPY #&10
    BCC dsbf3
    LDA #&00
.dsbf4
    STA (screen_ptr), Y
    INY
    CPY #&40
    BCC dsbf4
    DEX
    BNE dsbf2
    RTS
; Entry: no arguments.
; Exit: samples keyboard/joystick controls and updates control_state.
.read_controls
    LDA #&00
    STA control_state
    LDX #&06
.rct1
    TXA
    PHA
    LDA key_up, X ; X also selects other control keys
    TAX
    LDY #&FF
    LDA #&81
    JSR OSBYTE ; &81: test a particular key
    TYA
    ROL A
    ROL control_state
    PLA
    TAX
    DEX
    BMI rct2
    CPX #&04
    BCS rct1
    LDA control_selection
    BNE rct3
    TXA
    BPL rct1
.rct2
    RTS
.rct3
    ASL A
    PHA
    TAX
    LDA #&80
    LDY #&00
    JSR OSBYTE ; &80: read an ADC channel
    STY joystick_y_high
    PLA
    TAX
    DEX
    LDA #&80
    LDY #&00
    JSR OSBYTE ; &80: read an ADC channel
    STY joystick_x_high
    LDA #&32
    CMP joystick_x_high
    ROL control_state
    LDA joystick_x_high
    CMP #&CD
    ROL control_state
    LDA #&32
    CMP joystick_y_high
    ROL control_state
    LDA joystick_y_high
    CMP #&CD
    ROL control_state
    RTS
; Entry: no arguments.
; Exit: processes the current controls; quit may transfer to the main
;         menu instead of returning.
.handle_controls
    JSR read_controls
    LDA #&81
    LDX key_pause
    LDY #&FF
    JSR OSBYTE ; &81: test a particular key
    CPX #&FF
    BNE hc2

; Pause loop

.hc1
    JSR read_controls
    LDA control_state
    BEQ hc1

.hc2
    LDA #control_sound_on
    BIT control_state
    BEQ hc3
    LDA #&D2
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &D2: enable sound
    JMP queue_stage_start_sound_effects
.hc3
    LDA #control_sound_off
    BIT control_state
    BEQ hc4
    LDA #&D2
    LDX #&01
    LDY #&00
    JSR OSBYTE ; &D2: suppress sound
    LDA #&0F
    LDX #&00
    JSR OSBYTE ; &0F: flush all buffers
.hc4
    LDA #control_quit
    BIT control_state
    BEQ hc5
    JSR restore_system_irq
    LDA #&7E
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &7E: acknowledge Escape
    JMP return_to_main_menu
.hc5
    RTS
; Entry: A selects the sprite and player_x/player_y give its position.
; Exit: selects and draws the sprite, collecting background pixels.
.draw_player_sprite
    JSR shift_a_left_four
    LDX #&00
    STX scratch_ptr+1
    ASL A
    ROL scratch_ptr+1
    ASL A
    ROL scratch_ptr+1
    STA scratch_ptr
    CLC
    ADC #<player_sprite_table
    STA scratch_ptr
    STA player_sprite_data
    LDA scratch_ptr+1
    ADC #>player_sprite_table
    STA scratch_ptr+1
    STA player_sprite_data+1
    LDA player_x
    STA work_x
    LDA player_y
    STA work_y
    JMP draw_player_sprite_and_collect_background
; X/Y specify the position; carry clear means Y contains a matching type.
; Entry: X/Y give the test position.
; Exit: carry clear and Y is the matching step type; carry set means no
;         match.
.find_staircase_step_at_position
    TXA
    CLC
    ADC #&04
    STA scratch_a
    STY scratch_b
    LDA current_stage
    ASL A
    TAY
    LDA stairs_layout_pointers-2, Y
    STA scratch_ptr
    LDA stairs_layout_pointers-1, Y
    STA scratch_ptr+1
    SEC
    LDA #&B8
    SBC scratch_b
    AND #&F8
    STA scratch_b
    LSR A
    LSR A
    LSR A
    CLC
    ADC scratch_b
    TAY
    LDX #&00
.fssap1
    LDA (scratch_ptr), Y
    STA staircase_step_lookup_buffer, X
    INY
    INX
    CPX #&09
    BCC fssap1
    LDX #&00
.fssap2
    LDA staircase_step_lookup_buffer, X
    TAY
    BEQ fssap4
    LDA staircase_step_lookup_buffer+1, X
    CMP scratch_a
    BCS fssap4
    LDA #&04
    CLC
    ADC staircase_step_lookup_buffer+2, X
    ASL A
    ADC staircase_step_lookup_buffer+1, X
    CMP scratch_a
    BCC fssap4
    CPY #&01
    BEQ fssap3
    CPY #&05
.fssap3
    CLC
    RTS
.fssap4
    INX
    INX
    INX
    CPX #&09
    BCC fssap2
    RTS
; Entry: player position, controls, and animation state are current.
; Exit: updates player movement/state and redraws the player.
.update_player
    LDA player_x
    STA previous_player_x
    LDA player_y
    STA previous_player_y
    JSR get_player_environment
    STA player_environment_type
    LDY player_animation_offset
    CPY #&FF
    BNE up10
.up1
    LDA player_y
    CMP #&3C
    BCS up2
    INC player_y
    BNE up4
.up2
    LDX #&07
.up3
    LDA control_state
    AND movement_direction_masks, X
    CMP movement_direction_masks, X
    BEQ up6
    DEX
    BPL up3
.up4
    JSR adjust_player_y_for_environment
    JSR check_sprite_collision
    LDA #&00
    JMP draw_player_sprite
.up5
    PLA
    LDX #&01
    BNE up3
.up6
    LDA player_environment_type
    STA movement_start_environment
    LDY player_movement_environment_lookup, X
    BEQ up9
    TXA
    PHA
    CPY #&01
    BNE up7
    LDA player_environment_type
    CMP #&02
    BEQ up8
    LDA #&FB
    JSR get_player_environment_at_y_offset
    CMP #&02
    BNE up8
    LDA frame_count
    AND #&0F
    CMP #&0C
    BEQ up8
    PLA
    JMP up4
.up7
    LDA player_environment_type
    CMP #&02
    BEQ up5
    LDA #&05
    JSR get_player_environment_at_y_offset
    CMP #&02
    BNE up8
    LDA frame_count
    AND #&0F
    CMP #&0C
    BEQ up8
    PLA
    JMP up4
.up8
    PLA
    TAX
.up9
    LDY player_animation_offsets, X
    STY player_animation_offset
.up10
    JSR stop_player_animation_if_needed
    CMP #&FF
    BEQ up1
    LDA player_animation_sequences, Y
    BPL up12
    LDA player_animation_sequences-1, Y
    STA player_animation_offset
    CMP #&FF
    BNE up11
    JMP up1
.up11
    TAY
    JMP up10
.up12
    LDA player_animation_sequences-3, Y
    CLC
    ADC player_x
    STA player_x
    LDA player_animation_sequences-2, Y
    LDX player_environment_type
    CPX #&02
    BNE up13
    ASL A
.up13
    CLC
    ADC player_y
    STA player_y
    LDA player_animation_sequences-1, Y
    JSR play_player_movement_sound
    JSR adjust_player_y_for_environment
    JSR check_sprite_collision
    LDA player_animation_offset
    CLC
    ADC #&04
    STA player_animation_offset
    TAY
    LDA player_animation_sequences-4, Y
    JMP draw_player_sprite
; Entry: player position and animation state are current.
; Exit: stops/resets animation when required; A is &FF on the reset
;         path.
.stop_player_animation_if_needed
    LDA player_y
    CMP #&28
    BCC spaik1
    LDA movement_start_environment
    CMP #&02
    BNE spaik2
    LDA player_environment_type
    CMP #&03
    BNE spaik2
    LDA player_y
    AND #&F8
    ORA #&04
    STA player_y
.spaik1
    LDA #&FF
    STA player_animation_offset
.spaik2
    RTS

; Lookup table.
.player_movement_environment_lookup
    EQUB &00, &00, &01, &02, &01, &01, &02, &02                 ; &2B9C  ........
; Entry: player position is set.
; Exit: increments player_y when the environment requires the
;         adjustment.
.adjust_player_y_for_environment
    JSR get_player_environment
    CMP #&02
    BNE apyfe1
    INC player_y
.apyfe1
    RTS
; Entry: player_x/player_y identify the player.
; Exit: returns the environment code in A.
.get_player_environment
    LDA #&FD
    JSR get_player_environment_at_y_offset
    CMP #&02
    BEQ gpe1
    LDA #&01
    JSR get_player_environment_at_y_offset
.gpe1
    RTS
; Entry: A identifies the movement action.
; Exit: queues its sound for supported actions; otherwise returns
;         without sound.
.play_player_movement_sound
    CMP #&01
    BNE ppms1
    JMP queue_player_movement_sound_a
.ppms1
    CMP #&02
    BNE ppms2
    JMP queue_player_movement_sound_b
.ppms2
    RTS
; Entry: A is a vertical offset from player_y.
; Exit: returns the environment code in A, using 1 when no step is
;         present.
.get_player_environment_at_y_offset
    LDX player_x
    CLC
    ADC player_y
    TAY
    JSR find_staircase_step_at_position
    LDA #&01
    BCS gpeayo1
    LDA staircase_environment_lookup, Y
.gpeayo1
    RTS

; Lookup table.
.staircase_environment_lookup
    EQUB &00, &02, &03, &03, &03, &02                         ; &2BDD  ......
; Entry: current/previous player positions and sprite data are set.
; Exit: updates player_collision_mask and restores covered background
;         pixels.
.check_sprite_collision
    LDA previous_player_x
    STA work_x
    LDA previous_player_y
    STA work_y
    LDA #&00
    STA player_collision_mask
    JSR calculate_screen_address
    LDA player_sprite_data
    STA scratch_ptr
    LDA player_sprite_data+1
    STA scratch_ptr+1
    JSR csc1
; Entry: collision screen/source pointers and player_collision_mask are
;         initialized.
; Exit: scans/composites the sprite and records collisions.
.csc1
    JSR csc2
; Entry: collision screen/source pointers and player_collision_mask are
;         initialized.
; Exit: scans/composites the sprite and records collisions.
.csc2
    LDX #&10
    LDY #&00
.csc3
    LDA (scratch_ptr), Y
    BEQ csc4
    EOR (screen_ptr), Y
    AND #&0F
    CMP (scratch_ptr), Y
    BEQ csc4
    ORA player_collision_mask
    STA player_collision_mask
    LDA (screen_ptr), Y
    AND #&F0
    STA (screen_ptr), Y
.csc4
    INC scratch_ptr
    BNE csc5
    INC scratch_ptr+1
.csc5
    JSR advance_screen_scanline
    DEX
    BNE csc3
    JSR next_screen_column_after_16_scanlines
    LDA player_collision_mask
    AND #&0F
    STA player_collision_mask
    RTS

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
    STA work_y
    LDA #&00
    STA work_x
    JSR calculate_screen_address
    JSR draw_stage4_24x24_background
    JSR draw_stage4_24x24_background
    JSR draw_stage4_repeated_background_tile
    JSR draw_stage4_16x24_background_a
    JSR draw_stage4_16x24_background_a
    JSR draw_stage4_repeated_background_tile
    JSR draw_stage4_24x24_background
    JSR draw_stage4_24x24_background
    LDA work_y
    SEC
    SBC #&18
    STA work_y
    LDA #&30
    STA work_x
    JSR calculate_screen_address
    JSR draw_stage4_16x24_background_b
    LDA #&60
    STA work_x
    JSR calculate_screen_address
    JMP draw_stage4_16x24_background_b
    EQUB &D0, &3A                                         ; &2D0C  .:
; Entry: scratch_ptr/screen_ptr address source/destination and Y is the
;         last byte index.
; Exit: copies Y+1 bytes and advances scratch_ptr.
.copy_graphics_row_to_screen
    TYA
    PHA
.cgrts1
    LDA (scratch_ptr), Y
    STA (screen_ptr), Y
    DEY
    BPL cgrts1
    PLA
    SEC
    ADC scratch_ptr
    STA scratch_ptr
    BCC cgrts2
    INC scratch_ptr+1
.cgrts2
    RTS
; Entry: screen_ptr addresses a screen row.
; Exit: advances it by one character row (eight scanlines).
.advance_screen_character_row
    LDA screen_ptr
    CLC
    ADC #<screen_row_bytes
    STA screen_ptr
    LDA screen_ptr+1
    ADC #>screen_row_bytes
    STA screen_ptr+1
    RTS
; Entry: no arguments.
; Exit: selects and draws the 24x24 stage-4 background graphic.
.draw_stage4_24x24_background
    LDA #<stage4_background_bitmap_c
    STA scratch_ptr
    LDA #>stage4_background_bitmap_c
    STA scratch_ptr+1
    LDY #&5F
    BNE draw_stage4_bitmap_rows
; Entry: no arguments.
; Exit: selects and draws stage-4 background graphic A.
.draw_stage4_16x24_background_a
    LDA #<stage4_background_bitmap_a
    STA scratch_ptr
    LDA #>stage4_background_bitmap_a
    STA scratch_ptr+1
    LDY #&3F
    BNE draw_stage4_bitmap_rows
; Entry: no arguments.
; Exit: selects and draws stage-4 background graphic B.
.draw_stage4_16x24_background_b
    LDA #<stage4_background_bitmap_b
    STA scratch_ptr
    LDA #>stage4_background_bitmap_b
    STA scratch_ptr+1
    LDY #&3F
.draw_stage4_bitmap_rows
    TYA
    PHA
    LDX #&03
.ds4br1
    PLA
    TAY
    PHA
    JSR copy_graphics_row_to_screen
    JSR advance_screen_character_row
    DEX
    BNE ds4br1
    BEQ advance_stage4_bitmap_position
; Entry: screen_ptr and work_x identify the tile row/position.
; Exit: repeats the background tile over the configured rows.
.draw_stage4_repeated_background_tile
    LDX #&03
    LDA #&3F
    PHA
.ds4rbt1
    LDA #<stage4_background_tile
    STA scratch_ptr
    LDA #>stage4_background_tile
    STA scratch_ptr+1
    LDY #&3F
    JSR copy_graphics_row_to_screen
    JSR advance_screen_character_row
    DEX
    BNE ds4rbt1
.advance_stage4_bitmap_position
    PLA
    CLC
    ADC #&01
    LSR A
    LSR A
    ADC work_x
    STA work_x
    LDA work_x
    PHA
    JSR calculate_screen_address
    PLA
    STA work_x
    RTS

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
    LDX #&00
    STX scratch_b
    ASL A
    ASL A
    ASL A
    ASL A
    ASL A
    ROL scratch_b
    CLC
    ADC #<stage_graphic_tile_table
    STA scratch_ptr
    LDA #>stage_graphic_tile_table
    ADC scratch_b
    STA scratch_ptr+1
    JSR dsgt1
; Entry: screen_ptr and scratch_ptr identify the tile
;         destination/source.
; Exit: draws the tile rows and advances the source pointer.
.dsgt1
    JSR dsgt2
; Entry: screen_ptr and scratch_ptr identify the tile
;         destination/source.
; Exit: draws the tile rows and advances the source pointer.
.dsgt2
    LDY #&00
.dsgt3
    LDA (screen_ptr, X)
    AND #&F0
    ORA (scratch_ptr), Y
    STA (screen_ptr, X)
    JSR advance_screen_scanline
    INY
    CPY #&08
    BCC dsgt3
    JSR next_screen_column_after_8_scanlines
    LDA scratch_ptr
    CLC
    ADC #&08
    STA scratch_ptr
    BCC dsgt4
    INC scratch_ptr+1
.dsgt4
    RTS
; Entry: screen_ptr is after eight tile columns.
; Exit: moves it to the next tile row.
.advance_tile_row_after_8_columns
    LDA screen_ptr
    CLC
    ADC #<(screen_row_bytes - &40)
    STA screen_ptr
    LDA screen_ptr+1
    ADC #>(screen_row_bytes - &40)
    STA screen_ptr+1
    RTS
; Entry: X/Y are the object position.
; Exit: draws the scripted object using left-facing graphics.
.draw_scripted_object_facing_left
    STX work_x
    STY work_y
    JSR calculate_screen_address
    LDA #&00
    JSR draw_stage_graphic_tile
    LDX stage_animation_phase
    LDA scripted_object_left_top_tiles, X
    JSR draw_stage_graphic_tile
    JSR advance_tile_row_after_8_columns
    LDA #&02
    JSR draw_stage_graphic_tile
    LDX stage_animation_phase
    LDA scripted_object_left_bottom_tiles, X
    JMP draw_stage_graphic_tile
.draw_scripted_object_facing_right
    STX work_x
    STY work_y
    JSR calculate_screen_address
    LDX stage_animation_phase
    LDA scripted_object_right_top_tiles, X
    JSR draw_stage_graphic_tile
    LDA #&07
    JSR draw_stage_graphic_tile
    JSR advance_tile_row_after_8_columns
    LDX stage_animation_phase
    LDA scripted_object_right_bottom_tiles, X
    JSR draw_stage_graphic_tile
    LDA #&09
    JMP draw_stage_graphic_tile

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
    PHA
    TXA
    PHA
    ASL A
    TAX
    LDA object_script_bits_remaining, X
    BNE rsb1
    LDA #&08
    STA object_script_bits_remaining, X
    LDA (object_script_pointer, X)
    STA object_script_bit_buffer, X
    INC object_script_pointer, X
    BNE rsb1
    INC object_script_pointer+1, X
.rsb1
    LDA #&00
    ASL object_script_bit_buffer, X
    DEC object_script_bits_remaining, X
    PLA
    TAX
    PLA
    ROL A
    RTS
; Entry: X is the object slot and Y is the bit count.
; Exit: returns the assembled bits in A.
.read_script_bits
    LDA #&00
.rsbs1
    JSR read_script_bit
    DEY
    BNE rsbs1
    RTS
; Entry: X is the object slot.
; Exit: advances its script/state and applies its current action.
.update_scripted_object
    LDA #&00
    STA object_environment_flag
    LDA object_y, X
    BEQ usobj4
    TAY
    DEY
    DEY
    DEY
    TXA
    PHA
    LDA object_x, X
    TAX
    JSR find_staircase_step_at_position
    CPY #&01
    BEQ usobj1
    CPY #&05
    BNE usobj2
.usobj1
    INC object_environment_flag
.usobj2
    PLA
    TAX
    LDA object_script_counter, X
    BNE usobj3
    LDA #&08
    STA object_script_counter, X
    LDY #&03
    JSR read_script_bits
    STA object_script_action, X
    CMP #&05
    BCS usobj3
    LDY #&08
    JSR read_script_bits
    STA object_script_counter, X
.usobj3
    LDA object_script_action, X
    ASL A
    TAY
    LDA script_action_address_low, Y
    STA dispatch_ptr
    LDA script_action_address_high, Y
    STA dispatch_ptr+1
    TXA
    PHA
    JSR dispatch_script_action
    PLA
    TAX
    DEC object_script_counter, X
.usobj4
    RTS
; Entry: X is the object slot and dispatch_ptr addresses its action
;         routine.
; Exit: transfers to that action routine.
.dispatch_script_action
    JMP (dispatch_ptr)
.script_action_move_right
    LDA object_x, X
    STA work_x
    LDA object_y, X
    STA work_y
    JSR clear_low_nibble_16_scanlines
    LDA object_environment_flag
    BEQ samr1
    LDA object_x, X
    STA work_x
    JSR clear_low_nibble_two_scanlines
    INC object_y, X
.samr1
    INC object_x, X
    INC object_x, X
    LDA object_x, X
    LDY object_y, X
    TAX
    JMP draw_scripted_object_facing_right
.script_action_move_left
    LDA object_x, X
    CLC
    ADC #&0E
    STA work_x
    LDA object_y, X
    STA work_y
    JSR clear_low_nibble_16_scanlines
    LDA object_environment_flag
    BEQ saml1
    LDA object_x, X
    STA work_x
    JSR clear_low_nibble_two_scanlines
    INC object_y, X
.saml1
    DEC object_x, X
    DEC object_x, X
    LDA object_x, X
    LDY object_y, X
    TAX
    JMP draw_scripted_object_facing_left
.script_action_stand
    LDA object_environment_flag
    BEQ sas1
    LDA object_x, X
    STA work_x
    LDA object_y, X
    STA work_y
    JSR clear_low_nibble_two_scanlines
    INC object_y, X
.sas1
    LDA object_x, X
    STA work_x
    LDA object_y, X
    STA work_y
    JSR calculate_screen_address
    LDA #<scripted_object_sprite
    STA scratch_ptr
    LDA #>scripted_object_sprite
    STA scratch_ptr+1
    LDA #&00
    JMP draw_offset_16x16_sprite
.script_action_drop_delayed
    LDA object_script_counter, X
    CMP #&08
    BNE script_action_drop
    LDA frame_count
    AND #&0F
    BEQ script_action_drop
    INC object_script_counter, X
    RTS
.script_action_drop
    LDA object_x, X
    STA work_x
    LDA object_y, X
    STA work_y
    JSR clear_low_nibble_two_scanlines
    INC object_y, X
    LDA object_x, X
    STA work_x
    LDA object_y, X
    STA work_y
    LDA #&00
    JMP draw_scripted_object_with_offset
.script_action_synchronise
    LDA object_script_counter, X
    CMP #&01
    BNE sasy3
    TXA
    PHA
    LDX #&05
    LDA #&08
    LDY #&64
.sasy1
    CMP object_script_action, X
    BNE sasy2
    STY object_script_counter, X
.sasy2
    DEX
    BPL sasy1
    PLA
    TAX
    LDA #&01
    STA object_script_counter, X
.sasy3
    RTS
.script_action_disappear
    LDA object_script_counter, X
    ASL A
    SEC
    SBC #&01
    EOR #&0F
    CLC
    ADC #&01
    STA scratch_a
    LDA object_x, X
    STA work_x
    LDA object_y, X
    STA work_y
    TXA
    PHA
    LDA scratch_a
    JSR draw_scripted_object_with_offset
    PLA
    TAX
    LDA object_script_counter, X
    CMP #&01
    BNE script_action_synchronise
    JMP reset_object_script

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
    LDX #&05
.uso1
    JSR update_scripted_object
    DEX
    BPL uso1
    RTS

; Speak the character in Y when sound and the speech processor are available.
; Entry: Y is the character code.
; Exit: sends it to the speech device when speech is available and
;         enabled.
.speak_character_if_enabled
    STY scratch_a
    LDA #&EB
    LDY #&FF
    LDX #&00
    JSR OSBYTE ; &EB: read speech processor presence
    TXA
    BEQ psie1
    LDX #&07
.scie1
    LDA speech_parameter_template, X
    STA speech_parameter_buffer, X
    DEX
    BPL scie1
    LDY scratch_a
    STY speech_parameter_buffer+2
    LDX #<speech_parameter_buffer
    LDY #>speech_parameter_buffer
    JMP play_sound_if_enabled

; OSWORD parameter data.
.speech_parameter_template
    EQUB &FF, &FF, &00, &00, &00, &00, &00, &00

; X and Y contain the caller's sound parameter block address.
; Entry: X/Y address an OSWORD sound block.
; Exit: submits it when sound is enabled; otherwise returns unchanged.
.play_sound_if_enabled
    LDA sound_enabled
    BEQ psie1
    LDA #&07
    JMP OSWORD ; &07: queue a sound
.psie1
    RTS

; Entry: current_stage and stage_set_index identify the scripts.
; Exit: initializes the six object script pointers and states.
.initialise_object_scripts
    LDY current_stage
    DEY
    TYA
    ASL A
    ASL A
    ORA stage_set_index
    ASL A
    ASL A
    STA scratch_ptr
    ASL A
    CLC
    ADC scratch_ptr
    CLC
    ADC #<object_script_data
    STA scratch_ptr
    LDA #>object_script_data
    ADC #&00
    STA scratch_ptr+1
    LDY #&00
.ios1
    LDA (scratch_ptr), Y
    STA scratch_a
    CLC
    ADC #<object_script_data
    STA object_script_address_table, Y
    INY
    LDA (scratch_ptr), Y
    ORA scratch_a
    BNE ios2
    STA object_script_address_table, Y
    STA object_script_address_table-1, Y
    BEQ ios3
.ios2
    LDA (scratch_ptr), Y
    ADC #>object_script_data
    STA object_script_address_table, Y
.ios3
    INY
    CPY #&0C
    BCC ios1
    LDX #&17
    LDA #&00
.ios4
    STA object_script_bits_remaining, X ; Also clears object_x and object_y
    DEX
    BPL ios4
    LDX #&05
.ios5
    JSR reset_object_script
    DEX
    BPL ios5
    RTS
; Entry: X is the object slot.
; Exit: resets its bit reader, initial position/action, and script
;         timer.
.reset_object_script
    TXA
    PHA
    ASL A
    TAX
    LDA object_script_address_table, X
    STA object_script_pointer, X
    LDA object_script_address_table+1, X
    STA object_script_pointer+1, X
    ORA object_script_pointer, X
    STA scratch_a
    LDA #&00
    STA object_script_bits_remaining, X
    STA object_script_bit_buffer, X
    PLA
    TAX
    LDA scratch_a
    BEQ ros1
    LDY #&08
    JSR read_script_bits
    STA object_x, X
    LDY #&08
    JSR read_script_bits
    STA object_y, X
    LDY #&08
    STY object_script_action, X
    LDA #&46
    STA object_script_counter, X
    RTS
.ros1
    LDA #&00
    STA object_y, X
    RTS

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
    LDA #&0F
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &0F: flush all buffers
    LDX #<sound_block_338e
    LDY #>sound_block_338e
    JSR play_sound_if_enabled
    LDX #<sound_block_3396
    LDY #>sound_block_3396
    JMP play_sound_if_enabled

; OSWORD sound parameter blocks.
.sound_block_338e
    EQUB &01, &00, &FD, &FF, &00, &00, &FF, &00                 ; &338E
.sound_block_3396
    EQUB &02, &00, &FD, &FF, &01, &00, &FF, &00                 ; &3396
.queue_player_movement_sound_a
    LDX #<sound_block_33a5
    LDY #>sound_block_33a5
    JMP play_sound_if_enabled

; OSWORD sound parameter block.
.sound_block_33a5
    EQUB &00, &00, &F1, &FF, &05, &00, &01, &00                 ; &33A5  ........
.queue_player_movement_sound_b
    LDX #<sound_block_33b4
    LDY #>sound_block_33b4
    JMP play_sound_if_enabled

; OSWORD sound and envelope parameter blocks.
.sound_block_33b4
    EQUB &00, &00, &F1, &FF, &06, &00, &01, &00                 ; &33B4
.envelope_33bc
    EQUB &01, &01, &00, &00, &00, &00, &00, &00, &7E, &F9, &3C, &FC ; &33BC
    EQUB &C8, &64                                         ; &33C8
.define_game_sound_envelope
    LDX #<envelope_33bc
    LDY #>envelope_33bc
    LDA #&08
    JMP OSWORD ; &08: define a sound envelope
; Entry: no arguments.
; Exit: submits the item-collected sound block.
.play_item_collected_sound
    LDX #<sound_block_33da
    LDY #>sound_block_33da
    JMP play_sound_if_enabled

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
    LDY #&00
    STY scratch_ptr+1
    ASL A
    ROL scratch_ptr+1
    ASL A
    ROL scratch_ptr+1
    STA scratch_ptr
    CLC
    LDA scratch_ptr
    ADC #<stage4_effect_0_bitmap
    STA scratch_ptr
    LDA scratch_ptr+1
    ADC #>stage4_effect_0_bitmap
    STA scratch_ptr+1
    JMP calculate_screen_address
; Entry: A selects the effect/clear mode and X is its horizontal
;         position.
; Exit: draws or clears the effect at its stage position.
.draw_or_clear_stage4_effect
    STX work_x
    LDX #&3C
    STX work_y
    CMP #&64
    PHP
    JSR prepare_stage4_effect_sprite
    PLP
    JSR docs4e1
    JSR docs4e1
; Entry: screen_ptr, scratch_ptr, and carry describe the effect
;         draw/clear operation.
; Exit: composites the effect scanlines.
.docs4e1
    JSR docs4e2
; Entry: screen_ptr, scratch_ptr, and carry describe the effect
;         draw/clear operation.
; Exit: composites the effect scanlines.
.docs4e2
    JSR docs4e3
; Entry: screen_ptr, scratch_ptr, and carry describe the effect
;         draw/clear operation.
; Exit: composites the effect scanlines.
.docs4e3
    LDX #&10
    LDY #&00
.docs4e4
    LDA (screen_ptr), Y
    AND #&F0
    BCS docs4e5
    ORA (scratch_ptr), Y
    INC scratch_ptr
    BNE docs4e5
    INC scratch_ptr+1
.docs4e5
    STA (screen_ptr), Y
    PHP
    JSR advance_screen_scanline
    PLP
    DEX
    BNE docs4e4
    PHP
    JSR next_screen_column_after_16_scanlines
    PLP
    RTS

; Lookup table.
.stage4_effect_frame_patterns
    EQUB &00, &30, &60, &30                                 ; &3679  .0`0
.stage4_effect_x_positions
    EQUB &0A, &3C, &64, &78, &2A, &46, &5A, &6E, &50, &37, &14, &28 ; &367D  .<dx*FZnP7.(
    EQUB &FF                                             ; &3689  .
; Entry: no arguments.
; Exit: initializes the stage-4 effect position and timer.
.initialise_stage4_effect
    LDA #&00
    STA stage4_effect_x_index
    STA stage4_effect_ticks
.select_next_stage4_effect_position
    INC stage4_effect_x_index
    LDX stage4_effect_x_index
    LDA stage4_effect_x_positions, X
    CMP #&FF
    BNE is4e2
    LDA #&00
    STA stage4_effect_x_index
    LDA stage4_effect_x_positions
.is4e2
    STA stage4_effect_x
; Entry: stage-4 effect state is initialized.
; Exit: advances its timing/frame state and draws or clears the effect.
.update_stage4_effect
    INC stage4_effect_ticks
    LDA stage4_effect_ticks
    CMP #&10
    BEQ us4e1
    BCS us4e2
    AND #&03
    TAX
    LDA stage4_effect_frame_patterns, X
    LDX stage4_effect_x
    JSR draw_or_clear_stage4_effect
    JMP us4e2
.us4e1
    LDA #&80
    LDX stage4_effect_x
    JSR draw_or_clear_stage4_effect
.us4e2
    LDA stage4_effect_ticks
    CMP #&3C
    BCC us4e3
    LDA #&00
    STA stage4_effect_ticks
    BEQ select_next_stage4_effect_position
.us4e3
    RTS
; Entry: player death state is active.
; Exit: animates the fall and restores the game display when the
;         sequence ends.
.animate_player_death
    LDA #&0F
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &0F: flush all buffers
    LDA player_x
    STA previous_player_x
    LDA player_y
    STA previous_player_y
    JSR check_sprite_collision
    LDY #>screen_base
    STY scratch_ptr+1
    LDY #<screen_base
    STY scratch_ptr
.apd1
    LDA (scratch_ptr), Y
    TAX
    AND #&05
    BEQ apd2
    TXA
    AND #&AF
    TAX
.apd2
    TXA
    AND #&0A
    BEQ apd3
    TXA
    AND #&5F
    TAX
.apd3
    TXA
    STA (scratch_ptr), Y
    INY
    BNE apd1
    INC scratch_ptr+1
    BPL apd1
    LDX #&0F
.apd4
    LDA player_death_palette, X
    STA video_ula_palette
    DEX
    BPL apd4
.apd5
    LDA player_x
    STA previous_player_x
    LDA player_y
    STA previous_player_y
    INC player_y
    JSR check_sprite_collision
    LDA #&05
    JSR draw_player_sprite
    LDX #&00
    LDY #&14
.apd6
    DEX
    BNE apd6
    DEY
    BNE apd6
    LDA player_y
    CMP #&C8
    BCC apd5
    RTS
.draw_16x48_sprite
    JSR calculate_screen_address
    JSR d16x48s1
; Entry: screen_ptr and scratch_ptr describe a 16x48 sprite.
; Exit: composites the sprite scanlines and advances its pointers.
.d16x48s1
    JSR d16x48s2
; Entry: screen_ptr and scratch_ptr describe a 16x48 sprite.
; Exit: composites the sprite scanlines and advances its pointers.
.d16x48s2
    JSR d16x48s3
; Entry: screen_ptr and scratch_ptr describe a 16x48 sprite.
; Exit: composites the sprite scanlines and advances its pointers.
.d16x48s3
    LDX #&30
    LDY #&00
.d16x48s4
    LDA (screen_ptr), Y
    AND #&F0
    ORA (scratch_ptr), Y
    STA (screen_ptr), Y
    INC scratch_ptr
    BNE d16x48s5
    INC scratch_ptr+1
.d16x48s5
    JSR advance_screen_scanline
    DEX
    BNE d16x48s4
    SEC
    LDA screen_ptr
    SBC #<(6 * screen_row_bytes - &08)
    STA screen_ptr
    LDA screen_ptr+1
    SBC #>(6 * screen_row_bytes - &08)
    STA screen_ptr+1
    RTS
; Entry: stage-4 object state is initialized.
; Exit: advances and draws the object, resetting it when required.
.update_stage4_object
    LDA stage4_object_x
    CMP #&4A
    BCC us4o1
    DEC stage4_object_x
    LDA stage4_object_x
    LSR A
    BCS stage4_object_done
    LDA #<stage4_object_sprite_a
    STA scratch_ptr
    LDA #>stage4_object_sprite_a
    STA scratch_ptr+1
    JMP draw_stage4_object
.us4o1
    LDA stage4_object_y
    CMP #&C8
    BCS reset_stage4_object_if_due
    INC stage4_object_y
    LDA #<stage4_object_sprite_b
    STA scratch_ptr
    LDA #>stage4_object_sprite_b
    STA scratch_ptr+1
    JMP draw_stage4_object
; Entry: stage-4 object state and frame_count are current.
; Exit: resets its position when the reset frame is due.
.reset_stage4_object_if_due
    LDA #&C8
    STA stage4_object_y
    LDA frame_count
    AND #&0F
    CMP #&07
    BNE stage4_object_done
    LDA #&90
    STA stage4_object_x
    LDA #&1C
    STA stage4_object_y
.stage4_object_done
    RTS
.draw_stage4_object
    LDA stage4_object_x
    STA work_x
    LDA stage4_object_y
    STA work_y
    JMP draw_16x48_sprite
; Entry: screen_ptr and scratch_ptr address destination/source data.
; Exit: draws the 24x16 sprite.
.draw_24x16_sprite
    JSR d24x16s1
    JSR d24x16s1
; Entry: screen_ptr and scratch_ptr describe the 24x16 sprite.
; Exit: composites its scanlines and advances its pointers.
.d24x16s1
    JSR d24x16s2
; Entry: screen_ptr and scratch_ptr describe the 24x16 sprite.
; Exit: composites its scanlines and advances its pointers.
.d24x16s2
    JSR d24x16s3
; Entry: screen_ptr and scratch_ptr describe the 24x16 sprite.
; Exit: composites its scanlines and advances its pointers.
.d24x16s3
    LDX #&10
    LDY #&00
.d24x16s4
    LDA (screen_ptr), Y
    AND #&F0
    ORA (scratch_ptr), Y
    STA (screen_ptr), Y
    INC scratch_ptr
    BNE d24x16s5
    INC scratch_ptr+1
.d24x16s5
    JSR advance_screen_scanline
    DEX
    BNE d24x16s4
    JSR next_screen_column_after_16_scanlines
    RTS
.draw_stage3_object
    LDA stage3_object_phase
    LSR A
    LSR A
    AND #&03
    TAX
    LDA stage3_object_animation_offsets, X
    PHA
    LDA stage3_object_x
    STA work_x
    LDA #&34
    STA work_y
    JSR calculate_screen_address
    LDA #<stage3_object_sprite_bitmap
    STA scratch_ptr
    LDA #>stage3_object_sprite_bitmap
    STA scratch_ptr+1
    JSR draw_24x16_sprite
    PLA
    CLC
    ADC scratch_ptr
    STA scratch_ptr
    BCC ds3o1
    INC scratch_ptr+1
.ds3o1
    LDA stage3_object_x
    STA work_x
    LDA #&44
    STA work_y
    JSR calculate_screen_address
    JSR ds3o2
    JSR ds3o2
; Entry: screen_ptr and scratch_ptr describe the stage-3 object sprite.
; Exit: composites the scanlines and advances its pointers.
.ds3o2
    JSR ds3o3
; Entry: screen_ptr and scratch_ptr describe the stage-3 object sprite.
; Exit: composites the scanlines and advances its pointers.
.ds3o3
    JSR ds3o4
; Entry: screen_ptr and scratch_ptr describe the stage-3 object sprite.
; Exit: composites the scanlines and advances its pointers.
.ds3o4
    LDX #&08
    LDY #&00
.ds3o5
    LDA (screen_ptr), Y
    AND #&F0
    ORA (scratch_ptr), Y
    STA (screen_ptr), Y
    INC scratch_ptr
    BNE ds3o6
    INC scratch_ptr+1
.ds3o6
    JSR advance_screen_scanline
    DEX
    BNE ds3o5
    JSR next_screen_column_after_8_scanlines
    RTS
; Entry: stage-3 object state is initialized.
; Exit: advances its animation/position and draws the object.
.update_stage3_object
    LDA frame_count
    LSR A
    BCC us3o2
    LDA player_y
    CMP #&78
    BCS us3o2
    SEC
    LDA player_x
    SBC stage3_object_x
    BCC us3o1
    CMP #&10
    BCC us3o2
    LDA stage3_object_x
    STA work_x
    LDA #&34
    STA work_y
    JSR clear_low_nibble_24_scanlines
    INC stage3_object_x
    INC stage3_object_phase
    JMP draw_stage3_object
.us3o1
    LDA stage3_object_x
    CLC
    ADC #&16
    STA work_x
    LDA #&34
    STA work_y
    JSR clear_low_nibble_24_scanlines
    DEC stage3_object_x
    INC stage3_object_phase
.us3o2
    JMP draw_stage3_object
; Entry: no arguments.
; Exit: sets the initial stage-3 object position/phase and draws it.
.initialise_stage3_object
    LDA #&01
    STA stage3_object_phase
    LDA #&48
    STA stage3_object_x
    JMP draw_stage3_object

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
    JSR calculate_screen_address
    LDX #&18
    LDY #&00
.cln24s1
    LDA (screen_ptr), Y
    AND #&F0
    STA (screen_ptr), Y
    JSR advance_screen_scanline
    DEX
    BNE cln24s1
    RTS

; Entry: A is the item sprite ID, X/Y are its coordinates.
; Exit: draws the 32-byte item sprite.
.draw_stage_item_sprite
    STX work_x
    STY work_y
    JSR shift_a_left_five
    TAX
    JSR calculate_screen_address
    LDY #&00
.dsis1
    LDA object_sprite_table, X
    JSR shift_a_left_four
    AND (screen_ptr), Y
    ORA object_sprite_table, X
    AND #&F0
    STA (screen_ptr), Y
    INX
    INY
    CPY #&20
    BCC dsis1
    RTS

; Entry: current_stage selects the item records.
; Exit: draws the stage items with visible positions.
.draw_stage_items
    LDX current_stage
    DEX
    TXA
    ASL A
    ASL A
    ASL A
    TAX
    JSR dsi1

; Entry: X is an item-record offset.
; Exit: draws that item when present and advances X to the next record.
.dsi1
    TXA
    PHA
    LDY stage_item_y_positions, X
    BEQ dsi2
    LDA stage_item_sprite_ids, X
    PHA
    LDA stage_item_x_positions, X
    TAX
    PLA
    JSR draw_stage_item_sprite
.dsi2
    PLA
    CLC
    ADC #&04
    TAX
    RTS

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
    STX work_x
    TXA
    PHA
    STY work_y
    TYA
    PHA
    JSR calculate_screen_address
    LDA #&20
    STA plot_pixel_value
    LDA #&50
    LDX screen_x_low_bit
    BEQ pip1
    ASL A
    LSR plot_pixel_value
.pip1
    ORA #&0F
    STA plot_pixel_mask
    LDY #&00
    LDA (screen_ptr), Y
    AND plot_pixel_mask
    ORA plot_pixel_value
    STA (screen_ptr), Y
    PLA
    TAY
    PLA
    TAX
    RTS
; Entry: X is the initial horizontal position and A the horizontal step.
; Exit: draws the rising columns.
.draw_rising_pixel_columns
    STA plot_row_x_step
    LDA #&0C
    STA scratch_ptr
    LDA #&02
    STA scratch_ptr+1
.drpc1
    LDA #&48
    SEC
    SBC scratch_ptr+1
    TAY
.drpc2
    JSR plot_indicator_pixel
    INY
    CPY #&48
    BCC drpc2
    INC scratch_ptr+1
    INC scratch_ptr+1
    TXA
    CLC
    ADC plot_row_x_step
    TAX
    DEC scratch_ptr
    BNE drpc1
    RTS
; Entry: no arguments.
; Exit: clears the indicator area and draws the stage-4 item marker.
.draw_stage4_item_indicator
    LDA #<(screen_base + 6 * screen_row_bytes + 256)
    STA screen_ptr
    LDA #>(screen_base + 6 * screen_row_bytes + 256)
    STA screen_ptr+1
    LDX #&03
.ds4ii1
    LDY #&7F
.ds4ii2
    LDA (screen_ptr), Y
    AND #&0F
    STA (screen_ptr), Y
    DEY
    BPL ds4ii2
    JSR advance_screen_character_row
    DEX
    BNE ds4ii1
    LDX #&44
    LDA #&01
    JSR draw_rising_pixel_columns
    LDX #&5B
    LDA #&FF
    JMP draw_rising_pixel_columns
; Entry: lives_remaining and current_stage are set.
; Exit: draws the available life icons.
.draw_lives_remaining
    LDA #<(screen_base + 4 * screen_row_bytes)
    STA screen_ptr
    LDA #>(screen_base + 4 * screen_row_bytes)
    STA screen_ptr+1
    LDX lives_remaining
    CPX #&05
    BCC dlr1
    LDX #&04
.dlr1
    LDY #&0F
.dlr2
    LDA lives_icon_bitmap, Y
    STA (screen_ptr), Y
    DEY
    BPL dlr2
    LDA current_stage
    CMP #&04
    BEQ dlr3
    JSR advance_screen_character_row
    JMP dlr4
.dlr3
    LDA screen_ptr
    CLC
    ADC #&10
    STA screen_ptr
    BCC dlr4
    INC screen_ptr+1
.dlr4
    DEX
    BNE dlr1
    RTS
.frame_timer_irq
    LDA user_via_interrupt_flags
    AND #&40
    BEQ fti2
    DEC frame_timer_reloads_left
    BPL fti1
    STA user_via_interrupt_enable
    STA frame_timer_done
    BEQ fti2
.fti1
    LDA #&FF
    STA user_via_timer1_counter_low
    STA user_via_timer1_counter_high
.fti2
    JMP (saved_irq1v)
; Entry: timer period and reload count are set.
; Exit: arms the VIA timer and clears frame_timer_done.
.start_frame_timer
    LDA frame_timer_period_low
    STA user_via_timer1_counter_low
    LDA frame_timer_period_high
    STA user_via_timer1_counter_high
    LDA frame_timer_reload_count
    STA frame_timer_reloads_left
    LDA #&C0
    STA user_via_interrupt_enable
    LDA #&00
    STA frame_timer_done
    RTS
; Entry: player position/collision state are current.
; Exit: updates player_dead and stage_exit_target.
.check_player_status
    LDY #&00
    STY player_dead
    DEY
    STY stage_exit_target
    LDA player_collision_mask
    BNE cps2
    LDA player_y
    CMP #&3C
    BCS cps1
    JSR check_stage_exit
    CMP #&01
    BEQ cps3
    CMP #&02
    BEQ cps3
    CMP #&03
    BEQ cps2
.cps1
    LDA #&00
    JSR get_player_environment_at_y_offset
    CMP #&01
    BEQ cps2
    LDA current_stage
    CMP #&04
    BEQ cps3
    LDA player_background_pixels
    BNE cps3
.cps2
    LDA #&FF
    STA player_dead
.cps3
    RTS

; Entry: player position and current_stage are set.
; Exit: processes nearby items; carry is clear when none is found.
.process_nearby_objects
    LDX current_stage
    DEX
    TXA
    ASL A
    ASL A
    ASL A
    TAX
    LDY #&02
.pno1
    LDA stage_item_x_positions, X
    SEC
    SBC player_x
    CLC
    ADC #&04
    CMP #&08
    BCS pno2
    LDA stage_item_y_positions, X
    SEC
    SBC player_y
    CLC
    ADC #&06
    CMP #&0A
    BCS pno2
    LDA stage_item_interaction_data, X
    JMP pno3
.pno2
    INX
    INX
    INX
    INX
    DEY
    BNE pno1
    CLC
    RTS

; Entry: X is the item-record offset.
; Exit: clears that item sprite from the screen.
.clear_stage_item_sprite
    LDA stage_item_x_positions, X
    STA work_x
    LDA stage_item_y_positions, X
    STA work_y
    JSR calculate_screen_address
    LDY #&1F
.csis1
    LDA (screen_ptr), Y
    AND #&0F
    STA (screen_ptr), Y
    DEY
    BPL csis1
    RTS

.pno3
    PHA
    JSR clear_stage_item_sprite
    LDX #&00
    STX item_collected
    PLA
    LDX current_stage
    CPX #&04
    BNE pno4
    LDA stage_object_state_flags
    BMI pno8
    JSR draw_stage4_item_indicator
    LDA #&FF
    STA stage_object_state_flags
    JSR play_item_collected_sound
    LDX #&64
    LDA #&0A
    JSR add_score_repeated
    SEC
    RTS
.pno4
    LDY #&FF
.pno5
    LSR A
    INY
    BCC pno7
    PHA
    LDA stage_object_state_flags, Y
    BMI pno6
    ORA #&80
    STA stage_object_state_flags, Y
    LDA stage_object_x_positions, Y
    CLC
    ADC #&04
    TAX
    TYA
    PHA
    LDA #&01
    JSR draw_rising_pixel_columns
    LDX #&0A
    LDA #&0A
    JSR add_score_repeated
    PLA
    TAY
    LDA #&FF
    STA item_collected
.pno6
    PLA
.pno7
    TAX
    BNE pno5
.pno8
    LDA item_collected
    BEQ pno9
    JSR play_item_collected_sound
.pno9
    SEC
    RTS

; Entry: player position and stage-exit data are current.
; Exit: A is 1 for no exit, 2 for an available target, or 3 for a
;       matching exit whose objective is incomplete.
.check_stage_exit
    LDA player_y
    CMP #&3C
    BCS cse4
    LDA current_stage
    CMP #&04
    BNE cse1
    LDA player_x
    SEC
    SBC #&3E
    CMP #&19
    BCS cse4
    LDY #&00
    LDA stage_object_state_flags
    BMI cse5
    BPL cse4
.cse1
    LDY #&02
.cse2
    LDA stage_object_x_positions, Y
    CMP #&FF
    BEQ cse3
    LDA player_x
    SEC
    SBC stage_object_x_positions, Y
    CLC
    ADC #&02
    CMP #&0E
    BCS cse3
    LDA stage_object_state_flags, Y
    BMI cse5
    BPL cse6
.cse3
    DEY
    BPL cse2
.cse4
    LDA #&01
    RTS
.cse5
    LDA stage_object_state_flags, Y
    AND #&7F
    STA stage_exit_target
    INY
    LDA #&02
    RTS
.cse6
    INY
    LDA #&03
    RTS

; Padding at the end of the relocated image.
    EQUB &00, &00, &00, &00, &00

ASSERT P% = &3D00

; Loader executes at its original load-time address, not at &3D00.
ORG &4D00
ASSERT <game_entry = <load_address
.loader_entry
    LDA #&8C
    LDX #&00
    LDY #&00
    JSR OSBYTE ; &8C: select tape filing system, default speed
    LDA #<game_entry ; Both addresses are page-aligned.
    STA loader_dest_ptr
    STA loader_src_ptr
    LDA #>game_entry
    STA loader_dest_ptr+1
    LDA #>load_address
    STA loader_src_ptr+1
    LDY #&00
.le1
    LDA (loader_src_ptr), Y
    STA (loader_dest_ptr), Y
    INY
    BNE le1
    INC loader_dest_ptr+1
    INC loader_src_ptr+1
    LDA loader_src_ptr+1
    CMP #&4D
    BNE le1
    LDA #&E1
    LDX #&00
    JSR OSBYTE ; &E1: set function/cursor key interpretation
    JMP game_entry

; Padding at the end of the load file; not copied by the loader.
    EQUB &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00, &00 ; &4D34  ............

ASSERT P% = &4D40
COPYBLOCK &4D00, &4D40, &3D00
SAVE &0A00, &3D40, &4D00, &1A00

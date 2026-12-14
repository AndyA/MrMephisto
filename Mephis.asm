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
; Labels Lxxxx give runtime addresses; understood routines have descriptive
; names. Branches/calls were traced from
; the entry points, reset/interrupt vectors and &3115 dispatch table.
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
; &22F5-&24B6  object/level data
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
screen_base = &4000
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
stage_object_draw_base = &0A
stage_object_width = &0C
stage_object_index = &0D
stage2_effect_offset = &0E
stage2_effect_direction = &0F
stage_object_count = &10
stage_object_initial_y = &11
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
plot_pixel_mask = &6B
plot_row_x_step = &6C

; The loader temporarily reuses &70-&73 as source and destination pointers.
loader_dest_ptr = &70
loader_src_ptr = &72
countdown_bcd_0 = &6D
countdown_bcd_1 = &6E
countdown_bcd_2 = &6F
lives_remaining = &70
frame_timer_done = &71
frame_timer_period_low = &72
frame_timer_period_high = &73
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
CARRIAGE_RETURN$ = CHR$(&0D) ; print_inline uses OSASCI, which adds a line feed
CLEAR_TEXT_WINDOW$ = CHR$(&0C)
MODE_CHANGE$ = CHR$(&16)
DEFINE_TEXT_WINDOW$ = CHR$(&1C)
POSITION_TEXT_CURSOR$ = CHR$(&1F)

; Parameters to the preceding VDU commands, not VDU commands themselves.
MODE_TELETEXT$ = CHR$(&07)
MENU_PROMPT_POSITION$ = CHR$(&13) + CHR$(&18) ; column 19, row 24
MENU_INPUT_POSITION$ = CHR$(&26) + CHR$(&18)  ; column 38, row 24
SCORE_WINDOW_BOUNDS$ = CHR$(&01) + CHR$(&15) + CHR$(&26) + CHR$(&03) ; left, bottom, right, top

; INLINE_TEXT "text" calls print_inline, compressing each run of spaces
; into counts of up to 96. Use CHR$ for control bytes; &00 and &A0-&FF
; cannot be represented as literals in this encoding. Set
; inline_text_literal_spaces to TRUE in a local scope to emit spaces literally.
inline_text_literal_spaces = FALSE
MACRO INLINE_TEXT text
    JSR print_inline
    IF LEN(text) > 0
        padded_text = CHR$(1) + text + CHR$(1)
        FOR pos, 2, LEN(padded_text) - 1
            char = ASC(MID$(padded_text, pos, 1))
            IF char = 0 OR char >= &A0
                ERROR "INLINE_TEXT cannot encode NUL or characters &A0-&FF"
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

ORG &0A00
.game_entry
    JMP L0B5D                    ; &0A00
.L0A03
    JSR insert_high_score        ; &0A03
.L0A06
    JMP L0BBD                    ; &0A06

; Initial key codes and settings.
.L0A09
    EQUB &B7,&97,&9E,&BD,&AE,&EF,&8F,&AB                 ; &0A09  ........
.test_available_key
    CPX #&FE                     ; &0A11
    BCS L0A19                    ; &0A13
    CPX #&F6                     ; &0A15
    BCS L0A40                    ; &0A17
.L0A19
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
    BCC L0A40                    ; &0A2C
    CPX key_up                   ; &0A2E
    BEQ L0A40                    ; &0A30
    CPX key_down                 ; &0A32
    BEQ L0A40                    ; &0A34
    CPX key_left                 ; &0A36
    BEQ L0A40                    ; &0A38
    CPX key_right                ; &0A3A
    BEQ L0A40                    ; &0A3C
    SEC                          ; &0A3E
    RTS                          ; &0A3F
.L0A40
    CLC                          ; &0A40
    RTS                          ; &0A41
.select_control_key
    LDX #&FF                     ; &0A42
    LDY #&00                     ; &0A44
.L0A46
    JSR test_available_key       ; &0A46
    BCC L0A5E                    ; &0A49
.L0A4B
    LDA L0CDB,Y                  ; &0A4B
    INY                          ; &0A4E
    PHA                          ; &0A4F
    AND #&7F                     ; &0A50
    JSR OSWRCH                   ; &0A52
    PLA                          ; &0A55
    BPL L0A4B                    ; &0A56
.L0A58
    JSR test_available_key       ; &0A58
    BCS L0A58                    ; &0A5B
    RTS                          ; &0A5D
.L0A5E
    INY                          ; &0A5E
    LDA L0CDA,Y                  ; &0A5F
    BPL L0A5E                    ; &0A62
    DEX                          ; &0A64
    CPX #&85                     ; &0A65
    BNE L0A46                    ; &0A67
    JMP select_control_key       ; &0A69
.redefine_controls
    INLINE_TEXT MODE_CHANGE$ + MODE_TELETEXT$ ; &0A6C
    LDA #&E5                     ; &0A72
    LDX #&01                     ; &0A74
    JSR OSBYTE                   ; &0A76  &E5: read/write Escape key interpretation
    LDA #&00                     ; &0A79
    STA key_up                   ; &0A7B
    STA key_down                 ; &0A7D
    STA key_left                 ; &0A7F
    STA key_right                ; &0A81
    LDX #&B9                     ; &0A83
.L0A85
    JSR test_available_key       ; &0A85
    BCS L0A85                    ; &0A88
    JSR play_default_tone        ; &0A8A
    LDX #&02                     ; &0A8D
.L0A8F
    TXA                          ; &0A8F
    PHA                          ; &0A90
    INLINE_TEXT CHR$(&83) + CHR$(&9D) + CHR$(&84) + CHR$(&8D) + "           Key definer" + CARRIAGE_RETURN$ ; &0A91
    PLA                          ; &0AA6
    TAX                          ; &0AA7
    DEX                          ; &0AA8
    BNE L0A8F                    ; &0AA9
    INLINE_TEXT CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CHR$(&81) + "  Press key for" + CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CHR$(&83) + "    Up    :" + CHR$(&88) ; &0AAB
    JSR select_control_key       ; &0ACA
    STX key_up                   ; &0ACD
    INLINE_TEXT CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CHR$(&83) + "    Down  :" + CHR$(&88) ; &0ACF
    JSR select_control_key       ; &0ADE
    STX key_down                 ; &0AE1
    INLINE_TEXT CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CHR$(&83) + "    Left  :" + CHR$(&88) ; &0AE3
    JSR select_control_key       ; &0AF2
    STX key_left                 ; &0AF5
    INLINE_TEXT CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CHR$(&83) + "    Right :" + CHR$(&88) ; &0AF7
    JSR select_control_key       ; &0B07
    STX key_right                ; &0B0A
    LDA #&0F                     ; &0B0C
    LDX #&01                     ; &0B0E
    JSR OSBYTE                   ; &0B10  &0F: flush current input buffer
    LDA #&E5                     ; &0B13
    LDX #&00                     ; &0B15
    JSR OSBYTE                   ; &0B17  &E5: read/write Escape key interpretation
    RTS                          ; &0B1A
.L0B1B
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
.L0B30
    BRK                          ; &0B30
    EQUB &11                     ; &0B31 error number
    EQUB &45,&73,&63,&61,&70,&65,&00                     ; &0B32  Escape.
.L0B39
    LDA #&7E                     ; &0B39
    JSR OSBYTE                   ; &0B3B  &7E: acknowledge Escape
    JSR OSNEWL                   ; &0B3E
    LDY #&01                     ; &0B41
    LDA #&81                     ; &0B43
    JSR OSWRCH                   ; &0B45
.L0B48
    LDA (mos_error_pointer),Y    ; &0B48
    BEQ L0B52                    ; &0B4A
    JSR OSWRCH                   ; &0B4C
    INY                          ; &0B4F
    BNE L0B48                    ; &0B50
.L0B52
    JSR OSRDCH                   ; &0B52
    BCS L0B30                    ; &0B55
    JSR OSNEWL                   ; &0B57
    JMP L0BA3                    ; &0B5A
.L0B5D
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
.L0B76
    LDA (default_vector_ptr),Y   ; &0B76
    STA USERV,Y                  ; &0B78  Restore the MOS default vector table
    DEY                          ; &0B7B
    BPL L0B76                    ; &0B7C
    CLI                          ; &0B7E
    LDA #&F7                     ; &0B7F
    LDX #&00                     ; &0B81
    LDY #&00                     ; &0B83
    JSR OSBYTE                   ; &0B85  &F7: set BREAK interception flag
    LDA #&F8                     ; &0B88
    LDX #<L0B1B                  ; &0B8A
    LDY #&00                     ; &0B8C
    JSR OSBYTE                   ; &0B8E  &F8: set low byte of BREAK interceptor address
    LDA #&F9                     ; &0B91
    LDX #>L0B1B                  ; &0B93
    LDY #&00                     ; &0B95
    JSR OSBYTE                   ; &0B97  &F9: set high byte of BREAK interceptor address
    LDA #&8C                     ; &0B9A
    LDX #&00                     ; &0B9C
    LDY #&00                     ; &0B9E
    JSR OSBYTE                   ; &0BA0  &8C: select tape filing system, default speed
.L0BA3
    JSR define_envelope          ; &0BA3
    JSR initialise_high_scores   ; &0BA6
    LDA #<L0B39                  ; &0BA9
    STA BRKV                     ; &0BAB
    LDA #>L0B39                  ; &0BAE
    STA BRKV+1                   ; &0BB0
    LDX #&07                     ; &0BB3
.L0BB5
    LDA L0A09,X                  ; &0BB5
    STA key_up,X                 ; &0BB8  Also initialises &18-&1B
    DEX                          ; &0BBA
    BPL L0BB5                    ; &0BBB
.L0BBD
    LDA #&0F                     ; &0BBD
    LDX #&00                     ; &0BBF
    JSR OSBYTE                   ; &0BC1  &0F: flush all buffers
    JSR display_high_scores      ; &0BC4
    INLINE_TEXT CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + "     Press" + CHR$(&88) + "SPACE" + CHR$(&89) + "for another game" + CARRIAGE_RETURN$ + CHR$(&88) + "K" + CHR$(&89) + "to define keys," + CHR$(&88) + "          Hi Scores" ; &0BC7
.L0C08
{
    inline_text_literal_spaces = TRUE
    INLINE_TEXT POSITION_TEXT_CURSOR$ + MENU_PROMPT_POSITION$ + "L" + CHR$(&89) + "to load" + POSITION_TEXT_CURSOR$ + MENU_INPUT_POSITION$ ; &0C08
}
    LDA #&00                     ; &0C1B
    STA control_selection        ; &0C1D
    JSR poll_menu_input          ; &0C1F
    BCC L0C3C                    ; &0C22
{
    inline_text_literal_spaces = TRUE
    INLINE_TEXT POSITION_TEXT_CURSOR$ + MENU_PROMPT_POSITION$ + "S" + CHR$(&89) + "to save" + POSITION_TEXT_CURSOR$ + MENU_INPUT_POSITION$ ; &0C24
}
    JSR poll_menu_input          ; &0C37
    BCS L0C08                    ; &0C3A
.L0C3C
    CMP #&02                     ; &0C3C
    BEQ L0C59                    ; &0C3E
    TXA                          ; &0C40
    CMP #&20                     ; &0C41
    BEQ L0C6E                    ; &0C43
    AND #&DF                     ; &0C45
    CMP #&53                     ; &0C47
    BEQ L0C5E                    ; &0C49
    CMP #&4C                     ; &0C4B
    BEQ L0C66                    ; &0C4D
    CMP #&4B                     ; &0C4F
    BNE L0C08                    ; &0C51
    JSR redefine_controls        ; &0C53
    JMP L0BBD                    ; &0C56
.L0C59
    STX control_selection        ; &0C59
    JMP L0C6E                    ; &0C5B
.L0C5E
    LDA #&00                     ; &0C5E
    JSR transfer_high_scores     ; &0C60
    JMP L0BBD                    ; &0C63
.L0C66
    LDA #&FF                     ; &0C66
    JSR transfer_high_scores     ; &0C68
    JMP L0BBD                    ; &0C6B
.L0C6E
    JMP start_game               ; &0C6E
.poll_menu_input
    LDX #&14                     ; &0C71
.L0C73
    TXA                          ; &0C73
    PHA                          ; &0C74
    LDA #&81                     ; &0C75
    LDX #&0A                     ; &0C77
    LDY #&00                     ; &0C79
    JSR OSBYTE                   ; &0C7B  &81: read a key with a 10-centisecond timeout
    BCC L0C9C                    ; &0C7E
    CPY #&1B                     ; &0C80
    BNE L0C89                    ; &0C82
    LDA #&7E                     ; &0C84
    JSR OSBYTE                   ; &0C86  &7E: acknowledge Escape
.L0C89
    LDA #&80                     ; &0C89
    LDX #&00                     ; &0C8B
    LDY #&00                     ; &0C8D
    JSR OSBYTE                   ; &0C8F  &80: read joystick buttons and ADC status
    TXA                          ; &0C92
    BNE L0CA1                    ; &0C93
    PLA                          ; &0C95
    TAX                          ; &0C96
    DEX                          ; &0C97
    BNE L0C73                    ; &0C98
    SEC                          ; &0C9A
    RTS                          ; &0C9B
.L0C9C
    PLA                          ; &0C9C
    CLC                          ; &0C9D
    LDA #&01                     ; &0C9E
    RTS                          ; &0CA0
.L0CA1
    PLA                          ; &0CA1
    CLC                          ; &0CA2
    LDA #&02                     ; &0CA3
    RTS                          ; &0CA5
.transfer_high_scores
    PHA                          ; &0CA6
    INLINE_TEXT DEFINE_TEXT_WINDOW$ + SCORE_WINDOW_BOUNDS$ + CLEAR_TEXT_WINDOW$ ; &0CA7
    LDX #&12                     ; &0CB1
.L0CB3
    LDA L0CC9,X                  ; &0CB3
    STA &0500,X                  ; &0CB6
    DEX                          ; &0CB9
    BPL L0CB3                    ; &0CBA
    INX                          ; &0CBC
    LDY #&05                     ; &0CBD
    PLA                          ; &0CBF
    JMP OSFILE                   ; &0CC0

; Score heading, OS parameter blocks and high-bit-terminated key names.
    EQUB &53,&43,&4F,&52,&45,&0D                         ; &0CC3  SCORE.
.L0CC9
    EQUB &C3,&0C,&00,&04,&00,&00,&00,&00,&00,&00,&00,&04 ; &0CC9  ............
    EQUB &00,&00,&00,&05,&00                             ; &0CD5  .....
.L0CDA
    EQUB &00                                             ; &0CDA  .
.L0CDB
    EQUB &53,&68,&69,&66,&F4,&43,&74,&72,&EC,&A0,&A0,&A0 ; &0CDB  Shif.Ctr....
    EQUB &A0,&A0,&A0,&A0,&A0,&A0,&A0,&A0,&A0,&A0,&A0,&D1 ; &0CE7  ............
    EQUB &B3,&B4,&B5,&66,&B4,&B8,&66,&B7,&AD,&DE,&4C,&65 ; &0CF3  ...f..f...Le
    EQUB &66,&F4,&A0,&A0,&A0,&A0,&A0,&A0,&66,&B0,&D7,&C5 ; &0CFF  f.......f...
    EQUB &D4,&B7,&C9,&B9,&B0,&DF,&44,&6F,&77,&EE,&A0,&A0 ; &0D0B  ......Dow...
    EQUB &A0,&A0,&A0,&A0,&B1,&B2,&C4,&D2,&B6,&D5,&CF,&D0 ; &0D17  ............
    EQUB &DB,&55,&F0,&A0,&A0,&A0,&A0,&A0,&A0,&43,&61,&70 ; &0D23  .U.......Cap
    EQUB &73,&20,&4C,&6F,&63,&EB,&C1,&D8,&C6,&D9,&CA,&CB ; &0D2F  s Loc.......
    EQUB &C0,&BA,&52,&65,&74,&75,&72,&EE,&A0,&A0,&A0,&A0 ; &0D3B  ..Retur.....
    EQUB &A0,&A0,&53,&68,&69,&66,&74,&20,&4C,&6F,&63,&EB ; &0D47  ..Shift Loc.
    EQUB &D3,&C3,&C7,&C8,&CE,&CC,&BB,&DD,&44,&65,&6C,&65 ; &0D53  ........Dele
    EQUB &74,&E5,&A0,&A0,&A0,&A0,&A0,&A0,&54,&61,&E2,&DA ; &0D5F  t.......Ta..
    EQUB &53,&70,&61,&63,&E5,&D6,&C2,&CD,&AC,&AE,&AF,&43 ; &0D6B  Spac.......C
    EQUB &6F,&70,&F9,&A0,&A0,&A0,&A0,&A0,&A0,&45,&73,&63 ; &0D77  op.......Esc
    EQUB &61,&70,&E5,&66,&B1,&66,&B2,&66,&B3,&66,&B5,&66 ; &0D83  ap.f.f.f.f.f
    EQUB &B6,&66,&B8,&66,&B9,&DC,&52,&69,&67,&68,&F4     ; &0D8F  .f.f..Righ.
.initialise_high_scores
    LDX #&00                     ; &0D9A
.L0D9C
    LDY #&00                     ; &0D9C
.L0D9E
    LDA L0DAE,Y                  ; &0D9E
    STA &0400,X                  ; &0DA1
    INX                          ; &0DA4
    INY                          ; &0DA5
    CPY #&20                     ; &0DA6
    BCC L0D9E                    ; &0DA8
    TXA                          ; &0DAA
    BNE L0D9C                    ; &0DAB
    RTS                          ; &0DAD

; Initial high-score entry, copied to &0400.
.L0DAE
    EQUB &00,&10,&00,&00,&45,&75,&72,&6F,&2D,&42,&79,&74 ; &0DAE  ....Euro-Byt
    EQUB &65,&20,&53,&6F,&66,&74,&77,&61,&72,&65,&00,&00 ; &0DBA  e Software..
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &0DC6  ........
.insert_high_score
    LDA #&0F                     ; &0DCE
    LDX #&00                     ; &0DD0
    JSR OSBYTE                   ; &0DD2  &0F: flush all buffers
    LDY #>high_scores            ; &0DD5
    STY high_score_ptr+1         ; &0DD7
    LDY #<high_scores            ; &0DD9
    STY high_score_ptr           ; &0DDB
.L0DDD
    SEC                          ; &0DDD
    LDX #&03                     ; &0DDE
    LDY #&00                     ; &0DE0
.L0DE2
    LDA score_bcd_0,Y            ; &0DE2
    SBC (high_score_ptr),Y       ; &0DE5
    INY                          ; &0DE7
    DEX                          ; &0DE8
    BNE L0DE2                    ; &0DE9
    BCS L0DF0                    ; &0DEB
    JMP L0E7B                    ; &0DED
.L0DF0
    LDX #&E0                     ; &0DF0
.L0DF2
    LDA &0400,X                  ; &0DF2
    STA &0420,X                  ; &0DF5
    DEX                          ; &0DF8
    CPX high_score_ptr           ; &0DF9
    BNE L0DF2                    ; &0DFB
    LDA &0400,X                  ; &0DFD
    STA &0420,X                  ; &0E00
    LDY #&1F                     ; &0E03
    LDA #&00                     ; &0E05
.L0E07
    STA (high_score_ptr),Y       ; &0E07
    DEY                          ; &0E09
    BPL L0E07                    ; &0E0A
    LDY #&03                     ; &0E0C
.L0E0E
    LDA score_bcd_0,Y            ; &0E0E
    STA (high_score_ptr),Y       ; &0E11
    DEY                          ; &0E13
    BPL L0E0E                    ; &0E14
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
.L0E40
    JSR OSRDCH                   ; &0E40
    BCC L0E50                    ; &0E43
    TYA                          ; &0E45
    PHA                          ; &0E46
    LDA #&7E                     ; &0E47
    JSR OSBYTE                   ; &0E49  &7E: acknowledge Escape
    PLA                          ; &0E4C
    TAY                          ; &0E4D
    BNE L0E40                    ; &0E4E
.L0E50
    CMP #&0D                     ; &0E50
    BEQ L0E7A                    ; &0E52
    CMP #&7F                     ; &0E54
    BNE L0E66                    ; &0E56
    CPY #&04                     ; &0E58
    BEQ L0E40                    ; &0E5A
    JSR OSWRCH                   ; &0E5C
    LDA #&00                     ; &0E5F
    DEY                          ; &0E61
    STA (high_score_ptr),Y       ; &0E62
    BNE L0E40                    ; &0E64
.L0E66
    CPY #&20                     ; &0E66
    BCS L0E40                    ; &0E68
    CMP #&20                     ; &0E6A
    BCC L0E40                    ; &0E6C
    CMP #&7E                     ; &0E6E
    BCS L0E40                    ; &0E70
    STA (high_score_ptr),Y       ; &0E72
    JSR OSWRCH                   ; &0E74
    INY                          ; &0E77
    BNE L0E40                    ; &0E78
.L0E7A
    RTS                          ; &0E7A
.L0E7B
    LDA high_score_ptr           ; &0E7B
    CLC                          ; &0E7D
    ADC #&20                     ; &0E7E
    STA high_score_ptr           ; &0E80
    BCS L0E87                    ; &0E82
    JMP L0DDD                    ; &0E84
.L0E87
    RTS                          ; &0E87
.print_bcd_byte
    PHA                          ; &0E88
    LSR A                        ; &0E89
    LSR A                        ; &0E8A
    LSR A                        ; &0E8B
    LSR A                        ; &0E8C
    JSR L0E91                    ; &0E8D
    PLA                          ; &0E90
.L0E91
    AND #&0F                     ; &0E91
    BNE L0E99                    ; &0E93
    LDA score_leading_char       ; &0E95
    BNE L0EA1                    ; &0E97
.L0E99
    PHA                          ; &0E99
    LDA #&30                     ; &0E9A
    STA score_leading_char       ; &0E9C
    PLA                          ; &0E9E
    ORA #&30                     ; &0E9F
.L0EA1
    JMP OSWRCH                   ; &0EA1
.print_high_score_value
    LDA #&20                     ; &0EA4
    STA score_leading_char       ; &0EA6
    LDY #&04                     ; &0EA8
    TXA                          ; &0EAA
    ORA #&03                     ; &0EAB
    TAX                          ; &0EAD
.L0EAE
    LDA &0400,X                  ; &0EAE
    JSR print_bcd_byte           ; &0EB1
    DEX                          ; &0EB4
    DEY                          ; &0EB5
    BNE L0EAE                    ; &0EB6
    INX                          ; &0EB8
    INX                          ; &0EB9
    INX                          ; &0EBA
    INX                          ; &0EBB
    INX                          ; &0EBC
    RTS                          ; &0EBD
.display_high_scores
    INLINE_TEXT MODE_CHANGE$ + MODE_TELETEXT$ ; &0EBE
    JSR play_default_tone        ; &0EC4
    LDX #&02                     ; &0EC7
.L0EC9
    TXA                          ; &0EC9
    PHA                          ; &0ECA
    INLINE_TEXT CHR$(&83) + CHR$(&9D) + CHR$(&84) + CHR$(&8D) + "         Hi Score Table" + CARRIAGE_RETURN$ ; &0ECB
    PLA                          ; &0EE3
    TAX                          ; &0EE4
    DEX                          ; &0EE5
    BNE L0EC9                    ; &0EE6
    INLINE_TEXT CARRIAGE_RETURN$ + CARRIAGE_RETURN$ + CARRIAGE_RETURN$ ; &0EE8
    LDX #&00                     ; &0EEF
.L0EF1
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
    LDA L0F21,Y                  ; &0F02
    JSR OSWRCH                   ; &0F05
    LDY #&1C                     ; &0F08
.L0F0A
    LDA &0400,X                  ; &0F0A
    JSR OSWRCH                   ; &0F0D
    INX                          ; &0F10
    DEY                          ; &0F11
    BNE L0F0A                    ; &0F12
    JSR OSNEWL                   ; &0F14
    JSR OSNEWL                   ; &0F17
    TXA                          ; &0F1A
    AND #&E0                     ; &0F1B
    TAX                          ; &0F1D
    BNE L0EF1                    ; &0F1E
    RTS                          ; &0F20

; Lookup table.
.L0F21
    EQUB &81,&83,&85,&86                                 ; &0F21  ....
.print_inline
    PLA                          ; &0F25
    STA inline_text_ptr          ; &0F26
    PLA                          ; &0F28
    STA inline_text_ptr+1        ; &0F29
    LDY #&00                     ; &0F2B
.L0F2D
    INC inline_text_ptr          ; &0F2D
    BNE L0F33                    ; &0F2F
    INC inline_text_ptr+1        ; &0F31
.L0F33
    LDA (inline_text_ptr),Y      ; &0F33
    BEQ L0F4B                    ; &0F35
    CMP #&A0                     ; &0F37
    BCC L0F46                    ; &0F39
    TAX                          ; &0F3B
    LDA #&20                     ; &0F3C
.L0F3E
    JSR OSWRCH                   ; &0F3E
    INX                          ; &0F41
    BNE L0F3E                    ; &0F42
    BEQ L0F2D                    ; &0F44
.L0F46
    JSR OSASCI                   ; &0F46
    BNE L0F2D                    ; &0F49
.L0F4B
    LDA inline_text_ptr+1        ; &0F4B
    PHA                          ; &0F4D
    LDA inline_text_ptr          ; &0F4E
    PHA                          ; &0F50
    RTS                          ; &0F51

; OSWORD sound/envelope parameter blocks.
.envelope_0f52
    EQUB &01,&01,&00,&00,&00,&00,&00,&00,&64,&FE,&FE,&FE ; &0F52  ........d...
    EQUB &7E,&1E                                         ; &0F5E  ~.
.define_envelope
    LDX #<envelope_0f52          ; &0F60
    LDY #>envelope_0f52          ; &0F62
    LDA #&08                     ; &0F64
    JMP OSWORD                   ; &0F66  &08: define a sound envelope

; OSWORD sound parameter block.
.L0F69
    EQUB &01,&00,&01,&00,&00,&00,&06,&00                 ; &0F69  ........
.play_tone
    LDX #&07                     ; &0F71
.L0F73
    LDA L0F69,X                  ; &0F73
    STA sound_parameter_buffer,X ; &0F76
    DEX                          ; &0F79
    BPL L0F73                    ; &0F7A
    STY sound_parameter_buffer+4  ; &0F7C
    LDX #<sound_parameter_buffer ; &0F7F
    LDY #>sound_parameter_buffer ; &0F81
    LDA #&07                     ; &0F83
    JMP OSWORD                   ; &0F85  &07: queue a sound
.play_default_tone
    LDY #&64                     ; &0F88
    JMP play_tone                ; &0F8A

; Unclassified bytes, including text resembling tokenised BASIC.
    EQUB &20,&6D,&61,&73,&6B,&3D,&A4,&5A,&50,&28,&31,&29 ; &0F8D   mask=.ZP(1)
    EQUB &0D,&03,&2A,&10,&20,&64,&69,&72,&20,&3D,&A4,&5A ; &0F99  ..*. dir =.Z
    EQUB &50,&28,&31,&29,&0D,&03,&34,&10,&20,&42,&4E,&55 ; &0FA5  P(1)..4. BNU
    EQUB &53,&3D,&A4,&5A,&50,&28,&33,&29,&0D,&03,&3E,&10 ; &0FB1  S=.ZP(3)..>.
    EQUB &20,&4D,&45,&4E,&20,&3D,&A4,&5A,&50,&28,&31,&29 ; &0FBD   MEN =.ZP(1)
    EQUB &0D,&03,&48,&1A,&20,&74,&69,&6D,&65,&3D,&A4,&5A ; &0FC9  ..H. time=.Z
    EQUB &50,&28,&31,&29,&3A,&F4,&20,&54,&69,&6D,&65,&6F ; &0FD5  P(1):. Timeo
    EQUB &75,&74,&0D,&03,&52,&10,&20,&54,&4C,&4F,&20,&3D ; &0FE1  ut..R. TLO =
    EQUB &A4,&5A,&50,&28,&31,&29,&0D,&03,&5C,&10,&20,&54 ; &0FED  .ZP(1)..\. T
    EQUB &4D,&44,&20,&3D,&A4,&5A,&50                     ; &0FF9  MD =.ZP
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
    JSR L3377                    ; &1018
; Start again at stage 1 after completing a set of stages.
.L101B
    LDA #&01                     ; &101B
    STA current_stage            ; &101D
; Initialise the current stage and its scripted objects.
.L101F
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
    JSR update_stage             ; &1035  Update stage objects and countdown
    JSR update_scripted_objects  ; &1038  Update scripted objects
    JSR handle_controls          ; &103B  Read controls and handle game options
    JSR update_player            ; &103E  Update the player
    JSR process_nearby_objects   ; &1041  Handle nearby interactive objects
    JSR check_player_status      ; &1044  Check for a collision or stage exit
    LDA player_dead              ; &1047
    BEQ L1055                    ; &1049

; A collision or an exhausted countdown costs a life; restart or end.
.L104B
    JSR L36D0                    ; &104B
    DEC lives_remaining          ; &104E
    BNE L101F                    ; &1050
    JMP L10A4                    ; &1052
; Wait for the timer IRQ unless the countdown has reached zero.
.L1055
    LDA countdown_bcd_0          ; &1055
    ORA countdown_bcd_1          ; &1057
    ORA countdown_bcd_2          ; &1059
    BEQ L104B                    ; &105B
    LDA frame_timer_done         ; &105D
    BEQ L1055                    ; &105F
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
    BPL L101F                    ; &107E
    LDA #&FA                     ; &1080  Award a life, subject to the limit
    CMP lives_remaining          ; &1082
    LDA #&00                     ; &1084
    ADC lives_remaining          ; &1086
    STA lives_remaining          ; &1088
    LDA frame_timer_period_low   ; &108A  Adjust the timer for the next stage set
    SEC                          ; &108C
    SBC #&28                     ; &108D
    STA frame_timer_period_low   ; &108F
    BCS L1095                    ; &1091
    DEC frame_timer_reload_count ; &1093
.L1095
    INC stage_set_index          ; &1095
    LDA stage_set_index          ; &1097
    CMP #&04                     ; &1099
    BCC L10A1                    ; &109B
    LDA #&00                     ; &109D
    STA stage_set_index          ; &109F
.L10A1
    JMP L101B                    ; &10A1
; Restore the original IRQ handler, then process the score and return to menu.
.L10A4
    JSR restore_system_irq       ; &10A4
    JMP L0A03                    ; &10A7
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
.L10E5
    EQUB &01,&04,&07,&07,&09,&05,&05,&01,&00,&00,&02,&02 ; &10E5  ............
    EQUB &08,&00,&00,&00                                 ; &10F1  ....
.L10F5
    EQUB &0F,&00,&40,&80,&80,&80,&40,&00,&0F,&00,&00,&80 ; &10F5  ..@...@.....
    EQUB &C0,&80,&00,&00,&0F,&00,&00,&00,&C0,&80,&80,&00 ; &1101  ............
    EQUB &0F,&05,&05,&05,&85,&85,&85,&05,&00,&00,&00,&40 ; &110D  ...........@
    EQUB &40,&00,&00,&00,&00,&40,&80,&00,&00,&80,&40,&00 ; &1119  @....@....@.
    EQUB &00,&80,&40,&00,&00,&40,&80,&00,&00,&00,&00,&80 ; &1125  ..@..@......
    EQUB &80,&00,&00,&00,&00,&00,&40,&00,&00,&00,&00,&00 ; &1131  ......@.....
    EQUB &80,&80,&C0,&80,&80,&80,&80,&80,&05,&05,&05,&05 ; &113D  ............
    EQUB &05,&05,&05,&05,&0F,&0F,&0F,&0F,&0F,&0F,&0F,&0F ; &1149  ............
    EQUB &00,&10,&20,&20,&20,&20,&10,&00,&30,&00,&00,&10 ; &1155  ..    ..0...
    EQUB &10,&00,&00,&30,&30,&00,&00,&20,&20,&00,&00,&30 ; &1161  ...00..  ..0
    EQUB &00,&20,&10,&10,&10,&10,&20,&00,&40,&40,&40,&40 ; &116D  . .... .@@@@
    EQUB &40,&40,&40,&00,&C0,&10,&30,&10,&10,&10,&C0,&30 ; &1179  @@@...0....0
    EQUB &C0,&40,&60,&40,&40,&40,&C0,&30,&00,&20,&20,&20 ; &1185  .@`@@@.0.   
    EQUB &20,&20,&20,&20                                 ; &1191
.L1195
    EQUB &00,&00,&00,&01,&01,&01,&01,&01                 ; &1195
    EQUB &01,&01,&01,&01,&01,&01,&01,&01,&01,&01,&00,&00 ; &119D  ............
    EQUB &00,&00,&00,&00,&02,&03,&01,&03,&02,&00,&00,&00 ; &11A9  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&01,&01,&01,&01,&01 ; &11B5  ............
    EQUB &01,&03,&03,&03,&00,&01,&03,&07,&0F,&0E,&0C,&0D ; &11C1  ............
    EQUB &0F,&0F,&0F,&0F,&0F,&0F,&0B,&0B,&03,&02,&02,&02 ; &11CD  ............
    EQUB &02,&02,&02,&01,&03,&03,&02,&01,&03,&03,&03,&03 ; &11D9  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &11E5  ............
    EQUB &03,&03,&03,&03,&00,&03,&03,&03,&03,&03,&03,&03 ; &11F1  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&00,&03,&03,&03 ; &11FD  ............
    EQUB &03,&03,&03,&02,&02,&01,&03,&03,&03,&03,&03,&03 ; &1209  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1215  ............
    EQUB &03,&03,&03,&03,&00,&00,&02,&03,&03,&03,&03,&03 ; &1221  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&01,&01,&01 ; &122D  ............
    EQUB &01,&01,&01,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1239  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1245  ............
    EQUB &03,&03,&03,&03,&00,&00,&00,&00,&02,&02,&03,&03 ; &1251  ............
    EQUB &03,&03,&03,&03,&03,&02,&02,&00,&00,&02,&02,&02 ; &125D  ............
    EQUB &02,&02,&02,&02,&02,&02,&02,&02,&02,&02,&02,&02 ; &1269  ............
    EQUB &02,&02,&02,&02,&02,&02,&02,&02,&02,&03,&03,&03 ; &1275  ............
    EQUB &03,&03,&03,&03,&00,&00,&00,&00,&00,&00,&00,&00 ; &1281  ............
    EQUB &00,&00,&02,&02,&02,&03,&01,&00,&00,&00,&00,&00 ; &128D  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1299  ............
    EQUB &00,&00,&00,&02,&03,&01,&00,&01,&01,&00,&00,&00 ; &12A5  ............
    EQUB &00,&02,&03,&03,&00,&00,&00,&00,&00,&00,&00,&00 ; &12B1  ............
    EQUB &00,&00,&00,&00,&00,&00,&02,&00,&00,&00,&00,&00 ; &12BD  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &12C9  ............
    EQUB &00,&00,&00,&00,&00,&02,&02,&03,&03,&02,&00,&00 ; &12D5  ............
    EQUB &00,&00,&00,&02,&00,&00,&00,&00,&00,&00,&00,&00 ; &12E1  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &12ED  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &12F9  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1305  ............
    EQUB &00,&00,&00,&00                                 ; &1311
.L1315
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &1315
    EQUB &00,&00,&00,&00,&00,&00,&01,&03,&03,&03,&03,&03 ; &131D  ............
    EQUB &03,&03,&03,&03,&03,&03,&07,&0F,&0F,&0F,&0A,&0A ; &1329  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1335  ............
    EQUB &01,&03,&03,&03,&00,&01,&01,&01,&00,&01,&03,&07 ; &1341  ............
    EQUB &07,&07,&01,&00,&00,&00,&02,&03,&03,&03,&03,&03 ; &134D  ............
    EQUB &01,&01,&01,&01,&01,&01,&00,&00,&0A,&0A,&0A,&00 ; &1359  ............
    EQUB &01,&01,&01,&01,&01,&01,&01,&01,&01,&01,&01,&01 ; &1365  ............
    EQUB &03,&03,&03,&03,&00,&02,&02,&03,&03,&07,&0F,&0C ; &1371  ............
    EQUB &0C,&0F,&0F,&07,&07,&06,&07,&01,&02,&03,&03,&03 ; &137D  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1389  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1395  ............
    EQUB &03,&02,&02,&00,&00,&00,&00,&03,&03,&0B,&0B,&0B ; &13A1  ............
    EQUB &0B,&0B,&0F,&0F,&0C,&0F,&0F,&0B,&03,&01,&02,&03 ; &13AD  ............
    EQUB &03,&03,&07,&07,&07,&07,&07,&07,&07,&07,&03,&03 ; &13B9  ............
    EQUB &03,&02,&02,&00,&00,&00,&00,&00,&02,&02,&02,&00 ; &13C5  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&03,&03,&07,&07,&07 ; &13D1  ............
    EQUB &07,&07,&0F,&0F,&0C,&0F,&0F,&07,&03,&02,&01,&03 ; &13DD  ............
    EQUB &03,&03,&0B,&0B,&0B,&0B,&0B,&0B,&0B,&0B,&03,&03 ; &13E9  ............
    EQUB &03,&01,&01,&00,&00,&00,&00,&00,&01,&01,&01,&00 ; &13F5  ............
    EQUB &00,&00,&00,&00,&00,&01,&01,&03,&03,&0B,&0F,&0C ; &1401  ............
    EQUB &0C,&0F,&0F,&0B,&0B,&09,&0B,&02,&01,&03,&03,&03 ; &140D  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1419  ............
    EQUB &03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03,&03 ; &1425  ............
    EQUB &03,&01,&01,&00,&00,&02,&02,&02,&00,&02,&03,&0B ; &1431  ............
    EQUB &0B,&0B,&02,&00,&00,&00,&01,&03,&03,&03,&03,&03 ; &143D  ............
    EQUB &02,&02,&02,&02,&02,&02,&00,&00,&05,&05,&05,&00 ; &1449  ............
    EQUB &02,&02,&02,&02,&02,&02,&02,&02,&02,&02,&02,&02 ; &1455  ............
    EQUB &03,&03,&03,&03,&00,&00,&00,&00,&00,&00,&00,&00 ; &1461  ............
    EQUB &00,&00,&00,&00,&00,&00,&02,&03,&03,&03,&03,&03 ; &146D  ............
    EQUB &03,&03,&03,&03,&03,&03,&0B,&0F,&0F,&0F,&05,&05 ; &1479  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1485  ............
    EQUB &02,&03,&03,&03                                 ; &1491  ....
.L1495
    EQUB &07,&16,&22,&33,&41,&51,&61,&71,&80,&90,&A0,&B0 ; &1495  .."3AQaq....
    EQUB &C5,&D5,&E5,&F5                                 ; &14A1  ....
.L14A5
    EQUB &00,&00,&00,&00,&AA,&AB,&00,&03,&00,&17,&17,&FF ; &14A5  ............
    EQUB &FF,&FF,&FF,&FF,&00,&00,&00,&00,&EA,&AA,&C0,&00 ; &14B1  ............
    EQUB &00,&05,&05,&FF,&FF,&FF,&FF,&FF,&00,&00,&00,&00 ; &14BD  ............
    EQUB &7A,&AA,&F0,&00,&00,&01,&01,&7F,&BF,&FF,&3F,&FF ; &14C9  z.........?.
    EQUB &00,&00,&00,&00,&5E,&AA,&FC,&00,&00,&00,&00,&5F ; &14D5  ....^......_
    EQUB &AF,&FF,&0F,&FF,&00,&00,&01,&55,&7F,&00,&FF,&00 ; &14E1  .......U....
    EQUB &00,&01,&55,&7F,&03,&FF,&03,&FF,&00,&00,&00,&55 ; &14ED  ..U........U
    EQUB &5F,&C0,&FF,&C0,&00,&00,&55,&5F,&00,&FF,&00,&FF ; &14F9  _.....U_....
    EQUB &00,&00,&00,&15,&17,&F0,&FF,&F0,&00,&00,&55,&57 ; &1505  ..........UW
    EQUB &00,&3F,&00,&3F,&00,&00,&00,&05,&05,&FC,&FF,&FC ; &1511  .?.?........
    EQUB &00,&00,&55,&55,&00,&0F,&00,&0F,&00,&00,&00,&17 ; &151D  ..UU........
    EQUB &17,&FF,&FF,&FF,&00,&00,&AA,&AB,&00,&03,&00,&03 ; &1529  ............
    EQUB &00,&00,&00,&05,&05,&FF,&FF,&FF,&00,&00,&EA,&AA ; &1535  ............
    EQUB &C0,&00,&C0,&00,&00,&00,&00,&01,&01,&7F,&BF,&FF ; &1541  ............
    EQUB &00,&00,&7A,&AA,&F0,&00,&F0,&00,&00,&00,&00,&00 ; &154D  ..z.........
    EQUB &00,&5F,&AF,&FF,&00,&00,&5E,&AA,&FC,&00,&FC,&00 ; &1559  ._....^.....
    EQUB &00,&00,&00,&01,&55,&7F,&03,&FF,&01,&55,&7F,&00 ; &1565  ....U....U..
    EQUB &FF,&00,&FF,&00,&00,&00,&00,&00,&55,&5F,&00,&FF ; &1571  ........U_..
    EQUB &00,&55,&5F,&C0,&FF,&C0,&FF,&C0,&00,&00,&00,&00 ; &157D  .U_.........
    EQUB &55,&57,&00,&3F,&00,&15,&17,&F0,&FF,&F0,&FF,&F0 ; &1589  UW.?........
    EQUB &00,&00,&00,&00,&55,&55,&00,&0F,&00,&05,&05,&FC ; &1595  ....UU......
    EQUB &FF,&FC,&FF,&FC                                 ; &15A1  ....
.L15A5
    EQUB &00,&03,&55,&57,&00,&00,&00,&00,&FF,&FF,&FF,&FF ; &15A5  ..UW........
    EQUB &2B,&FF,&00,&2B,&C0,&00,&D5,&55,&00,&00,&00,&00 ; &15B1  +..+...U....
    EQUB &FF,&FF,&FF,&FF,&0A,&FF,&00,&0A,&F0,&00,&B5,&55 ; &15BD  ...........U
    EQUB &00,&00,&00,&00,&3F,&FF,&7F,&FF,&02,&BF,&00,&02 ; &15C9  ....?.......
    EQUB &FC,&00,&AD,&55,&00,&00,&00,&00,&0F,&FF,&5F,&FF ; &15D5  ...U......_.
    EQUB &00,&AF,&00,&00,&FF,&00,&BF,&00,&02,&AA,&00,&00 ; &15E1  ............
    EQUB &03,&FF,&03,&FF,&AA,&BF,&00,&02,&FF,&C0,&AF,&C0 ; &15ED  ............
    EQUB &00,&AA,&00,&00,&00,&FF,&00,&FF,&AA,&AF,&00,&00 ; &15F9  ............
    EQUB &FF,&F0,&2B,&F0,&00,&2A,&00,&00,&00,&3F,&00,&3F ; &1605  ..+..*...?.?
    EQUB &AA,&AB,&00,&00,&FF,&FC,&0A,&FC,&00,&0A,&00,&00 ; &1611  ............
    EQUB &00,&0F,&00,&0F,&AA,&AA,&00,&00,&FF,&FF,&2B,&FF ; &161D  ..........+.
    EQUB &00,&2B,&00,&00,&00,&03,&00,&03,&55,&57,&00,&00 ; &1629  .+......UW..
    EQUB &FF,&FF,&0A,&FF,&00,&0A,&00,&00,&C0,&00,&C0,&00 ; &1635  ............
    EQUB &D5,&55,&00,&00,&7F,&FF,&02,&BF,&00,&02,&00,&00 ; &1641  .U..........
    EQUB &F0,&00,&F0,&00,&B5,&55,&00,&00,&5F,&FF,&00,&AF ; &164D  .....U.._...
    EQUB &00,&00,&00,&00,&FC,&00,&FC,&00,&AD,&55,&00,&00 ; &1659  .........U..
    EQUB &03,&FF,&AA,&BF,&00,&02,&00,&00,&FF,&00,&FF,&00 ; &1665  ............
    EQUB &BF,&00,&02,&AA,&00,&FF,&AA,&AF,&00,&00,&00,&00 ; &1671  ............
    EQUB &FF,&C0,&FF,&C0,&AF,&C0,&00,&AA,&00,&3F,&AA,&AB ; &167D  .........?..
    EQUB &00,&00,&00,&00,&FF,&F0,&FF,&F0,&2B,&F0,&00,&2A ; &1689  ........+..*
    EQUB &00,&0F,&AA,&AA,&00,&00,&00,&00,&FF,&FC,&FF,&FC ; &1695  ............
    EQUB &0A,&FC,&00,&0A                                 ; &16A1
.L16A5
    EQUB &00,&00,&00,&00,&04,&04,&04,&04                 ; &16A5
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&04,&0C ; &16AD  ............
    EQUB &08,&08,&08,&0C,&0C,&0C,&04,&04,&04,&04,&04,&00 ; &16B9  ............
    EQUB &00,&0C,&0C,&00,&00,&0C,&04,&00,&0C,&0C,&08,&0C ; &16C5  ............
    EQUB &04,&00,&08,&0C,&00,&0C,&0C,&04,&04,&04,&04,&04 ; &16D1  ............
    EQUB &0C,&04,&04,&0C,&04,&00,&08,&0C,&00,&0C,&0C,&00 ; &16DD  ............
    EQUB &00,&04,&04,&00,&0C,&04,&00,&0C,&04,&00,&08,&0C ; &16E9  ............
    EQUB &00,&08,&0C,&04,&00,&08,&00,&04,&0C,&0C,&0C,&0C ; &16F5  ............
    EQUB &04,&04,&0C,&08,&00,&00,&00,&08,&0C,&0C,&0C,&0C ; &1701  ............
    EQUB &08,&08,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &170D  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1719  ............
.L1725
    EQUB &07,&16,&22,&33,&41,&56,&62,&73,&80,&96,&A2,&B3 ; &1725  .."3AVbs....
    EQUB &C5,&D6,&E2,&F3                                 ; &1731  ....
.L1735
    EQUB &00,&00,&00,&00,&10,&10,&30,&30,&10,&10,&30,&30 ; &1735  ......00..00
    EQUB &30,&30,&30,&30                                 ; &1741  0000
.L1745
    EQUB &20,&20,&30,&30,&30,&30,&30,&30,&00,&00,&00,&00 ; &1745    000000....
    EQUB &20,&20,&30,&30,&30,&30,&10,&10,&00,&00,&00,&00 ; &1751    0000......
    EQUB &30,&30,&30,&30,&30,&30,&10,&10,&30,&30,&30,&30 ; &175D  000000..0000
    EQUB &30,&30,&20,&20,&30,&30,&20,&20,&00,&00,&00,&00 ; &1769  00  00  ....
.L1775
    EQUB &F0,&F0,&F0,&00,&F0,&F0,&F0,&00,&F0,&F0,&F0,&00 ; &1775  ............
    EQUB &50,&50,&50,&00,&F0,&F0,&F0,&00,&F0,&F0,&F0,&00 ; &1781  PPP.........
    EQUB &50,&50,&50,&00,&F0,&F0,&F0,&00                 ; &178D
.L1795
    EQUB &F0,&F0,&F0,&00                                 ; &1795
    EQUB &F0,&F0,&F0,&00,&F0,&F0,&A0,&00,&50,&50,&50,&00 ; &1799  ........PPP.
    EQUB &A0,&50,&F0,&00,&F0,&F0,&F0,&00,&F0,&F0,&F0,&00 ; &17A5  .P..........
    EQUB &F0,&F0,&F0,&00                                 ; &17B1  ....
.L17B5
    EQUB &F0,&F0,&A0,&50,&F0,&F0,&A0,&50,&A0,&00,&A0,&A0 ; &17B5  ...P...P....
    EQUB &A0,&00,&A0,&A0                                 ; &17C1  ....
.L17C5
    EQUB &F0,&F0,&A0,&50,&F0,&F0,&A0,&00,&A0,&00,&A0,&A0 ; &17C5  ...P........
    EQUB &A0,&00,&00,&00                                 ; &17D1  ....
.L17D5
    EQUB &00,&00,&50,&00,&F0,&F0,&F0,&00,&50,&F0,&A0,&00 ; &17D5  ..P.....P...
    EQUB &50,&50,&50,&00                                 ; &17E1  PPP.
.L17E5
    EQUB &40,&80,&80,&40,&00,&80,&40,&00,&80,&40,&00,&80 ; &17E5  @..@..@..@..
    EQUB &40,&40,&80,&00,&00,&40,&40,&40,&40,&40,&00,&00 ; &17F1  @@...@@@@@..
    EQUB &C0,&00,&00,&00,&00,&00,&C0,&00,&00,&80,&00,&00 ; &17FD  ............
    EQUB &00,&80,&00,&00,&40,&80,&80,&80,&80,&80,&40,&00 ; &1809  ....@.....@.
    EQUB &80,&40,&40,&40,&40,&40,&80,&00,&40,&40,&40,&40 ; &1815  .@@@@@..@@@@
    EQUB &40,&40,&40,&00,&C0,&00,&00,&C0,&40,&00,&00,&00 ; &1821  @@@.....@...
    EQUB &00,&80,&80,&00,&00,&80,&80,&00,&C0,&80,&80,&C0 ; &182D  ............
    EQUB &80,&80,&C0,&00,&C0,&00,&00,&80,&00,&00,&C0,&00 ; &1839  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&80,&00,&00 ; &1845  ............
    EQUB &00,&80,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1851  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &185D  ........
.L1865
    EQUB &C0,&80,&80,&C0,&80,&80,&C0,&00,&80,&40,&40,&80 ; &1865  .........@@.
    EQUB &40,&40,&80,&00,&00,&40,&40,&40,&40,&40,&00,&00 ; &1871  @@...@@@@@..
    EQUB &C0,&00,&00,&00,&00,&00,&C0,&00,&00,&80,&80,&80 ; &187D  ............
    EQUB &80,&80,&00,&00,&80,&80,&80,&C0,&80,&80,&80,&00 ; &1889  ............
    EQUB &40,&40,&40,&40,&C0,&40,&40,&00,&40,&40,&40,&40 ; &1895  @@@@.@@.@@@@
    EQUB &40,&40,&00,&00,&00,&00,&00,&00,&00,&00,&C0,&00 ; &18A1  @@..........
    EQUB &80,&80,&80,&80,&80,&80,&00,&00,&40,&80,&80,&40 ; &18AD  ........@..@
    EQUB &00,&80,&40,&00,&80,&40,&00,&80,&40,&40,&80,&00 ; &18B9  ..@..@..@@..
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&80,&00,&00 ; &18C5  ............
    EQUB &00,&80,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &18D1  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &18DD  ........
.L18E5
    EQUB &40,&80,&80,&80,&80,&80,&40,&00,&80,&40,&40,&40 ; &18E5  @.....@..@@@
    EQUB &40,&40,&80,&00,&40,&C0,&40,&40,&40,&40,&C0,&00 ; &18F1  @@..@.@@@@..
    EQUB &00,&00,&00,&00,&00,&00,&80,&00,&40,&80,&00,&00 ; &18FD  ........@...
    EQUB &40,&80,&C0,&00,&80,&40,&40,&80,&00,&00,&C0,&00 ; &1909  @....@@.....
    EQUB &40,&80,&00,&40,&00,&80,&40,&00,&80,&40,&40,&80 ; &1915  @..@..@..@@.
    EQUB &40,&40,&80,&00,&80,&80,&80,&80,&C0,&00,&00,&00 ; &1921  @@..........
    EQUB &00,&00,&80,&80,&C0,&80,&80,&00,&C0,&80,&C0,&00 ; &192D  ............
    EQUB &00,&80,&40,&00,&C0,&00,&80,&40,&40,&40,&80,&00 ; &1939  ..@....@@@..
    EQUB &00,&40,&80,&C0,&80,&80,&40,&00,&80,&00,&00,&80 ; &1945  .@....@.....
    EQUB &40,&40,&80,&00,&C0,&00,&00,&40,&40,&40,&40,&00 ; &1951  @@.....@@@@.
    EQUB &C0,&40,&80,&00,&00,&00,&00,&00,&40,&80,&80,&40 ; &195D  .@......@..@
    EQUB &80,&80,&40,&00,&80,&40,&40,&80,&40,&40,&80,&00 ; &1969  ..@..@@.@@..
    EQUB &40,&80,&80,&40,&00,&00,&40,&00,&80,&40,&40,&C0 ; &1975  @..@..@..@@.
    EQUB &40,&80,&00,&00                                 ; &1981  @...
.L1985
    EQUB &F0,&F0,&F0,&00,&F0,&F0,&A0,&50,&50,&50,&50,&00 ; &1985  .......PPPP.
    EQUB &A0,&00,&A0,&A0,&F0,&F0,&00,&00,&00,&00,&00,&00 ; &1991  ............
    EQUB &F0,&F0,&00,&00,&00,&00,&00,&00,&F0,&F0,&00,&00 ; &199D  ............
    EQUB &00,&00,&00,&00,&50,&50,&00,&00,&00,&00,&00,&00 ; &19A9  ....PP......
    EQUB &F0,&F0,&F0,&00,&00,&00,&00,&00,&F0,&F0,&F0,&00 ; &19B5  ............
    EQUB &F0,&50,&50,&00                                 ; &19C1
.L19C5
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &19C5
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&01,&01,&01,&04 ; &19CD  ............
    EQUB &07,&07,&07,&07,&09,&05,&05,&05,&05,&05,&05,&01 ; &19D9  ............
    EQUB &02,&02,&02,&08,&0B,&0B,&0B,&0B,&06,&0A,&0A,&0A ; &19E5  ............
    EQUB &0A,&0A,&0A,&02,&00,&00,&00,&00,&00,&00,&00,&00 ; &19F1  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &19FD  ............
    EQUB &00,&00,&01,&01,&08,&00,&00,&00,&00,&00,&00,&00 ; &1A09  ............
    EQUB &01,&01,&01,&04,&07,&07,&05,&05,&01,&05,&05,&05 ; &1A15  ............
    EQUB &05,&05,&05,&01,&02,&08,&08,&08,&02,&02,&0B,&0B ; &1A21  ............
    EQUB &02,&0A,&0F,&05,&05,&01,&00,&00,&00,&00,&00,&00 ; &1A2D  ............
    EQUB &00,&00,&08,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1A39  ............
    EQUB &00,&00,&00,&00,&00,&00,&01,&01,&08,&00,&00,&00 ; &1A45  ............
    EQUB &05,&05,&01,&00,&01,&01,&01,&04,&07,&07,&05,&05 ; &1A51  ............
    EQUB &01,&05,&0F,&0A,&00,&00,&00,&00,&02,&08,&08,&08 ; &1A5D  ............
    EQUB &02,&03,&0B,&0A,&02,&0F,&0F,&05,&01,&00,&00,&00 ; &1A69  ............
    EQUB &00,&00,&00,&00,&00,&00,&02,&06,&00,&00,&00,&00 ; &1A75  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&01,&01,&00 ; &1A81  ............
    EQUB &00,&00,&00,&00,&05,&05,&0A,&02,&01,&01,&01,&04 ; &1A8D  ............
    EQUB &07,&07,&05,&07,&01,&05,&0F,&0A,&00,&00,&00,&00 ; &1A99  ............
    EQUB &02,&08,&08,&08,&02,&03,&0B,&0A,&02,&0F,&0F,&00 ; &1AA5  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&06,&02 ; &1AB1  ............
    EQUB &00,&00,&00,&0A,&0A,&02,&00,&00,&00,&00,&00,&00 ; &1ABD  ............
    EQUB &00,&01,&01,&08,&00,&00,&00,&00,&00,&00,&00,&00 ; &1AC9  ............
    EQUB &01,&01,&01,&04,&07,&07,&05,&05,&01,&05,&05,&01 ; &1AD5  ............
    EQUB &01,&00,&00,&00,&02,&02,&02,&08,&0B,&0B,&0A,&0A ; &1AE1  ............
    EQUB &02,&0A,&0A,&0A,&0A,&0A,&0A,&02,&00,&00,&00,&00 ; &1AED  ............
    EQUB &00,&02,&02,&04,&00,&00,&00,&00,&00,&00,&00,&00 ; &1AF9  ............
    EQUB &00,&00,&00,&00,&00,&01,&01,&08,&00,&00,&00,&00 ; &1B05  ............
    EQUB &00,&00,&00,&00,&01,&01,&01,&04,&07,&07,&05,&05 ; &1B11  ............
    EQUB &01,&05,&05,&05,&05,&05,&05,&01,&02,&02,&02,&08 ; &1B1D  ............
    EQUB &0B,&0B,&0A,&0A,&02,&0A,&0A,&02,&02,&00,&00,&00 ; &1B29  ............
    EQUB &00,&00,&00,&00,&00,&02,&02,&04,&00,&00,&00,&00 ; &1B35  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&08,&01,&00 ; &1B41  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&01,&04,&04,&04 ; &1B4D  ............
    EQUB &01,&03,&07,&05,&01,&05,&0F,&0A,&0A,&02,&00,&00 ; &1B59  ............
    EQUB &02,&02,&02,&08,&0B,&0B,&0A,&0A,&02,&0A,&0A,&0A ; &1B65  ............
    EQUB &0A,&0A,&0A,&02,&00,&00,&00,&00,&00,&02,&02,&04 ; &1B71  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1B7D  ............
    EQUB &00,&00,&01,&09,&00,&00,&00,&00,&00,&00,&00,&00 ; &1B89  ............
    EQUB &01,&04,&04,&04,&01,&03,&07,&05,&01,&05,&0F,&0A ; &1B95  ............
    EQUB &02,&00,&00,&00,&02,&02,&02,&08,&0B,&0B,&0A,&0A ; &1BA1  ............
    EQUB &02,&0A,&0A,&0F,&05,&00,&00,&00,&00,&00,&00,&00 ; &1BAD  ............
    EQUB &00,&02,&02,&02,&08,&00,&00,&00,&00,&0A,&02,&00 ; &1BB9  ............
    EQUB &00,&00,&00,&00,&00,&09,&01,&00,&00,&00,&00,&05 ; &1BC5  ............
    EQUB &05,&05,&01,&00,&01,&04,&04,&04,&01,&03,&07,&05 ; &1BD1  ............
    EQUB &01,&05,&0F,&0A,&00,&00,&00,&00,&02,&02,&02,&08 ; &1BDD  ............
    EQUB &0B,&0B,&0A,&0B,&02,&0A,&0A,&0F,&05,&00,&00,&00 ; &1BE9  ............
    EQUB &00,&00,&00,&00,&00,&02,&02,&00,&00,&00,&00,&00 ; &1BF5  ............
    EQUB &0A,&0A,&05,&01,&00,&00,&00,&00,&00,&00,&00,&00 ; &1C01  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&01,&01,&01,&04 ; &1C0D  ............
    EQUB &01,&01,&01,&01,&04,&05,&05,&05,&05,&05,&05,&01 ; &1C19  ............
    EQUB &02,&08,&0C,&08,&0A,&0A,&0A,&0A,&02,&0A,&0A,&0A ; &1C25  ............
    EQUB &0A,&0A,&0A,&03,&00,&00,&00,&00,&00,&00,&00,&00 ; &1C31  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1C3D  ............
    EQUB &00,&00,&00,&04,&04,&00,&00,&00,&05,&05,&01,&00 ; &1C49  ............
    EQUB &01,&01,&01,&04,&01,&01,&07,&07,&01,&05,&0F,&0A ; &1C55  ............
    EQUB &00,&00,&00,&02,&02,&08,&0C,&08,&0A,&02,&03,&0B ; &1C61  ............
    EQUB &02,&0A,&0A,&0F,&05,&05,&01,&00,&00,&00,&00,&00 ; &1C6D  ............
    EQUB &00,&00,&00,&08,&08,&00,&00,&00,&00,&00,&02,&00 ; &1C79  ............
    EQUB &00,&00,&00,&00,&00,&00,&04,&04,&00,&00,&00,&00 ; &1C85  ............
    EQUB &05,&05,&01,&00,&01,&01,&01,&04,&01,&03,&07,&05 ; &1C91  ............
    EQUB &01,&05,&0F,&0A,&00,&00,&00,&02,&02,&08,&0C,&08 ; &1C9D  ............
    EQUB &0A,&0A,&0B,&0B,&02,&0A,&0A,&0F,&05,&00,&00,&00 ; &1CA9  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&08,&08,&00,&00,&00 ; &1CB5  ............
    EQUB &0A,&0A,&0A,&03,&00,&00,&00,&00,&00,&00,&00,&00 ; &1CC1  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&01,&04,&0C,&04 ; &1CCD  ............
    EQUB &05,&05,&05,&05,&01,&05,&05,&05,&05,&05,&05,&03 ; &1CD9  ............
    EQUB &02,&02,&02,&08,&02,&02,&02,&02,&08,&0A,&0A,&0A ; &1CE5  ............
    EQUB &0A,&0A,&0A,&02,&00,&00,&00,&00,&00,&00,&00,&00 ; &1CF1  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &1CFD  ............
    EQUB &00,&00,&00,&00,&04,&00,&00,&00,&05,&05,&05,&03 ; &1D09  ............
    EQUB &01,&04,&0C,&04,&05,&01,&01,&07,&03,&05,&0F,&0A ; &1D15  ............
    EQUB &0A,&00,&00,&00,&02,&02,&02,&08,&02,&02,&0B,&0B ; &1D21  ............
    EQUB &02,&0A,&0A,&0F,&05,&00,&00,&01,&00,&00,&00,&00 ; &1D2D  ............
    EQUB &00,&00,&00,&08,&08,&00,&00,&00,&00,&0A,&02,&00 ; &1D39  ............
    EQUB &00,&00,&00,&00,&00,&00,&04,&04,&00,&00,&00,&00 ; &1D45  ............
    EQUB &05,&05,&05,&03,&01,&04,&0C,&04,&05,&07,&07,&05 ; &1D51  ............
    EQUB &01,&05,&0F,&0A,&0A,&00,&00,&00,&02,&02,&02,&08 ; &1D5D  ............
    EQUB &02,&03,&0B,&0A,&02,&0A,&0A,&0F,&05,&00,&00,&01 ; &1D69  ............
    EQUB &00,&00,&00,&00,&00,&00,&02,&06,&04,&00,&00,&00 ; &1D75  ............
    EQUB &00,&0A,&02,&00                                 ; &1D81
.L1D85
    EQUB &00,&40,&40,&40,&40,&40,&40,&40                 ; &1D85
    EQUB &00,&C0,&80,&40,&00,&00,&00,&40,&00,&C0,&00,&00 ; &1D8D  ...@...@....
    EQUB &80,&40,&C0,&40,&00,&C0,&00,&40,&80,&00,&C0,&00 ; &1D99  .@.@...@....
    EQUB &00,&C0,&00,&80,&40,&00,&C0,&00,&00,&C0,&00,&00 ; &1DA5  ....@.......
    EQUB &40,&80,&C0,&80,&00,&C0,&40,&80,&00,&00,&00,&80 ; &1DB1  @.....@.....
    EQUB &00,&80,&80,&80,&80,&80,&80,&80,&40,&40,&40,&40 ; &1DBD  ........@@@@
    EQUB &40,&40,&40,&40,&40,&40,&40,&40,&40,&40,&40,&40 ; &1DC9  @@@@@@@@@@@@
    EQUB &40,&40,&40,&40,&40,&40,&40,&40,&80,&40,&40,&80 ; &1DD5  @@@@@@@@.@@.
    EQUB &80,&40,&40,&80,&40,&80,&80,&40,&40,&80,&80,&40 ; &1DE1  .@@.@..@@..@
    EQUB &80,&80,&80,&80,&80,&80,&80,&80,&80,&80,&80,&80 ; &1DED  ............
    EQUB &80,&80,&80,&80,&80,&80,&80,&80,&80,&80,&80,&80 ; &1DF9  ............
    EQUB &40,&40,&40,&40,&40,&40,&40,&00,&40,&00,&00,&00 ; &1E05  @@@@@@@.@...
    EQUB &40,&80,&C0,&00,&40,&C0,&40,&80,&00,&00,&C0,&00 ; &1E11  @...@.@.....
    EQUB &00,&C0,&00,&80,&40,&00,&C0,&00,&00,&C0,&00,&40 ; &1E1D  ....@......@
    EQUB &80,&00,&C0,&00,&80,&C0,&80,&40,&00,&00,&C0,&00 ; &1E29  .......@....
    EQUB &80,&00,&00,&00,&80,&40,&C0,&00,&80,&80,&80,&80 ; &1E35  .....@......
    EQUB &80,&80,&80,&00                                 ; &1E41
.L1E45
    EQUB &00,&00,&00,&00,&00,&00,&40,&40                 ; &1E45
    EQUB &00,&00,&00,&40,&C0,&C0,&C0,&C0,&00,&40,&C0,&C0 ; &1E4D  ...@.....@..
    EQUB &80,&80,&80,&80,&40,&C0,&C0,&C0,&40,&40,&40,&40 ; &1E59  ....@...@@@@
    EQUB &80,&C0,&C0,&C0,&80,&80,&80,&80,&00,&80,&C0,&C0 ; &1E65  ............
    EQUB &40,&40,&40,&40,&00,&00,&00,&80,&C0,&C0,&C0,&C0 ; &1E71  @@@@........
    EQUB &00,&00,&00,&00,&00,&00,&80,&80,&40,&40,&40,&40 ; &1E7D  ........@@@@
    EQUB &00,&00,&00,&00,&C0,&C0,&C0,&C0,&C0,&C0,&40,&00 ; &1E89  ..........@.
    EQUB &80,&80,&80,&80,&80,&80,&C0,&C0,&00,&00,&40,&40 ; &1E95  ..........@@
    EQUB &40,&40,&C0,&C0,&00,&00,&80,&80,&80,&80,&C0,&C0 ; &1EA1  @@..........
    EQUB &40,&40,&40,&40,&40,&40,&C0,&C0,&C0,&C0,&C0,&C0 ; &1EAD  @@@@@@......
    EQUB &C0,&C0,&80,&00,&80,&80,&80,&80,&00,&00,&00,&00 ; &1EB9  ............
    EQUB &00,&00,&40,&40,&40,&00,&C0,&00,&00,&00,&C0,&C0 ; &1EC5  ..@@@.......
    EQUB &C0,&00,&C0,&00,&40,&00,&C0,&C0,&C0,&00,&C0,&00 ; &1ED1  ....@.......
    EQUB &C0,&00,&C0,&C0,&C0,&00,&C0,&00,&C0,&00,&C0,&C0 ; &1EDD  ............
    EQUB &C0,&00,&C0,&00,&80,&00,&C0,&C0,&C0,&00,&C0,&00 ; &1EE9  ............
    EQUB &00,&00,&C0,&C0,&C0,&00,&C0,&00,&00,&00,&80,&80 ; &1EF5  ............
    EQUB &80,&00,&C0,&00                                 ; &1F01
.L1F05
    EQUB &00,&00,&00,&00,&00,&00,&C0,&00                 ; &1F05
    EQUB &00,&40,&C0,&C0,&40,&40,&C0,&40,&00,&00,&80,&80 ; &1F0D  .@..@@.@....
    EQUB &00,&00,&C0,&00,&00,&00,&00,&00,&00,&00,&C0,&00 ; &1F19  ............
    EQUB &00,&00,&00,&00,&00,&00,&C0,&00,&40,&C0,&C0,&C0 ; &1F25  ........@...
    EQUB &40,&40,&C0,&40,&80,&C0,&C0,&C0,&80,&80,&C0,&80 ; &1F31  @@.@........
    EQUB &00,&00,&00,&00,&00,&00,&C0,&00,&00,&00,&00,&00 ; &1F3D  ............
    EQUB &00,&00,&C0,&00,&00,&00,&40,&40,&00,&00,&C0,&00 ; &1F49  ......@@....
    EQUB &00,&80,&C0,&C0,&80,&80,&C0,&80,&00,&00,&00,&00 ; &1F55  ............
    EQUB &00,&00,&C0,&00,&00,&00,&00,&00,&80,&40,&00,&40 ; &1F61  .........@.@
    EQUB &40,&40,&40,&40,&40,&40,&C0,&40,&00,&00,&00,&00 ; &1F6D  @@@@@@.@....
    EQUB &00,&40,&80,&40,&00,&00,&00,&40,&80,&00,&00,&00 ; &1F79  .@.@...@....
    EQUB &00,&40,&80,&00,&00,&00,&00,&00,&C0,&40,&40,&40 ; &1F85  .@.......@@@
    EQUB &40,&40,&40,&40,&C0,&80,&80,&80,&80,&80,&80,&80 ; &1F91  @@@@........
    EQUB &00,&80,&40,&00,&00,&00,&00,&00,&00,&00,&00,&80 ; &1F9D  ..@.........
    EQUB &40,&00,&00,&00,&00,&00,&00,&00,&00,&80,&40,&80 ; &1FA9  @.........@.
    EQUB &80,&80,&80,&80,&80,&80,&C0,&80,&00,&00,&00,&00 ; &1FB5  ............
    EQUB &40,&80,&00,&80,&80,&00,&00,&00,&00,&00,&C0,&00 ; &1FC1  @...........
    EQUB &40,&40,&40,&40,&40,&40,&C0,&40,&00,&00,&00,&00 ; &1FCD  @@@@@@.@....
    EQUB &00,&00,&C0,&00,&80,&40,&00,&00,&00,&00,&C0,&00 ; &1FD9  .....@......
    EQUB &00,&00,&80,&40,&00,&00,&C0,&00,&40,&40,&40,&40 ; &1FE5  ...@....@@@@
    EQUB &C0,&40,&C0,&40,&80,&80,&80,&80,&C0,&80,&C0,&80 ; &1FF1  .@.@........
    EQUB &00,&00,&40,&80,&00,&00,&C0,&00,&40,&80,&00,&00 ; &1FFD  ..@.....@...
    EQUB &00,&00,&C0,&00,&00,&00,&00,&00,&00,&00,&C0,&00 ; &2009  ............
    EQUB &80,&80,&80,&80,&80,&80,&C0,&80,&40,&00,&00,&00 ; &2015  ........@...
    EQUB &00,&00,&C0,&00                                 ; &2021
.L2025
    EQUB &00,&40,&40,&40,&00,&40,&40,&40                 ; &2025
    EQUB &00,&C0,&C0,&C0,&00,&80,&80,&80,&00,&C0,&C0,&C0 ; &202D  ............
    EQUB &00,&C0,&C0,&C0,&00,&40,&40,&40,&00,&C0,&C0,&C0 ; &2039  .....@@@....
    EQUB &00,&C0,&C0,&C0,&00,&80,&80,&80,&00,&C0,&C0,&C0 ; &2045  ............
    EQUB &00,&C0,&C0,&C0,&00,&40,&40,&40,&00,&C0,&C0,&C0 ; &2051  .....@@@....
    EQUB &00,&80,&80,&80,&00,&80,&80,&80,&28,&43,&29,&20 ; &205D  ........(C) 
    EQUB &41,&6E,&64,&72,&65,&77,&20,&41,&72,&6D,&73,&74 ; &2069  Andrew Armst
    EQUB &72,&6F,&6E,&67,&20,&61,&6E,&64,&20,&4E,&69,&67 ; &2075  rong and Nig
    EQUB &65,&6C,&20,&57,&61,&6C,&6B,&65,&72,&2C,&20,&66 ; &2081  el Walker, f
    EQUB &6F,&72,&20,&45,&75,&72,&6F,&62,&79,&74,&65,&20 ; &208D  or Eurobyte 
    EQUB &31,&39,&38,&34                                 ; &2099  1984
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
.shift_a_left_six
    ASL A                        ; &20DD
.shift_a_left_five
    ASL A                        ; &20DE
.shift_a_left_four
    ASL A                        ; &20DF
    ASL A                        ; &20E0
    ASL A                        ; &20E1
    ASL A                        ; &20E2
    RTS                          ; &20E3
; Configure the display and clear screen memory from &4280 to &7FFF.
.configure_display_and_clear_playfield
    LDX #&0D                     ; &20E4
.L20E6
    LDA L210E,X                  ; &20E6
    STX crtc_register_select     ; &20E9
    STA crtc_register_data       ; &20EC
    DEX                          ; &20EF
    BPL L20E6                    ; &20F0
    LDA #&9A                     ; &20F2
    LDX #&14                     ; &20F4
    JSR OSBYTE                   ; &20F6  &9A: write video ULA control register
    LDY #<&4280                  ; &20F9
    STY screen_ptr               ; &20FB
    LDA #>&4280                  ; &20FD
    STA screen_ptr+1             ; &20FF
    LDY #&00                     ; &2101
    TYA                          ; &2103
.L2104
    STA (screen_ptr),Y           ; &2104
    DEY                          ; &2106
    BNE L2104                    ; &2107
    INC screen_ptr+1             ; &2109
    BPL L2104                    ; &210B
    RTS                          ; &210D

; Fourteen CRTC register values.
.L210E
    EQUB &7F,&50,&62,&28,&26,&00,&18,&1F,&00,&07,&67,&08 ; &210E  .Pb(&.....g.
    EQUB &08,&50                                         ; &211A  .P
.L211C
    LDA #>&0500                  ; &211C
    STA scratch_ptr+1            ; &211E
    LDY #&00                     ; &2120
    LDA frame_count              ; &2122
    ASL A                        ; &2124
    ASL A                        ; &2125
    ASL A                        ; &2126
    ASL A                        ; &2127
    TAX                          ; &2128
.L2129
    LDA #<&0500                  ; &2129
    STA scratch_ptr              ; &212B
    TYA                          ; &212D
    PHA                          ; &212E
    LDA L14A5,X                  ; &212F
    JSR L2147                    ; &2132
    PLA                          ; &2135
    TAY                          ; &2136
    LDA #<&0540                  ; &2137
    STA scratch_ptr              ; &2139
    LDA L15A5,X                  ; &213B
    JSR L2147                    ; &213E
    INX                          ; &2141
    CPY #&40                     ; &2142
    BCC L2129                    ; &2144
    RTS                          ; &2146
.L2147
    STA scratch_a                ; &2147
    TXA                          ; &2149
    PHA                          ; &214A
    LDX #&04                     ; &214B
.L214D
    ASL scratch_a                ; &214D
    ROL A                        ; &214F
    ASL scratch_a                ; &2150
    ROL A                        ; &2152
    JSR shift_a_left_six         ; &2153
    STA (scratch_ptr),Y          ; &2156
    INY                          ; &2158
    DEX                          ; &2159
    BNE L214D                    ; &215A
    PLA                          ; &215C
    TAX                          ; &215D
    RTS                          ; &215E
.L215F
    LDA #<&0540                  ; &215F
    STA scratch_ptr              ; &2161
    LDA #>&0540                  ; &2163
    STA scratch_ptr+1            ; &2165
    BNE L2171                    ; &2167
.L2169
    LDA #<&0500                  ; &2169
    STA scratch_ptr              ; &216B
    LDA #>&0500                  ; &216D
    STA scratch_ptr+1            ; &216F
.L2171
    LDY #&1F                     ; &2171
    LDX #&02                     ; &2173
.L2175
    LDA (screen_ptr),Y           ; &2175
    AND #&3F                     ; &2177
    ORA (scratch_ptr),Y          ; &2179
    STA (screen_ptr),Y           ; &217B
    DEY                          ; &217D
    BPL L2175                    ; &217E
    LDA #&20                     ; &2180
    CLC                          ; &2182
    ADC scratch_ptr              ; &2183
    STA scratch_ptr              ; &2185
    BCC L218B                    ; &2187
    INC scratch_ptr+1            ; &2189
.L218B
    JSR advance_screen_character_row ; &218B
    LDY #&1F                     ; &218E
    DEX                          ; &2190
    BNE L2175                    ; &2191
    RTS                          ; &2193
.fill_screen_high_bits_across_columns
    STA scratch_a                ; &2194
    LDY #&00                     ; &2196
.L2198
    LDA (screen_ptr),Y           ; &2198
    AND #&3F                     ; &219A
    ORA scratch_a                ; &219C
    STA (screen_ptr),Y           ; &219E
    CLC                          ; &21A0
    LDA screen_ptr               ; &21A1
    ADC #&08                     ; &21A3
    STA screen_ptr               ; &21A5
    BCC L21AB                    ; &21A7
    INC screen_ptr+1             ; &21A9
.L21AB
    DEX                          ; &21AB
    BNE L2198                    ; &21AC
    RTS                          ; &21AE
.L21AF
    JSR calculate_screen_address ; &21AF
    LDA screen_ptr               ; &21B2
    CLC                          ; &21B4
    ADC #&20                     ; &21B5
    STA stage_object_draw_base   ; &21B7
    LDA screen_ptr+1             ; &21B9
    ADC #&00                     ; &21BB
    STA stage_object_draw_base+1 ; &21BD
    JSR L2169                    ; &21BF
    LDA stage_object_width       ; &21C2
    STA scratch_a                ; &21C4
    LDA #&00                     ; &21C6
    STA scratch_b                ; &21C8
    LDX #&03                     ; &21CA
.L21CC
    ASL scratch_a                ; &21CC
    ROL scratch_b                ; &21CE
    DEX                          ; &21D0
    BNE L21CC                    ; &21D1
    LDA stage_object_draw_base   ; &21D3
    ADC scratch_a                ; &21D5
    STA screen_ptr               ; &21D7
    LDA stage_object_draw_base+1 ; &21D9
    ADC scratch_b                ; &21DB
    STA screen_ptr+1             ; &21DD
    JSR L215F                    ; &21DF
    LDA #&06                     ; &21E2
    JSR set_animated_object_screen_row ; &21E4
    LDX stage_object_width       ; &21E7
    LDA #&00                     ; &21E9
    JSR fill_screen_high_bits_across_columns ; &21EB
    LDA #&0F                     ; &21EE
    JSR set_animated_object_screen_row ; &21F0
    LDX stage_object_width       ; &21F3
    LDA #&C0                     ; &21F5
    JSR fill_screen_high_bits_across_columns ; &21F7
    LDX stage_object_index       ; &21FA
    LDA &05BC,X                  ; &21FC
    CMP #&01                     ; &21FF
    BNE L2208                    ; &2201
    ASL &05BC,X                  ; &2203
    BCC L2225                    ; &2206
.L2208
    RTS                          ; &2208
.set_animated_object_screen_row
    CLC                          ; &2209
    ADC frame_count              ; &220A
    AND #&0F                     ; &220C
    PHA                          ; &220E
    AND #&07                     ; &220F
    CLC                          ; &2211
    ADC stage_object_draw_base   ; &2212
    STA screen_ptr               ; &2214
    LDA stage_object_draw_base+1 ; &2216
    ADC #&00                     ; &2218
    STA screen_ptr+1             ; &221A
    PLA                          ; &221C
    CMP #&08                     ; &221D
    BCC L2224                    ; &221F
    JSR advance_screen_character_row ; &2221
.L2224
    RTS                          ; &2224
.L2225
    LDX #&07                     ; &2225
.L2227
    TXA                          ; &2227
    PHA                          ; &2228
    JSR set_animated_object_screen_row ; &2229
    LDX stage_object_width       ; &222C
    LDA #&C0                     ; &222E
    JSR fill_screen_high_bits_across_columns ; &2230
    PLA                          ; &2233
    TAX                          ; &2234
    INX                          ; &2235
    CPX #&0F                     ; &2236
    BCC L2227                    ; &2238
    RTS                          ; &223A
.update_stage
    INC stage_animation_phase    ; &223B
    LDA stage_animation_phase    ; &223D
    CMP #&04                     ; &223F
    BNE L2247                    ; &2241
    LDA #&00                     ; &2243
    STA stage_animation_phase    ; &2245
.L2247
    LDA current_stage            ; &2247
    CMP #&02                     ; &2249
    BNE L2258                    ; &224B
    LDA #&2C                     ; &224D
    STA work_x                   ; &224F
    LDA #&7C                     ; &2251
    STA work_y                   ; &2253
    JSR L25DF                    ; &2255
.L2258
    LDA current_stage            ; &2258
    CMP #&01                     ; &225A
    BNE L2275                    ; &225C
    LDA frame_count              ; &225E
    AND #&03                     ; &2260
    BNE L2275                    ; &2262
    LDA stage_animation_phase    ; &2264
    PHA                          ; &2266
    LDA frame_count              ; &2267
    LSR A                        ; &2269
    LSR A                        ; &226A
    AND #&03                     ; &226B
    STA stage_animation_phase    ; &226D
    JSR L24B7                    ; &226F
    PLA                          ; &2272
    STA stage_animation_phase    ; &2273
.L2275
    LDA current_stage            ; &2275
    CMP #&04                     ; &2277
    BNE L2284                    ; &2279
    JSR L36A4                    ; &227B
    JSR L376A                    ; &227E
    JMP L228D                    ; &2281
.L2284
    LDA current_stage            ; &2284
    CMP #&03                     ; &2286
    BNE L228D                    ; &2288
    JSR L383B                    ; &228A
.L228D
    JSR L211C                    ; &228D
    LDX #&00                     ; &2290
    STX stage_object_index       ; &2292
.L2294
    LDA &0580,X                  ; &2294
    STA work_x                   ; &2297
    LDA &0594,X                  ; &2299
    STA work_y                   ; &229C
    LDA &05A8,X                  ; &229E
    STA stage_object_width       ; &22A1
    LDA &05BC,X                  ; &22A3
    BEQ L22AD                    ; &22A6
    BMI L22AD                    ; &22A8
    JSR L21AF                    ; &22AA
.L22AD
    INC stage_object_index       ; &22AD
    LDX stage_object_index       ; &22AF
    CPX #&14                     ; &22B1
    BCC L2294                    ; &22B3
    INC frame_count              ; &22B5
    LDA current_stage            ; &22B7
    CMP #&04                     ; &22B9
    BNE L22D6                    ; &22BB
    LDX #&13                     ; &22BD
.L22BF
    LDA &05BC,X                  ; &22BF
    BPL L22D3                    ; &22C2
    SEC                          ; &22C4
    LDA &0594,X                  ; &22C5
    SBC player_y                 ; &22C8
    CMP #&10                     ; &22CA
    BCS L22D3                    ; &22CC
    LDA #&01                     ; &22CE
    STA &05BC,X                  ; &22D0
.L22D3
    DEX                          ; &22D3
    BPL L22BF                    ; &22D4
.L22D6
    JMP update_countdown         ; &22D6
; After advancing 16 scanlines, move to the next column at the original Y.
.next_screen_column_after_16_scanlines
    SEC                          ; &22D9
    LDA screen_ptr               ; &22DA
    SBC #&F8                     ; &22DC
    STA screen_ptr               ; &22DE
    LDA screen_ptr+1             ; &22E0
    SBC #&04                     ; &22E2
    STA screen_ptr+1             ; &22E4
    RTS                          ; &22E6
; As above, after advancing eight scanlines.
.next_screen_column_after_8_scanlines
    SEC                          ; &22E7
    LDA screen_ptr               ; &22E8
    SBC #&78                     ; &22EA
    STA screen_ptr               ; &22EC
    LDA screen_ptr+1             ; &22EE
    SBC #&02                     ; &22F0
    STA screen_ptr+1             ; &22F2
    RTS                          ; &22F4

; Game object/level data; exact format not fully classified.
    EQUB &04,&00,&4C,&00,&00,&00,&00,&00,&00,&05,&20,&28 ; &22F5  ..L....... (
    EQUB &00,&00,&00,&00,&00,&00,&01,&22,&26,&00,&00,&00 ; &2301  ......."&...
    EQUB &00,&00,&00,&05,&24,&24,&00,&00,&00,&00,&00,&00 ; &230D  ....$$......
    EQUB &01,&26,&22,&00,&00,&00,&00,&00,&00,&05,&28,&20 ; &2319  .&".......( 
    EQUB &00,&00,&00,&00,&00,&00,&01,&2A,&1E,&00,&00,&00 ; &2325  .......*....
    EQUB &00,&00,&00,&05,&2C,&1C,&00,&00,&00,&00,&00,&00 ; &2331  ....,.......
    EQUB &01,&2E,&1A,&00,&00,&00,&00,&00,&00,&05,&30,&18 ; &233D  ..........0.
    EQUB &00,&00,&00,&00,&00,&00,&01,&32,&16,&00,&00,&00 ; &2349  .......2....
    EQUB &00,&00,&00,&05,&34,&14,&00,&00,&00,&00,&00,&00 ; &2355  ....4.......
    EQUB &01,&36,&12,&00,&00,&00,&00,&00,&00,&05,&38,&10 ; &2361  .6........8.
    EQUB &00,&00,&00,&00,&00,&00,&01,&3A,&0E,&00,&00,&00 ; &236D  .......:....
    EQUB &00,&00,&00,&04,&00,&4C,&00,&00,&00,&00,&00,&00 ; &2379  .....L......
    EQUB &48,&FF,&FF,&02,&00,&00,&04,&01,&14,&04,&34,&32 ; &2385  H.........42
    EQUB &00,&00,&00,&05,&06,&0A,&05,&3A,&0A,&05,&64,&14 ; &2391  .......:..d.
    EQUB &01,&08,&08,&01,&3C,&08,&01,&66,&12,&05,&0A,&20 ; &239D  ....<..f... 
    EQUB &00,&00,&00,&05,&68,&10,&01,&0C,&1E,&00,&00,&00 ; &23A9  ....h.......
    EQUB &01,&6A,&0E,&05,&0E,&1C,&00,&00,&00,&05,&6C,&0C ; &23B5  .j........l.
    EQUB &01,&10,&1A,&00,&00,&00,&01,&6E,&0A,&04,&0E,&20 ; &23C1  .......n... 
    EQUB &00,&00,&00,&05,&70,&08,&00,&00,&00,&00,&00,&00 ; &23CD  ....p.......
    EQUB &01,&72,&06,&00,&00,&00,&00,&00,&00,&02,&56,&1D ; &23D9  .r........V.
    EQUB &04,&00,&32,&00,&00,&00,&00,&00,&00,&05,&04,&0E ; &23E5  ..2.........
    EQUB &05,&38,&0E,&00,&00,&00,&01,&06,&0C,&01,&3A,&0C ; &23F1  .8........:.
    EQUB &00,&00,&00,&05,&08,&0A,&05,&3C,&0A,&00,&00,&00 ; &23FD  .......<....
    EQUB &01,&0A,&08,&01,&3E,&08,&00,&00,&00,&04,&00,&15 ; &2409  ....>.......
    EQUB &04,&36,&31,&00,&00,&00,&10,&50,&80,&03,&01,&02 ; &2415  .61....P....
    EQUB &04,&00,&4C,&00,&00,&00,&00,&00,&00,&05,&00,&16 ; &2421  ..L.........
    EQUB &05,&62,&16,&00,&00,&00,&01,&04,&14,&01,&64,&14 ; &242D  .b........d.
    EQUB &00,&00,&00,&05,&06,&12,&05,&66,&12,&00,&00,&00 ; &2439  .......f....
    EQUB &01,&08,&10,&01,&68,&10,&00,&00,&00,&05,&0A,&0E ; &2445  ....h.......
    EQUB &05,&6A,&0E,&00,&00,&00,&01,&0C,&0C,&01,&6C,&0C ; &2451  .j........l.
    EQUB &00,&00,&00,&05,&0E,&0A,&05,&6E,&0A,&00,&00,&00 ; &245D  .......n....
    EQUB &01,&10,&08,&01,&70,&08,&00,&00,&00,&03,&04,&1A ; &2469  ....p.......
    EQUB &02,&58,&1A,&00,&00,&00,&04,&30,&1C,&00,&00,&00 ; &2475  .X.....0....
    EQUB &00,&00,&00,&05,&34,&14,&00,&00,&00,&00,&00,&00 ; &2481  ....4.......
    EQUB &01,&36,&12,&00,&00,&00,&00,&00,&00,&05,&38,&10 ; &248D  .6........8.
    EQUB &00,&00,&00,&00,&00,&00,&01,&3A,&0E,&00,&00,&00 ; &2499  .......:....
    EQUB &00,&00,&00,&04,&00,&4C,&00,&00,&00,&00,&00,&00 ; &24A5  .....L......
    EQUB &10,&38,&80,&04,&02,&01                         ; &24B1  .8....
.L24B7
    LDA #&3A                     ; &24B7
    STA work_y                   ; &24B9
    LDA stage1_object_x          ; &24BB
    CMP #&10                     ; &24BD
    BCS L24D2                    ; &24BF
    LDA #&08                     ; &24C1
    STA work_x                   ; &24C3
    LDA stage1_object_x          ; &24C5
    EOR #&0F                     ; &24C7
    SEC                          ; &24C9
    ADC #&00                     ; &24CA
    JSR L2506                    ; &24CC
    JMP L24F7                    ; &24CF
.L24D2
    CMP #&90                     ; &24D2
    BCS L24EA                    ; &24D4
    SEC                          ; &24D6
    SBC #&08                     ; &24D7
    TAX                          ; &24D9
    CLC                          ; &24DA
    ADC #&10                     ; &24DB
    STA work_x                   ; &24DD
    JSR clear_low_nibble_16_scanlines ; &24DF
    LDY #&3A                     ; &24E2
    JSR L2F5B                    ; &24E4
    JMP L24F7                    ; &24E7
.L24EA
    CMP #&A0                     ; &24EA
    BCS L24F7                    ; &24EC
    SBC #&8F                     ; &24EE
    LDX #&88                     ; &24F0
    STX work_x                   ; &24F2
    JSR L2506                    ; &24F4
.L24F7
    DEC stage1_object_x          ; &24F7
    DEC stage1_object_x          ; &24F9
    LDA stage1_object_x          ; &24FB
    CMP #&FA                     ; &24FD
    BCC L2505                    ; &24FF
    LDA #&B4                     ; &2501
    STA stage1_object_x          ; &2503
.L2505
    RTS                          ; &2505
.L2506
    PHA                          ; &2506
    JSR calculate_screen_address ; &2507
    LDA #<L2516                  ; &250A
    STA scratch_ptr              ; &250C
    LDA #>L2516                  ; &250E
    STA scratch_ptr+1            ; &2510
    PLA                          ; &2512
    JMP L25A0                    ; &2513

; Graphics data.
.L2516
    EQUB &0A,&0A,&0A,&05,&00,&00,&00,&00,&00,&00,&00,&00 ; &2516  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&05,&0A,&03,&0B,&0A ; &2522  ............
    EQUB &0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&00 ; &252E  ............
    EQUB &00,&00,&02,&03,&01,&00,&00,&00,&01,&01,&00,&01 ; &253A  ............
    EQUB &02,&02,&01,&06,&03,&01,&00,&03,&03,&01,&01,&03 ; &2546  ............
    EQUB &02,&02,&03,&02,&00,&00,&03,&06,&03,&09,&02,&03 ; &2552  ............
    EQUB &03,&03,&03,&01,&00,&00,&01,&00,&02,&02,&00,&02 ; &255E  ............
    EQUB &02,&00,&00,&03,&03,&00,&00,&02,&03,&03,&02,&03 ; &256A  ............
    EQUB &00,&00,&00,&00,&00,&01,&03,&02,&00,&00,&00,&00 ; &2576  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &2582  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &258E  ........
.L2596
    LDA #<L16A5                  ; &2596
    STA scratch_ptr              ; &2598
    LDA #>L16A5                  ; &259A
    STA scratch_ptr+1            ; &259C
    LDA stage2_effect_offset     ; &259E
.L25A0
    STA scratch_b                ; &25A0
    JSR L25A5                    ; &25A2
.L25A5
    JSR L25A8                    ; &25A5
.L25A8
    JSR L25AB                    ; &25A8
.L25AB
    LDX #&00                     ; &25AB
    LDY #&00                     ; &25AD
.L25AF
    CPX scratch_b                ; &25AF
    BCC L25BD                    ; &25B1
    LDA (scratch_ptr),Y          ; &25B3
    INC scratch_ptr              ; &25B5
    BNE L25BE                    ; &25B7
    INC scratch_ptr+1            ; &25B9
    BNE L25BE                    ; &25BB
.L25BD
    TYA                          ; &25BD
.L25BE
    STA scratch_a                ; &25BE
    LDA (screen_ptr),Y           ; &25C0
    AND #&F0                     ; &25C2
    ORA scratch_a                ; &25C4
    STA (screen_ptr),Y           ; &25C6
    INX                          ; &25C8
    JSR advance_screen_scanline  ; &25C9
    CPX #&10                     ; &25CC
    BCC L25AF                    ; &25CE
    CLC                          ; &25D0
    LDA scratch_b                ; &25D1
    ADC scratch_ptr              ; &25D3
    STA scratch_ptr              ; &25D5
    BCC L25DB                    ; &25D7
    INC scratch_ptr+1            ; &25D9
.L25DB
    JSR next_screen_column_after_16_scanlines ; &25DB
.L25DE
    RTS                          ; &25DE
.L25DF
    JSR calculate_screen_address ; &25DF
    JSR L2596                    ; &25E2
    LDA stage2_effect_direction  ; &25E5
    CLC                          ; &25E7
    ADC stage2_effect_offset     ; &25E8
    STA stage2_effect_offset     ; &25EA
    BEQ L25F7                    ; &25EC
    CMP #&0F                     ; &25EE
    BNE L25DE                    ; &25F0
    LDA #&FF                     ; &25F2
    STA stage2_effect_direction  ; &25F4
    RTS                          ; &25F6
.L25F7
    LDA #&01                     ; &25F7
    STA stage2_effect_direction  ; &25F9
    RTS                          ; &25FB
.clear_low_nibble_16_scanlines
    TXA                          ; &25FC
    PHA                          ; &25FD
    JSR calculate_screen_address ; &25FE
    LDX #&10                     ; &2601
    LDY #&00                     ; &2603
.L2605
    LDA (screen_ptr),Y           ; &2605
    AND #&F0                     ; &2607
    STA (screen_ptr),Y           ; &2609
    JSR advance_screen_scanline  ; &260B
    DEX                          ; &260E
    BNE L2605                    ; &260F
    PLA                          ; &2611
    TAX                          ; &2612
    RTS                          ; &2613
; Clear eight byte-columns on each of two scanlines, preserving X.
.clear_low_nibble_two_scanlines
    TXA                          ; &2614
    PHA                          ; &2615
    JSR L261C                    ; &2616
    PLA                          ; &2619
    TAX                          ; &261A
    RTS                          ; &261B
.L261C
    JSR calculate_screen_address ; &261C
    JSR L2622                    ; &261F
.L2622
    LDX #&08                     ; &2622
    LDY #&00                     ; &2624
.L2626
    LDA (screen_ptr),Y           ; &2626
    AND #&F0                     ; &2628
    STA (screen_ptr),Y           ; &262A
    CLC                          ; &262C
    LDA screen_ptr               ; &262D
    ADC #&08                     ; &262F
    STA screen_ptr               ; &2631
    BCC L2637                    ; &2633
    INC screen_ptr+1             ; &2635
.L2637
    DEX                          ; &2637
    BNE L2626                    ; &2638
    LDA screen_ptr               ; &263A
    SEC                          ; &263C
    SBC #&40                     ; &263D
    STA screen_ptr               ; &263F
    BCS advance_screen_scanline  ; &2641
    DEC screen_ptr+1             ; &2643
.advance_screen_scanline
    INC screen_ptr               ; &2645
    BNE L264B                    ; &2647
    INC screen_ptr+1             ; &2649
.L264B
    LDA #&07                     ; &264B
    BIT screen_ptr               ; &264D
    BNE L265E                    ; &264F
    CLC                          ; &2651
    LDA screen_ptr               ; &2652
    ADC #&78                     ; &2654
    STA screen_ptr               ; &2656
    LDA screen_ptr+1             ; &2658
    ADC #&02                     ; &265A
    STA screen_ptr+1             ; &265C
.L265E
    RTS                          ; &265E
.L265F
    LDA #&00                     ; &265F
    STA player_background_pixels ; &2661
    JSR calculate_screen_address ; &2663
    JSR L2669                    ; &2666
.L2669
    JSR L266C                    ; &2669
.L266C
    LDX #&10                     ; &266C
    LDY #&00                     ; &266E
.L2670
    LDA (screen_ptr),Y           ; &2670
    PHA                          ; &2672
    ORA (scratch_ptr),Y          ; &2673
    STA (screen_ptr),Y           ; &2675
    PLA                          ; &2677
    ORA player_background_pixels ; &2678
    STA player_background_pixels ; &267A
    INC scratch_ptr              ; &267C
    BNE L2682                    ; &267E
    INC scratch_ptr+1            ; &2680
.L2682
    JSR advance_screen_scanline  ; &2682
    DEX                          ; &2685
    BNE L2670                    ; &2686
    JSR next_screen_column_after_16_scanlines ; &2688
    LDA #&F0                     ; &268B
    AND player_background_pixels ; &268D
    STA player_background_pixels ; &268F
    RTS                          ; &2691
.set_game_palette
    LDX #&0F                     ; &2692
.L2694
    LDA L1725,X                  ; &2694
    STA video_ula_palette        ; &2697
    DEX                          ; &269A
    BPL L2694                    ; &269B
    RTS                          ; &269D
.L269E
    PHA                          ; &269E
    PHA                          ; &269F
    JSR calculate_screen_address ; &26A0
    LDX #&10                     ; &26A3
    LDY #&00                     ; &26A5
    PLA                          ; &26A7
    CMP #&02                     ; &26A8
    BNE L26AE                    ; &26AA
    LDY #&20                     ; &26AC
.L26AE
    LDA L1735,Y                  ; &26AE
    STA (screen_ptr),Y           ; &26B1
    INY                          ; &26B3
    DEX                          ; &26B4
    BNE L26AE                    ; &26B5
    LDA #&30                     ; &26B7
.L26B9
    LDX #&08                     ; &26B9
.L26BB
    STA (screen_ptr),Y           ; &26BB
    INY                          ; &26BD
    BNE L26C2                    ; &26BE
    INC screen_ptr+1             ; &26C0
.L26C2
    DEX                          ; &26C2
    BNE L26BB                    ; &26C3
    DEC stage_object_width       ; &26C5
    BNE L26B9                    ; &26C7
    PLA                          ; &26C9
    CMP #&03                     ; &26CA
    BNE L26D0                    ; &26CC
    LDX #&20                     ; &26CE
.L26D0
    LDA L1745,X                  ; &26D0
    STA (screen_ptr),Y           ; &26D3
    INY                          ; &26D5
    BNE L26DA                    ; &26D6
    INC screen_ptr+1             ; &26D8
.L26DA
    INX                          ; &26DA
    TXA                          ; &26DB
    AND #&10                     ; &26DC
    BEQ L26D0                    ; &26DE
    RTS                          ; &26E0
; Return the byte at scratch_ptr in A and advance the pointer.
.read_next_scratch_byte
    LDY #&00                     ; &26E1
    LDA (scratch_ptr),Y          ; &26E3
    INC scratch_ptr              ; &26E5
    BNE L26EB                    ; &26E7
    INC scratch_ptr+1            ; &26E9
.L26EB
    RTS                          ; &26EB
.process_stage_object
    STY work_y                   ; &26EC
    JSR read_next_scratch_byte   ; &26EE
    PHA                          ; &26F1
    JSR read_next_scratch_byte   ; &26F2
    STA work_x                   ; &26F5
    JSR read_next_scratch_byte   ; &26F7
    STA stage_object_width       ; &26FA
    PLA                          ; &26FC
    BEQ L272D                    ; &26FD
    CMP #&01                     ; &26FF
    BEQ L270C                    ; &2701
    CMP #&05                     ; &2703
    BEQ L272D                    ; &2705
    JSR L269E                    ; &2707
    BNE L272D                    ; &270A
.L270C
    LDX stage_object_count       ; &270C
    LDA work_x                   ; &270E
    STA &0580,X                  ; &2710
    LDA work_y                   ; &2713
    STA &0594,X                  ; &2715
    LDA stage_object_width       ; &2718
    STA &05A8,X                  ; &271A
    LDY #&01                     ; &271D
    LDA #&04                     ; &271F
    CMP current_stage            ; &2721
    BNE L2727                    ; &2723
    DEY                          ; &2725
    DEY                          ; &2726
.L2727
    TYA                          ; &2727
    STA &05BC,X                  ; &2728
    INC stage_object_count       ; &272B
.L272D
    RTS                          ; &272D
.L272E
    LDX #&0F                     ; &272E
.L2730
    TXA                          ; &2730
    JSR shift_a_left_four        ; &2731
    ORA #&07                     ; &2734
    STA video_ula_palette        ; &2736
    DEX                          ; &2739
    BPL L2730                    ; &273A
    JSR configure_display_and_clear_playfield ; &273C
    LDX #&4F                     ; &273F
    LDA #&00                     ; &2741
.L2743
    STA &0580,X                  ; &2743
    DEX                          ; &2746
    BPL L2743                    ; &2747
    STA stage_object_count       ; &2749
    RTS                          ; &274B
.L274C
    LDX #&03                     ; &274C
.L274E
    TXA                          ; &274E
    PHA                          ; &274F
    LDY stage_object_initial_y   ; &2750
    JSR process_stage_object     ; &2752
    PLA                          ; &2755
    TAX                          ; &2756
    DEX                          ; &2757
    BNE L274E                    ; &2758
    RTS                          ; &275A
.L275B
    STA work_y                   ; &275B
    LDA #&04                     ; &275D
    STA work_x                   ; &275F
    JSR calculate_screen_address ; &2761
.L2764
    LDY #&1F                     ; &2764
    JSR copy_bytes_to_screen     ; &2766
    LDA screen_ptr               ; &2769
    CLC                          ; &276B
    ADC #&20                     ; &276C
    STA screen_ptr               ; &276E
    BCC L2774                    ; &2770
    INC screen_ptr+1             ; &2772
.L2774
    DEX                          ; &2774
    BNE L2764                    ; &2775
    RTS                          ; &2777
.copy_16_bytes_to_screen
    LDY #&0F                     ; &2778
; Copy Y+1 bytes (Y < &80) without advancing scratch_ptr or screen_ptr.
.copy_bytes_to_screen
    LDA (scratch_ptr),Y          ; &277A
    STA (screen_ptr),Y           ; &277C
    DEY                          ; &277E
    BPL copy_bytes_to_screen     ; &277F
    RTS                          ; &2781
.L2782
    LDX #&05                     ; &2782
    LDY #&40                     ; &2784
.L2786
    LDA #<L1775                  ; &2786
    STA scratch_ptr              ; &2788
    LDA #>L1775                  ; &278A
    STA scratch_ptr+1            ; &278C
    TXA                          ; &278E
    PHA                          ; &278F
    TYA                          ; &2790
    PHA                          ; &2791
    LDX #&13                     ; &2792
    JSR L275B                    ; &2794
    LDA #<L17B5                  ; &2797
    STA scratch_ptr              ; &2799
    LDA #>L17B5                  ; &279B
    STA scratch_ptr+1            ; &279D
    JSR copy_16_bytes_to_screen  ; &279F
    PLA                          ; &27A2
    SEC                          ; &27A3
    SBC #&08                     ; &27A4
    TAY                          ; &27A6
    PLA                          ; &27A7
    TAX                          ; &27A8
    DEX                          ; &27A9
    BNE L2786                    ; &27AA
    LDA #<L1795                  ; &27AC
    STA scratch_ptr              ; &27AE
    LDA #>L1795                  ; &27B0
    STA scratch_ptr+1            ; &27B2
    TYA                          ; &27B4
    LDX #&13                     ; &27B5
    JSR L275B                    ; &27B7
    LDA #<L17B5                  ; &27BA
    STA scratch_ptr              ; &27BC
    LDA #>L17B5                  ; &27BE
    STA scratch_ptr+1            ; &27C0
    JSR copy_16_bytes_to_screen  ; &27C2
    LDY #&0F                     ; &27C5
.L27C7
    LDA L17C5,Y                  ; &27C7
    STA &5670,Y                  ; &27CA
    LDA L17D5,Y                  ; &27CD
    STA &4790,Y                  ; &27D0
    DEY                          ; &27D3
    BPL L27C7                    ; &27D4
    RTS                          ; &27D6
.initialise_stage
    LDA #&0F                     ; &27D7
    LDX #&00                     ; &27D9
    STX countdown_bcd_0          ; &27DB
    STX countdown_bcd_2          ; &27DD
    LDY #&00                     ; &27DF
    JSR OSBYTE                   ; &27E1  &0F: flush all buffers
    JSR L3377                    ; &27E4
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
    LDA &28AE,Y                  ; &280D
    STA scratch_ptr              ; &2810
    LDA &28AF,Y                  ; &2812
    STA scratch_ptr+1            ; &2815
    JSR L272E                    ; &2817
    LDA #&C0                     ; &281A
    STA stage_object_initial_y   ; &281C
    LDA #&01                     ; &281E
    STA stage2_effect_direction  ; &2820
    LDA #&00                     ; &2822
    STA stage2_effect_offset     ; &2824
    LDX #&10                     ; &2826
.L2828
    TXA                          ; &2828
    PHA                          ; &2829
    JSR L274C                    ; &282A
    PLA                          ; &282D
    TAX                          ; &282E
    LDA stage_object_initial_y   ; &282F
    SEC                          ; &2831
    SBC #&08                     ; &2832
    STA stage_object_initial_y   ; &2834
    DEX                          ; &2836
    BNE L2828                    ; &2837
    LDA scratch_ptr              ; &2839
    PHA                          ; &283B
    LDA scratch_ptr+1            ; &283C
    PHA                          ; &283E
    LDA current_stage            ; &283F
    CMP #&04                     ; &2841
    BNE L284D                    ; &2843
    LDA #&30                     ; &2845
    JSR L2CD0                    ; &2847
    JMP L2850                    ; &284A
.L284D
    JSR L2782                    ; &284D
.L2850
    JSR L28B8                    ; &2850
    PLA                          ; &2853
    STA scratch_ptr+1            ; &2854
    PLA                          ; &2856
    STA scratch_ptr              ; &2857
    LDY #&07                     ; &2859
.L285B
    LDA (scratch_ptr),Y          ; &285B
    STA &05FB,Y                  ; &285D
    DEY                          ; &2860
    BPL L285B                    ; &2861
    LDA current_stage            ; &2863
    CMP #&04                     ; &2865
    BEQ L2872                    ; &2867
    JSR L2897                    ; &2869
    JSR L2897                    ; &286C
    JSR L2897                    ; &286F
.L2872
    LDX current_stage            ; &2872
    DEX                          ; &2874
    BNE L2877                    ; &2875
.L2877
    DEX                          ; &2877
    BNE L287A                    ; &2878
.L287A
    DEX                          ; &287A
    BNE L2880                    ; &287B
    JSR L3878                    ; &287D
.L2880
    DEX                          ; &2880
    BNE L2889                    ; &2881
    JSR L368A                    ; &2883
    JSR L3795                    ; &2886
.L2889
    JSR L3A9E                    ; &2889
    JSR L3B5C                    ; &288C
    JSR set_game_palette         ; &288F
    LDA #&00                     ; &2892
    JMP add_score_and_display    ; &2894
.L2897
    JSR read_next_scratch_byte   ; &2897
    CMP #&FF                     ; &289A
    BEQ L28A1                    ; &289C
    JMP L2941                    ; &289E
.L28A1
    RTS                          ; &28A1
.add_score_repeated
    STA scratch_a                ; &28A2
    STX scratch_b                ; &28A4
.L28A6
    LDA scratch_a                ; &28A6
    JSR add_score_and_display    ; &28A8
    DEC scratch_b                ; &28AB
    BNE L28A6                    ; &28AD
    RTS                          ; &28AF

; Pointers into game object/level data.
    EQUB &F5,&22,&8B,&23,&21,&24,&F5,&22                 ; &28B0  .".#!$."
.L28B8
    LDY #&7F                     ; &28B8
.L28BA
    LDA L17E5,Y                  ; &28BA
    STA &4290,Y                  ; &28BD
    LDA L1865,Y                  ; &28C0
    STA &43C0,Y                  ; &28C3
    DEY                          ; &28C6
    BPL L28BA                    ; &28C7
    RTS                          ; &28C9
.add_score_and_display
    SED                          ; &28CA
    ADC score_bcd_0              ; &28CB
    STA score_bcd_0              ; &28CD
    LDX #&00                     ; &28CF
.L28D1
    INX                          ; &28D1
    LDA #&00                     ; &28D2
    ADC score_bcd_0,X            ; &28D4
    STA score_bcd_0,X            ; &28D6
    BCS L28D1                    ; &28D8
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
.draw_bcd_byte
    PHA                          ; &28EF
    JSR draw_bcd_digit           ; &28F0
    PLA                          ; &28F3
    ASL A                        ; &28F4
    ASL A                        ; &28F5
    ASL A                        ; &28F6
    ASL A                        ; &28F7
.draw_bcd_digit
    AND #&F0                     ; &28F8
    TAX                          ; &28FA
    LDY #&00                     ; &28FB
.L28FD
    LDA L18E5,X                  ; &28FD
    STA (screen_ptr),Y           ; &2900
    INX                          ; &2902
    INY                          ; &2903
    CPY #&10                     ; &2904
    BCC L28FD                    ; &2906
    LDA #&18                     ; &2908
    CLC                          ; &290A
    ADC screen_ptr               ; &290B
    STA screen_ptr               ; &290D
    BCC L2913                    ; &290F
    INC screen_ptr+1             ; &2911
.L2913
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
.L2941
    STA work_x                   ; &2941
    LDA #&28                     ; &2943
    STA work_y                   ; &2945
    JSR calculate_screen_address ; &2947
    LDY #&3F                     ; &294A
.L294C
    LDA L1985,Y                  ; &294C
    STA (screen_ptr),Y           ; &294F
    DEY                          ; &2951
    BPL L294C                    ; &2952
    LDX #&03                     ; &2954
.L2956
    JSR advance_screen_character_row ; &2956
    LDY #&00                     ; &2959
.L295B
    LDA L17B5,Y                  ; &295B
    STA (screen_ptr),Y           ; &295E
    INY                          ; &2960
    CPY #&10                     ; &2961
    BCC L295B                    ; &2963
    LDA #&00                     ; &2965
.L2967
    STA (screen_ptr),Y           ; &2967
    INY                          ; &2969
    CPY #&40                     ; &296A
    BCC L2967                    ; &296C
    DEX                          ; &296E
    BNE L2956                    ; &296F
    RTS                          ; &2971
.read_controls
    LDA #&00                     ; &2972
    STA control_state            ; &2974
    LDX #&06                     ; &2976
.L2978
    TXA                          ; &2978
    PHA                          ; &2979
    LDA key_up,X                 ; &297A  X also selects other control keys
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
    BMI L2998                    ; &298B
    CPX #&04                     ; &298D
    BCS L2978                    ; &298F
    LDA control_selection        ; &2991
    BNE L2999                    ; &2993
    TXA                          ; &2995
    BPL L2978                    ; &2996
.L2998
    RTS                          ; &2998
.L2999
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
.handle_controls
    JSR read_controls            ; &29CA
    LDA #&81                     ; &29CD
    LDX key_pause                ; &29CF
    LDY #&FF                     ; &29D1
    JSR OSBYTE                   ; &29D3  &81: test a particular key
    CPX #&FF                     ; &29D6
    BNE L29E1                    ; &29D8
.L29DA
    JSR read_controls            ; &29DA
    LDA control_state            ; &29DD
    BEQ L29DA                    ; &29DF
.L29E1
    LDA #&10                     ; &29E1
    BIT control_state            ; &29E3
    BEQ L29F3                    ; &29E5
    LDA #&D2                     ; &29E7
    LDX #&00                     ; &29E9
    LDY #&00                     ; &29EB
    JSR OSBYTE                   ; &29ED  &D2: enable sound
    JMP L3377                    ; &29F0
.L29F3
    LDA #&20                     ; &29F3
    BIT control_state            ; &29F5
    BEQ L2A09                    ; &29F7
    LDA #&D2                     ; &29F9
    LDX #&01                     ; &29FB
    LDY #&00                     ; &29FD
    JSR OSBYTE                   ; &29FF  &D2: suppress sound
    LDA #&0F                     ; &2A02
    LDX #&00                     ; &2A04
    JSR OSBYTE                   ; &2A06  &0F: flush all buffers
.L2A09
    LDA #&40                     ; &2A09
    BIT control_state            ; &2A0B
    BEQ L2A1E                    ; &2A0D
    JSR restore_system_irq       ; &2A0F
    LDA #&7E                     ; &2A12
    LDX #&00                     ; &2A14
    LDY #&00                     ; &2A16
    JSR OSBYTE                   ; &2A18  &7E: acknowledge Escape
    JMP L0A06                    ; &2A1B
.L2A1E
    RTS                          ; &2A1E
.L2A1F
    JSR shift_a_left_four        ; &2A1F
    LDX #&00                     ; &2A22
    STX scratch_ptr+1            ; &2A24
    ASL A                        ; &2A26
    ROL scratch_ptr+1            ; &2A27
    ASL A                        ; &2A29
    ROL scratch_ptr+1            ; &2A2A
    STA scratch_ptr              ; &2A2C
    CLC                          ; &2A2E
    ADC #<L19C5                  ; &2A2F
    STA scratch_ptr              ; &2A31
    STA player_sprite_data       ; &2A33
    LDA scratch_ptr+1            ; &2A35
    ADC #>L19C5                  ; &2A37
    STA scratch_ptr+1            ; &2A39
    STA player_sprite_data+1     ; &2A3B
    LDA player_x                 ; &2A3D
    STA work_x                   ; &2A3F
    LDA player_y                 ; &2A41
    STA work_y                   ; &2A43
    JMP L265F                    ; &2A45
; X/Y specify the position; carry clear means Y contains a matching type.
.find_stage_object_at_position
    TXA                          ; &2A48
    CLC                          ; &2A49
    ADC #&04                     ; &2A4A
    STA scratch_a                ; &2A4C
    STY scratch_b                ; &2A4E
    LDA current_stage            ; &2A50
    ASL A                        ; &2A52
    TAY                          ; &2A53
    LDA &28AE,Y                  ; &2A54
    STA scratch_ptr              ; &2A57
    LDA &28AF,Y                  ; &2A59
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
.L2A70
    LDA (scratch_ptr),Y          ; &2A70
    STA &05E4,X                  ; &2A72
    INY                          ; &2A75
    INX                          ; &2A76
    CPX #&09                     ; &2A77
    BCC L2A70                    ; &2A79
    LDX #&00                     ; &2A7B
.L2A7D
    LDA &05E4,X                  ; &2A7D
    TAY                          ; &2A80
    BEQ L2AA0                    ; &2A81
    LDA &05E5,X                  ; &2A83
    CMP scratch_a                ; &2A86
    BCS L2AA0                    ; &2A88
    LDA #&04                     ; &2A8A
    CLC                          ; &2A8C
    ADC &05E6,X                  ; &2A8D
    ASL A                        ; &2A90
    ADC &05E5,X                  ; &2A91
    CMP scratch_a                ; &2A94
    BCC L2AA0                    ; &2A96
    CPY #&01                     ; &2A98
    BEQ L2A9E                    ; &2A9A
    CPY #&05                     ; &2A9C
.L2A9E
    CLC                          ; &2A9E
    RTS                          ; &2A9F
.L2AA0
    INX                          ; &2AA0
    INX                          ; &2AA1
    INX                          ; &2AA2
    CPX #&09                     ; &2AA3
    BCC L2A7D                    ; &2AA5
    RTS                          ; &2AA7
.update_player
    LDA player_x                 ; &2AA8
    STA previous_player_x        ; &2AAA
    LDA player_y                 ; &2AAC
    STA previous_player_y        ; &2AAE
    JSR get_player_environment   ; &2AB0
    STA player_environment_type  ; &2AB3
    LDY player_animation_offset  ; &2AB5
    CPY #&FF                     ; &2AB7
    BNE L2B30                    ; &2AB9
.L2ABB
    LDA player_y                 ; &2ABB
    CMP #&3C                     ; &2ABD
    BCS L2AC5                    ; &2ABF
    INC player_y                 ; &2AC1
    BNE L2AD4                    ; &2AC3
.L2AC5
    LDX #&07                     ; &2AC5
.L2AC7
    LDA control_state            ; &2AC7
    AND L2C30,X                  ; &2AC9
    CMP L2C30,X                  ; &2ACC
    BEQ L2AE4                    ; &2ACF
    DEX                          ; &2AD1
    BPL L2AC7                    ; &2AD2
.L2AD4
    JSR L2BA4                    ; &2AD4
    JSR check_sprite_collision   ; &2AD7
    LDA #&00                     ; &2ADA
    JMP L2A1F                    ; &2ADC
.L2ADF
    PLA                          ; &2ADF
    LDX #&01                     ; &2AE0
    BNE L2AC7                    ; &2AE2
.L2AE4
    LDA player_environment_type  ; &2AE4
    STA movement_start_environment ; &2AE6
    LDY L2B9C,X                  ; &2AE8
    BEQ L2B2B                    ; &2AEB
    TXA                          ; &2AED
    PHA                          ; &2AEE
    CPY #&01                     ; &2AEF
    BNE L2B0E                    ; &2AF1
    LDA player_environment_type  ; &2AF3
    CMP #&02                     ; &2AF5
    BEQ L2B29                    ; &2AF7
    LDA #&FB                     ; &2AF9
    JSR get_player_environment_at_y_offset ; &2AFB
    CMP #&02                     ; &2AFE
    BNE L2B29                    ; &2B00
    LDA frame_count              ; &2B02
    AND #&0F                     ; &2B04
    CMP #&0C                     ; &2B06
    BEQ L2B29                    ; &2B08
    PLA                          ; &2B0A
    JMP L2AD4                    ; &2B0B
.L2B0E
    LDA player_environment_type  ; &2B0E
    CMP #&02                     ; &2B10
    BEQ L2ADF                    ; &2B12
    LDA #&05                     ; &2B14
    JSR get_player_environment_at_y_offset ; &2B16
    CMP #&02                     ; &2B19
    BNE L2B29                    ; &2B1B
    LDA frame_count              ; &2B1D
    AND #&0F                     ; &2B1F
    CMP #&0C                     ; &2B21
    BEQ L2B29                    ; &2B23
    PLA                          ; &2B25
    JMP L2AD4                    ; &2B26
.L2B29
    PLA                          ; &2B29
    TAX                          ; &2B2A
.L2B2B
    LDY L2C38,X                  ; &2B2B
    STY player_animation_offset  ; &2B2E
.L2B30
    JSR L2B7D                    ; &2B30
    CMP #&FF                     ; &2B33
    BEQ L2ABB                    ; &2B35
    LDA L2C43,Y                  ; &2B37
    BPL L2B4C                    ; &2B3A
    LDA L2C42,Y                  ; &2B3C
    STA player_animation_offset  ; &2B3F
    CMP #&FF                     ; &2B41
    BNE L2B48                    ; &2B43
    JMP L2ABB                    ; &2B45
.L2B48
    TAY                          ; &2B48
    JMP L2B30                    ; &2B49
.L2B4C
    LDA L2C40,Y                  ; &2B4C
    CLC                          ; &2B4F
    ADC player_x                 ; &2B50
    STA player_x                 ; &2B52
    LDA L2C41,Y                  ; &2B54
    LDX player_environment_type  ; &2B57
    CPX #&02                     ; &2B59
    BNE L2B5E                    ; &2B5B
    ASL A                        ; &2B5D
.L2B5E
    CLC                          ; &2B5E
    ADC player_y                 ; &2B5F
    STA player_y                 ; &2B61
    LDA L2C42,Y                  ; &2B63
    JSR L2BBD                    ; &2B66
    JSR L2BA4                    ; &2B69
    JSR check_sprite_collision   ; &2B6C
    LDA player_animation_offset  ; &2B6F
    CLC                          ; &2B71
    ADC #&04                     ; &2B72
    STA player_animation_offset  ; &2B74
    TAY                          ; &2B76
    LDA L2C3F,Y                  ; &2B77
    JMP L2A1F                    ; &2B7A
.L2B7D
    LDA player_y                 ; &2B7D
    CMP #&28                     ; &2B7F
    BCC L2B97                    ; &2B81
    LDA movement_start_environment ; &2B83
    CMP #&02                     ; &2B85
    BNE L2B9B                    ; &2B87
    LDA player_environment_type  ; &2B89
    CMP #&03                     ; &2B8B
    BNE L2B9B                    ; &2B8D
    LDA player_y                 ; &2B8F
    AND #&F8                     ; &2B91
    ORA #&04                     ; &2B93
    STA player_y                 ; &2B95
.L2B97
    LDA #&FF                     ; &2B97
    STA player_animation_offset  ; &2B99
.L2B9B
    RTS                          ; &2B9B

; Lookup table.
.L2B9C
    EQUB &00,&00,&01,&02,&01,&01,&02,&02                 ; &2B9C  ........
.L2BA4
    JSR get_player_environment   ; &2BA4
    CMP #&02                     ; &2BA7
    BNE L2BAD                    ; &2BA9
    INC player_y                 ; &2BAB
.L2BAD
    RTS                          ; &2BAD
.get_player_environment
    LDA #&FD                     ; &2BAE
    JSR get_player_environment_at_y_offset ; &2BB0
    CMP #&02                     ; &2BB3
    BEQ L2BBC                    ; &2BB5
    LDA #&01                     ; &2BB7
    JSR get_player_environment_at_y_offset ; &2BB9
.L2BBC
    RTS                          ; &2BBC
.L2BBD
    CMP #&01                     ; &2BBD
    BNE L2BC4                    ; &2BBF
    JMP L339E                    ; &2BC1
.L2BC4
    CMP #&02                     ; &2BC4
    BNE L2BCB                    ; &2BC6
    JMP L33AD                    ; &2BC8
.L2BCB
    RTS                          ; &2BCB
.get_player_environment_at_y_offset
    LDX player_x                 ; &2BCC
    CLC                          ; &2BCE
    ADC player_y                 ; &2BCF
    TAY                          ; &2BD1
    JSR find_stage_object_at_position ; &2BD2
    LDA #&01                     ; &2BD5
    BCS L2BDC                    ; &2BD7
    LDA L2BDD,Y                  ; &2BD9
.L2BDC
    RTS                          ; &2BDC

; Lookup table.
.L2BDD
    EQUB &00,&02,&03,&03,&03,&02                         ; &2BDD  ......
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
    JSR L2BFD                    ; &2BFA
.L2BFD
    JSR L2C00                    ; &2BFD
.L2C00
    LDX #&10                     ; &2C00
    LDY #&00                     ; &2C02
.L2C04
    LDA (scratch_ptr),Y          ; &2C04
    BEQ L2C1A                    ; &2C06
    EOR (screen_ptr),Y           ; &2C08
    AND #&0F                     ; &2C0A
    CMP (scratch_ptr),Y          ; &2C0C
    BEQ L2C1A                    ; &2C0E
    ORA player_collision_mask    ; &2C10
    STA player_collision_mask    ; &2C12
    LDA (screen_ptr),Y           ; &2C14
    AND #&F0                     ; &2C16
    STA (screen_ptr),Y           ; &2C18
.L2C1A
    INC scratch_ptr              ; &2C1A
    BNE L2C20                    ; &2C1C
    INC scratch_ptr+1            ; &2C1E
.L2C20
    JSR advance_screen_scanline  ; &2C20
    DEX                          ; &2C23
    BNE L2C04                    ; &2C24
    JSR next_screen_column_after_16_scanlines ; &2C26
    LDA player_collision_mask    ; &2C29
    AND #&0F                     ; &2C2B
    STA player_collision_mask    ; &2C2D
    RTS                          ; &2C2F

; Lookup tables and game data.
.L2C30
    EQUB &08,&04,&01,&02,&09,&05,&0A,&06                 ; &2C30  ........
.L2C38
    EQUB &00,&14,&28,&3C,&50,&60,&70                     ; &2C38  ..(<P`p
.L2C3F
    EQUB &80                                             ; &2C3F  .
.L2C40
    EQUB &02                                             ; &2C40  .
.L2C41
    EQUB &00                                             ; &2C41  .
.L2C42
    EQUB &01                                             ; &2C42  .
.L2C43
    EQUB &09,&02,&00,&00,&0A,&02,&00,&02,&09,&02,&00,&00 ; &2C43  ............
    EQUB &0B,&00,&00,&FF,&FF,&FE,&00,&01,&0C,&FE,&00,&00 ; &2C4F  ............
    EQUB &0D,&FE,&00,&02,&0C,&FE,&00,&00,&0E,&00,&00,&FF ; &2C5B  ............
    EQUB &FF,&00,&FE,&01,&04,&00,&FE,&00,&05,&00,&FE,&02 ; &2C67  ............
    EQUB &04,&00,&FE,&00,&05,&00,&00,&FF,&FF,&00,&02,&01 ; &2C73  ............
    EQUB &04,&00,&02,&00,&05,&00,&02,&02,&04,&00,&02,&00 ; &2C7F  ............
    EQUB &05,&00,&00,&FF,&FF,&02,&FD,&01,&01,&02,&FE,&01 ; &2C8B  ............
    EQUB &02,&02,&FD,&00,&03,&00,&00,&FF,&FF,&FE,&FD,&01 ; &2C97  ............
    EQUB &06,&FE,&FE,&01,&07,&FE,&FD,&00,&08,&00,&00,&FF ; &2CA3  ............
    EQUB &FF,&02,&03,&01,&01,&02,&02,&01,&02,&02,&03,&00 ; &2CAF  ............
    EQUB &03,&00,&00,&FF,&FF,&FE,&03,&01,&06,&FE,&02,&01 ; &2CBB  ............
    EQUB &07,&FE,&03,&00,&08,&00,&00,&FF,&FF             ; &2CC7  .........
.L2CD0
    STA work_y                   ; &2CD0
    LDA #&00                     ; &2CD2
    STA work_x                   ; &2CD4
    JSR calculate_screen_address ; &2CD6
    JSR L2D30                    ; &2CD9
    JSR L2D30                    ; &2CDC
    JSR L2D64                    ; &2CDF
    JSR L2D3C                    ; &2CE2
    JSR L2D3C                    ; &2CE5
    JSR L2D64                    ; &2CE8
    JSR L2D30                    ; &2CEB
    JSR L2D30                    ; &2CEE
    LDA work_y                   ; &2CF1
    SEC                          ; &2CF3
    SBC #&18                     ; &2CF4
    STA work_y                   ; &2CF6
    LDA #&30                     ; &2CF8
    STA work_x                   ; &2CFA
    JSR calculate_screen_address ; &2CFC
    JSR L2D48                    ; &2CFF
    LDA #&60                     ; &2D02
    STA work_x                   ; &2D04
    JSR calculate_screen_address ; &2D06
    JMP L2D48                    ; &2D09
    EQUB &D0,&3A                                         ; &2D0C  .:
.copy_graphics_row_to_screen
    TYA                          ; &2D0E
    PHA                          ; &2D0F
.L2D10
    LDA (scratch_ptr),Y          ; &2D10
    STA (screen_ptr),Y           ; &2D12
    DEY                          ; &2D14
    BPL L2D10                    ; &2D15
    PLA                          ; &2D17
    SEC                          ; &2D18
    ADC scratch_ptr              ; &2D19
    STA scratch_ptr              ; &2D1B
    BCC L2D21                    ; &2D1D
    INC scratch_ptr+1            ; &2D1F
.L2D21
    RTS                          ; &2D21
.advance_screen_character_row
    LDA screen_ptr               ; &2D22
    CLC                          ; &2D24
    ADC #&80                     ; &2D25
    STA screen_ptr               ; &2D27
    LDA screen_ptr+1             ; &2D29
    ADC #&02                     ; &2D2B
    STA screen_ptr+1             ; &2D2D
    RTS                          ; &2D2F
.L2D30
    LDA #<L1F05                  ; &2D30
    STA scratch_ptr              ; &2D32
    LDA #>L1F05                  ; &2D34
    STA scratch_ptr+1            ; &2D36
    LDY #&5F                     ; &2D38
    BNE L2D52                    ; &2D3A
.L2D3C
    LDA #<L1D85                  ; &2D3C
    STA scratch_ptr              ; &2D3E
    LDA #>L1D85                  ; &2D40
    STA scratch_ptr+1            ; &2D42
    LDY #&3F                     ; &2D44
    BNE L2D52                    ; &2D46
.L2D48
    LDA #<L1E45                  ; &2D48
    STA scratch_ptr              ; &2D4A
    LDA #>L1E45                  ; &2D4C
    STA scratch_ptr+1            ; &2D4E
    LDY #&3F                     ; &2D50
.L2D52
    TYA                          ; &2D52
    PHA                          ; &2D53
    LDX #&03                     ; &2D54
.L2D56
    PLA                          ; &2D56
    TAY                          ; &2D57
    PHA                          ; &2D58
    JSR copy_graphics_row_to_screen ; &2D59
    JSR advance_screen_character_row ; &2D5C
    DEX                          ; &2D5F
    BNE L2D56                    ; &2D60
    BEQ L2D7C                    ; &2D62
.L2D64
    LDX #&03                     ; &2D64
    LDA #&3F                     ; &2D66
    PHA                          ; &2D68
.L2D69
    LDA #<L2025                  ; &2D69
    STA scratch_ptr              ; &2D6B
    LDA #>L2025                  ; &2D6D
    STA scratch_ptr+1            ; &2D6F
    LDY #&3F                     ; &2D71
    JSR copy_graphics_row_to_screen ; &2D73
    JSR advance_screen_character_row ; &2D76
    DEX                          ; &2D79
    BNE L2D69                    ; &2D7A
.L2D7C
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
.L2D90
    EQUB &0A,&0A,&0A,&05,&00,&00,&00,&00,&00,&00,&00,&05 ; &2D90  ............
    EQUB &0A,&0A,&0A,&0A,&0A,&0B,&0B,&00,&01,&01,&00,&00 ; &2D9C  ............
    EQUB &00,&00,&00,&03,&09,&03,&06,&01,&00,&01,&01,&02 ; &2DA8  ............
    EQUB &09,&03,&03,&01,&00,&00,&00,&00,&00,&00,&03,&03 ; &2DB4  ............
    EQUB &00,&03,&00,&00,&01,&03,&03,&03,&00,&00,&02,&02 ; &2DC0  ............
    EQUB &02,&03,&03,&03,&00,&00,&00,&00,&00,&00,&00,&00 ; &2DCC  ............
    EQUB &02,&03,&0B,&0A,&0A,&0A,&0A,&0A,&00,&00,&03,&01 ; &2DD8  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&03,&03,&00,&00,&00 ; &2DE4  ............
    EQUB &01,&01,&03,&02,&00,&00,&01,&01,&02,&00,&01,&01 ; &2DF0  ............
    EQUB &03,&02,&02,&02,&03,&02,&02,&00,&00,&00,&01,&01 ; &2DFC  ............
    EQUB &03,&01,&03,&02,&02,&02,&02,&02,&00,&01,&01,&02 ; &2E08  ............
    EQUB &09,&03,&03,&01,&00,&00,&00,&00,&00,&00,&03,&03 ; &2E14  ............
    EQUB &00,&00,&00,&00,&01,&03,&03,&03,&01,&01,&02,&02 ; &2E20  ............
    EQUB &02,&03,&03,&03,&01,&01,&03,&02,&00,&00,&00,&00 ; &2E2C  ............
    EQUB &02,&00,&01,&01,&03,&03,&01,&01,&03,&02,&02,&00 ; &2E38  ............
    EQUB &01,&01,&03,&03,&03,&01,&03,&02,&02,&02,&00,&00 ; &2E44  ............
    EQUB &00,&00,&01,&01,&01,&03,&03,&03,&00,&03,&00,&00 ; &2E50  ............
    EQUB &02,&03,&03,&03,&00,&00,&00,&00,&00,&00,&03,&03 ; &2E5C  ............
    EQUB &00,&02,&02,&01,&06,&03,&03,&02,&00,&00,&00,&03 ; &2E68  ............
    EQUB &06,&03,&09,&02,&05,&07,&07,&00,&02,&02,&00,&00 ; &2E74  ............
    EQUB &00,&00,&00,&0A,&05,&05,&05,&05,&05,&05,&05,&0A ; &2E80  ............
    EQUB &00,&00,&00,&00,&03,&02,&03,&01,&01,&01,&01,&01 ; &2E8C  ............
    EQUB &03,&01,&01,&00,&00,&00,&02,&02,&01,&00,&02,&02 ; &2E98  ............
    EQUB &03,&01,&01,&01,&02,&02,&03,&01,&00,&00,&02,&02 ; &2EA4  ............
    EQUB &00,&00,&00,&03,&03,&00,&00,&00,&00,&00,&03,&02 ; &2EB0  ............
    EQUB &00,&00,&00,&00,&01,&03,&07,&05,&05,&05,&05,&05 ; &2EBC  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&03,&02,&03,&01 ; &2EC8  ............
    EQUB &01,&01,&00,&00,&03,&01,&01,&00,&02,&02,&03,&03 ; &2ED4  ............
    EQUB &01,&00,&02,&02,&03,&03,&02,&02,&02,&02,&03,&01 ; &2EE0  ............
    EQUB &00,&00,&00,&00,&02,&02,&01,&01,&01,&03,&03,&03 ; &2EEC  ............
    EQUB &00,&00,&00,&00,&02,&03,&03,&03,&00,&00,&00,&00 ; &2EF8  ............
    EQUB &00,&00,&03,&03,&00,&02,&02,&01,&06,&03,&03,&02 ; &2F04  ............
; Draw the tile selected by A as four columns of eight scanlines.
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
    ADC #<L2D90                  ; &2F1C
    STA scratch_ptr              ; &2F1E
    LDA #>L2D90                  ; &2F20
    ADC scratch_b                ; &2F22
    STA scratch_ptr+1            ; &2F24
    JSR L2F29                    ; &2F26
.L2F29
    JSR L2F2C                    ; &2F29
.L2F2C
    LDY #&00                     ; &2F2C
.L2F2E
    LDA (screen_ptr,X)           ; &2F2E
    AND #&F0                     ; &2F30
    ORA (scratch_ptr),Y          ; &2F32
    STA (screen_ptr,X)           ; &2F34
    JSR advance_screen_scanline  ; &2F36
    INY                          ; &2F39
    CPY #&08                     ; &2F3A
    BCC L2F2E                    ; &2F3C
    JSR next_screen_column_after_8_scanlines ; &2F3E
    LDA scratch_ptr              ; &2F41
    CLC                          ; &2F43
    ADC #&08                     ; &2F44
    STA scratch_ptr              ; &2F46
    BCC L2F4C                    ; &2F48
    INC scratch_ptr+1            ; &2F4A
.L2F4C
    RTS                          ; &2F4C
.L2F4D
    LDA screen_ptr               ; &2F4D
    CLC                          ; &2F4F
    ADC #&40                     ; &2F50
    STA screen_ptr               ; &2F52
    LDA screen_ptr+1             ; &2F54
    ADC #&02                     ; &2F56
    STA screen_ptr+1             ; &2F58
    RTS                          ; &2F5A
.L2F5B
    STX work_x                   ; &2F5B
    STY work_y                   ; &2F5D
    JSR calculate_screen_address ; &2F5F
    LDA #&00                     ; &2F62
    JSR draw_stage_graphic_tile  ; &2F64
    LDX stage_animation_phase    ; &2F67
    LDA L2FA3,X                  ; &2F69
    JSR draw_stage_graphic_tile  ; &2F6C
    JSR L2F4D                    ; &2F6F
    LDA #&02                     ; &2F72
    JSR draw_stage_graphic_tile  ; &2F74
    LDX stage_animation_phase    ; &2F77
    LDA L2FA7,X                  ; &2F79
    JMP draw_stage_graphic_tile  ; &2F7C
.L2F7F
    STX work_x                   ; &2F7F
    STY work_y                   ; &2F81
    JSR calculate_screen_address ; &2F83
    LDX stage_animation_phase    ; &2F86
    LDA L2FAB,X                  ; &2F88
    JSR draw_stage_graphic_tile  ; &2F8B
    LDA #&07                     ; &2F8E
    JSR draw_stage_graphic_tile  ; &2F90
    JSR L2F4D                    ; &2F93
    LDX stage_animation_phase    ; &2F96
    LDA L2FAF,X                  ; &2F98
    JSR draw_stage_graphic_tile  ; &2F9B
    LDA #&09                     ; &2F9E
    JMP draw_stage_graphic_tile  ; &2FA0

; Graphics selection tables.
.L2FA3
    EQUB &01,&01,&04,&04                                 ; &2FA3  ....
.L2FA7
    EQUB &03,&05,&03,&05                                 ; &2FA7  ....
.L2FAB
    EQUB &06,&06,&0B,&0B                                 ; &2FAB  ....
.L2FAF
    EQUB &08,&0A,&08,&0A                                 ; &2FAF  ....
.read_script_bit
    PHA                          ; &2FB3
    TXA                          ; &2FB4
    PHA                          ; &2FB5
    ASL A                        ; &2FB6
    TAX                          ; &2FB7
    LDA object_script_bits_remaining,X ; &2FB8
    BNE L2FCA                    ; &2FBA
    LDA #&08                     ; &2FBC
    STA object_script_bits_remaining,X ; &2FBE
    LDA (object_script_pointer,X) ; &2FC0
    STA object_script_bit_buffer,X ; &2FC2
    INC object_script_pointer,X  ; &2FC4
    BNE L2FCA                    ; &2FC6
    INC object_script_pointer+1,X ; &2FC8
.L2FCA
    LDA #&00                     ; &2FCA
    ASL object_script_bit_buffer,X ; &2FCC
    DEC object_script_bits_remaining,X ; &2FCE
    PLA                          ; &2FD0
    TAX                          ; &2FD1
    PLA                          ; &2FD2
    ROL A                        ; &2FD3
    RTS                          ; &2FD4
.read_script_bits
    LDA #&00                     ; &2FD5
.L2FD7
    JSR read_script_bit          ; &2FD7
    DEY                          ; &2FDA
    BNE L2FD7                    ; &2FDB
    RTS                          ; &2FDD
.L2FDE
    LDA #&00                     ; &2FDE
    STA object_environment_flag  ; &2FE0
    LDA object_y,X               ; &2FE2
    BEQ L302F                    ; &2FE4
    TAY                          ; &2FE6
    DEY                          ; &2FE7
    DEY                          ; &2FE8
    DEY                          ; &2FE9
    TXA                          ; &2FEA
    PHA                          ; &2FEB
    LDA object_x,X               ; &2FEC
    TAX                          ; &2FEE
    JSR find_stage_object_at_position ; &2FEF
    CPY #&01                     ; &2FF2
    BEQ L2FFA                    ; &2FF4
    CPY #&05                     ; &2FF6
    BNE L2FFC                    ; &2FF8
.L2FFA
    INC object_environment_flag  ; &2FFA
.L2FFC
    PLA                          ; &2FFC
    TAX                          ; &2FFD
    LDA object_script_counter,X  ; &2FFE
    BNE L3018                    ; &3000
    LDA #&08                     ; &3002
    STA object_script_counter,X  ; &3004
    LDY #&03                     ; &3006
    JSR read_script_bits         ; &3008
    STA object_script_action,X   ; &300B
    CMP #&05                     ; &300D
    BCS L3018                    ; &300F
    LDY #&08                     ; &3011
    JSR read_script_bits         ; &3013
    STA object_script_counter,X  ; &3016
.L3018
    LDA object_script_action,X   ; &3018
    ASL A                        ; &301A
    TAY                          ; &301B
    LDA L3115,Y                  ; &301C
    STA dispatch_ptr             ; &301F
    LDA L3116,Y                  ; &3021
    STA dispatch_ptr+1           ; &3024
    TXA                          ; &3026
    PHA                          ; &3027
    JSR L3030                    ; &3028
    PLA                          ; &302B
    TAX                          ; &302C
    DEC object_script_counter,X  ; &302D
.L302F
    RTS                          ; &302F
.L3030
    JMP (dispatch_ptr)           ; &3030
    LDA object_x,X               ; &3033
    STA work_x                   ; &3035
    LDA object_y,X               ; &3037
    STA work_y                   ; &3039
    JSR clear_low_nibble_16_scanlines ; &303B
    LDA object_environment_flag  ; &303E
    BEQ L304B                    ; &3040
    LDA object_x,X               ; &3042
    STA work_x                   ; &3044
    JSR clear_low_nibble_two_scanlines ; &3046
    INC object_y,X               ; &3049
.L304B
    INC object_x,X               ; &304B
    INC object_x,X               ; &304D
    LDA object_x,X               ; &304F
    LDY object_y,X               ; &3051
    TAX                          ; &3053
    JMP L2F7F                    ; &3054
    LDA object_x,X               ; &3057
    CLC                          ; &3059
    ADC #&0E                     ; &305A
    STA work_x                   ; &305C
    LDA object_y,X               ; &305E
    STA work_y                   ; &3060
    JSR clear_low_nibble_16_scanlines ; &3062
    LDA object_environment_flag  ; &3065
    BEQ L3072                    ; &3067
    LDA object_x,X               ; &3069
    STA work_x                   ; &306B
    JSR clear_low_nibble_two_scanlines ; &306D
    INC object_y,X               ; &3070
.L3072
    DEC object_x,X               ; &3072
    DEC object_x,X               ; &3074
    LDA object_x,X               ; &3076
    LDY object_y,X               ; &3078
    TAX                          ; &307A
    JMP L2F5B                    ; &307B
    LDA object_environment_flag  ; &307E
    BEQ L308F                    ; &3080
    LDA object_x,X               ; &3082
    STA work_x                   ; &3084
    LDA object_y,X               ; &3086
    STA work_y                   ; &3088
    JSR clear_low_nibble_two_scanlines ; &308A
    INC object_y,X               ; &308D
.L308F
    LDA object_x,X               ; &308F
    STA work_x                   ; &3091
    LDA object_y,X               ; &3093
    STA work_y                   ; &3095
    JSR calculate_screen_address ; &3097
    LDA #<L2516                  ; &309A
    STA scratch_ptr              ; &309C
    LDA #>L2516                  ; &309E
    STA scratch_ptr+1            ; &30A0
    LDA #&00                     ; &30A2
    JMP L25A0                    ; &30A4
    LDA object_script_counter,X  ; &30A7
    CMP #&08                     ; &30A9
    BNE L30B6                    ; &30AB
    LDA frame_count              ; &30AD
    AND #&0F                     ; &30AF
    BEQ L30B6                    ; &30B1
    INC object_script_counter,X  ; &30B3
    RTS                          ; &30B5
.L30B6
    LDA object_x,X               ; &30B6
    STA work_x                   ; &30B8
    LDA object_y,X               ; &30BA
    STA work_y                   ; &30BC
    JSR clear_low_nibble_two_scanlines ; &30BE
    INC object_y,X               ; &30C1
    LDA object_x,X               ; &30C3
    STA work_x                   ; &30C5
    LDA object_y,X               ; &30C7
    STA work_y                   ; &30C9
    LDA #&00                     ; &30CB
    JMP L2506                    ; &30CD
.L30D0
    LDA object_script_counter,X  ; &30D0
    CMP #&01                     ; &30D2
    BNE L30ED                    ; &30D4
    TXA                          ; &30D6
    PHA                          ; &30D7
    LDX #&05                     ; &30D8
    LDA #&08                     ; &30DA
    LDY #&64                     ; &30DC
.L30DE
    CMP object_script_action,X   ; &30DE
    BNE L30E4                    ; &30E0
    STY object_script_counter,X  ; &30E2
.L30E4
    DEX                          ; &30E4
    BPL L30DE                    ; &30E5
    PLA                          ; &30E7
    TAX                          ; &30E8
    LDA #&01                     ; &30E9
    STA object_script_counter,X  ; &30EB
.L30ED
    RTS                          ; &30ED
    LDA object_script_counter,X  ; &30EE
    ASL A                        ; &30F0
    SEC                          ; &30F1
    SBC #&01                     ; &30F2
    EOR #&0F                     ; &30F4
    CLC                          ; &30F6
    ADC #&01                     ; &30F7
    STA scratch_a                ; &30F9
    LDA object_x,X               ; &30FB
    STA work_x                   ; &30FD
    LDA object_y,X               ; &30FF
    STA work_y                   ; &3101
    TXA                          ; &3103
    PHA                          ; &3104
    LDA scratch_a                ; &3105
    JSR L2506                    ; &3107
    PLA                          ; &310A
    TAX                          ; &310B
    LDA object_script_counter,X  ; &310C
    CMP #&01                     ; &310E
    BNE L30D0                    ; &3110
    JMP L31BB                    ; &3112

; Indirect dispatch table used by the JMP at &3030.
.dispatch_table
.L3115
    EQUB &33                                             ; &3115  3
.L3116
    EQUB &30,&57,&30,&7E,&30,&00,&00,&00,&00,&A7,&30,&B6 ; &3116  0W0~0.....0.
    EQUB &30,&EE,&30,&D0,&30                             ; &3122  0.0.0
.update_scripted_objects
    LDX #&05                     ; &3127
.L3129
    JSR L2FDE                    ; &3129
    DEX                          ; &312C
    BPL L3129                    ; &312D
    RTS                          ; &312F
; Speak the character in Y when sound and the speech processor are available.
.speak_character_if_enabled
    STY scratch_a                ; &3130
    LDA #&EB                     ; &3132
    LDY #&FF                     ; &3134
    LDX #&00                     ; &3136
    JSR OSBYTE                   ; &3138  &EB: read speech processor presence
    TXA                          ; &313B
    BEQ L3166                    ; &313C
    LDX #&07                     ; &313E
.L3140
    LDA L3155,X                  ; &3140
    STA speech_parameter_buffer,X ; &3143
    DEX                          ; &3146
    BPL L3140                    ; &3147
    LDY scratch_a                ; &3149
    STY speech_parameter_buffer+2 ; &314B
    LDX #<speech_parameter_buffer ; &314E
    LDY #>speech_parameter_buffer ; &3150
    JMP play_sound_if_enabled    ; &3152

; OSWORD parameter data.
.L3155
    EQUB &FF,&FF,&00,&00,&00,&00,&00,&00                 ; &3155  ........
; X and Y contain the caller's sound parameter block address.
.play_sound_if_enabled
    LDA sound_enabled            ; &315D
    BEQ L3166                    ; &315F
    LDA #&07                     ; &3161
    JMP OSWORD                   ; &3163  &07: queue a sound
.L3166
    RTS                          ; &3166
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
    ADC #<L31F5                  ; &3178
    STA scratch_ptr              ; &317A
    LDA #>L31F5                  ; &317C
    ADC #&00                     ; &317E
    STA scratch_ptr+1            ; &3180
    LDY #&00                     ; &3182
.L3184
    LDA (scratch_ptr),Y          ; &3184
    STA scratch_a                ; &3186
    CLC                          ; &3188
    ADC #<L31F5                  ; &3189
    STA &05ED,Y                  ; &318B
    INY                          ; &318E
    LDA (scratch_ptr),Y          ; &318F
    ORA scratch_a                ; &3191
    BNE L319D                    ; &3193
    STA &05ED,Y                  ; &3195
    STA &05EC,Y                  ; &3198
    BEQ L31A4                    ; &319B
.L319D
    LDA (scratch_ptr),Y          ; &319D
    ADC #>L31F5                  ; &319F
    STA &05ED,Y                  ; &31A1
.L31A4
    INY                          ; &31A4
    CPY #&0C                     ; &31A5
    BCC L3184                    ; &31A7
    LDX #&17                     ; &31A9
    LDA #&00                     ; &31AB
.L31AD
    STA object_script_bits_remaining,X ; &31AD  Also clears object_x and object_y
    DEX                          ; &31AF
    BPL L31AD                    ; &31B0
    LDX #&05                     ; &31B2
.L31B4
    JSR L31BB                    ; &31B4
    DEX                          ; &31B7
    BPL L31B4                    ; &31B8
    RTS                          ; &31BA
.L31BB
    TXA                          ; &31BB
    PHA                          ; &31BC
    ASL A                        ; &31BD
    TAX                          ; &31BE
    LDA &05ED,X                  ; &31BF
    STA object_script_pointer,X  ; &31C2
    LDA &05EE,X                  ; &31C4
    STA object_script_pointer+1,X ; &31C7
    ORA object_script_pointer,X  ; &31C9
    STA scratch_a                ; &31CB
    LDA #&00                     ; &31CD
    STA object_script_bits_remaining,X ; &31CF
    STA object_script_bit_buffer,X ; &31D1
    PLA                          ; &31D3
    TAX                          ; &31D4
    LDA scratch_a                ; &31D5
    BEQ L31F0                    ; &31D7
    LDY #&08                     ; &31D9
    JSR read_script_bits         ; &31DB
    STA object_x,X               ; &31DE
    LDY #&08                     ; &31E0
    JSR read_script_bits         ; &31E2
    STA object_y,X               ; &31E5
    LDY #&08                     ; &31E7
    STY object_script_action,X   ; &31E9
    LDA #&46                     ; &31EB
    STA object_script_counter,X  ; &31ED
    RTS                          ; &31EF
.L31F0
    LDA #&00                     ; &31F0
    STA object_y,X               ; &31F2
    RTS                          ; &31F4

; Sound and other game data.
.L31F5
    EQUB &C1,&00,&D5,&00,&C1,&00,&D5,&00,&00,&00,&00,&00 ; &31F5  ............
    EQUB &C1,&00,&D5,&00,&C1,&00,&D5,&00,&00,&00,&00,&00 ; &3201  ............
    EQUB &C1,&00,&D5,&00,&C1,&00,&D5,&00,&00,&00,&00,&00 ; &320D  ............
    EQUB &C1,&00,&D5,&00,&C1,&00,&D5,&00,&00,&00,&00,&00 ; &3219  ............
    EQUB &6A,&01,&6A,&01,&6A,&01,&6A,&01,&52,&01,&00,&00 ; &3225  j.j.j.j.R...
    EQUB &6A,&01,&03,&01,&6A,&01,&6A,&01,&52,&01,&00,&00 ; &3231  j...j.j.R...
    EQUB &EB,&00,&03,&01,&EB,&00,&03,&01,&52,&01,&00,&00 ; &323D  ........R...
    EQUB &EB,&00,&03,&01,&EB,&00,&03,&01,&52,&01,&00,&00 ; &3249  ........R...
    EQUB &38,&01,&38,&01,&1C,&01,&38,&01,&00,&00,&00,&00 ; &3255  8.8...8.....
    EQUB &1C,&01,&38,&01,&1C,&01,&38,&01,&00,&00,&00,&00 ; &3261  ..8...8.....
    EQUB &1C,&01,&38,&01,&1C,&01,&38,&01,&00,&00,&00,&00 ; &326D  ..8...8.....
    EQUB &1C,&01,&38,&01,&1C,&01,&38,&01,&00,&00,&00,&00 ; &3279  ..8...8.....
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3285  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3291  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &329D  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &32A9  ............
    EQUB &00,&08,&3C,&04,&75,&05,&10,&54,&14,&01,&50,&29 ; &32B5  ..<.u..T..P)
    EQUB &06,&01,&08,&50,&86,&20,&A0,&29,&B8,&08,&3C,&04 ; &32C1  ...P. .)..<.
    EQUB &75,&05,&10,&54,&14,&01,&90,&51,&07,&01,&68,&78 ; &32CD  u..T...Q..hx
    EQUB &86,&20,&A0,&14,&45,&37,&00,&08,&3C,&00,&F5,&07 ; &32D9  . ..E7..<...
    EQUB &90,&54,&1E,&01,&90,&78,&22,&C0,&3A,&A1,&42,&0A ; &32E5  .T...x".:.B.
    EQUB &82,&00,&61,&0F,&01,&FB,&80,&90,&3C,&24,&68,&2A ; &32F1  ..a.....<$h*
    EQUB &A0,&A2,&0A,&82,&80,&3A,&0F,&01,&18,&06,&D4,&28 ; &32FD  .....:.....(
    EQUB &41,&50,&40,&0C,&21,&E0,&2B,&70,&08,&3C,&04,&95 ; &3309  AP@.!.+p.<..
    EQUB &05,&10,&64,&18,&02,&10,&49,&12,&C4,&2A,&A0,&A2 ; &3315  ..d...I..*..
    EQUB &0C,&80,&80,&42,&12,&21,&40,&3D,&02,&80,&AD,&C0 ; &3321  ...B.!@=....
    EQUB &08,&3C,&04,&95,&05,&10,&64,&18,&02,&10,&48,&07 ; &332D  .<....d...H.
    EQUB &C0,&36,&A0,&C2,&0E,&80,&80,&4A,&12,&21,&48,&50 ; &3339  .6.....J.!HP
    EQUB &85,&6E,&08,&3C,&00,&F5,&0A,&10,&54,&1E,&01,&90 ; &3345  .n.<....T...
    EQUB &C8,&22,&C0,&3A,&A1,&E2,&0A,&85,&00,&61,&0F,&01 ; &3351  .".:.....a..
    EQUB &FB,&80,&08,&3C,&00,&F5,&11,&90,&54,&46,&01,&90 ; &335D  ...<....TF..
    EQUB &78,&22,&C0,&3A,&A1,&92,&0A,&82,&00,&61,&0F,&01 ; &3369  x".:.....a..
    EQUB &FB,&80                                         ; &3375  ..
.L3377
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
    EQUB &01,&00,&FD,&FF,&00,&00,&FF,&00                 ; &338E
.sound_block_3396
    EQUB &02,&00,&FD,&FF,&01,&00,&FF,&00                 ; &3396
.L339E
    LDX #<sound_block_33a5       ; &339E
    LDY #>sound_block_33a5       ; &33A0
    JMP play_sound_if_enabled    ; &33A2

; OSWORD sound parameter block.
.sound_block_33a5
    EQUB &00,&00,&F1,&FF,&05,&00,&01,&00                 ; &33A5  ........
.L33AD
    LDX #<sound_block_33b4       ; &33AD
    LDY #>sound_block_33b4       ; &33AF
    JMP play_sound_if_enabled    ; &33B1

; OSWORD sound and envelope parameter blocks.
.sound_block_33b4
    EQUB &00,&00,&F1,&FF,&06,&00,&01,&00                 ; &33B4
.envelope_33bc
    EQUB &01,&01,&00,&00,&00,&00,&00,&00,&7E,&F9,&3C,&FC ; &33BC
    EQUB &C8,&64                                         ; &33C8
.L33CA
    LDX #<envelope_33bc          ; &33CA
    LDY #>envelope_33bc          ; &33CC
    LDA #&08                     ; &33CE
    JMP OSWORD                   ; &33D0  &08: define a sound envelope
.L33D3
    LDX #<sound_block_33da       ; &33D3
    LDY #>sound_block_33da       ; &33D5
    JMP play_sound_if_enabled    ; &33D7

; Sound parameter block and unclassified game data.
.sound_block_33da
    EQUB &03,&00,&01,&00,&C8,&00,&01,&00                 ; &33DA
.L33E2
    EQUB &00,&00,&00,&00                                 ; &33E2
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &33E6  ............
    EQUB &00,&00,&00,&00,&01,&00,&00,&00,&01,&00,&00,&01 ; &33F2  ............
    EQUB &00,&01,&01,&06,&00,&00,&01,&03,&09,&06,&04,&06 ; &33FE  ............
    EQUB &0C,&06,&04,&0C,&06,&0C,&0C,&0C,&00,&00,&00,&00 ; &340A  ............
    EQUB &00,&02,&03,&02,&00,&02,&09,&00,&02,&00,&09,&03 ; &3416  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&01,&00,&00,&00 ; &3422  ............
    EQUB &01,&01,&03,&03,&00,&00,&00,&00,&01,&03,&01,&06 ; &342E  ............
    EQUB &09,&06,&01,&06,&09,&0C,&06,&09,&00,&00,&00,&00 ; &343A  ............
    EQUB &00,&00,&00,&02,&00,&02,&09,&02,&00,&02,&03,&03 ; &3446  ............
    EQUB &01,&00,&01,&00,&01,&06,&01,&00,&00,&00,&00,&01 ; &3452  ............
    EQUB &00,&01,&03,&03,&02,&09,&09,&06,&09,&08,&09,&04 ; &345E  ............
    EQUB &03,&01,&06,&06,&0C,&0C,&06,&0C,&00,&00,&00,&02 ; &346A  ............
    EQUB &00,&00,&00,&09,&02,&09,&02,&02,&02,&02,&0C,&06 ; &3476  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3482  ............
    EQUB &00,&00,&02,&09,&00,&00,&00,&00,&00,&00,&00,&00 ; &348E  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &349A  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &34A6  ............
    EQUB &00,&00,&02,&02,&09,&09,&04,&04,&00,&00,&00,&01 ; &34B2  ............
    EQUB &00,&01,&01,&06,&00,&00,&00,&00,&00,&00,&02,&03 ; &34BE  ............
    EQUB &0C,&06,&04,&0C,&06,&0C,&0C,&0C,&00,&00,&00,&01 ; &34CA  ............
    EQUB &01,&00,&00,&00,&00,&02,&09,&00,&02,&00,&09,&03 ; &34D6  ............
    EQUB &00,&00,&00,&00,&02,&09,&01,&04,&00,&00,&00,&00 ; &34E2  ............
    EQUB &01,&01,&03,&03,&00,&00,&00,&00,&00,&00,&02,&02 ; &34EE  ............
    EQUB &09,&0C,&06,&06,&09,&0C,&06,&09,&01,&01,&04,&00 ; &34FA  ............
    EQUB &00,&00,&00,&00,&00,&02,&09,&02,&00,&02,&03,&03 ; &3506  ............
    EQUB &00,&00,&02,&09,&09,&09,&04,&00,&00,&00,&00,&01 ; &3512  ............
    EQUB &00,&01,&03,&03,&00,&00,&00,&00,&00,&00,&02,&09 ; &351E  ............
    EQUB &0C,&06,&06,&06,&0C,&0C,&06,&0C,&00,&00,&00,&00 ; &352A  ............
    EQUB &00,&00,&00,&00,&02,&09,&03,&02,&02,&02,&0C,&06 ; &3536  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3542  ............
    EQUB &00,&00,&02,&09,&00,&00,&00,&00,&00,&00,&00,&00 ; &354E  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &355A  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3566  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&01 ; &3572  ............
    EQUB &00,&01,&01,&06,&00,&00,&00,&00,&00,&00,&00,&01 ; &357E  ............
    EQUB &01,&06,&06,&0C,&06,&0C,&0C,&0C,&00,&00,&00,&00 ; &358A  ............
    EQUB &00,&01,&06,&06,&0C,&08,&02,&00,&02,&00,&09,&03 ; &3596  ............
    EQUB &00,&00,&00,&00,&03,&02,&08,&00,&00,&00,&00,&00 ; &35A2  ............
    EQUB &01,&01,&03,&03,&00,&00,&00,&00,&00,&00,&01,&00 ; &35AE  ............
    EQUB &01,&06,&06,&06,&09,&0C,&06,&09,&00,&00,&00,&00 ; &35BA  ............
    EQUB &00,&01,&0C,&06,&08,&08,&09,&02,&00,&02,&03,&03 ; &35C6  ............
    EQUB &00,&00,&00,&00,&03,&08,&00,&02,&00,&00,&00,&01 ; &35D2  ............
    EQUB &01,&01,&03,&03,&00,&00,&00,&00,&00,&00,&00,&01 ; &35DE  ............
    EQUB &01,&06,&06,&06,&0C,&0C,&06,&0C,&00,&00,&00,&00 ; &35EA  ............
    EQUB &01,&03,&03,&0C,&08,&08,&02,&02,&02,&02,&0C,&06 ; &35F6  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3602  ............
    EQUB &00,&00,&02,&09,&00,&00,&00,&00,&00,&00,&00,&00 ; &360E  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00                 ; &361A  ........
.L3622
    LDY #&00                     ; &3622
    STY scratch_ptr+1            ; &3624
    ASL A                        ; &3626
    ROL scratch_ptr+1            ; &3627
    ASL A                        ; &3629
    ROL scratch_ptr+1            ; &362A
    STA scratch_ptr              ; &362C
    CLC                          ; &362E
    LDA scratch_ptr              ; &362F
    ADC #<L33E2                  ; &3631
    STA scratch_ptr              ; &3633
    LDA scratch_ptr+1            ; &3635
    ADC #>L33E2                  ; &3637
    STA scratch_ptr+1            ; &3639
    JMP calculate_screen_address ; &363B
.L363E
    STX work_x                   ; &363E
    LDX #&3C                     ; &3640
    STX work_y                   ; &3642
    CMP #&64                     ; &3644
    PHP                          ; &3646
    JSR L3622                    ; &3647
    PLP                          ; &364A
    JSR L3651                    ; &364B
    JSR L3651                    ; &364E
.L3651
    JSR L3654                    ; &3651
.L3654
    JSR L3657                    ; &3654
.L3657
    LDX #&10                     ; &3657
    LDY #&00                     ; &3659
.L365B
    LDA (screen_ptr),Y           ; &365B
    AND #&F0                     ; &365D
    BCS L3669                    ; &365F
    ORA (scratch_ptr),Y          ; &3661
    INC scratch_ptr              ; &3663
    BNE L3669                    ; &3665
    INC scratch_ptr+1            ; &3667
.L3669
    STA (screen_ptr),Y           ; &3669
    PHP                          ; &366B
    JSR advance_screen_scanline  ; &366C
    PLP                          ; &366F
    DEX                          ; &3670
    BNE L365B                    ; &3671
    PHP                          ; &3673
    JSR next_screen_column_after_16_scanlines ; &3674
    PLP                          ; &3677
    RTS                          ; &3678

; Lookup table.
.L3679
    EQUB &00,&30,&60,&30                                 ; &3679  .0`0
.L367D
    EQUB &0A,&3C,&64,&78,&2A,&46,&5A,&6E,&50,&37,&14,&28 ; &367D  .<dx*FZnP7.(
    EQUB &FF                                             ; &3689  .
.L368A
    LDA #&00                     ; &368A
    STA stage4_effect_x_index    ; &368C
    STA stage4_effect_ticks      ; &368E
.L3690
    INC stage4_effect_x_index    ; &3690
    LDX stage4_effect_x_index    ; &3692
    LDA L367D,X                  ; &3694
    CMP #&FF                     ; &3697
    BNE L36A2                    ; &3699
    LDA #&00                     ; &369B
    STA stage4_effect_x_index    ; &369D
    LDA L367D                    ; &369F
.L36A2
    STA stage4_effect_x          ; &36A2
.L36A4
    INC stage4_effect_ticks      ; &36A4
    LDA stage4_effect_ticks      ; &36A6
    CMP #&10                     ; &36A8
    BEQ L36BC                    ; &36AA
    BCS L36C3                    ; &36AC
    AND #&03                     ; &36AE
    TAX                          ; &36B0
    LDA L3679,X                  ; &36B1
    LDX stage4_effect_x          ; &36B4
    JSR L363E                    ; &36B6
    JMP L36C3                    ; &36B9
.L36BC
    LDA #&80                     ; &36BC
    LDX stage4_effect_x          ; &36BE
    JSR L363E                    ; &36C0
.L36C3
    LDA stage4_effect_ticks      ; &36C3
    CMP #&3C                     ; &36C5
    BCC L36CF                    ; &36C7
    LDA #&00                     ; &36C9
    STA stage4_effect_ticks      ; &36CB
    BEQ L3690                    ; &36CD
.L36CF
    RTS                          ; &36CF
.L36D0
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
.L36EC
    LDA (scratch_ptr),Y          ; &36EC
    TAX                          ; &36EE
    AND #&05                     ; &36EF
    BEQ L36F7                    ; &36F1
    TXA                          ; &36F3
    AND #&AF                     ; &36F4
    TAX                          ; &36F6
.L36F7
    TXA                          ; &36F7
    AND #&0A                     ; &36F8
    BEQ L3700                    ; &36FA
    TXA                          ; &36FC
    AND #&5F                     ; &36FD
    TAX                          ; &36FF
.L3700
    TXA                          ; &3700
    STA (scratch_ptr),Y          ; &3701
    INY                          ; &3703
    BNE L36EC                    ; &3704
    INC scratch_ptr+1            ; &3706
    BPL L36EC                    ; &3708
    LDX #&0F                     ; &370A
.L370C
    LDA L1495,X                  ; &370C
    STA video_ula_palette        ; &370F
    DEX                          ; &3712
    BPL L370C                    ; &3713
.L3715
    LDA player_x                 ; &3715
    STA previous_player_x        ; &3717
    LDA player_y                 ; &3719
    STA previous_player_y        ; &371B
    INC player_y                 ; &371D
    JSR check_sprite_collision   ; &371F
    LDA #&05                     ; &3722
    JSR L2A1F                    ; &3724
    LDX #&00                     ; &3727
    LDY #&14                     ; &3729
.L372B
    DEX                          ; &372B
    BNE L372B                    ; &372C
    DEY                          ; &372E
    BNE L372B                    ; &372F
    LDA player_y                 ; &3731
    CMP #&C8                     ; &3733
    BCC L3715                    ; &3735
    RTS                          ; &3737
.L3738
    JSR calculate_screen_address ; &3738
    JSR L373E                    ; &373B
.L373E
    JSR L3741                    ; &373E
.L3741
    JSR L3744                    ; &3741
.L3744
    LDX #&30                     ; &3744
    LDY #&00                     ; &3746
.L3748
    LDA (screen_ptr),Y           ; &3748
    AND #&F0                     ; &374A
    ORA (scratch_ptr),Y          ; &374C
    STA (screen_ptr),Y           ; &374E
    INC scratch_ptr              ; &3750
    BNE L3756                    ; &3752
    INC scratch_ptr+1            ; &3754
.L3756
    JSR advance_screen_scanline  ; &3756
    DEX                          ; &3759
    BNE L3748                    ; &375A
    SEC                          ; &375C
    LDA screen_ptr               ; &375D
    SBC #&F8                     ; &375F
    STA screen_ptr               ; &3761
    LDA screen_ptr+1             ; &3763
    SBC #&0E                     ; &3765
    STA screen_ptr+1             ; &3767
    RTS                          ; &3769
.L376A
    LDA stage4_object_x          ; &376A
    CMP #&4A                     ; &376C
    BCC L3782                    ; &376E
    DEC stage4_object_x          ; &3770
    LDA stage4_object_x          ; &3772
    LSR A                        ; &3774
    BCS L37A9                    ; &3775
    LDA #<L1195                  ; &3777
    STA scratch_ptr              ; &3779
    LDA #>L1195                  ; &377B
    STA scratch_ptr+1            ; &377D
    JMP L37AA                    ; &377F
.L3782
    LDA stage4_object_y          ; &3782
    CMP #&C8                     ; &3784
    BCS L3795                    ; &3786
    INC stage4_object_y          ; &3788
    LDA #<L1315                  ; &378A
    STA scratch_ptr              ; &378C
    LDA #>L1315                  ; &378E
    STA scratch_ptr+1            ; &3790
    JMP L37AA                    ; &3792
.L3795
    LDA #&C8                     ; &3795
    STA stage4_object_y          ; &3797
    LDA frame_count              ; &3799
    AND #&0F                     ; &379B
    CMP #&07                     ; &379D
    BNE L37A9                    ; &379F
    LDA #&90                     ; &37A1
    STA stage4_object_x          ; &37A3
    LDA #&1C                     ; &37A5
    STA stage4_object_y          ; &37A7
.L37A9
    RTS                          ; &37A9
.L37AA
    LDA stage4_object_x          ; &37AA
    STA work_x                   ; &37AC
    LDA stage4_object_y          ; &37AE
    STA work_y                   ; &37B0
    JMP L3738                    ; &37B2
.L37B5
    JSR L37BB                    ; &37B5
    JSR L37BB                    ; &37B8
.L37BB
    JSR L37BE                    ; &37BB
.L37BE
    JSR L37C1                    ; &37BE
.L37C1
    LDX #&10                     ; &37C1
    LDY #&00                     ; &37C3
.L37C5
    LDA (screen_ptr),Y           ; &37C5
    AND #&F0                     ; &37C7
    ORA (scratch_ptr),Y          ; &37C9
    STA (screen_ptr),Y           ; &37CB
    INC scratch_ptr              ; &37CD
    BNE L37D3                    ; &37CF
    INC scratch_ptr+1            ; &37D1
.L37D3
    JSR advance_screen_scanline  ; &37D3
    DEX                          ; &37D6
    BNE L37C5                    ; &37D7
    JSR next_screen_column_after_16_scanlines ; &37D9
    RTS                          ; &37DC
.L37DD
    LDA stage3_object_phase      ; &37DD
    LSR A                        ; &37DF
    LSR A                        ; &37E0
    AND #&03                     ; &37E1
    TAX                          ; &37E3
    LDA L3883,X                  ; &37E4
    PHA                          ; &37E7
    LDA stage3_object_x          ; &37E8
    STA work_x                   ; &37EA
    LDA #&34                     ; &37EC
    STA work_y                   ; &37EE
    JSR calculate_screen_address ; &37F0
    LDA #<L3887                  ; &37F3
    STA scratch_ptr              ; &37F5
    LDA #>L3887                  ; &37F7
    STA scratch_ptr+1            ; &37F9
    JSR L37B5                    ; &37FB
    PLA                          ; &37FE
    CLC                          ; &37FF
    ADC scratch_ptr              ; &3800
    STA scratch_ptr              ; &3802
    BCC L3808                    ; &3804
    INC scratch_ptr+1            ; &3806
.L3808
    LDA stage3_object_x          ; &3808
    STA work_x                   ; &380A
    LDA #&44                     ; &380C
    STA work_y                   ; &380E
    JSR calculate_screen_address ; &3810
    JSR L3819                    ; &3813
    JSR L3819                    ; &3816
.L3819
    JSR L381C                    ; &3819
.L381C
    JSR L381F                    ; &381C
.L381F
    LDX #&08                     ; &381F
    LDY #&00                     ; &3821
.L3823
    LDA (screen_ptr),Y           ; &3823
    AND #&F0                     ; &3825
    ORA (scratch_ptr),Y          ; &3827
    STA (screen_ptr),Y           ; &3829
    INC scratch_ptr              ; &382B
    BNE L3831                    ; &382D
    INC scratch_ptr+1            ; &382F
.L3831
    JSR advance_screen_scanline  ; &3831
    DEX                          ; &3834
    BNE L3823                    ; &3835
    JSR next_screen_column_after_8_scanlines ; &3837
    RTS                          ; &383A
.L383B
    LDA frame_count              ; &383B
    LSR A                        ; &383D
    BCC L3875                    ; &383E
    LDA player_y                 ; &3840
    CMP #&78                     ; &3842
    BCS L3875                    ; &3844
    SEC                          ; &3846
    LDA player_x                 ; &3847
    SBC stage3_object_x          ; &3849
    BCC L3863                    ; &384B
    CMP #&10                     ; &384D
    BCC L3875                    ; &384F
    LDA stage3_object_x          ; &3851
    STA work_x                   ; &3853
    LDA #&34                     ; &3855
    STA work_y                   ; &3857
    JSR L3A67                    ; &3859
    INC stage3_object_x          ; &385C
    INC stage3_object_phase      ; &385E
    JMP L37DD                    ; &3860
.L3863
    LDA stage3_object_x          ; &3863
    CLC                          ; &3865
    ADC #&16                     ; &3866
    STA work_x                   ; &3868
    LDA #&34                     ; &386A
    STA work_y                   ; &386C
    JSR L3A67                    ; &386E
    DEC stage3_object_x          ; &3871
    INC stage3_object_phase      ; &3873
.L3875
    JMP L37DD                    ; &3875
.L3878
    LDA #&01                     ; &3878
    STA stage3_object_phase      ; &387A
    LDA #&48                     ; &387C
    STA stage3_object_x          ; &387E
    JMP L37DD                    ; &3880

; Game data, including graphics; exact format not fully classified.
.L3883
    EQUB &00,&60,&C0,&60                                 ; &3883
.L3887
    EQUB &00,&00,&00,&00,&05,&0A,&0A,&0A                 ; &3887
    EQUB &0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&00,&00,&00,&00 ; &388F  ............
    EQUB &00,&0A,&05,&05,&05,&05,&05,&05,&05,&05,&05,&05 ; &389B  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&0F,&0F,&0F,&0F ; &38A7  ............
    EQUB &0F,&0F,&0A,&00,&00,&00,&00,&05,&0A,&0A,&0A,&0A ; &38B3  ............
    EQUB &0F,&0F,&0F,&0F,&0F,&05,&05,&05,&00,&05,&0F,&00 ; &38BF  ............
    EQUB &0C,&0C,&00,&00,&00,&0A,&0F,&0F,&0F,&0F,&0F,&0F ; &38CB  ............
    EQUB &0A,&0F,&0F,&00,&04,&04,&00,&00,&00,&00,&05,&05 ; &38D7  ............
    EQUB &05,&05,&0F,&0F,&00,&00,&0A,&05,&08,&08,&00,&00 ; &38E3  ............
    EQUB &05,&0F,&0F,&0F,&0F,&0F,&0F,&0F,&00,&00,&00,&00 ; &38EF  ............
    EQUB &0A,&0A,&0A,&0A,&0F,&0F,&0F,&0F,&0F,&05,&00,&00 ; &38FB  ............
    EQUB &00,&00,&00,&00,&00,&00,&05,&05,&0F,&0F,&0F,&0F ; &3907  ............
    EQUB &0F,&0F,&0F,&05,&00,&00,&00,&00,&05,&0A,&00,&00 ; &3913  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &391F  ............
    EQUB &00,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A,&0A ; &392B  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3937  ............
    EQUB &00,&00,&00,&00,&0F,&05,&05,&05,&0A,&0A,&00,&00 ; &3943  ............
    EQUB &0F,&0A,&0A,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &394F  ............
    EQUB &00,&00,&00,&05,&05,&05,&05,&05,&05,&05,&0A,&00 ; &395B  ............
    EQUB &0F,&0F,&0F,&0F,&00,&00,&05,&0A,&0F,&0F,&0F,&0F ; &3967  ............
    EQUB &0A,&0A,&00,&05,&0F,&0F,&0F,&0F,&05,&05,&0A,&00 ; &3973  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&05,&00,&00,&00 ; &397F  ............
    EQUB &00,&00,&00,&00,&0F,&0F,&0F,&05,&0A,&0A,&00,&00 ; &398B  ............
    EQUB &0A,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &3997  ............
    EQUB &00,&00,&00,&00,&0F,&05,&05,&05,&05,&05,&00,&00 ; &39A3  ............
    EQUB &0F,&0A,&0A,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &39AF  ............
    EQUB &00,&00,&00,&00,&05,&05,&05,&05,&05,&05,&05,&05 ; &39BB  ............
    EQUB &0F,&0F,&0F,&0F,&00,&00,&00,&00,&0F,&0F,&0F,&0F ; &39C7  ............
    EQUB &0A,&0A,&0A,&0A,&0F,&0F,&0F,&0F,&05,&05,&05,&05 ; &39D3  ............
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&05,&00,&00,&00 ; &39DF  ............
    EQUB &00,&00,&00,&00,&0F,&0F,&0F,&05,&05,&05,&00,&00 ; &39EB  ............
    EQUB &0A,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &39F7  ............
    EQUB &00,&00,&00,&00,&0F,&05,&05,&05,&00,&00,&00,&00 ; &3A03  ............
    EQUB &0F,&0A,&0A,&00,&0A,&0A,&00,&00,&00,&00,&00,&00 ; &3A0F  ............
    EQUB &00,&00,&00,&00,&05,&05,&05,&05,&05,&05,&00,&00 ; &3A1B  ............
    EQUB &0F,&0F,&0F,&0F,&00,&00,&0A,&05,&0F,&0F,&0F,&0F ; &3A27  ............
    EQUB &0A,&0A,&05,&00,&0F,&0F,&0F,&0F,&05,&05,&00,&0A ; &3A33  ............
    EQUB &00,&00,&00,&00,&00,&00,&0A,&05,&05,&00,&00,&00 ; &3A3F  ............
    EQUB &00,&00,&00,&00,&0F,&0F,&0F,&05,&00,&00,&00,&00 ; &3A4B  ............
    EQUB &0A,&00,&00,&00,&0A,&0A,&00,&00,&00,&00,&00,&00 ; &3A57  ............
    EQUB &00,&00,&00,&00                                 ; &3A63  ....
.L3A67
    JSR calculate_screen_address ; &3A67
    LDX #&18                     ; &3A6A
    LDY #&00                     ; &3A6C
.L3A6E
    LDA (screen_ptr),Y           ; &3A6E
    AND #&F0                     ; &3A70
    STA (screen_ptr),Y           ; &3A72
    JSR advance_screen_scanline  ; &3A74
    DEX                          ; &3A77
    BNE L3A6E                    ; &3A78
    RTS                          ; &3A7A
.L3A7B
    STX work_x                   ; &3A7B
    STY work_y                   ; &3A7D
    JSR shift_a_left_five        ; &3A7F
    TAX                          ; &3A82
    JSR calculate_screen_address ; &3A83
    LDY #&00                     ; &3A86
.L3A88
    LDA L10F5,X                  ; &3A88
    JSR shift_a_left_four        ; &3A8B
    AND (screen_ptr),Y           ; &3A8E
    ORA L10F5,X                  ; &3A90
    AND #&F0                     ; &3A93
    STA (screen_ptr),Y           ; &3A95
    INX                          ; &3A97
    INY                          ; &3A98
    CPY #&20                     ; &3A99
    BCC L3A88                    ; &3A9B
    RTS                          ; &3A9D
.L3A9E
    LDX current_stage            ; &3A9E
    DEX                          ; &3AA0
    TXA                          ; &3AA1
    ASL A                        ; &3AA2
    ASL A                        ; &3AA3
    ASL A                        ; &3AA4
    TAX                          ; &3AA5
    JSR L3AA9                    ; &3AA6
.L3AA9
    TXA                          ; &3AA9
    PHA                          ; &3AAA
    LDY L3AC3,X                  ; &3AAB
    BEQ L3ABC                    ; &3AAE
    LDA L3AC4,X                  ; &3AB0
    PHA                          ; &3AB3
    LDA L3AC2,X                  ; &3AB4
    TAX                          ; &3AB7
    PLA                          ; &3AB8
    JSR L3A7B                    ; &3AB9
.L3ABC
    PLA                          ; &3ABC
    CLC                          ; &3ABD
    ADC #&04                     ; &3ABE
    TAX                          ; &3AC0
    RTS                          ; &3AC1

; Game data.
.L3AC2
    EQUB &8C                                             ; &3AC2  .
.L3AC3
    EQUB &30                                             ; &3AC3  0
.L3AC4
    EQUB &01                                             ; &3AC4  .
.L3AC5
    EQUB &01,&00,&00,&00,&00,&08,&30,&00,&02,&6E,&30,&02 ; &3AC5  ......0..n0.
    EQUB &05,&08,&68,&04,&02,&90,&68,&04,&05,&90,&38,&03 ; &3AD1  ..h...h...8.
    EQUB &00,&00,&00,&00,&00                             ; &3ADD  .....
.L3AE2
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
    BEQ L3AFA                    ; &3AF5
    ASL A                        ; &3AF7
    LSR plot_pixel_value         ; &3AF8
.L3AFA
    ORA #&0F                     ; &3AFA
    STA plot_pixel_mask          ; &3AFC
    LDY #&00                     ; &3AFE
    LDA (screen_ptr),Y           ; &3B00
    AND plot_pixel_mask          ; &3B02
    ORA plot_pixel_value         ; &3B04
    STA (screen_ptr),Y           ; &3B06
    PLA                          ; &3B08
    TAY                          ; &3B09
    PLA                          ; &3B0A
    TAX                          ; &3B0B
    RTS                          ; &3B0C
.L3B0D
    STA plot_row_x_step          ; &3B0D
    LDA #&0C                     ; &3B0F
    STA scratch_ptr              ; &3B11
    LDA #&02                     ; &3B13
    STA scratch_ptr+1            ; &3B15
.L3B17
    LDA #&48                     ; &3B17
    SEC                          ; &3B19
    SBC scratch_ptr+1            ; &3B1A
    TAY                          ; &3B1C
.L3B1D
    JSR L3AE2                    ; &3B1D
    INY                          ; &3B20
    CPY #&48                     ; &3B21
    BCC L3B1D                    ; &3B23
    INC scratch_ptr+1            ; &3B25
    INC scratch_ptr+1            ; &3B27
    TXA                          ; &3B29
    CLC                          ; &3B2A
    ADC plot_row_x_step          ; &3B2B
    TAX                          ; &3B2D
    DEC scratch_ptr              ; &3B2E
    BNE L3B17                    ; &3B30
    RTS                          ; &3B32
.L3B33
    LDA #<&5000                  ; &3B33
    STA screen_ptr               ; &3B35
    LDA #>&5000                  ; &3B37
    STA screen_ptr+1             ; &3B39
    LDX #&03                     ; &3B3B
.L3B3D
    LDY #&7F                     ; &3B3D
.L3B3F
    LDA (screen_ptr),Y           ; &3B3F
    AND #&0F                     ; &3B41
    STA (screen_ptr),Y           ; &3B43
    DEY                          ; &3B45
    BPL L3B3F                    ; &3B46
    JSR advance_screen_character_row ; &3B48
    DEX                          ; &3B4B
    BNE L3B3D                    ; &3B4C
    LDX #&44                     ; &3B4E
    LDA #&01                     ; &3B50
    JSR L3B0D                    ; &3B52
    LDX #&5B                     ; &3B55
    LDA #&FF                     ; &3B57
    JMP L3B0D                    ; &3B59
.L3B5C
    LDA #<&4A00                  ; &3B5C
    STA screen_ptr               ; &3B5E
    LDA #>&4A00                  ; &3B60
    STA screen_ptr+1             ; &3B62
    LDX lives_remaining          ; &3B64
    CPX #&05                     ; &3B66
    BCC L3B6C                    ; &3B68
    LDX #&04                     ; &3B6A
.L3B6C
    LDY #&0F                     ; &3B6C
.L3B6E
    LDA L10E5,Y                  ; &3B6E
    STA (screen_ptr),Y           ; &3B71
    DEY                          ; &3B73
    BPL L3B6E                    ; &3B74
    LDA current_stage            ; &3B76
    CMP #&04                     ; &3B78
    BEQ L3B82                    ; &3B7A
    JSR advance_screen_character_row ; &3B7C
    JMP L3B8D                    ; &3B7F
.L3B82
    LDA screen_ptr               ; &3B82
    CLC                          ; &3B84
    ADC #&10                     ; &3B85
    STA screen_ptr               ; &3B87
    BCC L3B8D                    ; &3B89
    INC screen_ptr+1             ; &3B8B
.L3B8D
    DEX                          ; &3B8D
    BNE L3B6C                    ; &3B8E
    RTS                          ; &3B90
.frame_timer_irq
    LDA user_via_interrupt_flags ; &3B91
    AND #&40                     ; &3B94
    BEQ L3BAB                    ; &3B96
    DEC frame_timer_reloads_left ; &3B98
    BPL L3BA3                    ; &3B9A
    STA user_via_interrupt_enable ; &3B9C
    STA frame_timer_done         ; &3B9F
    BEQ L3BAB                    ; &3BA1
.L3BA3
    LDA #&FF                     ; &3BA3
    STA user_via_timer1_counter_low ; &3BA5
    STA user_via_timer1_counter_high ; &3BA8
.L3BAB
    JMP (saved_irq1v)            ; &3BAB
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
.check_player_status
    LDY #&00                     ; &3BC6
    STY player_dead              ; &3BC8
    DEY                          ; &3BCA
    STY stage_exit_target        ; &3BCB
    LDA player_collision_mask    ; &3BCD
    BNE L3BF9                    ; &3BCF
    LDA player_y                 ; &3BD1
    CMP #&3C                     ; &3BD3
    BCS L3BE6                    ; &3BD5
    JSR L3CAB                    ; &3BD7
    CMP #&01                     ; &3BDA
    BEQ L3BFD                    ; &3BDC
    CMP #&02                     ; &3BDE
    BEQ L3BFD                    ; &3BE0
    CMP #&03                     ; &3BE2
    BEQ L3BF9                    ; &3BE4
.L3BE6
    LDA #&00                     ; &3BE6
    JSR get_player_environment_at_y_offset ; &3BE8
    CMP #&01                     ; &3BEB
    BEQ L3BF9                    ; &3BED
    LDA current_stage            ; &3BEF
    CMP #&04                     ; &3BF1
    BEQ L3BFD                    ; &3BF3
    LDA player_background_pixels ; &3BF5
    BNE L3BFD                    ; &3BF7
.L3BF9
    LDA #&FF                     ; &3BF9
    STA player_dead              ; &3BFB
.L3BFD
    RTS                          ; &3BFD
.process_nearby_objects
    LDX current_stage            ; &3BFE
    DEX                          ; &3C00
    TXA                          ; &3C01
    ASL A                        ; &3C02
    ASL A                        ; &3C03
    ASL A                        ; &3C04
    TAX                          ; &3C05
    LDY #&02                     ; &3C06
.L3C08
    LDA L3AC2,X                  ; &3C08
    SEC                          ; &3C0B
    SBC player_x                 ; &3C0C
    CLC                          ; &3C0E
    ADC #&04                     ; &3C0F
    CMP #&08                     ; &3C11
    BCS L3C28                    ; &3C13
    LDA L3AC3,X                  ; &3C15
    SEC                          ; &3C18
    SBC player_y                 ; &3C19
    CLC                          ; &3C1B
    ADC #&06                     ; &3C1C
    CMP #&0A                     ; &3C1E
    BCS L3C28                    ; &3C20
    LDA L3AC5,X                  ; &3C22
    JMP L3C4A                    ; &3C25
.L3C28
    INX                          ; &3C28
    INX                          ; &3C29
    INX                          ; &3C2A
    INX                          ; &3C2B
    DEY                          ; &3C2C
    BNE L3C08                    ; &3C2D
    CLC                          ; &3C2F
    RTS                          ; &3C30
.L3C31
    LDA L3AC2,X                  ; &3C31
    STA work_x                   ; &3C34
    LDA L3AC3,X                  ; &3C36
    STA work_y                   ; &3C39
    JSR calculate_screen_address ; &3C3B
    LDY #&1F                     ; &3C3E
.L3C40
    LDA (screen_ptr),Y           ; &3C40
    AND #&0F                     ; &3C42
    STA (screen_ptr),Y           ; &3C44
    DEY                          ; &3C46
    BPL L3C40                    ; &3C47
    RTS                          ; &3C49
.L3C4A
    PHA                          ; &3C4A
    JSR L3C31                    ; &3C4B
    LDX #&00                     ; &3C4E
    STX item_collected           ; &3C50
    PLA                          ; &3C52
    LDX current_stage            ; &3C53
    CPX #&04                     ; &3C55
    BNE L3C72                    ; &3C57
    LDA &05FE                    ; &3C59
    BMI L3CA2                    ; &3C5C
    JSR L3B33                    ; &3C5E
    LDA #&FF                     ; &3C61
    STA &05FE                    ; &3C63
    JSR L33D3                    ; &3C66
    LDX #&64                     ; &3C69
    LDA #&0A                     ; &3C6B
    JSR add_score_repeated       ; &3C6D
    SEC                          ; &3C70
    RTS                          ; &3C71
.L3C72
    LDY #&FF                     ; &3C72
.L3C74
    LSR A                        ; &3C74
    INY                          ; &3C75
    BCC L3C9F                    ; &3C76
    PHA                          ; &3C78
    LDA &05FE,Y                  ; &3C79
    BMI L3C9E                    ; &3C7C
    ORA #&80                     ; &3C7E
    STA &05FE,Y                  ; &3C80
    LDA &05FB,Y                  ; &3C83
    CLC                          ; &3C86
    ADC #&04                     ; &3C87
    TAX                          ; &3C89
    TYA                          ; &3C8A
    PHA                          ; &3C8B
    LDA #&01                     ; &3C8C
    JSR L3B0D                    ; &3C8E
    LDX #&0A                     ; &3C91
    LDA #&0A                     ; &3C93
    JSR add_score_repeated       ; &3C95
    PLA                          ; &3C98
    TAY                          ; &3C99
    LDA #&FF                     ; &3C9A
    STA item_collected           ; &3C9C
.L3C9E
    PLA                          ; &3C9E
.L3C9F
    TAX                          ; &3C9F
    BNE L3C74                    ; &3CA0
.L3CA2
    LDA item_collected           ; &3CA2
    BEQ L3CA9                    ; &3CA4
    JSR L33D3                    ; &3CA6
.L3CA9
    SEC                          ; &3CA9
    RTS                          ; &3CAA
.L3CAB
    LDA player_y                 ; &3CAB
    CMP #&3C                     ; &3CAD
    BCS L3CE9                    ; &3CAF
    LDA current_stage            ; &3CB1
    CMP #&04                     ; &3CB3
    BNE L3CC9                    ; &3CB5
    LDA player_x                 ; &3CB7
    SEC                          ; &3CB9
    SBC #&3E                     ; &3CBA
    CMP #&19                     ; &3CBC
    BCS L3CE9                    ; &3CBE
    LDY #&00                     ; &3CC0
    LDA &05FE                    ; &3CC2
    BMI L3CEC                    ; &3CC5
    BPL L3CE9                    ; &3CC7
.L3CC9
    LDY #&02                     ; &3CC9
.L3CCB
    LDA &05FB,Y                  ; &3CCB
    CMP #&FF                     ; &3CCE
    BEQ L3CE6                    ; &3CD0
    LDA player_x                 ; &3CD2
    SEC                          ; &3CD4
    SBC &05FB,Y                  ; &3CD5
    CLC                          ; &3CD8
    ADC #&02                     ; &3CD9
    CMP #&0E                     ; &3CDB
    BCS L3CE6                    ; &3CDD
    LDA &05FE,Y                  ; &3CDF
    BMI L3CEC                    ; &3CE2
    BPL L3CF7                    ; &3CE4
.L3CE6
    DEY                          ; &3CE6
    BPL L3CCB                    ; &3CE7
.L3CE9
    LDA #&01                     ; &3CE9
    RTS                          ; &3CEB
.L3CEC
    LDA &05FE,Y                  ; &3CEC
    AND #&7F                     ; &3CEF
    STA stage_exit_target        ; &3CF1
    INY                          ; &3CF3
    LDA #&02                     ; &3CF4
    RTS                          ; &3CF6
.L3CF7
    INY                          ; &3CF7
    LDA #&03                     ; &3CF8
    RTS                          ; &3CFA

; Padding at the end of the relocated image.
    EQUB &00,&00,&00,&00,&00                             ; &3CFB  .....

ASSERT P% = &3D00

; Loader executes at its original load-time address, not at &3D00.
ORG &4D00
ASSERT <game_entry = <load_address
.loader_entry
.L4D00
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
.L4D19
    LDA (loader_src_ptr),Y       ; &4D19
    STA (loader_dest_ptr),Y      ; &4D1B
    INY                          ; &4D1D
    BNE L4D19                    ; &4D1E
    INC loader_dest_ptr+1        ; &4D20
    INC loader_src_ptr+1         ; &4D22
    LDA loader_src_ptr+1         ; &4D24
    CMP #&4D                     ; &4D26
    BNE L4D19                    ; &4D28
    LDA #&E1                     ; &4D2A
    LDX #&00                     ; &4D2C
    JSR OSBYTE                   ; &4D2E  &E1: set function/cursor key interpretation
    JMP game_entry               ; &4D31

; Padding at the end of the load file; not copied by the loader.
    EQUB &00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00,&00 ; &4D34  ............

ASSERT P% = &4D40
COPYBLOCK &4D00, &4D40, &3D00
SAVE &0A00, &3D40, &4D00, &1A00

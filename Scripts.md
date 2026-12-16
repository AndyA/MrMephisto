# Object Scripts

```
; Script actions
    act_move_right   = 0
    act_move_left    = 1
    act_stand        = 2
    act_nop1         = 3
    act_nop2         = 4
    act_drop_delayed = 5
    act_drop         = 6
    act_disappear    = 7
    act_synchronise  = 8
```

Object scripts start with two bytes giving the X, Y starting position of the object. The remainder of the script consists of 3 bit opcodes corresponding with the actions 0 to 7 from above. Action 8 `act_synchronise` is a default before any opcode is consumed.

Opcode values less than 5 `act_drop_delayed` are followed by 8 packed bits that populate the counter for that action. Opcodes >= 5 get a default script counter of 8.

Packed bits are read by shifting high bits from each byte into low bits of the accumulator - so the very first bit in the bitstream is the MSB of the first byte.

Scripts can be written using the `SCRIPT_BEGIN`, `SCRIPT_ACTION` and
`SCRIPT_END` macros. Give each script a local scope, set `script_start` to
`P%`, and pass the initial X and Y coordinates to `SCRIPT_BEGIN`. Each
`SCRIPT_ACTION` takes an action and a count; pass zero for actions 5 to 7,
which do not encode a count. `SCRIPT_END` zero-pads the final partial byte and
restores `P%`. A script may contain at most 255 packed bytes.

```
.example_script
{
    script_start = P%
    SCRIPT_BEGIN 8, 60
    SCRIPT_ACTION act_move_right, 35
    SCRIPT_ACTION act_drop_delayed, 0
    SCRIPT_ACTION act_disappear, 0
    SCRIPT_END
}
```

Opcodes are used to index into `.script_action_address` - the corresponding action is run while the script counter is non-zero. When the counter hits zero the next opcode is consumed.
Actions 3 and 4 have null entries in that table, so they must not be executed.
`act_synchronise` cannot be encoded as an opcode.

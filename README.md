# Mr Mephisto disassembly

This project reconstructs the BBC Micro game as readable BeebAsm source.
The primary requirement is that assembling [Mephis.asm](Mephis.asm) produces
the exact bytes in [ref/files/Mephis_](ref/files/Mephis_). Names and comments
are reverse-engineering aids, not proof that every routine or data structure
is fully understood.

## Build and verify

Install [BeebAsm](https://github.com/stardot/beebasm) at
`~/.local/bin/beebasm`, or override `BEEBASM`:

```sh
make                            # build out/Mephis and verify SHA-256
make test                       # verify the binary and run macro tests
make test-play                  # test the local disk-serving endpoint
make BEEBASM=/path/to/beebasm test
make ssd                        # build out/MrMephisto.ssd
make play                       # build the disk and launch it in jsbeeb
```

The checked-in `ref/beebasm` is a macOS ARM64 executable. On a compatible
machine it can be used with `make BEEBASM="$PWD/ref/beebasm" test`. `out/` is
generated and ignored by Git. The tests exercise inline text encoding,
high-bit-terminated strings and graphics transposition, including invalid input.
The `ssd` target uses `dfsimage` (override with `DFSIMAGE=/path/to/dfsimage`)
to build a single-sided 80-track disk using the assembled `out/Mephis` program
and the supporting files in `ref/files`.

`make play` uses the [jsbeeb](https://github.com/mattgodbolt/jsbeeb)
submodule, which requires Node.js 24.15.0 or later. Initialise it and install
its npm dependencies before playing:

```sh
git submodule update --init -- jsbeeb
npm ci --prefix jsbeeb
make play
```

It serves jsbeeb and the disk on `127.0.0.1:5173`, opens the browser and boots
the disk. Set `JSBEEB_PORT` to use another port; press Ctrl-C to stop the
server. `JSBEEB_DIR` can override the submodule path. After updating jsbeeb,
run `npm ci --prefix jsbeeb` again. `make test-play` also checks Vite
configuration integration when the checkout and dependencies are available.

## BeebAsm beautifier

`bin/beebasm_beautify.py` formats BeebAsm source with four-space indentation,
spaces around binary operators, aligned consecutive trailing comments,
sequential local-label numbering, and printable `EQUB` byte runs as strings.
By default it writes formatted source to stdout:

```sh
python3 bin/beebasm_beautify.py source.asm
python3 bin/beebasm_beautify.py --write source.asm
python3 bin/beebasm_beautify.py --check source.asm
```

`--write` modifies the input file; `--check` exits nonzero if formatting is
needed. Quoted strings and comments are excluded from token formatting.

The reference file's SHA-256 is
`434c3fa6ea0ef0bf025d0543f98505eade5482317b484da9edcf49ea322edbbf`.
`make` compares the files' hashes; it does not verify DFS load/execute
metadata. That metadata is recorded in [Mephis_.inf](ref/files/Mephis_.inf)
and the source's `SAVE` directive.

## Address map

BBC hexadecimal values below use `&`. The original file is `&3340` bytes,
loads at `&1A00`, and enters at `&4D00`. The loader selects the tape filing
system, copies `&3300` bytes from `&1A00-&4CFF` down to `&0A00-&3CFF`, and
enters the relocated game at `&0A00`.

The main disassembly is therefore assembled at `ORG &0A00`, while the loader
is assembled at `ORG &4D00`. `COPYBLOCK` places the loader after the relocated
image in the output. For the main image, a runtime address maps to file offset
`address - &0A00`; a loader address maps to `&3300 + (address - &4D00)`.
Do not disassemble the relocated game at its original load address.

See the [color-coded memory layout diagram](docs/memory-layout.svg) for the
address ranges of code, graphics and embedded data, plus the file-offset and
relocation mapping.

![Color-coded memory layout of the binary](docs/memory-layout.svg)

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for runtime flow and subsystem diagrams.

[Mephis.asm](Mephis.asm) starts with a map of the principal embedded-data
regions. `Lxxxx` labels generally retain an address where the meaning is
uncertain or identify data; not every `EQUB` region is proven non-executable.
Trace callers, branches, indirect dispatch tables and data consumers before
classifying or renaming code. Keep address comments and update sublabels and
references when renaming a routine.

## Important conventions

- Put a space after commas in assembly syntax, including operands and data
  lists. Preserve punctuation inside string literals.
- The game uses shared zero-page scratch storage: several addresses have
  different names or meanings at different times. Check callers before
  assigning a more specific name.
- `control_state` has named input bits; the score is packed BCD at `&1D-&20`.
  The display uses three score bytes, while the fourth is carried into and
  copied to the high-score table. `sound_enabled` is at `&5A`.
- Staircase-step routines and workspace use the `staircase_step` terminology.
  Other names such as `stage3_object` and `demon_*` refer to separate
  game objects and should not be renamed indiscriminately.
- `screen_row_bytes` is `&0280`, the distance between screen character rows.
  The source labels the MOS vectors and the I/O registers used by the game.
  OSWORD parameter-block pointers are passed as low byte in X, high byte in Y.
- `PR` emits a call to `print_inline`, encoded text, and a zero
  terminator. Space runs are normally compressed; `inline_text_literal_spaces`
  preserves literal spaces when required for a byte-identical result. NUL and
  bytes `&A0-&FF` are not valid literal inputs.
- Teletext controls use `TTX_` constants; string forms end in `$` for use
  with `PR`, while numeric forms can be used with `OSWRCH` or data tables.
- `HBS` emits a non-empty 7-bit string with bit 7 set on its last
  byte. The control-key name table uses one such string per key code.
- `SOUND channel, amplitude, pitch, duration` emits an OSWORD &07 sound
  parameter block as four signed 16-bit little-endian values.
- `ENVELOPE` emits an OSWORD &08 block from 14 signed bytes in MOS parameter
  order: envelope number, time step, three pitch steps, three pitch counts,
  four amplitude changes, and two amplitude levels.

## Graphics

Graphics are stored in several different layouts. Verify the drawing routine
before changing a data region:

- `END_SPRITE` accepts horizontal `EQUB` scanlines in the temporary
  `sprite_workspace` at `&8000` and emits whole-sprite column-major bytes.
- `END_SCREEN_BITMAP` accepts horizontal scanlines but emits successive
  eight-scanline character rows, each column-major. The stage-four background
  bitmaps at `&1D85`, `&1E45`, and `&1F05` use this layout. The tile at
  `&2025` is reused for each of three character rows.
- The staircase-step animation tables at `&14A5` and `&15A5` remain packed:
  each byte expands into four scanlines. Their comments show decoded frames;
  they are not the emitted bytes.

One screen byte represents two interleaved pixels: the left pixel uses bits
7, 5, 3, 1 and the right uses 6, 4, 2, 0. Row previews show the resulting
pixel bits as hexadecimal digits, with `.` for zero; actual colours depend on
the palette and compositing. For the sprites at `&10F5`, the low nibble is a
background mask, so previews show only pixels supplied by the high nibble.
Keep previews consistent with the bytes when editing graphics.

## Continuing work

Inspect the current worktree before editing, preserve existing changes, and
make targeted improvements supported by the code. Some labels and data
boundaries remain uncertain; leave uncertain regions intact rather than
guessing. After changing source, run `make test` and `git diff --check`.
The hash check is essential even for apparently cosmetic assembly changes.

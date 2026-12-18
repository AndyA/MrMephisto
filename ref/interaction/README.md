# Interaction recordings

Each `attemptNN/` directory contains an `events.jsonl` command log and
screenshots captured at 50-frame intervals during gameplay. The log is ordered
by `seq` and can be replayed against jsbeeb's `MachineSession`.

The first record is a header with the schema version, machine model, and disc
image. Subsequent records describe calls in order:

- `initialize`, `boot`, and `autoboot` record emulator startup operations.
- `keyDown` and `keyUp` use physical `KeyboardEvent.code` names.
- `runFrames` records requested and actual frame counts, cumulative explicit
  frames, and a RAM state snapshot.
- `observe` records the state used by a gameplay decision.
- `capture` marks a screenshot file; it does not advance emulation.

To replay, create a `MachineSession` from the header and invoke the recorded
operations in sequence. Assert that each `runFrames` call advances the logged
actual number of frames. `frame` counts explicit `runFrames` operations;
frames advanced internally by `boot` or `autoboot` are represented by those
atomic operations and their results.

Run the included verifier from the repository root:

```sh
node ref/interaction/replay.mjs ref/interaction/attempt01/events.jsonl
```

Add `--verify-screenshots` to compare each captured PNG with the recording.

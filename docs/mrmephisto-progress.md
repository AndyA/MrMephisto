# Mr Mephisto task progress

## User requests

1. Produce a color-coded binary memory-layout diagram.
2. Play the game to a high score and save screenshots every second. Earlier
   attempts are under `ref/runs2/` and `ref/interaction/`; the latest
   replay-verified run is `ref/interaction/attempt25/`.

## Completed: memory diagram

- Added `docs/memory-layout.svg` and linked/embedded it in `README.md`.
- Diagram distinguishes code-dominant regions, confirmed graphics, other data,
  and mixed/uncertain regions; it includes file offsets and load/runtime maps.
- `xmllint --noout docs/memory-layout.svg` and `git diff --check` passed.

## In progress: gameplay

- The best recorded score is **2,791**, entered as `COPILOT` in the
  high-score table in `ref/interaction/attempt25/`. The recording and
  screenshots preserve the result for replay; the game session was closed,
  and the table was not saved to game media.
- Attempts are under `ref/runs2/` and `ref/interaction/`; interaction runs
  record input/frame commands as JSONL and sequential `frame%05d.png`
  screenshots at 50-frame intervals.
- Game boots from `out/MrMephisto.ssd` in jsbeeb's headless `MachineSession`
  using model `B-DFS1.2`.
- Reconfigure controls with `K`, then assign `ArrowUp`, `ArrowDown`,
  `ArrowLeft`, `ArrowRight` one at a time (hold each about 10 frames and allow
  about 40 frames for the prompt). Press Space to start gameplay.
- Useful RAM:
  - score BCD: `&1D-&20`
  - player X/Y: `&23-&24`
  - current level: `&27`
  - moving level-one demon X: `&59`
  - player environment/collision: `&62-&63`
  - bonus BCD: `&6D-&6F`
  - lives: `&70`
  - background pixels: `&76`
  - player dead: `&78`
  - level-one item/exit state: around `&5FB`
- Level-one demon moves left by 2 per update and wraps near 0 back to `&B4`
  (180). It can collide with the player on the upper route.
- At start, player is `(4,180)`. Bonus is roughly 1000 and decreases slowly;
  waiting safely at spawn for 700 frames changed it only slightly.
- Objective was identified near `(140,48)`; contact should add 100 points.
  Exit is around x=72 with y<60. Completing a level awards remaining bonus.
- The level-one layout has a lower platform, diagonal stair sections, and an
  upper platform. Earlier guessed route inputs overshot the staircase:
  right 60 frames then up 60 then diagonal up-right 90 produced `(72,105)`;
  continuing diagonal led to `(80,87)` and a death flag. Holding right after
  that caused a fall. The player likely needs a more precise stair route.
- The movement probe inspected player position, environment (`&62`), collision
  (`&63`), background (`&76`), and death (`&78`) during diagonal then up-only
  movement. It completed with this route result:
  - After right 60 frames and up 60 frames: `(36,170)`, environment 2.
  - Eight 10-frame up-right bursts, each followed by a 2-frame release,
    reached `(76,85)` with collision 0 and no death.
  - Up-only bursts reached `(78,60)` with environment 3, collision 0, and no
    death. One more up burst moved to `(78,58)` and set the death flag.
  - Do not continue Up at x≈78 past y=60: that enters the locked exit.
- `ref/runs2/` contains the first recorded retry; detailed captured attempts
  are organized into subfolders:
  - `attempt02`: confirmed route from `(36,170)` to `(76,85)` using eight
    up-right bursts, then to `(78,60)` with Up-only. During rightward crossing,
    at `(104,60)` the demon was X=112, collision mask became 7, and the death
    flag was set.
  - `attempt03`: moving left from `(78,60)` reaches a wall near X=58 and
    causes collision/death.
  - `attempt04`: Up from around `(88,60)` briefly reached `(94,53)` but
    settled back down; the demon caught the subsequent rightward crossing.
  - `attempt05`: down-left at `(78,60)` does not descend; idling there falls
    to `(78,72)` and causes death. This is not a safe waiting spot.
  - `attempt06`: waiting at spawn until demon X<72 is safe, but the climb's
    frame phase changes. Diagonal pulses initially do nothing; eventually
    `(68,113)` is reached. One more diagonal burst overshoots to `(72,106)`
    and causes death. Try switching to Up-only at `(68,113)` to stay within
    the staircase's right edge.
  - `attempt07`: down-left at `(98,60)` also fails to descend and causes a
    fall; no right-side staircase escape has been confirmed.
  - `attempt08`-`attempt11`: after waiting, a mistimed lower stair entry causes
    death near `(72,94)` or `(74,100)`. The cause may include moving demons on
    the stairs, and the player animation/frame phase differs from the fast
    route.
  - `attempt12`: measured a no-wait baseline at `frame_count=148`; after
    right 60/up 60 frames, the player was `(36,170)`. Matching only
    `frame_count & 15` after a long wait did not reproduce the route, so more
    than that phase influences movement.
  - `attempt14`-`attempt15`: at `(94,60)`, Up can reach `(94,53)` safely, but
    the player has no stable footing there. Right-up from `(94,60)` reached
    `(100,53)` with collision mask 8 (wall), then the player fell.
  - `attempt16`-`attempt18`: `player_animation_offset` is at `&5C`; controls
    are not re-read until it returns to `&FF`. Wait for `&5C == &FF` before
    changing direction. At `(94,60)`, one complete Up action reaches
    `(94,53)` with no collision; a complete Right action from there falls.
    A Right+Up action reaches `(100,53)` but hits the wall.
  - `attempt19` exposed two other demons at `object_x/&40` and
    `object_y/&46`; one descended to about `(68,91)` while the player reached
    `(72,106)`. This can block the staircase independently of the horizontal
    demon.
  - `attempt20` tracked demon positions every 100 frames. They cycle through
    the stairs and no simple condition kept both away for 3000 frames. At
    about 2500 wait frames, one demon was `(58,152)` and the other `(8,60)`.
  - `attempt21` used that late timing: the player climbed safely to about
    `(74,69)`, with the moving horizontal demon behind at X≈26. Continuing Up
    from `(74,69)` went to y=58 and entered the locked exit. Next try moving
    right at y≈69 to clear the exit doorway before continuing Up.
  - `attempt22` found the useful stair/door transition. Starting when the
    moving demon was X=4 and one stair demon was `(60,160)` with the other
    `(8,60)`, the player climbed to `(84,65)`, cleared the doorway, and walked
    right. It reached `(132,60)` before dying as the horizontal demon returned
    from the right.
  - `attempt23` found a better timing window: start after the initial 100
    frames when the horizontal demon is X=48 and stair demons are
    `(78,72)` and `(66,168)`. The route reached `(144,60)` without collision.
    Up once moved to `(144,53)` and score changed to 100, confirming objective
    collection. The player then fell while trying to move left at y=53. Next
    retry: return to y=60 with Down, move left along the platform, then press
    Up at x≈72 to exit.
  - `attempt25` repeated the timing and route. After collecting at `(144,53)`,
    releasing controls for 30 frames let the player settle at `(144,59)`.
    Moving left at y≈60 was safe through x=80; the next step to x=72 set
    collision mask 4 and death. For the next retry, stop at x=80 and try
    Up or Up+Left to enter the doorway without walking into its side.
  - `attempt26` completed level one: use the same timed route, collect at
    `(144,53)` for 100 points, let gravity return the player to `(144,60)`,
    move left to x=80 (do not step to x=72), then press Up. This entered level
    two with score bytes `[40,7,0,0]` (about 728 points) and a fresh 2000-point
    bonus. Level one is now understood well enough to replay; the next work is
    to find level-two items/exits and exceed the 1000-point high-score mark.
  - `attempt27` reproduced the clear and saved level two at
    `ref/runs2/attempt27/frame00034.png`. The HUD confirms score 728 and bonus
    1997 on the new level. The actual level-two item tuples are
    `(8,48,sprite 0,mask 2)`, `(110,48,sprite 2,mask 5)`, and
    `(8,104,sprite 4,mask 2)`; exit positions are `[16,80,128]` with flags
    `[3,1,2]`. In the screenshot, the first two are the key and cross at the
    top, while the third is not visually obvious.
  - `attempt28` confirmed that holding Up+Right for repeated 10-frame bursts
    at the new-level spawn `(4,180)` did not move the player. The game remained
    active (bonus counted down) and no collision/death was reported. Before
    retrying the staircase, test a complete single-direction action with the
    same `step()` helper used successfully in level one; the spawn may require
    a different first move or have different control state.
  - `attempt29` showed the necessary staircase entry: Right once moves from
    `(4,180)` to `(12,180)`; Up alone is blocked; Up+Right then reaches
    `(18,171)`. The initial diagonal pulses had failed because x=4 is left of
    the first step.
  - `attempt30` continued Up+Right from `(18,171)` through `(24,159)`,
    `(30,147)`, `(36,135)`, and `(40,124)`. This is the top of the left lower
    staircase; another Up+Right falls and sets the death flag.
  - `attempt31` walked left along that platform from `(40,124)` to `(16,124)`.
    Up at x=16 then caused a fall/death. The platform does not allow continuing
    Up+Right or Up at its left edge; test the center/right edge or another
    route, rather than repeatedly approaching from the left.
  - `attempt32` tested Up+Left at `(40,124)`; it also caused a fall/death
    (`(36,153)`). The staircase top is stable, but attempts to go diagonally
    upward from it fail; test horizontal movement at the platform before
    abandoning this approach.
  - `attempt33` confirmed the ledge ends at x≈40: Right from `(40,124)` fell
    and died at `(44,158)`. The visible upper route is not connected by a
    simple horizontal or diagonal step from this left ledge.
  - `attempt34` walked along the bottom floor from x=4 through x=44 at y=180.
    The next Right action at the gap caused collision mask 15 and death. The
    center lower platform is not reachable by walking straight across; test a
    diagonal crossing or use a staircase route.
  - `attempt35` tested Up+Right from `(44,180)` at the bottom gap; it also
    caused collision mask 15 and death. Level two is still at score 728 with
    no objectives collected. The known left staircase reaches `(40,124)` but
    is isolated from the upper surfaces explored so far; investigate a
    different route/platform entry before repeating it.
  - `ref/interaction/attempt01` replayed the proven level-one route and reached
    level two with 728 points. The left staircase reaches `(40,124)`, but
    tested turns from this ledge and a Down+Right descent did not reach an
    objective; the run ended with no lives. `frame00051.png` shows the game-over
    high-score table, whose entries are all 1000, so this was not a high score.
    Its `events.jsonl` contains 1,552 ordered events and 3,785 explicit
    emulated frames; 52 screenshots are saved beside it. Replay with
    `node ref/interaction/replay.mjs ref/interaction/attempt01/events.jsonl
    --verify-screenshots` reproduced all recorded states and PNGs exactly.
  - `ref/interaction/attempt02` repeated the level-one clear and tested
    continuous Right, Up+Left, and Up+Right inputs from the level-two ledge.
    None reached an objective; the run ended at score 728 with zero lives.
    `frame00052.png` confirms the high-score table still requires 1000. The
    event log contains 1,226 events and 3,764 explicit frames, with 53
    screenshots; its states and images also pass the replay verifier.
  - `ref/interaction/attempt03` tried the level-one route immediately after
    gameplay began. It reached `(102,60)` but the horizontal demon at X=112
    caused a death before the objective; score remained zero.
  - `ref/interaction/attempt04` delayed 200 frames before the route. A stair
    demon was at `(78,66)` and the player died at `(84,172)` before reaching
    the upper platform.
  - `ref/interaction/attempt05` delayed 700 frames. It also died before
    collecting the level-one objective; score remained zero. Attempts 03–05
    each have ordered `events.jsonl` input/frame records and 50-frame
    screenshots; all three passed replay verification. The early timing
    probes did not improve on the best 728-point run.
  - `ref/interaction/attempt06` waited with no controls on the stairs. The
    player slid down to the lower platform while the demon moved; the run lost
    a life and ended at score zero. Its 166-event, 2,137-frame log and 21
    screenshots pass replay verification. Lesson: do not leave the player
    idle on a stair.
  - `ref/interaction/attempt07` held Up+Right from the left staircase and
    reached the upper platform at `(84,53)`, confirming that continuous climb
    input avoids the slide. Starting too early left the horizontal demon at
    X=110, which caught the player at X=100 before the ring. Its 207-event,
    1,566-frame log and 9 screenshots pass replay verification.
  - `ref/interaction/attempt08` waited for the known start window
    (horizontal demon X=48; stair demons `(78,72)` and `(66,168)`). The player
    reached `(74,69)` but pressing Up there entered the locked exit and caused
    a death. Its 1,019-event, 2,363-frame log and 25 screenshots pass replay
    verification.
  - `ref/interaction/attempt09` repeated the timing but held Up+Right one
    burst too long past `(72,69)`, falling at the doorway edge before reaching
    the ring. Its 1,023-event, 2,401-frame log and 26 screenshots pass replay
    verification.
  - `ref/interaction/attempt10` repeated the known timing, stopped the
    diagonal climb at about `(72,69)`, stepped right across the doorway to
    `(88,79)`, and climbed to the upper platform. It collected the ring at
    `(144,53)`, returned left only to X=80, and exited level one. The game
    reached level two with 724 points and all three lives; the best remains
    728 and the 1,000-point high-score threshold is not yet met. Its
    1,564-event, 2,831-frame log and 34 screenshots pass replay verification.
  - `ref/interaction/attempt11` replayed attempt 10 and explored level two.
    The left stair reached `(40,124)`, where the player died before reaching
    an objective. Its 1,773-event log and 38 screenshots pass replay
    verification.
  - `ref/interaction/attempt12` began the level-two route immediately after
    the transition. Up+Left reached `(34,124)` safely from `(38,135)`, but
    continuing the diagonal fell at `(30,120)`. Its 1,722-event log and 35
    screenshots pass replay verification.
  - `ref/interaction/attempt13` tested Down+Right across the lower gap from
    `(14,180)`; it caused a death and respawned at the start with two lives.
    Its 1,605-event log and 35 screenshots pass replay verification.
  - `ref/interaction/attempt14` tested Down+Right from the left staircase at
    `(38,135)`; it also ended in a death and respawn. Its 1,710-event log and
    37 screenshots pass replay verification.
  - `ref/interaction/attempt15` tried the level-one route without a timing
    delay. It reached `(96,55)`, but the horizontal demon at X=120 caught the
    player at `(106,60)` before the ring. Score remained zero. Its 201-event
    log and 10 screenshots pass replay verification.
  - `ref/interaction/attempt16` routed around the fixed level-two stair
    hazard and tested Up+Right from the left edge of the ledge. The player
    died at `(10,124)` before reaching an item. Its 1,790-event log and 36
    screenshots pass replay verification.
  - `ref/interaction/attempt17` descended Down+Right from `(34,124)` to
    `(56,148)`, but continuing toward the central platform ended in a death
    and respawn. Its 1,959-event log and 40 screenshots pass replay
    verification.
  - `ref/interaction/attempt18` continued from `(56,148)` with Down-only;
    the player fell to `(56,188)` and died rather than landing on the central
    platform. Its 1,926-event log and 39 screenshots pass replay verification.
  - `ref/interaction/attempt19` contains timing studies rather than recorded
    gameplay. Restoring one exact emulator snapshot, an exhaustive scan of
    delays 0–530 found 19 successful level-one clears. The earliest was delay
    497 (829 points); the best was 838 at delays 524–526. Results are in
    `timing-sweep-frames.json`. A separate level-two scan of delays 0–500 in
    five-frame steps found 29 timings that safely reached `(38,124)`; results
    are in `level2-stair-scan.json`.
  - `ref/interaction/attempt20` is the recorded best run so far. Starting the
    level-one route after a 524-frame delay collected the ring and entered
    level two with 838 points and all three lives. Its 580-event, 2,213-frame
    log and 25 screenshots pass exact replay verification. The game-over
    table still requires 1,000 points, so no name was entered.
  - `ref/interaction/attempt21` used the same level-one timing and tested the
    user's level-two jump suggestion. After a 10-frame level-two delay, the
    player crossed the central lower platform, climbed the right staircase,
    and reached `(142,108)`. Up+Left toward the left platform fell at
    `(138,103)`; score remained 838 and no objective was collected. Its
    1,309-event, 3,074-frame log and 42 screenshots pass exact replay
    verification.
  - `ref/interaction/attempt22` replayed the 838-point attempt-20 prefix and
    continued with painted-frame metadata on every frame run and capture.
    The replay harness now rejects incomplete frame runs and mismatched
    painted-frame indices. Its 732-event, 2,347-frame log and 29 screenshots
    pass exact replay verification. The repeated level-two stair approach
    died at `(40,124)` before reaching the right-side route; score remained
    838.
  - `ref/interaction/attempt23` used the proven attempt-21 route to reach the
    right-stair base at `(114,180)`, then climbed Up-only to `(114,108)`.
    Up+Left fell at `(110,103)`; no item was collected and the score remained
    838. Its 1,350-event, 3,074-frame log and 42 screenshots include painted
    frame indices and pass exact replay verification.
  - The repeatable route to the right ledge is: from the safe left stair at
    `(38,124)`, Down to `(38,140)`, then Right to `(78,165)`; Down reaches
    `(78,178)`, and Right continues to `(114,180)`. Climb the right staircase
    with Up+Left to `(102,158)`, then Up+Right to `(126,108)` and Right to
    `(142,108)`. Exploratory Up+Right from `(142,108)` also fell. The game
    exposes only directional controls; a viable diagonal-jump takeoff remains
    unknown at that time. An unrecorded Up-only probe at `(142,108)` also
    fell.
  - `ref/interaction/attempt24` found the level-two route. At `(142,108)`,
    wait 260 frames for the demon to descend, move left to x=100, then hold
    Up+Left until y<=70. Move right to x=108 and press Up to collect the
    cross. Settle, move left until x=70, and hold Up+Left across the gap until
    x=44. Continue left for the key and enter the left exit with Up near
    x=12. This reached level three with 2,691 points and all three lives.
    On level three, climbing the left stairs and moving left collected an
    item for another 100 points, but the player continued off the edge.
    Its 2,339-event log and 72 screenshots pass exact replay verification.
  - `ref/interaction/attempt25` continues that recording. The second life
    reached the central staircase but hit a hazard at `(74,69)`; the last
    life ended on a leftward attempt. The game-over table accepted the
    2,791-point score and the name `COPILOT`. Its 3,063-event,
    5,396-frame log and 90 screenshots pass exact replay verification;
    `frame00089.png` shows the table. Captures carry painted-frame indices
    and no adjacent captures are more than 50 painted frames apart.

## Earlier exploratory screenshots

- Exploratory screenshots were created under `tmp/`, including
  `frame00000.png` through at least `frame00022.png`; these are not the
  requested final one-per-second recording.
- `ref/runs1/` has 23 earlier screenshots. Preserve them and the current
  `ref/runs2/` attempts; do not overwrite or clean them up.
- `tmp/frame00000.png` through at least `tmp/frame00022.png` are exploratory
  probes, not the current recording target.

## Important files

- `README.md`
- `docs/memory-layout.svg`
- `Mephis.asm` (layout near line 3238; movement near 4070-4465; status/item
  handling near 6444-6639)
- `jsbeeb/src/machine-session.js`
- `ref/interaction/replay.mjs`
- `out/MrMephisto.ssd`

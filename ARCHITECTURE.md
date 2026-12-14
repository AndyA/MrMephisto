# Mr Mephisto architecture

The source is a relocated BBC Micro 6502 game image. This diagram summarizes
the runtime flow and the main shared subsystems; it is not a module boundary
map, since the original program shares zero-page scratch storage.

## Runtime flow

```mermaid
flowchart TD
    Loader["Tape loader at &4D00"] --> Relocate["Copy &3300 bytes from &1A00 to &0A00"]
    Relocate --> Entry["Game entry at &0A00"]
    Entry --> Machine["initialise_machine<br/>MOS vectors, BREAK handling, tape filing system"]
    Machine --> Defaults["initialise_game_defaults<br/>sound envelope, high scores, BRK handler"]
    Defaults --> Menu["show_main_menu<br/>display scores and poll keyboard/joystick"]

    Menu --> Choice{"Menu choice"}
    Choice -->|K| Keys["redefine_controls"]
    Keys --> Menu
    Choice -->|S or L| File["OSFILE high-score save/load"]
    File --> Menu
    Choice -->|Space or joystick| Start["start_game"]

    Start --> IRQSetup["install_game_irq<br/>save IRQ vector and install frame handler"]
    IRQSetup --> StageInit["initialise_stage<br/>select layout, draw background, initialize player/HUD"]
    StageInit --> PlayInit["Initialize player state and scripted objects"]
    PlayInit --> Loop["game_loop"]

    Loop --> Timer["start_frame_timer"]
    Timer --> StageUpdate["update_stage<br/>staircase animation, countdown, stage effects"]
    StageUpdate --> Scripts["update_scripted_objects"]
    Scripts --> Controls["handle_controls<br/>input, pause, sound, quit"]
    Controls --> Player["update_player<br/>movement, environment, animation, collision"]
    Player --> Items["process_nearby_objects<br/>item collection and score"]
    Items --> Status["check_player_status<br/>collision, environment, stage exit"]
    Status --> Dead{"Player dead?"}

    Dead -->|Yes| Death["animate_player_death<br/>decrement lives"]
    Death --> Lives{"Lives remain?"}
    Lives -->|Yes| StageInit
    Lives -->|No| Restore["restore_system_irq"]
    Restore --> HighScore["record qualifying score"]
    HighScore --> Menu

    Dead -->|No| Wait["Wait for frame_timer_done"]
    Wait --> Outcome{"Countdown or stage exit?"}
    Outcome -->|Neither| Loop
    Outcome -->|Countdown expired| Death
    Outcome -->|Stage complete| Advance["Award remaining time and advance stage"]
    Advance --> SetBoundary{"End of stage set?"}
    SetBoundary -->|No| StageInit
    SetBoundary -->|Yes| NextSet["Award life, increase difficulty,<br/>start next stage set"]
    NextSet --> StageInit

    Timer -. "VIA Timer 1 interrupt" .-> IRQ["frame_timer_irq<br/>reload timer or set frame_timer_done"]
    IRQ -. "chain to saved handler" .-> SystemIRQ["Saved system IRQ handler"]
```

## Shared subsystems and data

```mermaid
flowchart LR
    StagePointers["stage_object_data_pointers<br/>one-based stage lookup"]
    Layouts["Stage layout streams<br/>48 three-byte staircase descriptors<br/>plus metadata"]
    StagePointers --> Layouts

    Layouts --> StageInit["initialise_stage"]
    Layouts --> StepLookup["find_staircase_step_at_position"]
    StageInit --> StageUpdate["update_stage"]
    StageUpdate --> StepRender["Staircase drawing and animation"]
    StageUpdate --> SpecialObjects["Stage-specific objects and effects"]
    StepLookup --> Player["Player movement and environment"]

    ScriptData["Packed object scripts"]
    ActionTable["Indirect action table at &3115"]
    ScriptData --> ScriptUpdate["update_scripted_objects<br/>six scripted objects"]
    ScriptUpdate --> ActionTable
    ActionTable --> Actions["Move, stand, drop,<br/>disappear, synchronize"]
    Actions --> ObjectRender["Object drawing and clearing"]

    Input["Keyboard and joystick<br/>OSBYTE"]
    Input --> Controls["read_controls / handle_controls"]
    Controls --> Player
    Player --> Collision["Sprite collision and<br/>background restoration"]
    Items["Stage item records"]
    Player --> Items
    Items --> Score["Packed-BCD score and HUD"]
    Items --> Sound["OSWORD sound queue"]

    StageInit --> Screen["Screen memory"]
    StageUpdate --> Screen
    Player --> Screen
    ObjectRender --> Screen
    Score --> Screen
    Screen --> Video["CRTC and video ULA"]

    SoundEnabled["Sound enabled state"]
    SoundEnabled --> Sound
    Speech["Optional speech processor"]
    StageInit --> Speech
```

The game loop coordinates these systems directly. Drawing and collision
routines share screen pointers and scratch bytes, while stage, player, and
scripted-object state is stored in shared zero-page and fixed-memory tables.

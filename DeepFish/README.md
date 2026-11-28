# DeepFish BETA 1.2.0 (modular layout)

Run `DeepFish.ahk` (AutoHotkey v1.1, 64-bit Unicode). It `#Include`s every module in the
same order as the original single file, so behavior is unchanged. **Include order matters:**
`src/core/Bootstrap.ahk` and `State.ahk` are the auto-execute section.

    src/core/          startup, state, runtime/hotkeys, idle loop
    src/config/        Settings.ini + profile load/save
    src/macro/         macro flow, shake, minigame control loop
    src/cast/          perfect-cast logic
    src/vision/        screen capture and bar/fish/note detection
    src/hud/           overlay HUD
    src/rods/          per-rod logic (Fairy, Zodiac, Halibut, Tryhard, ...)
    src/utilities/     Keeper, Aquarium, Totem, Discord webhook
    src/gui/           window, helpers, sections/, color manager

Changes vs. the downloaded script: removed the first-run auto-subscribe and the
auto-updater. `Settings.ini` and `Profiles\` are created next to `DeepFish.ahk`.

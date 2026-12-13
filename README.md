# Coffee Jam Game

A 3-minute coffee-bar rush for the browser, made in Godot 4. The full design is in the design doc in this repo.

## Setup

1. **Install Godot 4.3, the standard version (not .NET).** Download it from https://godotengine.org/download/archive/. Use exactly 4.3: a newer version rewrites project files and causes merge conflicts for everyone.
2. **Clone the repo.**
   ```
   git clone https://github.com/karan-nanda/Coffee-Jam-Game.git
   ```
3. **Open the project.** In the Godot Project Manager, click **Import**, choose `project.godot` in the cloned folder, then click **Import & Edit**.
4. **Press F5 to run it.** You should see "Coffee Jam Game - empty build".

Godot creates a `.godot/` cache folder the first time it opens the project. Git ignores it, so never commit it.

## Who works where

Each person edits only their own folder. When two people edit the same scene, git can't merge the changes cleanly.

| Folder | Owner | Contents |
|---|---|---|
| `player/` | Sameer | barista scene and script |
| `stations/` | Sameer | grinder, espresso machine, steam wand, cups, bin, pickup window |
| `ui/` | Karan, Krutik | ticket rail, score, clock, menus, results |
| `art/` | Artist | sprites, island floor, title screen |
| `audio/` | Shoeb | sound effects, music |

- `main.tscn` puts everything together. Only one person edits it at a time, so say in chat before you change it.
- `project.godot` holds the project settings. Ask Karan before changing it, for example to add an input action or a global script.

## Controls (already set up)

| Action | Keys |
|---|---|
| `move_up` / `move_down` / `move_left` / `move_right` | W A S D or the arrow keys |
| `interact` | E or Space |
| `drink` | Q (the barista drinks the cup they carry instead of serving it) |

Read them in code with `Input.is_action_pressed("move_up")` and `Input.is_action_just_pressed("interact")`.

## Hooking into the game (`Game`)

Tickets, score, clock and stars live in the global script `Game` ([ui/game.gd](ui/game.gd)), which every scene can reach.

- **Pickup window (Sameer):** call `Game.serve("latte", perfect)` when a cup is handed over. Drink names are `"espresso"`, `"latte"` and `"double"`. `perfect` is true when every part was still green. It returns `false` if no ticket wants that drink, so the window refuses the cup.
- **Caffeine (Sameer):** the barista's stamina drains over time. When the player presses `drink` while carrying a finished cup, call `Game.drink("latte")` and destroy the cup: the barista gains the caffeine shown on that order's ticket, and the ticket stays open. Multiply the barista's move speed by `Game.speed_scale()` (1.0 normally, down to 0.5 when out of caffeine).
- **Sounds:** `Sound` ([ui/sound.gd](ui/sound.gd)) already plays the music, button clicks, and the order, angry-customer, good-serve, bad-serve and results sounds.
- **Station sounds (Sameer):** call `Sound.play("grinder")`, `"steam"`, `"pour"`, `"bin"` or `"freshness"`. It returns the player, so stop a long sound early with `var s := Sound.play("steam")` then `s.stop()`.
- **Tuning:** every number (rush length, ticket timer, prices, star scores) is a constant at the top of `ui/game.gd`.

Game flow: `ui/title.tscn` → Play → `main.tscn` (the level, with the HUD on top) → `ui/results.tscn` after 3 minutes.

Test the rules: `godot --headless --path . --script tests/test_game.gd`

## Git workflow

- Everyone works on `main`.
- Run `git pull` before you start and before you push.
- Commit small and often, at least every hour or two.
- If you hit a conflict in a file you don't own, don't fix it yourself: ask that file's owner.

## Jam rules

- No game content before the jam starts (H0). Setup and tools only until then.
- No generative AI assets. The team makes all art, sound and music.

## Web build (Karan)

1. Install the export templates in Godot: Editor → Manage Export Templates → Download and Install.
2. Choose Project → Export → **Web** → Export Project. This writes `build/web/` (ignored by git).
3. Zip the *contents* of `build/web/`, not the folder itself.
4. Upload the zip to the itch draft page and tick "This file will be played in the browser".

The export is single-threaded, so itch's "SharedArrayBuffer support" setting can stay off.

## Timeline (MT)

| Milestone | Due |
|---|---|
| Grey box: first espresso served | Sat Dec 12, midnight |
| Full loop playable in placeholder shapes | Sat Dec 12, 4 PM |
| Content lock | Sun Dec 13, midnight |
| Polish and playtest | Sun Dec 13, 2 PM |
| Submit | Sun Dec 13, 4 PM |

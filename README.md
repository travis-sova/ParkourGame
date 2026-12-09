# Parkour Game

<img src="assets/Parkour Game.png" alt="Parkour Game logo" width="160">

A short 3D parkour time trial built with Godot and GDScript. Cross gaps, ride moving platforms, and reach the finish gate as fast as you can. Ice makes it harder to stop or turn, while sand slows you down. Each completed run earns a gold coin. The game saves your coin total and best time locally between sessions.

## Play on Windows

1. Open [GitHub Releases](https://github.com/travis-sova/ParkourGame/releases/latest) and download the Windows build from **Assets**.
2. If the build is packaged as a ZIP, extract it, then double-click `ParkourGame.exe`. Keep any accompanying `.pck` and `.dll` files in the same folder as the executable.
3. Register or sign in, then select **Play game**. You need an internet connection to sign in.

The Windows build runs without the Godot editor.

## Open the source in Godot

1. Open **Godot 4.7.2** and select **Import** in the Project Manager.
2. Open `project.godot` from the extracted source folder and let Godot finish importing the assets.
3. Press **F5** to launch `main.tscn`. See the online setup below to configure Talo for your local copy.

## Controls

| Key | Action |
| --- | --- |
| **WASD** or **arrow keys** | Move |
| **Space** | Jump |
| **Esc** | Pause and open the menu. Select **Play game** to resume. |
| **R** | Restart the course during or after a run. |

Falling off the course restarts the run. The **Leaderboards** page shows **Fastest Runs** and **Most Coins**. The **Feedback** page sends comments to the Talo dashboard, and the general chat appears after joining automatically on sign-in.

## Project walkthrough

| Feature | Where to look |
| --- | --- |
| Course and environment | `main.tscn` contains the platform layout, surface materials, and finish gate. |
| Animation | Inspect the moving `Ferry` platforms in `main.tscn` and the player's locomotion animations in `inherited_scene.tscn`. |
| Movement and surface effects | `player.gd` handles jumps, ice, sand, and falls. |
| Timer, coins, and local saves | `main.gd` handles the finish and writes progress to `user://parkour.cfg`. |
| Menu and online features | `online_panel.gd` handles sign-in, leaderboards, feedback, and chat. `parkour_online.gd` submits scores, coin totals, and analytics events. |
| Audio and Discord | `music_player.gd` shuffles the soundtrack and plays the songs. Discord Rich Presence displays the current activity when Discord is running. |

## Online setup for another developer

For a fresh Talo project, open `addons/talo/settings.cfg` and set `access_key` to a gameplay key with the scopes used by the game. Keep your configured key out of version control.

| Talo resource | Required configuration |
| --- | --- |
| Fastest Runs leaderboard | Internal name `fastest-runs`. Ascending, with unique entries. |
| Most Coins leaderboard | Internal name `most-coins`. Descending, with unique entries. |
| Gold Coins stat | Internal name `gold-coins`. Starts at zero and increases by one per finish. |
| Feedback category | Internal name `feedback`. |
| General chat | Create a public channel and set its numeric ID on `CanvasLayer → OnlinePanel → General Channel ID` in `main.tscn`. |

Enable **Players**, **Game Stats**, **Leaderboards**, and **Game Channels** read/write, plus **Events** and **Game Feedback** write. If Talo Continuity is enabled, include **Continuity Requests** write. The HUD's coin total and best time are saved on the current device. Talo stores the online scores under the signed-in account.

## Credits

- Game design and programming by Travis Sova and Codex.
- Character model based on Valve's CS2 agent, uploaded to Sketchfab as [GENDARMERIE | CS2 Agent Model Mask](https://sketchfab.com/3d-models/gendarmerie-cs2-agent-model-mask-8038371f5fec48618e2e768eccd1012f). The bundled model metadata credits 6lucius and lists CC BY 4.0.
- Online services by [Talo](https://github.com/TaloDev/godot). Discord Rich Presence integration by [vaporvee](https://docs.vaporvee.com/discord-rpc-godot/).
- Soundtrack files are listed in `assets/music/` and are provided by [NCS](https://ncs.io/).

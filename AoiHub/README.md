# Aoi Hub v1.8.0

A macOS-inspired glass UI with familiar Windows-style title-bar controls and offline reference tools for Roblox experiences you own or are authorized to develop.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the complete contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Stop**, then **Play** to start the latest version.

## Logo

The supplied logo is `logo.jpg`. The script references Roblox asset ID `114908928388682` using a Roblox thumbnail URI. The experience must be allowed to display that image asset.

## Window controls

- **Minimize (—):** smoothly tucks the window away and shows the floating logo.
- **Close (×):** hides the visible window and returns to the floating logo. It does **not** destroy the ScreenGui, stop the LocalScript, or reset UI state.
- **Floating logo:** a compact 42×42 square launcher that restores the window and hides itself while the window is open. Drag it to reposition it; it only grows slightly to 46×46 while dragging.
- **RightShift:** toggles between the window and floating launcher.

## Offline Game Tools

The **Game Tools** tab contains reference-only calculators based on the checked-in AnimePixelLegends dump:

- **Gear Calculator:** estimates next upgrade cost and salvage gems / ore from rarity and current level.
- **Skill Tree XP Planner:** estimates earned skill points and XP remaining to the next point.
- **Story Level Guide:** looks up reference map level by chapter and difficulty.
- **Auto-Salvage Safety Guide:** explains grade thresholds and destructive behavior without controlling the game's setting.

These tools use manual inputs and local calculations. They do not read player inventory, change game data, fire remotes, or automate gameplay. The dump is a snapshot and may not match later game updates.

## Appearance and motion

- Graphite glass / macOS-inspired visual style
- Compact Windows-style title-bar controls: 32×28 rounded-rectangle minimize and close buttons, centered vertically
- Compact 42×42 square launcher with subtle 46×46 drag feedback and smooth fade / spring-like transitions
- Soft hover feedback on compact title-bar buttons
- No Dynamic Island or persistent status capsule

## Included

- Dashboard, Modules, Settings, Logs, About and Game Tools tabs
- Draggable floating launcher
- Session activity log and example local toggles
- Responsive window sizing

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Use it in Roblox Studio, and connect gameplay features only to server-validated systems in your own experience.

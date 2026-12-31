# Aoi Hub v2.0.0

A graphite-glass Roblox Studio LocalScript with a focused Smart Guide. The interface is simplified to **Dashboard**, **Smart Guide** and **About**; example modules, duplicate preference toggles and the separate activity-log page have been removed.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the complete contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Stop**, then **Play** to start the latest version.

## Logo and window controls

- The script references Roblox image asset ID `114908928388682`.
- **Minimize (—)** hides the window and shows the floating logo.
- **Close (×)** also hides the visible window; it does not destroy the ScreenGui, stop the LocalScript, or reset the UI state.
- The floating launcher is **42×42**, grows slightly to **46×46** while dragging, and can be repositioned.
- **RightShift** toggles the window.
- The graphite / blue styling, fade and spring-like transitions are retained.

## Smart Guide — live calculations

The Smart Guide recalculates as soon as a value is edited. There are no separate Calculate buttons.

- **Story Progress:** enter chapter (1–13), difficulty (1–4) and player level. Aoi shows the map-level reference from the dump and whether the entered level is below or at/above that reference. The comparison is informational, not a combat-power guarantee. Abyss is listed as World 2 only.
- **Gear Planner:** enter rarity (1–8) and current gear level (0–10). Aoi estimates the next upgrade cost and salvage gems / ore using the dump formulas.
- **Skill Tree Planner:** enter total Skill XP. Aoi estimates earned points (up to 12) and XP remaining to the next point. The player level is shared with Story Progress; the dump lists level 80 as the unlock level.

A compact safety note is retained: the dump's Auto-Salvage warning says Limited / Secret, crafted items, gifts and perfect X-grade gear are protected. Aoi Hub does not control Auto-Salvage.

## Data and limits

All calculations are local and use values entered by the player plus static formulas from the checked-in AnimePixelLegends dump. Aoi Hub does **not** read live inventory or player data, change game settings, invoke remotes, or automate combat, farming, quests, raids or teleporting. The dump is a snapshot and may differ from later game updates.

## Included

- Dashboard with a direct Smart Guide shortcut
- Three live planners in one scrollable page
- About / version information
- Draggable floating launcher and responsive window sizing
- Compact Windows-style minimize and close controls

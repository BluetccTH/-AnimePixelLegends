# Aoi Hub v2.2.0

Aoi Hub uses a cute anime-inspired pastel style: airy blue, soft lavender and sakura-pink details, gentle sparkles and subtle hover motion. The interface keeps only two destinations: **Dashboard** and **Smart Guide**.

## Running version

- The title bar shows the exact **running LocalScript build**, for example `RUNNING · v2.2.0`.
- The version label and startup output use the same `SCRIPT_VERSION` constant.
- This is an embedded build label, **not a live GitHub check**. A LocalScript running in another experience cannot safely verify the repository release by itself. Compare the displayed build with the version at the top of this README / the current repository file.
- A genuine online update check would require a server-side endpoint in an experience you own, with the server retrieving the release version and passing that result to the client.

## Install in Roblox Studio

1. Open a Roblox experience you own or are authorized to develop in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the complete contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Stop**, then **Play** to start the updated build.

## Look and window controls

- Pastel blue / lavender / sakura-pink palette, rounded cards and softer contrast.
- Small stars and a heart shimmer in the title bar; the Dashboard has one tiny pulsing star.
- Buttons and the floating logo have subtle scale / color hover transitions.
- The floating logo remains **42×42**, grows slightly to **46×46** while dragging, and can be repositioned.
- **Minimize (—)** and **Close (×)** both hide the window and return to the floating launcher. They do not destroy the ScreenGui or stop the LocalScript.
- **RightShift** toggles the window.

## Smart Guide — live calculations

Edit a value and Aoi recalculates immediately. There are no separate Calculate buttons.

- **Story Progress:** chapter (1–13), difficulty (1–4) and player level; shows the dump's map-level reference and the level gap. This is informational, not a combat-power recommendation. Abyss is listed as World 2 only.
- **Gear Planner:** rarity (1–8) and gear level (0–10); estimates next upgrade cost and salvage gems / ore.
- **Skill Tree Planner:** total Skill XP; estimates earned points (up to 12) and XP to the next point. Player level is shared with Story Progress; the dump lists level 80 as the unlock level.
- Values entered in the Smart Guide are remembered while switching between Dashboard and Smart Guide during the current session.

The Auto-Salvage warning remains as a safety note. Aoi Hub does not control the game's Auto-Salvage setting.

## Automation boundaries

Aoi Hub automates only local calculations, validation and recommendations. It does **not** automate gameplay actions such as farming, combat, raid/quest progression, teleporting or clicking gameplay controls. It does not read live inventory or player data, change game settings, invoke remotes, or load external code.

## What was removed

- Placeholder Modules page and unused demo toggles
- Duplicate Settings page and repeated player footer
- Separate Logs and About pages
- Manual Calculate buttons

## Data limits

Calculations use player-entered values plus static formulas from the checked-in AnimePixelLegends dump. The dump is a snapshot and may differ from later game updates.

## Included

- Minimal Dashboard and Smart Guide navigation
- Three live planners in one scrollable page
- Running LocalScript version indicator
- Session-only Smart Guide input memory
- Draggable floating launcher and responsive window sizing
- Compact Windows-style minimize and close controls
- Local, non-invasive animations

# Aoi Hub v2.8.1

Aoi Hub keeps the existing Dashboard, Smart Guide and My Toolkit layout, now using one consistent Midnight Blue / Blue-Black theme with brighter, clearer text and controls.

## What's new in v2.8.1

- **52×29 map detail:** rebuilt all seven area masks from the source 104×58 Shared.WorldGrid data using 2×2 occupancy aggregation.
- **POI radius data:** all 51 points of interest now show their source Shared.World interaction radius together with X/Y coordinates.
- **Lower rendering overhead:** contiguous walkable runs replace hundreds of individual land and empty-water tile frames.
- Existing Aoi Hub navigation, Thai / English support, area selection and all 13 Story chapters remain in the same Map Guide page.
- The third Map Guide mode retains the 29-entry Map Catalog from `Shared.Equip.Maps`, with Story, boss-set and World 2 filters.
- Static reference only; no live location tracking, teleporting, in-game menu actions or Remote calls.

## What's new in v2.8.0

- **Map Catalog:** added the full `Shared.Equip.Maps` index with 29 entries: 9 Story maps, 16 boss sets and 4 World 2 maps.
- **Catalog filters:** filter all entries, Story maps, bosses or World 2 maps.
- **Drop and tier references:** Story maps show their source tier and fragment name; boss entries show limited / boss / elemental tags; World 2 maps show the source Mythic value.
- **Map Guide:** kept inside the existing Aoi Hub UI and Midnight Blue theme; no separate or third-party interface is used.
- The previous area map and Story route views remain available, including 7 area layouts, 51 points of interest, 13 chapters and 65 stage records.

## What's new in v2.7.0

- **Map Guide:** added a new page inside the existing Aoi Hub UI; no separate or third-party interface is used.
- **Seven area layouts:** Village, Battle Gates, Pet Garden, Market, Rewards Plaza, Raid Hall and Guild Hall.
- **Interactive points of interest:** select numbered map markers or the location list to inspect source labels, action categories and 2D map coordinates.
- **Story route index:** includes all 13 chapters across World 1 and World 2, with all five stage names and descriptions per chapter.
- **Source-derived map preview:** the original compact view uses static `Shared.WorldGrid` data; map detail was upgraded to 52×29 in v2.8.1.
- **Data boundaries:** the dump provides 2D layouts for the seven hub areas and stage text for Story; it does not provide verified 3D world coordinates for the 13 Story maps. The UI does not invent them.
- The map page is informational only. It does not teleport, open in-game menus, track live player position, or call game remotes.

## What's new in v2.6.1

- **Sharper accent hierarchy:** bright sky-blue is now reserved for headings and decorative highlights; deeper blue is used for action buttons.
- **Status readability:** redeemed and close-window states use darker colored surfaces so white labels remain clear.

## What's new in v2.6.0

- **One unified blue-black theme:** removed the white / light appearance mode. The app now uses deep navy backgrounds, dark blue cards, blue borders and vivid blue accents throughout.
- **Clearer contrast:** primary text is near-white, secondary text is cool light blue, and success / warning / error states use distinct high-visibility colors.
- **Consistent surfaces:** window, header, sidebar, cards, input fields, buttons and gradients all follow the same palette.
- **Simplified title bar:** removed the theme toggle because the app now has one fixed theme; language switching remains available.
- Existing navigation, Team Builder, Code Tracker and Smart Guide behavior is retained.

## What's new in v2.5.0

- **My Toolkit:** added a manual Team Builder with six fighter-name slots and a Code Tracker with six code entries and redeemed / not redeemed status.
- **Session memory:** team names and code status remain while switching tabs during the current LocalScript session.
- These are manual organizers only. They do not read live inventory, redeem codes, claim rewards, invoke remotes or automate gameplay.

## What's new in v2.3.0

- **Higher text contrast:** body text, secondary labels, accent headings, success messages and warnings use darker, clearer colors against the pale surfaces.
- **Thai / English switch:** use the `✓ TH / EN` button in the title bar to switch the entire interface. Thai is the default; switch back to English at any time.
- **Translated live results:** Story map names and difficulty labels, validation messages, Gear estimates, Skill Tree progress and recommendations all follow the selected language.
- **Session preference:** selected language and Smart Guide input values remain in memory while switching between Dashboard and Smart Guide during the current session.
- The running-version pill shows the LocalScript build currently embedded in the script.
- The title bar keeps the language switch beside the running-version indicator.

## Install in Roblox Studio

1. Open a Roblox experience you own or are authorized to develop in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the complete contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Stop**, then **Play** to start the updated build.

## Language support

- **ไทย:** เมนู คำอธิบาย ป้ายช่องกรอก คำแนะนำ และผลคำนวณหลักจะแสดงเป็นภาษาไทย
- **English:** switches the same interface and live calculation results back to English.
- The selected language is stored for the current play session only; restarting the LocalScript returns to Thai by default.

Some familiar in-game terms such as Story, Gear, Skill Tree, Gems, Ore and rarity names are retained or transliterated where that makes the UI easier to recognize.

## Look and window controls

- Unified Midnight Blue / Blue-Black palette; there is no white or light theme.
- Deep navy app background, dark blue cards, cool blue borders and vivid blue action accents.
- Near-white primary text and high-contrast pale-blue secondary labels.
- Green success, amber warning and rose-red error colors remain visually distinct.
- Rounded cards, subtle blue gradients and gentle sparkles.
- The floating logo remains **42×42**, grows slightly to **46×46** while dragging, and can be repositioned.
- **Minimize (—)** and **Close (×)** both hide the window and return to the floating launcher.
- **RightShift** toggles the window.

## Smart Guide — live calculations

Edit a value and Aoi recalculates immediately. There are no separate Calculate buttons.

- **Story Progress:** chapter (1–13), difficulty (1–4) and player level; shows the dump's map-level reference and the level gap. This is informational, not a combat-power recommendation. Abyss is listed as World 2 only.
- **Gear Planner:** rarity (1–8) and gear level (0–10); estimates next upgrade cost and salvage Gems / Ore.
- **Skill Tree Planner:** total Skill XP; estimates earned points (up to 12) and XP to the next point. Player level is shared with Story Progress; the dump lists level 80 as the unlock level.

The Auto-Salvage warning remains a safety note. Aoi Hub does not control the game's Auto-Salvage setting.

## My Toolkit

- **Team Builder:** enter up to six fighter names manually and track the filled slots. The tool does not inspect the live team or inventory.
- **Code Tracker:** keep up to six code strings and mark each as redeemed or not redeemed. It does not fetch current codes, copy to the clipboard, redeem them, or claim rewards.
- Team and code data are stored in memory for the current LocalScript session only.

## Map Guide

Open **Map Guide** in the Aoi Hub sidebar.

### Map Areas

The source dump's `ReplicatedStorage.Shared.World` defines a 1672×941 2D layout, seven area keys, spawn markers and named points. The added UI displays:

- Village (hub)
- Battle Gates (play)
- Pet Garden (pets)
- Market
- Rewards Plaza
- Raid Hall
- Guild Hall

The terrain preview uses a 52×29 mask derived from the source 104×58 `Shared.WorldGrid` binary grid by marking an output cell as walkable when any cell in its corresponding 2×2 source block is walkable. Location markers use the original `Shared.World` X/Y values. The selected point card identifies whether the source classifies the point as a route (`go`), menu/activity reference (`open`) or upcoming/closed point (`soon`), and shows its source interaction radius (`r`).

These are **2D map-layout coordinates**, not Roblox `Vector3` coordinates.

### Map Catalog

The Catalog view uses `ReplicatedStorage.Shared.Equip.Maps` and displays all source entries:

- **Story / MapOrder:** 9 areas, tiers 1–9, and their fragment names.
- **BossSets:** 16 boss entries, including the limited VOID and SKELETON KNIGHT sets and elemental boss identifiers.
- **World2Sets:** 4 areas (SKY DUNGEON, CURSED STATION, MONSTER VILLAGE and ANT NEST), tier 11, with the source Mythic value 0.845.

Use the filter buttons to switch between all entries, Story, bosses and World 2. This is a reference catalog; it does not start a boss fight, claim rewards or change the player's equipment.

### Story Chapters

The Story view contains all 13 chapters from `ReplicatedStorage.Shared.Story.Chapters`, including the original chapter map ID, mob-set key, chapter intro and all five stage titles/descriptions. World 2 chapters are SKY DUNGEON, CURSED STATION, MONSTER VILLAGE and ANT NEST.

The dump states three waves per stage, five stages per chapter and `LevelPerMap = 10`. The Story map entries do not include verified 3D map positions, so this page shows the chapter/stage sequence rather than fabricated coordinates.

## Automation boundaries

Aoi Hub automates only local calculations, input validation and recommendations. It does **not** automate gameplay actions such as farming, combat, raid / quest progression, teleporting or clicking gameplay controls. It does not read live inventory or player data, change game settings, invoke remotes or load external code.

## Third-party source review

The supplied Mystrix Hub loader remains a separate upstream reference. It is obfuscated and is not embedded or executed by Aoi Hub. See [INTEGRATION_REVIEW.md](./INTEGRATION_REVIEW.md) for the review and integration decision.

## Data limits

Calculations use player-entered values plus static formulas from the checked-in AnimePixelLegends dump. The dump is a snapshot and may differ from later game updates. The displayed version is an embedded build label, not a live GitHub update check.

## Included

- Thai / English UI switch
- Unified Midnight Blue / Blue-Black theme
- High-contrast typography and color-coded status states
- Dashboard, Smart Guide, My Toolkit and Map Guide navigation
- Manual six-slot Team Builder
- Manual six-entry Code Tracker
- Three live planners in one scrollable page
- Seven interactive area layouts with 51 source-defined points
- Thirteen Story chapters with 65 stage records
- Complete 29-entry Equip map / boss catalog with filters
- Running LocalScript version indicator
- Session-only Smart Guide input memory and language selection
- Draggable floating launcher and compact Windows-style window controls

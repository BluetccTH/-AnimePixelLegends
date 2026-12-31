# Aoi Hub — Safe Haven Only v3.0.1

Aoi Hub has been simplified to one focused page: **Safe Haven**. The previous Dashboard, Smart Guide, My Toolkit, Map Guide, Story catalog, code tracker and team planner have been removed from this build.

## Features

- **Fly:** move with WASD, hold Space to rise, and hold Ctrl to descend.
- **Walk Speed:** configurable from 16 to 100.
- **Jump Power:** configurable from 50 to 150.
- **Fly Speed:** configurable from 20 to 120.
- **Player ESP:** local player outline, display name and distance label. The highlight can be seen through walls.
- **Player Locator:** list players in the current server and teleport near the selected player.
- **Original Aoi Hub logo:** restored in the window header and floating launcher.
- **No admin login prompt:** with `ACCESS_MODE = "ALL_PLAYERS"`, all players in the experience see the system as ready and can use the menu directly. The short client/server ready handshake is an internal game connection, not an owner approval prompt.
- **Midnight Blue UI:** compact dark blue / black interface with high-contrast labels and controls.
- **RightShift:** show or hide the menu.

## Important permission boundary

This project does **not** bypass permissions or unlock features in other Roblox experiences.

The experience owner/developer must install the server script in their own experience. The server script contains:

`ACCESS_MODE = "ALL_PLAYERS"`

With this setting, every player in **that experience** can use Safe Haven. To restrict it to the creator / group owner, change it to:

`ACCESS_MODE = "CREATOR_ONLY"`

This is a public game feature chosen by the experience owner, not a client-side bypass. The LocalScript by itself cannot create server permission, and it will not work as an executor script in a game that has not installed the matching server script.

## Install

1. Open your own Roblox experience or one you are authorized to develop.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Create a **LocalScript** named `AoiSafeHaven`.
4. Copy [AoiHub.client.lua](./AoiHub/AoiHub.client.lua) into it.
5. In **ServerScriptService**, create a regular **Script** named `AoiHubAdmin`.
6. Copy [AoiHubAdmin.server.lua](./AoiHub/ServerScriptService/AoiHubAdmin.server.lua) into it.
7. Keep `ACCESS_MODE = "ALL_PLAYERS"` to let all players in your own experience use the features. Change to `CREATOR_ONLY` to restrict access.
8. Press **Stop**, then **Play**.

## Safety and behavior

- All movement values have server-side bounds.
- Server actions are checked against the configured access mode on every request.
- Movement updates and teleport requests are rate-limited.
- ESP visuals are created locally for the current user only.
- Teleport moves the caller near a player who is currently in the same server.
- ESP and teleport only work with players and characters replicated in the current experience.
- There is no executor API, remote code loader, game dump hook, or third-party hub dependency.

## Repository

- [LocalScript](./AoiHub/AoiHub.client.lua)
- [ServerScript](./AoiHub/ServerScriptService/AoiHubAdmin.server.lua)

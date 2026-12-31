# Aoi Hub

A dark blue developer/admin utility UI for Roblox experiences you own or administer.

## Included

- **Fly:** WASD to move, Space to rise, Ctrl to descend. Fly speed is limited to 20–120.
- **Movement:** Walk Speed 16–100 and Jump Power 50–150.
- **Player ESP / X-Ray:** Highlight characters through geometry, with display name, username and distance.
- **Player Teleport:** Lists players in the current server and teleports the authorized user beside the selected player.
- **UI controls:** Floating open button, close button, and RightShift toggle. The UI scales to the current viewport.

## Installation

1. Add AoiHub/AoiHub.client.lua as a LocalScript under StarterPlayer > StarterPlayerScripts.
2. Add AoiHub/AoiHubAdmin.server.lua as a Script under ServerScriptService.
3. Test in Roblox Studio using Start Server with at least two players.

The server script creates AoiHubAdminEvent automatically. Do not create a second RemoteEvent with the same name.

## Authorization

The server controller is intentionally permission-checked. By default, the experience creator of a user-owned experience and the UserIds in ALLOWED_USER_IDS can use the controls.

Open AoiHubAdmin.server.lua and edit:

- ALLOW_GAME_CREATOR = true to allow the user who owns a user-owned experience.
- ALLOWED_USER_IDS = { [123456789] = true } to add trusted admins or testers.
- ALLOW_ALL_PLAYERS = true only when every player in your own experience should be able to use these tools.

For a group-owned experience, add the individual admin UserIds to ALLOWED_USER_IDS.

## Notes

- This is an in-experience developer/admin tool, not an executor script for modifying experiences owned by someone else.
- The server validates movement values, fly input and teleport targets. ESP visuals are drawn locally for the authorized client.
- The client UI keeps the Aoi Hub dark-blue theme and can be minimized without destroying the interface.

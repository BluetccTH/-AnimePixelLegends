# Aoi Hub

A dark-blue standalone Roblox LocalScript for an experience you own or administer.

## Features

- **Fly:** WASD to move, Space to rise, Ctrl to descend. Fly speed: 20–120.
- **Movement:** Walk Speed: 16–100; Jump Power: 50–150.
- **Player ESP / X-Ray:** Local Highlight through geometry with display name, username and distance.
- **Player Teleport:** Current-server player list and local teleport beside the selected player.
- **UI:** Floating open button, close button, RightShift toggle, and viewport scaling.

## Single-file installation

1. Open Roblox Studio and open your own experience.
2. Put `AoiHub/AoiHub.client.lua` in `StarterPlayer > StarterPlayerScripts` as a **LocalScript**.
3. Press Play to test.

No additional RemoteEvent or ServerScript is required for this standalone edition.

## Important limitations

This is a client-side utility for an experience you own or administer. The server may override WalkSpeed/JumpPower, reject client movement, or correct a client-side teleport. A LocalScript cannot provide server-authoritative multiplayer permissions or guarantee these changes against server validation. For production multiplayer controls, use server-side validation.


# Aoi Hub — Premium UI Only

A standalone Roblox LocalScript with a polished dark-blue interface.

## UI Features

- Premium midnight-blue dashboard with cyan and cobalt accents.
- Aoi Hub logo in the header and floating reopen button.
- The Hero medallion loads the current local player's Roblox avatar using that client's UserId.
- Each client sees only its own avatar in its own PlayerGui; the avatar is not broadcast to other players.
- Hero caption shows the local player's display name and username.
- Hero banner, visual identity palette, and window-control guide cards.
- Ready status indicator with a subtle pulse effect.
- Close button and floating reopen button.
- RightShift shortcut to show or hide the UI.
- Draggable main window and floating logo (mouse and touch).
- Mouse and touch positions are converted to the ScreenGui coordinate space before dragging.
- The mouse is not locked, warped, or reassigned by the script.
- Responsive scaling and open/close/hover animations.

## Install

1. Open the experience in Roblox Studio.
2. Insert a **LocalScript** into `StarterPlayer > StarterPlayerScripts`.
3. Paste `AoiHub/AoiHub.client.lua`.
4. Press Play.

This UI-only build does not include gameplay features, character controls, player scanning, teleportation, RemoteEvents, or server scripts.

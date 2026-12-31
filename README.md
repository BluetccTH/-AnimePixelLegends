# Aoi Hub — Premium UI Only

A standalone Roblox LocalScript with a polished dark-blue interface.

## UI Features

- Premium midnight-blue dashboard with cyan and cobalt accents.
- Aoi Hub logo in the header and floating reopen button.
- The Hero medallion loads the current local player's Roblox avatar using that client's UserId.
- Each client sees only its own avatar in its own PlayerGui.
- Hero banner, visual identity palette, and window-control guide cards.
- Ready status indicator with a subtle pulse effect.
- Close button and floating reopen button.
- RightShift shortcut to show or hide the UI.
- Draggable main window and floating logo (mouse and touch).
- Floating logo drag preserves the exact point grabbed; the icon follows the pointer delta without snapping or moving the pointer.
- The script does not continuously fight with the experience's camera controller for MouseBehavior.
- ScreenInsets.None provides a full-screen coordinate origin for pointer alignment.
- Rounded outer window, soft shadow, and rounded cards.
- Responsive scaling and open/close/hover animations.

## Install

1. Open the experience in Roblox Studio.
2. Insert a **LocalScript** into `StarterPlayer > StarterPlayerScripts`.
3. Paste `AoiHub/AoiHub.client.lua`.
4. Press Play.

This UI-only build does not include gameplay features, character controls, player scanning, teleportation, RemoteEvents, or server scripts.

# Aoi Hub v1.6.0

A macOS-inspired glass UI with familiar Windows-style title-bar controls for Roblox experiences you own or are authorized to develop.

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
- **Floating logo:** restores the window and hides itself while the window is open. Drag it to reposition it.
- **RightShift:** toggles between the window and floating launcher.

## Appearance and motion

- Graphite glass / macOS-inspired visual style
- Familiar Windows-style title bar with minimize and close buttons
- Red close-button hover state; neutral minimize-button hover state
- Smooth fade, scale and spring-like launcher transitions
- No Dynamic Island or persistent status capsule

## Included

- Dashboard, Modules, Settings, Logs and About tabs
- Draggable floating launcher
- Session activity log and example local toggles
- Responsive window sizing

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Use it in Roblox Studio, and connect gameplay features only to server-validated systems in your own experience.

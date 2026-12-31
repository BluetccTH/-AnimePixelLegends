# Aoi Hub v1.4.0

A macOS-inspired Luau LocalScript UI framework for Roblox experiences you own or are authorized to develop.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the complete contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Stop**, then **Play** to start the latest version.

## Logo

The supplied logo is `logo.jpg`. The script references Roblox asset ID `114908928388682` using a Roblox thumbnail URI. The experience must be allowed to display that image asset.

## Controls

- **Red macOS button:** close the Aoi Hub window; the floating logo appears.
- **Yellow macOS button:** minimize the window; the floating logo appears.
- **Green macOS button:** expand / restore the window size.
- **Floating logo:** opens the window and hides itself while the window is open; it can be dragged when visible.
- **RightShift:** toggles the window.

## Motion and appearance

- Graphite glass / macOS-inspired window styling
- Smooth window fade and scale/slide transitions when opening and closing
- Spring-like floating-logo pop-in when the app closes
- Hover animations on the macOS traffic-light controls
- No persistent Dynamic Island or status capsule overlay

## Included

- macOS traffic-light window controls
- Dashboard, Modules, Settings, Logs and About tabs
- Draggable floating launcher
- Session activity log and example local toggles
- Responsive window sizing

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Use it in Roblox Studio, and connect gameplay features only to server-validated systems in your own experience.

# Aoi Hub v1.3.0

A macOS-inspired Luau LocalScript UI framework for Roblox experiences you own or are authorized to develop.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the complete contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Stop**, then **Play** to start the newest version.

## Logo

The supplied logo is `logo.jpg`. The script currently references Roblox asset ID `114908928388682` using a Roblox thumbnail URI. The experience must be allowed to display that image asset.

## Controls

- **Red macOS button:** close the Aoi Hub window and show the floating logo.
- **Yellow macOS button:** minimize the window to the floating logo.
- **Green macOS button:** expand / restore the window size.
- **Floating logo:** opens the window; it hides while the window is open.
- **RightShift:** toggles the window.
- **Dynamic Island:** tap the capsule to expand or collapse its status details.
- Drag the floating logo to reposition it.

## Included

- Graphite glass / macOS-inspired window styling
- macOS traffic-light window controls
- Expandable Aoi Dynamic Island status capsule
- Dashboard, Modules, Settings, Logs and About tabs
- Draggable floating launcher
- Session activity log and example local toggles
- Responsive window sizing

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Use it in Roblox Studio, and connect gameplay features only to server-validated systems in your own experience.

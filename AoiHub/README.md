# Aoi Hub v1.5.0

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

- **Single amber button in the title bar:** minimize the window; it does not destroy the UI or reset its state.
- **Floating logo:** opens the minimized window and hides itself while the window is open. Drag it to reposition it.
- **RightShift:** toggles between the open window and the floating launcher.

There is intentionally no red close/destroy button and no expand button. The app remains loaded while minimized.

## Appearance and motion

- Balanced graphite-glass / macOS-inspired window styling
- One minimize-only title-bar control
- Smooth window fade and scale/slide transitions when opening and minimizing
- Spring-like floating-logo pop-in when the app is minimized
- Hover animations and responsive window sizing
- No Dynamic Island or persistent status capsule

## Included

- Dashboard, Modules, Settings and Logs tabs
- Draggable floating launcher
- Session activity log and example local toggles
- Responsive window sizing

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Use it in Roblox Studio, and connect gameplay features only to server-validated systems in your own experience.

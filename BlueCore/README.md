# BlueCore UI Starter v1.0

A Luau LocalScript UI framework for Roblox experiences you own or are authorized to develop.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `BlueCore`.
4. Copy the contents of [BlueCore.client.lua](./BlueCore.client.lua) into that LocalScript.
5. Press **Play** to test.

## Included

- Dark navy / blue neon interface
- Dashboard, Modules, Settings, Logs and About tabs
- Draggable window
- RightShift open/close shortcut
- Floating reopen button
- Session activity log
- Example local toggles and responsive scaling

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Standard Roblox clients do not allow a LocalScript to fetch and execute arbitrary remote source with `loadstring(game:HttpGet(...))()`. Use the source in Studio, and connect gameplay features only to server-validated systems in your own experience.

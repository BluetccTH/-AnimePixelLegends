# Aoi Hub v1.1.0

A polished Luau LocalScript UI framework for Roblox experiences you own or are authorized to develop.

## Install in Roblox Studio

1. Open your Roblox experience in Roblox Studio.
2. In Explorer, open **StarterPlayer → StarterPlayerScripts**.
3. Insert a **LocalScript** named `AoiHub`.
4. Copy the contents of [AoiHub.client.lua](./AoiHub.client.lua) into that LocalScript.
5. Press **Play** to test.

## Set the supplied logo image

The logo image supplied for this project is kept in the repository at:

`BlueCore/Gs0Uq1SWYYEomzrDHSqAOsWUYBBAHzo_jod4DPE6JqgZEimasi9yhLsRLyCxG4-pM9gvgh4ZXKCHbUcmzPtoJHtqEYmix-qykAfKgWdkTvj8UB0pClQu4WO4a_8SCcC8WOnlYwy5c3tWSAQJOEMPWyQehVxuUMv0KuKa--pmcmwFe1jZlAO16ANjDtqZYeMp.jpg`

Roblox UI image properties require a Roblox image asset ID, not a raw GitHub URL.

1. In Roblox Studio, open **View → Asset Manager**.
2. Under **Images**, import the JPG from the repository.
3. Copy the uploaded image's asset ID.
4. In `AoiHub.client.lua`, set `LOGO_IMAGE` to `"rbxassetid://YOUR_IMAGE_ID"`.

Until an image ID is added, Aoi Hub displays a clean **A** monogram as the logo fallback.

## Included

- Aoi Hub branding and logo slot
- Dark navy / blue neon interface
- Dashboard, Modules, Settings, Logs and About tabs
- Draggable window
- RightShift open/close shortcut
- Floating reopen button
- Session activity log
- Example local toggles and responsive scaling

## Important

This is a Studio LocalScript source file, not a remote Executor loader. Use it in Roblox Studio, and connect gameplay features only to server-validated systems in your own experience.

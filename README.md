# Suture

A single-file Roblox UI library with a live Home dashboard, a draggable restore pill, search, themes and responsive tabs. Black is the default theme.

## Start in Roblox Studio

1. Copy [Suture.lua](Suture.lua) into a ModuleScript named `Suture` in `ReplicatedStorage`.
2. Create a LocalScript in `StarterPlayerScripts` and paste the code below.
3. Press Play. Use the minus button or Right Shift to minimize. Click or tap the pill to restore the window.

```lua
local Suture = require(game:GetService("ReplicatedStorage"):WaitForChild("Suture"))
local win = Suture:CreateWindow({ Title = "Suture" })
local tab = win:Tab("Settings", "settings")

tab:Toggle({
    Name = "Player card",
    Default = true,
    Callback = function(enabled)
        win:SetPlayerCard(enabled)
    end,
})
```

[Minimal Studio example](examples/player_panel.client.lua) · [Full control gallery](examples/demo.lua) · [Smoke test](test/selftest.lua)

## What comes with each window

- **Home** displays the player, avatar, frame rate history, ping, player count, session time and current experience. Access it with `win.Home`. The first numeric tab index now points to Home. Use tab references when switching pages.
- **Minimize** keeps the session alive. Hover over the pill on desktop for live statistics. Use `win:Hide()` and `win:Show()` from code.
- **Close** opens a confirmation dialog. Call `win:ConfirmClose()` to show it or `win:Close()` to close directly.
- **Search** matches control names after two characters. Use the arrow keys and Enter, or select a result.
- **Layout** moves the tabs above the content on narrow screens. Drag the title bar to move the window and the lower-right corner to resize.

## Add controls

Controls work directly on a tab or inside a section. Use a unique `Flag` for controls with the same name.

```lua
local appearance = tab:Section("Appearance", "Left", "palette")
appearance:Dropdown({
    Name = "Theme",
    Options = {"Black", "Graphite", "Plum", "Tide", "Pine", "Ember"},
    Default = "Black",
    Callback = function(name) Suture:SetTheme(name) end,
})
appearance:Button({
    Name = "Preview",
    Callback = function()
        Suture:Notify({ Title = "Suture", Text = "Preview ready", Duration = 3 })
    end,
})
```

The gallery also covers sliders, inputs, keybinds, color pickers, multi-select dropdowns and named profiles. To build custom cards, call `local card = win:Tab("Overview", "list"):Dashboard()` and parent content to `card("Summary", 160, 120)`. The two heights are the preferred and minimum sizes in pixels.

## Other examples

- [Standalone loader](loader.lua) downloads Suture and opens Home in environments that support HTTP and dynamic Lua loading. Use the ModuleScript setup in Studio.
- [Community card](examples/community.html) is a separate browser example for viewing a Discord invite and copying its link.

## Optional services

The gallery works in Studio with session storage. For a published experience, install the following Scripts in ServerScriptService as needed.

| Script | Purpose |
| --- | --- |
| [Profiles](examples/profiles.server.lua) | Saves gallery profiles per player using DataStoreService. Autosave uses a separate snapshot. |
| [Server directory](examples/server_directory.server.lua) | Lists participating public servers for Hop and Lowest using MemoryStoreService. Install it on every participating server. |

Server travel requires a published experience. Studio cannot verify live teleports. The window blur depends on graphics quality. The library does not enable a full-screen blur.

## Verify an installation

Run [the smoke test](test/selftest.lua) as a LocalScript in Studio. It creates a temporary 480 × 360 window, checks Home, tab navigation, the restore pill and cleanup, then prints the result to Output.

Suture Team

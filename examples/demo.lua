local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/spectre/main/Spectre.lua"))()
local win = Spectre:CreateWindow({
    Title = "Spectre", Subtitle = "Control gallery · " .. Spectre.Version,
    PlayerCard = true, ConfigName = "spectre-gallery",
})

local controls = win:Tab("Controls", "sliders")
local choices = controls:Section("Selection", "Left", "list")
local result = choices:Label({ Name = "Current selection", Value = "Head" })
choices:Dropdown({
    Name = "Hitbox", Options = { "Head", "Torso", "Nearest" }, Default = "Head",
    Callback = function(choice) result.SetValue(choice) end,
})
choices:Dropdown({
    Name = "Layers", Multi = true, Search = true,
    Options = { "Background", "Borders", "Icons", "Text", "Shadows", "Indicators" },
    Callback = function(items) result.SetValue(tostring(#items) .. " layers") end,
})
local appearance = controls:Section("Appearance", "Right", "palette")
appearance:Toggle({ Name = "Player card", Default = true, Callback = function(on) win:SetPlayerCard(on) end })
appearance:Toggle({ Name = "Background blur", Default = true, Callback = function(on) win:SetBlur(on) end })
appearance:Dropdown({ Name = "Theme", Options = { "Black", "Graphite", "Plum", "Tide", "Pine", "Ember" }, Default = "Black", Callback = function(name) Spectre:SetTheme(name) end })
appearance:Colorpicker({ Name = "Accent color", Default = Spectre.Theme.Accent, Callback = function(c) win:SetAccent(c) end })
appearance:Input({ Name = "Game name", Default = win.GameName, Callback = function(name) win:SetGameName(name) end })

local alerts = win:Tab("Notifications", "bell")
local composer = alerts:Section("Compose", "Left")
local kind = "info"
local duration = 3
composer:Dropdown({ Name = "Type", Options = { "info", "success", "warning", "error" }, Callback = function(v) kind = v end })
composer:Slider({ Name = "Duration", Min = 1, Max = 10, Step = 1, Default = 3, Suffix = " s", Callback = function(v) duration = v end })
composer:Button({ Name = "Show notification", Callback = function()
    Spectre:Notify({ Title = "Preview", Type = kind, Text = "Duration: " .. duration .. " s", Duration = duration })
end })
local stress = alerts:Section("Rapid clicks", "Right")
stress:Button({ Name = "Toggle 30 times", Callback = function()
    for i = 1, 30 do
        Spectre:Notify({ Title = "Switch", Text = i % 2 == 0 and "Off" or "On", Duration = duration })
    end
end })
stress:Button({ Name = "Send 12 notifications", Callback = function()
    for i = 1, 12 do Spectre:Notify({ Title = "Event " .. i, Text = "Capacity test", Duration = duration }) end
end })

local window = win:Tab("Window", "settings")
local nav = window:Section("Navigation", "Left")
nav:Keybind({ Name = "Window shortcut", Default = Enum.KeyCode.RightShift, Callback = function(k) win:SetToggleKey(k) end })
nav:Button({ Name = "Collapse to title bar", Callback = function() win:Collapse(true) end })
nav:Button({ Name = "Minimize to pill", Callback = function() win:Hide() end })
nav:Divider()
nav:Paragraph({ Title = "Window controls", Text = "Drag the title bar to move. Drag the lower corner to resize. Search by control name." })
local config = window:Section("Settings", "Right")
config:Toggle({ Name = "Autosave", Callback = function(on) win:SetAutosave(on, "spectre-gallery") end })
local function configResult(ok, success)
    Spectre:Notify({ Title = "Settings", Text = ok and success or "Storage unavailable or file missing.", Type = ok and "success" or "warning" })
end
config:Button({ Name = "Save", Callback = function() configResult(win:SaveConfig("spectre-gallery"), "Saved") end })
config:Button({ Name = "Load", Callback = function() configResult(win:LoadConfig("spectre-gallery"), "Loaded") end })
config:Space(6)
config:Label({ Name = "Version", Value = Spectre.Version })
win:SelectTab(controls)

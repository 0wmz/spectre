-- Run as a LocalScript in StarterPlayerScripts or load the standalone gallery.
local module = game:GetService("ReplicatedStorage"):FindFirstChild("Suture")
local Suture = module and require(module) or loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/suture/main/Suture.lua"))()
local backend = game:GetService("ReplicatedStorage"):FindFirstChild("SutureProfiles")
local profiles = {}
local function names()
	local list = {"Autosave"}
	for name in pairs(profiles) do if name ~= "Autosave" then table.insert(list,name) end end
	table.sort(list)
	return list
end
local store = {}
function store.Save(name, encoded)
	if backend then
		local ok, saved = pcall(backend.InvokeServer, backend, "save", name, encoded)
		if not ok or not saved then return false end
	elseif type(writefile) == "function" then
		local ok = pcall(function()
			local data = table.clone(profiles)
			data[name] = encoded
			writefile("SutureProfiles.json", game:GetService("HttpService"):JSONEncode(data))
		end)
		if not ok then return false end
	end
	profiles[name] = encoded
	return true
end
function store.Load(name)
    local raw = profiles[name]
    if not raw then return nil end
    local http = game:GetService("HttpService")
    local data = http:JSONDecode(raw)
    if data.Theme == "Christmas" then
        data.Theme = "Black"
        return http:JSONEncode(data)
    end
    return raw
end
if backend then
	local ok, data = pcall(backend.InvokeServer, backend, "list")
	if ok and type(data) == "table" then profiles = data end
elseif type(readfile) == "function" then
	local ok, data = pcall(function()
		local found, raw = pcall(readfile, "SutureProfiles.json")
		if not found then raw = readfile("SpectreProfiles.json") end
		return game:GetService("HttpService"):JSONDecode(raw)
	end)
	if ok and type(data) == "table" then profiles = data end
end
local win = Suture:CreateWindow({
    Title = "Suture", Subtitle = "Control gallery · " .. Suture.Version,
    PlayerCard = true, ConfigName = "Default", Autosave = true, DeferLoad = true, ProfileStore = store,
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
appearance:Dropdown({ Name = "Theme", Options = { "Black", "Graphite", "Plum", "Tide", "Pine", "Ember" }, Default = "Black", Callback = function(name) Suture:SetTheme(name) end })
appearance:Colorpicker({ Name = "Accent color", Default = Suture.Theme.Accent, Callback = function(c) win:SetAccent(c) end })
appearance:Input({ Name = "Game name", Default = win.GameName, Callback = function(name) win:SetGameName(name) end })

local alerts = win:Tab("Notifications", "bell")
local composer = alerts:Section("Compose", "Left")
local kind = "info"
local duration = 3
composer:Dropdown({ Name = "Type", Options = { "info", "success", "warning", "error" }, Callback = function(v) kind = v end })
composer:Slider({ Name = "Duration", Min = 1, Max = 10, Step = 1, Default = 3, Suffix = " s", Callback = function(v) duration = v end })
composer:Button({ Name = "Show notification", Callback = function()
    Suture:Notify({ Title = "Preview", Type = kind, Text = "Duration: " .. duration .. " s", Duration = duration })
end })
local stress = alerts:Section("Rapid clicks", "Right")
stress:Button({ Name = "Toggle 30 times", Callback = function()
    for i = 1, 30 do
        Suture:Notify({ Title = "Switch", Text = i % 2 == 0 and "Off" or "On", Duration = duration })
    end
end })
stress:Button({ Name = "Send 12 notifications", Callback = function()
    for i = 1, 12 do Suture:Notify({ Title = "Event " .. i, Text = "Capacity test", Duration = duration }) end
end })

local window = win:Tab("Window", "settings")
local nav = window:Section("Navigation", "Left")
nav:Keybind({ Name = "Window shortcut", Default = Enum.KeyCode.RightShift, Callback = function(k) win:SetToggleKey(k) end })
nav:Button({ Name = "Collapse to title bar", Callback = function() win:Collapse(true) end })
nav:Button({ Name = "Minimize to pill", Callback = function() win:Hide() end })
nav:Button({Name="Center window", Callback=function() win:Center() end})
nav:Divider()
nav:Paragraph({ Title = "Window controls", Text = "Drag the title bar to move. Drag the lower corner to resize. Search by control name." })
local config = window:Section("Settings", "Right")
local fields = {"Theme","Accent color","Player card","Game name","Layers","Window shortcut","Duration","Type"}
local function selectFields(list)
	win.ProfileFields = {}
	for _,name in ipairs(list) do win.ProfileFields[name] = true end
end
selectFields(fields)
local profileName = "Default"
local selected = profiles.Autosave and "Autosave" or names()[1]
config:Toggle({ Name = "Autosave", Default = true, Callback = function(on) win:SetAutosave(on) end })
config:Input({Name="Profile name", Default="Default", Callback=function(v) profileName=v end})
config:Dropdown({Name="Include settings", Options=fields, Default=fields, Multi=true, Callback=selectFields})
local picker
local function updatePicker()
	if picker then picker.Destroy() end
	picker = config:Dropdown({Name="Saved profiles", Options=names(), Default=selected, Callback=function(v) selected=v end})
end
local function message(detail) Suture:Notify({Title="Profiles",Text=detail}) end
config:Button({Name="Save profile",Callback=function()
	if profileName:lower():match("^%s*autosave%s*$") then message("Autosave is reserved. Choose another name.") return end
	if win:SaveConfig(profileName) then selected=profileName updatePicker() message("Saved " .. selected)
	else message("Save failed. Use 1–40 letters, numbers, spaces or dashes.") end
end})
local function loadProfile(name)
	if not win:LoadConfig(name) then return false end
	local saved=game:GetService("HttpService"):JSONDecode(profiles[name])
	if saved.Theme then Suture:SetTheme(win.Flags.Theme) end
	if saved["Accent color"] then win:SetAccent(win.Flags["Accent color"]) end
	if saved["Player card"]~=nil then win:SetPlayerCard(win.Flags["Player card"]) end
	if saved["Game name"] then win:SetGameName(win.Flags["Game name"]) end
	if saved["Window shortcut"] then win:SetToggleKey(Enum.KeyCode[win.Flags["Window shortcut"]]) end
	if saved.Duration then duration=win.Flags.Duration end
	if saved.Type then kind=win.Flags.Type end
	return true
end
config:Button({Name="Load profile",Callback=function() message(loadProfile(selected) and "Loaded " .. selected or "Profile not found") end})
updatePicker()
if profiles.Autosave then loadProfile("Autosave") elseif profiles.Default then loadProfile("Default") end
config:Label({ Name="Storage",Value=backend and "Account" or type(writefile)=="function" and "File" or "Session" })
win:SelectTab(win.Home)

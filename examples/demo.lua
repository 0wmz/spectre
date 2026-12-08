local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/spectre/main/Spectre.lua"))()
local player = game:GetService("Players").LocalPlayer
local backend = game:GetService("ReplicatedStorage"):FindFirstChild("SpectreProfiles")
local profiles = {}
local function names()
	local list = {}
	for name in pairs(profiles) do table.insert(list,name) end
	if #list == 0 then list[1] = "Default" end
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
			writefile("SpectreProfiles.json", game:GetService("HttpService"):JSONEncode(data))
		end)
		if not ok then return false end
	end
	profiles[name] = encoded
	return true
end
function store.Load(name) return profiles[name] end
if backend then
	local ok, data = pcall(backend.InvokeServer, backend, "list")
	if ok and type(data) == "table" then profiles = data end
elseif type(readfile) == "function" then
	local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile("SpectreProfiles.json")) end)
	if ok and type(data) == "table" then profiles = data end
end
local win = Spectre:CreateWindow({
    Title = "Spectre", Subtitle = "Control gallery · " .. Spectre.Version,
    PlayerCard = true, ConfigName = "Default", Autosave = true, DeferLoad = true, ProfileStore = store,
})

local home = win:Tab("Home", "house")
local controls, alerts, window
local feed = Instance.new("ScrollingFrame")
feed.Name = "Dashboard"
feed.Size = UDim2.fromScale(1,1)
feed.BackgroundTransparency = 1
feed.BorderSizePixel = 0
feed.ScrollBarThickness = 3
feed.CanvasSize = UDim2.new()
feed.AutomaticCanvasSize = Enum.AutomaticSize.Y
feed.ZIndex = 8
feed.Parent = home.Page
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,12)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = feed

local function card(name,height,order)
    local panel = Instance.new("Frame")
    panel.Name = name
    panel.Size = UDim2.new(1,-6,0,height)
    panel.BackgroundColor3 = Color3.fromRGB(17,19,24)
    panel.BackgroundTransparency = 0.17
    panel.BorderSizePixel = 0
    panel.LayoutOrder = order
    panel.ZIndex = 9
    panel.Parent = feed
    Instance.new("UICorner",panel).CornerRadius = UDim.new(0,14)
    local border = Instance.new("UIStroke",panel)
    border.Color = Color3.fromRGB(112,122,140)
    border.Transparency = 0.77
    return panel
end
local function caption(parent,value,size,x,y,width,height,strong)
    local t = Instance.new("TextLabel")
    t.Text = value
    t.Font = strong and Enum.Font.GothamBold or Enum.Font.Gotham
    t.TextSize = size
    t.TextColor3 = strong and Color3.fromRGB(245,247,250) or Color3.fromRGB(190,198,211)
    t.Position = UDim2.fromOffset(x,y)
    t.Size = UDim2.new(width.X.Scale,width.X.Offset,0,height)
    t.BackgroundTransparency = 1
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextTruncate = Enum.TextTruncate.AtEnd
    t.ZIndex = 11
    t.Parent = parent
    return t
end
local function picture(parent,url,size)
    local img = Instance.new("ImageLabel")
    img.Image = url
    img.Size = UDim2.fromOffset(size,size)
    img.BackgroundTransparency = 1
    img.ScaleType = Enum.ScaleType.Fit
    img.ZIndex = 10
    img.Parent = parent
    return img
end
local hero = card("Player",116,1)
local wash = Instance.new("UIGradient",hero)
hero.BackgroundColor3 = Color3.fromRGB(44,48,58)
wash.Color = ColorSequence.new(Color3.fromRGB(110,124,148),Color3.fromRGB(215,222,235))
caption(hero,"WELCOME BACK",13,20,13,UDim2.new(1,-122,0,0),22,false)
caption(hero,player.DisplayName,32,18,36,UDim2.new(1,-124,0,0),42,true)
caption(hero,"@"..player.Name,16,20,80,UDim2.new(1,-120,0,0),22,false)
local avatar = picture(hero,"rbxthumb://type=AvatarBust&id="..player.UserId.."&w=150&h=150",100)
avatar.AnchorPoint = Vector2.new(1,1)
avatar.Position = UDim2.new(1,-10,1,0)

local metrics = card("LivePerformance",184,2)
local function metric(title,x,y,w)
    local width = UDim2.new(w,-12,0,0)
    local key = caption(metrics,title,13,0,y,width,18,false)
    key.Position = UDim2.new(x,16,0,y)
    local value = caption(metrics,"—",25,0,y+18,width,34,true)
    value.Position = UDim2.new(x,16,0,y+18)
    return value
end
local fpsLabel = metric("FRAME RATE",0,10,0.5)
local pingLabel = metric("NETWORK PING",0.51,10,0.49)
pingLabel.TextColor3 = Color3.fromRGB(153,220,199)
local playersLabel = metric("PLAYERS",0,122,0.33)
local timeLabel = metric("SESSION",0.34,122,0.32)
local capacity = metric("CAPACITY",0.68,122,0.32)
capacity.Text = tostring(game.Players.MaxPlayers)
local graph = Instance.new("Frame")
graph.Name = "FrameHistory"
graph.Position = UDim2.fromOffset(16,70)
graph.Size = UDim2.new(1,-32,0,42)
graph.BackgroundTransparency = 1
graph.Parent = metrics
local bars, samples = {}, {}
for i=1,32 do
    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0,1)
    bar.Position = UDim2.fromScale((i-1)/32,1)
    bar.Size = UDim2.new(1/32,-2,0,2)
    bar.BackgroundTransparency = 0.32
    bar.BorderSizePixel = 0
    bar.ZIndex = 11
    bar.Parent = graph
    Instance.new("UICorner",bar).CornerRadius = UDim.new(0,3)
    bars[i],samples[i] = bar,0
end
local place = card("Experience",84,3)
local icon = picture(place,game.GameId == 0 and Spectre:GetIcon("gamepad") or "rbxthumb://type=GameIcon&id="..game.GameId.."&w=150&h=150",52)
icon.Position = UDim2.fromOffset(14,16)
Instance.new("UICorner",icon).CornerRadius = UDim.new(0,10)
local placeName = caption(place,win.GameName or "Local place",22,78,12,UDim2.new(1,-90,0,0),32,true)
caption(place,"Place ID  "..game.PlaceId,15,78,48,UDim2.new(1,-90,0,0),24,false)
local shortcuts = card("QuickLinks",70,4)
local function shortcut(title,index,action)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1/3,-8,1,-12)
    b.Position = UDim2.new((index-1)/3,4,0,6)
    b.Text = title
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 15
    b.TextColor3 = Color3.fromRGB(238,241,246)
    b.BackgroundColor3 = Color3.fromRGB(52,58,70)
    b.BackgroundTransparency = 0.55
    b.ZIndex = 11
    b.Parent = shortcuts
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,10)
    b.Activated:Connect(action)
end
shortcut("Controls",1,function() win:SelectTab(controls) end)
shortcut("Alerts",2,function() win:SelectTab(alerts) end)
shortcut("Settings",3,function() win:SelectTab(window) end)
local frames, elapsed, started = 0,0,os.clock()
local heartbeat = game:GetService("RunService").RenderStepped:Connect(function(dt)
    frames,elapsed = frames+1,elapsed+dt
    if elapsed < 1 then return end
    local fps = math.floor(frames/elapsed+0.5)
    frames,elapsed = 0,0
    fpsLabel.Text = fps.." FPS"
    local ok,ping = pcall(player.GetNetworkPing,player)
    pingLabel.Text = ok and math.floor(ping*1000+0.5).." ms" or "—"
    playersLabel.Text = tostring(#game.Players:GetPlayers())
    local seconds = math.floor(os.clock()-started)
    timeLabel.Text = string.format("%d:%02d",math.floor(seconds/60),seconds%60)
    placeName.Text = win.GameName or "Local place"
    table.remove(samples,1)
    table.insert(samples,fps)
    local peak = math.max(60,table.unpack(samples))
    for i,bar in ipairs(bars) do
        bar.BackgroundColor3 = Spectre.Theme.Accent:Lerp(Color3.fromRGB(130,180,165),0.45)
        bar:TweenSize(UDim2.new(1/32,-2,0,math.max(2,math.round(42*samples[i]/peak))),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.42,true)
    end
end)
win.Gui.Destroying:Connect(function() heartbeat:Disconnect() end)
controls = win:Tab("Controls", "sliders")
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
appearance:Dropdown({ Name = "Theme", Options = { "Black", "Graphite", "Plum", "Tide", "Pine", "Ember", "Christmas" }, Default = "Black", Callback = function(name) Spectre:SetTheme(name) end })
appearance:Colorpicker({ Name = "Accent color", Default = Spectre.Theme.Accent, Callback = function(c) win:SetAccent(c) end })
appearance:Input({ Name = "Game name", Default = win.GameName, Callback = function(name) win:SetGameName(name) end })

alerts = win:Tab("Notifications", "bell")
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

window = win:Tab("Window", "settings")
local nav = window:Section("Navigation", "Left")
nav:Keybind({ Name = "Window shortcut", Default = Enum.KeyCode.RightShift, Callback = function(k) win:SetToggleKey(k) end })
nav:Button({ Name = "Collapse to title bar", Callback = function() win:Collapse(true) end })
nav:Button({ Name = "Minimize to pill", Callback = function() win:Hide() end })
nav:Button({Name="Center window", Callback=function() win:Center() end})
nav:Divider()
nav:Paragraph({ Title = "Window controls", Text = "Drag the title bar to move. Drag the lower corner to resize. Search by control name." })
local config = window:Section("Settings", "Right")
local fields = {"Theme","Accent color","Background blur","Player card","Game name","Layers","Window shortcut","Duration","Type"}
local function selectFields(list)
	win.ProfileFields = {}
	for _,name in ipairs(list) do win.ProfileFields[name] = true end
end
selectFields(fields)
local profileName = "Default"
local selected = "Default"
config:Toggle({ Name = "Autosave", Default = true, Callback = function(on) win:SetAutosave(on) end })
config:Input({Name="Profile name", Default="Default", Callback=function(v) profileName=v end})
config:Dropdown({Name="Include settings", Options=fields, Default=fields, Multi=true, Callback=selectFields})
local picker
local function updatePicker()
	if picker then picker.Destroy() end
	picker = config:Dropdown({Name="Saved profiles", Options=names(), Default=selected, Callback=function(v) selected=v end})
end
local function message(detail) Spectre:Notify({Title="Profiles",Text=detail}) end
config:Button({Name="Save profile",Callback=function()
	if win:SaveConfig(profileName) then selected=profileName updatePicker() message("Saved " .. selected)
	else message("Save failed. Use 1–40 letters, numbers, spaces or dashes.") end
end})
local function loadProfile(name)
	if not win:LoadConfig(name) then return false end
	local saved=game:GetService("HttpService"):JSONDecode(profiles[name])
	if saved.Theme then Spectre:SetTheme(win.Flags.Theme) end
	if saved["Accent color"] then win:SetAccent(win.Flags["Accent color"]) end
	if saved["Background blur"]~=nil then win:SetBlur(win.Flags["Background blur"]) end
	if saved["Player card"]~=nil then win:SetPlayerCard(win.Flags["Player card"]) end
	if saved["Game name"] then win:SetGameName(win.Flags["Game name"]) end
	if saved["Window shortcut"] then win:SetToggleKey(Enum.KeyCode[win.Flags["Window shortcut"]]) end
	if saved.Duration then duration=win.Flags.Duration end
	if saved.Type then kind=win.Flags.Type end
	return true
end
config:Button({Name="Load profile",Callback=function() message(loadProfile(selected) and "Loaded " .. selected or "Profile not found") end})
updatePicker()
if profiles.Default then loadProfile("Default") end
config:Label({ Name="Storage",Value=backend and "Account" or type(writefile)=="function" and "File" or "Session" })
win:SelectTab(home)

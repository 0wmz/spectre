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
	local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile("SpectreProfiles.json")) end)
	if ok and type(data) == "table" then profiles = data end
end
local win = Spectre:CreateWindow({
    Title = "Spectre", Subtitle = "Control gallery · " .. Spectre.Version,
    PlayerCard = true, ConfigName = "Default", Autosave = true, DeferLoad = true, ProfileStore = store,
})

local home = win:Tab("Home", "house")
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
    panel.BackgroundTransparency = 0.47
    panel.BorderSizePixel = 0
    panel.LayoutOrder = order
    panel.ZIndex = 9
    panel.Parent = feed
    Instance.new("UICorner",panel).CornerRadius = UDim.new(0,14)
    local border = Instance.new("UIStroke",panel)
    border.Color = Color3.fromRGB(112,174,140)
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
local hero = card("Player",142,1)
local wash = Instance.new("UIGradient",hero)
hero.BackgroundColor3 = Color3.fromRGB(24,27,33)
wash.Color = ColorSequence.new(Color3.fromRGB(110,124,148),Color3.fromRGB(215,222,235))
caption(hero,"WELCOME BACK",13,20,13,UDim2.new(1,-122,0,0),22,false)
caption(hero,player.DisplayName,32,18,36,UDim2.new(1,-124,0,0),42,true)
caption(hero,"@"..player.Name,16,20,80,UDim2.new(1,-120,0,0),22,false)
caption(hero, "Executor  "..Spectre:GetRuntimeName(),14,20,108,UDim2.new(1,-120,0,0),22,false)
local avatar = picture(hero,"rbxthumb://type=AvatarBust&id="..player.UserId.."&w=150&h=150",100)
avatar.AnchorPoint = Vector2.new(1,1)
avatar.Position = UDim2.new(1,-10,1,0)

local metrics = card("LivePerformance",234,2)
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
local playersLabel = metric("PLAYERS",0,174,0.33)
local timeLabel = metric("SESSION",0.34,174,0.32)
local capacity = metric("CAPACITY",0.68,174,0.32)
capacity.Text = tostring(game.Players.MaxPlayers)
local good = Color3.fromRGB(114,224,176)
local fair = Color3.fromRGB(249,198,110)
local poor = Color3.fromRGB(252,129,138)
local function fpsColor(value)
    if value >= 55 then return good end
    if value >= 30 then return fair end
    return poor
end
local graph = Instance.new("Frame")
graph.Name = "FrameHistory"
graph.BackgroundTransparency = 1
graph.Position = UDim2.fromOffset(48,85)
graph.Size = UDim2.new(1,-68,0,54)
graph.Parent = metrics
local ceilingLabel
for _,level in ipairs({0,0.5,1}) do
    local rule = Instance.new("Frame")
    rule.Size = UDim2.new(1,0,0,1)
    rule.Position = UDim2.fromScale(0,level)
    rule.BorderSizePixel = 0
    rule.BackgroundColor3 = Color3.fromRGB(187,198,205)
    rule.BackgroundTransparency = 0.82
    rule.ZIndex = 10
    rule.Parent = graph
    if level ~= 0.5 then
        local label = caption(graph,level == 0 and "60" or "0",12,-34,0,UDim2.fromOffset(30,0),16,false)
        label.AnchorPoint = Vector2.new(0,0.5)
        label.Position = UDim2.new(0,-34,level,0)
        if level == 0 then ceilingLabel = label end
    end
end
caption(graph,"30s ago",12,0,58,UDim2.fromScale(0.5,0),18,false)
local nowLabel = caption(graph,"Now",12,0,58,UDim2.fromScale(0.5,0),18,false)
nowLabel.Position = UDim2.new(0.5,0,0,58)
nowLabel.TextXAlignment = Enum.TextXAlignment.Right
local segments, samples = {}, {}
local function traceMark(name)
    local mark = Instance.new("Frame")
    mark.Name = name
    mark.AnchorPoint = Vector2.new(0.5,0.5)
    mark.BorderSizePixel = 0
    mark.ZIndex = 12
    mark.Visible = false
    mark.Parent = graph
    return mark
end
for i=1,30 do segments[i] = traceMark("Segment") end
local tip = traceMark("CurrentSample")
tip.Size = UDim2.fromOffset(7,7)
Instance.new("UICorner",tip).CornerRadius = UDim.new(1,0)
local function drawHistory()
    local latest = samples[#samples]
    if not latest then return end
    local maximum = 60
    for _,sample in ipairs(samples) do maximum = math.max(maximum,math.ceil(sample.fps/30)*30) end
    ceilingLabel.Text = tostring(maximum)
    local size = graph.AbsoluteSize
    local previous
    for i,sample in ipairs(samples) do
        local point = Vector2.new(size.X*(1-(latest.time-sample.time)/30),size.Y*(1-sample.fps/maximum))
        if previous then
            local delta = point-previous
            local line = segments[i-1]
            line.BackgroundColor3 = fpsColor(sample.fps)
            line.Position = UDim2.fromOffset((point.X+previous.X)/2,(point.Y+previous.Y)/2)
            line.Size = UDim2.fromOffset(delta.Magnitude+0.5,2)
            line.Rotation = math.deg(math.atan2(delta.Y,delta.X))
            line.Visible = true
        end
        previous = point
    end
    for i=math.max(1,#samples),#segments do segments[i].Visible = false end
    tip.Position = UDim2.fromOffset(previous.X,previous.Y)
    tip.BackgroundColor3 = fpsColor(latest.fps)
    tip.Visible = true
end
graph:GetPropertyChangedSignal("AbsoluteSize"):Connect(drawHistory)
local place = card("Experience",148,3)
local icon = picture(place,game.GameId == 0 and Spectre:GetIcon("gamepad") or "rbxthumb://type=GameIcon&id="..game.GameId.."&w=150&h=150",52)
icon.Position = UDim2.fromOffset(14,16)
Instance.new("UICorner",icon).CornerRadius = UDim.new(0,10)
local placeName = caption(place,win.GameName or "Local place",22,78,12,UDim2.new(1,-90,0,0),32,true)
caption(place,"Place ID  "..game.PlaceId,15,78,48,UDim2.new(1,-90,0,0),24,false)
local teleport = game:GetService("TeleportService")
local function notice(message) Spectre:Notify({Title="Server",Text=message}) end
local idBox = Instance.new("TextBox")
idBox.Size = UDim2.new(1,-28,0,32)
idBox.Position = UDim2.fromOffset(14,148)
idBox.BackgroundTransparency = 0.6
idBox.BackgroundColor3 = Color3.fromRGB(30,33,40)
idBox.TextColor3 = Color3.fromRGB(230,232,237)
idBox.Font = Enum.Font.Gotham
idBox.TextSize = 14
idBox.TextEditable = false
idBox.ClearTextOnFocus = false
idBox.Text = game.JobId
idBox.Visible = false
idBox.ZIndex = 12
idBox.Parent = place
Instance.new("UICorner",idBox).CornerRadius = UDim.new(0,8)
local function showId()
    if game.JobId == "" then notice("No server ID in this session.") return end
    if type(setclipboard) == "function" and pcall(setclipboard,game.JobId) then notice("Server ID copied.") return end
    place.Size = UDim2.new(1,-6,0,190)
    idBox.Visible = true
    idBox:CaptureFocus()
    idBox.CursorPosition = #idBox.Text+1
    idBox.SelectionStart = 1
end
local busy = false
local function travel(action)
    if game:GetService("RunService"):IsStudio() then notice("Open the published experience to switch servers.") return end
    if busy then return end
    busy = true
    local ok,result = pcall(function()
        local target = game.JobId
        if action ~= "Rejoin" then
            local directory = game.ReplicatedStorage:FindFirstChild("SpectreServerDirectory")
            local candidates
            if directory then
                candidates = directory:InvokeServer()
            else
                local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"):format(game.PlaceId)
                local fetched,body = pcall(function() return game:HttpGet(url) end)
                if not fetched then return "Server directory unavailable." end
                candidates = game:GetService("HttpService"):JSONDecode(body).data
            end
            local options = {}
            for _,server in ipairs(candidates or {}) do
                if server.id ~= game.JobId and server.playing < server.maxPlayers then table.insert(options,server) end
            end
            if #options == 0 then return "No other public server available." end
            table.sort(options,function(a,b) return a.playing < b.playing end)
            target = options[action == "Lowest" and 1 or math.random(#options)].id
        end
        teleport:TeleportToPlaceInstance(game.PlaceId,target,player)
    end)
    if not ok or result then
        busy = false
        notice(ok and result or "Unable to join the server.")
    else
        task.delay(8,function() busy=false end)
    end
end
local failure = teleport.TeleportInitFailed:Connect(function(who)
    if who == player and busy then busy=false notice("Teleport failed. Try another server.") end
end)
win.Gui.Destroying:Connect(function() failure:Disconnect() end)
for i,action in ipairs({"Rejoin","Hop","Lowest","Job ID"}) do
    local button = Instance.new("TextButton")
    button.Name = action
    button.BackgroundColor3 = Color3.fromRGB(46,51,60)
    button.BackgroundTransparency = 0.56
    button.Size = UDim2.new(0.25,-8,0,56)
    button.Position = UDim2.new((i-1)/4,4,0,84)
    button.Text = ""
    button.ZIndex = 11
    button.Parent = place
    Instance.new("UICorner",button).CornerRadius = UDim.new(0,9)
    local glyph = picture(button,Spectre:GetIcon(({"refresh-cw","plane","users","copy"})[i]),17)
    glyph.AnchorPoint = Vector2.new(0.5,0)
    glyph.Position = UDim2.new(0.5,0,0,7)
    glyph.ZIndex = 12
    local label = caption(button,action,14,0,27,UDim2.fromScale(1,0),22,false)
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.ZIndex = 12
    button.Activated:Connect(function()
        if action == "Job ID" then showId() else travel(action) end
    end)
end
local pill = win.OpenButton
local island = Instance.new("CanvasGroup")
island.Name = "SessionPreview"
island.AnchorPoint = Vector2.new(0.5,0)
island.BackgroundColor3 = Color3.fromRGB(18,20,24)
island.BackgroundTransparency = 0.18
island.BorderSizePixel = 0
island.ZIndex = 55
island.Visible = false
island.Parent = win.Gui
Instance.new("UICorner",island).CornerRadius = UDim.new(0,14)
local who = caption(island,player.DisplayName,17,14,7,UDim2.new(1,-28,0,0),23,true)
who.ZIndex = 56
local stats = caption(island,"",14,14,32,UDim2.new(1,-28,0,0),21,false)
stats.ZIndex = 56
local context = caption(island,"",13,14,56,UDim2.new(1,-28,0,0),20,false)
context.ZIndex = 56
local function layoutIsland()
    local area = win.Gui.AbsoluteSize
    local w = math.min(290,math.max(1,area.X-12))
    local pos,size = pill.AbsolutePosition,pill.AbsoluteSize
    local anchor = pos-win.Gui.AbsolutePosition
    local x = math.clamp(anchor.X+size.X/2,w/2,area.X-w/2)
    local y = anchor.Y+size.Y+5
    if y+84>area.Y then y=math.max(0,anchor.Y-89) end
    island.Size = UDim2.fromOffset(w,84)
    island.Position = UDim2.fromOffset(x,y)
end
local function previewText()
    stats.Text = fpsLabel.Text.."   ·   "..pingLabel.Text.."   ·   "..timeLabel.Text
    context.Text = playersLabel.Text.."/"..capacity.Text.." players   ·   "..(win.ActiveTab and win.ActiveTab.Name or "Home")
end
pill.MouseEnter:Connect(function()
    if not game:GetService("UserInputService").MouseEnabled or not pill.Visible then return end
    layoutIsland()
    previewText()
    island.GroupTransparency = 1
    island.Visible = true
    game:GetService("TweenService"):Create(island,TweenInfo.new(0.22),{GroupTransparency=0}):Play()
end)
pill.MouseLeave:Connect(function() island.Visible=false end)
pill:GetPropertyChangedSignal("Visible"):Connect(function() if not pill.Visible then island.Visible=false end end)
pill:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() if island.Visible then layoutIsland() end end)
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
    fpsLabel.TextColor3 = fpsColor(fps)
    if island.Visible then previewText() end
    if ok then
        local ms = ping*1000
        pingLabel.TextColor3 = ms < 90 and good or ms < 180 and fair or poor
    else
        pingLabel.TextColor3 = Color3.fromRGB(190,198,211)
    end
    local now = os.clock()
    while samples[1] and (now-samples[1].time > 30 or #samples >= 31) do table.remove(samples,1) end
    table.insert(samples,{time=now,fps=fps})
    drawHistory()
    tip.BackgroundTransparency = 0.55
    game:GetService("TweenService"):Create(tip,TweenInfo.new(0.32),{BackgroundTransparency=0}):Play()
end)
win.Gui.Destroying:Connect(function() heartbeat:Disconnect() end)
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
appearance:Dropdown({ Name = "Blur scope", Options = {"Full screen", "Window only"}, Default = "Full screen", Callback = function(scope) win:SetBlurScope(scope) end })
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
nav:Button({Name="Center window", Callback=function() win:Center() end})
nav:Divider()
nav:Paragraph({ Title = "Window controls", Text = "Drag the title bar to move. Drag the lower corner to resize. Search by control name." })
local config = window:Section("Settings", "Right")
local fields = {"Theme","Accent color","Background blur","Blur scope","Player card","Game name","Layers","Window shortcut","Duration","Type"}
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
	if saved["Blur scope"] then win:SetBlurScope(win.Flags["Blur scope"]) end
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

--!nonstrict
--[[
	Spectre  ·  v1.3.0
	Single-file interface library for Roblox executor scripts.
	Pure black theme, Lucide icons, spring animations, PC + mobile,
	floating reopen button, game-name plaque in the footer.
	X closes the UI, the minus collapses it to the floating button.

	Load:
		local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/spectre/main/Spectre.lua"))()

	Build:
		local win = Spectre:CreateWindow({
			Title    = "My Hub",
			Subtitle = "v1.0",
			GameName = "Grow a Garden",   -- footer plaque, optional
		})
		local tab = win:Tab("Main", "◈")
		local sec = tab:Section("Combat")
		sec:Toggle({ Name = "Aimbot", Flag = "aim", Default = false, Callback = print })
]]

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")
local HttpService      = game:GetService("HttpService")
local CoreGui          = game:GetService("CoreGui")
local GuiService       = game:GetService("GuiService")
local TextService      = game:GetService("TextService")

local typeof = typeof or type
local unpack = unpack or table.unpack

local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Lib = {}
Lib.Name    = "Spectre"
Lib.Version = "1.18.0"
Lib.Flags   = {}
Lib.Windows = {}
Lib.Touch   = TOUCH

-- pure black base, near-black surfaces
Lib.Theme = {
	Background  = Color3.fromRGB(0, 0, 0),
	Surface     = Color3.fromRGB(12, 12, 14),
	Surface2    = Color3.fromRGB(23, 23, 26),
	Surface3    = Color3.fromRGB(39, 39, 44),
	Stroke      = Color3.fromRGB(55, 55, 62),
	StrokeHover = Color3.fromRGB(58, 58, 64),
	Accent      = Color3.fromRGB(238, 238, 240),
	AccentDark  = Color3.fromRGB(16, 12, 28),
	Text        = Color3.fromRGB(240, 240, 245),
	SubText     = Color3.fromRGB(180, 180, 186),
	Dim         = Color3.fromRGB(139, 139, 149),
	Success     = Color3.fromRGB(92, 204, 150),
	Warning     = Color3.fromRGB(232, 178, 96),
	Error       = Color3.fromRGB(236, 104, 112),
	Shadow      = Color3.fromRGB(0, 0, 0),
}

-- ===========================================================================
-- icons
-- ===========================================================================

-- icon set (Lucide, Roblox assets)
local ICON_IDS = {
	["activity"] = "rbxassetid://94212016861936",
	["alarm-clock"] = "rbxassetid://126259032907535",
	["award"] = "rbxassetid://132740088158419",
	["badge-check"] = "rbxassetid://76078495178149",
	["ban"] = "rbxassetid://90767043015246",
	["battery"] = "rbxassetid://70765800346189",
	["bell"] = "rbxassetid://97392696311902",
	["bike"] = "rbxassetid://102930322246035",
	["bird"] = "rbxassetid://132284145117371",
	["bolt"] = "rbxassetid://102881251417484",
	["bone"] = "rbxassetid://111242153474115",
	["box"] = "rbxassetid://101768155599700",
	["boxes"] = "rbxassetid://136372617578355",
	["brush"] = "rbxassetid://127035535799640",
	["bug"] = "rbxassetid://83626408925438",
	["camera"] = "rbxassetid://79950339943067",
	["car"] = "rbxassetid://121065933462582",
	["cat"] = "rbxassetid://124252153404931",
	["chart-line"] = "rbxassetid://101833156055618",
	["check"] = "rbxassetid://93898873302694",
	["check-check"] = "rbxassetid://95183312173858",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-left"] = "rbxassetid://73780377692148",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-up"] = "rbxassetid://122444883127455",
	["circle"] = "rbxassetid://130359823580534",
	["circle-dot"] = "rbxassetid://82947033619201",
	["circle-slash"] = "rbxassetid://125206439913049",
	["clipboard"] = "rbxassetid://89601995828423",
	["clock"] = "rbxassetid://121808839832144",
	["cloud"] = "rbxassetid://121226497050352",
	["coins"] = "rbxassetid://116510979641930",
	["compass"] = "rbxassetid://115123411028382",
	["copy"] = "rbxassetid://78979572434545",
	["cpu"] = "rbxassetid://77549309870247",
	["crosshair"] = "rbxassetid://134242818164054",
	["crown"] = "rbxassetid://127843403295538",
	["database"] = "rbxassetid://126791525623846",
	["dog"] = "rbxassetid://71920105558570",
	["dollar-sign"] = "rbxassetid://127320961224019",
	["dot"] = "rbxassetid://137321056643916",
	["download"] = "rbxassetid://134814648082393",
	["droplet"] = "rbxassetid://100597455015098",
	["droplets"] = "rbxassetid://140111846025180",
	["eraser"] = "rbxassetid://133957773112410",
	["expand"] = "rbxassetid://137492887754537",
	["eye"] = "rbxassetid://100033680381365",
	["eye-off"] = "rbxassetid://135928786788378",
	["file-text"] = "rbxassetid://90496405707281",
	["fish"] = "rbxassetid://124360663785796",
	["flame"] = "rbxassetid://98218034436456",
	["flame-kindling"] = "rbxassetid://139728976917928",
	["focus"] = "rbxassetid://87493973153317",
	["folder"] = "rbxassetid://80846616596607",
	["gamepad"] = "rbxassetid://121607283959010",
	["gamepad-2"] = "rbxassetid://92483947987410",
	["gauge"] = "rbxassetid://110273524101447",
	["gem"] = "rbxassetid://112904952151156",
	["ghost"] = "rbxassetid://113822048130017",
	["gift"] = "rbxassetid://109855212076373",
	["globe"] = "rbxassetid://114238209622913",
	["hard-drive"] = "rbxassetid://88183305858463",
	["headphones"] = "rbxassetid://118833729589183",
	["heart"] = "rbxassetid://116559368303288",
	["hexagon"] = "rbxassetid://127592089339199",
	["house"] = "rbxassetid://98755624629571",
	["image"] = "rbxassetid://112751259236831",
	["info"] = "rbxassetid://124560466474914",
	["key-round"] = "rbxassetid://83619031955390",
	["keyboard"] = "rbxassetid://121474456068237",
	["laptop"] = "rbxassetid://111387063244975",
	["layout-dashboard"] = "rbxassetid://139929981863901",
	["leaf"] = "rbxassetid://119951075637174",
	["link"] = "rbxassetid://131607023382430",
	["list"] = "rbxassetid://113179976918783",
	["list-collapse"] = "rbxassetid://124505247702401",
	["lock"] = "rbxassetid://134724289526879",
	["log-out"] = "rbxassetid://84895399304975",
	["mail"] = "rbxassetid://103945161245599",
	["map"] = "rbxassetid://95107167260947",
	["map-pin"] = "rbxassetid://84279202219901",
	["maximize"] = "rbxassetid://76045941763188",
	["maximize-2"] = "rbxassetid://73085922906397",
	["medal"] = "rbxassetid://79016002264450",
	["message-square"] = "rbxassetid://83881670383280",
	["mic"] = "rbxassetid://89640799126523",
	["minimize"] = "rbxassetid://121304296213645",
	["minimize-2"] = "rbxassetid://116269596042539",
	["minus"] = "rbxassetid://118026365011536",
	["monitor"] = "rbxassetid://72664649203050",
	["moon"] = "rbxassetid://83380517901735",
	["mouse"] = "rbxassetid://73096068864710",
	["mouse-pointer-2"] = "rbxassetid://117093892862228",
	["move"] = "rbxassetid://116138709011735",
	["music"] = "rbxassetid://113343203848535",
	["navigation"] = "rbxassetid://79308213542922",
	["octagon-alert"] = "rbxassetid://140438367956051",
	["package"] = "rbxassetid://97261141732706",
	["paintbrush"] = "rbxassetid://125572663700289",
	["palette"] = "rbxassetid://86350350950064",
	["panel-left"] = "rbxassetid://97419752870313",
	["panel-left-close"] = "rbxassetid://126579818823552",
	["paw-print"] = "rbxassetid://112218825427601",
	["pipette"] = "rbxassetid://133167932934404",
	["plane"] = "rbxassetid://126985561580989",
	["plus"] = "rbxassetid://111774323017047",
	["power"] = "rbxassetid://96479131758775",
	["radar"] = "rbxassetid://138528222906635",
	["redo-2"] = "rbxassetid://70451039017914",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["rocket"] = "rbxassetid://87412317685854",
	["rotate-ccw"] = "rbxassetid://110116685948665",
	["save"] = "rbxassetid://126116963775616",
	["scan"] = "rbxassetid://123104789658180",
	["scan-eye"] = "rbxassetid://99244790601968",
	["scan-face"] = "rbxassetid://109959345069668",
	["scan-line"] = "rbxassetid://126544908146540",
	["search"] = "rbxassetid://121018724060431",
	["send"] = "rbxassetid://127751956873796",
	["server"] = "rbxassetid://92188766517878",
	["settings"] = "rbxassetid://80758916183665",
	["settings-2"] = "rbxassetid://135684703553372",
	["shield"] = "rbxassetid://110987169760162",
	["shield-alert"] = "rbxassetid://114995877719925",
	["shield-check"] = "rbxassetid://87354736164608",
	["shrink"] = "rbxassetid://90953687918880",
	["skull"] = "rbxassetid://137726256442333",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["smartphone"] = "rbxassetid://96623008834511",
	["sparkles"] = "rbxassetid://138635884129147",
	["sprout"] = "rbxassetid://100091687832508",
	["square"] = "rbxassetid://86304921356806",
	["star"] = "rbxassetid://136141469398409",
	["sun"] = "rbxassetid://110150589884127",
	["sun-medium"] = "rbxassetid://130278807964710",
	["sword"] = "rbxassetid://124448418211665",
	["swords"] = "rbxassetid://81872698913435",
	["tablet"] = "rbxassetid://128403991264386",
	["target"] = "rbxassetid://87563802520297",
	["terminal"] = "rbxassetid://106783148545356",
	["thermometer"] = "rbxassetid://106546011492311",
	["timer"] = "rbxassetid://85473888890506",
	["trash-2"] = "rbxassetid://109843431391323",
	["trending-up"] = "rbxassetid://81819858538839",
	["trophy"] = "rbxassetid://131545003268773",
	["undo-2"] = "rbxassetid://113885292059932",
	["upload"] = "rbxassetid://138212042425501",
	["user"] = "rbxassetid://81589895647169",
	["user-round"] = "rbxassetid://136485052187963",
	["users"] = "rbxassetid://115398113982385",
	["video"] = "rbxassetid://107587444636945",
	["volume-2"] = "rbxassetid://89344380902620",
	["wallet"] = "rbxassetid://132331555762628",
	["wheat"] = "rbxassetid://85261952080359",
	["wifi"] = "rbxassetid://104669375183960",
	["wind"] = "rbxassetid://114551690399915",
	["x"] = "rbxassetid://110786993356448",
	["zap"] = "rbxassetid://130551565616516",
}

local ICON_ALIASES = {
	about = "info",
	aim = "crosshair",
	aimbot = "crosshair",
	cash = "wallet",
	character = "user-round",
	colors = "palette",
	combat = "swords",
	config = "sliders-horizontal",
	configs = "sliders-horizontal",
	credits = "heart",
	defense = "shield-check",
	esp = "scan-eye",
	exploit = "terminal",
	farm = "wheat",
	farming = "sprout",
	fight = "swords",
	home = "house",
	inventory = "box",
	items = "package",
	keybinds = "keyboard",
	logs = "clipboard",
	main = "house",
	misc = "settings",
	miscellaneous = "list",
	money = "dollar-sign",
	movement = "move",
	music = "music",
	player = "user",
	players = "users",
	profile = "user-round",
	protection = "shield",
	rage = "flame",
	render = "image",
	script = "terminal",
	scripts = "terminal",
	setting = "settings",
	settings = "settings",
	shop = "coins",
	skin = "palette",
	sound = "volume-2",
	speed = "gauge",
	stats = "activity",
	teleport = "map-pin",
	teleports = "navigation",
	theme = "paintbrush",
	tools = "sword",
	utility = "settings-2",
	visual = "eye",
	visuals = "eye",
	weapon = "sword",
	weapons = "swords",
	world = "globe",
}

function Lib:GetIcon(name)
	if type(name) == "number" then
		return "rbxassetid://" .. tostring(name)
	end
	if type(name) ~= "string" or name == "" then
		return nil
	end
	if name:match("^rbxassetid://") or name:match("^rbxasset://") or name:match("^https?://") then
		return name
	end
	local key = string.lower(name)
	local direct = ICON_IDS[key]
	if direct then
		return direct
	end
	local alias = ICON_ALIASES[key]
	return alias and ICON_IDS[alias] or nil
end

-- ===========================================================================
-- primitives
-- ===========================================================================

local palettes = {
	Black = { Lib.Theme.Background, Lib.Theme.Surface, Lib.Theme.Surface2, Lib.Theme.Surface3, Lib.Theme.Stroke, Lib.Theme.Accent },
	Graphite = { Color3.fromRGB(16,18,21), Color3.fromRGB(25,28,32), Color3.fromRGB(35,39,45), Color3.fromRGB(49,55,62), Color3.fromRGB(74,82,92), Color3.fromRGB(179,213,223) },
	Plum = { Color3.fromRGB(19,14,21), Color3.fromRGB(30,23,33), Color3.fromRGB(42,32,46), Color3.fromRGB(59,45,65), Color3.fromRGB(82,65,88), Color3.fromRGB(227,185,212) },
	Ember = { Color3.fromRGB(21,15,12), Color3.fromRGB(36,26,21), Color3.fromRGB(52,37,28), Color3.fromRGB(72,52,40), Color3.fromRGB(98,71,55), Color3.fromRGB(234,194,158) },
	Pine = { Color3.fromRGB(10,17,14), Color3.fromRGB(21,34,27), Color3.fromRGB(32,48,39), Color3.fromRGB(48,70,58), Color3.fromRGB(72,98,83), Color3.fromRGB(187,213,182) },
	Tide = { Color3.fromRGB(6,18,25), Color3.fromRGB(16,34,42), Color3.fromRGB(25,50,59), Color3.fromRGB(37,70,80), Color3.fromRGB(55,98,107), Color3.fromRGB(162,221,220) },
}
palettes.Christmas = { Color3.fromRGB(2,2,3), Color3.fromRGB(12,12,15), Color3.fromRGB(25,24,28), Color3.fromRGB(47,40,44), Color3.fromRGB(81,73,63), Color3.fromRGB(234,192,151) }
local paletteKeys = { "Background", "Surface", "Surface2", "Surface3", "Stroke", "Accent" }
local surfaces = {}
local function bindSurface(inst, prop, key)
	inst[prop] = Lib.Theme[key]
	if not surfaces[inst] then
		surfaces[inst] = {}
		inst.Destroying:Connect(function() surfaces[inst] = nil end)
	end
	surfaces[inst][prop] = key
end
function Lib:SetTheme(name)
	name = ({ Grafito = "Graphite", Ciruela = "Plum" })[name] or name
	local palette = palettes[name]
	if not palette then return false end
	for index, key in ipairs(paletteKeys) do Lib.Theme[key] = palette[index] end
	for inst, props in pairs(surfaces) do
		for prop, key in pairs(props) do inst[prop] = Lib.Theme[key] end
	end
	self:SetAccent(palette[6])
	self.ThemeName = name
	for _, window in ipairs(self.Windows) do window:_season(name) end
	return true
end
Lib.ThemeName = "Black"

local bindAccent
local function make(class, props)
	local inst = Instance.new(class)
	local parent = props and props.Parent
	if props then
		for key, value in next, props do
			if key ~= "Parent" then
				if key == "BackgroundColor3" and type(value) == "string" then
					bindSurface(inst, key, value)
				else
					inst[key] = value
				end
			end
		end
	end
	if props and type(props.BackgroundColor3) == "string" and props.BackgroundTransparency == nil then
		inst.BackgroundTransparency = 0.4
	end
	if parent then
		inst.Parent = parent
	end
	if class == "ImageLabel" and inst.Name ~= "Shadow" and inst.Name ~= "Avatar" then
		bindAccent(inst, "ImageColor3")

	end
	return inst
end

local function corner(parent, radius)
	return make("UICorner", {
		Parent = parent,
		CornerRadius = UDim.new(0, radius or 6),
	})
end

local function stroke(parent, color, thickness, transparency)
	return make("UIStroke", {
		Parent = parent,
		Color = color or Lib.Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function pad(parent, left, top, right, bottom)
	return make("UIPadding", {
		Parent = parent,
		PaddingLeft = UDim.new(0, left or 0),
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
	})
end

local function textLabel(parent, props)
	local data = {
		Parent = parent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 15,
		TextColor3 = Lib.Theme.Text,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, 0, 0, 16),
	}
	for key, value in next, props or {} do
		data[key] = value
	end
	return make("TextLabel", data)
end

local function textButton(parent, props)
	local data = {
		Parent = parent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.Gotham,
		TextSize = 15,
		TextColor3 = Lib.Theme.Text,
		Text = "",
	}
	for key, value in next, props or {} do
		data[key] = value
	end
	return make("TextButton", data)
end

-- image icon; returns nil when the name is not in the set
local function iconImage(parent, name, size, color, props)
	local asset = Lib:GetIcon(name)
	if not asset then
		return nil
	end
	local data = {
		Parent = parent,
		Name = "Icon",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = asset,
		ImageColor3 = color or Lib.Theme.SubText,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(size or 14, size or 14),
		ZIndex = 8,
	}
	for key, value in next, props or {} do
		data[key] = value
	end
	return make("ImageLabel", data)
end

-- icon, or the literal glyph when the name is not part of the set
local function iconIn(parent, name, props, glyphProps)
	local img = iconImage(parent, name, nil, nil, props)
	if img then
		return img, false
	end
	return textLabel(parent, glyphProps or {}), true
end

local TWEEN_CACHE = {}

local function tweenInfo(time, style, direction)
	local key = time .. tostring(style) .. tostring(direction)
	local info = TWEEN_CACHE[key]
	if not info then
		info = TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
		TWEEN_CACHE[key] = info
	end
	return info
end

local function tween(inst, props, time, style, direction)
	local anim = TweenService:Create(inst, tweenInfo(time or 0.16, style, direction), props)
	anim:Play()
	return anim
end

local function fmtNumber(value, decimals)
	decimals = decimals or 0
	if decimals <= 0 then
		return tostring(math.floor(value + 0.5))
	end
	local s = string.format("%." .. decimals .. "f", value)
	return (s:gsub("0+$", ""):gsub("%.$", ""))
end

local function roundTo(value, step)
	if not step or step <= 0 then
		return value
	end
	return math.floor(value / step + 0.5) * step
end

local function isInside(guiObject, input)
	local pos, size = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	local point = Vector2.new(input.Position.X, input.Position.Y)
	return point.X >= pos.X and point.X <= pos.X + size.X
		and point.Y >= pos.Y and point.Y <= pos.Y + size.Y
end

local function currentViewport()
	local camera = workspace.CurrentCamera
	if camera then
		return camera.ViewportSize
	end
	return Vector2.new(1280, 720)
end

local function connectUntilDestroyed(owner, signal, callback)
	local connection = signal:Connect(callback)
	owner.Destroying:Connect(function() connection:Disconnect() end)
end

local function matchesPointer(start, input, mouseType)
	return start == input or (start and start.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == mouseType)
end

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

-- ===========================================================================
-- theme plumbing
-- ===========================================================================

local accentTargets = {}

bindAccent = function(inst, property, enabled, transform)
	if not accentTargets[inst] then
		inst.Destroying:Connect(function() accentTargets[inst] = nil end)
	end
	accentTargets[inst] = { property, enabled, transform }
	if not enabled or enabled() then inst[property] = transform and transform(Lib.Theme.Accent) or Lib.Theme.Accent end
	return inst
end

function Lib:SetAccent(color)
	Lib.Theme.Accent = color
	for _, window in ipairs(Lib.Windows) do
		local tab = window.ActiveTab
		if tab and tab._iconIsImage then tab.Glyph.ImageColor3 = color end
	end
	for inst, target in pairs(accentTargets) do
		if not target[2] or target[2]() then inst[target[1]] = target[3] and target[3](color) or color end
	end
end

-- ===========================================================================
-- screen gui
-- ===========================================================================

local function guiParent()
	local ok, target = pcall(function()
		if typeof(gethui) == "function" then
			return gethui()
		end
	end)
	if ok and target then
		return target
	end
	return CoreGui
end

local function newScreenGui(name)
	local gui = Instance.new("ScreenGui")
	gui.Name = name or "Spectre"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 999999

	local player = Players.LocalPlayer
	local parent = guiParent()
	local ok = pcall(function()
		gui.Parent = parent
	end)
	if not ok or not gui.Parent then
		gui.Parent = player and player:WaitForChild("PlayerGui") or nil
	end

	pcall(function()
		if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
			syn.protect_gui(gui)
		end
		if typeof(protect_gui) == "function" then
			protect_gui(gui)
		end
	end)

	return gui
end

-- ===========================================================================
-- notifications
-- ===========================================================================

local notifyGui
local notifyHolder
local notifyOrder = 0
local notices = {}
local noticeClock

local NOTIFY_COLORS = {
	info    = "Accent",
	success = "Success",
	warning = "Warning",
	error   = "Error",
}

local function ensureNotify()
	if notifyHolder and notifyHolder.Parent then
		return
	end

	if not notifyGui or not notifyGui.Parent then
		notifyGui = newScreenGui("Spectre_Notifications")
		notifyGui.DisplayOrder = 1000000
	end

	notifyHolder = make("Frame", {
		Parent = notifyGui,
		Name = "Stack",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.new(0, TOUCH and 260 or 300, 1, -28),
	})
	make("UIListLayout", {
		Parent = notifyHolder,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8),
	})
end

local function removeNotice(slot)
	for i, live in ipairs(notices) do
		if live == slot then
			table.remove(notices, i)
			slot.card:Destroy()
			break
		end
	end
	if #notices == 0 and noticeClock then
		noticeClock:Disconnect()
		noticeClock = nil
	end
end

local function dismissNotice(slot)
	if slot.closing or not slot.card.Parent then return end
	slot.closing = true
	local revision = slot.revision
	tween(slot.card, { GroupTransparency = 1, Size = UDim2.new(1,0,0,0) }, 0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	task.delay(0.21, function()
		if slot.closing and slot.revision == revision then removeNotice(slot) end
	end)
end

local function createNotice()
	local card = make("CanvasGroup", {
		Parent = notifyHolder, Name = "Notice", ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0),
		BackgroundColor3 = "Surface", BorderSizePixel = 0, GroupTransparency = 1,
	})
	corner(card, 12)
	stroke(card, Lib.Theme.Stroke, 1, 0.15)
	local marker = make("Frame", {
		Parent = card, Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(14, 13),
		BorderSizePixel = 0,
	})
	corner(marker, 4)
	local title = textLabel(card, { Font = Enum.Font.GothamBold, Position = UDim2.fromOffset(30, 7),
		Size = UDim2.new(1, -72, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd })
	local detail = textLabel(card, { TextSize = 16, TextColor3 = Lib.Theme.SubText,
		Position = UDim2.fromOffset(30, 28), Size = UDim2.new(1, -44, 0, 19), TextTruncate = Enum.TextTruncate.AtEnd })
	local close = textButton(card, { Text = "×", TextSize = 18, TextColor3 = Lib.Theme.SubText,
		Position = UDim2.new(1, -38, 0, 0), Size = UDim2.fromOffset(38, 34) })
	local timer = make("Frame", { Parent = card, Name = "Lifetime", BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 1, -3), Size = UDim2.new(1,-24,0,2), BackgroundTransparency = 0.3 })
	local slot = { timer = timer, card = card, title = title, detail = detail, marker = marker, revision = 0 }
	close.Activated:Connect(function() dismissNotice(slot) end)
	table.insert(notices, slot)
	return slot
end

function Lib:Notify(options)
	if typeof(options) == "string" then options = { Title = options } end
	options = options or {}
	ensureNotify()
	local viewport = currentViewport()
	local compact = TOUCH or viewport.X < 700 or viewport.Y < 450
	local limit = compact and 1 or 3
	notifyHolder.Size = UDim2.new(0, math.max(1, math.min(compact and 258 or 288, viewport.X - 28)), 1, -28)
	local title = tostring(options.Title or options.title or "Spectre")
	local key = options.Key or title
	local slot
	for _, live in ipairs(notices) do
		if live.key == key then slot = live break end
	end
	if slot then
		for i, live in ipairs(notices) do
			if live == slot then table.remove(notices, i) break end
		end
		table.insert(notices, slot)
	end
	while #notices > limit or (not slot and #notices == limit) do removeNotice(notices[1]) end
	slot = slot or createNotice()
	notifyOrder = notifyOrder + 1
	slot.revision = slot.revision + 1
	slot.card.LayoutOrder = notifyOrder
	slot.key = key
	slot.title.Text = title
	slot.detail.Text = tostring(options.Text or options.text or options.Description or "")
	slot.closing = false
	tween(slot.card, { Size = UDim2.new(1,0,0,slot.detail.Text == "" and 38 or 58), GroupTransparency = 0 }, 0.26, Enum.EasingStyle.Quint)
	slot.detail.Position = UDim2.fromOffset(38,28)
	tween(slot.detail, { Position = UDim2.fromOffset(30,28) }, 0.24, Enum.EasingStyle.Quint)
	local kind = string.lower(tostring(options.Type or options.type or "info"))
	slot.marker.BackgroundColor3 = Lib.Theme[NOTIFY_COLORS[kind] or "Accent"]
	slot.remaining = tonumber(options.Duration or options.duration) or 4
	slot.timer.BackgroundColor3 = slot.marker.BackgroundColor3
	slot.timer.Visible = slot.remaining > 0
	slot.duration = slot.remaining
	slot.timer.Size = UDim2.new(1,-24,0,2)
	if not noticeClock then
		noticeClock = RunService.Heartbeat:Connect(function(dt)
			for i = #notices, 1, -1 do
				local live = notices[i]
				if live.remaining > 0 then
					live.remaining = live.remaining - dt
					local fraction = math.max(0,live.remaining / live.duration)
					live.timer.Size = UDim2.new(fraction,-24*fraction,0,2)
					if live.remaining <= 0 then dismissNotice(live) end
				end
			end
		end)
	end
	local revision = slot.revision
	return { Frame = slot.card, Dismiss = function()
		if slot.revision == revision then dismissNotice(slot) end
	end }
end

-- ===========================================================================
-- config filesystem
-- ===========================================================================

local CONFIG_DIR = "Spectre"

local function fsReady()
	return typeof(writefile) == "function"
		and typeof(readfile) == "function"
end

local function configPath(name)
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		local ok = pcall(isfolder, CONFIG_DIR)
		if not ok or not isfolder(CONFIG_DIR) then
			pcall(makefolder, CONFIG_DIR)
		end
		return CONFIG_DIR .. "/" .. name .. ".json"
	end
	return CONFIG_DIR .. "_" .. name .. ".json"
end

-- ===========================================================================
-- prototypes
-- ===========================================================================

local TabProto = {}
local SectionProto = {}
Lib._TabProto = TabProto
Lib._SectionProto = SectionProto

-- ===========================================================================
-- window
-- ===========================================================================

-- place name, when the executor lets us read it; plaque falls back to a label
local function detectGameName()
	local ok, name = pcall(function()
		return game.Name
	end)
	if ok and typeof(name) == "string" then
		name = name:gsub("^%s*(.-)%s*$", "%1")
		if name ~= "" and name ~= "Game" and name ~= "Place" then
			return name
		end
	end
	return RunService:IsStudio() and "Local place" or "Roblox"
end

local TWO_COLUMN_WIDTH = 744

local function makeWindow(props)
	props = props or {}

	local win = {
		Title    = props.Title or props.Name or "Spectre",
		Subtitle = props.Subtitle or ("v" .. Lib.Version),
		GameName = props.GameName or props.Game or nil,
		Flags    = Lib.Flags,
		Tabs     = {},
		Sections = {},
		Controls = {},
		_setters = {},
		_connections = {},
		_autosave = props.Autosave == true,
		_configName = props.ConfigName,
		_destroyed = false,
		_open = true,
		_width = TOUCH and 560 or 994,
		_height = TOUCH and 590 or 672,
		_minimized = false,
		Open = true,
	}

	local size = props.Size
	if typeof(size) == "UDim2" then
		win._width = size.X.Offset
		win._height = size.Y.Offset
	end

	local preferredWidth, preferredHeight = win._width, win._height
	local function fitDimensions()
		local view = currentViewport()
		if win.Gui and typeof(win.Gui.AbsoluteSize) == "Vector2" and win.Gui.AbsoluteSize.Y > 1 then view = win.Gui.AbsoluteSize end
		win._width = math.clamp(preferredWidth, 1, math.max(1, view.X - 16))
		win._height = math.clamp(preferredHeight, 1, math.max(1, view.Y - 16))
	end
	fitDimensions()
	win.Gui = newScreenGui(props.GuiName or "Spectre")

	local root = make("Frame", {
		Parent = win.Gui,
		Name = "Root",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(win._width, win._height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		ZIndex = 1,
	})
	win.Root = root

	local shadow = make("ImageLabel", {
		Parent = root,
		Name = "Shadow",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 70, 1, 70),
		Image = "rbxassetid://6014261993",
		ImageColor3 = Lib.Theme.Shadow,
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
	})
	win.Shadow = shadow

	local body = make("CanvasGroup", {
		Parent = root,
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = "Background",
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		GroupTransparency = 0,
		ZIndex = 1,
	})
	body.BackgroundTransparency = 0.21
	local blur = make("BlurEffect", { Name = "SpectreBlur", Size = 0, Parent = game:GetService("Lighting") })
	local blurEnabled = props.Blur ~= false
	local function updateBlur()
		tween(blur, { Size = blurEnabled and win.Open and not win.Collapsed and 8 or 0 }, 0.22)
	end
	function win:SetBlur(enabled)
		blurEnabled = enabled ~= false
		updateBlur()
	end
	updateBlur()
	win.Body = body
	corner(body, 10)
	local bodyStroke = stroke(body, Lib.Theme.Stroke, 1, 0.1)
	win.BodyStroke = bodyStroke

	local scale = make("UIScale", { Parent = root, Scale = 1 })
	win.Scale = scale
	win._fitScale = scale.Scale

	-- topbar ---------------------------------------------------------------
	local topbar = make("Frame", {
		Parent = body,
		Name = "Topbar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 46),
		ZIndex = 5,
	})
	win.Topbar = topbar
	bindSurface(topbar, "BackgroundColor3", "Surface2")
	topbar.BackgroundTransparency = 0.25
	topbar.BorderSizePixel = 0
	corner(topbar, 10)
	make("UIGradient", {
		Parent = topbar,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(44, 44, 48)),
	})

	local logo = make("Frame", {
		Parent = topbar, Name = "SpectreMark", BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(24, 24), ZIndex = 6,
	})

	local titleLabel = textLabel(topbar, {
		Name = "Title",
		Text = win.Title,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		Position = UDim2.new(0, 46, 0, 7),
		Size = UDim2.new(0.45, -48, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})

	textLabel(topbar, {
		Name = "Subtitle",
		Text = win.Subtitle,
		TextSize = 15,
		TextColor3 = Lib.Theme.Dim,
		Position = UDim2.new(0, 46, 0, 24),
		Size = UDim2.new(0.45, -48, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})

	local function iconButton(name, glyph, xOffset, onClick)
		local btn = textButton(topbar, {
			Name = name,
			Text = "",
			TextSize = 15,
			TextColor3 = Lib.Theme.SubText,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOffset, 0, 23),
			Size = UDim2.fromOffset(TOUCH and 30 or 24, TOUCH and 30 or 24),
			ZIndex = 7,
		})
		corner(btn, 7)

		local img = iconImage(btn, glyph, TOUCH and 18 or 16, Lib.Theme.SubText, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 9,
		})
		local text
		if not img then
			text = textLabel(btn, {
				Text = glyph,
				TextSize = 15,
				TextColor3 = Lib.Theme.SubText,
				Size = UDim2.fromScale(1, 1),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			})
		end

		local function paint(color)
			if img then
				img.ImageColor3 = color
			else
				text.TextColor3 = color
			end
		end

		btn.MouseEnter:Connect(function()
			tween(btn, { BackgroundTransparency = 0.35, BackgroundColor3 = Lib.Theme.Surface3 }, 0.12)
			paint(Lib.Theme.Text)
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, { BackgroundTransparency = 1 }, 0.14)
			paint(Lib.Theme.Accent)
		end)
		btn.Activated:Connect(onClick)
		return btn
	end

	local closeBtn = iconButton("Close", "x", -10, function()
		win:Close()
	end)
	local minBtn = iconButton("Minimize", "minus", TOUCH and -46 or -38, function()
		if win.Collapsed then win:Collapse(false) else win:Hide() end
	end)
	win.CloseButton = closeBtn
	win.MinButton = minBtn

	-- search ---------------------------------------------------------------
	local searchBox = make("Frame", {
		Parent = topbar,
		Name = "Search",
		BackgroundColor3 = "Surface",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, TOUCH and -82 or -70, 0, 23),
		Size = UDim2.fromOffset(TOUCH and 130 or 168, TOUCH and 28 or 24),
		ZIndex = 6,
	})
	corner(searchBox, 7)
	local searchStroke = stroke(searchBox, Lib.Theme.Stroke, 1, 0.4)

	local searchGlyph = iconImage(searchBox, "search", 12, Lib.Theme.Dim, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		ZIndex = 7,
	})
	if not searchGlyph then
		textLabel(searchBox, {
			Text = "⌕",
			TextSize = 15,
			TextColor3 = Lib.Theme.Dim,
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.fromOffset(16, 24),
			ZIndex = 7,
		})
	end
	local searchInput = make("TextBox", {
		Parent = searchBox,
		Name = "Input",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 16,
		TextColor3 = Lib.Theme.Text,
		PlaceholderText = "Search controls",
		PlaceholderColor3 = Lib.Theme.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = "",
		ClearTextOnFocus = false,
		ZIndex = 7,
	})
	searchInput.Focused:Connect(function()
		searchStroke.Color = Lib.Theme.Accent
	end)
	searchInput.FocusLost:Connect(function()
		searchStroke.Color = Lib.Theme.Stroke
	end)
	searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		win:_filter(searchInput.Text)
	end)
	win.SearchInput = searchInput
	win.SearchBox = searchBox

	-- sidebar --------------------------------------------------------------
	local sidebar = make("Frame", {
		Parent = body,
		Name = "Sidebar",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 46),
		Size = UDim2.new(0, 140, 1, -80),
		ZIndex = 5,
	})
	win.Sidebar = sidebar

	local sideList = make("ScrollingFrame", {
		Parent = sidebar,
		Name = "Tabs",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Lib.Theme.Surface3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
	})
	local tabLayout = make("UIListLayout", {
		Parent = sideList,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})
	win.TabList = sideList
	local prevTabs = textButton(sidebar, { Name="PreviousTabs", Size=UDim2.fromOffset(45,24), BackgroundTransparency=0.10, BackgroundColor3="Surface2", ZIndex=15 })
	local nextTabs = textButton(sidebar, { Name="NextTabs", Size=UDim2.fromOffset(45,24), BackgroundTransparency=0.10, BackgroundColor3="Surface2", ZIndex=15 })
	corner(prevTabs,10)
	corner(nextTabs,10)
	local function updateOverflow()
		local horizontal = win._width < TWO_COLUMN_WIDTH
		local before, after = 0,0
		local origin = sideList.AbsolutePosition
		local width = horizontal and sideList.AbsoluteSize.X or sideList.AbsoluteSize.Y
		for _, tab in ipairs(win.Tabs) do
			local pos = tab.Button.AbsolutePosition - origin
			local start = horizontal and pos.X or pos.Y
			local length = horizontal and tab.Button.AbsoluteSize.X or tab.Button.AbsoluteSize.Y
			if start+length <= 1 then before = before+1 elseif start >= width-1 then after=after+1 end
		end
		prevTabs.Visible, nextTabs.Visible = before>0, after>0
		prevTabs.Position = horizontal and UDim2.fromOffset(0,5) or UDim2.new(0.5,-22,0,0)
		nextTabs.Position = horizontal and UDim2.new(1,-45,0,5) or UDim2.new(0.5,-22,1,-24)
		prevTabs.Text = (horizontal and "< " or "↑ ") .. before
		nextTabs.Text = after .. (horizontal and " >" or " ↓")
	end
	local function pageTabs(direction)
		local horizontal = win._width < TWO_COLUMN_WIDTH
		local size, pos, canvas = sideList.AbsoluteSize, sideList.CanvasPosition, sideList.AbsoluteCanvasSize
		local x = horizontal and math.clamp(pos.X+direction*size.X*0.8,0,math.max(0,canvas.X-size.X)) or 0
		local y = horizontal and 0 or math.clamp(pos.Y+direction*size.Y*0.8,0,math.max(0,canvas.Y-size.Y))
		tween(sideList,{CanvasPosition=Vector2.new(x,y)},0.32,Enum.EasingStyle.Quint)
	end
	prevTabs.Activated:Connect(function() pageTabs(-1) end)
	nextTabs.Activated:Connect(function() pageTabs(1) end)
	prevTabs.Visible, nextTabs.Visible = false,false
	for _, prop in ipairs({"CanvasPosition","AbsoluteSize","AbsoluteCanvasSize"}) do
		sideList:GetPropertyChangedSignal(prop):Connect(updateOverflow)
	end


	-- content --------------------------------------------------------------
	local content = make("Frame", {
		Parent = body,
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(162, 46),
		Size = UDim2.new(1, -174, 1, -82),
		ZIndex = 5,
	})
	win.Content = content

	local divider = make("Frame", {
		Parent = body,
		Name = "Divider",
		BackgroundColor3 = Lib.Theme.Stroke,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(160, 46),
		Size = UDim2.new(0, 1, 1, -74),
		ZIndex = 4,
	})

	local showPlayer = props.PlayerCard ~= false
	local function layoutNavigation()
		local reserve = showPlayer and 30 or 0
		searchBox.Size = UDim2.fromOffset(math.clamp(win._width * 0.30, 80, 210), TOUCH and 36 or 32)
		local narrow = win._width < TWO_COLUMN_WIDTH
		sidebar.Position = UDim2.fromOffset(10, narrow and 54 or 58)
		sidebar.Size = narrow and UDim2.new(1, -20, 0, 42) or UDim2.new(0, 140, 1, -86 - reserve)
		tabLayout.FillDirection = narrow and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
		sideList.AutomaticCanvasSize = narrow and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
		sideList.ScrollingDirection = narrow and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
		divider.Visible = not narrow and not win.Collapsed
		content.Position = UDim2.fromOffset(narrow and 14 or 172, narrow and 106 or 58)
		content.Size = narrow and UDim2.new(1, -28, 1, -144 - reserve) or UDim2.new(1, -188, 1, -98 - reserve)
	end
	layoutNavigation()

	-- footer ---------------------------------------------------------------
	local footer = make("Frame", {
		Parent = body,
		Name = "Footer",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 26),
		ZIndex = 6,
	})
	win.Footer = footer
	local player = Players.LocalPlayer
	local card = make("Frame", {
		Parent = footer, Name = "PlayerCard", BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 6), Size = UDim2.new(0.55, -20, 1, -12), ZIndex = 7,
	})
	local avatar = make("ImageLabel", {
		Parent = card, Name = "Avatar", BackgroundColor3 = "Surface2",
		BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(34, 34), ZIndex = 8,
		Image = player and player.UserId and ("rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150") or "",
	})
	corner(avatar, 17)
	textLabel(card, {
		Text = player and (player.DisplayName or player.Name) or "Player", Font = Enum.Font.GothamBold,
		Position = UDim2.fromOffset(44, 4), Size = UDim2.new(1, -44, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
	})
	textLabel(card, {
		Text = player and player.Name and ("@" .. player.Name) or "", TextSize = 15,
		TextColor3 = Lib.Theme.SubText, Position = UDim2.fromOffset(44, 23),
		Size = UDim2.new(1, -44, 0, 15), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
	})
	win.PlayerCard = card

	make("Frame", {
		Parent = footer,
		Name = "Hairline",
		BackgroundColor3 = Lib.Theme.Stroke,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -20, 0, 1),
		ZIndex = 6,
	})

	local brand = make("Frame", {
		Parent = footer,
		Name = "Brand",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 7,
	})
	make("UIListLayout", {
		Parent = brand,
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
	})

	local brandMark = textLabel(brand, {
		Name = "Mark",
		Text = "SPECTRE",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Lib.Theme.Accent,
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	bindAccent(brandMark, "TextColor3")

	textLabel(brand, {
		Name = "Version",
		Text = Lib.Version,
		TextSize = 12,
		TextColor3 = Lib.Theme.Dim,
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 7,
	})

	function win:SetPlayerCard(enabled)
		showPlayer = enabled ~= false
		local height = showPlayer and 56 or 26
		card.Visible = showPlayer
		brand.Visible = not showPlayer
		footer.Position = UDim2.new(0, 0, 1, -height)
		footer.Size = UDim2.new(1, 0, 0, height)
		layoutNavigation()
	end
	win:SetPlayerCard(showPlayer)

	-- game name plaque
	local gamePill = make("Frame", {
		Parent = footer,
		Name = "Game",
		BackgroundColor3 = "Surface2",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.new(0.42, -20, 1, -6),
		ClipsDescendants = true,
		ZIndex = 7,
	})
	local gameLabel = textLabel(gamePill, {
		Name = "GameName",
		Text = "",
		TextSize = 15,
		TextColor3 = Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
	})
	win.GameLabel = gameLabel
	win.GamePill = gamePill

	local function applyGameName(name)
		if name == nil or name == "" then
			name = detectGameName()
		end
		win.GameName = tostring(name)
		gameLabel.Text = win.GameName
	end
	applyGameName(win.GameName)
	if not props.GameName and not props.Game and (game.PlaceId or 0) > 0 then
		local initial = win.GameName
		task.spawn(function()
			local ok, info = pcall(function()
				return game:GetService("MarketplaceService"):GetProductInfoAsync(game.PlaceId)
			end)
			if ok and info.Name and not win._destroyed and win.GameName == initial then
				applyGameName(info.Name)
			end
		end)
	end

	-- reopen button --------------------------------------------------------
	local capsuleTextWidth = 60
	local measured, bounds = pcall(function()
		return TextService:GetTextSize(win.Title, 16, Enum.Font.GothamBold, Vector2.new(1024, 24))
	end)
	if measured and bounds then capsuleTextWidth = math.clamp(math.ceil(bounds.X) + 10, 30, 160) end
	local openButton = textButton(win.Gui, {
		Name = "Spectre_OpenButton",
		Text = "",
		BackgroundColor3 = Color3.new(1,1,1),
		BackgroundTransparency = 0.09,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 96),
		Size = UDim2.fromOffset(capsuleTextWidth + 59, TOUCH and 46 or 42),
		Visible = false,
		ZIndex = 50,
	})
	corner(openButton, 999)
	local openStroke = stroke(openButton, Lib.Theme.StrokeHover, 1, 0.2)
	make("UIGradient", {
		Parent = openButton, Rotation = 70,
		Color = ColorSequence.new(Color3.fromRGB(58, 60, 65), Color3.fromRGB(9, 10, 12)),
		Transparency = NumberSequence.new(0.08, 0.32),
	})
	local brandGroup = make("Frame", {
		Parent = openButton, Name = "Brand", BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5),
		Size = UDim2.fromOffset(0,24), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 51,
	})
	make("UIListLayout", { Parent = brandGroup, FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,7) })
	local emblem = make("Frame", {
		Parent = brandGroup, Name = "SpectreMark", BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0),
		Size = UDim2.fromOffset(20, 20), LayoutOrder = 1, ZIndex = 51,
	})
	local pixels = {
		"00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
		"00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
		"00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000b122e237f34ab12ac2260000000000000000",
		"00000000000000000000000000000000000000000000000000000000000000000000000000000000ccc1c675b22bc01fd12fc11f700f801fd227000000000000",
		"0000000000000000000000000000000000000000000000000000000000000000000000000000ede8fefefeefeccfc77fb22f900fb11f700fc11fd12400000000",
		"000000000000000000000000000000000000000000000000000000000000000000000000bbb4eeefdddfeeefffffefffdcdfa55f700f500fa01ff23df3410000",
		"000000000000000000000000000000000000000000000000445488979ab999aaaabaccdabbcd99af778f888faaafdddfeeefeeffa88f500f600fa11fc1260000",
		"0000000000000000000000000000000000000000555599acaabf9aaf889f778f778f888f677f555f445f334f122f334f999fdddfeeef867f300f600fb0160000",
		"000000000000000000000000000000000001889acccf99af445f222f111f001f000f000f000f000f001f112f233f445f889f888fdcdfabbd300a900f90020000",
		"00000000000000000000000000000001aaacccdf677f334f233f222f111f111f111f111f111f122f233f445f778fddef9aad434e999faaa59774c77fecd7aaa0",
		"0000000000000000000000000001bbbcddef889f556f334f222f111f111f111f111f111f111f111f112f334f99af9aa80000666132220000ccccffffffffbbc3",
		"000000000000000000000000cccaffff99af444f111f011f223f344f445f445f445f445f334f333f333f678f566b2337556a667c9aaaabb59899bbbfaaad99a1",
		"00000000000000000000ccd7ffff899f333f112f112f444f445a5557556666766776667645563349556f44580004333422342228334faabfbbb8767333310000",
		"0000000000000000ccd4aabf666f444f223f222f233f334900000000000000000000000000001111223300000000000000000000000b778fccdd000000000000",
		"00000000000099a1778a233f222f222f122f112f334f344b44530000000000000000000000000000000000000000000000000003344eccdf99a8000000000000",
		"00000000000044542233223b445f223f222f111f222f455f678f789d89abbbc9ccd7aac58893446100000000000000000013556ebbcf899a0000000000000000",
		"000000000000002000001113566e89af445f223f222f122f233f445f667f889f89af778f566f445d334900020000778799afaabf778700000000000000000000",
		"0000000000000000000000001114778eccdf89af445f222f112f112f112f112f112f111f000f001f223f677eccddbbcf9aa91222000000000000000000000000",
		"00000000000000000000667634470004667799ad889f566f334f222f111f111f000f000f333f889fdddfdddf888f334800000000000000000000000000000000",
		"000000000000ccd3889c55693341000000000000333455574459223a111c111f444f899fccdfbbcf788f334f111f223e44530000000000000000000000000000",
		"00000000ccd599af4458000000000000000000000000000000007785889a889e9abd667f445f222f112f111f111f111f333b0000000000000000000000000000",
		"0000dde3bbcf333d0000000000000000111255646678788c889d889c8898778300000006222f222f111f111f111f111f223f3341000000000000000000000000",
		"0000ccd5ddef777f667b677a677b677c677c777c778a7785556200000000000000000000111c223f111f111f111f111f334f3332000000000000000000000000",
		"00000000abb6ccd99aaa8899788766748893556a00000000000000000000000000007770112d222f222f112f112f333f556e1111000000000000000000000000",
		"0000000000000000000000000000eef2bbcd455f2239444444546675889566755555334b111f122f333f222f334f889f55690000000000000000000000000000",
		"000000000000000000000000cdd5cdde778f223f222f222f223f333f444f333f223f112f001f223f334f344faabf89ae00120000000000000000000000000000",
		"00000000000000000000dde7ddef778f333f222f111f111f000f000f000f000f111f111f222f445f667fccdfabcf334400000000000000000000000000000000",
		"0000000000000000cdd9ccdf556f223f112f111f000f000f000f001f111f112f223f344f778fbcdfeeffaabd2334000000000000000000000000000000000000",
		"000000005562aabbccdf678f445f444f334f334f334f334f344f445f556f667f889faabfbcdfbccd889700010000000000000000000000000000000000000000",
		"00000000445356663346334533453345334533453345334533454455445545555565556523430000000000000000000000000000000000000000000000000000",
		"00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
		"00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
	}
	local winter = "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"
	local function drawEmblem(target, pixels, halves, fade)
		for y, row in ipairs(pixels) do
			for half = 0, halves - 1 do
				local colors, opacity = {}, {}
				local visible = false
				for index = 0, 15 do
					local offset = half * 64 + index * 4 + 1
					local color = Color3.fromRGB(tonumber(row:sub(offset,offset),16)*17, tonumber(row:sub(offset+1,offset+1),16)*17, tonumber(row:sub(offset+2,offset+2),16)*17)
					local alpha = tonumber(row:sub(offset + 3, offset + 3), 16) / 15
					visible = visible or alpha > 0
					table.insert(colors, ColorSequenceKeypoint.new(index / 15, color))
					table.insert(opacity, NumberSequenceKeypoint.new(index / 15, 1 - alpha * fade))
				end
				if visible then
					local strip = make("Frame", { Parent = target, BorderSizePixel = 0, ZIndex = target.ZIndex + 1,
						BackgroundColor3 = Color3.new(1,1,1), Position = UDim2.fromScale(half / halves, (y - 1)/#pixels),
						Size = UDim2.fromScale(1/halves, 1/#pixels) })
					make("UIGradient", { Parent = strip, Color = ColorSequence.new(colors), Transparency = NumberSequence.new(opacity) })
				end
			end
		end
	end
	drawEmblem(logo, pixels, 2, 1)
	drawEmblem(emblem, pixels, 2, 1)
	local backdrop
	function win:_season(name)
		if name == "Christmas" and not backdrop then
			backdrop = make("Frame", { Parent = body, Name = "Winter", BackgroundTransparency = 1, Size = UDim2.fromScale(1,1), ZIndex = 1 })
			backdrop.BackgroundColor3 = Color3.fromRGB(11,9,10)
			backdrop.BackgroundTransparency = 0.35
			local shade = Instance.new("UIGradient", backdrop)
			shade.Color = ColorSequence.new(Color3.fromRGB(52,41,53),Color3.fromRGB(136,143,134))
			shade.Rotation = 28
			local image
			local ok = pcall(function()
				local encoding = game:GetService("EncodingService")
				local packed = encoding:DecompressBuffer(encoding:Base64Decode(buffer.fromstring(winter)), Enum.CompressionAlgorithm.Zstd)
				local size = Vector2.new(896,504)
				image = game:GetService("AssetService"):CreateEditableImage({Size=size})
				local rgba = buffer.create(896*504*4)
				for i=0,896*504-1 do
					local pixel = buffer.readu16(packed,i*2)
					local r = math.floor(pixel/2048)*255/31
					local g = math.floor(pixel/32)%64*255/63
					local b = pixel%32*255/31
					buffer.writeu32(rgba,i*4,math.round(r)+math.round(g)*256+math.round(b)*65536+4278190080)
				end
				image:WritePixelsBuffer(Vector2.zero,size,rgba)
				local art = Instance.new("ImageLabel")
				art.Name = "WinterArtwork"
				art.BackgroundTransparency = 1
				art.ImageContent = Content.fromObject(image)
				art.ImageTransparency = 0.79
				art.ScaleType = Enum.ScaleType.Crop
				art.Size = UDim2.fromScale(1,1)
				art.ZIndex = 2
				art.Parent = backdrop
			end)
			if image then
				if ok then backdrop.Destroying:Connect(function() image:Destroy() end) else image:Destroy() end
			end
		end
		if backdrop then backdrop.Visible = name == "Christmas" end
	end
	win:_season(Lib.ThemeName)
	local capsuleTitle = textLabel(brandGroup, { Name = "WindowTitle", Text = win.Title, Font = Enum.Font.GothamBold,
		LayoutOrder = 2, Size = UDim2.fromOffset(capsuleTextWidth,24),
		TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 51,
	})
	make("UISizeConstraint", { Parent = capsuleTitle, MaxSize = Vector2.new(160,24) })
	win.OpenButton = openButton

	local openScale = make("UIScale", { Parent = openButton, Scale = 1 })

	-- drag -----------------------------------------------------------------
	-- centre is tracked in offset space; the screen size comes from the ScreenGui
	-- itself so IgnoreGuiInset and the camera viewport can never shift the window
	local function screenSize()
		local gui = win.Gui
		if gui then
			local ok, size = pcall(function()
				return gui.AbsoluteSize
			end)
			if ok and typeof(size) == "Vector2" and size.X > 0 and size.Y > 0 then
				return size
			end
		end
		return currentViewport()
	end

	local function rootCenter()
		local screen = screenSize()
		return Vector2.new(
			root.Position.X.Scale * screen.X + root.Position.X.Offset,
			root.Position.Y.Scale * screen.Y + root.Position.Y.Offset
		)
	end

	local function clampCenter(center)
		local screen = screenSize()
		local half = Vector2.new(math.min(screen.X, win._width), math.min(screen.Y, win.Collapsed and 46 or win._height)) / 2
		-- Keep a draggable part of the title bar reachable on each edge.
		local grab = math.min(96, half.X)
		local x = math.clamp(center.X, grab - half.X, screen.X + half.X - grab)
		local y = math.clamp(center.Y, half.Y - 12, screen.Y + half.Y - math.min(40, screen.Y))
		return Vector2.new(x, y)
	end

	local grip = make("Frame", {
		Parent = root, Name = "ResizeGrip", Active = true, Selectable = false,
		BackgroundTransparency = 1, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 4, 1, 4),
		Size = UDim2.fromOffset(32, 32), ZIndex = 20,
	})
	gamePill.Position = UDim2.new(1, -30, 0.5, 0)
	local glow = make("ImageLabel", {
		Parent = grip, Name = "ResizeGlow", BackgroundTransparency = 1,
		Image = "rbxassetid://120997033468887", ImageTransparency = 0.8,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -16, 0.5, -16),
		Size = UDim2.fromOffset(96, 96), ZIndex = 20,
	})
	local targetSize
	local resizeInput, startPoint, startCenter, startWidth, startHeight
	grip.MouseEnter:Connect(function() tween(glow, { ImageTransparency = 0.35 }, 0.15) end)
	grip.MouseLeave:Connect(function()
		if not resizeInput then tween(glow, { ImageTransparency = 0.8 }, 0.18) end
	end)
	grip.InputBegan:Connect(function(input)
		if not isPointer(input) or resizeInput then return end
		resizeInput = input
		targetSize = nil
		startPoint, startCenter = input.Position, rootCenter()
		startWidth, startHeight = win._width, win._height
		tween(glow, { ImageTransparency = 0.35 }, 0.1)
	end)
	table.insert(win._connections, UserInputService.InputChanged:Connect(function(input)
		if not resizeInput or not win.Open or win.Collapsed then return end
		if input ~= resizeInput and not (resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
		local factor, screen = scale.Scale, screenSize()
		local dx, dy = input.Position.X - startPoint.X, input.Position.Y - startPoint.Y
		local maxW = math.max(1, (screen.X - 16) / factor)
		local maxH = math.max(1, (screen.Y - 16) / factor)
		targetSize = Vector2.new(math.clamp(startWidth + 2 * dx / factor, math.min(480, maxW), maxW),
			math.clamp(startHeight + 2 * dy / factor, math.min(360, maxH), maxH))
	end))
	local function applyDimensions(width, height)
		local wasCompact = win._width < TWO_COLUMN_WIDTH
		preferredWidth, preferredHeight = width, height
		win._width, win._height = width, height
		root.Size = UDim2.fromOffset(width, height)
		searchBox.Size = UDim2.fromOffset(math.clamp(width * 0.30, 80, 210), TOUCH and 36 or 32)
		if wasCompact ~= (width < TWO_COLUMN_WIDTH) then
			layoutNavigation()
			for _, tab in ipairs(win.Tabs) do tab:_layout() end
		end
	end
	table.insert(win._connections, RunService.RenderStepped:Connect(function(dt)
		if resizeInput and targetSize then
			local nextSize = Vector2.new(win._width, win._height):Lerp(targetSize, 1 - math.exp(-35 * dt))
			applyDimensions(math.floor(nextSize.X + 0.5), math.floor(nextSize.Y + 0.5))
		end
	end))
	table.insert(win._connections, UserInputService.InputEnded:Connect(function(input)
		if input == resizeInput or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1) then
			if targetSize then applyDimensions(targetSize.X, targetSize.Y) end
			targetSize = nil
			resizeInput = nil
			tween(glow, { ImageTransparency = 0.8 }, 0.18)
		end
	end))

	function win:Collapse(state)
		if state == nil then state = not self.Collapsed end
		local top = rootCenter() - Vector2.new(0, (self.Collapsed and 46 or self._height) / 2)
		self.Collapsed = state
		local center = clampCenter(top + Vector2.new(0, (state and 46 or self._height) / 2))
		updateBlur()
		searchBox.Visible = not state
		local glyph = minBtn:FindFirstChildOfClass("ImageLabel")
		if glyph then glyph.Image = Lib:GetIcon(state and "maximize-2" or "minus") end
		resizeInput = nil
		for _, panel in ipairs({ sidebar, content, footer, grip }) do panel.Visible = not state end
		divider.Visible = not state and win._width >= TWO_COLUMN_WIDTH
		local height = state and 46 or self._height
		tween(root, { Position = UDim2.fromOffset(center.X, center.Y), Size = UDim2.fromOffset(self._width, height) }, 0.22, Enum.EasingStyle.Quint)
	end

	local dragging = false
	local dragStart, dragOrigin, dragGoal = nil, nil, nil

	topbar.InputBegan:Connect(function(input)
		if not isPointer(input) or not win.Open then
			return
		end
		if isInside(searchBox, input) or isInside(closeBtn, input) or isInside(minBtn, input) then
			return
		end
		local center = clampCenter(rootCenter())
		dragging = true
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		dragOrigin = center
		dragGoal = center
		root.Position = UDim2.fromOffset(center.X, center.Y)
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end)

	connectUntilDestroyed(root, UserInputService.InputChanged, function(input)
		if not dragging or not isPointerMove(input) or not dragOrigin then
			return
		end
		local point = Vector2.new(input.Position.X, input.Position.Y)
		dragGoal = clampCenter(dragOrigin + (point - dragStart))
	end)

	table.insert(win._connections, RunService.RenderStepped:Connect(function(dt)
		if not dragging or not dragGoal or not win.Open then
			return
		end
		local alpha = 1 - math.exp(-60 * math.min(dt, 0.05))
		local nextPos = rootCenter():Lerp(dragGoal, alpha)
		root.Position = UDim2.fromOffset(nextPos.X, nextPos.Y)
	end))

	-- open button drag / tap -----------------------------------------------
	local obDragging, obMoved = false, false
	local obStart, obOrigin, obGoal = nil, nil, nil

	openButton.InputBegan:Connect(function(input)
		if not isPointer(input) then
			return
		end
		obDragging = true
		obMoved = false
		obStart = Vector2.new(input.Position.X, input.Position.Y)
		local position, screen = openButton.Position, screenSize()
		obOrigin = Vector2.new(position.X.Scale * screen.X + position.X.Offset, position.Y.Scale * screen.Y + position.Y.Offset)
		obGoal = obOrigin
		openButton.Position = UDim2.fromOffset(obOrigin.X, obOrigin.Y)
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				obDragging = false
			end
		end)
	end)

	connectUntilDestroyed(root, UserInputService.InputChanged, function(input)
		if not obDragging or not isPointerMove(input) or not obOrigin then
			return
		end
		local screen = screenSize()
		local delta = Vector2.new(input.Position.X, input.Position.Y) - obStart
		if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
			obMoved = true
		end
		local half = openButton.AbsoluteSize / 2
		obGoal = Vector2.new(
			math.clamp(obOrigin.X + delta.X, half.X + 4, screen.X - half.X - 4),
			math.clamp(obOrigin.Y + delta.Y, half.Y + 4, screen.Y - half.Y - 4)
		)
	end)

	table.insert(win._connections, RunService.RenderStepped:Connect(function(dt)
		if not obDragging or not obGoal then
			return
		end
		local alpha = 1 - math.exp(-60 * math.min(dt, 0.05))
		local current = Vector2.new(openButton.Position.X.Offset, openButton.Position.Y.Offset)
		local nextPos = current:Lerp(obGoal, alpha)
		openButton.Position = UDim2.fromOffset(nextPos.X, nextPos.Y)
	end))

	openButton.Activated:Connect(function()
		if obMoved then
			obMoved = false
			return
		end
		win:Show()
	end)
	openButton.MouseEnter:Connect(function()
		tween(openButton, { BackgroundTransparency = 0.02 }, 0.15)
		openStroke.Color = Lib.Theme.Accent
	end)
	openButton.MouseLeave:Connect(function()
		tween(openButton, { BackgroundTransparency = 0.09 }, 0.15)
		openStroke.Color = Lib.Theme.StrokeHover
	end)

	-- viewport changes -----------------------------------------------------
	local camera = workspace.CurrentCamera
	if camera then
		table.insert(win._connections, win.Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if win._destroyed then
				return
			end
			fitDimensions()
			root.Size = UDim2.fromOffset(win._width, win.Collapsed and 46 or win._height)
			layoutNavigation()
			for _, tab in ipairs(win.Tabs) do tab:_layout() end
			local center = clampCenter(rootCenter())
			root.Position = UDim2.fromOffset(center.X, center.Y)
		end))
	end

	-- open / close ---------------------------------------------------------
	local function setOpenButtonVisible(state)
		openButton.Visible = state and win._openButtonEnabled ~= false
		if state then
			openScale.Scale = 0.6
			tween(openScale, { Scale = 1 }, 0.34, Enum.EasingStyle.Back)
		end
	end

	function win:_animateOpen()
		if self._destroyed then
			return
		end
		self.Open = true
		updateBlur()
		self.Root.Visible = true
		setOpenButtonVisible(false)
		self.Body.GroupTransparency = 1
		self.Scale.Scale = self._fitScale * 0.96
		tween(self.Body, { GroupTransparency = 0 }, 0.24, Enum.EasingStyle.Quad)
		tween(self.Scale, { Scale = self._fitScale }, 0.38, Enum.EasingStyle.Quint)
		tween(self.Shadow, { ImageTransparency = 0.45 }, 0.3)
		tween(self.BodyStroke, { Transparency = 0.1 }, 0.3)
	end

	function win:_animateClose()
		if self._destroyed then
			return
		end
		self.Open = false
		updateBlur()
		tween(self.Body, { GroupTransparency = 1 }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(self.Scale, { Scale = self._fitScale * 0.94 }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(self.Shadow, { ImageTransparency = 1 }, 0.18)
		task.delay(0.2, function()
			if self._destroyed or self.Open then
				return
			end
			self.Root.Visible = false
			if not self._closing then
				setOpenButtonVisible(true)
			end
		end)
	end

	function win:Center()
		root.Position = UDim2.fromScale(0.5,0.5)
	end

	function win:Show()
		if self.Open or self._destroyed then
			return
		end
		self:_animateOpen()
	end

	function win:Hide()
		if not self.Open or self._destroyed then
			return
		end
		self:_animateClose()
	end

	function win:Toggle(state)
		if state == nil then
			state = not self.Open
		end
		if state then
			self:Show()
		else
			self:Hide()
		end
	end

	-- collapse to the floating button, Spectre style
	function win:Minimize(state)
		if state == nil then
			state = self.Open
		end
		self:Toggle(not state)
	end

	-- flags ----------------------------------------------------------------
	local results = make("Frame", {
		Parent = body, Name = "SearchResults", BackgroundColor3 = "Surface2", BackgroundTransparency = 0.26,
		BorderSizePixel = 0, Visible = false, ClipsDescendants = true, ZIndex = 30,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, TOUCH and -82 or -70, 0, 42),
	})
	corner(results, 8)
	local suggestions, selected = {}, 1
	local function dismissSearch()
		results.Visible = false
		searchInput.Text = ""
	end
	local function choose(index)
		local suggestion = suggestions[index]
		if not suggestion then return end
		local entry = suggestion.entry
		dismissSearch()
		searchInput:ReleaseFocus()
		if not entry.Frame.Parent then return end
		win:SelectTab(entry.Tab)
		task.defer(function()
			if not entry.Frame.Parent then return end
			local column = entry.Section.Frame.Parent
			column.CanvasPosition = Vector2.new(0, math.max(0, column.CanvasPosition.Y + entry.Frame.AbsolutePosition.Y - column.AbsolutePosition.Y - 8))
		end)
	end
	local function highlight(index)
		selected = index
		for i, suggestion in ipairs(suggestions) do
			suggestion.button.BackgroundTransparency = i == selected and 0.43 or 1
		end
	end
	function win:_filter(query)
		for _, child in ipairs(results:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		suggestions = {}
		query = tostring(query or ""):lower():match("^%s*(.-)%s*$")
		results.Visible = (utf8.len(query) or 0) >= 2
		if not results.Visible then return end
		local matches = {}
		for order, entry in ipairs(self.Controls) do
			local title = entry.Title:lower()
			local position = title:find(query, 1, true)
			if position then
				table.insert(matches, { entry = entry, order = order, rank = title == query and 0 or position })
			end
		end
		table.sort(matches, function(left, right)
			if left.rank == right.rank then return left.order < right.order end
			return left.rank < right.rank
		end)
		local height = TOUCH and 44 or 36
		local count = math.min(#matches, 4, math.max(1, math.floor((win._height - 60) / height)))
		results.Size = UDim2.new(0, math.min(370, math.max(1, win._width - 90)), 0, math.max(count, 1) * height + 8)
		if count == 0 then
			textLabel(results, { Text = "No matches", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1,-24,1,0), ZIndex = 31 })
		end
		for index = 1, count do
			local entry = matches[index].entry
			local row = textButton(results, { Name = "Suggestion", Text = "", Position = UDim2.fromOffset(4, 4 + (index-1)*height),
				Size = UDim2.new(1,-8,0,height), BackgroundColor3 = Lib.Theme.Surface3, ZIndex = 31 })
			corner(row, 5)
			iconImage(row, entry.Tab.Icon or "list", 18, Lib.Theme.Accent, { AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,9,0.5,0), ZIndex = 32 })
			textLabel(row, { Text = entry.Title, Position = UDim2.fromOffset(30,0), Size = UDim2.new(0.62,-34,1,0),
				TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 32 })
			textLabel(row, { Text = entry.Tab.Name, Position = UDim2.fromScale(0.62,0), Size = UDim2.new(0.38,-8,1,0),
				TextSize = 15, TextColor3 = Lib.Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 32 })
			suggestions[index] = { entry = entry, button = row }
			row.MouseEnter:Connect(function() highlight(index) end)
			row.Activated:Connect(function() choose(index) end)
		end
		highlight(1)
	end
	searchInput.FocusLost:Connect(function(enter)
		if enter and results.Visible then choose(selected) end
	end)
	connectUntilDestroyed(root, UserInputService.InputBegan, function(input)
		if not results.Visible then return end
		if input.KeyCode == Enum.KeyCode.Escape or (isPointer(input) and not isInside(results, input) and not isInside(searchBox, input)) then
			dismissSearch()
		elseif #suggestions > 0 and searchInput:IsFocused() then
			if input.KeyCode == Enum.KeyCode.Down then highlight(math.min(#suggestions, selected + 1)) end
			if input.KeyCode == Enum.KeyCode.Up then highlight(math.max(1, selected - 1)) end
		end
	end)

	function win:Tab(name, icon)
		local tab = setmetatable({
			Window = self,
			Name = tostring(name or "Tab"),
			Icon = icon,
			Sections = {},
			Page = nil,
			Order = #self.Tabs + 1,
			Active = false,
		}, { __index = TabProto })

		local button = textButton(self.TabList, {
			Name = tostring(name),
			Size = UDim2.new(1, -2, 0, TOUCH and 36 or 30),
			LayoutOrder = tab.Order,
			Text = "",
			BackgroundColor3 = "Surface2",
			BackgroundTransparency = 1,
			ZIndex = 6,
		})
		corner(button, 7)
		local bar = make("Frame", {
			Parent = button,
			Name = "Bar",
			BackgroundColor3 = Lib.Theme.Accent,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(2, 0),
			ZIndex = 7,
		})
		corner(bar, 1)
		bindAccent(bar, "BackgroundColor3")

		local iconAsset = Lib:GetIcon(icon) or Lib:GetIcon(tab.Name) or Lib:GetIcon("list")
		local glyph
		if iconAsset then
			glyph = make("ImageLabel", {
				Parent = button,
				Name = "Glyph",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = iconAsset,
				ImageColor3 = Lib.Theme.Dim,
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 12, 0.5, 0),
				Size = UDim2.fromOffset(17, 17),
				ZIndex = 7,
			})
			tab._iconIsImage = true
		else
			glyph = textLabel(button, {
				Name = "Glyph",
				Text = (type(icon) == "string" and icon ~= "" and icon) or "•",
				TextSize = 15,
				TextColor3 = Lib.Theme.Dim,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.fromOffset(18, TOUCH and 36 or 30),
				ZIndex = 7,
			})
		end
		local label = textLabel(button, {
			Name = "Label",
			Text = tab.Name,
			TextSize = 16,
			TextColor3 = Lib.Theme.SubText,
			Position = UDim2.fromOffset(34, 0),
			Size = UDim2.new(1, -40, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		})

		local page = make("CanvasGroup", {
			Parent = self.Content,
			Name = tab.Name .. "Page",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			GroupTransparency = 0,
			ZIndex = 5,
		})

		local function column(xScale, xOffset)
			local frame = make("ScrollingFrame", {
				Parent = page,
				Name = "Column",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(xScale, xOffset, 0, 0),
				Size = UDim2.new(0.5, -6, 1, 0),
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = Lib.Theme.Surface3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ZIndex = 5,
			})
			make("UIListLayout", {
				Parent = frame,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 20),
			})
			make("UIPadding", {
				Parent = frame,
				PaddingTop = UDim.new(0, 3),
				PaddingLeft = UDim.new(0, 3),
				PaddingRight = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 16),
			})
			return frame
		end

		tab.Columns = {
			Left = column(0, 0),
			Right = column(0.5, 6),
		}
		function tab:_layout()
			local compact = win._width < TWO_COLUMN_WIDTH
			button.Size = compact and UDim2.fromOffset(126, 36) or UDim2.new(1, -2, 0, TOUCH and 36 or 32)
			self.Compact = compact
			self.Columns.Right.Visible = not compact
			self.Columns.Left.Size = UDim2.new(compact and 1 or 0.5, compact and 0 or -6, 1, 0)
			for index, section in ipairs(self.Sections) do
				section.Frame.Parent = self.Columns[compact and "Left" or section.Side]
				section.Frame.LayoutOrder = index
			end
		end
		tab:_layout()
		tab.Page = page
		tab.Button = button
		tab.Bar = bar
		tab.Glyph = glyph
		tab.Label = label
		tab._sideCounts = { Left = 0, Right = 0 }

		button.MouseEnter:Connect(function()
			if tab.Active then
				return
			end
			tween(button, { BackgroundTransparency = 0.55 }, 0.12)
			label.TextColor3 = Lib.Theme.Text
		end)
		button.MouseLeave:Connect(function()
			if tab.Active then
				return
			end
			tween(button, { BackgroundTransparency = 1 }, 0.16)
			label.TextColor3 = Lib.Theme.SubText
		end)
		button.Activated:Connect(function()
			self:SelectTab(tab)
		end)

		table.insert(self.Tabs, tab)
		if #self.Tabs == 1 then self:SelectTab(tab) end
		return tab
	end

	win.CreateTab = win.Tab

	function win:SelectTab(tab)
		if typeof(tab) == "number" then
			tab = self.Tabs[tab]
		end
		if not tab or self.ActiveTab == tab then
			return
		end
		for _, other in ipairs(self.Tabs) do
			local active = (other == tab)
			other.Active = active
			other.Button.Interactable = not active
			other.Button.Selectable = not active
			other.Button.BackgroundColor3 = Lib.Theme.Surface2
			other.Label.TextColor3 = active and Lib.Theme.Text or Lib.Theme.SubText
			if other._iconIsImage then
				other.Glyph.ImageColor3 = Lib.Theme.Accent
				other.Glyph.ImageTransparency = active and 0 or 0.32
			else
				other.Glyph.TextColor3 = active and Lib.Theme.Accent or Lib.Theme.Dim
			end
			other.Bar:TweenSize(
				UDim2.fromOffset(2, active and 16 or 0),
				Enum.EasingDirection.Out,
				Enum.EasingStyle.Quad,
				0.18,
				true
			)
			if active then
				other.Page.Visible = true
				other.Page.GroupTransparency = 1
				local direction = self.ActiveTab and tab.Order < self.ActiveTab.Order and -1 or 1
				other.Page.Position = UDim2.fromOffset(direction * 12, 0)
				tween(other.Page, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.26, Enum.EasingStyle.Quint)
			else
				other.Page.Visible = false
			end
			tween(other.Button, { BackgroundTransparency = active and 0.35 or 1 }, 0.16)
		end
		self.ActiveTab = tab
	end

	function win:Close()
		if self._destroyed then
			return
		end
		self._closing = true
		self:_animateClose()
		task.delay(0.24, function()
			if not self._destroyed then
				self:Destroy()
			end
		end)
	end
	win.Unload = win.Close
	win.Exit = win.Close

	function win:Destroy()
		if self._destroyed then
			return
		end
		self._destroyed = true
		blur:Destroy()
		self.Open = false
		for _, connection in ipairs(self._connections) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		self._connections = {}
		for index, other in ipairs(Lib.Windows) do
			if other == self then
				table.remove(Lib.Windows, index)
				break
			end
		end
		if self.Gui then
			self.Gui:Destroy()
		end
		self.Root = nil
	end

	function win:SaveConfig(name)
		if not fsReady() and not props.ProfileStore then
			return false
		end
		name = name or self._configName
		if type(name) ~= "string" or #name > 40 or not name:match("^[%w _%-]+$") then
			return false
		end

		local payload = {}
		for flag, value in next, self.Flags do
			if not self.ProfileFields or self.ProfileFields[flag] then
			if typeof(value) == "Color3" then
				payload[flag] = {
					__color = {
						math.floor(value.R * 255 + 0.5),
						math.floor(value.G * 255 + 0.5),
						math.floor(value.B * 255 + 0.5),
					},
				}
			elseif typeof(value) == "EnumItem" then
				payload[flag] = { __enum = value.Name }
			elseif typeof(value) == "table" then
				local options = {}
				for _, option in ipairs(value) do
					if typeof(option) == "string" then table.insert(options, option) end
				end
				payload[flag] = options
			elseif typeof(value) == "number" or typeof(value) == "string" or typeof(value) == "boolean" then
				payload[flag] = value
			end
		end

		end
		local ok, encoded = pcall(function()
			return HttpService:JSONEncode(payload)
		end)
		if not ok then
			return false
		end
		local written
		if props.ProfileStore then
			local ok, result = pcall(props.ProfileStore.Save, name, encoded)
			written = ok and result == true
		else
			written = pcall(writefile, configPath(name), encoded)
		end
		if written then
			self._configName = name
		end
		return written
	end

	function win:_saveSoon()
		if self._saveQueued then
			return
		end
		self._saveQueued = true
		task.delay(0.6, function()
			self._saveQueued = false
			if self._autosave and not self._destroyed then
				self:SaveConfig()
			end
		end)
	end

	function win:LoadConfig(name)
		if not props.ProfileStore and (not fsReady() or typeof(readfile) ~= "function") then
			return false
		end
		name = name or self._configName
		if type(name) ~= "string" or #name > 40 or not name:match("^[%w _%-]+$") then
			return false
		end
		local ok, raw
		if props.ProfileStore then ok, raw = pcall(props.ProfileStore.Load, name)
		else ok, raw = pcall(readfile, configPath(name)) end
		if not ok or not raw then
			return false
		end
		local decoded, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not decoded or typeof(data) ~= "table" then
			return false
		end

		for flag, value in next, data do
			if typeof(value) == "table" and typeof(value.__color) == "table" then
				local rgb = value.__color
				value = Color3.fromRGB(rgb[1] or 0, rgb[2] or 0, rgb[3] or 0)
			elseif typeof(value) == "table" and typeof(value.__enum) == "string" then
				local okKey, enumKey = pcall(function()
					return Enum.KeyCode[value.__enum]
				end)
				value = okKey and enumKey or nil
			end

			local setter = self._setters[flag]
			if setter then
				pcall(setter, value)
			elseif value ~= nil then
				self.Flags[flag] = value
			end
		end
		self._configName = name
		return true
	end

	function win:SetAutosave(enabled, name)
		self._autosave = enabled and true or false
		if name then
			self._configName = name
		end
		if self._autosave then
			self:SaveConfig()
		end
	end

	function win:SetKeybind(key)
		self.Keybind = key
	end

	function win:SetToggleKey(key)
		self.Keybind = key
	end

	function win:SetAccent(color)
		Lib:SetAccent(color)
	end

	function win:SetOpenButton(enabled)
		self._openButtonEnabled = enabled ~= false
		self.OpenButton.Visible = (enabled ~= false) and not self.Open
	end

	function win:SetGameName(name)
		if self._destroyed or not self.GameLabel then
			return self.GameName
		end
		applyGameName(name)
		self.GameLabel.TextTransparency = 0.65
		tween(self.GameLabel, { TextTransparency = 0 }, 0.3, Enum.EasingStyle.Quad)
		return self.GameName
	end

	win.SetGame = win.SetGameName

	win.Keybind = props.Keybind or Enum.KeyCode.RightShift

	table.insert(win._connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not win.Keybind or win._destroyed then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == win.Keybind then
			win:Toggle()
		end
	end))

	Lib.LastWindow = win
	table.insert(Lib.Windows, win)

	if props.ConfigName and not props.DeferLoad then
		pcall(function()
			win:LoadConfig(props.ConfigName)
		end)
	end

	return win
end

function Lib:CreateWindow(props)
	return makeWindow(props)
end

Lib.Window = Lib.CreateWindow
Lib.new = Lib.CreateWindow

function Lib:Unload()
	local snapshot = {}
	for index, win in ipairs(Lib.Windows) do
		snapshot[index] = win
	end
	for _, win in ipairs(snapshot) do
		pcall(function()
			win:Destroy()
		end)
	end
	while #notices > 0 do removeNotice(notices[1]) end
	if notifyGui then
		pcall(function()
			notifyGui:Destroy()
		end)
		notifyHolder = nil
	end
	Lib.Windows = {}
end

-- ===========================================================================
-- sections
-- ===========================================================================

local function makeSection(tab, name, side, icon)
	local win = tab.Window
	side = (side == "Right" or side == "right" or side == 2) and "Right" or "Left"
	tab._sideCounts[side] = tab._sideCounts[side] + 1

	local section = setmetatable({
		Window = win,
		Tab = tab,
		Name = tostring(name or ""),
		Icon = icon,
		Side = side,
		Entries = {},
		_order = 0,
	}, { __index = SectionProto })

	local frame = make("Frame", {
		Parent = tab.Columns[tab.Compact and "Left" or side],
		Name = section.Name ~= "" and section.Name or "Section",
		BackgroundColor3 = "Surface",
		BackgroundTransparency = 0.29,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = #tab.Sections + 1,
		ClipsDescendants = false,
		ZIndex = 6,
	})
	corner(frame, 12)
	

	make("UIListLayout", {
		Parent = frame,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 12),
	})
	make("UIPadding", {
		Parent = frame,
		PaddingLeft = UDim.new(0, 18),
		PaddingTop = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
		PaddingBottom = UDim.new(0, 18),
	})

	local header
	if section.Name ~= "" then
		local headerRow = make("Frame", {
			Parent = frame,
			Name = "Header",
			BackgroundTransparency = 1,
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 22),
			ZIndex = 7,
		})
		local shift = 0
		local headerIcon = iconImage(headerRow, section.Icon or section.Name, 12, Lib.Theme.Accent, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			ZIndex = 8,
		})
		if headerIcon then
			bindAccent(headerIcon, "ImageColor3")
			shift = 18
		end
		header = textLabel(headerRow, {
			Name = "Label",
			Text = section.Name,
			Font = Enum.Font.GothamBold,
			TextSize = 18,
			TextColor3 = Lib.Theme.Text,
			Position = UDim2.fromOffset(shift, 0),
			Size = UDim2.new(1, -shift, 1, 0),
			ZIndex = 7,
		})
	end

	local body = make("Frame", {
		Parent = frame,
		Name = "Body",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		ZIndex = 7,
	})
	make("UIListLayout", {
		Parent = body,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 14),
	})

	section.Frame = frame
	section.Body = body
	section.Header = header

	table.insert(tab.Sections, section)
	table.insert(win.Sections, section)
	return section
end

function SectionProto:_nextOrder()
	self._order = self._order + 1
	return self._order
end

local function register(section, frame, title, setter, flag)
	local entry = {
		Frame = frame,
		Title = title or "",
		Section = section,
		Tab = section.Tab,
		Window = section.Window,
	}
	table.insert(section.Entries, entry)
	table.insert(section.Window.Controls, entry)
	if flag and setter then
		section.Window._setters[flag] = setter
	end
	frame.Destroying:Connect(function()
		for _, entries in ipairs({ section.Entries, section.Window.Controls }) do
			for i, existing in ipairs(entries) do
				if existing == entry then table.remove(entries, i) break end
			end
		end
		if flag and section.Window._setters[flag] == setter then section.Window._setters[flag] = nil end
	end)
	return entry
end

local function fireCallback(fn, ...)
	if typeof(fn) ~= "function" then
		return
	end
	local args = { ... }
	task.spawn(function()
		local ok, err = pcall(fn, unpack(args, 1, #args))
		if not ok then
			warn("[Spectre] callback error: " .. tostring(err))
		end
	end)
end

function TabProto:Section(name, side, icon)
	return makeSection(self, name, side, icon)
end

function TabProto:_default()
	if not self._defaultSection then
		self._defaultSection = makeSection(self, "", "Left")
	end
	return self._defaultSection
end

-- ===========================================================================
-- controls
-- ===========================================================================

local ROW_H  = TOUCH and 48 or 44
local ITEM_H = TOUCH and 38 or 32
local SWITCH_W = TOUCH and 44 or 34
local SWITCH_H = TOUCH and 24 or 18
local KNOB_S = TOUCH and 18 or 14

local function rowFrame(section, height, name, clickable)
	local props = {
		Parent = section.Body,
		Name = name or "Row",
		BackgroundColor3 = "Surface3",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, height),
		LayoutOrder = section:_nextOrder(),
		ZIndex = 7,
	}
	if clickable then
		props.AutoButtonColor = false
		props.Text = ""
		return make("TextButton", props)
	end
	return make("Frame", props)
end

local function autoRow(section, name)
	return make("Frame", {
		Parent = section.Body,
		Name = name or "Row",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 7,
	})
end

-- Toggle -------------------------------------------------------------------
function SectionProto:Toggle(opts)
	opts = opts or {}
	local title = opts.Name or opts.Title or "Toggle"
	local flag = opts.Flag or title
	local win = self.Window
	local value = opts.Default == true

	local row = rowFrame(self, ROW_H, title, true)

	local shift = 0
	local rowIcon = iconImage(row, opts.Icon, 13, Lib.Theme.SubText, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ZIndex = 8,
	})
	if rowIcon then
		shift = 19
	end

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(shift, 0),
		Size = UDim2.new(1, -(SWITCH_W + 12 + shift), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local track = make("Frame", {
		Parent = row,
		Name = "Track",
		BackgroundColor3 = "Surface3",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(SWITCH_W, SWITCH_H),
		ZIndex = 8,
	})
	corner(track, SWITCH_H / 2)
	local trackStroke = stroke(track, Lib.Theme.Stroke, 1, 0.2)

	bindAccent(track, "BackgroundColor3", function() return value end)
	bindAccent(trackStroke, "Color", function() return value end)
	local travel = SWITCH_W - KNOB_S - 4

	local knob = make("Frame", {
		Parent = track,
		Name = "Knob",
		BackgroundColor3 = Lib.Theme.SubText,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(KNOB_S, KNOB_S),
		ZIndex = 9,
	})
	corner(knob, KNOB_S / 2)

	local function knobColor(accent)
		return accent.R * 0.299 + accent.G * 0.587 + accent.B * 0.114 > 0.55
			and Color3.fromRGB(28,28,31) or Color3.new(1,1,1)
	end
	bindAccent(knob, "BackgroundColor3", function() return value end, knobColor)
	local function render(animate)
		local knobTarget = UDim2.new(0, value and travel or 2, 0.5, 0)
		if animate then
			tween(track, { BackgroundColor3 = value and Lib.Theme.Accent or Lib.Theme.Surface3 }, 0.18)
			tween(knob, {
				Position = knobTarget,
				BackgroundColor3 = value and knobColor(Lib.Theme.Accent) or Lib.Theme.SubText,
			}, 0.26, Enum.EasingStyle.Back)
			knob.Size = UDim2.fromOffset(KNOB_S + 3, KNOB_S - 2)
			task.delay(0.07, function()
				tween(knob, { Size = UDim2.fromOffset(KNOB_S, KNOB_S) }, 0.22, Enum.EasingStyle.Back)
			end)
		else
			track.BackgroundColor3 = value and Lib.Theme.Accent or Lib.Theme.Surface3
			knob.Position = knobTarget
			knob.BackgroundColor3 = value and knobColor(Lib.Theme.Accent) or Lib.Theme.SubText
		end
		trackStroke.Color = value and Lib.Theme.Accent or Lib.Theme.Stroke
	end

	local function set(newValue, silent)
		value = newValue and true or false
		win.Flags[flag] = value
		render(not silent)
		if not silent then
			fireCallback(opts.Callback, value)
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	row.MouseEnter:Connect(function()
		tween(row, { BackgroundTransparency = 0.86 }, 0.1)
	end)
	row.MouseLeave:Connect(function()
		tween(row, { BackgroundTransparency = 1 }, 0.1)
	end)
	row.Activated:Connect(function()
		set(not value)
	end)

	register(self, row, title, function(v)
		set(v, true)
	end, flag)
	set(value, true)

	return {
		Flag = flag,
		Frame = row,
		Set = set,
		Get = function()
			return value
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
end

-- Button -------------------------------------------------------------------
function SectionProto:Button(opts)
	opts = opts or {}
	local title = opts.Name or opts.Text or "Button"
	local row = rowFrame(self, ROW_H, title, true)
	bindSurface(row, "BackgroundColor3", "Surface2")
	row.BackgroundTransparency = 0.46
	corner(row, 6)
	local rowStroke = stroke(row, Lib.Theme.Stroke, 1, 0.35)

	local rowIcon = iconImage(row, opts.Icon, 13, Lib.Theme.SubText, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		ZIndex = 8,
	})

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
	})

	row.MouseEnter:Connect(function()
		tween(row, { BackgroundColor3 = Lib.Theme.Surface3 }, 0.1)
		rowStroke.Color = Lib.Theme.StrokeHover
		if rowIcon then
			tween(rowIcon, { ImageColor3 = Lib.Theme.Text }, 0.12)
		end
	end)
	row.MouseLeave:Connect(function()
		tween(row, { BackgroundColor3 = Lib.Theme.Surface2 }, 0.1)
		rowStroke.Color = Lib.Theme.Stroke
		if rowIcon then
			tween(rowIcon, { ImageColor3 = Lib.Theme.Accent }, 0.14)
		end
	end)
	row.Activated:Connect(function()
		fireCallback(opts.Callback, nil)
	end)

	local entry = register(self, row, title, nil, nil)
	entry.Frame = row

	return {
		Frame = row,
		Destroy = function()
			row:Destroy()
		end,
		Click = function()
			fireCallback(opts.Callback, nil)
		end,
	}
end

-- Slider -------------------------------------------------------------------
function SectionProto:Slider(opts)
	opts = opts or {}
	local title = opts.Name or "Slider"
	local flag = opts.Flag or title
	local win = self.Window

	local minValue = tonumber(opts.Min or opts.Minimum or 0) or 0
	local maxValue = tonumber(opts.Max or opts.Maximum or 100) or 100
	if maxValue <= minValue then
		maxValue = minValue + 1
	end
	local step = tonumber(opts.Step or opts.Increment or 1)
	if not step or step <= 0 then
		step = (maxValue - minValue) / 100
	end
	local decimals = tonumber(opts.Decimals)
	if decimals == nil then
		decimals = (step % 1 ~= 0) and math.max(0, math.ceil(-math.log10(step))) or 0
	end
	local suffix = opts.Suffix or ""
	local value = tonumber(opts.Default) or minValue
	value = math.clamp(value, minValue, maxValue)

	local row = rowFrame(self, TOUCH and 50 or 42, title, false)

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, -70, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local valueLabel = textLabel(row, {
		Name = "Value",
		Text = fmtNumber(value, decimals) .. suffix,
		TextSize = 18,
		TextColor3 = Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -70, 0, 2),
		Size = UDim2.fromOffset(70, 16),
		ZIndex = 8,
	})

	local hit = textButton(row, {
		Name = "Hit",
		Text = "",
		Position = UDim2.new(0, 0, 0, TOUCH and 20 or 18),
		Size = UDim2.new(1, 0, 0, TOUCH and 30 or 22),
		ZIndex = 9,
	})

	local track = make("Frame", {
		Parent = hit,
		Name = "Track",
		BackgroundColor3 = "Surface3",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 4),
		ZIndex = 9,
	})
	corner(track, 2)

	local fill = make("Frame", {
		Parent = track,
		Name = "Fill",
		BackgroundColor3 = Lib.Theme.Accent,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
		ZIndex = 10,
	})
	corner(fill, 2)
	bindAccent(fill, "BackgroundColor3")

	local knob = make("Frame", {
		Parent = track,
		Name = "Knob",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(10, 10),
		ZIndex = 11,
	})
	corner(knob, 5)
	stroke(knob, Lib.Theme.Background, 1, 0.4)

	local function render()
		local alpha = (value - minValue) / (maxValue - minValue)
		tween(fill, { Size = UDim2.fromScale(alpha, 1) }, 0.12)
		tween(knob, { Position = UDim2.fromScale(alpha, 0.5) }, 0.12)
		valueLabel.Text = fmtNumber(value, decimals) .. suffix
	end

	local function set(newValue, silent)
		newValue = tonumber(newValue) or minValue
		newValue = roundTo(newValue, step)
		value = math.clamp(newValue, minValue, maxValue)
		win.Flags[flag] = value
		render()
		if not silent then
			fireCallback(opts.Callback, value)
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	local dragging = false

	local function moveTo(x)
		local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		set(minValue + (maxValue - minValue) * alpha)
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then return end
			dragging = input
			moveTo(input.Position.X)
		end
	end)
	connectUntilDestroyed(row, UserInputService.InputChanged, function(input)
		if not dragging then
			return
		end
		if matchesPointer(dragging, input, Enum.UserInputType.MouseMovement) then
			moveTo(input.Position.X)
		end
	end)
	connectUntilDestroyed(row, UserInputService.InputEnded, function(input)
		if matchesPointer(dragging, input, Enum.UserInputType.MouseButton1) then
			dragging = false
		end
	end)

	register(self, row, title, function(v)
		set(v, true)
	end, flag)
	set(value, true)

	return {
		Flag = flag,
		Frame = row,
		Set = set,
		Get = function()
			return value
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
end

-- Input --------------------------------------------------------------------
function SectionProto:Input(opts)
	opts = opts or {}
	local title = opts.Name or "Input"
	local flag = opts.Flag or title
	local win = self.Window
	local value = tostring(opts.Default or "")

	local row = rowFrame(self, TOUCH and 54 or 46, title, false)

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 16),
		ZIndex = 8,
	})

	local box = make("Frame", {
		Parent = row,
		Name = "Box",
		BackgroundColor3 = "Surface2",
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, TOUCH and 22 or 19),
		Size = UDim2.new(1, 0, 0, TOUCH and 30 or 26),
		ZIndex = 8,
	})
	corner(box, 6)
	local boxStroke = stroke(box, Lib.Theme.Stroke, 1, 0.25)

	local input = make("TextBox", {
		Parent = box,
		Name = "Field",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		PlaceholderText = opts.Placeholder or title,
		PlaceholderColor3 = Lib.Theme.Dim,
		Text = value,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -16, 1, 0),
		ZIndex = 9,
	})

	local function set(newValue, silent)
		value = tostring(newValue or "")
		if input.Text ~= value then
			input.Text = value
		end
		win.Flags[flag] = value
		if not silent then
			fireCallback(opts.Callback, value)
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	input.Focused:Connect(function()
		tween(boxStroke, { Color = Lib.Theme.Accent }, 0.12)
		tween(box, { BackgroundColor3 = Lib.Theme.Surface3 }, 0.12)
	end)
	input.FocusLost:Connect(function()
		tween(boxStroke, { Color = Lib.Theme.Stroke }, 0.12)
		tween(box, { BackgroundColor3 = Lib.Theme.Surface2 }, 0.12)
		set(input.Text)
	end)

	register(self, row, title, function(v)
		set(v, true)
	end, flag)
	set(value, true)

	return {
		Flag = flag,
		Frame = row,
		Set = set,
		Get = function()
			return value
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
end

-- Dropdown -----------------------------------------------------------------
function SectionProto:Dropdown(opts)
	opts = opts or {}
	local title = opts.Name or "Dropdown"
	local flag = opts.Flag or title
	local win = self.Window
	local multi = opts.Multi == true

	local list = {}
	local rawOptions = opts.Options or opts.Items or {}
	for _, option in ipairs(rawOptions) do
		list[#list + 1] = tostring(option)
	end
	if #list == 0 then
		for key, option in next, rawOptions do
			if typeof(option) == "boolean" then
				if option then
					list[#list + 1] = tostring(key)
				end
			else
				list[#list + 1] = tostring(key)
			end
		end
		table.sort(list)
	end
	if #list == 0 then
		list = { "No options" }
	end

	local searchEnabled = opts.Search
	if searchEnabled == nil then
		searchEnabled = #list > 8
	end

	local selectedSingle = tostring(opts.Default or opts.Selected or list[1])
	local selectedMulti = {}
	if typeof(opts.Default) == "table" then
		for _, item in ipairs(opts.Default) do
			selectedMulti[tostring(item)] = true
		end
		selectedSingle = nil
	end

	local headerHeight = TOUCH and 48 or 44
	local row = autoRow(self, title)
	row.AutomaticSize = Enum.AutomaticSize.None
	row.Size = UDim2.new(1, 0, 0, headerHeight)
	make("UIListLayout", {
		Parent = row,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})

	local header = textButton(row, {
		Name = "Header",
		Text = "",
		Size = UDim2.new(1, 0, 0, headerHeight),
		BackgroundColor3 = "Surface2",
		BackgroundTransparency = 0.48,
		LayoutOrder = 1,
		ZIndex = 8,
	})
	corner(header, 6)
	local headerStroke = stroke(header, Lib.Theme.Stroke, 1, 0.3)

	textLabel(header, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(0.52, -8, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	})

	local summary = textLabel(header, {
		Name = "Summary",
		Text = "",
		TextSize = 18,
		TextColor3 = Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0.52, 0, 0, 0),
		Size = UDim2.new(0.48, -24, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	})

	local chevronAsset = Lib:GetIcon("chevron-down")
	local chevron
	if chevronAsset then
		chevron = make("ImageLabel", {
			Parent = header,
			Name = "Chevron",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = chevronAsset,
			ImageColor3 = Lib.Theme.Dim,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(14, 14),
			Rotation = 0,
			ZIndex = 9,
		})
	else
		chevron = textLabel(header, {
			Name = "Chevron",
			Text = "v",
			TextSize = 13,
			TextColor3 = Lib.Theme.Dim,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.new(1, -24, 0, 0),
			Size = UDim2.fromOffset(20, 30),
			ZIndex = 9,
		})
	end

	local container = make("Frame", {
		Parent = row,
		Name = "List",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		ClipsDescendants = true,
		LayoutOrder = 2,
		ZIndex = 8,
	})

	local panel = make("Frame", {
		Parent = container,
		Name = "Panel",
		BackgroundColor3 = "Surface2",
		BackgroundTransparency = 0.38,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
	})
	corner(panel, 6)
	stroke(panel, Lib.Theme.Stroke, 1, 0.3)

	local searchBox
	if searchEnabled then
		searchBox = make("TextBox", {
			Parent = panel,
			Name = "Filter",
			BackgroundColor3 = "Surface3",
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			TextSize = 16,
			TextColor3 = Lib.Theme.Text,
			PlaceholderText = "Filter",
			PlaceholderColor3 = Lib.Theme.Dim,
			Text = "",
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 0, 22),
			ZIndex = 9,
		})
		corner(searchBox, 4)
		make("UIPadding", {
			Parent = searchBox,
			PaddingLeft = UDim.new(0, 6),
		})
	end

	local scroller = make("ScrollingFrame", {
		Parent = panel,
		Name = "Options",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(4, searchEnabled and 30 or 4),
		Size = UDim2.new(1, -8, 1, searchEnabled and -34 or -8),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Lib.Theme.Surface3,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 9,
	})
	make("UIListLayout", {
		Parent = scroller,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 2),
	})

	local itemRows = {}
	local order = 0

	local function summaryText()
		if multi then
			local picked = {}
			for _, option in ipairs(list) do
				if selectedMulti[option] then
					picked[#picked + 1] = option
				end
			end
			if #picked == 0 then
				return "None"
			elseif #picked <= 2 then
				return table.concat(picked, ", ")
			end
			return picked[1] .. " +" .. (#picked - 1)
		end
		return selectedSingle or "None"
	end

	local function currentValue()
		if multi then
			local picked = {}
			for _, option in ipairs(list) do
				if selectedMulti[option] then
					picked[#picked + 1] = option
				end
			end
			return picked
		end
		return selectedSingle
	end

	local expanded = false
	local function listHeight()
		local visible = 0
		for _, item in ipairs(itemRows) do
			if item.Button.Visible then
				visible = visible + 1
			end
		end
		visible = math.clamp(visible, 1, 5)
		return visible * (ITEM_H + 2) + (searchEnabled and 30 or 0) + 8
	end

	local function layoutList(state)
		local height = state and listHeight() or 0
		tween(container, { Size = UDim2.new(1, 0, 0, height) }, 0.18)
		tween(row, { Size = UDim2.new(1, 0, 0, headerHeight + (state and height + 4 or 0)) }, 0.18)
	end
	layoutList(false)

	local function setExpanded(state)
		expanded = state
		layoutList(state)
		if state then
			panel.Position = UDim2.fromOffset(0, -5)
			tween(panel, { Position = UDim2.fromOffset(0, 0) }, 0.18, Enum.EasingStyle.Quint)
		end
		if chevronAsset then
			tween(chevron, {
				Rotation = state and 180 or 0,
				ImageColor3 = Lib.Theme.Accent,
			}, 0.24, Enum.EasingStyle.Quint)
		else
			chevron.Text = state and "^" or "v"
			chevron.TextColor3 = state and Lib.Theme.Accent or Lib.Theme.Dim
		end
		if state then
			header.BackgroundColor3 = Lib.Theme.Surface3
		else
			header.BackgroundColor3 = Lib.Theme.Surface2
		end
	end

	local function refreshRow(item)
		local option = item.Option
		if multi then
			local on = selectedMulti[option] == true
			tween(item.Check, { BackgroundColor3 = on and Lib.Theme.Accent or Lib.Theme.Surface3 }, 0.12)
			item.Check.BackgroundTransparency = on and 0.84 or 0.6
			item.Tick.Visible = on
			tween(item.Label, { TextColor3 = on and Lib.Theme.Text or Lib.Theme.SubText }, 0.12)
		else
			local on = selectedSingle == option
			item.Tick.Visible = on
			tween(item.Label, { TextColor3 = on and Lib.Theme.Text or Lib.Theme.SubText }, 0.12)
		end
	end

	local function refresh()
		summary.Text = summaryText()
		for _, item in ipairs(itemRows) do
			refreshRow(item)
		end
	end

	local function commit(silent)
		refresh()
		win.Flags[flag] = currentValue()
		if not silent then
			fireCallback(opts.Callback, currentValue())
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	for _, option in ipairs(list) do
		order = order + 1
		local item = textButton(scroller, {
			Name = option,
			Text = "",
			Size = UDim2.new(1, 0, 0, ITEM_H),
			LayoutOrder = order,
			BackgroundTransparency = 1,
			ZIndex = 10,
		})

		local check = make("Frame", {
			Parent = item,
			Name = "Check",
			BackgroundColor3 = "Surface3",
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0),
			Size = UDim2.fromOffset(13, 13),
			ZIndex = 11,
		})
		corner(check, 3)
		if not multi then
			check.BackgroundTransparency = 1
		end

		local tick = make("ImageLabel", {
			Parent = item, Name = "Tick", Image = Lib:GetIcon("check"),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 4, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(13, 13),
			Visible = false,
			ZIndex = 12,
		})

		local label = textLabel(item, {
			Name = "Label",
			Text = option,
			TextSize = 16,
			TextColor3 = Lib.Theme.SubText,
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -30, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 11,
		})


		item.MouseEnter:Connect(function()
			item.BackgroundTransparency = 0.85
			item.BackgroundColor3 = Lib.Theme.Surface3
		end)
		item.MouseLeave:Connect(function()
			item.BackgroundTransparency = 1
		end)
		item.Activated:Connect(function()
			if multi then
				selectedMulti[option] = not selectedMulti[option] or nil
				commit()
			else
				selectedSingle = option
				commit()
				setExpanded(false)
			end
		end)

		itemRows[#itemRows + 1] = { Button = item, Option = option, Check = check, Tick = tick, Label = label }
	end

	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local query = string.lower(searchBox.Text)
			for _, item in ipairs(itemRows) do
				item.Button.Visible = query == ""
					or string.find(string.lower(item.Option), query, 1, true) ~= nil
			end
			if expanded then
				layoutList(true)
			end
		end)
	end

	header.Activated:Connect(function()
		setExpanded(not expanded)
	end)
	header.MouseEnter:Connect(function()
		if not expanded then
			header.BackgroundColor3 = Lib.Theme.Surface3
		end
	end)
	header.MouseLeave:Connect(function()
		if not expanded then
			header.BackgroundColor3 = Lib.Theme.Surface2
		end
	end)
	connectUntilDestroyed(row, UserInputService.InputBegan, function(input)
		if not expanded then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not isInside(header, input) and not isInside(panel, input) then
			setExpanded(false)
		end
	end)

	local function set(newValue, silent)
		if multi then
			if typeof(newValue) == "table" then
				selectedMulti = {}
				for _, option in ipairs(newValue) do
					selectedMulti[tostring(option)] = true
				end
			end
		else
			if newValue ~= nil then
				selectedSingle = tostring(newValue)
			end
		end
		commit(silent)
	end

	register(self, row, title, function(v)
		set(v, true)
	end, flag)
	refresh()
	win.Flags[flag] = currentValue()

	return {
		Flag = flag,
		Frame = row,
		Set = set,
		Get = currentValue,
		Destroy = function()
			row:Destroy()
		end,
	}
end

-- Keybind ------------------------------------------------------------------
function SectionProto:Keybind(opts)
	opts = opts or {}
	local title = opts.Name or "Keybind"
	local flag = opts.Flag or title
	local win = self.Window
	local value = opts.Default

	local row = rowFrame(self, ROW_H, title, false)

	local keyIcon = iconImage(row, opts.Icon or "keyboard", 13, Lib.Theme.Dim, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		ZIndex = 8,
	})
	local keyShift = keyIcon and 19 or 0

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(keyShift, 0),
		Size = UDim2.new(1, -(84 + keyShift), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local keyButton = textButton(row, {
		Name = "Key",
		Text = "",
		BackgroundColor3 = "Surface2",
		BackgroundTransparency = 0.48,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(TOUCH and 88 or 78, TOUCH and 28 or 22),
		ZIndex = 8,
	})
	corner(keyButton, 5)
	local keyStroke = stroke(keyButton, Lib.Theme.Stroke, 1, 0.25)

	local keyLabel = textLabel(keyButton, {
		Name = "Text",
		Text = "None",
		TextSize = 16,
		TextColor3 = Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
	})

	local listening = false

	local function keyName(key)
		if key == nil then
			return "None"
		end
		if typeof(key) == "EnumItem" then
			return key.Name
		end
		return tostring(key)
	end

	local function render()
		keyLabel.Text = listening and "..." or keyName(value)
		keyLabel.TextColor3 = listening and Lib.Theme.Accent or (value and Lib.Theme.Text or Lib.Theme.SubText)
		tween(keyStroke, { Color = listening and Lib.Theme.Accent or Lib.Theme.Stroke }, 0.12)
	end

	local function set(newKey, silent)
		if newKey ~= nil and typeof(newKey) ~= "EnumItem" then
			local ok, enumKey = pcall(function()
				return Enum.KeyCode[tostring(newKey)]
			end)
			newKey = ok and enumKey or nil
		end
		value = newKey
		win.Flags[flag] = value and value.Name or nil
		render()
		if not silent then
			fireCallback(opts.Callback, value)
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	keyButton.Activated:Connect(function()
		listening = true
		render()
	end)
	keyButton.MouseButton2Click:Connect(function()
		set(nil)
	end)

	connectUntilDestroyed(row, UserInputService.InputBegan, function(input, processed)
		if not listening then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
			listening = false
			set(nil)
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			listening = false
			render()
			return
		end
		listening = false
		set(input.KeyCode)
	end)

	register(self, row, title, function(v)
		set(v, true)
	end, flag)
	set(value, true)

	return {
		Flag = flag,
		Frame = row,
		Set = set,
		Get = function()
			return value
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
end

-- Text ---------------------------------------------------------------------
function SectionProto:Label(opts)
	opts = opts or {}
	local title = opts.Name or opts.Text or ""
	local valueText = opts.Value or opts.Text2 or ""
	local row = rowFrame(self, TOUCH and 24 or 20, title, false)

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 18,
		TextColor3 = opts.Color or Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0.6, 0, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})
	textLabel(row, {
		Name = "Value",
		Text = valueText,
		TextSize = 16,
		TextColor3 = opts.ValueColor or Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(0.6, 0, 0, 0),
		Size = UDim2.new(0.4, 0, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	register(self, row, title, nil, nil)

	local api = {
		Frame = row,
		Set = function(newText)
			title = tostring(newText or "")
			row:FindFirstChild("Label").Text = title
		end,
		SetValue = function(newText)
			valueText = tostring(newText or "")
			row:FindFirstChild("Value").Text = valueText
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
	return api
end

function SectionProto:Paragraph(opts)
	opts = opts or {}
	local content = opts.Text or opts.Name or ""
	local title = opts.Title

	local row = autoRow(self, "Paragraph")

	if title then
		textLabel(row, {
			Name = "Title",
			Text = title,
			TextSize = 18,
			TextColor3 = Lib.Theme.Text,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 16),
			ZIndex = 8,
		})
	end

	local body = textLabel(row, {
		Name = "Body",
		Text = content,
		TextSize = 18,
		TextColor3 = opts.Color or Lib.Theme.SubText,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(0, title and 24 or 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 8,
	})

	register(self, row, title or content, nil, nil)

	return {
		Frame = row,
		Set = function(newText)
			body.Text = tostring(newText or "")
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
end

function SectionProto:Divider()
	local row = rowFrame(self, 9, "Divider", false)
	make("Frame", {
		Parent = row,
		Name = "Line",
		BackgroundColor3 = Lib.Theme.Stroke,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 0.4,
		ZIndex = 8,
	})
	register(self, row, "", nil, nil)
	return { Frame = row }
end

function SectionProto:Space(height)
	local row = rowFrame(self, tonumber(height) or 6, "Space", false)
	register(self, row, "", nil, nil)
	return { Frame = row }
end

-- tab level shortcuts -------------------------------------------------------
function TabProto:Toggle(opts)
	return self:_default():Toggle(opts)
end

function TabProto:Button(opts)
	return self:_default():Button(opts)
end

function TabProto:Slider(opts)
	return self:_default():Slider(opts)
end

function TabProto:Input(opts)
	return self:_default():Input(opts)
end

function TabProto:Dropdown(opts)
	return self:_default():Dropdown(opts)
end

function TabProto:Keybind(opts)
	return self:_default():Keybind(opts)
end

function TabProto:Label(opts)
	return self:_default():Label(opts)
end

function TabProto:Paragraph(opts)
	return self:_default():Paragraph(opts)
end

function TabProto:Divider()
	return self:_default():Divider()
end

function TabProto:Space(height)
	return self:_default():Space(height)
end

-- Colorpicker ---------------------------------------------------------------
function SectionProto:Colorpicker(opts)
	opts = opts or {}
	local title = opts.Name or "Color"
	local flag = opts.Flag or title
	local win = self.Window
	local color = typeof(opts.Default) == "Color3" and opts.Default or Lib.Theme.Accent
	local h, s, v = color:ToHSV()

	local row = autoRow(self, title)
	make("UIListLayout", {
		Parent = row,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})

	local header = textButton(row, {
		Name = "Header",
		Text = "",
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 8,
	})

	textLabel(header, {
		Name = "Label",
		Text = title,
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -54, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	})

	local swatch = make("Frame", {
		Parent = header,
		Name = "Swatch",
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(44, 18),
		ZIndex = 9,
	})
	corner(swatch, 4)
	local swatchStroke = stroke(swatch, Lib.Theme.Stroke, 1, 0.1)

	local panel = make("Frame", {
		Parent = row,
		Name = "Panel",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		ClipsDescendants = true,
		LayoutOrder = 2,
		ZIndex = 8,
	})

	local sv = make("Frame", {
		Parent = panel,
		Name = "SV",
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 84),
		ClipsDescendants = true,
		ZIndex = 9,
	})
	corner(sv, 4)
	sv.BackgroundColor3 = Color3.new(1, 1, 1)
	local spectrum = make("UIGradient", {
		Parent = sv, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1)),
	})
	local svValue = make("Frame", {
		Parent = sv,
		Name = "Value",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 10,
	})
	make("UIGradient", {
		Parent = svValue,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Rotation = 90,
	})

	local svCursor = make("Frame", {
		Parent = sv,
		Name = "Cursor",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		ZIndex = 12,
	})
	corner(svCursor, 6)
	stroke(svCursor, Color3.new(1, 1, 1), 2, 0.1)

	local hue = make("Frame", {
		Parent = panel,
		Name = "Hue",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 90),
		Size = UDim2.new(1, 0, 0, 10),
		ZIndex = 9,
	})
	corner(hue, 4)
	make("UIGradient", {
		Parent = hue,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
		}),
		Rotation = 0,
	})

	local hueCursor = make("Frame", {
		Parent = hue,
		Name = "Cursor",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(3, 14),
		ZIndex = 11,
	})
	corner(hueCursor, 2)

	local svHit = textButton(sv, {
		Name = "Hit",
		Text = "",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 13,
	})
	local hueHit = textButton(hue, {
		Name = "Hit",
		Text = "",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 13,
	})

	local rgbRow = make("Frame", {
		Parent = panel,
		Name = "RGB",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 24),
		ZIndex = 9,
	})

	local boxes = {}
	local channels = { "R", "G", "B" }

	for index, channel in ipairs(channels) do
		local box = make("Frame", {
			Parent = rgbRow,
			Name = channel,
			BackgroundColor3 = "Surface2",
			BorderSizePixel = 0,
			Position = UDim2.new((index - 1) / 3, index == 1 and 0 or 4, 0, 0),
			Size = UDim2.new(1 / 3, index == 3 and 0 or -4, 0, 24),
			ZIndex = 10,
		})
		corner(box, 5)
		stroke(box, Lib.Theme.Stroke, 1, 0.3)

		textLabel(box, {
			Name = "Tag",
			Text = channel,
			TextSize = 11,
			TextColor3 = Lib.Theme.Dim,
			Position = UDim2.fromOffset(7, 0),
			Size = UDim2.fromOffset(10, 24),
			ZIndex = 11,
		})

		local field = make("TextBox", {
			Parent = box,
			Name = "Field",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextColor3 = Lib.Theme.Text,
			Text = "0",
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -26, 1, 0),
			ZIndex = 11,
		})
		boxes[channel] = field
	end

	local open = false
	local function setOpen(state)
		open = state
		tween(panel, { Size = UDim2.new(1, 0, 0, state and 174 or 0) }, 0.2, Enum.EasingStyle.Quint)
		swatchStroke.Color = state and Lib.Theme.Accent or Lib.Theme.Stroke
	end

	local function channelValues()
		return math.floor(color.R * 255 + 0.5),
			math.floor(color.G * 255 + 0.5),
			math.floor(color.B * 255 + 0.5)
	end

	local function render()
		spectrum.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1))
		svCursor.Position = UDim2.fromScale(s, 1 - v)
		hueCursor.Position = UDim2.fromScale(h, 0.5)
		swatch.BackgroundColor3 = color

		local r, g, b = channelValues()
		local values = { R = r, G = g, B = b }
		for channel, field in next, boxes do
			if not field:IsFocused() then
				field.Text = tostring(values[channel])
			end
		end
	end

	local function applyHSV(silent)
		color = Color3.fromHSV(h, s, v)
		win.Flags[flag] = color
		render()
		if not silent then
			fireCallback(opts.Callback, color)
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	local function set(newColor, silent)
		if typeof(newColor) ~= "Color3" then
			return
		end
		color = newColor
		h, s, v = color:ToHSV()
		win.Flags[flag] = color
		render()
		if not silent then
			fireCallback(opts.Callback, color)
		end
		if win._autosave and not silent then
			win:_saveSoon()
		end
	end

	local presets = {
		{ "White", Color3.new(1, 1, 1) }, { "Black", Color3.new(0, 0, 0) },
		{ "Lavender", Color3.fromRGB(161, 137, 255) }, { "Mint", Color3.fromRGB(100, 223, 181) },
	}
	for index, preset in ipairs(presets) do
		local tile = textButton(panel, {
			Name = preset[1], BackgroundColor3 = preset[2], BackgroundTransparency = 0,
			Position = UDim2.new((index - 1) / 4, 2, 0, 140), Size = UDim2.new(0.25, -4, 0, 28), ZIndex = 10,
		})
		corner(tile, 6)
		local outline = stroke(tile, Lib.Theme.StrokeHover, 1, 0)
		tile.Activated:Connect(function()
			set(preset[2])
			outline.Transparency = 1
			tween(outline, { Transparency = 0 }, 0.2)
		end)
	end

	local function dragArea(target, onMove)
		local dragging = false
		target.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if dragging then return end
			dragging = input
				onMove(input.Position)
			end
		end)
		connectUntilDestroyed(row, UserInputService.InputChanged, function(input)
			if not dragging then
				return
			end
			if matchesPointer(dragging, input, Enum.UserInputType.MouseMovement) then
				onMove(input.Position)
			end
		end)
		connectUntilDestroyed(row, UserInputService.InputEnded, function(input)
			if matchesPointer(dragging, input, Enum.UserInputType.MouseButton1) then
				dragging = false
			end
		end)
	end

	dragArea(svHit, function(position)
		local alpha = math.clamp((position.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
		local beta = math.clamp((position.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
		s = alpha
		v = 1 - beta
		applyHSV()
	end)

	dragArea(hueHit, function(position)
		h = math.clamp((position.X - hue.AbsolutePosition.X) / math.max(hue.AbsoluteSize.X, 1), 0, 1)
		applyHSV()
	end)

	for channel, field in next, boxes do
		field.FocusLost:Connect(function()
			local number = tonumber(field.Text)
			if not number then
				render()
				return
			end
			number = math.clamp(math.floor(number + 0.5), 0, 255)
			local r, g, b = channelValues()
			if channel == "R" then
				r = number
			elseif channel == "G" then
				g = number
			else
				b = number
			end
			set(Color3.fromRGB(r, g, b))
		end)
	end

	header.Activated:Connect(function()
		setOpen(not open)
	end)

	register(self, row, title, function(value)
		set(value, true)
	end, flag)
	render()
	win.Flags[flag] = color

	return {
		Flag = flag,
		Frame = row,
		Set = set,
		Get = function()
			return color
		end,
		Destroy = function()
			row:Destroy()
		end,
	}
end

function TabProto:Colorpicker(opts)
	return self:_default():Colorpicker(opts)
end

SectionProto.Text = SectionProto.Label

return Lib

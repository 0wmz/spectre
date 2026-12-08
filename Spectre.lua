--!nonstrict
--[[
	Spectre  ·  v1.2.0
	Single-file interface library for Roblox executor scripts.
	Pure black theme, spring animations, PC + mobile, floating reopen button,
	game-name plaque in the footer.

	Load:
		local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/ojbs-ui/main/Spectre.lua"))()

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
Lib.Version = "1.2.0"
Lib.Flags   = {}
Lib.Windows = {}
Lib.Touch   = TOUCH

-- pure black base, near-black surfaces
Lib.Theme = {
	Background  = Color3.fromRGB(0, 0, 0),
	Surface     = Color3.fromRGB(10, 10, 11),
	Surface2    = Color3.fromRGB(15, 15, 17),
	Surface3    = Color3.fromRGB(23, 23, 26),
	Stroke      = Color3.fromRGB(34, 34, 38),
	StrokeHover = Color3.fromRGB(58, 58, 64),
	Accent      = Color3.fromRGB(124, 92, 255),
	AccentDark  = Color3.fromRGB(16, 12, 28),
	Text        = Color3.fromRGB(240, 240, 245),
	SubText     = Color3.fromRGB(146, 146, 158),
	Dim         = Color3.fromRGB(98, 98, 110),
	Success     = Color3.fromRGB(92, 204, 150),
	Warning     = Color3.fromRGB(232, 178, 96),
	Error       = Color3.fromRGB(236, 104, 112),
	Shadow      = Color3.fromRGB(0, 0, 0),
}

-- ===========================================================================
-- primitives
-- ===========================================================================

local function make(class, props)
	local inst = Instance.new(class)
	local parent = props and props.Parent
	if props then
		for key, value in next, props do
			if key ~= "Parent" then
				inst[key] = value
			end
		end
	end
	if parent then
		inst.Parent = parent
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
		TextSize = 13,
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
		TextSize = 13,
		TextColor3 = Lib.Theme.Text,
		Text = "",
	}
	for key, value in next, props or {} do
		data[key] = value
	end
	return make("TextButton", data)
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

local function uiScale()
	local viewport = currentViewport()
	local scale = math.min(viewport.X / 1366, viewport.Y / 768)
	if TOUCH then
		scale = math.min(scale, 0.92)
	end
	return math.clamp(scale, 0.62, 1.12)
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

local function bindAccent(inst, property)
	accentTargets[#accentTargets + 1] = { inst, property }
	inst[property] = Lib.Theme.Accent
	return inst
end

function Lib:SetAccent(color)
	Lib.Theme.Accent = color
	for _, target in ipairs(accentTargets) do
		pcall(function()
			target[1][target[2]] = color
		end)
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
	gui.IgnoreGuiInset = true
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

function Lib:Notify(options)
	if typeof(options) == "string" then
		options = { Title = options }
	end
	options = options or {}

	local title = options.Title or options.title or "Notice"
	local body = options.Text or options.text or options.Description or ""
	local duration = tonumber(options.Duration or options.duration or 4) or 4
	local kind = string.lower(tostring(options.Type or options.type or "info"))
	local color = Lib.Theme[NOTIFY_COLORS[kind] or "Accent"] or Lib.Theme.Accent

	ensureNotify()
	notifyOrder = notifyOrder + 1

	local card = make("CanvasGroup", {
		Parent = notifyHolder,
		Name = "Notify",
		LayoutOrder = notifyOrder,
		Size = UDim2.new(1, 0, 0, body ~= "" and 68 or 52),
		BackgroundColor3 = Lib.Theme.Surface2,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 1,
	})
	corner(card, 9)
	local cardStroke = stroke(card, Lib.Theme.Stroke, 1, 0.2)

	make("Frame", {
		Parent = card,
		Name = "AccentBar",
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.new(0, 0, 0, 8),
	})

	textLabel(card, {
		Name = "Title",
		Text = title,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.new(0, 14, 0, 10),
		Size = UDim2.new(1, -48, 0, 16),
	})

	if body ~= "" then
		textLabel(card, {
			Name = "Body",
			Text = body,
			TextSize = 12,
			TextColor3 = Lib.Theme.SubText,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.new(0, 14, 0, 28),
			Size = UDim2.new(1, -30, 0, 32),
		})
	end

	local close = textButton(card, {
		Name = "Dismiss",
		Text = "×",
		TextSize = 16,
		TextColor3 = Lib.Theme.Dim,
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(1, -28, 0, 6),
		ZIndex = 3,
	})
	close.MouseEnter:Connect(function()
		tween(close, { TextColor3 = Lib.Theme.Text }, 0.1)
	end)
	close.MouseLeave:Connect(function()
		tween(close, { TextColor3 = Lib.Theme.Dim }, 0.12)
	end)

	local bar = make("Frame", {
		Parent = card,
		Name = "Timer",
		BackgroundColor3 = color,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2),
		Position = UDim2.new(0, 0, 1, -2),
	})

	card.Position = UDim2.fromOffset(36, 0)
	tween(card, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.32, Enum.EasingStyle.Quint)

	local dead = false
	local function dismiss()
		if dead then
			return
		end
		dead = true
		tween(card, { GroupTransparency = 1, Position = UDim2.fromOffset(30, 0) }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		bar.Visible = false
		task.delay(0.24, function()
			card:Destroy()
		end)
	end

	close.MouseButton1Click:Connect(dismiss)
	tween(bar, { Size = UDim2.new(0, 0, 0, 2) }, math.max(duration, 0.5), Enum.EasingStyle.Linear)

	if duration > 0 then
		task.delay(duration, dismiss)
	end

	return { Dismiss = dismiss, Frame = card }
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
	return "Universal"
end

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
		_autosave = props.Autosave == true,
		_configName = props.ConfigName,
		_destroyed = false,
		_open = true,
		_width = TOUCH and 560 or 620,
		_height = TOUCH and 460 or 440,
		_minimized = false,
		Open = true,
	}

	local size = props.Size
	if typeof(size) == "UDim2" then
		win._width = size.X.Offset
		win._height = size.Y.Offset
	end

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
		BackgroundColor3 = Lib.Theme.Background,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		GroupTransparency = 0,
		ZIndex = 1,
	})
	win.Body = body
	corner(body, 10)
	local bodyStroke = stroke(body, Lib.Theme.Stroke, 1, 0.1)
	win.BodyStroke = bodyStroke

	local scale = make("UIScale", { Parent = root, Scale = uiScale() })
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

	local logo = make("Frame", {
		Parent = topbar,
		Name = "Mark",
		BackgroundColor3 = Lib.Theme.Accent,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0, 23),
		Size = UDim2.fromOffset(4, 18),
		ZIndex = 6,
	})
	corner(logo, 2)
	bindAccent(logo, "BackgroundColor3")

	local titleLabel = textLabel(topbar, {
		Name = "Title",
		Text = win.Title,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		Position = UDim2.new(0, 28, 0, 8),
		Size = UDim2.new(0.45, -30, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})

	textLabel(topbar, {
		Name = "Subtitle",
		Text = win.Subtitle,
		TextSize = 11,
		TextColor3 = Lib.Theme.Dim,
		Position = UDim2.new(0, 28, 0, 24),
		Size = UDim2.new(0.45, -30, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})

	local function iconButton(name, glyph, xOffset, onClick)
		local btn = textButton(topbar, {
			Name = name,
			Text = glyph,
			TextSize = 15,
			TextColor3 = Lib.Theme.SubText,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, xOffset, 0, 23),
			Size = UDim2.fromOffset(TOUCH and 30 or 24, TOUCH and 30 or 24),
			ZIndex = 7,
		})
		corner(btn, 7)
		btn.MouseEnter:Connect(function()
			tween(btn, { BackgroundTransparency = 0.35, BackgroundColor3 = Lib.Theme.Surface3 }, 0.12)
			btn.TextColor3 = Lib.Theme.Text
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, { BackgroundTransparency = 1 }, 0.14)
			btn.TextColor3 = Lib.Theme.SubText
		end)
		btn.MouseButton1Click:Connect(onClick)
		return btn
	end

	local closeBtn = iconButton("Close", "×", -10, function()
		win:Hide()
	end)
	local minBtn = iconButton("Minimize", "–", TOUCH and -46 or -38, function()
		win:Minimize()
	end)
	win.CloseButton = closeBtn
	win.MinButton = minBtn

	-- search ---------------------------------------------------------------
	local searchBox = make("Frame", {
		Parent = topbar,
		Name = "Search",
		BackgroundColor3 = Lib.Theme.Surface,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, TOUCH and -82 or -70, 0, 23),
		Size = UDim2.fromOffset(TOUCH and 130 or 168, TOUCH and 28 or 24),
		ZIndex = 6,
	})
	corner(searchBox, 7)
	local searchStroke = stroke(searchBox, Lib.Theme.Stroke, 1, 0.4)

	textLabel(searchBox, {
		Text = "⌕",
		TextSize = 13,
		TextColor3 = Lib.Theme.Dim,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.fromOffset(16, 24),
		ZIndex = 7,
	})
	local searchInput = make("TextBox", {
		Parent = searchBox,
		Name = "Input",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		PlaceholderText = "Search",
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
		win:_filter(searchInput.Text)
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
	make("UIListLayout", {
		Parent = sideList,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})
	win.TabList = sideList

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

	make("Frame", {
		Parent = body,
		Name = "Divider",
		BackgroundColor3 = Lib.Theme.Stroke,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(160, 46),
		Size = UDim2.new(0, 1, 1, -74),
		ZIndex = 4,
	})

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
		TextSize = 10,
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
		TextSize = 10,
		TextColor3 = Lib.Theme.Dim,
		Size = UDim2.fromOffset(0, 12),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 7,
	})

	-- game name plaque
	local gamePill = make("Frame", {
		Parent = footer,
		Name = "Game",
		BackgroundColor3 = Lib.Theme.Surface2,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(TOUCH and 182 or 168, TOUCH and 21 or 18),
		ClipsDescendants = true,
		ZIndex = 7,
	})
	corner(gamePill, 5)
	stroke(gamePill, Lib.Theme.Stroke, 1, 0.3)

	textLabel(gamePill, {
		Name = "Glyph",
		Text = "▣",
		TextSize = 9,
		TextColor3 = Lib.Theme.Dim,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.fromOffset(12, TOUCH and 21 or 18),
		ZIndex = 8,
	})

	local gameLabel = textLabel(gamePill, {
		Name = "GameName",
		Text = "",
		TextSize = 10,
		TextColor3 = Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(22, 0),
		Size = UDim2.new(1, -30, 1, 0),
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

	-- reopen button --------------------------------------------------------
	local openButton = textButton(win.Gui, {
		Name = "Spectre_OpenButton",
		Text = "◈",
		Font = Enum.Font.GothamBold,
		TextSize = TOUCH and 22 or 18,
		TextColor3 = Lib.Theme.Text,
		BackgroundColor3 = Lib.Theme.Surface2,
		BackgroundTransparency = 0.05,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(44, 96),
		Size = UDim2.fromOffset(TOUCH and 54 or 46, TOUCH and 54 or 46),
		Visible = false,
		ZIndex = 50,
	})
	corner(openButton, 999)
	local openStroke = stroke(openButton, Lib.Theme.Accent, 1, 0.15)
	win.OpenButton = openButton

	local openScale = make("UIScale", { Parent = openButton, Scale = 1 })

	-- drag -----------------------------------------------------------------
	local dragging, dragStart, startCenter = false, nil, nil

	topbar.InputBegan:Connect(function(input)
		if not isPointer(input) then
			return
		end
		if isInside(searchBox, input) or isInside(closeBtn, input) or isInside(minBtn, input) then
			return
		end
		dragging = true
		dragStart = input.Position
		startCenter = root.AbsolutePosition + root.AbsoluteSize / 2
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging or not isPointerMove(input) then
			return
		end
		local viewport = currentViewport()
		local delta = input.Position - dragStart
		local halfW = root.AbsoluteSize.X / 2
		local halfH = root.AbsoluteSize.Y / 2
		local targetX = startCenter.X + delta.X
		local targetY = startCenter.Y + delta.Y

		if halfW * 2 <= viewport.X then
			targetX = math.clamp(targetX, halfW, viewport.X - halfW)
		end
		if halfH * 2 <= viewport.Y then
			targetY = math.clamp(targetY, halfH, viewport.Y - halfH)
		end

		root.Position = UDim2.fromOffset(targetX, targetY)
	end)

	-- open button drag / tap -----------------------------------------------
	local obDragging, obMoved, obStart, obOrigin = false, false, nil, nil

	openButton.InputBegan:Connect(function(input)
		if not isPointer(input) then
			return
		end
		obDragging = true
		obMoved = false
		obStart = input.Position
		obOrigin = Vector2.new(openButton.AbsolutePosition.X, openButton.AbsolutePosition.Y)
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				obDragging = false
			end
		end)
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not obDragging or not isPointerMove(input) then
			return
		end
		local delta = input.Position - obStart
		if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
			obMoved = true
		end
		local viewport = currentViewport()
		local halfW, halfH = openButton.AbsoluteSize.X / 2, openButton.AbsoluteSize.Y / 2
		local newX = math.clamp(obOrigin.X + delta.X, halfW + 4, viewport.X - halfW - 4)
		local newY = math.clamp(obOrigin.Y + delta.Y, halfH + 4, viewport.Y - halfH - 4)
		openButton.Position = UDim2.fromOffset(newX + halfW, newY + halfH)
	end)

	openButton.MouseButton1Click:Connect(function()
		if obMoved then
			obMoved = false
			return
		end
		win:Show()
	end)
	openButton.MouseEnter:Connect(function()
		tween(openButton, { BackgroundColor3 = Lib.Theme.Surface3 }, 0.15)
		openStroke.Color = Lib.Theme.Accent
	end)
	openButton.MouseLeave:Connect(function()
		tween(openButton, { BackgroundColor3 = Lib.Theme.Surface2 }, 0.15)
	end)

	-- viewport changes -----------------------------------------------------
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if win._destroyed then
				return
			end
			win._fitScale = uiScale()
			scale.Scale = win._fitScale
			local viewport = currentViewport()
			local pos = root.AbsolutePosition + root.AbsoluteSize / 2
			root.Position = UDim2.fromOffset(
				math.clamp(pos.X, root.AbsoluteSize.X / 2, math.max(root.AbsoluteSize.X / 2, viewport.X - root.AbsoluteSize.X / 2)),
				math.clamp(pos.Y, root.AbsoluteSize.Y / 2, math.max(root.AbsoluteSize.Y / 2, viewport.Y - root.AbsoluteSize.Y / 2))
			)
		end)
	end

	-- open / close ---------------------------------------------------------
	local function setOpenButtonVisible(state)
		openButton.Visible = state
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
		self.Root.Visible = true
		setOpenButtonVisible(false)
		self.Body.GroupTransparency = 1
		self.Scale.Scale = self._fitScale * 0.965
		tween(self.Body, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
		tween(self.Scale, { Scale = self._fitScale }, 0.34, Enum.EasingStyle.Back)
		tween(self.Shadow, { ImageTransparency = 0.45 }, 0.28)
		tween(self.BodyStroke, { Transparency = 0.1 }, 0.3)
	end

	function win:_animateClose()
		if self._destroyed then
			return
		end
		self.Open = false
		tween(self.Body, { GroupTransparency = 1 }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(self.Scale, { Scale = self._fitScale * 0.94 }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(self.Shadow, { ImageTransparency = 1 }, 0.18)
		task.delay(0.2, function()
			if not self._destroyed and not self.Open then
				self.Root.Visible = false
				setOpenButtonVisible(true)
			end
		end)
	end

	function win:Show()
		if self.Open then
			return
		end
		self:_animateOpen()
	end

	function win:Hide()
		if not self.Open then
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

	-- flags ----------------------------------------------------------------
	function win:_filter(query)
		query = string.lower(tostring(query or ""))
		local searching = query ~= ""

		for _, entry in ipairs(self.Controls) do
			local title = string.lower(tostring(entry.Title or ""))
			local match = not searching or string.find(title, query, 1, true) ~= nil
			entry.Frame.Visible = match
		end

		for _, section in ipairs(self.Sections) do
			if #section.Entries == 0 then
				section.Frame.Visible = not searching
			else
				local any = false
				for _, entry in ipairs(section.Entries) do
					if entry.Frame.Visible then
						any = true
						break
					end
				end
				section.Frame.Visible = any
			end
		end

		for _, tab in ipairs(self.Tabs) do
			tab.Columns.Left.CanvasPosition = Vector2.new()
			tab.Columns.Right.CanvasPosition = Vector2.new()
		end
	end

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
			BackgroundColor3 = Lib.Theme.Surface2,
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

		local glyph = textLabel(button, {
			Name = "Glyph",
			Text = icon or "•",
			TextSize = 13,
			TextColor3 = Lib.Theme.Dim,
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.fromOffset(18, TOUCH and 36 or 30),
			ZIndex = 7,
		})
		local label = textLabel(button, {
			Name = "Label",
			Text = tab.Name,
			TextSize = 12,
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
				Padding = UDim.new(0, 10),
			})
			make("UIPadding", {
				Parent = frame,
				PaddingRight = UDim.new(0, 2),
				PaddingBottom = UDim.new(0, 16),
			})
			return frame
		end

		tab.Columns = {
			Left = column(0, 0),
			Right = column(0.5, 6),
		}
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
			button.BackgroundTransparency = 0.55
			label.TextColor3 = Lib.Theme.Text
		end)
		button.MouseLeave:Connect(function()
			if tab.Active then
				return
			end
			button.BackgroundTransparency = 1
			label.TextColor3 = Lib.Theme.SubText
		end)
		button.MouseButton1Click:Connect(function()
			self:SelectTab(tab)
		end)

		table.insert(self.Tabs, tab)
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
			other.Button.BackgroundColor3 = Lib.Theme.Surface2
			other.Label.TextColor3 = active and Lib.Theme.Text or Lib.Theme.SubText
			other.Glyph.TextColor3 = active and Lib.Theme.Accent or Lib.Theme.Dim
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
				other.Page.Position = UDim2.fromOffset(0, 6)
				tween(other.Page, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.26, Enum.EasingStyle.Quint)
			else
				other.Page.Visible = false
			end
			tween(other.Button, { BackgroundTransparency = active and 0.35 or 1 }, 0.16)
		end
		self.ActiveTab = tab
	end

	function win:Minimize(state)
		if state == nil then
			state = not self._minimized
		end
		self._minimized = state
		self.Sidebar.Visible = not state
		self.Content.Visible = not state
		if self.Footer then
			self.Footer.Visible = not state
		end
		local target = state and UDim2.fromOffset(self._width, 46) or UDim2.fromOffset(self._width, self._height)
		tween(self.Root, { Size = target }, 0.26, Enum.EasingStyle.Quint)
		self.MinButton.Text = state and "+" or "–"
	end

	function win:Destroy()
		if self._destroyed then
			return
		end
		self._destroyed = true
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
		if not fsReady() then
			return false
		end
		name = name or self._configName
		if not name then
			return false
		end

		local payload = {}
		for flag, value in next, self.Flags do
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
			elseif typeof(value) == "number" or typeof(value) == "string" or typeof(value) == "boolean" then
				payload[flag] = value
			end
		end

		local ok, encoded = pcall(function()
			return HttpService:JSONEncode(payload)
		end)
		if not ok then
			return false
		end
		local written = pcall(writefile, configPath(name), encoded)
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
			if not self._destroyed then
				self:SaveConfig()
			end
		end)
	end

	function win:LoadConfig(name)
		if not fsReady() or typeof(readfile) ~= "function" then
			return false
		end
		name = name or self._configName
		if not name then
			return false
		end
		local ok, raw = pcall(readfile, configPath(name))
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
		self.OpenButton.Enabled = enabled ~= false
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

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not self.Keybind then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self.Keybind then
			self:Toggle()
		end
	end)

	Lib.LastWindow = win
	table.insert(Lib.Windows, win)

	if props.ConfigName then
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

local function makeSection(tab, name, side)
	local win = tab.Window
	side = (side == "Right" or side == "right" or side == 2) and "Right" or "Left"
	tab._sideCounts[side] = tab._sideCounts[side] + 1

	local section = setmetatable({
		Window = win,
		Tab = tab,
		Name = tostring(name or ""),
		Side = side,
		Entries = {},
		_order = 0,
	}, { __index = SectionProto })

	local frame = make("Frame", {
		Parent = tab.Columns[side],
		Name = section.Name ~= "" and section.Name or "Section",
		BackgroundColor3 = Lib.Theme.Surface,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -2, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = tab._sideCounts[side],
		ClipsDescendants = false,
		ZIndex = 6,
	})
	corner(frame, 8)
	stroke(frame, Lib.Theme.Stroke, 1, 0.4)

	make("UIListLayout", {
		Parent = frame,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	})
	make("UIPadding", {
		Parent = frame,
		PaddingLeft = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
	})

	local header
	if section.Name ~= "" then
		header = textLabel(frame, {
			Name = "Header",
			Text = section.Name,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Lib.Theme.Text,
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 15),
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
		Padding = UDim.new(0, 6),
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
			warn("[OJBS] callback error: " .. tostring(err))
		end
	end)
end

function TabProto:Section(name, side, icon)
	return makeSection(self, name, side)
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

local ROW_H  = TOUCH and 36 or 30
local ITEM_H = TOUCH and 30 or 24
local SWITCH_W = TOUCH and 44 or 34
local SWITCH_H = TOUCH and 24 or 18
local KNOB_S = TOUCH and 18 or 14

local function rowFrame(section, height, name, clickable)
	local props = {
		Parent = section.Body,
		Name = name or "Row",
		BackgroundColor3 = Lib.Theme.Surface3,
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

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -(SWITCH_W + 12), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local track = make("Frame", {
		Parent = row,
		Name = "Track",
		BackgroundColor3 = Lib.Theme.Surface3,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(SWITCH_W, SWITCH_H),
		ZIndex = 8,
	})
	corner(track, SWITCH_H / 2)
	local trackStroke = stroke(track, Lib.Theme.Stroke, 1, 0.2)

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

	local function render(animate)
		local knobTarget = UDim2.new(0, value and travel or 2, 0.5, 0)
		if animate then
			tween(track, { BackgroundColor3 = value and Lib.Theme.Accent or Lib.Theme.Surface3 }, 0.18)
			tween(knob, {
				Position = knobTarget,
				BackgroundColor3 = value and Color3.new(1, 1, 1) or Lib.Theme.SubText,
			}, 0.26, Enum.EasingStyle.Back)
			knob.Size = UDim2.fromOffset(KNOB_S + 3, KNOB_S - 2)
			task.delay(0.07, function()
				tween(knob, { Size = UDim2.fromOffset(KNOB_S, KNOB_S) }, 0.22, Enum.EasingStyle.Back)
			end)
		else
			track.BackgroundColor3 = value and Lib.Theme.Accent or Lib.Theme.Surface3
			knob.Position = knobTarget
			knob.BackgroundColor3 = value and Color3.new(1, 1, 1) or Lib.Theme.SubText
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
	row.MouseButton1Click:Connect(function()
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
	row.BackgroundColor3 = Lib.Theme.Surface2
	row.BackgroundTransparency = 0
	corner(row, 6)
	local rowStroke = stroke(row, Lib.Theme.Stroke, 1, 0.35)

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
	})

	row.MouseEnter:Connect(function()
		tween(row, { BackgroundColor3 = Lib.Theme.Surface3 }, 0.1)
		rowStroke.Color = Lib.Theme.StrokeHover
	end)
	row.MouseLeave:Connect(function()
		tween(row, { BackgroundColor3 = Lib.Theme.Surface2 }, 0.1)
		rowStroke.Color = Lib.Theme.Stroke
	end)
	row.MouseButton1Click:Connect(function()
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
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, -70, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local valueLabel = textLabel(row, {
		Name = "Value",
		Text = fmtNumber(value, decimals) .. suffix,
		TextSize = 12,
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
		BackgroundColor3 = Lib.Theme.Surface3,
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
		fill.Size = UDim2.fromScale(alpha, 1)
		knob.Position = UDim2.fromScale(alpha, 0.5)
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
			dragging = true
			moveTo(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			moveTo(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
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
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 16),
		ZIndex = 8,
	})

	local box = make("Frame", {
		Parent = row,
		Name = "Box",
		BackgroundColor3 = Lib.Theme.Surface2,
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
		TextSize = 12,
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
		boxStroke.Color = Lib.Theme.Accent
		box.BackgroundColor3 = Lib.Theme.Surface3
	end)
	input.FocusLost:Connect(function()
		boxStroke.Color = Lib.Theme.Stroke
		box.BackgroundColor3 = Lib.Theme.Surface2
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

	local row = autoRow(self, title)
	make("UIListLayout", {
		Parent = row,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})

	local header = textButton(row, {
		Name = "Header",
		Text = "",
		Size = UDim2.new(1, 0, 0, TOUCH and 34 or 30),
		BackgroundColor3 = Lib.Theme.Surface2,
		BackgroundTransparency = 0,
		LayoutOrder = 1,
		ZIndex = 8,
	})
	corner(header, 6)
	local headerStroke = stroke(header, Lib.Theme.Stroke, 1, 0.3)

	textLabel(header, {
		Name = "Label",
		Text = title,
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -100, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	})

	local summary = textLabel(header, {
		Name = "Summary",
		Text = "",
		TextSize = 11,
		TextColor3 = Lib.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -92, 0, 0),
		Size = UDim2.fromOffset(66, 30),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	})

	local chevron = textLabel(header, {
		Name = "Chevron",
		Text = "⌄",
		TextSize = 13,
		TextColor3 = Lib.Theme.Dim,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(1, -24, 0, 0),
		Size = UDim2.fromOffset(20, 30),
		ZIndex = 9,
	})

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
		BackgroundColor3 = Lib.Theme.Surface2,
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
			BackgroundColor3 = Lib.Theme.Surface3,
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			TextSize = 11,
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
			if item.Visible then
				visible = visible + 1
			end
		end
		visible = math.clamp(visible, 1, 5)
		return visible * (ITEM_H + 2) + (searchEnabled and 30 or 0) + 8
	end

	local function setExpanded(state)
		expanded = state
		container.Size = UDim2.new(1, 0, 0, state and listHeight() or 0)
		chevron.Text = state and "⌃" or "⌄"
		chevron.TextColor3 = state and Lib.Theme.Accent or Lib.Theme.Dim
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
			item.Check.BackgroundColor3 = on and Lib.Theme.Accent or Lib.Theme.Surface3
			item.Check.BackgroundTransparency = on and 0 or 0.2
			item.Tick.Visible = on
			item.Label.TextColor3 = on and Lib.Theme.Text or Lib.Theme.SubText
		else
			local on = selectedSingle == option
			item.Tick.Visible = on
			item.Label.TextColor3 = on and Lib.Theme.Text or Lib.Theme.SubText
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
		item.Option = option

		local check = make("Frame", {
			Parent = item,
			Name = "Check",
			BackgroundColor3 = Lib.Theme.Surface3,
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

		local tick = textLabel(item, {
			Name = "Tick",
			Text = "✓",
			TextSize = 10,
			TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.new(0, 4, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(13, 13),
			Visible = false,
			ZIndex = 12,
		})

		local label = textLabel(item, {
			Name = "Label",
			Text = option,
			TextSize = 11,
			TextColor3 = Lib.Theme.SubText,
			Position = UDim2.fromOffset(24, 0),
			Size = UDim2.new(1, -30, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 11,
		})

		item.Check = check
		item.Tick = tick
		item.Label = label
		item.MouseEnter:Connect(function()
			item.BackgroundTransparency = 0.85
			item.BackgroundColor3 = Lib.Theme.Surface3
		end)
		item.MouseLeave:Connect(function()
			item.BackgroundTransparency = 1
		end)
		item.MouseButton1Click:Connect(function()
			if multi then
				selectedMulti[option] = not selectedMulti[option] or nil
				commit()
			else
				selectedSingle = option
				commit()
				setExpanded(false)
			end
		end)

		itemRows[#itemRows + 1] = item
	end

	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local query = string.lower(searchBox.Text)
			for _, item in ipairs(itemRows) do
				item.Visible = query == ""
					or string.find(string.lower(item.Option), query, 1, true) ~= nil
			end
			if expanded then
				container.Size = UDim2.new(1, 0, 0, listHeight())
			end
		end)
	end

	header.MouseButton1Click:Connect(function()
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
	UserInputService.InputBegan:Connect(function(input)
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

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 12,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -84, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local keyButton = textButton(row, {
		Name = "Key",
		Text = "",
		BackgroundColor3 = Lib.Theme.Surface2,
		BackgroundTransparency = 0,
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
		TextSize = 11,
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
		keyStroke.Color = listening and Lib.Theme.Accent or Lib.Theme.Stroke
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

	keyButton.MouseButton1Click:Connect(function()
		listening = true
		render()
	end)
	keyButton.MouseButton2Click:Connect(function()
		set(nil)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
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
		TextSize = 12,
		TextColor3 = opts.Color or Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0.6, 0, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})
	textLabel(row, {
		Name = "Value",
		Text = valueText,
		TextSize = 11,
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
			TextSize = 12,
			TextColor3 = Lib.Theme.Text,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 16),
			ZIndex = 8,
		})
	end

	local body = textLabel(row, {
		Name = "Body",
		Text = content,
		TextSize = 11,
		TextColor3 = opts.Color or Lib.Theme.SubText,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(0, title and 18 or 0),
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
	make("UIGradient", {
		Parent = sv,
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 0,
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
			BackgroundColor3 = Lib.Theme.Surface2,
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
		panel.Size = UDim2.new(1, 0, 0, state and 138 or 0)
		swatchStroke.Color = state and Lib.Theme.Accent or Lib.Theme.Stroke
	end

	local function channelValues()
		return math.floor(color.R * 255 + 0.5),
			math.floor(color.G * 255 + 0.5),
			math.floor(color.B * 255 + 0.5)
	end

	local function render()
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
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

	local function dragArea(target, onMove)
		local dragging = false
		target.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				onMove(input.Position)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if not dragging then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				onMove(input.Position)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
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

	header.MouseButton1Click:Connect(function()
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

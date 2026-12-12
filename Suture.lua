--!nonstrict
--[[
	Suture  ·  v1.3.0
	Single-file interface library for Roblox executor scripts.
	Pure black theme, Lucide icons, spring animations, PC + mobile,
	floating reopen button, game-name plaque in the footer.
	X closes the UI, the minus collapses it to the floating button.

	Load:
		local Suture = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/suture/main/Suture.lua"))()

	Build:
		local win = Suture:CreateWindow({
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
Lib.Name    = "Suture"
Lib.Version = "1.23.2"
Lib.Flags   = {}
Lib.Windows = {}
Lib.Touch   = TOUCH

-- pure black base, near-black surfaces
Lib.Theme = {
	Background  = Color3.fromRGB(0, 0, 0),
	Surface     = Color3.fromRGB(9, 9, 11),
	Surface2    = Color3.fromRGB(19, 19, 22),
	Surface3    = Color3.fromRGB(34, 34, 39),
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
    for _,window in ipairs(self.Windows) do
        if window.Body then window.Body.BackgroundTransparency = name == "Black" and 0.24 or 0.32 end
    end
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
		inst.BackgroundTransparency = 0.55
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

function Lib:StyleScroll(frame)
    if not RunService.BindToRenderStep then return end
    frame.ScrollBarImageTransparency = 1
    frame.ScrollBarThickness = 5
    local thumb = make("Frame", {
        Parent=frame.Parent, Name="ScrollIndicator", BorderSizePixel=0,
        BackgroundColor3=Lib.Theme.SubText, BackgroundTransparency=1,
        Visible=false, Active=false, ZIndex=frame.ZIndex+3,
    })
    corner(thumb, 8)
    local screen = frame:FindFirstAncestorOfClass("ScreenGui")
    local hovered = false
    local pending
    local function layout()
        local view = frame.AbsoluteWindowSize.Y
        local total = frame.AbsoluteCanvasSize.Y
        local usable = view-12
        thumb.Visible = frame.Visible and usable>12 and total>view+1 and frame.ScrollingDirection~=Enum.ScrollingDirection.X
        if not thumb.Visible then return end
        local upper = usable
        local length = math.clamp(usable*view/total,math.min(26,upper),upper)
        local progress = math.clamp(frame.CanvasPosition.Y/(total-view),0,1)
        local position = frame.Position
        thumb.Position = UDim2.new(position.X.Scale+frame.Size.X.Scale,position.X.Offset+frame.Size.X.Offset-6,
            position.Y.Scale,position.Y.Offset+6+progress*(usable-length))
        thumb.Size = UDim2.fromOffset(4,length)
    end
    local function reveal()
        layout()
        if not thumb.Visible then return end
        if pending then task.cancel(pending) end
        if not pending or thumb.BackgroundTransparency>0.75 then tween(thumb,{BackgroundTransparency=0.43},0.2) end
        pending = task.delay(0.65,function()
            pending=nil
            if thumb.Parent then tween(thumb,{BackgroundTransparency=hovered and 0.82 or 1},0.36) end
        end)
    end
    if UserInputService.MouseEnabled and not UserInputService.TouchEnabled then
        local function setMode()
            frame.ScrollingEnabled = frame.ScrollingDirection == Enum.ScrollingDirection.X
        end
        setMode()
        frame:GetPropertyChangedSignal("ScrollingDirection"):Connect(setMode)
        local target, motion, dragging, lastDirection
        local function cancel()
            if motion then motion:Cancel() motion=nil end
            target=nil
        end
        local function scroll(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
                local distance = frame.AbsoluteWindowSize.Y-12-thumb.AbsoluteSize.Y
                if distance>0 then
                    local limit = math.max(0,frame.AbsoluteCanvasSize.Y-frame.AbsoluteWindowSize.Y)
                    local y = dragging.start+(input.Position.Y-dragging.mouse)*limit/distance
                    frame.CanvasPosition=Vector2.new(0,math.clamp(y,0,limit))
                end
                return
            end
            if screen and screen:GetAttribute("ConfirmingClose") then return end
            if input.UserInputType~=Enum.UserInputType.MouseWheel or frame.ScrollingEnabled or not thumb.Visible then return end
            local pos = Vector2.new(input.Position.X, input.Position.Y)
            local node = frame
            while node and node:IsA("GuiObject") do
                if not node.Visible then return end
                if node==frame or node.ClipsDescendants then
                    local d = pos-node.AbsolutePosition
                    if d.X<0 or d.Y<0 or d.X>node.AbsoluteSize.X or d.Y>node.AbsoluteSize.Y then return end
                end
                node=node.Parent
            end
            if not node or not node.Enabled then return end
            if frame.Name~="Options" then
                for _,inner in ipairs(frame:GetDescendants()) do
                    if inner:IsA("ScrollingFrame") and inner.Name=="Options" and inner.AbsoluteSize.Y>10 and inner.AbsoluteCanvasSize.Y>inner.AbsoluteWindowSize.Y then
                        local d=pos-inner.AbsolutePosition
                        if d.X>=0 and d.Y>=0 and d.X<inner.AbsoluteSize.X and d.Y<inner.AbsoluteSize.Y then return end
                    end
                end
            end
            local limit = math.max(0,frame.AbsoluteCanvasSize.Y-frame.AbsoluteWindowSize.Y)
            local step = frame.Name=="Options" and 34 or math.clamp(frame.AbsoluteWindowSize.Y*0.15,44,72)
            local delta = -input.Position.Z
            if delta == 0 then return end
            -- Follow the current position immediately on reversal, even mid-tween.
            local direction = math.sign(delta)
            local start = lastDirection==direction and target or frame.CanvasPosition.Y
            lastDirection=direction
            local y = math.clamp(start+delta*step,0,limit)
            cancel()
            target=y
            local animation=tween(frame,{CanvasPosition=Vector2.new(0,y)},0.22,Enum.EasingStyle.Quad)
            motion=animation
            animation.Completed:Once(function()
                if motion==animation then motion=nil target=nil end
            end)
        end
        thumb.Active=true
        thumb.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 then
                cancel()
                dragging={start=frame.CanvasPosition.Y,mouse=input.Position.Y}
            end
        end)
        local move=UserInputService.InputChanged:Connect(scroll)
        local release=UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=nil end
        end)
        frame.Destroying:Connect(function()
            move:Disconnect()
            release:Disconnect()
            cancel()
        end)
    end
    frame.MouseEnter:Connect(function() hovered=true reveal() end)
    frame.MouseLeave:Connect(function()
        hovered=false
        if not pending then tween(thumb,{BackgroundTransparency=1},0.32) end
    end)
    frame:GetPropertyChangedSignal("CanvasPosition"):Connect(reveal)
    for _,property in ipairs({"AbsoluteWindowSize","AbsoluteCanvasSize","Position","Visible","ScrollingDirection"}) do
        frame:GetPropertyChangedSignal(property):Connect(layout)
    end
    frame.Destroying:Connect(function()
        if pending then task.cancel(pending) end
        thumb:Destroy()
    end)
    layout()
end

local function hoverMotion(hit, target, over, away)
    hit.MouseEnter:Connect(function() tween(target, over, 0.21) end)
    hit.MouseLeave:Connect(function() tween(target, away, 0.26) end)
end

local function fieldMotion(field)
    field:GetPropertyChangedSignal("Text"):Connect(function()
        if not RunService.BindToRenderStep or not field:IsFocused() then return end
        field.TextTransparency = 0.12
        tween(field,{TextTransparency=0},0.17,Enum.EasingStyle.Quad)
    end)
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
	gui.Name = name or "Suture"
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
		notifyGui = newScreenGui("Suture_Notifications")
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
	local close = textButton(card, { Text = "×", TextSize = 16, TextColor3 = Lib.Theme.SubText,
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
	local title = tostring(options.Title or options.title or "Suture")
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

local CONFIG_DIR = "Suture"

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

local TWO_COLUMN_WIDTH = 858

-- Project a camera-local glass pane onto the window. No game parts are modified.
local function windowBlur(body, win)
    if not RunService.BindToRenderStep then return function() end end
    local pane, focus, owner
    local function clear()
        if pane then pane:Destroy() end
        if focus then focus:Destroy() end
        pane, focus, owner = nil, nil, nil
    end
    local function attach(camera)
        clear()
        pane = Instance.new("Part")
        pane.Name = "SutureWindowGlass"
        pane.Anchored = true
        pane.CanCollide = false
        pane.CanTouch = false
        pane.CanQuery = false
        pane.CastShadow = false
        pane.Material = Enum.Material.Glass
        pane.Transparency = 0.985
        focus = Instance.new("DepthOfFieldEffect")
        focus.Name = "SutureWindowFocus"
        focus.FocusDistance = 1.5
        focus.InFocusRadius = 0.2
        focus.NearIntensity = 1
        focus.FarIntensity = 0
        owner = camera
        pane.Parent = camera
        focus.Parent = camera
    end
    local function align()
        local camera = workspace.CurrentCamera
        local root = body.Parent
        if not camera or not root or not body.Visible or not root.Visible or not root.Parent
            or not root.Parent.Enabled or body.AbsoluteSize.X < 1 or body.AbsoluteSize.Y < 1 then
            if owner then clear() end
            return
        end
        if owner ~= camera or pane.Parent ~= camera or focus.Parent ~= camera then
            attach(camera)
        end
        if not focus.Enabled then focus.Enabled = true end
        local depth = math.max(0.65,-camera.NearPlaneZ+0.08)
        local function point(v)
            local ray = camera:ScreenPointToRay(v.X,v.Y)
            local direction = camera.CFrame:VectorToObjectSpace(ray.Direction)
            return direction*(-depth/direction.Z)
        end
        local bounds = win._restoreSurface or body
        local start = point(bounds.AbsolutePosition)
        local finish = point(bounds.AbsolutePosition+bounds.AbsoluteSize)
        local size = Vector3.new(math.max(0.001,finish.X-start.X),math.max(0.001,start.Y-finish.Y),0.001)
        if pane.Size ~= size then pane.Size=size end
        pane.CFrame = camera.CFrame*CFrame.new((start+finish)/2)
    end
    local key = "SutureGlass_"..HttpService:GenerateGUID(false)
    align()
    RunService:BindToRenderStep(key,Enum.RenderPriority.Camera.Value+5,align)
    return function()
        RunService:UnbindFromRenderStep(key)
        clear()
    end
end

function Lib:GetRuntimeName()
    local identify = identifyexecutor or getexecutorname
    if type(identify) == "function" then
        local ok, name = pcall(identify)
        if ok and type(name) == "string" and name:match("%S") then return name end
    end
    if RunService:IsStudio() then return "Roblox Studio" end
    return "Roblox client"
end

local function makeWindow(props)
	props = props or {}

	local win = {
		Title    = props.Title or props.Name or "Suture",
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
	win.Gui = newScreenGui(props.GuiName or "Suture")
	fitDimensions()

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
		ImageTransparency = 0.76,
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
	body.BackgroundTransparency = Lib.ThemeName == "Black" and 0.24 or 0.32
    -- Capture wheel input over the window, even at the ends of a list.
    body.Active = true
    if RunService.BindToRenderStep and UserInputService.MouseEnabled then
        -- Let Roblox mark wheel events as processed even over empty areas.
        -- Keep this behind the controls, outside their scrolling hierarchy.
        local guard = make("ScrollingFrame", {
            Parent=root, Name="WheelGuard", Active=true, Selectable=false,
            BackgroundTransparency=1, BorderSizePixel=0, ZIndex=0,
            Size=UDim2.fromScale(1,1), CanvasSize=UDim2.new(1,0,1,4096),
            ScrollingDirection=Enum.ScrollingDirection.Y, ScrollBarThickness=0,
        })
        -- A scrolling frame at either limit can pass the next tick to the camera.
        local middle = Vector2.new(0,2048)
        local function recenter()
            if guard.CanvasPosition ~= middle then guard.CanvasPosition = middle end
        end
        guard:GetPropertyChangedSignal("CanvasPosition"):Connect(recenter)
        guard:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(recenter)
        recenter()
        local actions = game:GetService("ContextActionService")
        local action = "SutureWheel_" .. HttpService:GenerateGUID(false)
        actions:BindActionAtPriority(action, function(_, _, input)
            if win.Open and win.Gui.Enabled and root.Visible and body.Visible then
                local point = Vector2.new(input.Position.X, input.Position.Y) - body.AbsolutePosition
                if point.X >= 0 and point.Y >= 0 and point.X < body.AbsoluteSize.X and point.Y < body.AbsoluteSize.Y then
                    return Enum.ContextActionResult.Sink
                end
            end
            return Enum.ContextActionResult.Pass
        end, false, Enum.ContextActionPriority.High.Value + 1, Enum.UserInputType.MouseWheel)
        win.Gui.Destroying:Connect(function() actions:UnbindAction(action) end)
    end
    local blurEnabled = props.Blur ~= false
    local stopWindowBlur
    local function updateBlur()
        if blurEnabled and win.Open and not win.Collapsed and not win._destroyed then
            if not stopWindowBlur then stopWindowBlur = windowBlur(body, win) end
        elseif stopWindowBlur then
            stopWindowBlur()
            stopWindowBlur = nil
        end
    end
    win.Gui.Destroying:Connect(function()
        if stopWindowBlur then stopWindowBlur() stopWindowBlur=nil end
    end)
    function win:SetBlur(enabled)
        blurEnabled = enabled ~= false
        updateBlur()
    end
    function win:SetBlurScope(scope)
        return scope == "Window only"
    end
    updateBlur()
    win.Body = body
	corner(body, 10)
	local bodyStroke = stroke(body, Lib.Theme.Stroke, 1, 0.1)
	win.BodyStroke = bodyStroke

	local scale = make("UIScale", { Parent = root, Scale = 1 })
	win.Scale = scale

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
	topbar.BackgroundTransparency = 0.38
	topbar.BorderSizePixel = 0
	corner(topbar, 10)
	make("UIGradient", {
		Parent = topbar,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(44, 44, 48)),
	})

	local logo = make("Frame", {
		Parent = topbar, Name = "SutureMark", BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(30, 30), ZIndex = 6,
	})

	local titleLabel = textLabel(topbar, {
		Name = "Title",
		Text = win.Title,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		Position = UDim2.new(0, 52, 0, 7),
		Size = UDim2.new(0.45, -48, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 6,
	})

	local subtitleLabel = textLabel(topbar, {
		Name = "Subtitle",
		Text = win.Subtitle,
		TextSize = 15,
		TextColor3 = Lib.Theme.Dim,
		Position = UDim2.new(0, 52, 0, 24),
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
		win:ConfirmClose()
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
	corner(searchBox, 10)
    searchBox.ClipsDescendants = true
    searchBox.BackgroundTransparency = 0.38
    hoverMotion(searchBox, searchBox, {BackgroundTransparency=0.12}, {BackgroundTransparency=0.38})
	local searchStroke = stroke(searchBox, Lib.Theme.Stroke, 1, 0.4)

	local searchGlyph = iconImage(searchBox, "search", 16, Lib.Theme.Dim, {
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
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -39, 1, 0),
		Text = "",
		ClearTextOnFocus = false,
		ZIndex = 7,
	})
	fieldMotion(searchInput)
	searchInput.Focused:Connect(function()
		tween(searchStroke,{Color=Lib.Theme.SubText, Transparency=0.48},0.24)
	end)
	searchInput.FocusLost:Connect(function()
		tween(searchStroke,{Color=Lib.Theme.Stroke, Transparency=0.7},0.24)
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
	Lib:StyleScroll(sideList)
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
    local showPlayer = props.PlayerCard ~= false
    local function updateOverflow()
        local horizontal = win._width < TWO_COLUMN_WIDTH
        local before, after = 0,0
        local origin = horizontal and sideList.CanvasPosition.X or sideList.CanvasPosition.Y
        local extent = horizontal and sideList.AbsoluteSize.X or sideList.AbsoluteSize.Y
        local step = horizontal and win._tabStep or (TOUCH and 40 or 36)
        if not step or extent<=0 then return end
        for i=1,#win.Tabs do
            local x=(i-1)*step-origin
            if x < -1 then before=before+1 elseif x+step-4 > extent+1 then after=after+1 end
        end
        if horizontal and not win._tabStep then before,after=0,0 end
        prevTabs.Visible, nextTabs.Visible = before>0, after>0
        prevTabs.Position = horizontal and UDim2.fromOffset(0,1) or UDim2.new(0.5,-22,0,0)
        nextTabs.Position = horizontal and UDim2.new(1,-45,0,1) or UDim2.new(0.5,-22,1,-24)
        prevTabs.Text = (horizontal and "< " or "↑ ") .. before
        nextTabs.Text = after .. (horizontal and " >" or " ↓")
    end
    local function moveTabs(first,animate)
        local horizontal = win._width < TWO_COLUMN_WIDTH
        local step = horizontal and win._tabStep or (TOUCH and 40 or 36)
        local extent = horizontal and sideList.AbsoluteSize.X or sideList.AbsoluteSize.Y
        local offset = math.clamp(first*step,0,math.max(0,#win.Tabs*step-4-extent))
        local target = horizontal and Vector2.new(offset,0) or Vector2.new(0,offset)
        if win._tabTween then win._tabTween:Cancel() win._tabTween=nil end
        if animate then win._tabTween=tween(sideList,{CanvasPosition=target},0.32,Enum.EasingStyle.Quint)
        else sideList.CanvasPosition=target end
    end
    local function pageTabs(direction)
        local horizontal = win._width < TWO_COLUMN_WIDTH
        local step = horizontal and win._tabStep or (TOUCH and 40 or 36)
        local extent = horizontal and sideList.AbsoluteSize.X or sideList.AbsoluteSize.Y
        local origin = horizontal and sideList.CanvasPosition.X or sideList.CanvasPosition.Y
        moveTabs(math.floor(origin/step+0.5)+direction*math.max(1,math.floor((extent+4)/step)),true)
    end
    local function fitTabs()
        local horizontal=win._width<TWO_COLUMN_WIDTH
        local count=#win.Tabs
        local width=math.floor(win._width)-20
        local needed=-4
        for _,t in ipairs(win.Tabs) do needed=needed+t._natural+4 end
        local overflow=horizontal and needed>width
        local slots=math.max(1,math.floor((width-96)/170))
        local step=math.max(5,math.floor((width-96)/slots))
        win._tabStep=overflow and step or nil
        local inset=overflow and 50 or 0
        local extra=math.floor(math.max(0,width-needed)/math.max(1,count))
        local vertical=not horizontal and count*(TOUCH and 40 or 36)-4 > win._height-86-(showPlayer and 30 or 0)
        local margin=vertical and 28 or 0
        sideList.Position=UDim2.fromOffset(inset,margin)
        sideList.Size=horizontal and overflow and UDim2.fromOffset(step*slots-4,40) or UDim2.new(1,0,1,-2*margin)
        prevTabs.Size=UDim2.fromOffset(45,horizontal and 34 or 24)
        nextTabs.Size=prevTabs.Size
        for _,t in ipairs(win.Tabs) do
            local widthPx=overflow and step-4 or t._natural+extra
            t.Button.Size=horizontal and UDim2.fromOffset(widthPx,36) or UDim2.new(1,-6,0,TOUCH and 36 or 32)
            local x=horizontal and math.max(7,math.floor((widthPx-t._natural)/2)+7) or 12
            t.Glyph.Position=UDim2.new(0,x,0.5,0)
            t.Label.Position=UDim2.fromOffset(x+22,0)
            t.Label.Size=UDim2.new(1,-x-27,1,0)
        end
        if horizontal then
            local index=(win.ActiveTab and win.ActiveTab.Order or 1)-1
            local first=overflow and math.min(math.floor(index/slots)*slots,count-slots) or 0
            if win._tabTween then win._tabTween:Cancel() win._tabTween=nil end
            sideList.CanvasPosition=Vector2.new(first*step,0)
        elseif sideList.CanvasPosition.X~=0 then sideList.CanvasPosition=Vector2.new(0,0) end
        updateOverflow()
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
		Position = UDim2.fromOffset(190, 46),
		Size = UDim2.new(0, 1, 1, -74),
		ZIndex = 4,
	})

	local function fitHeader(width)
        local space = width - (TOUCH and 82 or 70)
        local field = math.clamp(math.floor(width * 0.30), 96, 210)
        local available = math.max(0,space-field-64)
        searchInput.PlaceholderText = field < 180 and "Search" or "Search controls"
        searchBox.Size = UDim2.fromOffset(field, TOUCH and 36 or 32)
        subtitleLabel.Visible = available >= 150
        subtitleLabel.Text = available < 212 and ("v"..Lib.Version) or win.Subtitle
        subtitleLabel.Size = UDim2.fromOffset(available,17)
        titleLabel.Size = UDim2.fromOffset(available,20)
        titleLabel.Position = UDim2.fromOffset(52, subtitleLabel.Visible and 5 or 13)
        if win._results and win._results.Visible then win:_filter(searchInput.Text) end
    end
	local function layoutNavigation()
		local reserve = showPlayer and 30 or 0
		fitHeader(win._width)
		local narrow = win._width < TWO_COLUMN_WIDTH
		sidebar.Position = UDim2.fromOffset(10, narrow and 54 or 58)
		sidebar.Size = narrow and UDim2.new(1, -20, 0, 42) or UDim2.new(0, 170, 1, -86 - reserve)
		tabLayout.FillDirection = narrow and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
		sideList.AutomaticCanvasSize = narrow and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
		sideList.ScrollingDirection = narrow and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        fitTabs()
		divider.Visible = not narrow and not win.Collapsed
		content.Position = UDim2.fromOffset(narrow and 14 or 202, narrow and 106 or 58)
		content.Size = narrow and UDim2.new(1, -28, 1, -144 - reserve) or UDim2.new(1, -218, 1, -98 - reserve)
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
		Text = "SUTURE",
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
		Name = "Suture_OpenButton",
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
		Parent = brandGroup, Name = "SutureMark", BackgroundTransparency = 1,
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

	local compactSize = openButton.Size
	openButton.ClipsDescendants = true
	local shellCorner = openButton:FindFirstChildOfClass("UICorner")
	local phase = make("NumberValue", { Parent = openButton, Name = "Expansion", Value = 0 })
	local details = make("CanvasGroup", {
		Parent = openButton, Name = "SessionPreview", BackgroundTransparency = 1,
		Size = UDim2.fromScale(1,1), GroupTransparency = 1, Visible = false, ZIndex = 52,
	})
	local function previewLabel(name, fontSize, position, size, alignment)
		return textLabel(details, {
			Name = name, Text = "", TextSize = fontSize, Position = position, Size = size,
			TextXAlignment = alignment, TextColor3 = Lib.Theme.SubText,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 53,
		})
	end
    local avatar = make("ImageLabel", {
        Parent=details, Name="Avatar", BackgroundColor3="Surface3", BackgroundTransparency=0.2,
        Image="rbxthumb://type=AvatarHeadShot&id="..tostring(Players.LocalPlayer.UserId).."&w=150&h=150",
        Position=UDim2.new(1,-13,0,9), AnchorPoint=Vector2.new(1,0),
        Size=UDim2.fromOffset(30,30), BorderSizePixel=0, ZIndex=54,
    })
    corner(avatar,15)
    local identity = previewLabel("Player",14,UDim2.fromScale(0.4,0),UDim2.new(0.6,-51,0,48),Enum.TextXAlignment.Right)
    identity.TextColor3 = Lib.Theme.Text
	local readings = previewLabel("Performance",16,UDim2.fromOffset(17,47),UDim2.new(1,-34,0,24),Enum.TextXAlignment.Left)
	readings.Font = Enum.Font.GothamMedium
	readings.TextColor3 = Lib.Theme.Text
	local context = previewLabel("Session",13,UDim2.fromOffset(17,74),UDim2.new(1,-34,0,21),Enum.TextXAlignment.Left)
	local expanded, motion = false,nil

	function win:SetPillPreview(name, metrics, session)
		identity.Text = name or self.Title
		readings.Text = metrics or self.GameName or ""
		context.Text = session or (self.ActiveTab and self.ActiveTab.Name or "")
	end
	win:SetPillPreview(Players.LocalPlayer and Players.LocalPlayer.DisplayName)
	local function drawPill()
		local t = phase.Value
		local area = screenSize()
		local w0,h0 = compactSize.X.Offset,compactSize.Y.Offset
		local w = w0+(math.min(316,area.X-8)-w0)*t
		local h = h0+(math.min(108,area.Y-8)-h0)*t
		w,h = math.max(1,w),math.max(1,h)
		local pos = openButton.Position
		local x = pos.X.Scale*area.X+pos.X.Offset
		local y = pos.Y.Scale*area.Y+pos.Y.Offset
		local left = math.clamp(x-w/2,0,math.max(0,area.X-w))
		local top = math.clamp(y-h0/2,0,math.max(0,area.Y-h))
		openButton.AnchorPoint = Vector2.new((x-left)/w,(y-top)/h)
		openButton.Size = UDim2.fromOffset(w,h)
		shellCorner.CornerRadius = UDim.new(0,h0/2-4*t)
		brandGroup.AnchorPoint = Vector2.new(0.5*(1-t),0.5)
		brandGroup.Position = UDim2.new(0.5*(1-t),16*t,0,h0/2+(24-h0/2)*t)
		details.Visible = t>0.005
		details.GroupTransparency = 1-t*t
		details.Position = UDim2.fromOffset(0,6*(1-t))
	end
	function win:SetPillExpanded(state)
		state = state == true and openButton.Visible
		if expanded == state then return end
		expanded = state
		if motion then motion:Cancel() end
		motion = tween(phase,{Value=state and 1 or 0},state and 0.44 or 0.38,Enum.EasingStyle.Cubic)
	end
	phase:GetPropertyChangedSignal("Value"):Connect(drawPill)
	openButton:GetPropertyChangedSignal("Position"):Connect(function() if phase.Value>0 then drawPill() end end)
	win.Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if phase.Value>0 then drawPill() end end)
	openButton:GetPropertyChangedSignal("Visible"):Connect(function()
		if not openButton.Visible then
			expanded = false
			if motion then motion:Cancel() end
			phase.Value = 0
		end
	end)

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
		fitHeader(width)
		fitTabs()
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
        self:_finishRestore()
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
		local half = Vector2.new(compactSize.X.Offset,compactSize.Y.Offset) / 2
		obGoal = Vector2.new(
			math.clamp(obOrigin.X + delta.X, math.min(half.X + 4,screen.X/2), math.max(screen.X/2,screen.X - half.X - 4)),
			math.clamp(obOrigin.Y + delta.Y, math.min(half.Y + 4,screen.Y/2), math.max(screen.Y/2,screen.Y - half.Y - 4))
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
		tween(openStroke, { Color = Lib.Theme.Accent }, 0.25)
		if UserInputService.MouseEnabled then win:SetPillExpanded(true) end
	end)
	openButton.MouseLeave:Connect(function()
		tween(openButton, { BackgroundTransparency = 0.09 }, 0.15)
		tween(openStroke, { Color = Lib.Theme.StrokeHover }, 0.28)
		win:SetPillExpanded(false)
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

    -- Morph the shell only. Keep the layout and glyphs at their final pixel size.
    function win:_finishRestore()
        local surface = self._restoreSurface
        if not surface then return end
        self._restoreSurface = nil
        self._restoreTween:Cancel()
        self._restoreTween = nil
        surface:Destroy()
        body.GroupTransparency = 0
        shadow.ImageTransparency = 0.76
        glow.ImageTransparency = 0.8
    end

    function win:_animateOpen()
        if self._destroyed then return end
        self.Open = true
        local morph = openButton.Visible and not self.Collapsed and RunService.BindToRenderStep
        root.Visible = true
        if morph then
            local origin = openButton.AbsolutePosition - root.AbsolutePosition
            local size = openButton.AbsoluteSize
            local surface = make("Frame", {
                Parent=root, Name="RestoreSurface", Active=true, BorderSizePixel=0,
                ZIndex=25, BackgroundColor3=Lib.Theme.Surface2,
                Position=UDim2.fromOffset(origin.X,origin.Y), Size=UDim2.fromOffset(size.X,size.Y),
            })
            local radius = corner(surface,22)
            local edge = stroke(surface,Lib.Theme.StrokeHover,1,0.32)
            -- Carry the pill's mark and title into the header without scaling its text.
            local badge = make("CanvasGroup", {
                Parent=surface, BackgroundTransparency=1, ZIndex=26,
                Size=UDim2.fromOffset(capsuleTextWidth+28,24),
            })
            local brand = brandGroup:Clone()
            brand.AnchorPoint = Vector2.new(0,0)
            brand.Position = UDim2.fromOffset(0,0)
            brand.Parent = badge
            local start = brandGroup.AbsolutePosition - openButton.AbsolutePosition
            local clock = make("NumberValue",{Parent=surface,Value=0})
            self._restoreSurface = surface
            local function draw(t)
                if self._restoreSurface ~= surface then return end
                -- Damped travel with a soft landing and no overshoot at screen edges.
                local u = 7*t
                local p = (1-(1+u)*math.exp(-u))/(1-8*math.exp(-7))
                local remaining = 1-p
                surface.Position = UDim2.fromOffset(origin.X*remaining,origin.Y*remaining)
                surface.Size = UDim2.new(p,size.X*remaining,p,size.Y*remaining)
                radius.CornerRadius = UDim.new(0,10+12*remaining)
                badge.Position = UDim2.fromOffset(start.X*remaining+14*p,start.Y*remaining+11*p)
                badge.GroupTransparency = math.clamp((t-0.12)/0.42,0,1)
                local fade = math.clamp((t-0.14)/0.86,0,1)
                fade = fade*fade*(3-2*fade)
                surface.Active = t < 0.68
                surface.BackgroundTransparency = 0.12+0.88*fade
                edge.Transparency = 0.32+0.68*fade
                body.GroupTransparency = 1-fade
                shadow.ImageTransparency = 1-0.24*fade
                glow.ImageTransparency = 1-0.2*fade
            end
            draw(0)
            clock.Changed:Connect(draw)
            self._restoreTween = tween(clock,{Value=1},0.62,Enum.EasingStyle.Linear)
            self._restoreTween.Completed:Once(function()
                if self._restoreSurface == surface then self:_finishRestore() end
            end)
        else
            -- A shortcut can reverse a minimize before the pill is visible.
            tween(body,{GroupTransparency=0},0.36,Enum.EasingStyle.Quad)
            tween(shadow,{ImageTransparency=0.76},0.36)
        end
        setOpenButtonVisible(false)
        updateBlur()
    end

	function win:_animateClose()
		if self._destroyed then
			return
		end
		self:_finishRestore()
		self.Open = false
		updateBlur()
		tween(self.Body, { GroupTransparency = 1 }, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(self.Shadow, { ImageTransparency = 1 }, 0.18)
		task.delay(0.26, function()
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
		if self.Open or self._destroyed or self._closing then
			return
		end
		self:_animateOpen()
	end

	function win:Hide()
		if not self.Open or self._destroyed or self._confirming then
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

	-- collapse to the floating button, Suture style
	function win:Minimize(state)
		if state == nil then
			state = self.Open
		end
		self:Toggle(not state)
	end

	-- flags ----------------------------------------------------------------
	local results = make("CanvasGroup", {
		GroupTransparency = 1,
		Parent = body, Name = "SearchResults", BackgroundColor3 = "Surface2", BackgroundTransparency = 0.26,
		BorderSizePixel = 0, Visible = false, ClipsDescendants = true, ZIndex = 30,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, TOUCH and -82 or -70, 0, 42),
	})
	corner(results, 11)
    win._results = results
    local revision = 0
    local function resultPosition(y)
        return UDim2.new(1, TOUCH and -82 or -70, 0, y)
    end
	local suggestions, selected = {}, 1
	local function dismissSearch()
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
			tween(suggestion.button, {BackgroundTransparency = i == selected and 0.36 or 1}, 0.19)
		end
	end
	function win:_filter(query)
        revision = revision + 1
        local current = revision
        query = tostring(query or ""):lower():match("^%s*(.-)%s*$")
        if (utf8.len(query) or 0) < 2 then
            suggestions = {}
            if results.Visible then
                tween(results, {GroupTransparency=1, Position=resultPosition(39)}, 0.18)
                task.delay(0.19, function()
                    if current == revision and results.Parent then results.Visible = false end
                end)
            end
            return
        end
		local matches = {}
		for order, entry in ipairs(self.Controls) do
			local title = entry.Title:lower()
			local position = title:find(query, 1, true)
			if position and entry.Frame.Parent then
				table.insert(matches, { entry = entry, order = order, rank = title == query and 0 or position })
			end
		end
		table.sort(matches, function(left, right)
			if left.rank == right.rank then return left.order < right.order end
			return left.rank < right.rank
		end)
		local height = TOUCH and 44 or 36
		local count = math.min(#matches, 4, math.max(1, math.floor((win._height - 60) / height)))
        local size = UDim2.fromOffset(math.min(370, math.max(1, win._width - 90)), math.max(count, 1)*height + 8)
        local opening = not results.Visible
        if opening then
            results.Position = resultPosition(38)
            results.Size = size
            results.Visible = true
        end
        tween(results, {Position=resultPosition(TOUCH and 47 or 45), GroupTransparency=0, Size=size}, 0.24, Enum.EasingStyle.Cubic)
        local same = not opening and count > 0 and #suggestions == count
        for i=1,count do
            if not suggestions[i] or suggestions[i].entry ~= matches[i].entry then same = false break end
        end
        if same then return end
        for _, child in ipairs(results:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
        suggestions = {}
		if count == 0 then
			local empty = textLabel(results, { TextTransparency=1, Text = "No matches", Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1,-24,1,0), ZIndex = 31 })
		tween(empty,{TextTransparency=0},0.22)
		end
		for index = 1, count do
			local entry = matches[index].entry
			local row = textButton(results, { Name = "Suggestion", Text = "", Position = UDim2.fromOffset(4, 4 + (index-1)*height),
				Size = UDim2.new(1,-8,0,height), BackgroundColor3 = Lib.Theme.Surface3, ZIndex = 31 })
			corner(row, 8)
            local resting = row.Position
            row.Position = UDim2.fromOffset(4, 10 + (index-1)*height)
            tween(row, {Position=resting}, 0.22 + index*0.035, Enum.EasingStyle.Cubic)
            iconImage(row, entry.Tab.Icon or "list", 18, Lib.Theme.Accent, { AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,9,0.5,0), ZIndex = 32 })
			textLabel(row, { Text = entry.Title, Position = UDim2.fromOffset(30,0), Size = UDim2.new(0.62,-34,1,0),
				TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 32 })
			textLabel(row, { Text = entry.Tab.Name, Position = UDim2.fromScale(0.62,0), Size = UDim2.new(0.38,-8,1,0),
				TextSize = 15, TextColor3 = Lib.Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 32 })
			for _,part in ipairs(row:GetChildren()) do
                if part:IsA("TextLabel") then
                    part.TextTransparency=0.8
                    tween(part,{TextTransparency=0},0.18+index*0.035)
                elseif part:IsA("ImageLabel") then
                    part.ImageTransparency=0.8
                    tween(part,{ImageTransparency=0},0.18+index*0.035)
                end
            end
            suggestions[index] = { entry = entry, button = row }
			row.MouseEnter:Connect(function()
                if suggestions[index] and suggestions[index].button==row then
                    highlight(index)
                    tween(row,{BackgroundTransparency=0.12},0.18)
                end
            end)
            row.MouseLeave:Connect(function()
                tween(row,{BackgroundTransparency=selected==index and 0.36 or 1},0.22)
            end)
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
        if name=="Home" and self.Home then return self.Home end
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
			Lib:StyleScroll(frame)
			return frame
		end

		tab.Columns = {
			Left = column(0, 0),
			Right = column(0.5, 6),
		}
		function tab:_layout()
			local compact = win._width < TWO_COLUMN_WIDTH
			-- Button sizes are shared by the entire navigation strip.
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

		tab._natural=math.ceil(TextService:GetTextSize(tab.Name,16,Enum.Font.Gotham,Vector2.new(4096,32)).X)+40
        table.insert(self.Tabs,tab)
        fitTabs()
        task.defer(function() if not self._destroyed then fitTabs() end end)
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
        if self._tabStep or self._width>=TWO_COLUMN_WIDTH then
            local horizontal=self._tabStep~=nil
            local step=self._tabStep or (TOUCH and 40 or 36)
            local origin=horizontal and sideList.CanvasPosition.X or sideList.CanvasPosition.Y
            local extent=horizontal and sideList.AbsoluteSize.X or sideList.AbsoluteSize.Y
            local index=tab.Order-1
            if index*step<origin or index*step+step-4>origin+extent then
                moveTabs(index,true)
            end
        end
	end

    function win:ConfirmClose()
        if self._confirming or self._destroyed or self._closing or not self.Open then return end
        self:_finishRestore()
        self._confirming = true
        self.Gui:SetAttribute("ConfirmingClose", true)
        body.Interactable = false
        local folded = self.Collapsed
        if folded then self:Collapse(false) end
        dismissSearch()
        local focused = UserInputService:GetFocusedTextBox()
        if focused and focused:IsDescendantOf(body) then focused:ReleaseFocus() end
        local veil = make("CanvasGroup", {
            Parent=root, Name="ConfirmClose", Size=UDim2.fromScale(1,1), Active=true,
            ZIndex=100, BackgroundColor3="Background", BackgroundTransparency=0.42,
            GroupTransparency=1, BorderSizePixel=0,
        })
        corner(veil,10)
        local dialog = make("Frame", {
            Parent=veil, Name="Dialog", AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.new(0.5,0,0.5,12), Size=UDim2.new(1,-24,1,-16),
            BackgroundColor3="Surface2", BackgroundTransparency=0.13, BorderSizePixel=0, ZIndex=101,
        })
        make("UISizeConstraint",{Parent=dialog,MaxSize=Vector2.new(356,174)})
        corner(dialog,16)
        local accent=Lib.Theme.Accent
        local light=accent.R*0.299+accent.G*0.587+accent.B*0.114>0.55
        stroke(dialog,Lib.Theme.Stroke:Lerp(accent,0.15),1,0.36)
        iconImage(dialog,"log-out",20,accent,{Position=UDim2.fromOffset(20,21),ZIndex=102})
        textLabel(dialog,{Text="Close window?",Font=Enum.Font.GothamBold,TextSize=20,
            Position=UDim2.fromOffset(50,17),Size=UDim2.new(1,-68,0,28),ZIndex=102})
        textLabel(dialog,{Text="You will need to run the script again to reopen it.",
            TextSize=14,TextWrapped=true,TextColor3=Lib.Theme.SubText,
            Position=UDim2.fromOffset(20,46),Size=UDim2.new(1,-40,0,42),ZIndex=102})
        local leaving=false
        local function finish(confirmed)
            if leaving or win._destroyed then return end
            leaving=true
            if not confirmed then tween(body,{GroupTransparency=0},0.23) end
            tween(veil,{GroupTransparency=1},0.2)
            tween(dialog,{Position=UDim2.new(0.5,0,0.5,9)},0.21)
            task.delay(0.21,function()
                if win._destroyed then return end
                veil:Destroy()
                body.Interactable = true
                win._confirming=false
                win.Gui:SetAttribute("ConfirmingClose",nil)
                if confirmed then win:Close() elseif folded then win:Collapse(true) end
            end)
        end
        local function choice(name,confirm)
            local b=textButton(dialog,{Name=name,Text=name,Font=Enum.Font.GothamMedium,
                Size=UDim2.new(0.5,-23,0,44),Position=UDim2.new(confirm and 0.5 or 0,confirm and 5 or 18,1,-62),
                BackgroundColor3=confirm and accent or Lib.Theme.Surface3,
                TextColor3=confirm and light and Color3.fromRGB(14,14,16) or Lib.Theme.Text,
                BackgroundTransparency=0.12,ZIndex=103})
            corner(b,10)
            if not confirm or not light then stroke(b,Lib.Theme.Stroke,1,0.28) end
            hoverMotion(b,b,{BackgroundTransparency=0},{BackgroundTransparency=0.12})
            b.Activated:Connect(function() finish(confirm) end)
        end
        choice("Cancel",false)
        choice("Close",true)
        connectUntilDestroyed(veil,UserInputService.InputBegan,function(input)
            if input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.ButtonB then finish(false) end
        end)
        tween(body,{GroupTransparency=0.65},0.28)
        tween(veil,{GroupTransparency=0},0.26)
        tween(dialog,{Position=UDim2.fromScale(0.5,0.5)},0.32,Enum.EasingStyle.Quint)
    end

	function win:Close()
		if self._destroyed or self._closing then
			return
		end
		self._closing = true
		self:_animateClose()
		task.delay(0.27, function()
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
		if self._autosave and self._dirty then self:SaveConfig("Autosave") end
		self:_finishRestore()
		self._destroyed = true
		if stopWindowBlur then stopWindowBlur() end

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
		if Lib.LastWindow == self then Lib.LastWindow = Lib.Windows[#Lib.Windows] end
		if self.Gui then
			self.Gui:Destroy()
		end
		self.Root = nil
	end

	function win:SaveConfig(name)
		if not props.ProfileStore and not fsReady() then
			return false
		end
		name = name or self._configName
		if type(name) ~= "string" or #name > 40 or not name:match("^[%w _%-]+$") then
			return false
		end

		local payload = {}
		for flag, value in next, self.Flags do
			if (not self.ProfileFields or self.ProfileFields[flag]) and self._setters[flag] then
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

    function win:_saveSoon(flag)
        if self.ProfileFields and not self.ProfileFields[flag] then return end
        self._revision = (self._revision or 0) + 1
        local revision = self._revision
        self._dirty = true
        task.delay(0.6,function()
            if revision ~= self._revision or self._destroyed or not self._autosave then return end
            if self:SaveConfig("Autosave") then
                if revision == self._revision then self._dirty = false end
            else
                Lib:Notify({Title="Profiles", Text="Autosave failed", Type="error"})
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
		else
			local path = configPath(name)
			ok, raw = pcall(readfile, path)
			if not ok then ok, raw = pcall(readfile, (path:gsub("^Suture", "Spectre"))) end
		end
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

    function win:SetAutosave(enabled)
        self._revision = (self._revision or 0) + 1
        self._dirty = false
        self._autosave = enabled == true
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
		if processed or not win.Keybind or win._destroyed or win._confirming or win._closing then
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

local function mountHome(win)
    local Suture, player = Lib, Players.LocalPlayer
    local home = win:Tab("Home", "house")
    win.Home=home
    local card = home:Dashboard()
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
    local hero = card("Player",142,122)
    local wash = Instance.new("UIGradient",hero)
    bindSurface(hero,"BackgroundColor3","Surface2")
    wash.Color = ColorSequence.new(Color3.fromRGB(110,124,148),Color3.fromRGB(215,222,235))
    caption(hero,"WELCOME BACK",13,20,13,UDim2.new(1,-122,0,0),22,false).Position = UDim2.new(0,20,0.3,-29.6)
    caption(hero,player.DisplayName,32,18,36,UDim2.new(1,-124,0,0),42,true).Position = UDim2.new(0,18,0.4,-20.8)
    caption(hero,"@"..player.Name,16,20,80,UDim2.new(1,-120,0,0),22,false).Position = UDim2.new(0,20,0.65,-12.3)
    caption(hero, "Executor  "..Suture:GetRuntimeName(),14,20,108,UDim2.new(1,-120,0,0),22,false).Position = UDim2.new(0,20,0.8,-5.6)
    local avatar = picture(hero,"rbxthumb://type=AvatarBust&id="..(player.UserId or 0).."&w=150&h=150",100)
    avatar.AnchorPoint = Vector2.new(1,1)
    avatar.Position = UDim2.new(1,-10,1,0)

    local metrics = card("LivePerformance",234,200)
    local function metric(title,x,y,w)
        local width = UDim2.new(w,-12,0,0)
        local key = caption(metrics,title,13,0,y,width,18,false)
        local bottom = y == 174
        key.Position = UDim2.new(x,16,bottom and 1 or 0,bottom and -60 or y)
        local value = caption(metrics,"—",25,0,y+18,width,34,true)
        value.Position = UDim2.new(x,16,bottom and 1 or 0,bottom and -42 or y+18)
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
    graph.Position = UDim2.new(0,48,0.5,-32)
    graph.Size = UDim2.new(1,-68,0.5,-63)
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
    caption(graph,"30s ago",12,0,58,UDim2.fromScale(0.5,0),18,false).Position = UDim2.new(0,0,1,4)
    local nowLabel = caption(graph,"Now",12,0,58,UDim2.fromScale(0.5,0),18,false)
    nowLabel.Position = UDim2.new(0.5,0,1,4)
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
    local place, resizePlace = card("Experience",148,138)
    local icon = picture(place,(game.GameId or 0) == 0 and Suture:GetIcon("gamepad") or "rbxthumb://type=GameIcon&id="..game.GameId.."&w=150&h=150",52)
    icon.Position = UDim2.fromOffset(14,16)
    Instance.new("UICorner",icon).CornerRadius = UDim.new(0,10)
    local placeName = caption(place,win.GameName or "Local place",22,78,12,UDim2.new(1,-90,0,0),32,true)
    local placeId = caption(place,game.PlaceId==0 and "Studio preview" or "Place ID  "..game.PlaceId,15,78,48,UDim2.new(1,-90,0,0),24,false)
    local teleport = game:GetService("TeleportService")
    local function notice(message) Suture:Notify({Title="Server",Text=message}) end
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
                local directory = game.ReplicatedStorage:FindFirstChild("SutureServerDirectory")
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
    local failure = teleport.TeleportInitFailed and teleport.TeleportInitFailed:Connect(function(who)
        if who == player and busy then busy=false notice("Teleport failed. Try another server.") end
    end)
    win.Gui.Destroying:Connect(function() if failure then failure:Disconnect() end end)
    local buttons = {}
    for i,action in ipairs({"Rejoin","Hop","Lowest","Job ID"}) do
        local button = Instance.new("TextButton")
        button.Name = action
        bindSurface(button,"BackgroundColor3","Surface3")
        button.AutoButtonColor=false
        hoverMotion(button,button,{BackgroundTransparency=0.19},{BackgroundTransparency=0.48})
        button.BackgroundTransparency = 0.48
        button.Size = UDim2.new(0.25,-8,0,56)
        buttons[i]=button
        button.Text = ""
        button.ZIndex = 11
        button.Parent = place
        Instance.new("UICorner",button).CornerRadius = UDim.new(0,9)
        local glyph = picture(button,Suture:GetIcon(({"refresh-cw","plane","users","copy"})[i]),17)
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
    local function arrangeServer()
        local area=place.Parent.AbsoluteWindowSize
        if not area.X then area=place.Parent.AbsoluteSize end
        local wide=area.X>=642 and area.Y<480 and not idBox.Visible
        if wide then resizePlace(84) elseif idBox.Visible then resizePlace(190) else resizePlace(148,138) end
        placeName.Size=UDim2.new(wide and 0.5 or 1,-90,0,32)
        placeId.Size=UDim2.new(wide and 0.5 or 1,-90,0,24)
        for i,button in ipairs(buttons) do
            button.Size=UDim2.new(wide and 0.125 or 0.25,-8,0,56)
            button.Position=wide and UDim2.new(0.5+(i-1)/8,0,0,14)
                or UDim2.new((i-1)/4,4,1,idBox.Visible and -106 or -64)
        end
    end
    place.Parent:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(arrangeServer)
    idBox:GetPropertyChangedSignal("Visible"):Connect(arrangeServer)
    arrangeServer()
    win.PerformanceLabel = timeLabel
    local frames, elapsed, started = 0,0,os.clock()
    win:SetPillPreview(player.DisplayName,"Measuring performance...",win.GameName or "Home")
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
        win.PerformanceText = fpsLabel.Text.."   /   "..pingLabel.Text.."   /   "..timeLabel.Text
        win:SetPillPreview(player.DisplayName, win.PerformanceText,
            playersLabel.Text.."/"..capacity.Text.." players    |    "..(win.ActiveTab and win.ActiveTab.Name or "Home"))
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
end

function Lib:CreateWindow(props)
    local win=makeWindow(props)
    mountHome(win)
    return win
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
		BackgroundTransparency = 0.51,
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
			TextSize = 16,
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
			warn("[Suture] callback error: " .. tostring(err))
		end
	end)
end

-- Cards share spare height. Below their minimums the dashboard scrolls.
function TabProto:Dashboard()
    if self._card then return self._card end
    local feed=make("ScrollingFrame",{
        Parent=self.Page,Name="Dashboard",Size=UDim2.fromScale(1,1),
        ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),
        BackgroundTransparency=1,BorderSizePixel=0,ZIndex=8,
    })
    Lib:StyleScroll(feed)
    local cards={}
    local function layout()
        local count=#cards
        local available=math.floor(feed.AbsoluteWindowSize.Y or feed.AbsoluteSize.Y)
        local minimum,extra=4+math.max(0,count-1)*8,math.max(0,count-1)*4
        for _,c in ipairs(cards) do
            minimum=minimum+c.min
            extra=extra+c.height-c.min
        end
        local fraction=math.clamp((available-minimum)/math.max(1,extra),0,1)
        local gap=8+math.floor(4*fraction)
        local y=2
        for _,c in ipairs(cards) do
            local height=c.min+math.floor((c.height-c.min)*fraction)
            c.panel.Position=UDim2.fromOffset(2,y)
            c.panel.Size=UDim2.new(1,-12,0,height)
            y=y+height+gap
        end
        local full=math.max(0,y-gap+2)
        feed.CanvasSize=UDim2.fromOffset(0,full)
        if full<=available and feed.CanvasPosition.Y~=0 then feed.CanvasPosition=Vector2.new() end
    end
    feed:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(layout)
    self._card=function(name,height,minimum)
        local panel=make("Frame",{Parent=feed,Name=name,BackgroundColor3="Surface",
            BackgroundTransparency=0.35,BorderSizePixel=0,ZIndex=9})
        corner(panel,14)
        local c={panel=panel,height=height,min=math.min(minimum or height,height)}
        table.insert(cards,c)
        layout()
        panel.Destroying:Connect(function()
            local index=table.find(cards,c)
            if index then table.remove(cards,index) end
            if feed.Parent then layout() end
        end)
        return panel,function(newHeight,newMin)
            c.height=newHeight
            c.min=math.min(newMin or newHeight,newHeight)
            layout()
        end
    end
    return self._card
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
		TextSize = 16,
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
			win:_saveSoon(flag)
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
	row.BackgroundTransparency = 0.60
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
		TextSize = 16,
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
		TextSize = 16,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, -70, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 8,
	})

	local valueLabel = textLabel(row, {
		Name = "Value",
		Text = fmtNumber(value, decimals) .. suffix,
		TextSize = 16,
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
	corner(knob, 8)
	hoverMotion(hit, knob, {Size=UDim2.fromOffset(14,14)}, {Size=UDim2.fromOffset(10,10)})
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
			win:_saveSoon(flag)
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

	local row = rowFrame(self, TOUCH and 80 or 72, title, false)

	textLabel(row, {
		Name = "Label",
		Text = title,
		TextSize = 16,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 21),
		ZIndex = 8,
	})

	local input = make("TextBox", {
        Parent = row, Name = "Field", BackgroundColor3 = "Surface3",
        BackgroundTransparency = 0.57, BorderSizePixel = 0,
        Font = Enum.Font.Gotham, TextSize = 16, TextColor3 = Lib.Theme.Text,
        PlaceholderText = opts.Placeholder or "Enter a value",
        PlaceholderColor3 = Lib.Theme.SubText, Text = value,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        ClearTextOnFocus = false, MultiLine = false, RichText = false,
        Position = UDim2.fromOffset(0,27), Size = UDim2.new(1,0,0,TOUCH and 48 or 42),
        ZIndex = 9,
    })
    corner(input,11)
    make("UIPadding",{
        Parent=input, PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14),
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
			win:_saveSoon(flag)
		end
	end

	fieldMotion(input)
    input.MouseEnter:Connect(function()
        if not input:IsFocused() then tween(input,{BackgroundTransparency=0.36},0.21) end
    end)
    input.MouseLeave:Connect(function()
        if not input:IsFocused() then tween(input,{BackgroundTransparency=0.57},0.26) end
    end)
    input.Focused:Connect(function()
        tween(input,{BackgroundTransparency=0.18,PlaceholderColor3=Lib.Theme.Dim},0.23)
    end)
    input.FocusLost:Connect(function(_,reason)
        tween(input,{BackgroundTransparency=0.57,PlaceholderColor3=Lib.Theme.SubText},0.25)
        if reason and reason.KeyCode==Enum.KeyCode.Escape then
            input.Text=value
        elseif input.Text~=value then
            set(input.Text)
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
			return input.Text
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
		BackgroundTransparency = 0.50,
		LayoutOrder = 1,
		ZIndex = 8,
	})
	corner(header, 10)
	local headerStroke = stroke(header, Lib.Theme.Stroke, 1, 0.58)

	textLabel(header, {
		Name = "Label",
		Text = title,
		TextSize = 16,
		TextColor3 = Lib.Theme.Text,
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(0.52, -8, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	})

	local summary = textLabel(header, {
		Name = "Summary",
		Text = "",
		TextSize = 16,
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

	local panel = make("CanvasGroup", {
		Parent = container,
		GroupTransparency = 1,
		Name = "Panel",
		BackgroundColor3 = "Surface2",
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 8,
	})
	corner(panel, 11)
	panel.Position=UDim2.fromOffset(1,1)
	panel.Size=UDim2.new(1,-2,1,-2)
	stroke(panel, Lib.Theme.StrokeHover, 1, 0.52)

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
			Position = UDim2.fromOffset(7, 7),
			Size = UDim2.new(1, -14, 0, TOUCH and 40 or 34),
			ZIndex = 9,
		})
		corner(searchBox, 10)
		fieldMotion(searchBox)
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
		Position = UDim2.fromOffset(6, searchEnabled and (TOUCH and 53 or 47) or 6),
		Size = UDim2.new(1, -12, 1, searchEnabled and (TOUCH and -59 or -53) or -12),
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

	Lib:StyleScroll(scroller)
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
		return visible * (ITEM_H + 2) + (searchEnabled and (TOUCH and 47 or 41) or 0) + 12
	end

	local function layoutList(state)
		local height = state and listHeight() or 0
		tween(container, { Size = UDim2.new(1, 0, 0, height) }, 0.3, Enum.EasingStyle.Quint)
		tween(row, { Size = UDim2.new(1, 0, 0, headerHeight + (state and height + 4 or 0)) }, 0.3, Enum.EasingStyle.Quint)
	end
	layoutList(false)

	local function setExpanded(state)
		expanded = state
		layoutList(state)
		tween(panel,{GroupTransparency=state and 0 or 1},state and 0.25 or 0.18)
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
			tween(header,{BackgroundColor3=Lib.Theme.Surface3},0.22)
		else
			tween(header,{BackgroundColor3=Lib.Theme.Surface2},0.24)
		end
	end

	local function refreshRow(item)
		local option = item.Option
		if multi then
			local on = selectedMulti[option] == true
			tween(item.Check, { BackgroundColor3 = on and Lib.Theme.Accent or Lib.Theme.Surface3 }, 0.12)
			item.Check.BackgroundTransparency = on and 0.84 or 0.6
			item.Tick.Visible = true
			tween(item.Tick,{ImageTransparency=on and 0 or 1},0.19)
			tween(item.Label, { TextColor3 = on and Lib.Theme.Text or Lib.Theme.SubText }, 0.12)
		else
			local on = selectedSingle == option
			item.Tick.Visible = true
			tween(item.Tick,{ImageTransparency=on and 0 or 1},0.19)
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
			win:_saveSoon(flag)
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

		corner(item, 8)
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
			Parent = item, Name = "Tick", ImageTransparency=1, Image = Lib:GetIcon("check"),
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
			tween(item,{BackgroundTransparency=0.42},0.2)
			item.BackgroundColor3 = Lib.Theme.Surface3
		end)
		item.MouseLeave:Connect(function()
			tween(item,{BackgroundTransparency=1},0.25)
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
			tween(header,{BackgroundColor3=Lib.Theme.Surface3},0.22)
		end
	end)
	header.MouseLeave:Connect(function()
		if not expanded then
			tween(header,{BackgroundColor3=Lib.Theme.Surface2},0.24)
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
		TextSize = 16,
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
		BackgroundTransparency = 0.50,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(TOUCH and 88 or 78, TOUCH and 28 or 22),
		ZIndex = 8,
	})
	corner(keyButton, 5)
	hoverMotion(keyButton, keyButton, {BackgroundTransparency=0.22}, {BackgroundTransparency=0.50})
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
			win:_saveSoon(flag)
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
		TextSize = 16,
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
			TextSize = 16,
			TextColor3 = Lib.Theme.Text,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 16),
			ZIndex = 8,
		})
	end

	local body = textLabel(row, {
		Name = "Body",
		Text = content,
		TextSize = 16,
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
	corner(swatch, 5)
	hoverMotion(header, swatch, {Size=UDim2.fromOffset(47,21)}, {Size=UDim2.fromOffset(44,18)})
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
			if not RunService.BindToRenderStep or not field:IsFocused() then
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
			win:_saveSoon(flag)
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
			win:_saveSoon(flag)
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

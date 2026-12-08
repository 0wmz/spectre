--[[
	Spectre  ·  self test + demo
	Pegalo en tu executor (no en Studio, necesita loadstring):

		loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/spectre/main/test/selftest.lua"))()

	Imprime PASS/FAIL en la consola, abre una ventana demo con todos los
	controles y un muro de iconos para ver cuales cargan.
]]

local URL = "https://raw.githubusercontent.com/0wmz/spectre/main/Spectre.lua"

local Spectre = loadstring(game:HttpGet(URL))()
assert(typeof(Spectre) == "table", "Spectre no devolvio una tabla")

------------------------------------------------------------------ console
local passed, failed = 0, 0

local function check(name, ok, detail)
	if ok then
		passed = passed + 1
		print(string.format("[PASS] %s", name))
	else
		failed = failed + 1
		warn(string.format("[FAIL] %s %s", name, detail and ("-> " .. tostring(detail)) or ""))
	end
	return ok
end

local function guard(name, fn)
	local ok, err = pcall(fn)
	return check(name, ok, err)
end

check("version", type(Spectre.Version) == "string", Spectre.Version)
check("flags table", type(Spectre.Flags) == "table")
check("icon lookup", tostring(Spectre:GetIcon("x")):sub(1, 11) == "rbxassetid:")
check("icon alias", Spectre:GetIcon("combat") ~= nil)
check("unknown icon is nil", Spectre:GetIcon("no-such-icon") == nil)

-------------------------------------------------------------------- window
local win = Spectre:CreateWindow({
	Title      = "Spectre Test",
	Subtitle   = "v" .. Spectre.Version,
	GameName   = (type(game.Name) == "string" and game.Name ~= "" and game.Name) or "Test Place",
	ConfigName = "selftest",
	Autosave   = false,
})

local main = win:Tab("Combat", "swords")
local misc = win:Tab("Misc", "settings")
local left = main:Section("Aim", "Left")
local right = main:Section("Visuals", "Right")
local about = misc:Section("About", "Left")
local wallSec = misc:Section("Iconos", "Right")

local aim = left:Toggle({ Name = "Aimbot", Flag = "st_aim", Default = false })
local speed = left:Slider({ Name = "Speed", Flag = "st_speed", Min = 16, Max = 200, Default = 16, Step = 1, Suffix = " ws" })
local team = left:Dropdown({ Name = "Team", Flag = "st_team", Options = { "Red", "Blue", "Neutral" }, Default = "Red" })
local key = left:Keybind({ Name = "Key", Flag = "st_key", Default = Enum.KeyCode.RightShift })
local color = right:Colorpicker({ Name = "Color", Flag = "st_color", Default = Color3.fromRGB(124, 92, 255) })
local text = right:Input({ Name = "Note", Flag = "st_note", Default = "" })
local iconed = right:Toggle({ Name = "Con icono", Flag = "st_icon", Icon = "eye" })

------------------------------------------------------------------- checks
guard("toggle set/get", function()
	aim.Set(true)
	assert(aim.Get() == true, "toggle no tomo el valor")
	aim.Set(false)
end)

guard("slider set/get", function()
	speed.Set(64)
	assert(speed.Get() == 64, "slider no tomo el valor")
	speed.Set(16)
end)

guard("dropdown set/get", function()
	team.Set("Blue")
	assert(team.Get() == "Blue", "dropdown no tomo el valor")
	team.Set("Red")
end)

guard("colorpicker set/get", function()
	color.Set(Color3.fromRGB(255, 0, 0))
	assert(math.abs(color.Get().R - 1) < 0.02, "colorpicker no tomo el valor")
end)

guard("keybind set/get", function()
	key.Set(Enum.KeyCode.K)
	assert(key.Get() == Enum.KeyCode.K, "keybind no tomo el valor")
	key.Set(Enum.KeyCode.RightShift)
end)

guard("flags synced", function()
	aim.Set(true)
	assert(Spectre.Flags.st_aim == true, "flag no se escribio")
	aim.Set(false)
end)

guard("notify", function()
	Spectre:Notify({ Title = "Self test", Text = "notificacion viva", Type = "success", Duration = 5 })
end)

guard("minimize", function()
	win:Minimize(true)
	assert(win.Open == false, "no minimizo")
	win:Minimize(false)
	assert(win.Open == true, "no restauro")
end)

guard("close destroys", function()
	local throwaway = Spectre:CreateWindow({ Title = "Throwaway" })
	throwaway:Tab("A"):Toggle({ Name = "x", Flag = "st_throw" })
	throwaway:Close()
	task.wait(0.5)
	assert(throwaway._destroyed == true, "close no destruyo")
end)

about:Paragraph({
	Title = "Resultado",
	Text = string.format("%d checks OK, %d fallos. Version %s.", passed, failed, Spectre.Version),
})

about:Label({ Text = "Iconos resueltos", Value = tostring(Spectre:GetIcon("swords") ~= nil and "si" or "no") })
about:Divider()

----------------------------------------------------------------- icon wall
local wallGui = Instance.new("ScreenGui")
wallGui.Name = "Spectre_IconWall"
wallGui.ResetOnSpawn = false
wallGui.DisplayOrder = 999998
wallGui.Enabled = false
pcall(function()
	wallGui.Parent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
end)
if not wallGui.Parent then
	wallGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

local wall = Instance.new("Frame")
wall.Name = "Wall"
wall.AnchorPoint = Vector2.new(0.5, 0.5)
wall.Position = UDim2.fromScale(0.5, 0.5)
wall.Size = UDim2.fromOffset(620, 420)
wall.BackgroundColor3 = Color3.new(0, 0, 0)
wall.BorderSizePixel = 0
wall.Parent = wallGui

local wallCorner = Instance.new("UICorner")
wallCorner.CornerRadius = UDim.new(0, 10)
wallCorner.Parent = wall

local wallStroke = Instance.new("UIStroke")
wallStroke.Color = Color3.fromRGB(34, 34, 38)
wallStroke.Parent = wall

local wallTitle = Instance.new("TextLabel")
wallTitle.BackgroundTransparency = 1
wallTitle.Position = UDim2.fromOffset(16, 12)
wallTitle.Size = UDim2.new(1, -32, 0, 20)
wallTitle.Font = Enum.Font.GothamBold
wallTitle.TextSize = 14
wallTitle.TextColor3 = Color3.new(1, 1, 1)
wallTitle.TextXAlignment = Enum.TextXAlignment.Left
wallTitle.Text = "Iconos"
wallTitle.Parent = wall

local closeWall = Instance.new("TextButton")
closeWall.BackgroundTransparency = 1
closeWall.AnchorPoint = Vector2.new(1, 0)
closeWall.Position = UDim2.new(1, -12, 0, 8)
closeWall.Size = UDim2.fromOffset(28, 28)
closeWall.Font = Enum.Font.GothamBold
closeWall.TextSize = 16
closeWall.TextColor3 = Color3.fromRGB(150, 150, 160)
closeWall.Text = "x"
closeWall.Parent = wall
closeWall.MouseButton1Click:Connect(function()
	wallGui.Enabled = false
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Position = UDim2.fromOffset(12, 40)
scroll.Size = UDim2.new(1, -24, 1, -52)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 2
scroll.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 66)
scroll.CanvasSize = UDim2.new()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = wall

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(96, 62)
grid.CellPadding = UDim2.fromOffset(6, 6)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = scroll

local names = {
	"x", "minus", "search", "check", "chevron-down", "settings", "eye", "scan-eye",
	"swords", "crosshair", "user", "users", "keyboard", "palette", "house", "layout-dashboard",
	"gamepad-2", "crown", "skull", "shield", "shield-check", "zap", "terminal", "info",
	"heart", "flame", "move", "map-pin", "wheat", "sprout", "sliders-horizontal", "list",
	"hexagon", "ghost", "mouse-pointer-2", "target", "focus", "radar", "gauge", "activity",
	"box", "package", "gem", "coins", "dollar-sign", "wallet", "lock", "key-round",
	"link", "bolt", "rocket", "sparkles", "star", "sun", "moon", "volume-2",
	"music", "image", "camera", "video", "paintbrush", "trash-2", "download", "upload",
	"copy", "folder", "save", "refresh-cw", "power", "send", "mail", "bell",
	"clock", "timer", "compass", "navigation", "car", "plane", "map", "globe",
	"wifi", "battery", "cpu", "database", "server", "monitor", "smartphone", "laptop",
	"gift", "trophy", "medal", "award", "badge-check", "ban", "undo-2", "redo-2",
}

local missing = {}
for index, name in ipairs(names) do
	local asset = Spectre:GetIcon(name)
	local cell = Instance.new("Frame")
	cell.BackgroundColor3 = Color3.fromRGB(10, 10, 11)
	cell.BorderSizePixel = 0
	cell.LayoutOrder = index
	cell.Parent = scroll
	local cellCorner = Instance.new("UICorner")
	cellCorner.CornerRadius = UDim.new(0, 6)
	cellCorner.Parent = cell

	if asset then
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.AnchorPoint = Vector2.new(0.5, 0)
		img.Position = UDim2.new(0.5, 0, 0, 8)
		img.Size = UDim2.fromOffset(22, 22)
		img.Image = asset
		img.ImageColor3 = Color3.fromRGB(236, 236, 242)
		img.ScaleType = Enum.ScaleType.Fit
		img.Parent = cell
	end

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(0, 36)
	label.Size = UDim2.new(1, 0, 0, 14)
	label.Font = Enum.Font.Gotham
	label.TextSize = 9
	label.TextColor3 = Color3.fromRGB(140, 140, 152)
	label.Text = name
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = cell

	if not asset then
		table.insert(missing, name)
	end
end

wallSec:Button({
	Name = "Abrir muro (" .. #names .. " iconos)",
	Icon = "image",
	Callback = function()
		wallGui.Enabled = true
	end,
})

right:Button({
	Name = "Cerrar sesion de prueba",
	Icon = "power",
	Callback = function()
		wallGui:Destroy()
		Spectre:Unload()
	end,
})

--------------------------------------------------------------------- done
check("iconos presentes", #missing == 0, #missing > 0 and table.concat(missing, ", ") or nil)

print(string.format("== Spectre self test: %d PASS / %d FAIL ==", passed, failed))
if failed > 0 then
	warn("Revisa los FAIL de arriba y pasame el nombre del check.")
end

return Spectre

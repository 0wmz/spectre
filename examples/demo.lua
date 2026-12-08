--[[
	Spectre  ·  demo completo
	Todos los controles, dos columnas, config y placa de juego.
	Ejecuta esto despues de cargar Spectre.lua.
]]

local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/spectre/main/Spectre.lua"))()

Spectre:SetAccent(Color3.fromRGB(124, 92, 255))

local win = Spectre:CreateWindow({
	Title      = "Spectre Hub",
	Subtitle   = "demo build",
	GameName   = "Blox Fruits",
	ConfigName = "demo",
	Autosave   = true,
})

--------------------------------------------------------------------- combat
local combat = win:Tab("Combat", "swords")
local aim = combat:Section("Aim", "Left")
local visuals = combat:Section("Visuals", "Right")

aim:Toggle({
	Name = "Aimbot",
	Flag = "aimbot",
	Default = false,
	Callback = function(state)
		Spectre:Notify({
			Title = "Aimbot",
			Text = state and "activado" or "desactivado",
			Type = state and "success" or "info",
			Duration = 2,
		})
	end,
})

aim:Slider({
	Name = "FOV",
	Flag = "fov",
	Min = 10,
	Max = 360,
	Default = 90,
	Step = 1,
	Suffix = "°",
	Callback = function(value)
		print("fov", value)
	end,
})

aim:Dropdown({
	Name = "Hitbox",
	Flag = "hitbox",
	Options = { "Head", "Torso", "Nearest" },
	Default = "Head",
	Callback = function(choice)
		print("hitbox", choice)
	end,
})

aim:Keybind({
	Name = "Toggle key",
	Flag = "aim_key",
	Default = Enum.KeyCode.RightShift,
})

visuals:Toggle({ Name = "ESP", Flag = "esp", Default = true })
visuals:Colorpicker({
	Name = "ESP color",
	Flag = "esp_color",
	Default = Color3.fromRGB(255, 64, 96),
})
visuals:Dropdown({
	Name = "Partes",
	Flag = "esp_parts",
	Multi = true,
	Options = { "Head", "Torso", "Arms", "Legs", "Name", "Health" },
	Default = { "Head", "Name" },
})

---------------------------------------------------------------------- misc
local misc = win:Tab("Misc", "settings")
local general = misc:Section("General", "Left")
local about = misc:Section("About", "Right")

general:Input({
	Name = "Webhook",
	Flag = "webhook",
	Default = "",
	Placeholder = "https://discord.com/api/webhooks/...",
	Callback = function(text)
		print("webhook", text)
	end,
})

general:Slider({
	Name = "Walkspeed",
	Flag = "speed",
	Min = 16,
	Max = 200,
	Default = 16,
	Step = 0.5,
})

general:Button({
	Name = "Guardar config",
	Callback = function()
		win:SaveConfig("demo")
		Spectre:Notify({ Title = "Config", Text = "guardada", Type = "success" })
	end,
})

general:Button({
	Name = "Cargar config",
	Callback = function()
		win:LoadConfig("demo")
		Spectre:Notify({ Title = "Config", Text = "cargada", Type = "info" })
	end,
})

about:Label({ Text = "Version", Value = Spectre.Version })
about:Divider()
about:Paragraph({
	Title = "Spectre",
	Text = "UI de una sola libreria. Tecla RightShift oculta y muestra la ventana; el boton flotante la vuelve a abrir.",
})

win:SelectTab(1)

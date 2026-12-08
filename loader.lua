--[[
	Spectre  ·  loader
	Pega esto en tu executor. Carga la libreria desde GitHub y abre una ventana.
	Cambia GameName por el nombre del juego para el que es tu script.
]]

local MIRRORS = {
	"https://raw.githubusercontent.com/0wmz/ojbs-ui/main/Spectre.lua",
	"https://cdn.jsdelivr.net/gh/0wmz/ojbs-ui@main/Spectre.lua",
}

local source

for _, url in ipairs(MIRRORS) do
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and typeof(body) == "string" and #body > 1000 then
		source = body
		break
	end
end

if not source then
	error("[Spectre] no se pudo descargar la libreria")
end

local Spectre = loadstring(source)()
if typeof(Spectre) ~= "table" then
	error("[Spectre] la libreria no devolvio una tabla")
end

local win = Spectre:CreateWindow({
	Title    = "Spectre",
	Subtitle = "v" .. Spectre.Version,
	GameName = "Tu Juego",        -- placa del footer
	ConfigName = "default",       -- opcional: guarda/carga ajustes
	Autosave = false,
})

local tab = win:Tab("Main", "◈")
local sec = tab:Section("General")

sec:Button({
	Name = "Notificacion de prueba",
	Callback = function()
		Spectre:Notify({ Title = "Spectre", Text = "UI cargada", Type = "success", Duration = 4 })
	end,
})

sec:Toggle({
	Name = "Ejemplo",
	Flag = "demo",
	Default = true,
	Callback = function(state)
		print("ejemplo:", state)
	end,
})

return Spectre

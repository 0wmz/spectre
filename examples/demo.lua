local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/spectre/main/Spectre.lua"))()
local win = Spectre:CreateWindow({
    Title = "Spectre", Subtitle = "Galería de controles · " .. Spectre.Version,
    PlayerCard = true, ConfigName = "spectre-gallery",
})

local controls = win:Tab("Controles", "sliders")
local choices = controls:Section("Selección", "Left", "list")
local result = choices:Label({ Name = "Selección actual", Value = "Head" })
choices:Dropdown({
    Name = "Hitbox", Options = { "Head", "Torso", "Nearest" }, Default = "Head",
    Callback = function(choice) result.SetValue(choice) end,
})
choices:Dropdown({
    Name = "Capas", Multi = true, Search = true,
    Options = { "Fondo", "Bordes", "Iconos", "Texto", "Sombras", "Indicadores" },
    Callback = function(items) result.SetValue(tostring(#items) .. " capas") end,
})
local appearance = controls:Section("Apariencia", "Right", "palette")
appearance:Toggle({ Name = "Tarjeta de jugador", Default = true, Callback = function(on) win:SetPlayerCard(on) end })
appearance:Toggle({ Name = "Desenfoque de fondo", Default = true, Callback = function(on) win:SetBlur(on) end })
appearance:Dropdown({ Name = "Tema", Options = { "Black", "Grafito", "Ciruela" }, Default = "Black", Callback = function(name) Spectre:SetTheme(name) end })
appearance:Colorpicker({ Name = "Color de acento", Default = Spectre.Theme.Accent, Callback = function(c) win:SetAccent(c) end })
appearance:Input({ Name = "Nombre del juego", Default = win.GameName, Callback = function(name) win:SetGameName(name) end })

local alerts = win:Tab("Avisos", "bell")
local composer = alerts:Section("Crear aviso", "Left")
local kind = "info"
local duration = 3
composer:Dropdown({ Name = "Tipo", Options = { "info", "success", "warning", "error" }, Callback = function(v) kind = v end })
composer:Slider({ Name = "Duración", Min = 1, Max = 10, Step = 1, Default = 3, Suffix = " s", Callback = function(v) duration = v end })
composer:Button({ Name = "Mostrar aviso", Callback = function()
    Spectre:Notify({ Title = "Vista previa", Type = kind, Text = "Duración: " .. duration .. " s", Duration = duration })
end })
local stress = alerts:Section("Clics rápidos", "Right")
stress:Button({ Name = "Alternar 30 veces", Callback = function()
    for i = 1, 30 do
        Spectre:Notify({ Title = "Interruptor", Text = i % 2 == 0 and "Desactivado" or "Activado", Duration = duration })
    end
end })
stress:Button({ Name = "Enviar 12 avisos distintos", Callback = function()
    for i = 1, 12 do Spectre:Notify({ Title = "Evento " .. i, Text = "Prueba de capacidad", Duration = duration }) end
end })

local window = win:Tab("Ventana", "settings")
local nav = window:Section("Navegación", "Left")
nav:Keybind({ Name = "Atajo de ventana", Default = Enum.KeyCode.RightShift, Callback = function(k) win:SetToggleKey(k) end })
nav:Button({ Name = "Plegar a la cabecera", Callback = function() win:Collapse(true) end })
nav:Button({ Name = "Ocultar al botón flotante", Callback = function() win:Hide() end })
nav:Divider()
nav:Paragraph({ Title = "Probar la ventana", Text = "Arrastrá la cabecera para moverla y la esquina inferior derecha para ajustar el tamaño. Buscá controles por nombre en la barra superior." })
local config = window:Section("Configuración", "Right")
config:Toggle({ Name = "Guardado automático", Callback = function(on) win:SetAutosave(on, "spectre-gallery") end })
local function configResult(ok, success)
    Spectre:Notify({ Title = "Configuración", Text = ok and success or "Almacenamiento no disponible o archivo ausente.", Type = ok and "success" or "warning" })
end
config:Button({ Name = "Guardar", Callback = function() configResult(win:SaveConfig("spectre-gallery"), "Guardada") end })
config:Button({ Name = "Cargar", Callback = function() configResult(win:LoadConfig("spectre-gallery"), "Cargada") end })
config:Space(6)
config:Label({ Name = "Versión", Value = Spectre.Version })
win:SelectTab(controls)

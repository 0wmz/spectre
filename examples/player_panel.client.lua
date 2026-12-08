-- LocalScript en StarterPlayerScripts. Spectre es un ModuleScript en ReplicatedStorage.
local Spectre = require(game:GetService("ReplicatedStorage"):WaitForChild("Spectre"))
local win = Spectre:CreateWindow({
    Title = "Panel de jugador",
    Subtitle = "Preferencias",
    GameName = "Mi experiencia",
    PlayerCard = true,
})

local home = win:Tab("Inicio", "house")
local profile = home:Section("Perfil", "Left", "user")
profile:Toggle({
    Name = "Mostrar tarjeta del jugador",
    Default = true,
    Callback = function(visible) win:SetPlayerCard(visible) end,
})

local preview = home:Section("Vista previa", "Right", "bell")
preview:Button({
    Name = "Probar aviso",
    Callback = function()
        Spectre:Notify({ Title = "Vista previa", Text = "El aviso funciona.", Duration = 3 })
    end,
})

local settings = win:Tab("Apariencia", "palette")
settings:Section("Color de interfaz", "Left"):Colorpicker({
    Name = "Acento",
    Default = Spectre.Theme.Accent,
    Callback = function(color) win:SetAccent(color) end,
})

local navigation = home:Section("Navegación", "Right")
navigation:Dropdown({
    Name = "Abrir pestaña",
    Options = { "Inicio", "Apariencia" },
    Default = "Inicio",
    Callback = function(value)
        win:SelectTab(value == "Apariencia" and settings or home)
    end,
})

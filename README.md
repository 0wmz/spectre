# Spectre

Librería de interfaz de un solo archivo para scripts de Roblox (executor).
Tema negro puro, animaciones fluidas, PC + móvil, botón flotante para volver a abrir la ventana y una placa abajo con el nombre del juego.

```
Spectre.lua        la librería completa (loadstring)
loader.lua         plantilla lista para pegar en tu script
examples/demo.lua  ejemplo con todos los controles
```

## Cargar

```lua
local Spectre = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/ojbs-ui/main/Spectre.lua"))()
```

Espejo si raw.githubusercontent está bloqueado:

```lua
local Spectre = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/0wmz/ojbs-ui@main/Spectre.lua"))()
```

## Empezar

```lua
local win = Spectre:CreateWindow({
    Title    = "Spectre Hub",
    Subtitle = "v1.0",
    GameName = "Blox Fruits",   -- placa del footer
})

local tab = win:Tab("Combat", "⚔")
local sec = tab:Section("Aim", "Left")     -- "Left" o "Right"
local sec2 = tab:Section("Visuals", "Right")

sec:Toggle({ Name = "Aimbot", Flag = "aimbot", Default = false, Callback = function(v) print(v) end })
```

La ventana se arrastra desde la barra superior. `RightShift` la oculta/muestra.
Al ocultarla aparece el botón flotante `◈`, que se puede arrastrar y reabre la UI.

## Ventana

| Método | Qué hace |
|---|---|
| `win:Tab(nombre, icono)` | crea una pestaña, devuelve el tab |
| `win:SelectTab(tab o índice)` | cambia de pestaña |
| `win:Show()` / `win:Hide()` / `win:Toggle(estado)` | visibilidad con animación |
| `win:Minimize(estado)` | colapsa a la barra superior |
| `win:SetGameName(texto)` | cambia la placa del juego (sin argumento usa el nombre del place) |
| `win:SetAccent(color)` | color de acento de toda la UI |
| `win:SetToggleKey(Enum.KeyCode.X)` | tecla para ocultar/mostrar |
| `win:SetOpenButton(bool)` | activa o desactiva el botón flotante |
| `win:SaveConfig(nombre)` / `win:LoadConfig(nombre)` | guarda y carga flags |
| `win:SetAutosave(bool, nombre)` | guardado automático |
| `win:Destroy()` | destruye la ventana |

Opciones de `CreateWindow`: `Title`, `Subtitle`, `GameName`, `Size` (`UDim2`), `ConfigName`, `Autosave`, `Keybind`, `GuiName`.

## Controles

Todos van dentro de una sección. `Flag` guarda el valor en `Spectre.Flags[flag]`.

```lua
sec:Toggle{ Name = "ESP", Flag = "esp", Default = true, Callback = fn }
sec:Button{ Name = "Ejecutar", Callback = fn }
sec:Slider{ Name = "FOV", Flag = "fov", Min = 10, Max = 360, Default = 90, Step = 1, Suffix = "°", Decimals = 0, Callback = fn }
sec:Input{ Name = "Webhook", Flag = "hook", Default = "", Callback = fn }
sec:Dropdown{ Name = "Modo", Flag = "mode", Options = {"A","B"}, Default = "A", Callback = fn }
sec:Dropdown{ Name = "Partes", Flag = "parts", Multi = true, Options = {...}, Default = {"Head"} }
sec:Keybind{ Name = "Tecla", Flag = "key", Default = Enum.KeyCode.RightShift, Callback = fn }
sec:Colorpicker{ Name = "Color", Flag = "color", Default = Color3.fromRGB(255, 64, 96), Callback = fn }
sec:Label{ Text = "Versión", Value = Spectre.Version }
sec:Paragraph{ Title = "Info", Text = "texto largo..." }
sec:Divider()
sec:Space(8)
```

Los controles devuelven un handle con `:Get()`, `:Set(valor)` y `:Destroy()`.

Atajo: si solo usás una sección, `tab:Toggle{...}`, `tab:Slider{...}`, etc. crean la sección por defecto.

## Notificaciones

```lua
Spectre:Notify{ Title = "Listo", Text = "script cargado", Type = "success", Duration = 4 }
-- Type: "info" | "success" | "warning" | "error"
```

## Flags y config

```lua
print(Spectre.Flags.aimbot)
win:SaveConfig("mi_config")     -- escribe Spectre/mi_config.json
win:LoadConfig("mi_config")
Spectre:Unload()                -- cierra todo
```

## Tema

```lua
Spectre.Theme.Background = Color3.fromRGB(0, 0, 0)
Spectre:SetAccent(Color3.fromRGB(80, 200, 255))
```

Cambiar `Theme.Background` antes de `CreateWindow` aplica el nuevo fondo a las ventanas siguientes. `SetAccent` actualiza en caliente todo lo que ya está construido.

## Móvil

`Spectre.Touch` indica si se detectó una pantalla táctil. En móvil la ventana arranca más chica, los controles son más altos, el botón flotante más grande y todo se arrastra con el dedo.

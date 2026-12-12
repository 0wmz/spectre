# Suture

Librería de interfaz de un solo archivo para scripts de Roblox (executor).
Tema negro OLED, cabecera con degradado, navegación animada, PC + móvil, botón flotante para volver a abrir la ventana y una placa abajo con el nombre del juego.

```
Suture.lua        la librería completa (loadstring)
loader.lua         plantilla lista para pegar en tu script
examples/demo.lua  ejemplo con todos los controles
```

## Cargar

```lua
local Suture = loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/suture/main/Suture.lua"))()
```

Espejo si raw.githubusercontent está bloqueado:

```lua
local Suture = loadstring(game:HttpGet("https://cdn.jsdelivr.net/gh/0wmz/suture@main/Suture.lua"))()
```

## Empezar

```lua
local win = Suture:CreateWindow({
    Title    = "Suture Hub",
    Subtitle = "v1.0",
    GameName = "Blox Fruits",   -- placa del footer
})

local tab = win:Tab("Combat", "sword")
local sec = tab:Section("Aim", "Left")     -- "Left" o "Right"
local sec2 = tab:Section("Visuals", "Right")

sec:Toggle({ Name = "Aimbot", Flag = "aimbot", Default = false, Callback = function(v) print(v) end })
```

La ventana se arrastra desde la barra superior. `RightShift` la oculta/muestra.
Al ocultarla aparece el botón flotante, que se puede arrastrar y reabre la UI.

## Responsive dashboard

Use a dedicated tab for cards. The second argument sets the preferred height in pixels and the third sets the minimum. The dashboard scrolls when the cards cannot fit.

```lua
local home = win:Tab("Home", "house")
local card = home:Dashboard()
local profile = card("Profile", 142, 122)
local stats = card("Stats", 234, 200)
-- Parent your labels and images to profile or stats.
```

The X button asks for confirmation automatically. Use `win:ConfirmClose()` to show the same dialog from another button. Use `win:Hide()` to minimize or `win:Close()` to close directly.

## Probar

En el executor, una línea:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/suture/main/test/selftest.lua"))()
```

Corre 15 checks (controles, flags, iconos, minimizar, cerrar), imprime `PASS/FAIL` en la consola y deja abierta la ventana demo con el muro de iconos.

Solo el demo, sin checks:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/0wmz/suture/main/examples/demo.lua"))()
```

## Ventana

| Método | Qué hace |
|---|---|
| `win:Tab(nombre, icono)` | crea una pestaña, devuelve el tab |
| `win:SelectTab(tab o índice)` | cambia de pestaña |
| `win:Show()` / `win:Hide()` / `win:Toggle(estado)` | visibilidad con animación; al ocultar queda el botón flotante |
| `win:Minimize(estado)` | colapsa a la burbuja (igual que ocultar) |
| `win:Close()` | cierra de verdad: anima y destruye la UI completa |
| `win:SetGameName(texto)` | cambia la placa del juego (sin argumento usa el nombre del place) |
| `win:SetAccent(color)` | color de acento de toda la UI |
| `win:SetToggleKey(Enum.KeyCode.X)` | tecla para ocultar/mostrar |
| `win:SetOpenButton(bool)` | activa o desactiva el botón flotante |
| `win:SaveConfig(nombre)` / `win:LoadConfig(nombre)` | guarda y carga flags |
| `win:SetAutosave(bool, nombre)` | guardado automático |
| `win:Destroy()` | destruye la ventana |

Opciones de `CreateWindow`: `Title`, `Subtitle`, `GameName`, `Size` (`UDim2`), `ConfigName`, `Autosave`, `Keybind`, `GuiName`.

## Controles

Todos van dentro de una sección. `Flag` guarda el valor en `Suture.Flags[flag]`.

```lua
sec:Toggle{ Name = "ESP", Flag = "esp", Default = true, Callback = fn }
sec:Button{ Name = "Ejecutar", Callback = fn }
sec:Slider{ Name = "FOV", Flag = "fov", Min = 10, Max = 360, Default = 90, Step = 1, Suffix = "°", Decimals = 0, Callback = fn }
sec:Input{ Name = "Webhook", Flag = "hook", Default = "", Callback = fn }
sec:Dropdown{ Name = "Modo", Flag = "mode", Options = {"A","B"}, Default = "A", Callback = fn }
sec:Dropdown{ Name = "Partes", Flag = "parts", Multi = true, Options = {...}, Default = {"Head"} }
sec:Keybind{ Name = "Tecla", Flag = "key", Default = Enum.KeyCode.RightShift, Callback = fn }
sec:Colorpicker{ Name = "Color", Flag = "color", Default = Color3.fromRGB(255, 64, 96), Callback = fn }
sec:Label{ Text = "Versión", Value = Suture.Version }
sec:Paragraph{ Title = "Info", Text = "texto largo..." }
sec:Divider()
sec:Space(8)
```

Los controles devuelven un handle con `:Get()`, `:Set(valor)` y `:Destroy()`.

Atajo: si solo usás una sección, `tab:Toggle{...}`, `tab:Slider{...}`, etc. crean la sección por defecto.

## Iconos

Set Lucide adentro, sin descargas (assets de Roblox). Las pestañas y secciones eligen icono por nombre:

```lua
win:Tab("Combat")            -- busca "combat" -> swords
win:Tab("Visuals", "eye")    -- explícito
tab:Section("Aim", "Left")   -- crosshair por alias
```

Alias incluidos: combat, aim, visual(s), esp, misc, main, player(s), weapon(s), movement, teleport, farm, config, about, credits, rage, exploit, script, skin, shop, money, inventory, protection, speed, tools, world, sound, keybinds, colors, logs, stats, profile.

Controles con `Icon`:

```lua
sec:Toggle{ Name = "ESP", Flag = "esp", Icon = "eye" }
sec:Button{ Name = "Ejecutar", Icon = "chevron-right", Callback = fn }
```

`Suture:GetIcon("crosshair")` devuelve el `rbxassetid://...`; acepta también un asset propio (`"rbxassetid://123"`). Si el nombre no existe, la pestaña usa el texto que le pasaste como glifo.

## Cerrar y minimizar

- `–` (minimizar) y la tecla `RightShift`: la ventana se desvanece y queda el botón flotante, que se arrastra y la reabre.
- `x` (cerrar): cierra de verdad, anima la salida y destruye la UI (también desconecta la tecla).

## Notificaciones

```lua
Suture:Notify{ Title = "Listo", Text = "script cargado", Type = "success", Duration = 4 }
-- Type: "info" | "success" | "warning" | "error"
```

## Flags y config

```lua
print(Suture.Flags.aimbot)
win:SaveConfig("mi_config")     -- escribe Suture/mi_config.json
win:LoadConfig("mi_config")
Suture:Unload()                -- cierra todo
```

## Tema

```lua
Suture.Theme.Background = Color3.fromRGB(0, 0, 0)
Suture:SetAccent(Color3.fromRGB(80, 200, 255))
```

Cambiar `Theme.Background` antes de `CreateWindow` aplica el nuevo fondo a las ventanas siguientes. `SetAccent` actualiza en caliente todo lo que ya está construido.

## Móvil

`Suture.Touch` indica si se detectó una pantalla táctil. En móvil la ventana arranca más chica, los controles son más altos, el botón flotante más grande y todo se arrastra con el dedo.

En pantallas de menos de 700 píxeles, las pestañas forman una barra horizontal desplazable y las secciones se leen en una sola columna. Al girar el dispositivo, recuperan el lado configurado si hay espacio.

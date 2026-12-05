# Fx Library 1.1

Biblioteca de GUI em Luau para Roblox, estilo Luxury Minimalism, com suporte a PC e celular e icones Lucide.

## Carregar

```lua
local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibrary/main/Source.lua"))()
```

O repositorio precisa estar publico para o link raw funcionar. O Source.lua baixa as 8 partes da pasta parts e junta tudo.

## Janela

```lua
local Window = Fx:CreateWindow({Title = "Fx Hub", Subtitle = "Luxury", Icon = "gem", Size = Vector2.new(660, 440), ToggleKey = Enum.KeyCode.RightShift, Accent = Color3.fromRGB(201, 168, 106), ConfigFolder = "FxHub"})
local Tab = Window:AddTab({Title = "Principal", Icon = "house", Group = "Geral", Badge = "Novo"})
Window:AddSettingsTab()
```

Metodos da janela: SelectTab, SetSearch, SetSidebar, SetFullscreen, Toggle, SetTitle, SetToggleKey, Destroy.

## Componentes

AddSection, AddDivider, AddLabel, AddParagraph, AddButton, AddToggle, AddSlider, AddProgress, AddInput, AddTextArea, AddKeybind (Mode Press, Hold ou Toggle), AddColorPicker, AddDropdown (Multi, Search), AddList, AddImage, AddGroup (cartao recolhivel).

Todo componente aceita Title, Description, Tooltip, Badge, Flag e Callback. Toggles aceitam sub-widgets: `toggle:AddKeybind{}` e `toggle:AddColorPicker{}`.

## Biblioteca

- Temas: Champagne, Obsidian, Platinum, RoseGold, Emerald, Light via `Fx:SetTheme(nome)` e `Fx:SetAccent(cor)`
- Notificacoes: `Fx:Notify{Title, Content, Type = Success, Error, Warning ou Info, Duration}` e `Fx:SetNotifyCorner`
- Dialogo: `Fx:Dialog{Title, Content, Confirm, Cancel, Callback}`
- HUD: `Fx:Overlay{Title, Fps, Ping}`
- Configuracoes: SaveConfig, LoadConfig, DeleteConfig, ListConfigs, ExportConfig, ImportConfig, SetAutoload
- `Fx:OnChange(function(flag, value) end)` e `Fx:Unload()`

## Mobile

Alvos de toque maiores, botao flutuante arrastavel para abrir e fechar, modo tela cheia e layout de coluna unica em telas estreitas.

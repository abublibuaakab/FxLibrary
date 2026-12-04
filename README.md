# Fx Library

Biblioteca de GUI para Roblox em Luau, no estilo **Luxury Minimalism**: fundo grafite, linhas finas, detalhes em dourado champagne e animações suaves. Funciona em **PC e celular**.

## Recursos

- Janela arrastável e redimensionável, com abas na lateral e ícones do [Lucide](https://lucide.dev/icons/)
- Layout compacto automático em telas pequenas e botão flutuante para abrir e fechar no celular
- Componentes: seção, label, parágrafo, botão, toggle, slider, dropdown (simples e múltiplo), input, keybind e seletor de cor
- Notificações
- Temas configuráveis e cor de destaque alterável em tempo real
- Salvar e carregar configs (JSON) por flags
- Aba de ajustes pronta (`Window:AddSettingsTab()`)

## Uso

```lua
local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibrary/main/Source.lua"))()

local Window = Fx:CreateWindow({
	Title = "Fx Hub",
	Subtitle = "Luxury Minimalism",
	Icon = "gem",
})

local Tab = Window:AddTab({Title = "Principal", Icon = "house"})

Tab:AddToggle({
	Title = "Modo automatico",
	Flag = "AutoMode",
	Callback = function(value)
		print(value)
	end,
})
```

O arquivo `Example.lua` mostra todos os componentes.

> Para o `loadstring` com a URL raw funcionar, o repositório precisa estar **público**.

## Opções da janela

| Opção | Padrão | Descrição |
| --- | --- | --- |
| `Title` | `"Fx Library"` | Título |
| `Subtitle` | vazio | Texto secundário ao lado do título |
| `Icon` | `"gem"` | Ícone Lucide da marca |
| `Size` | `Vector2.new(640, 420)` | Tamanho inicial (ajustado à tela) |
| `MinSize` | automático | Tamanho mínimo ao redimensionar |
| `Resizable` | `true` | Alça de redimensionar |
| `ToggleKey` | `RightShift` | Tecla para abrir e fechar |
| `ToggleButton` | `true` no celular | Botão flutuante arrastável |
| `Accent` | dourado | Cor de destaque |
| `Theme` | nenhum | Tabela com `Background`, `Surface`, `Raised`, `Hover`, `Border`, `Accent`, `Text`, `Muted`, `Danger` |
| `ConfigFolder` | `"FxLibrary"` | Pasta das configs |
| `SidebarWidth` | automático | Largura da lateral |

## Componentes

Todos recebem uma tabela de opções. `Flag` registra o valor em `Fx.Flags` e na config salva. `Persist = false` tira o item da config.

| Método | Opções principais |
| --- | --- |
| `Tab:AddSection(title)` | |
| `Tab:AddLabel(text)` | |
| `Tab:AddParagraph` | `Title`, `Content` |
| `Tab:AddButton` | `Title`, `Description`, `Icon`, `Callback` |
| `Tab:AddToggle` | `Title`, `Description`, `Default`, `Flag`, `Callback` |
| `Tab:AddSlider` | `Title`, `Min`, `Max`, `Default`, `Step`, `Suffix`, `Flag`, `Callback` |
| `Tab:AddDropdown` | `Title`, `Values`, `Default`, `Multi`, `Flag`, `Callback` |
| `Tab:AddInput` | `Title`, `Placeholder`, `Default`, `Numeric`, `Finished`, `Flag`, `Callback` |
| `Tab:AddKeybind` | `Title`, `Default`, `Flag`, `Callback`, `Changed` |
| `Tab:AddColorPicker` | `Title`, `Default`, `Flag`, `Callback` |

Os elementos com `Flag` retornam um objeto com `:Set(valor)` e `:Get()`. Dropdowns também têm `:SetValues(lista)`.

## API da biblioteca

- `Fx:Notify({Title, Content, Icon, Duration})`
- `Fx:SetTheme({Accent = ..., Background = ...})`
- `Fx:SetAccent(color)`
- `Fx:SaveConfig(name)`, `Fx:LoadConfig(name)`, `Fx:ListConfigs()`
- `Fx:Unload()`
- `Window:Toggle(state)`, `Window:SelectTab(tab)`, `Window:SetTitle(text)`, `Window:SetToggleKey(key)`, `Window:AddSettingsTab()`

## Ícones

Os ícones vêm do Lucide pelo pacote [lucide-roblox-direct](https://github.com/deividcomsono/lucide-roblox-direct), carregado automaticamente. Use o nome do ícone como aparece no site, por exemplo `"house"`, `"user"`, `"settings"`, `"eye"`. Também aceita um `rbxassetid://` no lugar do nome.

## Créditos

Ícones: [Lucide](https://lucide.dev) (licença ISC).

local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibrary/main/Source.lua"))()

local Window = Fx:CreateWindow({
	Title = "Fx Hub",
	Subtitle = "Luxury Minimalism",
	Icon = "gem",
	Size = Vector2.new(640, 420),
	ToggleKey = Enum.KeyCode.RightShift,
	Accent = Color3.fromRGB(201, 168, 106),
	ConfigFolder = "FxHub",
})

local Main = Window:AddTab({Title = "Principal", Icon = "house"})
local Player = Window:AddTab({Title = "Jogador", Icon = "user"})
local Visual = Window:AddTab({Title = "Visual", Icon = "eye"})

Main:AddSection("Geral")

Main:AddParagraph({
	Title = "Bem-vindo",
	Content = "Interface minimalista com suporte a PC e celular.",
})

Main:AddButton({
	Title = "Notificar",
	Description = "Mostra uma notificacao de teste",
	Icon = "bell",
	Callback = function()
		Fx:Notify({Title = "Fx Hub", Content = "Tudo funcionando", Icon = "check", Duration = 4})
	end,
})

Main:AddToggle({
	Title = "Modo automatico",
	Description = "Liga ou desliga a rotina principal",
	Default = false,
	Flag = "AutoMode",
	Callback = function(value)
		print("AutoMode", value)
	end,
})

Player:AddSection("Movimento")

Player:AddSlider({
	Title = "Velocidade",
	Min = 16,
	Max = 120,
	Default = 16,
	Step = 1,
	Suffix = " st/s",
	Flag = "WalkSpeed",
	Callback = function(value)
		local character = game.Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end,
})

Player:AddDropdown({
	Title = "Modo de salto",
	Values = {"Normal", "Alto", "Flutuante"},
	Default = "Normal",
	Flag = "JumpMode",
	Callback = function(value)
		print("JumpMode", value)
	end,
})

Player:AddKeybind({
	Title = "Atalho de acao",
	Default = Enum.KeyCode.E,
	Flag = "ActionKey",
	Callback = function()
		print("Atalho pressionado")
	end,
})

Visual:AddSection("Aparencia")

Visual:AddColorPicker({
	Title = "Cor do destaque",
	Default = Color3.fromRGB(201, 168, 106),
	Flag = "Highlight",
	Callback = function(color)
		print(color)
	end,
})

Visual:AddInput({
	Title = "Texto personalizado",
	Placeholder = "Digite aqui",
	Flag = "CustomText",
	Callback = function(value)
		print(value)
	end,
})

Window:AddSettingsTab()

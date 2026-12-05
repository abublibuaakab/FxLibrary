	local function applySearch(tab, query)
		query = string.lower(query)
		local matches = 0
		local hits = {}
		for index, item in ipairs(tab.Items) do
			local show = query == "" or string.find(item.Title, query, 1, true) ~= nil
			item.Frame.Visible = show
			if show then
				matches = matches + 1
				if item.Group then
					hits[item.Group] = true
				end
			end
		end
		for index, group in ipairs(tab.Groups) do
			group.Visible = query == "" or hits[group] == true
		end
		for index, filler in ipairs(tab.Fillers) do
			filler.Visible = query == ""
		end
		return matches
	end
	local function runSearch()
		local query = window.Query
		local counts = {}
		for index, tab in ipairs(window.Tabs) do
			local matches = applySearch(tab, query)
			counts[tab] = matches
			local dim = query ~= "" and matches == 0
			tween(tab.Symbol, {ImageTransparency = dim and 0.65 or 0}, 0.15)
			if state.SidebarOpen then
				tween(tab.Label, {TextTransparency = dim and 0.65 or 0}, 0.15)
			end
		end
		if query ~= "" and window.Active and counts[window.Active] == 0 then
			for index, tab in ipairs(window.Tabs) do
				if counts[tab] > 0 then
					window:SelectTab(tab)
					break
				end
			end
		end
	end
	connect(searchBox:GetPropertyChangedSignal("Text"), function()
		window.Query = searchBox.Text
		runSearch()
	end)
	connect(searchBox.Focused, function()
		tween(searchLine, {Color = Theme.Accent}, 0.15)
	end)
	connect(searchBox.FocusLost, function()
		tween(searchLine, {Color = Theme.Border}, 0.15)
	end)
	function window:SetSearch(open)
		window.Searching = open
		local height = open and 50 or 0
		tween(searchHolder, {Size = UDim2.new(1, 0, 0, height)}, 0.25)
		tween(pages, {Position = UDim2.fromOffset(0, height), Size = UDim2.new(1, 0, 1, -height)}, 0.25)
		if open then
			task.delay(0.15, function()
				if window.Searching then
					searchBox:CaptureFocus()
				end
			end)
		else
			searchBox.Text = ""
			window.Query = ""
			runSearch()
		end
	end
	function window:SetSidebar(open)
		state.SidebarOpen = open
		applySidebar(true)
	end
	function window:SetFullscreen(on)
		if on == state.Fullscreen then
			return
		end
		closePopup()
		state.Fullscreen = on
		applyIcon(fullscreenSymbol, on and "minimize-2" or "maximize")
		local current = viewport()
		if on then
			state.Saved = root.Position
			tween(root, {
				Size = UDim2.fromOffset(current.X - 16, current.Y - 16),
				Position = UDim2.fromScale(0.5, 0.5),
			}, 0.3)
		else
			tween(root, {
				Size = UDim2.fromOffset(state.Width, state.Height),
				Position = state.Saved or UDim2.fromScale(0.5, 0.5),
			}, 0.3)
		end
		if window.Grip then
			window.Grip.Visible = not on
		end
	end
	function window:Toggle(shown)
		if shown == nil then
			shown = not window.Visible
		end
		window.Visible = shown
		closePopup()
		hideTip()
		if shown then
			holder.Visible = true
			scale.Scale = 0.94
			tween(scale, {Scale = 1}, 0.3, Enum.EasingStyle.Back)
		else
			tween(scale, {Scale = 0.94}, 0.18)
			task.delay(0.18, function()
				if not window.Visible then
					holder.Visible = false
				end
			end)
		end
	end
	function window:SetTitle(value)
		titleLabel.Text = value
	end
	function window:SetToggleKey(key)
		if typeof(key) == "EnumItem" then
			window.ToggleKey = key
		end
	end
	function window:Destroy()
		Library:Unload()
	end
	connect(UserInputService.InputBegan, function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() or capture.Active then
			return
		end
		if input.KeyCode == window.ToggleKey then
			window:Toggle()
		end
	end)
	local camera = workspace.CurrentCamera
	if camera then
		connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
			local limit = viewport()
			if state.Fullscreen then
				root.Size = UDim2.fromOffset(limit.X - 16, limit.Y - 16)
			else
				state.Width = math.min(state.Width, limit.X - 12)
				state.Height = math.min(state.Height, limit.Y - 12)
				root.Size = UDim2.fromOffset(state.Width, state.Height)
			end
		end)
	end
	if options.Resizable ~= false then
		local minimum = options.MinSize or Vector2.new(compact and 320 or 480, 300)
		local grip = create("TextButton", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(touch and 34 or 26, touch and 34 or 26),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 8,
			Parent = main,
		})
		local gripIcon = icon(grip, "grip", 12, "Muted")
		gripIcon.AnchorPoint = Vector2.new(1, 1)
		gripIcon.Position = UDim2.new(1, -6, 1, -6)
		gripIcon.ZIndex = 8
		window.Grip = grip
		connect(grip.InputBegan, function(input)
			if pressed(input) and not state.Fullscreen then
				closePopup()
				local origin = input.Position
				local startWidth = state.Width
				local startHeight = state.Height
				local startPosition = root.Position
				drag(input, function(position)
					local limit = viewport()
					local delta = position - origin
					local newWidth = math.clamp(startWidth + delta.X, minimum.X, limit.X - 12)
					local newHeight = math.clamp(startHeight + delta.Y, minimum.Y, limit.Y - 12)
					state.Width = newWidth
					state.Height = newHeight
					root.Size = UDim2.fromOffset(newWidth, newHeight)
					root.Position = UDim2.new(
						startPosition.X.Scale,
						startPosition.X.Offset + (newWidth - startWidth) / 2,
						startPosition.Y.Scale,
						startPosition.Y.Offset + (newHeight - startHeight) / 2
					)
				end)
			end
		end)
	end
	if options.ToggleButton == true or (options.ToggleButton == nil and touch) then
		local launcher = create("TextButton", {
			Name = "Launcher",
			Position = UDim2.fromOffset(16, topInset() + 60),
			Size = UDim2.fromOffset(48, 48),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = gui,
		})
		bind(launcher, "BackgroundColor3", "Background")
		round(launcher, 24)
		stroke(launcher, "Accent", 0.3)
		local launcherIcon = icon(launcher, options.Icon or "gem", 20, "Accent")
		launcherIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		launcherIcon.Position = UDim2.fromScale(0.5, 0.5)
		launcherIcon.ZIndex = 21
		connect(launcher.InputBegan, function(input)
			if pressed(input) then
				local last = input.Position
				local travelled = 0
				drag(input, function(position)
					local delta = position - last
					last = position
					travelled = travelled + delta.Magnitude
					if travelled > 6 then
						launcher.Position = UDim2.new(
							launcher.Position.X.Scale,
							launcher.Position.X.Offset + delta.X,
							launcher.Position.Y.Scale,
							launcher.Position.Y.Offset + delta.Y
						)
					end
				end, function()
					if travelled <= 6 then
						window:Toggle()
					end
				end)
			end
		end)
	end
	function window:AddSettingsTab(settingsOptions)
		settingsOptions = settingsOptions or {}
		local tab = window:AddTab({
			Title = settingsOptions.Title or "Ajustes",
			Icon = settingsOptions.Icon or "settings",
			Group = settingsOptions.Group,
			Description = "Aparencia, atalhos e configuracoes salvas",
		})
		local look = tab:AddGroup({Title = "Aparencia", Icon = "palette"})
		local accentPicker = nil
		look:AddDropdown({
			Title = "Tema",
			Values = Library.ThemeNames,
			Default = Library.ThemeName,
			Search = false,
			Flag = "FxTheme",
			Callback = function(value)
				Library:SetTheme(value)
				if accentPicker then
					accentPicker:Set(Theme.Accent, true)
				end
			end,
		})
		accentPicker = look:AddColorPicker({
			Title = "Cor de destaque",
			Default = Theme.Accent,
			Flag = "FxAccent",
			Callback = function(color)
				Library:SetAccent(color)
			end,
		})
		look:AddToggle({
			Title = "Tela cheia",
			Default = false,
			Persist = false,
			Callback = function(value)
				window:SetFullscreen(value)
			end,
		})
		local hud = nil
		look:AddToggle({
			Title = "FPS e ping na tela",
			Default = false,
			Flag = "FxHud",
			Callback = function(value)
				if value then
					hud = hud or Library:Overlay({Title = options.Title or "Fx Library", Icon = options.Icon})
					hud:SetVisible(true)
				elseif hud then
					hud:SetVisible(false)
				end
			end,
		})
		look:AddDropdown({
			Title = "Posicao dos avisos",
			Values = {"TopRight", "TopLeft", "BottomRight", "BottomLeft"},
			Default = Library.NotifyCorner,
			Search = false,
			Flag = "FxNotifyCorner",
			Callback = function(value)
				Library:SetNotifyCorner(value)
				Library:Notify({Title = "Avisos", Content = "Nova posicao aplicada", Type = "Info", Duration = 3})
			end,
		})
		local controlsGroup = tab:AddGroup({Title = "Atalhos", Icon = "keyboard"})
		if not touch then
			controlsGroup:AddKeybind({
				Title = "Abrir e fechar a janela",
				Default = window.ToggleKey,
				Flag = "FxToggleKey",
				Changed = function(key)
					if key then
						window:SetToggleKey(key)
					end
				end,
			})
		end
		controlsGroup:AddButton({
			Title = "Buscar opcoes",
			Description = "Abre a barra de busca no topo",
			Icon = "search",
			Callback = function()
				window:SetSearch(true)
			end,
		})
		controlsGroup:AddButton({
			Title = "Testar aviso",
			Icon = "bell",
			Callback = function()
				Library:Notify({Title = "Fx Library", Content = "Aviso de teste.", Type = "Success", Duration = 3})
			end,
		})
		local configs = tab:AddGroup({Title = "Configuracoes", Icon = "save"})
		local nameInput = configs:AddInput({
			Title = "Nome da config",
			Placeholder = "padrao",
			Default = "padrao",
			Persist = false,
		})
		local listing = configs:AddDropdown({
			Title = "Configs salvas",
			Values = Library:ListConfigs(),
			Persist = false,
			Callback = function(value)
				if value then
					nameInput:Set(value, true)
				end
			end,
		})
		local function report(ok, failure, success)
			Library:Notify({
				Title = ok and success or "Falhou",
				Content = ok and nameInput:Get() or tostring(failure),
				Type = ok and "Success" or "Error",
				Duration = 3,
			})
		end
		configs:AddButton({
			Title = "Salvar config",
			Icon = "save",
			Callback = function()
				local ok, failure = Library:SaveConfig(nameInput:Get())
				listing:SetValues(Library:ListConfigs(), true)
				report(ok, failure, "Config salva")
			end,
		})
		configs:AddButton({
			Title = "Carregar config",
			Icon = "download",
			Callback = function()
				local ok, failure = Library:LoadConfig(nameInput:Get())
				report(ok, failure, "Config carregada")
			end,
		})
		configs:AddButton({
			Title = "Apagar config",
			Icon = "trash",
			Callback = function()
				Library:Dialog({
					Title = "Apagar config",
					Content = "A config " .. nameInput:Get() .. " sera removida.",
					Confirm = "Apagar",
					Icon = "trash",
					Callback = function(result)
						if result then
							local ok, failure = Library:DeleteConfig(nameInput:Get())
							listing:SetValues(Library:ListConfigs(), true)
							report(ok, failure, "Config apagada")
						end
					end,
				})
			end,
		})
		configs:AddToggle({
			Title = "Carregar automaticamente",
			Description = "Aplica a config acima ao abrir o script",
			Default = Library:GetAutoload() ~= nil,
			Persist = false,
			Callback = function(value)
				Library:SetAutoload(value and nameInput:Get() or nil)
			end,
		})
		configs:AddButton({
			Title = "Copiar config",
			Description = "Copia o texto da config atual",
			Icon = "copy",
			Callback = function()
				local copy = setclipboard or toclipboard
				if copy then
					copy(Library:ExportConfig())
					Library:Notify({Title = "Copiado", Content = "Config na area de transferencia", Type = "Success", Duration = 3})
				else
					Library:Notify({Title = "Falhou", Content = "Executor sem suporte a copiar", Type = "Error", Duration = 3})
				end
			end,
		})
		local importInput = configs:AddInput({
			Title = "Colar config",
			Placeholder = "Cole o texto aqui",
			Persist = false,
		})
		configs:AddButton({
			Title = "Aplicar texto colado",
			Icon = "clipboard-check",
			Callback = function()
				local ok, failure = Library:ImportConfig(importInput:Get())
				Library:Notify({
					Title = ok and "Config aplicada" or "Falhou",
					Content = ok and "Valores atualizados" or tostring(failure),
					Type = ok and "Success" or "Error",
					Duration = 3,
				})
			end,
		})
		local session = tab:AddGroup({Title = "Sessao", Icon = "power"})
		session:AddButton({
			Title = "Descarregar interface",
			Description = "Remove a janela e desconecta todos os eventos",
			Icon = "power",
			Callback = function()
				Library:Dialog({
					Title = "Descarregar interface",
					Content = "A janela sera fechada e as opcoes nao salvas serao perdidas.",
					Confirm = "Descarregar",
					Icon = "power",
					Callback = function(result)
						if result then
							window:Destroy()
						end
					end,
				})
			end,
		})
		task.defer(function()
			if Library:GetAutoload() then
				Library:AutoloadConfig()
			end
		end)
		return tab
	end
	if options.Splash ~= false then
		local duration = options.SplashTime or 0.9
		local splash = create("CanvasGroup", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 60,
			Parent = main,
		})
		bind(splash, "BackgroundColor3", "Background")
		round(splash, 12)
		local mark = icon(splash, options.Icon or "gem", 30, "Accent")
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.new(0.5, 0, 0.5, -22)
		mark.ZIndex = 61
		local splashTitle = text({
			Weight = Enum.FontWeight.Bold,
			TextSize = 15,
			Text = options.Title or "Fx Library",
			TextXAlignment = Enum.TextXAlignment.Center,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 14),
			Size = UDim2.new(1, 0, 0, 20),
			ZIndex = 61,
			Parent = splash,
		})
		bind(splashTitle, "TextColor3", "Text")
		local splashTrack = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 44),
			Size = UDim2.fromOffset(88, 2),
			BorderSizePixel = 0,
			ZIndex = 61,
			Parent = splash,
		})
		bind(splashTrack, "BackgroundColor3", "Border")
		round(splashTrack, 1)
		local splashFill = create("Frame", {
			Size = UDim2.fromScale(0, 1),
			BorderSizePixel = 0,
			ZIndex = 62,
			Parent = splashTrack,
		})
		bind(splashFill, "BackgroundColor3", "Accent")
		round(splashFill, 1)
		task.spawn(function()
			tween(splashFill, {Size = UDim2.fromScale(1, 1)}, duration, Enum.EasingStyle.Quad)
			task.wait(duration + 0.1)
			tween(splash, {GroupTransparency = 1}, 0.4)
			task.wait(0.45)
			splash:Destroy()
		end)
	end
	applySidebar(false)
	window:Toggle(true)
	table.insert(Library.Windows, window)
	return window
end

return Library

function Library:CreateWindow(options)
	options = options or {}
	if options.Theme then
		Library:SetTheme(options.Theme)
	end
	if options.Accent then
		Library:SetAccent(options.Accent)
	end
	if options.ConfigFolder then
		Library.Folder = options.ConfigFolder
	end
	local window = {Tabs = {}, Active = nil, Visible = true, Query = ""}
	local touch = Library.Touch
	local area = viewport()
	local requested = options.Size or Vector2.new(660, 440)
	local state = {
		Width = math.min(requested.X, area.X - 24),
		Height = math.min(requested.Y, area.Y - 40),
		Fullscreen = false,
	}
	local compact = state.Width < 560
	local openWidth = options.SidebarWidth or 176
	local closedWidth = 62
	local topHeight = touch and 58 or 54
	local footerHeight = 60
	local tabHeight = touch and 44 or 38
	local buttonSize = touch and 40 or 32
	state.SidebarOpen = not compact
	window.ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	window.State = state
	local gui = create("ScreenGui", {
		Name = options.Name or "FxLibrary",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(gui)
	window.Gui = gui
	local root = create("Frame", {
		Name = "Root",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(state.Width, state.Height),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local holder = create("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = root,
	})
	local scale = create("UIScale", {Scale = 1, Parent = holder})
	for index = 1, 6 do
		local layer = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, index * 2),
			Size = UDim2.new(1, index * 9, 1, index * 9),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.94,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = holder,
		})
		round(layer, 12 + index * 4)
	end
	local main = create("Frame", {
		Name = "Main",
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 1,
		Parent = holder,
	})
	bind(main, "BackgroundColor3", "Background")
	round(main, 12)
	accentStroke(main, 90)
	window.Root = root
	window.Main = main
	local crown = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 4,
		Parent = main,
	})
	local crownGradient = create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = crown,
	})
	themed(function()
		crownGradient.Color = ColorSequence.new(Theme.Accent)
	end)
	local topbar = create("Frame", {
		Size = UDim2.new(1, 0, 0, topHeight),
		BackgroundTransparency = 1,
		Parent = main,
	})
	local topLine = create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = topbar,
	})
	bind(topLine, "BackgroundColor3", "Border")
	local controlCount = 5
	local controlsWidth = controlCount * (buttonSize + 4) + 12
	local brand = create("Frame", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -(controlsWidth + 18), 1, 0),
		BackgroundTransparency = 1,
		Parent = topbar,
	})
	local brandLayout = listLayout(brand, 10, Enum.FillDirection.Horizontal)
	brandLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	local brandIcon = icon(brand, options.Icon or "gem", 18, "Accent")
	brandIcon.LayoutOrder = 1
	local titleLabel = text({
		Weight = Enum.FontWeight.Bold,
		TextSize = 14,
		Text = options.Title or "Fx Library",
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		Parent = brand,
	})
	bind(titleLabel, "TextColor3", "Text")
	if options.Subtitle and options.Subtitle ~= "" and not compact then
		local subtitleLabel = text({
			TextSize = 12,
			Text = options.Subtitle,
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 3,
			Parent = brand,
		})
		bind(subtitleLabel, "TextColor3", "Muted")
	end
	local controls = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0),
		Size = UDim2.fromOffset(controlsWidth - 12, topHeight),
		BackgroundTransparency = 1,
		Parent = topbar,
	})
	local controlsLayout = listLayout(controls, 4, Enum.FillDirection.Horizontal)
	controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	controlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	local function control(name, order, label, callback)
		local button = create("TextButton", {
			Size = UDim2.fromOffset(buttonSize, buttonSize),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			LayoutOrder = order,
			Parent = controls,
		})
		bind(button, "BackgroundColor3", "Hover")
		round(button, 8)
		local symbol = icon(button, name, 16, "Muted")
		symbol.AnchorPoint = Vector2.new(0.5, 0.5)
		symbol.Position = UDim2.fromScale(0.5, 0.5)
		connect(button.MouseEnter, function()
			tween(button, {BackgroundTransparency = 0}, 0.12)
			tween(symbol, {ImageColor3 = Theme.Text}, 0.12)
		end)
		connect(button.MouseLeave, function()
			tween(button, {BackgroundTransparency = 1}, 0.12)
			tween(symbol, {ImageColor3 = Theme.Muted}, 0.12)
		end)
		connect(button.MouseButton1Click, callback)
		attachTip(button, label)
		return button, symbol
	end
	control("search", 1, "Buscar", function()
		window:SetSearch(not window.Searching)
	end)
	control("panel-left", 2, "Barra lateral", function()
		window:SetSidebar(not state.SidebarOpen)
	end)
	local fullscreenButton, fullscreenSymbol = control("maximize", 3, "Tela cheia", function()
		window:SetFullscreen(not state.Fullscreen)
	end)
	control("minus", 4, "Esconder", function()
		window:Toggle(false)
	end)
	control("x", 5, "Fechar", function()
		window:Destroy()
	end)
	connect(topbar.InputBegan, function(input)
		if pressed(input) and not state.Fullscreen then
			closePopup()
			local origin = input.Position
			local start = root.Position
			drag(input, function(position)
				local delta = position - origin
				root.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
			end)
		end
	end)
	local sidebar = create("Frame", {
		Position = UDim2.fromOffset(0, topHeight),
		Size = UDim2.new(0, state.SidebarOpen and openWidth or closedWidth, 1, -topHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = main,
	})
	local sideLine = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = sidebar,
	})
	bind(sideLine, "BackgroundColor3", "Border")
	local tabList = create("ScrollingFrame", {
		Size = UDim2.new(1, -1, 1, -footerHeight),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = sidebar,
	})
	padding(tabList, 10, 12, 10, 8)
	local selection = create("Frame", {
		Size = UDim2.new(1, 0, 0, tabHeight),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 0,
		Parent = tabList,
	})
	bind(selection, "BackgroundColor3", "Raised")
	round(selection, 8)
	local selectionBar = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(2, 16),
		BorderSizePixel = 0,
		Parent = selection,
	})
	bind(selectionBar, "BackgroundColor3", "Accent")
	round(selectionBar, 1)
	local inner = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = tabList,
	})
	listLayout(inner, 4)
	local footer = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, -1, 0, footerHeight),
		BackgroundTransparency = 1,
		Parent = sidebar,
	})
	local footerLine = create("Frame", {
		Size = UDim2.new(1, -20, 0, 1),
		Position = UDim2.fromOffset(10, 0),
		BorderSizePixel = 0,
		Parent = footer,
	})
	bind(footerLine, "BackgroundColor3", "Border")
	local avatar = create("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 1),
		Size = UDim2.fromOffset(34, 34),
		BorderSizePixel = 0,
		Image = "",
		Parent = footer,
	})
	bind(avatar, "BackgroundColor3", "Raised")
	round(avatar, 17)
	stroke(avatar, "Border")
	local sideFade = {}
	local player = Players.LocalPlayer
	local nameLabel = text({
		Weight = Enum.FontWeight.Medium,
		TextSize = 12,
		Text = player and player.DisplayName or "Jogador",
		Position = UDim2.fromOffset(58, 15),
		Size = UDim2.new(1, -66, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = footer,
	})
	bind(nameLabel, "TextColor3", "Text")
	local userLabel = text({
		TextSize = 11,
		Text = player and ("@" .. player.Name) or "",
		Position = UDim2.fromOffset(58, 31),
		Size = UDim2.new(1, -66, 0, 14),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = footer,
	})
	bind(userLabel, "TextColor3", "Muted")
	table.insert(sideFade, {Instance = nameLabel, Property = "TextTransparency", Open = 0})
	table.insert(sideFade, {Instance = userLabel, Property = "TextTransparency", Open = 0})
	if player then
		task.spawn(function()
			local ok, content = pcall(function()
				return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and avatar.Parent then
				avatar.Image = content
			end
		end)
	end
	local content = create("Frame", {
		Position = UDim2.fromOffset(state.SidebarOpen and openWidth or closedWidth, topHeight),
		Size = UDim2.new(1, -(state.SidebarOpen and openWidth or closedWidth), 1, -topHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = main,
	})
	local searchHolder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = content,
	})
	local searchBox = create("TextBox", {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -32, 0, 30),
		ClearTextOnFocus = false,
		PlaceholderText = "Buscar opcoes",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		BorderSizePixel = 0,
		Parent = searchHolder,
	})
	bind(searchBox, "BackgroundColor3", "Surface")
	bind(searchBox, "TextColor3", "Text")
	bind(searchBox, "PlaceholderColor3", "Muted")
	round(searchBox, 8)
	padding(searchBox, 34, 0, 10, 0)
	local searchLine = stroke(searchBox, "Border")
	local searchMark = icon(searchBox, "search", 14, "Muted")
	searchMark.Position = UDim2.new(0, -22, 0.5, -7)
	local pages = create("Frame", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = content,
	})
	local function applySidebar(animate)
		local width = state.SidebarOpen and openWidth or closedWidth
		local duration = animate and 0.28 or 0
		tween(sidebar, {Size = UDim2.new(0, width, 1, -topHeight)}, duration)
		tween(content, {
			Position = UDim2.fromOffset(width, topHeight),
			Size = UDim2.new(1, -width, 1, -topHeight),
		}, duration)
		for index, entry in ipairs(sideFade) do
			local target = state.SidebarOpen and entry.Open or (entry.Closed or 1)
			tween(entry.Instance, {[entry.Property] = target}, animate and 0.2 or 0)
		end
	end
	local function paintTab(tab, active, animate)
		local duration = animate and 0.18 or 0
		tween(tab.Symbol, {ImageColor3 = active and Theme.Accent or Theme.Muted}, duration)
		tween(tab.Label, {TextColor3 = active and Theme.Text or Theme.Muted}, duration)
	end
	local function moveSelection(tab, animate)
		if not tab or not tab.Button.Parent then
			return
		end
		local y = tab.Button.AbsolutePosition.Y - inner.AbsolutePosition.Y
		selection.Visible = true
		selection.Size = UDim2.new(1, 0, 0, tab.Button.AbsoluteSize.Y)
		if animate then
			tween(selection, {Position = UDim2.fromOffset(0, y)}, 0.3)
		else
			selection.Position = UDim2.fromOffset(0, y)
		end
	end
	connect(inner:GetPropertyChangedSignal("AbsoluteSize"), function()
		if window.Active then
			moveSelection(window.Active, false)
		end
	end)
	function window:SelectTab(tab)
		if window.Active == tab then
			return
		end
		closePopup()
		local previous = window.Active
		window.Active = tab
		if previous then
			previous.Canvas.Visible = false
			paintTab(previous, false, true)
		end
		tab.Canvas.Visible = true
		tab.Canvas.GroupTransparency = 1
		tab.Canvas.Position = UDim2.fromOffset(0, 14)
		tween(tab.Canvas, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)}, 0.3)
		paintTab(tab, true, true)
		if inner.AbsoluteSize.Y == 0 then
			task.spawn(function()
				RunService.Heartbeat:Wait()
				moveSelection(tab, false)
			end)
		else
			moveSelection(tab, previous ~= nil)
		end
	end
	local sidebarOrder = 0
	local lastGroup = nil
	function window:AddTab(tabOptions)
		tabOptions = tabOptions or {}
		local tab = {
			Window = window,
			Order = 1,
			Title = tabOptions.Title or "Aba",
			Items = {},
			Fillers = {},
			Groups = {},
		}
		tab.Tab = tab
		for name, method in pairs(tabMethods) do
			tab[name] = method
		end
		if tabOptions.Group and tabOptions.Group ~= lastGroup then
			lastGroup = tabOptions.Group
			sidebarOrder = sidebarOrder + 1
			local header = create("Frame", {
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundTransparency = 1,
				LayoutOrder = sidebarOrder,
				Parent = inner,
			})
			local headerText = text({
				Weight = Enum.FontWeight.Bold,
				TextSize = 10,
				Text = string.upper(tabOptions.Group),
				Position = UDim2.fromOffset(6, 8),
				Size = UDim2.new(1, -12, 0, 14),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = header,
			})
			bind(headerText, "TextColor3", "Muted")
			table.insert(sideFade, {Instance = headerText, Property = "TextTransparency", Open = 0})
			local mini = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(16, 1),
				BorderSizePixel = 0,
				BackgroundTransparency = state.SidebarOpen and 1 or 0,
				Parent = header,
			})
			bind(mini, "BackgroundColor3", "Border")
			table.insert(sideFade, {Instance = mini, Property = "BackgroundTransparency", Open = 1, Closed = 0})
		elseif not tabOptions.Group then
			lastGroup = nil
		end
		sidebarOrder = sidebarOrder + 1
		local button = create("TextButton", {
			Name = tab.Title,
			Size = UDim2.new(1, 0, 0, tabHeight),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			LayoutOrder = sidebarOrder,
			Parent = inner,
		})
		bind(button, "BackgroundColor3", "Hover")
		round(button, 8)
		local symbol = icon(button, tabOptions.Icon, 18, "Muted")
		symbol.AnchorPoint = Vector2.new(0, 0.5)
		symbol.Position = UDim2.new(0, 12, 0.5, 0)
		local label = text({
			Weight = Enum.FontWeight.Medium,
			Text = tab.Title,
			Position = UDim2.fromOffset(42, 0),
			Size = UDim2.new(1, -(tabOptions.Badge and 84 or 50), 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = button,
		})
		table.insert(sideFade, {Instance = label, Property = "TextTransparency", Open = 0})
		if not state.SidebarOpen then
			label.TextTransparency = 1
		end
		if tabOptions.Badge then
			local pill = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(0, 15),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = state.SidebarOpen and 0.86 or 1,
				BorderSizePixel = 0,
				Parent = button,
			})
			bind(pill, "BackgroundColor3", "Accent")
			round(pill, 4)
			padding(pill, 6, 0, 6, 0)
			local pillText = text({
				Weight = Enum.FontWeight.Bold,
				TextSize = 9,
				Text = string.upper(tostring(tabOptions.Badge)),
				Size = UDim2.fromOffset(0, 15),
				AutomaticSize = Enum.AutomaticSize.X,
				TextTransparency = state.SidebarOpen and 0 or 1,
				Parent = pill,
			})
			bind(pillText, "TextColor3", "Accent")
			table.insert(sideFade, {Instance = pill, Property = "BackgroundTransparency", Open = 0.86})
			table.insert(sideFade, {Instance = pillText, Property = "TextTransparency", Open = 0})
		end
		tab.Button = button
		tab.Symbol = symbol
		tab.Label = label
		local canvas = create("CanvasGroup", {
			Name = tab.Title,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			Parent = pages,
		})
		local scroller = create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageTransparency = 0.2,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Parent = canvas,
		})
		bind(scroller, "ScrollBarImageColor3", "Accent")
		padding(scroller, 16, 18, 16, 24)
		listLayout(scroller, 8)
		local hasDescription = tabOptions.Description ~= nil and tabOptions.Description ~= ""
		local header = create("Frame", {
			Size = UDim2.new(1, 0, 0, hasDescription and 66 or 44),
			BackgroundTransparency = 1,
			LayoutOrder = 0,
			Parent = scroller,
		})
		local headerTitle = text({
			Weight = Enum.FontWeight.Bold,
			TextSize = 20,
			Text = tab.Title,
			Size = UDim2.new(1, 0, 0, 26),
			Parent = header,
		})
		bind(headerTitle, "TextColor3", "Text")
		if hasDescription then
			local headerDescription = text({
				TextSize = 12,
				Text = tabOptions.Description,
				Position = UDim2.fromOffset(0, 28),
				Size = UDim2.new(1, 0, 0, 16),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = header,
			})
			bind(headerDescription, "TextColor3", "Muted")
		end
		local headerLine = create("Frame", {
			Position = UDim2.fromOffset(0, hasDescription and 54 or 33),
			Size = UDim2.fromOffset(28, 2),
			BorderSizePixel = 0,
			Parent = header,
		})
		bind(headerLine, "BackgroundColor3", "Accent")
		tab.Canvas = canvas
		tab.Scroller = scroller
		tab.Page = scroller
		themed(function()
			paintTab(tab, window.Active == tab, false)
		end)
		connect(button.MouseEnter, function()
			if window.Active ~= tab then
				tween(button, {BackgroundTransparency = 0.6}, 0.12)
			end
		end)
		connect(button.MouseLeave, function()
			tween(button, {BackgroundTransparency = 1}, 0.12)
		end)
		connect(button.MouseButton1Click, function()
			window:SelectTab(tab)
		end)
		attachTip(button, tab.Title)
		table.insert(window.Tabs, tab)
		if not window.Active then
			window:SelectTab(tab)
		end
		return tab
	end

local fieldHeight = Library.Touch and 34 or 26

local function rowHeight(description)
	local base = Library.Touch and 48 or 44
	if description and description ~= "" then
		return base + 12
	end
	return base
end

local function keyName(key)
	return key and key.Name or "None"
end

local function toKeyCode(value)
	if typeof(value) == "EnumItem" then
		return value
	end
	if type(value) == "string" then
		local ok, key = pcall(function()
			return Enum.KeyCode[value]
		end)
		if ok then
			return key
		end
	end
	return nil
end

local function registerItem(container, frame, title)
	table.insert(container.Tab.Items, {
		Frame = frame,
		Title = string.lower(tostring(title or "")),
		Group = container.GroupFrame,
	})
end

local function registerFiller(container, frame)
	table.insert(container.Tab.Fillers, frame)
end

local function newRow(container, height, title, options)
	options = options or {}
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = container.Order,
		Parent = container.Page,
	})
	container.Order = container.Order + 1
	bind(row, "BackgroundColor3", "Raised")
	round(row, 8)
	stroke(row, "Border")
	attachTip(row, options.Tooltip)
	registerItem(container, row, title)
	return row
end

local function rowText(row, title, description, reserve, height, options)
	local hasDescription = description ~= nil and description ~= ""
	local titleLabel = text({
		Weight = Enum.FontWeight.Medium,
		Text = title,
		Position = hasDescription and UDim2.fromOffset(14, 10) or UDim2.fromOffset(14, math.floor((height - 18) / 2)),
		Size = UDim2.new(1, -(14 + reserve), 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	bind(titleLabel, "TextColor3", "Text")
	local descriptionLabel = nil
	if hasDescription then
		descriptionLabel = text({
			TextSize = 12,
			Text = description,
			Position = UDim2.fromOffset(14, 29),
			Size = UDim2.new(1, -(14 + reserve), 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
		bind(descriptionLabel, "TextColor3", "Muted")
	end
	if options and options.Badge then
		local badge = create("Frame", {
			Size = UDim2.fromOffset(0, 15),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Parent = row,
		})
		bind(badge, "BackgroundColor3", "Accent")
		round(badge, 4)
		padding(badge, 6, 0, 6, 0)
		local badgeText = text({
			Weight = Enum.FontWeight.Bold,
			TextSize = 9,
			Text = string.upper(tostring(options.Badge)),
			Size = UDim2.fromOffset(0, 15),
			AutomaticSize = Enum.AutomaticSize.X,
			Parent = badge,
		})
		bind(badgeText, "TextColor3", "Accent")
		local function place()
			badge.Position = UDim2.fromOffset(14 + titleLabel.TextBounds.X + 8, titleLabel.Position.Y.Offset + 1)
		end
		place()
		connect(titleLabel:GetPropertyChangedSignal("TextBounds"), place)
	end
	return titleLabel, descriptionLabel
end

local function hover(row, target)
	connect(target.MouseEnter, function()
		tween(row, {BackgroundColor3 = Theme.Hover}, 0.15)
	end)
	connect(target.MouseLeave, function()
		tween(row, {BackgroundColor3 = Theme.Raised}, 0.15)
	end)
end

local function rippleOn(target, row)
	connect(target.InputBegan, function(input)
		if pressed(input) then
			ripple(row, input.Position)
		end
	end)
end

local function ensureHolder(tab)
	if tab.Holder and tab.Holder.Parent and tab.HolderEnd == tab.Order then
		return tab.Holder
	end
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = tab.Order,
		Parent = tab.Page,
	})
	tab.Order = tab.Order + 1
	tab.HolderEnd = tab.Order
	local layout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Parent = holder,
	})
	local columns = {}
	for index = 1, 2 do
		local column = create("Frame", {
			Size = UDim2.new(0.5, -6, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = index,
			Parent = holder,
		})
		listLayout(column, 8)
		columns[index] = column
	end
	local single = nil
	local function relayout()
		local narrow = holder.AbsoluteSize.X < 430
		if narrow == single then
			return
		end
		single = narrow
		layout.FillDirection = narrow and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
		for index, column in ipairs(columns) do
			column.Size = narrow and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0)
		end
	end
	connect(holder:GetPropertyChangedSignal("AbsoluteSize"), relayout)
	relayout()
	tab.Holder = holder
	tab.Columns = columns
	tab.GroupCount = 0
	return holder
end

function tabMethods:AddGroup(options)
	options = options or {}
	local tab = self.Tab
	ensureHolder(tab)
	tab.GroupCount = tab.GroupCount + 1
	local column = tab.Columns[((tab.GroupCount - 1) % 2) + 1]
	local frame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		LayoutOrder = tab.GroupCount,
		Parent = column,
	})
	bind(frame, "BackgroundColor3", "Surface")
	round(frame, 10)
	stroke(frame, "Border")
	listLayout(frame, 0)
	local header = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 1,
		Parent = frame,
	})
	local offset = 14
	if options.Icon then
		local mark = icon(header, options.Icon, 16, "Accent")
		mark.AnchorPoint = Vector2.new(0, 0.5)
		mark.Position = UDim2.new(0, 14, 0.5, 0)
		offset = 38
	end
	local title = text({
		Weight = Enum.FontWeight.SemiBold,
		TextSize = 12,
		Text = string.upper(options.Title or "Grupo"),
		Position = UDim2.fromOffset(offset, 0),
		Size = UDim2.new(1, -(offset + 40), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = header,
	})
	bind(title, "TextColor3", "Text")
	local chevron = icon(header, "chevron-down", 16, "Muted")
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -14, 0.5, 0)
	local body = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = frame,
	})
	padding(body, 10, 0, 10, 12)
	listLayout(body, 8)
	local group = {
		Tab = tab,
		Window = tab.Window,
		Scroller = tab.Scroller,
		Page = body,
		Order = 1,
		GroupFrame = frame,
		Collapsed = false,
	}
	for name, method in pairs(tabMethods) do
		group[name] = method
	end
	group.AddGroup = nil
	function group:SetCollapsed(state)
		group.Collapsed = state
		body.Visible = not state
		tween(chevron, {Rotation = state and -90 or 0}, 0.2)
	end
	function group:SetTitle(value)
		title.Text = string.upper(value)
	end
	connect(header.MouseButton1Click, function()
		group:SetCollapsed(not group.Collapsed)
	end)
	if options.Collapsed then
		group:SetCollapsed(true)
	end
	table.insert(tab.Groups, frame)
	return group
end

function tabMethods:AddSection(title)
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = self.Order,
		Parent = self.Page,
	})
	self.Order = self.Order + 1
	registerFiller(self, holder)
	local label = text({
		Weight = Enum.FontWeight.Bold,
		TextSize = 11,
		Text = string.upper(title or "Secao"),
		Position = UDim2.fromOffset(2, 9),
		Size = UDim2.new(1, -4, 0, 14),
		Parent = holder,
	})
	bind(label, "TextColor3", "Accent")
	local line = create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = holder,
	})
	bind(line, "BackgroundColor3", "Border")
	return {
		SetText = function(self2, value)
			label.Text = string.upper(value)
		end,
	}
end

function tabMethods:AddDivider()
	local line = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		LayoutOrder = self.Order,
		Parent = self.Page,
	})
	self.Order = self.Order + 1
	registerFiller(self, line)
	bind(line, "BackgroundColor3", "Border")
end

function tabMethods:AddLabel(content)
	local label = text({
		TextSize = 12,
		Text = content or "",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = self.Order,
		Parent = self.Page,
	})
	self.Order = self.Order + 1
	registerFiller(self, label)
	bind(label, "TextColor3", "Muted")
	return {
		SetText = function(self2, value)
			label.Text = value
		end,
	}
end

function tabMethods:AddParagraph(options)
	options = options or {}
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		LayoutOrder = self.Order,
		Parent = self.Page,
	})
	self.Order = self.Order + 1
	registerFiller(self, row)
	bind(row, "BackgroundColor3", "Raised")
	round(row, 8)
	stroke(row, "Border")
	padding(row, 14, 12, 14, 13)
	listLayout(row, 5)
	local heading = text({
		Weight = Enum.FontWeight.Medium,
		Text = options.Title or "",
		Size = UDim2.new(1, 0, 0, 18),
		LayoutOrder = 1,
		Parent = row,
	})
	bind(heading, "TextColor3", "Text")
	local body = text({
		TextSize = 12,
		Text = options.Content or "",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 2,
		Parent = row,
	})
	bind(body, "TextColor3", "Muted")
	return {
		SetTitle = function(self2, value)
			heading.Text = value
		end,
		SetContent = function(self2, value)
			body.Text = value
		end,
	}
end

function tabMethods:AddButton(options)
	options = options or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	local titleLabel, descriptionLabel = rowText(row, options.Title or "Botao", options.Description, 44, height, options)
	local symbol = icon(row, options.Icon or "chevron-right", 16, "Muted")
	symbol.AnchorPoint = Vector2.new(1, 0.5)
	symbol.Position = UDim2.new(1, -14, 0.5, 0)
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Parent = row,
	})
	hover(row, hit)
	rippleOn(hit, row)
	connect(hit.MouseButton1Click, function()
		tween(symbol, {ImageColor3 = Theme.Accent}, 0.1)
		task.delay(0.2, function()
			tween(symbol, {ImageColor3 = Theme.Muted}, 0.3)
		end)
		fire(options.Callback)
	end)
	return {
		SetTitle = function(self2, value)
			titleLabel.Text = value
		end,
		SetDescription = function(self2, value)
			if descriptionLabel then
				descriptionLabel.Text = value
			end
		end,
		Row = row,
	}
end

function tabMethods:AddToggle(options)
	options = options or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	local titleLabel, descriptionLabel = rowText(row, options.Title or "Toggle", options.Description, 70, height, options)
	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	round(track, 11)
	stroke(track, "Border")
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = track,
	})
	round(knob, 8)
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Parent = row,
	})
	hover(row, hit)
	rippleOn(hit, row)
	local element = {Type = "Toggle", Value = false, Row = row}
	local function render(animate)
		local on = element.Value
		local duration = animate and 0.22 or 0
		local finalPosition = UDim2.new(0, on and 21 or 3, 0.5, 0)
		tween(track, {BackgroundColor3 = on and Theme.Accent or Theme.Surface}, duration)
		if animate then
			tween(knob, {
				Size = UDim2.fromOffset(22, 16),
				Position = UDim2.new(0, on and 3 or 15, 0.5, 0),
				BackgroundColor3 = on and Theme.Background or Theme.Muted,
			}, 0.09)
			task.delay(0.09, function()
				tween(knob, {Size = UDim2.fromOffset(16, 16), Position = finalPosition}, 0.18)
			end)
		else
			knob.Size = UDim2.fromOffset(16, 16)
			knob.Position = finalPosition
			knob.BackgroundColor3 = on and Theme.Background or Theme.Muted
		end
	end
	themed(function()
		render(false)
	end)
	function element:Set(value, silent)
		commit(element, value and true or false, silent, options.Callback)
		render(true)
	end
	function element:Get()
		return element.Value
	end
	function element:SetTitle(value)
		titleLabel.Text = value
	end
	register(element, options.Flag, options.Default and true or false)
	element.Persist = options.Persist
	element.Value = options.Default and true or false
	render(false)
	connect(hit.MouseButton1Click, function()
		element:Set(not element.Value)
	end)
	local subOffset = 62
	local function reserve(width)
		local x = subOffset
		subOffset = subOffset + width + 8
		titleLabel.Size = UDim2.new(1, -(14 + subOffset), 0, 18)
		if descriptionLabel then
			descriptionLabel.Size = UDim2.new(1, -(14 + subOffset), 0, 16)
		end
		return x
	end
	function element:AddKeybind(subOptions)
		subOptions = subOptions or {}
		ensureInput()
		local mode = subOptions.Mode or "Toggle"
		local x = reserve(58)
		local button = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -x, 0.5, 0),
			Size = UDim2.fromOffset(58, fieldHeight - 2),
			AutoButtonColor = false,
			FontFace = fontOf(Enum.FontWeight.Medium),
			TextSize = 11,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = row,
		})
		bind(button, "BackgroundColor3", "Surface")
		bind(button, "TextColor3", "Text")
		round(button, 6)
		local line = stroke(button, "Border")
		local entry = {Key = nil}
		table.insert(keys, entry)
		local sub = {Type = "Keybind", Value = nil}
		local function shown()
			button.Text = sub.Value and string.sub(sub.Value.Name, 1, 8) or "-"
		end
		entry.Press = function()
			if mode == "Hold" then
				element:Set(true)
			else
				element:Set(not element.Value)
			end
		end
		entry.Release = function()
			if mode == "Hold" then
				element:Set(false)
			end
		end
		function sub:Set(value, silent)
			local key = toKeyCode(value)
			sub.Value = key
			entry.Key = key
			if sub.Flag then
				Library.Flags[sub.Flag] = keyName(key)
			end
			shown()
		end
		function sub:Get()
			return keyName(sub.Value)
		end
		register(sub, subOptions.Flag, keyName(toKeyCode(subOptions.Default)))
		sub.Persist = subOptions.Persist
		sub:Set(subOptions.Default, true)
		connect(button.MouseButton1Click, function()
			if capture.Active and capture.Active.Owner == sub then
				cancelCapture()
				return
			end
			button.Text = "..."
			tween(line, {Color = Theme.Accent}, 0.15)
			beginCapture(sub, function(key)
				sub:Set(key)
				tween(line, {Color = Theme.Border}, 0.15)
			end, function()
				shown()
				tween(line, {Color = Theme.Border}, 0.15)
			end)
		end)
		return sub
	end
	function element:AddColorPicker(subOptions)
		subOptions = subOptions or {}
		local x = reserve(34)
		local swatch = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -x, 0.5, 0),
			Size = UDim2.fromOffset(34, fieldHeight - 6),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = row,
		})
		round(swatch, 5)
		stroke(swatch, "Border")
		local sub = {Type = "ColorPicker", Value = Color3.new(1, 1, 1), Panel = nil}
		local owner = {
			Anchor = swatch,
			OnClose = function()
				sub.Panel = nil
			end,
		}
		function sub:Set(color, silent)
			if typeof(color) ~= "Color3" then
				return
			end
			swatch.BackgroundColor3 = color
			if sub.Panel then
				sub.Panel:Set(color)
			end
			commit(sub, color, silent, subOptions.Callback)
		end
		function sub:Get()
			return sub.Value
		end
		local default = typeof(subOptions.Default) == "Color3" and subOptions.Default or Color3.new(1, 1, 1)
		register(sub, subOptions.Flag, default)
		sub.Persist = subOptions.Persist
		sub:Set(default, true)
		connect(swatch.MouseButton1Click, function()
			local frame = openPopup(owner, swatch, 232, 180)
			if frame then
				sub.Panel = buildColorPanel(frame, sub.Value, function(color)
					swatch.BackgroundColor3 = color
					commit(sub, color, false, subOptions.Callback)
				end)
			end
		end)
		return sub
	end
	return element
end

function tabMethods:AddKeybind(options)
	options = options or {}
	ensureInput()
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	local modes = options.Modes
	local mode = options.Mode or (modes and modes[1]) or "Press"
	rowText(row, options.Title or "Atalho", options.Description, modes and 170 or 116, height, options)
	local chip = nil
	if modes then
		chip = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			Size = UDim2.fromOffset(56, fieldHeight),
			AutoButtonColor = false,
			FontFace = fontOf(Enum.FontWeight.Medium),
			TextSize = 11,
			Text = mode,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = row,
		})
		bind(chip, "BackgroundColor3", "Surface")
		bind(chip, "TextColor3", "Muted")
		round(chip, 6)
		stroke(chip, "Border")
	end
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, modes and -76 or -14, 0.5, 0),
		Size = UDim2.fromOffset(90, fieldHeight),
		AutoButtonColor = false,
		FontFace = fontOf(Enum.FontWeight.Medium),
		TextSize = 12,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	bind(button, "BackgroundColor3", "Surface")
	bind(button, "TextColor3", "Text")
	round(button, 6)
	local line = stroke(button, "Border")
	hover(row, button)
	local element = {Type = "Keybind", Value = nil, State = false, Mode = mode, Row = row}
	local entry = {Key = nil}
	table.insert(keys, entry)
	entry.Press = function()
		if element.Mode == "Hold" then
			element.State = true
			fire(options.Callback, true)
		elseif element.Mode == "Toggle" then
			element.State = not element.State
			fire(options.Callback, element.State)
		else
			fire(options.Callback, element.Value)
		end
	end
	entry.Release = function()
		if element.Mode == "Hold" then
			element.State = false
			fire(options.Callback, false)
		end
	end
	local function shown()
		button.Text = keyName(element.Value)
	end
	function element:Set(value, silent)
		local key = toKeyCode(value)
		element.Value = key
		entry.Key = key
		if element.Flag then
			Library.Flags[element.Flag] = keyName(key)
		end
		shown()
		if not silent then
			fire(options.Changed, key)
		end
	end
	function element:Get()
		return keyName(element.Value)
	end
	function element:SetMode(value)
		element.Mode = value
		element.State = false
		if chip then
			chip.Text = value
		end
	end
	register(element, options.Flag, keyName(toKeyCode(options.Default)))
	element.Persist = options.Persist
	element:Set(options.Default, true)
	connect(button.MouseButton1Click, function()
		if capture.Active and capture.Active.Owner == element then
			cancelCapture()
			return
		end
		button.Text = "..."
		tween(line, {Color = Theme.Accent}, 0.15)
		beginCapture(element, function(key)
			element:Set(key)
			tween(line, {Color = Theme.Border}, 0.15)
		end, function()
			shown()
			tween(line, {Color = Theme.Border}, 0.15)
		end)
	end)
	if chip then
		connect(chip.MouseButton1Click, function()
			local index = table.find(modes, element.Mode) or 1
			element:SetMode(modes[(index % #modes) + 1])
		end)
	end
	return element
end

function tabMethods:AddColorPicker(options)
	options = options or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Cor", options.Description, 80, height, options)
	local swatch = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(38, fieldHeight - 6),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	round(swatch, 5)
	stroke(swatch, "Border")
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Parent = row,
	})
	hover(row, hit)
	rippleOn(hit, row)
	local element = {Type = "ColorPicker", Value = Color3.new(1, 1, 1), Panel = nil, Row = row}
	local owner = {
		Anchor = row,
		OnClose = function()
			element.Panel = nil
		end,
	}
	function element:Set(color, silent)
		if typeof(color) ~= "Color3" then
			return
		end
		swatch.BackgroundColor3 = color
		if element.Panel then
			element.Panel:Set(color)
		end
		commit(element, color, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	local default = typeof(options.Default) == "Color3" and options.Default or Color3.new(1, 1, 1)
	register(element, options.Flag, default)
	element.Persist = options.Persist
	element:Set(default, true)
	connect(hit.MouseButton1Click, function()
		local frame = openPopup(owner, row, 232, 180)
		if frame then
			element.Panel = buildColorPanel(frame, element.Value, function(color)
				swatch.BackgroundColor3 = color
				commit(element, color, false, options.Callback)
			end)
		end
	end)
	return element
end

function tabMethods:AddDropdown(options)
	options = options or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Lista", options.Description, 210, height, options)
	local current = text({
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -40, 0.5, 0),
		Size = UDim2.fromOffset(160, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	bind(current, "TextColor3", "Muted")
	local chevron = icon(row, "chevron-down", 16, "Muted")
	chevron.AnchorPoint = Vector2.new(1, 0.5)
	chevron.Position = UDim2.new(1, -14, 0.5, 0)
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Parent = row,
	})
	hover(row, hit)
	rippleOn(hit, row)
	local element = {
		Type = "Dropdown",
		Multi = options.Multi == true,
		Values = options.Values or {},
		Open = false,
		Row = row,
	}
	local picked = {}
	local records = {}
	local owner = {
		Anchor = row,
		OnClose = function()
			element.Open = false
			records = {}
			tween(chevron, {Rotation = 0}, 0.2)
		end,
	}
	local function collect()
		local result = {}
		for index, name in ipairs(element.Values) do
			if picked[name] then
				table.insert(result, name)
			end
		end
		return result
	end
	local function summary()
		if element.Multi then
			local names = {}
			for index, name in ipairs(collect()) do
				table.insert(names, tostring(name))
			end
			return #names > 0 and table.concat(names, ", ") or "Nenhum"
		end
		return element.Value ~= nil and tostring(element.Value) or "Nenhum"
	end
	local function paint()
		current.Text = summary()
		for name, record in pairs(records) do
			local active = picked[name] == true
			record.Label.TextColor3 = active and Theme.Accent or Theme.Text
			record.Check.Visible = active
		end
	end
	themed(paint)
	local function openList()
		local count = #element.Values
		local searchable = options.Search == true or (options.Search == nil and count > 6)
		local itemHeight = Library.Touch and 36 or 30
		local visibleRows = math.max(math.min(count, 6), 1)
		local listHeight = visibleRows * itemHeight + (visibleRows - 1) * 2
		local searchHeight = searchable and 38 or 0
		local width = math.clamp(row.AbsoluteSize.X * 0.55, 210, 300)
		local frame = openPopup(owner, row, width, searchHeight + listHeight + 16)
		if not frame then
			return
		end
		element.Open = true
		tween(chevron, {Rotation = 180}, 0.2)
		records = {}
		local search = nil
		if searchable then
			search = create("TextBox", {
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.new(1, -16, 0, 28),
				BackgroundColor3 = Theme.Surface,
				TextColor3 = Theme.Text,
				PlaceholderColor3 = Theme.Muted,
				PlaceholderText = "Buscar",
				FontFace = fontOf(Enum.FontWeight.Regular),
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				BorderSizePixel = 0,
				Text = "",
				Parent = frame,
			})
			round(search, 6)
			padding(search, 10, 0, 10, 0)
			staticStroke(search, "Border")
		end
		local list = create("ScrollingFrame", {
			Position = UDim2.fromOffset(8, 8 + searchHeight),
			Size = UDim2.new(1, -16, 0, listHeight),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = Theme.Accent,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Parent = frame,
		})
		listLayout(list, 2)
		for index, name in ipairs(element.Values) do
			local item = create("TextButton", {
				Size = UDim2.new(1, -4, 0, itemHeight),
				BackgroundColor3 = Theme.Hover,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = index,
				BorderSizePixel = 0,
				Parent = list,
			})
			round(item, 6)
			local label = text({
				TextSize = 12,
				Text = tostring(name),
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -38, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = item,
			})
			local check = icon(item, "check", 14, "Accent", true)
			check.AnchorPoint = Vector2.new(1, 0.5)
			check.Position = UDim2.new(1, -10, 0.5, 0)
			records[name] = {Label = label, Check = check, Item = item, Search = string.lower(tostring(name))}
			item.MouseEnter:Connect(function()
				tween(item, {BackgroundTransparency = 0.4}, 0.12)
			end)
			item.MouseLeave:Connect(function()
				tween(item, {BackgroundTransparency = 1}, 0.12)
			end)
			item.MouseButton1Click:Connect(function()
				if element.Multi then
					picked[name] = not picked[name] or nil
					commit(element, collect(), false, options.Callback)
					paint()
				else
					picked = {[name] = true}
					commit(element, name, false, options.Callback)
					paint()
					closePopup()
				end
			end)
		end
		paint()
		if search then
			search:GetPropertyChangedSignal("Text"):Connect(function()
				local query = string.lower(search.Text)
				for name, record in pairs(records) do
					record.Item.Visible = query == "" or string.find(record.Search, query, 1, true) ~= nil
				end
			end)
		end
	end
	function element:Set(value, silent)
		picked = {}
		if element.Multi then
			for index, name in ipairs(type(value) == "table" and value or {}) do
				picked[name] = true
			end
			commit(element, collect(), silent, options.Callback)
		else
			if value ~= nil then
				picked[value] = true
			end
			commit(element, value, silent, options.Callback)
		end
		paint()
	end
	function element:Get()
		return element.Value
	end
	function element:SetValues(values, keep)
		closePopup()
		element.Values = values or {}
		if not keep then
			picked = {}
			element.Value = element.Multi and {} or nil
			if element.Flag then
				Library.Flags[element.Flag] = element.Value
			end
		end
		paint()
	end
	register(element, options.Flag, options.Default)
	element.Persist = options.Persist
	element.Value = element.Multi and {} or nil
	if options.Default ~= nil then
		element:Set(options.Default, true)
	else
		paint()
	end
	connect(hit.MouseButton1Click, openList)
	return element
end

function tabMethods:AddList(options)
	options = options or {}
	local listHeight = options.Height or 120
	local height = 40 + listHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Lista", nil, 28, 40, options)
	local frame = create("ScrollingFrame", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, listHeight),
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 2,
		Parent = row,
	})
	bind(frame, "BackgroundColor3", "Surface")
	bind(frame, "ScrollBarImageColor3", "Accent")
	round(frame, 6)
	stroke(frame, "Border")
	padding(frame, 6, 6, 6, 6)
	listLayout(frame, 2)
	local element = {Type = "List", Value = nil, Values = options.Values or {}, Row = row}
	local records = {}
	local itemHeight = Library.Touch and 36 or 28
	local function paint()
		for name, record in pairs(records) do
			local active = element.Value == name
			record.Label.TextColor3 = active and Theme.Accent or Theme.Text
			record.Item.BackgroundTransparency = active and 0.2 or 1
			record.Item.BackgroundColor3 = Theme.Hover
		end
	end
	themed(paint)
	local function rebuild()
		for index, child in ipairs(frame:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		records = {}
		for index, name in ipairs(element.Values) do
			local item = create("TextButton", {
				Size = UDim2.new(1, -6, 0, itemHeight),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = index,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = frame,
			})
			round(item, 6)
			local label = text({
				TextSize = 12,
				Text = tostring(name),
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -20, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 4,
				Parent = item,
			})
			records[name] = {Item = item, Label = label}
			connect(item.MouseButton1Click, function()
				element:Set(name)
			end)
		end
		paint()
	end
	function element:Set(value, silent)
		commit(element, value, silent, options.Callback)
		paint()
	end
	function element:Get()
		return element.Value
	end
	function element:SetValues(values)
		element.Values = values or {}
		if element.Value ~= nil and not table.find(element.Values, element.Value) then
			element.Value = nil
			if element.Flag then
				Library.Flags[element.Flag] = nil
			end
		end
		rebuild()
	end
	function element:Add(value)
		table.insert(element.Values, value)
		rebuild()
	end
	function element:Remove(value)
		local index = table.find(element.Values, value)
		if index then
			table.remove(element.Values, index)
			if element.Value == value then
				element.Value = nil
			end
			rebuild()
		end
	end
	register(element, options.Flag, options.Default)
	element.Persist = options.Persist
	element.Value = options.Default
	rebuild()
	return element
end

function tabMethods:AddImage(options)
	options = options or {}
	local height = options.Height or 120
	local row = newRow(self, height, options.Title or "", options)
	local image = create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = options.ScaleType or Enum.ScaleType.Crop,
		Parent = row,
	})
	round(image, 8)
	local function assign(value)
		if not applyIcon(image, value) then
			image.Image = value or ""
		end
	end
	assign(options.Image)
	return {
		SetImage = function(self2, value)
			assign(value)
		end,
		Image = image,
		Row = row,
	}
end

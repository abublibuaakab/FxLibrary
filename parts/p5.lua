function tabMethods:AddSlider(options)
	options = options or {}
	local minimum = options.Min or 0
	local maximum = options.Max or 100
	local step = options.Step or 1
	local suffix = options.Suffix or ""
	local hasDescription = options.Description ~= nil and options.Description ~= ""
	local height = hasDescription and 78 or 66
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Slider", options.Description, 100, hasDescription and height or 42, options)
	local readout = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, hasDescription and 10 or 11),
		Size = UDim2.fromOffset(86, 22),
		BackgroundTransparency = 1,
		FontFace = fontOf(Enum.FontWeight.Medium),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		Text = "",
		Parent = row,
	})
	bind(readout, "TextColor3", "Accent")
	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0, height - 18),
		Size = UDim2.new(1, -28, 0, 4),
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(track, "BackgroundColor3", "Border")
	round(track, 2)
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	bind(fill, "BackgroundColor3", "Accent")
	round(fill, 2)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = track,
	})
	bind(knob, "BackgroundColor3", "Text")
	round(knob, 8)
	stroke(knob, "Background")
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, height - 40),
		Size = UDim2.new(1, 0, 0, 40),
		Text = "",
		ZIndex = 2,
		Parent = row,
	})
	hover(row, hit)
	local element = {Type = "Slider", Value = minimum, Ready = false, Row = row}
	local function paint(value, animate)
		local alpha = (value - minimum) / math.max(maximum - minimum, 0.000001)
		local duration = animate and 0.08 or 0
		tween(fill, {Size = UDim2.fromScale(alpha, 1)}, duration)
		tween(knob, {Position = UDim2.fromScale(alpha, 0.5)}, duration)
		readout.Text = tostring(value) .. suffix
	end
	function element:Set(value, silent)
		value = snap(tonumber(value) or minimum, minimum, maximum, step)
		paint(value, element.Ready)
		if element.Ready and element.Value == value then
			return
		end
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	local function read(position)
		local alpha = math.clamp((position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		element:Set(minimum + (maximum - minimum) * alpha)
	end
	local default = snap(options.Default or minimum, minimum, maximum, step)
	local lastClick = 0
	connect(hit.InputBegan, function(input)
		if pressed(input) then
			local now = os.clock()
			if now - lastClick < 0.3 then
				lastClick = 0
				element:Set(default)
				return
			end
			lastClick = now
			self.Scroller.ScrollingEnabled = false
			tween(knob, {Size = UDim2.fromOffset(16, 16)}, 0.1)
			drag(input, read, function()
				self.Scroller.ScrollingEnabled = true
				tween(knob, {Size = UDim2.fromOffset(12, 12)}, 0.1)
			end)
		end
	end)
	connect(readout.Focused, function()
		readout.Text = tostring(element.Value)
	end)
	connect(readout.FocusLost, function()
		local number = tonumber(readout.Text)
		if number then
			element:Set(number)
		else
			paint(element.Value, false)
		end
	end)
	register(element, options.Flag, default)
	element.Persist = options.Persist
	element:Set(default, true)
	element.Ready = true
	return element
end

function tabMethods:AddProgress(options)
	options = options or {}
	local minimum = options.Min or 0
	local maximum = options.Max or 100
	local height = 56
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Progresso", nil, 90, 40, options)
	local readout = text({
		Weight = Enum.FontWeight.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 11),
		Size = UDim2.fromOffset(80, 18),
		Parent = row,
	})
	bind(readout, "TextColor3", "Accent")
	local track = create("Frame", {
		Position = UDim2.new(0, 14, 0, height - 20),
		Size = UDim2.new(1, -28, 0, 6),
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(track, "BackgroundColor3", "Border")
	round(track, 3)
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	bind(fill, "BackgroundColor3", "Accent")
	round(fill, 3)
	local element = {Type = "Progress", Value = minimum, Row = row}
	function element:Set(value, silent)
		value = math.clamp(tonumber(value) or minimum, minimum, maximum)
		local alpha = (value - minimum) / math.max(maximum - minimum, 0.000001)
		tween(fill, {Size = UDim2.fromScale(alpha, 1)}, element.Ready and 0.3 or 0)
		if options.Format then
			local ok, label = pcall(options.Format, value, alpha)
			readout.Text = ok and tostring(label) or ""
		else
			readout.Text = math.floor(alpha * 100 + 0.5) .. "%"
		end
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or minimum)
	element.Persist = options.Persist == true
	element:Set(options.Default or minimum, true)
	element.Ready = true
	return element
end

function tabMethods:AddInput(options)
	options = options or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Campo", options.Description, 184, height, options)
	local box = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(156, fieldHeight),
		ClearTextOnFocus = false,
		PlaceholderText = options.Placeholder or "",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "Muted")
	round(box, 6)
	padding(box, 8, 0, 8, 0)
	local line = stroke(box, "Border")
	local element = {Type = "Input", Value = "", Row = row}
	function element:Set(value, silent)
		value = tostring(value or "")
		box.Text = value
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or "")
	element.Persist = options.Persist
	element.Value = options.Default or ""
	box.Text = element.Value
	if options.Numeric then
		connect(box:GetPropertyChangedSignal("Text"), function()
			local cleaned = string.gsub(box.Text, "[^%d%.%-]", "")
			if cleaned ~= box.Text then
				box.Text = cleaned
			end
		end)
	end
	connect(box.Focused, function()
		tween(line, {Color = Theme.Accent}, 0.15)
	end)
	connect(box.FocusLost, function(enterPressed)
		tween(line, {Color = Theme.Border}, 0.15)
		if options.Finished and not enterPressed then
			return
		end
		commit(element, box.Text, false, options.Callback)
	end)
	return element
end

function tabMethods:AddTextArea(options)
	options = options or {}
	local areaHeight = options.Height or 90
	local height = 40 + areaHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Texto", nil, 28, 40, options)
	local box = create("TextBox", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, areaHeight),
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		PlaceholderText = options.Placeholder or "",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "Muted")
	round(box, 6)
	padding(box, 10, 8, 10, 8)
	local line = stroke(box, "Border")
	local element = {Type = "TextArea", Value = "", Row = row}
	function element:Set(value, silent)
		value = tostring(value or "")
		box.Text = value
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or "")
	element.Persist = options.Persist
	element.Value = options.Default or ""
	box.Text = element.Value
	connect(box.Focused, function()
		self.Scroller.ScrollingEnabled = false
		tween(line, {Color = Theme.Accent}, 0.15)
	end)
	connect(box.FocusLost, function()
		self.Scroller.ScrollingEnabled = true
		tween(line, {Color = Theme.Border}, 0.15)
		commit(element, box.Text, false, options.Callback)
	end)
	return element
end

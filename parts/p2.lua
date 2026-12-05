local overlay = nil
local inputReady = false
local keys = {}
local capture = {Active = nil}
local popup = {Frame = nil, Owner = nil}
local tip = {Token = 0, Frame = nil, Label = nil}

local closePopup = nil

local function resolveCapture(input)
	local active = capture.Active
	capture.Active = nil
	if input.KeyCode == Enum.KeyCode.Escape then
		fire(active.OnCancel)
	elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
		fire(active.OnKey, nil)
	else
		fire(active.OnKey, input.KeyCode)
	end
end

local function cancelCapture()
	local active = capture.Active
	capture.Active = nil
	if active then
		fire(active.OnCancel)
	end
end

local function beginCapture(owner, onKey, onCancel)
	cancelCapture()
	capture.Active = {Owner = owner, OnKey = onKey, OnCancel = onCancel}
end

local function ensureInput()
	if inputReady then
		return
	end
	inputReady = true
	connect(UserInputService.InputBegan, function(input, processed)
		if capture.Active and input.UserInputType == Enum.UserInputType.Keyboard then
			resolveCapture(input)
			return
		end
		if popup.Frame and pressed(input) then
			local anchor = popup.Owner and popup.Owner.Anchor
			if not inside(input.Position, popup.Frame) and not (anchor and inside(input.Position, anchor)) then
				closePopup()
			end
		end
		if processed or capture.Active or UserInputService:GetFocusedTextBox() then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			for index, entry in ipairs(keys) do
				if entry.Key and entry.Key == input.KeyCode and entry.Press then
					fire(entry.Press)
				end
			end
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.Keyboard then
			for index, entry in ipairs(keys) do
				if entry.Key and entry.Key == input.KeyCode and entry.Release then
					fire(entry.Release)
				end
			end
		end
	end)
end

local function getOverlay()
	if overlay and overlay.Parent then
		return overlay
	end
	overlay = create("ScreenGui", {
		Name = "FxOverlay",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1002,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(overlay)
	ensureInput()
	return overlay
end

local function viewport()
	local camera = workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

closePopup = function()
	local frame = popup.Frame
	if not frame then
		return
	end
	local owner = popup.Owner
	popup.Frame = nil
	popup.Owner = nil
	frame.Active = false
	if owner and owner.OnClose then
		fire(owner.OnClose)
	end
	tween(frame, {GroupTransparency = 1}, 0.12)
	task.delay(0.14, function()
		frame:Destroy()
	end)
end

local function openPopup(owner, anchor, width, height, align)
	local alreadyOpen = popup.Owner == owner
	closePopup()
	if alreadyOpen then
		return nil
	end
	local gui = getOverlay()
	local area = viewport()
	local origin = anchor.AbsolutePosition
	local anchorSize = anchor.AbsoluteSize
	width = math.min(width, area.X - 16)
	local x = origin.X + anchorSize.X - width
	if align == "left" then
		x = origin.X
	end
	x = math.clamp(x, 8, math.max(area.X - width - 8, 8))
	local y = origin.Y + anchorSize.Y + 6
	if y + height > area.Y - 8 then
		local above = origin.Y - height - 6
		y = above >= 8 and above or math.max(area.Y - height - 8, 8)
	end
	local frame = create("CanvasGroup", {
		Position = UDim2.fromOffset(x, y + 6),
		Size = UDim2.fromOffset(width, height),
		GroupTransparency = 1,
		BackgroundColor3 = Theme.Raised,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 10,
		Parent = gui,
	})
	round(frame, 10)
	create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Border,
		Parent = frame,
	})
	popup.Frame = frame
	popup.Owner = owner
	tween(frame, {GroupTransparency = 0, Position = UDim2.fromOffset(x, y)}, 0.16)
	return frame
end

local function hideTip()
	tip.Token = tip.Token + 1
	if tip.Frame then
		tip.Frame.Visible = false
	end
end

local function showTip(content, position, delay)
	tip.Token = tip.Token + 1
	local token = tip.Token
	task.delay(delay or 0.45, function()
		if token ~= tip.Token then
			return
		end
		if not tip.Frame or not tip.Frame.Parent then
			local gui = getOverlay()
			tip.Frame = create("Frame", {
				Size = UDim2.fromOffset(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 30,
				Parent = gui,
			})
			round(tip.Frame, 6)
			create("UIStroke", {
				Name = "Line",
				Thickness = 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Parent = tip.Frame,
			})
			padding(tip.Frame, 10, 6, 10, 6)
			tip.Label = text({
				TextSize = 12,
				Size = UDim2.fromOffset(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				TextWrapped = true,
				ZIndex = 31,
				Parent = tip.Frame,
			})
			create("UISizeConstraint", {MaxSize = Vector2.new(240, math.huge), Parent = tip.Label})
		end
		tip.Frame.BackgroundColor3 = Theme.Background
		tip.Frame.Line.Color = Theme.Border
		tip.Label.TextColor3 = Theme.Text
		tip.Label.Text = content
		tip.Frame.Position = UDim2.fromOffset(position.X + 14, position.Y + 18)
		tip.Frame.Visible = true
		RunService.Heartbeat:Wait()
		if token ~= tip.Token or not tip.Frame then
			return
		end
		local area = viewport()
		local size = tip.Frame.AbsoluteSize
		local x = math.clamp(position.X + 14, 8, math.max(area.X - size.X - 8, 8))
		local y = position.Y + 18
		if y + size.Y > area.Y - 8 then
			y = position.Y - size.Y - 12
		end
		tip.Frame.Position = UDim2.fromOffset(x, y)
	end)
end

local function attachTip(target, content)
	if type(content) ~= "string" or content == "" then
		return
	end
	connect(target.MouseEnter, function()
		showTip(content, UserInputService:GetMouseLocation(), 0.45)
	end)
	connect(target.MouseLeave, hideTip)
	connect(target.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			showTip(content, Vector2.new(input.Position.X, input.Position.Y - 56), 0.5)
		end
	end)
	connect(target.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			if tip.Frame and tip.Frame.Visible then
				local token = tip.Token
				task.delay(1.6, function()
					if token == tip.Token then
						hideTip()
					end
				end)
			else
				hideTip()
			end
		end
	end)
end

local function buildColorPanel(parent, initial, onChange)
	local hue, saturation, brightness = initial:ToHSV()
	local field = create("Frame", {
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.fromOffset(178, 120),
		BorderSizePixel = 0,
		Parent = parent,
	})
	round(field, 6)
	local white = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = field,
	})
	round(white, 6)
	create("UIGradient", {
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
		Parent = white,
	})
	local black = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Parent = field,
	})
	round(black, 6)
	create("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)}),
		Parent = black,
	})
	local cursor = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = field,
	})
	round(cursor, 6)
	create("UIStroke", {Thickness = 2, Color = Color3.new(1, 1, 1), Parent = cursor})
	local bar = create("Frame", {
		Position = UDim2.fromOffset(200, 12),
		Size = UDim2.fromOffset(20, 120),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = parent,
	})
	round(bar, 6)
	create("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(0.167, Color3.fromHSV(0.167, 1, 1)),
			ColorSequenceKeypoint.new(0.333, Color3.fromHSV(0.333, 1, 1)),
			ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
			ColorSequenceKeypoint.new(0.667, Color3.fromHSV(0.667, 1, 1)),
			ColorSequenceKeypoint.new(0.833, Color3.fromHSV(0.833, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
		}),
		Parent = bar,
	})
	local marker = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 4, 0, 4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = bar,
	})
	round(marker, 2)
	create("UIStroke", {Thickness = 1, Color = Color3.new(0, 0, 0), Transparency = 0.4, Parent = marker})
	local hexBox = create("TextBox", {
		Position = UDim2.fromOffset(12, 142),
		Size = UDim2.fromOffset(120, 26),
		BackgroundColor3 = Theme.Surface,
		TextColor3 = Theme.Text,
		PlaceholderColor3 = Theme.Muted,
		PlaceholderText = "#RRGGBB",
		FontFace = fontOf(Enum.FontWeight.Medium),
		TextSize = 12,
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		Text = "",
		Parent = parent,
	})
	round(hexBox, 6)
	padding(hexBox, 8, 0, 8, 0)
	staticStroke(hexBox, "Border")
	local preview = create("Frame", {
		Position = UDim2.fromOffset(142, 142),
		Size = UDim2.fromOffset(78, 26),
		BorderSizePixel = 0,
		Parent = parent,
	})
	round(preview, 6)
	staticStroke(preview, "Border")
	local function paint()
		local color = Color3.fromHSV(hue, saturation, brightness)
		field.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		cursor.Position = UDim2.fromScale(saturation, 1 - brightness)
		marker.Position = UDim2.new(0.5, 0, hue, 0)
		preview.BackgroundColor3 = color
		hexBox.Text = "#" .. string.upper(color:ToHex())
		return color
	end
	paint()
	field.InputBegan:Connect(function(input)
		if pressed(input) then
			drag(input, function(position)
				saturation = math.clamp((position.X - field.AbsolutePosition.X) / math.max(field.AbsoluteSize.X, 1), 0, 1)
				brightness = 1 - math.clamp((position.Y - field.AbsolutePosition.Y) / math.max(field.AbsoluteSize.Y, 1), 0, 1)
				onChange(paint())
			end)
		end
	end)
	bar.InputBegan:Connect(function(input)
		if pressed(input) then
			drag(input, function(position)
				hue = math.clamp((position.Y - bar.AbsolutePosition.Y) / math.max(bar.AbsoluteSize.Y, 1), 0, 1)
				onChange(paint())
			end)
		end
	end)
	hexBox.FocusLost:Connect(function()
		local cleaned = string.gsub(hexBox.Text, "#", "")
		local ok, color = pcall(Color3.fromHex, cleaned)
		if ok and typeof(color) == "Color3" then
			hue, saturation, brightness = color:ToHSV()
			onChange(paint())
		else
			paint()
		end
	end)
	return {
		Set = function(self, color)
			hue, saturation, brightness = color:ToHSV()
			paint()
		end,
	}
end

function Library:Dialog(options)
	options = options or {}
	closePopup()
	local gui = getOverlay()
	local area = viewport()
	local blocker = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 40,
		Parent = gui,
	})
	tween(blocker, {BackgroundTransparency = 0.5}, 0.2)
	local card = create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.min(340, area.X - 32), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 41,
		Parent = blocker,
	})
	round(card, 12)
	local scale = create("UIScale", {Scale = 0.94, Parent = card})
	create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Border,
		Parent = card,
	})
	padding(card, 20, 20, 20, 18)
	listLayout(card, 10)
	local mark = icon(card, options.Icon or "circle-question-mark", 22, "Accent", true)
	mark.LayoutOrder = 1
	text({
		Weight = Enum.FontWeight.Bold,
		TextSize = 16,
		Text = options.Title or "Confirmar",
		Size = UDim2.new(1, 0, 0, 22),
		LayoutOrder = 2,
		Parent = card,
	})
	if options.Content and options.Content ~= "" then
		text({
			TextSize = 13,
			TextColor3 = Theme.Muted,
			Text = options.Content,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 3,
			Parent = card,
		})
	end
	local buttons = create("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
		LayoutOrder = 4,
		Parent = card,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = buttons,
	})
	local closed = false
	local function finish(result)
		if closed then
			return
		end
		closed = true
		card.Active = false
		tween(card, {GroupTransparency = 1}, 0.15)
		tween(scale, {Scale = 0.94}, 0.15)
		tween(blocker, {BackgroundTransparency = 1}, 0.18)
		task.delay(0.22, function()
			blocker:Destroy()
		end)
		fire(options.Callback, result)
	end
	local function button(label, primary, order)
		local item = create("TextButton", {
			Size = UDim2.fromOffset(104, 36),
			BackgroundColor3 = primary and Theme.Accent or Theme.Raised,
			TextColor3 = primary and Theme.Background or Theme.Text,
			FontFace = fontOf(Enum.FontWeight.Medium),
			TextSize = 13,
			Text = label,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			LayoutOrder = order,
			ZIndex = 42,
			Parent = buttons,
		})
		round(item, 8)
		if not primary then
			staticStroke(item, "Border")
		end
		connect(item.MouseEnter, function()
			tween(item, {BackgroundTransparency = 0.12}, 0.12)
		end)
		connect(item.MouseLeave, function()
			tween(item, {BackgroundTransparency = 0}, 0.12)
		end)
		return item
	end
	if options.Cancel ~= false then
		local cancel = button(options.Cancel or "Cancelar", false, 1)
		connect(cancel.MouseButton1Click, function()
			finish(false)
		end)
	end
	local confirm = button(options.Confirm or "Confirmar", true, 2)
	connect(confirm.MouseButton1Click, function()
		finish(true)
	end)
	connect(blocker.MouseButton1Click, function()
		finish(false)
	end)
	tween(card, {GroupTransparency = 0}, 0.2)
	tween(scale, {Scale = 1}, 0.25)
end

function Library:ClosePopups()
	closePopup()
	hideTip()
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local iconSource = "https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"

local Library = {
	Version = "1.0.0",
	Flags = {},
	Elements = {},
	Windows = {},
	Connections = {},
	Refreshers = {},
	Guis = {},
	Folder = "FxLibrary",
}

local Theme = {
	Background = Color3.fromRGB(10, 10, 11),
	Surface = Color3.fromRGB(16, 16, 18),
	Raised = Color3.fromRGB(23, 23, 26),
	Hover = Color3.fromRGB(31, 31, 35),
	Border = Color3.fromRGB(40, 40, 45),
	Accent = Color3.fromRGB(201, 168, 106),
	Text = Color3.fromRGB(236, 232, 224),
	Muted = Color3.fromRGB(122, 120, 116),
	Danger = Color3.fromRGB(184, 92, 92),
}

Library.Theme = Theme

local tabMethods = {}

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(Library.Connections, connection)
	return connection
end

local function themed(refresh)
	refresh()
	table.insert(Library.Refreshers, refresh)
end

local function bind(instance, property, key)
	themed(function()
		instance[property] = Theme[key]
	end)
end

local function refreshAll()
	for index, refresh in ipairs(Library.Refreshers) do
		pcall(refresh)
	end
end

local function tween(instance, properties, duration, style, direction)
	if duration == 0 then
		for property, value in pairs(properties) do
			instance[property] = value
		end
		return nil
	end
	local animation = TweenService:Create(
		instance,
		TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out),
		properties
	)
	animation:Play()
	return animation
end

local function create(className, properties, children)
	local instance = Instance.new(className)
	local parent = nil
	for key, value in pairs(properties or {}) do
		if key == "Parent" then
			parent = value
		else
			instance[key] = value
		end
	end
	for index, child in ipairs(children or {}) do
		child.Parent = instance
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local function text(properties)
	local base = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for key, value in pairs(properties) do
		base[key] = value
	end
	return create("TextLabel", base)
end

local function round(parent, radius)
	return create("UICorner", {CornerRadius = UDim.new(0, radius), Parent = parent})
end

local function stroke(parent, key, transparency)
	local line = create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Transparency = transparency or 0,
		Parent = parent,
	})
	bind(line, "Color", key or "Border")
	return line
end

local function padding(parent, left, top, right, bottom)
	return create("UIPadding", {
		PaddingLeft = UDim.new(0, left),
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		Parent = parent,
	})
end

local function fire(callback, ...)
	if callback then
		local ok, failure = pcall(callback, ...)
		if not ok then
			warn("FxLibrary: " .. tostring(failure))
		end
	end
end

local function pressed(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function moved(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local iconSet = nil

local function loadIcons()
	if iconSet ~= nil then
		return iconSet
	end
	local ok, result = pcall(function()
		return loadstring(game:HttpGet(iconSource))()
	end)
	if ok and type(result) == "table" then
		iconSet = result
	else
		iconSet = false
	end
	return iconSet
end

local function applyIcon(image, name)
	if type(name) ~= "string" or name == "" then
		return false
	end
	if string.find(name, "rbxasset", 1, true) then
		image.Image = name
		return true
	end
	local set = loadIcons()
	if set then
		local ok, asset = pcall(set.GetAsset, name)
		if ok and type(asset) == "table" and asset.Url then
			image.Image = asset.Url
			image.ImageRectSize = asset.ImageRectSize
			image.ImageRectOffset = asset.ImageRectOffset
			return true
		end
	end
	return false
end

local function icon(parent, name, size, key)
	local image = create("ImageLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(size, size),
		ScaleType = Enum.ScaleType.Fit,
		Parent = parent,
	})
	bind(image, "ImageColor3", key or "Muted")
	applyIcon(image, name)
	return image
end

local function mount(gui)
	local ok = pcall(function()
		if gethui then
			gui.Parent = gethui()
		else
			gui.Parent = CoreGui
		end
	end)
	if not ok or not gui.Parent then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	table.insert(Library.Guis, gui)
end

local function decimals(step)
	local fraction = string.match(tostring(step), "%.(%d+)")
	return fraction and #fraction or 0
end

local function snap(value, minimum, maximum, step)
	value = math.clamp(value, minimum, maximum)
	value = minimum + math.floor((value - minimum) / step + 0.5) * step
	local factor = 10 ^ decimals(step)
	value = math.floor(value * factor + 0.5) / factor
	return math.clamp(value, minimum, maximum)
end

local function commit(element, value, silent, callback)
	element.Value = value
	if element.Flag then
		Library.Flags[element.Flag] = value
	end
	if not silent then
		fire(callback, value)
	end
end

local function register(element, flag, default)
	element.Flag = flag
	if flag then
		Library.Flags[flag] = default
		Library.Elements[flag] = element
	end
end

local function newRow(tab, height)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = tab.Order,
		Parent = tab.Page,
	})
	tab.Order = tab.Order + 1
	bind(row, "BackgroundColor3", "Raised")
	round(row, 8)
	stroke(row, "Border")
	return row
end

local function rowText(row, title, description, reserve, height)
	local hasDescription = description ~= nil and description ~= ""
	local titleLabel = text({
		Font = Enum.Font.GothamMedium,
		Text = title,
		Position = hasDescription and UDim2.fromOffset(14, 9) or UDim2.fromOffset(14, math.floor((height - 18) / 2)),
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
			Position = UDim2.fromOffset(14, 28),
			Size = UDim2.new(1, -(14 + reserve), 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
		bind(descriptionLabel, "TextColor3", "Muted")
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

local function draggable(handle, target)
	local dragging = false
	local origin = nil
	local start = nil
	connect(handle.InputBegan, function(input)
		if pressed(input) then
			dragging = true
			origin = input.Position
			start = target.Position
			local watcher = nil
			watcher = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					watcher:Disconnect()
				end
			end)
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and moved(input) then
			local delta = input.Position - origin
			target.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
		end
	end)
end

local function encode(value)
	if typeof(value) == "Color3" then
		return {Kind = "Color3", R = value.R, G = value.G, B = value.B}
	end
	return value
end

local function decode(value)
	if type(value) == "table" and value.Kind == "Color3" then
		return Color3.new(value.R, value.G, value.B)
	end
	return value
end

function Library:SetTheme(overrides)
	for key, value in pairs(overrides or {}) do
		if Theme[key] ~= nil then
			Theme[key] = value
		end
	end
	refreshAll()
end

function Library:SetAccent(color)
	Theme.Accent = color
	refreshAll()
end

function Library:SaveConfig(name)
	if not (writefile and isfolder and makefolder) then
		return false, "Executor sem suporte a arquivos"
	end
	if not isfolder(Library.Folder) then
		makefolder(Library.Folder)
	end
	local data = {}
	for flag, element in pairs(Library.Elements) do
		if element.Persist ~= false then
			data[flag] = encode(element:Get())
		end
	end
	writefile(Library.Folder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
	return true
end

function Library:LoadConfig(name)
	if not (readfile and isfile) then
		return false, "Executor sem suporte a arquivos"
	end
	local path = Library.Folder .. "/" .. name .. ".json"
	if not isfile(path) then
		return false, "Config nao encontrada"
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok then
		return false, "Config invalida"
	end
	for flag, value in pairs(data) do
		local element = Library.Elements[flag]
		if element then
			pcall(function()
				element:Set(decode(value))
			end)
		end
	end
	return true
end

function Library:ListConfigs()
	local names = {}
	if listfiles and isfolder and isfolder(Library.Folder) then
		for index, path in ipairs(listfiles(Library.Folder)) do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then
				table.insert(names, name)
			end
		end
	end
	table.sort(names)
	return names
end

function Library:Unload()
	for index, connection in ipairs(Library.Connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	for index, gui in ipairs(Library.Guis) do
		pcall(function()
			gui:Destroy()
		end)
	end
	Library.Connections = {}
	Library.Guis = {}
	Library.Refreshers = {}
	Library.Elements = {}
	Library.Flags = {}
	Library.Windows = {}
	Library.NoticeHolder = nil
end

function Library:Notify(options)
	options = options or {}
	if not Library.NoticeHolder or not Library.NoticeHolder.Parent then
		local gui = create("ScreenGui", {
			Name = "FxNotifications",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 1001,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		mount(gui)
		local holder = create("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 16),
			Size = UDim2.fromOffset(300, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = gui,
		})
		create("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Parent = holder,
		})
		local camera = workspace.CurrentCamera
		if camera and camera.ViewportSize.X < 360 then
			holder.Size = UDim2.fromOffset(math.max(camera.ViewportSize.X - 32, 200), 0)
		end
		Library.NoticeHolder = holder
	end
	local holder = Library.NoticeHolder
	local duration = options.Duration or 4
	local wrapper = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = holder,
	})
	local card = create("Frame", {
		Position = UDim2.new(1, 40, 0, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = wrapper,
	})
	bind(card, "BackgroundColor3", "Background")
	round(card, 10)
	stroke(card, "Border")
	local symbol = icon(card, options.Icon or "bell", 16, "Accent")
	symbol.Position = UDim2.fromOffset(14, 14)
	local inner = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = card,
	})
	create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Parent = inner})
	local body = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = inner,
	})
	padding(body, 40, 13, 14, 14)
	create("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = body})
	local heading = text({
		Font = Enum.Font.GothamMedium,
		Text = options.Title or "Fx Library",
		Size = UDim2.new(1, 0, 0, 18),
		LayoutOrder = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = body,
	})
	bind(heading, "TextColor3", "Text")
	if options.Content and options.Content ~= "" then
		local message = text({
			TextSize = 12,
			Text = options.Content,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 2,
			Parent = body,
		})
		bind(message, "TextColor3", "Muted")
	end
	local bar = create("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BorderSizePixel = 0,
		LayoutOrder = 2,
		Parent = inner,
	})
	bind(bar, "BackgroundColor3", "Accent")
	tween(card, {Position = UDim2.new(0, 0, 0, 0)}, 0.35)
	tween(bar, {Size = UDim2.new(0, 0, 0, 2)}, duration, Enum.EasingStyle.Linear)
	task.delay(duration, function()
		if card.Parent then
			tween(card, {Position = UDim2.new(1, 40, 0, 0)}, 0.3)
			task.wait(0.32)
			wrapper:Destroy()
		end
	end)
end

function tabMethods:AddSection(title)
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		LayoutOrder = self.Order,
		Parent = self.Page,
	})
	self.Order = self.Order + 1
	local label = text({
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		Text = string.upper(title or "Section"),
		Position = UDim2.fromOffset(2, 8),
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
	bind(row, "BackgroundColor3", "Raised")
	round(row, 8)
	stroke(row, "Border")
	padding(row, 14, 12, 14, 13)
	create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row})
	local heading = text({
		Font = Enum.Font.GothamMedium,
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
	local height = options.Description and 56 or 44
	local row = newRow(self, height)
	local titleLabel, descriptionLabel = rowText(row, options.Title or "Button", options.Description, 44, height)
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
	connect(hit.MouseButton1Click, function()
		tween(symbol, {ImageColor3 = Theme.Accent}, 0.1)
		task.delay(0.18, function()
			tween(symbol, {ImageColor3 = Theme.Muted}, 0.25)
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
	local height = options.Description and 56 or 44
	local row = newRow(self, height)
	local titleLabel = rowText(row, options.Title or "Toggle", options.Description, 70, height)
	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(38, 20),
		BorderSizePixel = 0,
		Parent = row,
	})
	round(track, 10)
	stroke(track, "Border")
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BorderSizePixel = 0,
		Parent = track,
	})
	round(knob, 7)
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Parent = row,
	})
	hover(row, hit)
	local element = {Type = "Toggle", Value = false}
	local function render(animate)
		local on = element.Value
		local duration = animate and 0.2 or 0
		tween(track, {BackgroundColor3 = on and Theme.Accent or Theme.Surface}, duration)
		tween(knob, {
			BackgroundColor3 = on and Theme.Background or Theme.Muted,
			Position = on and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		}, duration)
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
	return element
end

function tabMethods:AddSlider(options)
	options = options or {}
	local minimum = options.Min or 0
	local maximum = options.Max or 100
	local step = options.Step or 1
	local suffix = options.Suffix or ""
	local height = options.Description and 72 or 60
	local row = newRow(self, height)
	rowText(row, options.Title or "Slider", options.Description, 90, 44)
	local readout = text({
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, options.Description and 9 or 13),
		Size = UDim2.fromOffset(80, 18),
		Parent = row,
	})
	bind(readout, "TextColor3", "Accent")
	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0, height - 14),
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
		ZIndex = 2,
		Parent = track,
	})
	bind(knob, "BackgroundColor3", "Text")
	round(knob, 6)
	stroke(knob, "Background")
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, height - 32),
		Size = UDim2.new(1, 0, 0, 32),
		Text = "",
		Parent = row,
	})
	local element = {Type = "Slider", Value = minimum, Ready = false}
	function element:Set(value, silent)
		value = snap(tonumber(value) or minimum, minimum, maximum, step)
		local alpha = (value - minimum) / math.max(maximum - minimum, 0.000001)
		fill.Size = UDim2.fromScale(alpha, 1)
		knob.Position = UDim2.fromScale(alpha, 0.5)
		readout.Text = tostring(value) .. suffix
		if element.Ready and element.Value == value then
			return
		end
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	local dragging = false
	local function read(position)
		local alpha = math.clamp((position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		element:Set(minimum + (maximum - minimum) * alpha)
	end
	connect(hit.InputBegan, function(input)
		if pressed(input) then
			dragging = true
			self.Page.ScrollingEnabled = false
			read(input.Position)
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and moved(input) then
			read(input.Position)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if dragging and pressed(input) then
			dragging = false
			self.Page.ScrollingEnabled = true
		end
	end)
	local default = snap(options.Default or minimum, minimum, maximum, step)
	register(element, options.Flag, default)
	element.Persist = options.Persist
	element:Set(default, true)
	element.Ready = true
	return element
end

function tabMethods:AddDropdown(options)
	options = options or {}
	local base = options.Description and 56 or 44
	local row = newRow(self, base)
	rowText(row, options.Title or "Dropdown", options.Description, 190, base)
	local current = text({
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -38, 0, math.floor((base - 16) / 2)),
		Size = UDim2.fromOffset(150, 16),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	bind(current, "TextColor3", "Muted")
	local chevron = icon(row, "chevron-down", 16, "Muted")
	chevron.AnchorPoint = Vector2.new(1, 0)
	chevron.Position = UDim2.new(1, -14, 0, math.floor((base - 16) / 2))
	local header = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, base),
		Text = "",
		Parent = row,
	})
	hover(row, header)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, base),
		Size = UDim2.new(1, -20, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = row,
	})
	bind(list, "ScrollBarImageColor3", "Accent")
	create("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list})
	local element = {Type = "Dropdown", Multi = options.Multi == true, Values = options.Values or {}, Open = false}
	local picked = {}
	local records = {}
	local listHeight = 0
	local function summary()
		if element.Multi then
			local names = {}
			for index, name in ipairs(element.Values) do
				if picked[name] then
					table.insert(names, tostring(name))
				end
			end
			return #names > 0 and table.concat(names, ", ") or "Nenhum"
		end
		return element.Value ~= nil and tostring(element.Value) or "Nenhum"
	end
	local function paint()
		for name, record in pairs(records) do
			local active = picked[name] == true
			tween(record.Label, {TextColor3 = active and Theme.Accent or Theme.Text}, 0.12)
			record.Check.Visible = active
		end
		current.Text = summary()
	end
	themed(paint)
	local function setOpen(state)
		element.Open = state
		local target = state and (base + listHeight + 10) or base
		if state then
			list.Visible = true
		end
		tween(row, {Size = UDim2.new(1, 0, 0, target)}, 0.22)
		tween(list, {Size = UDim2.new(1, -20, 0, listHeight)}, 0.22)
		tween(chevron, {Rotation = state and 180 or 0}, 0.22)
		if not state then
			task.delay(0.24, function()
				if not element.Open then
					list.Visible = false
				end
			end)
		end
	end
	local function collect()
		local result = {}
		for index, name in ipairs(element.Values) do
			if picked[name] then
				table.insert(result, name)
			end
		end
		return result
	end
	local function rebuild()
		for index, child in ipairs(list:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		records = {}
		listHeight = math.min(#element.Values, 5) * 30
		for index, name in ipairs(element.Values) do
			local item = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = index,
				BorderSizePixel = 0,
				Parent = list,
			})
			bind(item, "BackgroundColor3", "Hover")
			round(item, 6)
			local label = text({
				TextSize = 12,
				Text = tostring(name),
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -36, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = item,
			})
			local check = icon(item, "check", 14, "Accent")
			check.AnchorPoint = Vector2.new(1, 0.5)
			check.Position = UDim2.new(1, -10, 0.5, 0)
			records[name] = {Label = label, Check = check}
			connect(item.MouseEnter, function()
				tween(item, {BackgroundTransparency = 0.5}, 0.12)
			end)
			connect(item.MouseLeave, function()
				tween(item, {BackgroundTransparency = 1}, 0.12)
			end)
			connect(item.MouseButton1Click, function()
				if element.Multi then
					picked[name] = not picked[name]
					commit(element, collect(), false, options.Callback)
					paint()
				else
					picked = {[name] = true}
					commit(element, name, false, options.Callback)
					paint()
					setOpen(false)
				end
			end)
		end
		paint()
		if element.Open then
			setOpen(true)
		end
	end
	function element:Set(value, silent)
		picked = {}
		if element.Multi then
			local result = {}
			for index, name in ipairs(type(value) == "table" and value or {}) do
				picked[name] = true
			end
			result = collect()
			commit(element, result, silent, options.Callback)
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
		element.Values = values or {}
		if not keep then
			picked = {}
			element.Value = element.Multi and {} or nil
			if element.Flag then
				Library.Flags[element.Flag] = element.Value
			end
		end
		rebuild()
	end
	register(element, options.Flag, options.Default)
	element.Persist = options.Persist
	element.Value = element.Multi and {} or nil
	rebuild()
	if options.Default ~= nil then
		element:Set(options.Default, true)
	end
	connect(header.MouseButton1Click, function()
		setOpen(not element.Open)
	end)
	return element
end

function tabMethods:AddInput(options)
	options = options or {}
	local height = options.Description and 56 or 44
	local row = newRow(self, height)
	rowText(row, options.Title or "Input", options.Description, 180, height)
	local box = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(150, 26),
		ClearTextOnFocus = false,
		PlaceholderText = options.Placeholder or "",
		Text = "",
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "Muted")
	round(box, 6)
	padding(box, 8, 0, 8, 0)
	local line = stroke(box, "Border")
	local element = {Type = "Input", Value = ""}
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

function tabMethods:AddKeybind(options)
	options = options or {}
	local height = options.Description and 56 or 44
	local row = newRow(self, height)
	rowText(row, options.Title or "Keybind", options.Description, 120, height)
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(86, 26),
		AutoButtonColor = false,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		Text = "",
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(button, "BackgroundColor3", "Surface")
	bind(button, "TextColor3", "Text")
	round(button, 6)
	local line = stroke(button, "Border")
	local element = {Type = "Keybind", Value = nil}
	local listening = false
	local function nameOf(key)
		return key and key.Name or "None"
	end
	local function toKey(value)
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
	function element:Set(value, silent)
		local key = toKey(value)
		element.Value = key
		button.Text = nameOf(key)
		if element.Flag then
			Library.Flags[element.Flag] = nameOf(key)
		end
		if not silent then
			fire(options.Changed, key)
		end
	end
	function element:Get()
		return nameOf(element.Value)
	end
	register(element, options.Flag, nameOf(toKey(options.Default)))
	element.Persist = options.Persist
	element:Set(options.Default, true)
	connect(button.MouseButton1Click, function()
		listening = true
		button.Text = "..."
		tween(line, {Color = Theme.Accent}, 0.15)
	end)
	connect(UserInputService.InputBegan, function(input, processed)
		if listening then
			if input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				tween(line, {Color = Theme.Border}, 0.15)
				if input.KeyCode == Enum.KeyCode.Escape then
					button.Text = nameOf(element.Value)
				elseif input.KeyCode == Enum.KeyCode.Backspace then
					element:Set(nil)
				else
					element:Set(input.KeyCode)
				end
			end
			return
		end
		if not processed and element.Value and input.KeyCode == element.Value then
			fire(options.Callback, element.Value)
		end
	end)
	return element
end

function tabMethods:AddColorPicker(options)
	options = options or {}
	local base = options.Description and 56 or 44
	local panelHeight = 112
	local row = newRow(self, base)
	rowText(row, options.Title or "Color", options.Description, 70, base)
	local swatch = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, math.floor((base - 18) / 2)),
		Size = UDim2.fromOffset(34, 18),
		BorderSizePixel = 0,
		Parent = row,
	})
	round(swatch, 5)
	stroke(swatch, "Border")
	local header = create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, base),
		Text = "",
		Parent = row,
	})
	hover(row, header)
	local panel = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, base),
		Size = UDim2.new(1, 0, 0, panelHeight),
		Visible = false,
		Parent = row,
	})
	local field = create("Frame", {
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.new(1, -64, 0, 96),
		BorderSizePixel = 0,
		Parent = panel,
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
		Size = UDim2.fromOffset(10, 10),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = field,
	})
	round(cursor, 5)
	create("UIStroke", {Thickness = 2, Color = Color3.new(1, 1, 1), Parent = cursor})
	local bar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 4),
		Size = UDim2.fromOffset(20, 96),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = panel,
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
	local hue, saturation, brightness = 0, 0, 1
	local element = {Type = "ColorPicker", Value = Color3.new(1, 1, 1), Open = false}
	local function paint()
		local color = Color3.fromHSV(hue, saturation, brightness)
		swatch.BackgroundColor3 = color
		field.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		cursor.Position = UDim2.fromScale(saturation, 1 - brightness)
		marker.Position = UDim2.new(0.5, 0, hue, 0)
		return color
	end
	function element:Set(color, silent)
		if typeof(color) ~= "Color3" then
			return
		end
		hue, saturation, brightness = color:ToHSV()
		commit(element, paint(), silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	local default = typeof(options.Default) == "Color3" and options.Default or Color3.new(1, 1, 1)
	register(element, options.Flag, default)
	element.Persist = options.Persist
	element:Set(default, true)
	local target = nil
	local function read(position)
		if target == "field" then
			saturation = math.clamp((position.X - field.AbsolutePosition.X) / math.max(field.AbsoluteSize.X, 1), 0, 1)
			brightness = 1 - math.clamp((position.Y - field.AbsolutePosition.Y) / math.max(field.AbsoluteSize.Y, 1), 0, 1)
		elseif target == "bar" then
			hue = math.clamp((position.Y - bar.AbsolutePosition.Y) / math.max(bar.AbsoluteSize.Y, 1), 0, 1)
		end
		commit(element, paint(), false, options.Callback)
	end
	local function grab(input, name)
		if pressed(input) then
			target = name
			self.Page.ScrollingEnabled = false
			read(input.Position)
		end
	end
	connect(field.InputBegan, function(input)
		grab(input, "field")
	end)
	connect(bar.InputBegan, function(input)
		grab(input, "bar")
	end)
	connect(UserInputService.InputChanged, function(input)
		if target and moved(input) then
			read(input.Position)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if target and pressed(input) then
			target = nil
			self.Page.ScrollingEnabled = true
		end
	end)
	connect(header.MouseButton1Click, function()
		element.Open = not element.Open
		if element.Open then
			panel.Visible = true
		end
		tween(row, {Size = UDim2.new(1, 0, 0, element.Open and (base + panelHeight + 8) or base)}, 0.22)
		if not element.Open then
			task.delay(0.24, function()
				if not element.Open then
					panel.Visible = false
				end
			end)
		end
	end)
	return element
end

function Library:CreateWindow(options)
	options = options or {}
	if options.Theme then
		Library:SetTheme(options.Theme)
	end
	if options.Accent then
		Theme.Accent = options.Accent
		refreshAll()
	end
	if options.ConfigFolder then
		Library.Folder = options.ConfigFolder
	end
	local window = {Tabs = {}, Active = nil, Visible = true}
	local touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local requested = options.Size or Vector2.new(640, 420)
	local width = math.min(requested.X, viewport.X - 24)
	local height = math.min(requested.Y, viewport.Y - 40)
	local compact = width < 560
	local sidebarWidth = options.SidebarWidth or (compact and 58 or 168)
	local topHeight = 52
	window.ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local gui = create("ScreenGui", {
		Name = options.Name or "FxLibrary",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(gui)
	window.Gui = gui
	local main = create("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, height),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = gui,
	})
	bind(main, "BackgroundColor3", "Background")
	round(main, 12)
	stroke(main, "Border")
	window.Main = main
	local scale = create("UIScale", {Scale = 1, Parent = main})
	local crown = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 4,
		Parent = main,
	})
	create("UIGradient", {
		Color = ColorSequence.new(Theme.Accent),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = crown,
	})
	themed(function()
		crown.UIGradient.Color = ColorSequence.new(Theme.Accent)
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
	local brand = create("Frame", {
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Parent = topbar,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		Parent = brand,
	})
	local brandIcon = icon(brand, options.Icon or "gem", 18, "Accent")
	brandIcon.LayoutOrder = 1
	local titleLabel = text({
		Font = Enum.Font.GothamBold,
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
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromOffset(72, topHeight),
		BackgroundTransparency = 1,
		Parent = topbar,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		Parent = controls,
	})
	local function control(name, order, callback)
		local button = create("TextButton", {
			Size = UDim2.fromOffset(32, 32),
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
	end
	draggable(topbar, main)
	local sidebar = create("Frame", {
		Position = UDim2.fromOffset(0, topHeight),
		Size = UDim2.new(0, sidebarWidth, 1, -topHeight),
		BackgroundTransparency = 1,
		Parent = main,
	})
	local sideLine = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		Parent = sidebar,
	})
	bind(sideLine, "BackgroundColor3", "Border")
	local tabList = create("ScrollingFrame", {
		Size = UDim2.new(1, -1, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = sidebar,
	})
	padding(tabList, 10, 12, 10, 12)
	create("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabList})
	local content = create("Frame", {
		Position = UDim2.fromOffset(sidebarWidth, topHeight),
		Size = UDim2.new(1, -sidebarWidth, 1, -topHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = main,
	})
	local function paintTab(tab, active, animate)
		local duration = animate and 0.18 or 0
		tween(tab.Button, {
			BackgroundTransparency = active and 0 or 1,
			BackgroundColor3 = active and Theme.Raised or Theme.Hover,
		}, duration)
		tween(tab.Indicator, {Size = UDim2.fromOffset(2, active and 16 or 0)}, duration)
		tween(tab.Symbol, {ImageColor3 = active and Theme.Accent or Theme.Muted}, duration)
		if tab.Label then
			tween(tab.Label, {TextColor3 = active and Theme.Text or Theme.Muted}, duration)
		end
	end
	function window:SelectTab(tab)
		if window.Active == tab then
			return
		end
		local previous = window.Active
		window.Active = tab
		if previous then
			previous.Page.Visible = false
			paintTab(previous, false, true)
		end
		tab.Page.Visible = true
		paintTab(tab, true, true)
	end
	function window:AddTab(tabOptions)
		tabOptions = tabOptions or {}
		local tab = {Window = window, Order = 1, Title = tabOptions.Title or "Tab"}
		for name, method in pairs(tabMethods) do
			tab[name] = method
		end
		local button = create("TextButton", {
			Name = tab.Title,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			LayoutOrder = #window.Tabs + 1,
			Parent = tabList,
		})
		round(button, 8)
		local indicator = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(2, 0),
			BorderSizePixel = 0,
			Parent = button,
		})
		bind(indicator, "BackgroundColor3", "Accent")
		round(indicator, 1)
		local symbol = icon(button, tabOptions.Icon, 18, "Muted")
		symbol.AnchorPoint = Vector2.new(0, 0.5)
		symbol.Position = compact and UDim2.new(0.5, -9, 0.5, 0) or UDim2.new(0, 14, 0.5, 0)
		local label = nil
		if not compact then
			label = text({
				Font = Enum.Font.GothamMedium,
				Text = tab.Title,
				Position = UDim2.fromOffset(44, 0),
				Size = UDim2.new(1, -52, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = button,
			})
		end
		tab.Button = button
		tab.Indicator = indicator
		tab.Symbol = symbol
		tab.Label = label
		local page = create("ScrollingFrame", {
			Name = tab.Title,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageTransparency = 0.2,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = false,
			Parent = content,
		})
		bind(page, "ScrollBarImageColor3", "Accent")
		padding(page, 16, 18, 16, 20)
		create("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page})
		local header = create("Frame", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			LayoutOrder = 0,
			Parent = page,
		})
		local headerTitle = text({
			Font = Enum.Font.GothamBold,
			TextSize = 20,
			Text = tab.Title,
			Size = UDim2.new(1, 0, 0, 26),
			Parent = header,
		})
		bind(headerTitle, "TextColor3", "Text")
		local headerLine = create("Frame", {
			Position = UDim2.fromOffset(0, 33),
			Size = UDim2.fromOffset(28, 2),
			BorderSizePixel = 0,
			Parent = header,
		})
		bind(headerLine, "BackgroundColor3", "Accent")
		tab.Page = page
		themed(function()
			paintTab(tab, window.Active == tab, false)
		end)
		connect(button.MouseEnter, function()
			if window.Active ~= tab then
				tween(button, {BackgroundTransparency = 0.6, BackgroundColor3 = Theme.Hover}, 0.12)
			end
		end)
		connect(button.MouseLeave, function()
			if window.Active ~= tab then
				tween(button, {BackgroundTransparency = 1}, 0.12)
			end
		end)
		connect(button.MouseButton1Click, function()
			window:SelectTab(tab)
		end)
		table.insert(window.Tabs, tab)
		if not window.Active then
			window:SelectTab(tab)
		end
		return tab
	end
	function window:Toggle(state)
		if state == nil then
			state = not window.Visible
		end
		window.Visible = state
		if state then
			main.Visible = true
			scale.Scale = 0.94
			tween(scale, {Scale = 1}, 0.25)
		else
			tween(scale, {Scale = 0.94}, 0.18)
			task.delay(0.18, function()
				if not window.Visible then
					main.Visible = false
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
	control("minus", 1, function()
		window:Toggle(false)
	end)
	control("x", 2, function()
		window:Destroy()
	end)
	connect(UserInputService.InputBegan, function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() then
			return
		end
		if input.KeyCode == window.ToggleKey then
			window:Toggle()
		end
	end)
	if options.Resizable ~= false then
		local minimum = options.MinSize or Vector2.new(compact and 320 or 460, 280)
		local grip = create("TextButton", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 6,
			Parent = main,
		})
		local gripIcon = icon(grip, "grip", 12, "Muted")
		gripIcon.AnchorPoint = Vector2.new(1, 1)
		gripIcon.Position = UDim2.new(1, -6, 1, -6)
		gripIcon.ZIndex = 6
		local sizing = false
		local origin = nil
		local startSize = nil
		local startPosition = nil
		connect(grip.InputBegan, function(input)
			if pressed(input) then
				sizing = true
				origin = input.Position
				startSize = Vector2.new(width, height)
				startPosition = main.Position
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if sizing and moved(input) then
				local area = workspace.CurrentCamera.ViewportSize
				local delta = input.Position - origin
				local newWidth = math.clamp(startSize.X + delta.X, minimum.X, area.X - 12)
				local newHeight = math.clamp(startSize.Y + delta.Y, minimum.Y, area.Y - 12)
				width = newWidth
				height = newHeight
				main.Size = UDim2.fromOffset(newWidth, newHeight)
				main.Position = UDim2.new(
					startPosition.X.Scale,
					startPosition.X.Offset + (newWidth - startSize.X) / 2,
					startPosition.Y.Scale,
					startPosition.Y.Offset + (newHeight - startSize.Y) / 2
				)
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if sizing and pressed(input) then
				sizing = false
			end
		end)
	end
	if options.ToggleButton == true or (options.ToggleButton == nil and touch) then
		local launcher = create("TextButton", {
			Name = "Launcher",
			Position = UDim2.new(0, 16, 0, 72),
			Size = UDim2.fromOffset(46, 46),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = gui,
		})
		bind(launcher, "BackgroundColor3", "Background")
		round(launcher, 23)
		stroke(launcher, "Accent", 0.35)
		local launcherIcon = icon(launcher, options.Icon or "gem", 20, "Accent")
		launcherIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		launcherIcon.Position = UDim2.fromScale(0.5, 0.5)
		launcherIcon.ZIndex = 21
		local travelled = 0
		local last = nil
		local holding = false
		connect(launcher.InputBegan, function(input)
			if pressed(input) then
				holding = true
				travelled = 0
				last = input.Position
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if holding and moved(input) then
				local delta = input.Position - last
				last = input.Position
				travelled = travelled + delta.Magnitude
				if travelled > 6 then
					launcher.Position = UDim2.new(
						launcher.Position.X.Scale,
						launcher.Position.X.Offset + delta.X,
						launcher.Position.Y.Scale,
						launcher.Position.Y.Offset + delta.Y
					)
				end
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if holding and pressed(input) then
				holding = false
				if travelled <= 6 then
					window:Toggle()
				end
			end
		end)
	end
	function window:AddSettingsTab(settingsOptions)
		settingsOptions = settingsOptions or {}
		local tab = window:AddTab({Title = settingsOptions.Title or "Ajustes", Icon = settingsOptions.Icon or "settings"})
		tab:AddSection("Interface")
		tab:AddColorPicker({
			Title = "Cor de destaque",
			Description = "Altera o tom dourado de toda a interface",
			Default = Theme.Accent,
			Flag = "FxAccent",
			Callback = function(color)
				Library:SetAccent(color)
			end,
		})
		if not touch then
			tab:AddKeybind({
				Title = "Tecla para abrir e fechar",
				Default = window.ToggleKey,
				Flag = "FxToggleKey",
				Changed = function(key)
					if key then
						window:SetToggleKey(key)
					end
				end,
			})
		end
		tab:AddSection("Configuracoes")
		local nameInput = tab:AddInput({
			Title = "Nome da config",
			Placeholder = "padrao",
			Default = "padrao",
			Flag = "FxConfigName",
			Persist = false,
		})
		local listing = tab:AddDropdown({
			Title = "Configs salvas",
			Values = Library:ListConfigs(),
			Flag = "FxConfigList",
			Persist = false,
			Callback = function(value)
				if value then
					nameInput:Set(value, true)
				end
			end,
		})
		tab:AddButton({
			Title = "Salvar config",
			Icon = "save",
			Callback = function()
				local ok, failure = Library:SaveConfig(nameInput:Get())
				listing:SetValues(Library:ListConfigs(), true)
				Library:Notify({
					Title = ok and "Config salva" or "Falha ao salvar",
					Content = ok and nameInput:Get() or tostring(failure),
					Icon = ok and "check" or "triangle-alert",
				})
			end,
		})
		tab:AddButton({
			Title = "Carregar config",
			Icon = "download",
			Callback = function()
				local ok, failure = Library:LoadConfig(nameInput:Get())
				Library:Notify({
					Title = ok and "Config carregada" or "Falha ao carregar",
					Content = ok and nameInput:Get() or tostring(failure),
					Icon = ok and "check" or "triangle-alert",
				})
			end,
		})
		tab:AddSection("Sessao")
		tab:AddButton({
			Title = "Descarregar interface",
			Description = "Remove a janela e desconecta todos os eventos",
			Icon = "power",
			Callback = function()
				window:Destroy()
			end,
		})
		return tab
	end
	window:Toggle(true)
	table.insert(Library.Windows, window)
	return window
end

return Library

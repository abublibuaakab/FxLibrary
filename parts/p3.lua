local noticeGui = nil
local noticeHolder = nil
local noticeOrder = 0

local noticeTypes = {
	Success = {Icon = "circle-check", Key = "Success"},
	Error = {Icon = "circle-x", Key = "Danger"},
	Warning = {Icon = "triangle-alert", Key = "Warning"},
	Info = {Icon = "info", Key = "Info"},
}

local function topInset()
	local inset = GuiService:GetGuiInset()
	return inset.Y
end

local function destroyNotices()
	if noticeGui then
		noticeGui:Destroy()
	end
	noticeGui = nil
	noticeHolder = nil
end

local function ensureNotices()
	if noticeHolder and noticeHolder.Parent then
		return noticeHolder
	end
	noticeGui = create("ScreenGui", {
		Name = "FxNotifications",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1001,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(noticeGui)
	local corner = Library.NotifyCorner
	local right = string.find(corner, "Right", 1, true) ~= nil
	local bottom = string.find(corner, "Bottom", 1, true) ~= nil
	local width = math.min(310, viewport().X - 32)
	noticeHolder = create("Frame", {
		AnchorPoint = Vector2.new(right and 1 or 0, bottom and 1 or 0),
		Position = UDim2.new(right and 1 or 0, right and -16 or 16, bottom and 1 or 0, bottom and -16 or (16 + topInset())),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = noticeGui,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left,
		VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top,
		Parent = noticeHolder,
	})
	return noticeHolder
end

function Library:SetNotifyCorner(corner)
	local valid = {TopRight = true, TopLeft = true, BottomRight = true, BottomLeft = true}
	if valid[corner] then
		Library.NotifyCorner = corner
		destroyNotices()
	end
end

function Library:Notify(options)
	options = options or {}
	local kind = noticeTypes[options.Type]
	local iconName = options.Icon or (kind and kind.Icon) or "bell"
	local color = kind and Theme[kind.Key] or Theme.Accent
	local holder = ensureNotices()
	local duration = options.Duration or 4
	local right = string.find(Library.NotifyCorner, "Right", 1, true) ~= nil
	local slide = right and 56 or -56
	noticeOrder = noticeOrder + 1
	local wrapper = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = noticeOrder,
		Parent = holder,
	})
	local card = create("CanvasGroup", {
		Position = UDim2.new(0, slide, 0, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		BackgroundColor3 = Theme.Background,
		BorderSizePixel = 0,
		Parent = wrapper,
	})
	round(card, 10)
	create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Border,
		Parent = card,
	})
	local inner = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = card,
	})
	listLayout(inner, 0)
	local body = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = inner,
	})
	padding(body, 46, 13, 14, 14)
	listLayout(body, 3)
	local symbol = create("ImageLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(15, 14),
		Size = UDim2.fromOffset(18, 18),
		ImageColor3 = color,
		ScaleType = Enum.ScaleType.Fit,
		Parent = body,
	})
	applyIcon(symbol, iconName)
	symbol.Parent = card
	text({
		Weight = Enum.FontWeight.Medium,
		Text = options.Title or "Fx Library",
		Size = UDim2.new(1, 0, 0, 18),
		LayoutOrder = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = body,
	})
	if options.Content and options.Content ~= "" then
		text({
			TextSize = 12,
			TextColor3 = Theme.Muted,
			Text = options.Content,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 2,
			Parent = body,
		})
	end
	local track = create("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = inner,
	})
	local bar = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = track,
	})
	local closed = false
	local function dismiss()
		if closed then
			return
		end
		closed = true
		tween(card, {Position = UDim2.new(0, slide, 0, 0), GroupTransparency = 1}, 0.25)
		task.delay(0.3, function()
			wrapper:Destroy()
		end)
	end
	connect(card.InputBegan, function(input)
		if pressed(input) then
			dismiss()
		end
	end)
	tween(card, {Position = UDim2.new(0, 0, 0, 0), GroupTransparency = 0}, 0.35)
	tween(bar, {Size = UDim2.new(0, 0, 1, 0)}, duration, Enum.EasingStyle.Linear)
	task.delay(duration, dismiss)
	local children = {}
	for index, child in ipairs(holder:GetChildren()) do
		if child:IsA("Frame") then
			table.insert(children, child)
		end
	end
	if #children > 5 then
		table.sort(children, function(first, second)
			return first.LayoutOrder < second.LayoutOrder
		end)
		children[1]:Destroy()
	end
end

function Library:Overlay(options)
	options = options or {}
	local gui = getOverlay()
	local showFps = options.Fps ~= false
	local showPing = options.Ping ~= false
	local bar = create("Frame", {
		Position = UDim2.fromOffset(16, 16 + topInset()),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = gui,
	})
	round(bar, 8)
	create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Border,
		Parent = bar,
	})
	padding(bar, 12, 0, 12, 0)
	local layout = listLayout(bar, 8, Enum.FillDirection.Horizontal)
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	local mark = icon(bar, options.Icon or "gem", 14, "Accent", true)
	mark.LayoutOrder = 1
	mark.ZIndex = 6
	local label = text({
		Weight = Enum.FontWeight.Medium,
		TextSize = 12,
		Text = options.Title or "Fx Library",
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		ZIndex = 6,
		Parent = bar,
	})
	local stats = text({
		TextSize = 12,
		TextColor3 = Theme.Muted,
		Text = "",
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 3,
		ZIndex = 6,
		Parent = bar,
	})
	local frames = 0
	connect(RunService.RenderStepped, function()
		frames = frames + 1
	end)
	local function readPing()
		local ok, value = pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		return ok and math.floor(value) or 0
	end
	task.spawn(function()
		while bar.Parent do
			task.wait(0.5)
			local parts = {}
			if showFps then
				table.insert(parts, math.floor(frames * 2) .. " FPS")
			end
			if showPing then
				table.insert(parts, readPing() .. " ms")
			end
			frames = 0
			stats.Text = table.concat(parts, "  |  ")
		end
	end)
	connect(bar.InputBegan, function(input)
		if pressed(input) then
			local origin = input.Position
			local start = bar.Position
			drag(input, function(position)
				local delta = position - origin
				bar.Position = UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
			end)
		end
	end)
	local object = {Frame = bar}
	function object:SetTitle(value)
		label.Text = value
	end
	function object:SetVisible(state)
		bar.Visible = state
	end
	function object:Destroy()
		bar:Destroy()
	end
	return object
end

function Library:SerializeConfig()
	local data = {}
	for flag, element in pairs(Library.Elements) do
		if element.Persist ~= false then
			data[flag] = encode(element:Get())
		end
	end
	return data
end

function Library:ApplyConfig(data)
	for flag, value in pairs(data) do
		local element = Library.Elements[flag]
		if element and element.Persist ~= false then
			pcall(function()
				element:Set(decode(value))
			end)
		end
	end
end

local function filesReady()
	return writefile ~= nil and readfile ~= nil and isfile ~= nil and isfolder ~= nil and makefolder ~= nil
end

local function ensureFolder()
	if not isfolder(Library.Folder) then
		makefolder(Library.Folder)
	end
end

function Library:SaveConfig(name)
	if not filesReady() then
		return false, "Executor sem suporte a arquivos"
	end
	ensureFolder()
	writefile(Library.Folder .. "/" .. name .. ".json", HttpService:JSONEncode(Library:SerializeConfig()))
	return true
end

function Library:LoadConfig(name)
	if not filesReady() then
		return false, "Executor sem suporte a arquivos"
	end
	local path = Library.Folder .. "/" .. name .. ".json"
	if not isfile(path) then
		return false, "Config nao encontrada"
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(data) ~= "table" then
		return false, "Config invalida"
	end
	Library:ApplyConfig(data)
	return true
end

function Library:DeleteConfig(name)
	if not (delfile and isfile) then
		return false, "Executor sem suporte a apagar arquivos"
	end
	local path = Library.Folder .. "/" .. name .. ".json"
	if not isfile(path) then
		return false, "Config nao encontrada"
	end
	local ok = pcall(delfile, path)
	return ok, ok and nil or "Falha ao apagar"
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

function Library:ExportConfig()
	return HttpService:JSONEncode(Library:SerializeConfig())
end

function Library:ImportConfig(content)
	local ok, data = pcall(function()
		return HttpService:JSONDecode(content)
	end)
	if not ok or type(data) ~= "table" then
		return false, "Texto invalido"
	end
	Library:ApplyConfig(data)
	return true
end

function Library:SetAutoload(name)
	if not filesReady() then
		return false, "Executor sem suporte a arquivos"
	end
	ensureFolder()
	writefile(Library.Folder .. "/autoload.txt", name or "")
	return true
end

function Library:GetAutoload()
	if not filesReady() then
		return nil
	end
	local path = Library.Folder .. "/autoload.txt"
	if isfile(path) then
		local name = readfile(path)
		if name ~= "" then
			return name
		end
	end
	return nil
end

function Library:AutoloadConfig()
	local name = Library:GetAutoload()
	if name then
		return Library:LoadConfig(name)
	end
	return false, "Sem autoload"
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
	Library.Listeners = {}
	overlay = nil
	inputReady = false
	table.clear(keys)
	capture.Active = nil
	popup.Frame = nil
	popup.Owner = nil
	tip.Frame = nil
	tip.Label = nil
	noticeGui = nil
	noticeHolder = nil
end

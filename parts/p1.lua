local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local Stats = game:GetService("Stats")

local iconSource = "https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"
local fontFamily = "rbxasset://fonts/families/GothamSSm.json"

local Library = {
	Version = "1.1.0",
	Flags = {},
	Elements = {},
	Windows = {},
	Connections = {},
	Refreshers = {},
	Guis = {},
	Listeners = {},
	Folder = "FxLibrary",
	Touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
	NotifyCorner = "TopRight",
	ThemeName = "Champagne",
}

local statusColors = {
	Danger = Color3.fromRGB(190, 96, 96),
	Success = Color3.fromRGB(112, 170, 128),
	Warning = Color3.fromRGB(214, 170, 84),
	Info = Color3.fromRGB(120, 156, 200),
}

local function palette(values)
	local result = {}
	for key, value in pairs(statusColors) do
		result[key] = value
	end
	for key, value in pairs(values) do
		result[key] = value
	end
	return result
end

local Themes = {
	Champagne = palette({
		Background = Color3.fromRGB(10, 10, 11),
		Surface = Color3.fromRGB(16, 16, 18),
		Raised = Color3.fromRGB(23, 23, 26),
		Hover = Color3.fromRGB(31, 31, 35),
		Border = Color3.fromRGB(40, 40, 45),
		Accent = Color3.fromRGB(201, 168, 106),
		Text = Color3.fromRGB(236, 232, 224),
		Muted = Color3.fromRGB(128, 126, 121),
	}),
	Obsidian = palette({
		Background = Color3.fromRGB(8, 9, 12),
		Surface = Color3.fromRGB(14, 16, 21),
		Raised = Color3.fromRGB(20, 23, 30),
		Hover = Color3.fromRGB(28, 32, 41),
		Border = Color3.fromRGB(38, 43, 54),
		Accent = Color3.fromRGB(125, 160, 214),
		Text = Color3.fromRGB(230, 234, 240),
		Muted = Color3.fromRGB(116, 124, 138),
	}),
	Platinum = palette({
		Background = Color3.fromRGB(12, 12, 13),
		Surface = Color3.fromRGB(18, 18, 20),
		Raised = Color3.fromRGB(25, 25, 28),
		Hover = Color3.fromRGB(34, 34, 38),
		Border = Color3.fromRGB(44, 44, 49),
		Accent = Color3.fromRGB(214, 214, 220),
		Text = Color3.fromRGB(240, 240, 243),
		Muted = Color3.fromRGB(134, 134, 140),
	}),
	RoseGold = palette({
		Background = Color3.fromRGB(13, 10, 11),
		Surface = Color3.fromRGB(19, 15, 16),
		Raised = Color3.fromRGB(26, 20, 22),
		Hover = Color3.fromRGB(35, 28, 30),
		Border = Color3.fromRGB(48, 38, 41),
		Accent = Color3.fromRGB(214, 150, 140),
		Text = Color3.fromRGB(240, 230, 228),
		Muted = Color3.fromRGB(140, 124, 122),
	}),
	Emerald = palette({
		Background = Color3.fromRGB(8, 11, 10),
		Surface = Color3.fromRGB(13, 17, 15),
		Raised = Color3.fromRGB(19, 24, 21),
		Hover = Color3.fromRGB(26, 33, 29),
		Border = Color3.fromRGB(36, 46, 41),
		Accent = Color3.fromRGB(96, 190, 150),
		Text = Color3.fromRGB(230, 238, 234),
		Muted = Color3.fromRGB(116, 132, 124),
	}),
	Light = palette({
		Background = Color3.fromRGB(247, 245, 241),
		Surface = Color3.fromRGB(238, 235, 229),
		Raised = Color3.fromRGB(255, 255, 255),
		Hover = Color3.fromRGB(241, 238, 232),
		Border = Color3.fromRGB(221, 217, 209),
		Accent = Color3.fromRGB(160, 124, 58),
		Text = Color3.fromRGB(28, 26, 22),
		Muted = Color3.fromRGB(118, 113, 104),
	}),
}

local Theme = {}
for key, value in pairs(Themes.Champagne) do
	Theme[key] = value
end

Library.Theme = Theme
Library.Themes = Themes
Library.ThemeNames = {"Champagne", "Obsidian", "Platinum", "RoseGold", "Emerald", "Light"}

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
	local snapshot = table.clone(Library.Refreshers)
	for index, refresh in ipairs(snapshot) do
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

local fontCache = {}

local function fontOf(weight)
	weight = weight or Enum.FontWeight.Regular
	if not fontCache[weight] then
		fontCache[weight] = Font.new(fontFamily, weight, Enum.FontStyle.Normal)
	end
	return fontCache[weight]
end

local function text(properties)
	local base = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = fontOf(properties.Weight),
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for key, value in pairs(properties) do
		if key ~= "Weight" then
			base[key] = value
		end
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

local function staticStroke(parent, key, transparency)
	return create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme[key or "Border"],
		Transparency = transparency or 0,
		Parent = parent,
	})
end

local function accentStroke(parent, rotation, transparency)
	local line = create("UIStroke", {
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.new(1, 1, 1),
		Transparency = transparency or 0,
		Parent = parent,
	})
	local gradient = create("UIGradient", {Rotation = rotation or 90, Parent = line})
	themed(function()
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.Accent),
			ColorSequenceKeypoint.new(0.4, Theme.Border),
			ColorSequenceKeypoint.new(1, Theme.Border),
		})
	end)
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

local function listLayout(parent, gap, direction)
	return create("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		FillDirection = direction or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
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

local function inside(position, object)
	local origin = object.AbsolutePosition
	local size = object.AbsoluteSize
	return position.X >= origin.X and position.X <= origin.X + size.X and position.Y >= origin.Y and position.Y <= origin.Y + size.Y
end

local function drag(input, update, finish)
	update(input.Position)
	local moveConnection = nil
	local endConnection = nil
	local stopped = false
	local function stop()
		if stopped then
			return
		end
		stopped = true
		if moveConnection then
			moveConnection:Disconnect()
		end
		if endConnection then
			endConnection:Disconnect()
		end
		if finish then
			finish()
		end
	end
	moveConnection = UserInputService.InputChanged:Connect(function(change)
		if change == input or change.UserInputType == Enum.UserInputType.MouseMovement then
			update(change.Position)
		end
	end)
	endConnection = UserInputService.InputEnded:Connect(function(change)
		if pressed(change) then
			stop()
		end
	end)
	return stop
end

local iconSet = nil
local iconCache = {}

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
	local asset = iconCache[name]
	if asset == nil then
		local set = loadIcons()
		if set then
			local ok, result = pcall(set.GetAsset, name)
			if ok and type(result) == "table" and result.Url then
				asset = result
			end
		end
		iconCache[name] = asset or false
	end
	if asset then
		image.Image = asset.Url
		image.ImageRectSize = asset.ImageRectSize
		image.ImageRectOffset = asset.ImageRectOffset
		return true
	end
	return false
end

local function icon(parent, name, size, key, static)
	local image = create("ImageLabel", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(size, size),
		ScaleType = Enum.ScaleType.Fit,
		Parent = parent,
	})
	if static then
		image.ImageColor3 = Theme[key or "Muted"]
	else
		bind(image, "ImageColor3", key or "Muted")
	end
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
		if element.Flag then
			for index, listener in ipairs(Library.Listeners) do
				fire(listener, element.Flag, value)
			end
		end
	end
end

local function register(element, flag, default)
	element.Flag = flag
	if flag then
		Library.Flags[flag] = default
		Library.Elements[flag] = element
	end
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

local function ripple(target, position)
	local size = math.max(target.AbsoluteSize.X, target.AbsoluteSize.Y) * 1.6
	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(position.X - target.AbsolutePosition.X, position.Y - target.AbsolutePosition.Y),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		Parent = target,
	})
	round(dot, 999)
	tween(dot, {Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1}, 0.55)
	task.delay(0.57, function()
		dot:Destroy()
	end)
end

function Library:SetTheme(value)
	if type(value) == "string" then
		local preset = Themes[value]
		if preset then
			for key, color in pairs(preset) do
				Theme[key] = color
			end
			Library.ThemeName = value
		end
	elseif type(value) == "table" then
		for key, color in pairs(value) do
			if Theme[key] ~= nil then
				Theme[key] = color
			end
		end
	end
	refreshAll()
end

function Library:SetAccent(color)
	Theme.Accent = color
	refreshAll()
end

function Library:OnChange(callback)
	table.insert(Library.Listeners, callback)
end

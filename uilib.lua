local VERSION = "1.3.0"

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = {
	Background   = Color3.fromRGB(16, 17, 20),
	Secondary    = Color3.fromRGB(26, 27, 31),
	Element      = Color3.fromRGB(26, 27, 31),
	ElementHover = Color3.fromRGB(40, 41, 46),
	Off          = Color3.fromRGB(70, 72, 79),
	BorderHover  = Color3.fromRGB(89, 91, 99),
	Stroke       = Color3.fromRGB(70, 72, 79),
	Text         = Color3.fromRGB(242, 243, 245),
	SubText      = Color3.fromRGB(168, 170, 178),
	Accent       = Color3.fromRGB(232, 234, 238),
	Success      = Color3.fromRGB(115, 200, 150),
	Warning      = Color3.fromRGB(240, 180, 90),
	Danger       = Color3.fromRGB(230, 95, 95),
	Info         = Color3.fromRGB(186, 200, 224),
}

local STROKE_T = 0
local TI  = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TI_S = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local FONT_BOLD   = Enum.Font.GothamBold
local FONT_MEDIUM = Enum.Font.GothamMedium
local FONT_MAIN   = Enum.Font.Gotham
local FONT_MONO   = Enum.Font.Code

local NoirUI = {}
NoirUI.__index = NoirUI
NoirUI.Theme = Theme
NoirUI.Flags = {}
NoirUI.Version = VERSION
NoirUI._windows = {}

local function create(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	if children then
		for _, c in ipairs(children) do
			c.Parent = inst
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(parent, r)
	return create("UICorner", { CornerRadius = UDim.new(0, r or 10), Parent = parent })
end

local function stroke(parent, color, transparency, thickness)
	return create("UIStroke", {
		Color = color or Theme.Stroke,
		Transparency = transparency == nil and STROKE_T or transparency,
		Thickness = thickness or 1,
		Parent = parent,
	})
end

local function tween(obj, props, info)
	local t = TweenService:Create(obj, info or TI, props)
	t:Play()
	return t
end

local function getGuiParent()
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then return hui end
	end
	if get_hidden_gui then
		local ok, hui = pcall(get_hidden_gui)
		if ok and hui then return hui end
	end
	local ok, cg = pcall(function()
		return (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
	end)
	return ok and cg or game:GetService("CoreGui")
end

local function makeDraggable(frame, handle)
	local dragging = false
	local dragInput = nil
	local startPos = nil
	local startFramePos = nil

	handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = inp.Position
			startFramePos = frame.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			dragInput = inp
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if dragging and inp == dragInput and startPos and startFramePos then
			local delta = inp.Position - startPos
			frame.Position = UDim2.new(
				startFramePos.X.Scale, startFramePos.X.Offset + delta.X,
				startFramePos.Y.Scale, startFramePos.Y.Offset + delta.Y
			)
		end
	end)
end

local function bindDrag(region, onUpdate)
	local dragging = false
	local function upd(inp)
		local ap, sz = region.AbsolutePosition, region.AbsoluteSize
		if sz.X <= 0 or sz.Y <= 0 then return end
		local ax = math.clamp((inp.Position.X - ap.X) / sz.X, 0, 1)
		local ay = math.clamp((inp.Position.Y - ap.Y) / sz.Y, 0, 1)
		onUpdate(ax, ay)
	end

	region.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			upd(inp)
		end
	end)
	region.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			upd(inp)
		end
	end)
end

local BUILDER_ICONS = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"

local ICONS = {
	home = "house", user = "person", users = "two-people", person = "person",
	gear = "gear", settings = "gear", config = "gear",
	star = "star", zap = "lightning-bolt", bolt = "lightning-bolt", speed = "speedometer",
	shield = "shield-check", bell = "bell", eye = "eye", heart = "heart",
	wrench = "hammer-code", tools = "hammer-code", search = "magnifying-glass", layers = "two-stacked-squares",
	play = "play-large", pause = "pause-large", music = "music-note", video = "video-camera", image = "image",
	file = "document", folder = "folder", clock = "clock", calendar = "calendar", globe = "globe-simplified",
	lock = "lock-closed", moon = "moon", sun = "sun", flame = "flame", fire = "flame",
	gem = "diamond", diamond = "diamond", trophy = "trophy", target = "crosshairs", crosshair = "crosshairs",
	keyboard = "keyboard", gamepad = "controller", tag = "tag", key = "key",
	cart = "shopping-cart", shop = "shopping-cart", copy = "clipboard-pencil",
	trash = "trash-can", delete = "trash-can", pen = "pencil", edit = "pencil-square", palette = "eyedropper",
	gift = "gift-box", bookmark = "bookmark", pin = "location-pin", link = "chain-link", list = "list", grid = "grid", github = "github",
	circle = "circle", check = "check", success = "circle-check", x = "x", close = "x", error = "circle-x",
	minus = "minus", plus = "plus-large", add = "plus-large", info = "circle-i",
	warning = "triangle-exclamation", alert = "triangle-exclamation",
	["chevron-down"] = "chevron-small-down", ["chevron-up"] = "chevron-small-up",
	["chevron-left"] = "chevron-small-left", ["chevron-right"] = "chevron-small-right",
	chevron_down = "chevron-small-down", chevron_up = "chevron-small-up",
	discord = "discord", youtube = "youtube",
}

NoirUI.Icons = ICONS

local function makeIcon(icon, size, color, filled)
	if typeof(icon) ~= "string" or icon == "" then
		icon = "circle"
	end
	if string.find(icon, "rbxasset", 1, true) then
		return create("ImageLabel", {
			BackgroundTransparency = 1,
			Image = icon,
			ImageColor3 = color or Theme.SubText,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(size or 18, size or 18),
		})
	end
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Text = ICONS[string.lower(icon)] or icon,
		FontFace = Font.new(BUILDER_ICONS, filled and Enum.FontWeight.Bold or Enum.FontWeight.Regular),
		TextColor3 = color or Theme.SubText,
		TextScaled = true,
		Size = UDim2.fromOffset(size or 18, size or 18),
	})
end

local function setIconColor(gui, color)
	if gui:IsA("TextLabel") then
		tween(gui, { TextColor3 = color })
	elseif gui:IsA("ImageLabel") then
		tween(gui, { ImageColor3 = color })
	end
end

local function setIconFilled(gui, filled)
	if gui:IsA("TextLabel") then
		gui.FontFace = Font.new(BUILDER_ICONS, filled and Enum.FontWeight.Bold or Enum.FontWeight.Regular)
	end
end

local function roundToStep(v, step)
	step = step or 1
	return math.floor(v / step + 0.5) * step
end

local function formatNumber(v, step)
	step = step or 1
	local decimals = 0
	if step < 1 then
		local s = tostring(step)
		local dot = string.find(s, "%.")
		if dot then decimals = #s - dot end
	end
	return string.format("%." .. decimals .. "f", v)
end

local ScreenGui = create("ScreenGui", {
	Name = "NoirUI_" .. VERSION,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
})
pcall(function()
	if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
end)
ScreenGui.Parent = getGuiParent()

local NotifHolder = create("Frame", {
	Name = "Notifications",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.new(0, 280, 1, -32),
	Parent = ScreenGui,
}, {
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

local NOTIF_COLORS = {
	info = Theme.Info,
	success = Theme.Success,
	warning = Theme.Warning,
	error = Theme.Danger,
}

function NoirUI:Notify(cfg)
	cfg = cfg or {}
	local dur = cfg.Duration or 4
	local accentColor = NOTIF_COLORS[cfg.Type or "info"] or Theme.Accent

	local card = create("Frame", {
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 300, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		Parent = NotifHolder,
	})
	corner(card, 10)
	local st = stroke(card, Theme.Secondary:Lerp(accentColor, 0.5), 1)

	local notifIcons = { info = "info", success = "success", warning = "warning", error = "error" }
	local timerBar = nil
	local nIcon = makeIcon(cfg.Icon or notifIcons[cfg.Type or "info"] or "info", 18, accentColor)
	nIcon.AnchorPoint = Vector2.new(0, 0.5)
	nIcon.Position = UDim2.new(0, 12, 0.5, 0)
	if nIcon:IsA("TextLabel") then
		nIcon.TextTransparency = 1
	elseif nIcon:IsA("ImageLabel") then
		nIcon.ImageTransparency = 1
	end
	nIcon.Parent = card

	timerBar = create("Frame", {
		BackgroundColor3 = accentColor,
		BackgroundTransparency = 0.5,
		Position = UDim2.new(0, 16, 1, -7),
		Size = UDim2.new(1, -32, 0, 2),
		BorderSizePixel = 0,
		Parent = card,
	})

	local content = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 38, 0, 0),
		Size = UDim2.new(1, -48, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 16) }),
	})

	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1,
		Text = cfg.Title or "Notification",
		TextTransparency = 1,
		Font = FONT_BOLD,
		TextColor3 = Theme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = content,
	})

	local bodyLbl = nil
	if cfg.Content then
		bodyLbl = create("TextLabel", {
			BackgroundTransparency = 1,
			Text = cfg.Content,
			TextTransparency = 1,
			Font = FONT_MAIN,
			TextColor3 = Theme.SubText,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Parent = content,
		})
	end

	local dismiss = create("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Parent = card,
	})
	local dismissed = false
	local function close()
		if dismissed then return end
		dismissed = true
		tween(card, { BackgroundTransparency = 1 })
		tween(st, { Transparency = 1 })
		if nIcon:IsA("TextLabel") then
			tween(nIcon, { TextTransparency = 1 })
		elseif nIcon:IsA("ImageLabel") then
			tween(nIcon, { ImageTransparency = 1 })
		end
		tween(titleLbl, { TextTransparency = 1 })
		if bodyLbl then tween(bodyLbl, { TextTransparency = 1 }) end
		if timerBar then tween(timerBar, { BackgroundTransparency = 1 }) end
		task.wait(0.2)
		card:Destroy()
	end
	dismiss.Activated:Connect(close)

	tween(card, { BackgroundTransparency = 0 }, TI_S)
	tween(st, { Transparency = STROKE_T }, TI_S)
	if nIcon:IsA("TextLabel") then
		tween(nIcon, { TextTransparency = 0 }, TI_S)
	elseif nIcon:IsA("ImageLabel") then
		tween(nIcon, { ImageTransparency = 0 }, TI_S)
	end
	tween(titleLbl, { TextTransparency = 0 }, TI_S)
	if bodyLbl then tween(bodyLbl, { TextTransparency = 0 }, TI_S) end
	if timerBar then
		local barTween = TweenService:Create(timerBar, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) })
		barTween:Play()
	end

	task.delay(dur, close)
end

function NoirUI:SetTheme(newTheme)
	for k, v in pairs(newTheme or {}) do
		Theme[k] = v
	end
end

function NoirUI:GetVersion()
	return VERSION
end

function NoirUI:DestroyAll()
	for _, w in ipairs(self._windows) do
		pcall(function() w:Destroy() end)
	end
	self._windows = {}
end

function NoirUI:CreateWindow(cfg)
	cfg = cfg or {}
	local accent = cfg.Accent or Theme.Accent

	local winSize = cfg.Size
	if typeof(winSize) == "Vector2" then
		winSize = UDim2.fromOffset(winSize.X, winSize.Y)
	elseif typeof(winSize) ~= "UDim2" then
		winSize = UDim2.fromOffset(700, 480)
	end
	local fullW = winSize.X.Offset
	local fullH = winSize.Y.Offset
	local TOPBAR_H = 54
	local SIDEBAR_W = 168

	local Window = { Tabs = {}, _current = nil, _destroyed = false, _toggleConn = nil }

	local BG = create("CanvasGroup", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = winSize,
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = ScreenGui,
	})
	corner(BG, 16)
	stroke(BG, Theme.Stroke, STROKE_T)

	local TopBar = create("Frame", {
		Name = "TopBar",
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0,
		Size = UDim2.new(1, 0, 0, TOPBAR_H),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = BG,
	})
	stroke(TopBar, Theme.Stroke, STROKE_T)

	local winIcon = makeIcon(cfg.Icon, 18, accent)
	winIcon.AnchorPoint = Vector2.new(0, 0.5)
	winIcon.Position = UDim2.new(0, 14, 0.5, 0)
	winIcon.Parent = TopBar

	create("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Text = cfg.Title or "NoirUI",
		Font = FONT_BOLD,
		TextColor3 = Theme.Text,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 40, 0.5, 0),
		Size = UDim2.new(1, -120, 0, 22),
		Parent = TopBar,
	})

	if cfg.Subtitle then
		create("TextLabel", {
			Name = "Subtitle",
			BackgroundTransparency = 1,
			Text = cfg.Subtitle,
			Font = FONT_MAIN,
			TextColor3 = Theme.SubText,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 40, 0.5, 13),
			Size = UDim2.new(1, -120, 0, 14),
			Parent = TopBar,
		})
	end

	local function ctrlBtn(iconName, offsetX, hoverColor)
		local b = create("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Element,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, offsetX, 0.5, 0),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 6,
			Parent = TopBar,
		})
		corner(b, 6)
		local ic = makeIcon(iconName, 16, Theme.SubText)
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.new(0.5, 0, 0.5, 0)
		ic.Parent = b
		b.MouseEnter:Connect(function()
			tween(b, { BackgroundTransparency = 0 })
			setIconColor(ic, hoverColor or Theme.Text)
		end)
		b.MouseLeave:Connect(function()
			tween(b, { BackgroundTransparency = 1 })
			setIconColor(ic, Theme.SubText)
		end)
		return b
	end

	local CloseBtn = ctrlBtn("x", -10, Theme.Danger)
	local MinBtn = ctrlBtn("minus", -42, Theme.Text)

	local Body = create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, TOPBAR_H),
		Size = UDim2.new(1, 0, 1, -TOPBAR_H),
		Parent = BG,
	})

	local TabList = create("ScrollingFrame", {
		Name = "TabList",
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Size = UDim2.new(0, SIDEBAR_W, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Stroke,
		ScrollBarImageTransparency = 0.6,
		Parent = Body,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 10),
		}),
	})

	create("Frame", {
		Name = "SideDivider",
		BackgroundColor3 = Theme.Stroke,
		BackgroundTransparency = STROKE_T,
		BorderSizePixel = 0,
		Position = UDim2.new(0, SIDEBAR_W, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		ZIndex = 2,
		Parent = Body,
	})

	local Content = create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, SIDEBAR_W + 1, 0, 0),
		Size = UDim2.new(1, -SIDEBAR_W - 1, 1, 0),
		Parent = Body,
	})

	create("TextLabel", {
		Name = "Version",
		BackgroundTransparency = 1,
		Text = "NoirUI v" .. NoirUI.Version,
		Font = FONT_MAIN,
		TextColor3 = Theme.SubText,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -10),
		Size = UDim2.new(0, 120, 0, 14),
		Parent = Body,
		ZIndex = 3,
	})

	if cfg.Draggable ~= false then
		makeDraggable(BG, TopBar)
	end

	tween(BG, { GroupTransparency = 0 }, TI_S)

	local hidden = false
	local minimized = false

	function Window:Show()
		if Window._destroyed then return end
		hidden = false
		BG.Visible = true
	end

	function Window:Hide()
		hidden = true
		BG.Visible = false
	end

	function Window:Toggle()
		if hidden then Window:Show() else Window:Hide() end
	end

	function Window:IsVisible()
		return not hidden and BG.Visible
	end

	function Window:SetTitle(title)
		local t = TopBar:FindFirstChild("Title")
		if t then t.Text = title end
	end

	function Window:SetIcon(newIcon)
		local old = winIcon
		winIcon = makeIcon(newIcon, 18, accent)
		winIcon.AnchorPoint = Vector2.new(0, 0.5)
		winIcon.Position = UDim2.new(0, 14, 0.5, 0)
		winIcon.Parent = TopBar
		old:Destroy()
	end

	function Window:Notify(notifyCfg)
		NoirUI:Notify(notifyCfg)
	end

	function Window:Destroy()
		if Window._destroyed then return end
		Window._destroyed = true
		if Window._toggleConn then
			Window._toggleConn:Disconnect()
		end
		for _, tab in ipairs(Window.Tabs) do
			for _, conn in ipairs(tab._conns or {}) do
				conn:Disconnect()
			end
		end
		tween(BG, { GroupTransparency = 1 })
		task.wait(0.2)
		BG:Destroy()
		for i, w in ipairs(NoirUI._windows) do
			if w == Window then
				table.remove(NoirUI._windows, i)
				break
			end
		end
	end

	CloseBtn.Activated:Connect(function()
		Window:Destroy()
	end)

	MinBtn.Activated:Connect(function()
		minimized = not minimized
		if minimized then
			Body.Visible = false
			tween(BG, { Size = UDim2.fromOffset(fullW, TOPBAR_H) }, TI_S)
		else
			Body.Visible = true
			tween(BG, { Size = UDim2.fromOffset(fullW, fullH) }, TI_S)
		end
	end)

	local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
	if cfg.NoToggle ~= true and toggleKey then
		Window._toggleConn = UserInputService.InputBegan:Connect(function(inp, gp)
			if gp then return end
			if inp.KeyCode == toggleKey then
				Window:Toggle()
			end
		end)
	end

	table.insert(NoirUI._windows, Window)

	function Window:CreateTab(tcfg)
		if typeof(tcfg) == "string" then
			tcfg = { Name = tcfg, Icon = nil }
		end
		tcfg = tcfg or {}
		local Tab = { _order = 0, _conns = {} }

		local btn = create("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Element,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 40),
			Parent = TabList,
		})
		corner(btn, 10)

		local ic = makeIcon(tcfg.Icon or "circle", 18, Theme.SubText)
		ic.AnchorPoint = Vector2.new(0, 0.5)
		ic.Position = UDim2.new(0, 8, 0.5, 0)
		ic.Parent = btn

		local nameLbl = create("TextLabel", {
			BackgroundTransparency = 1,
			Text = tcfg.Name or "Tab",
			Font = FONT_MEDIUM,
			TextColor3 = Theme.SubText,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 32, 0.5, 0),
			Size = UDim2.new(1, -38, 1, 0),
			Parent = btn,
		})

		local pageWrap = create("CanvasGroup", {
			Name = "Page",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			Visible = false,
			GroupTransparency = 0,
			Parent = Content,
		})

		local page = create("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Stroke,
			ScrollBarImageTransparency = 0.6,
			Parent = pageWrap,
		}, {
			create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			create("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
		})

		local function select()
			if Window._current == Tab then return end
			for _, t in ipairs(Window.Tabs) do
				if t ~= Tab then
					t._wrap.Visible = false
					tween(t._btn, { BackgroundTransparency = 1 })
					setIconColor(t._icon, Theme.SubText)
					setIconFilled(t._icon, false)
					tween(t._name, { TextColor3 = Theme.SubText })
				end
			end
			Window._current = Tab
			pageWrap.Visible = true
			pageWrap.GroupTransparency = 1
			tween(pageWrap, { GroupTransparency = 0 })
			tween(btn, { BackgroundTransparency = 0 })
			setIconColor(ic, accent)
			setIconFilled(ic, true)
			tween(nameLbl, { TextColor3 = Theme.Text })
		end

		btn.MouseEnter:Connect(function()
			if not pageWrap.Visible then tween(btn, { BackgroundTransparency = 0.55 }) end
		end)
		btn.MouseLeave:Connect(function()
			if not pageWrap.Visible then tween(btn, { BackgroundTransparency = 1 }) end
		end)
		btn.Activated:Connect(select)

		Tab._btn, Tab._icon, Tab._name = btn, ic, nameLbl
		Tab._page, Tab._wrap, Tab._select = page, pageWrap, select
		Tab.Instance = pageWrap
		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then select() end

		function Tab:SetIcon(newIcon)
			local old = ic
			local selected = Window._current == Tab
			ic = makeIcon(newIcon or "circle", 18, selected and accent or Theme.SubText, selected)
			ic.AnchorPoint = Vector2.new(0, 0.5)
			ic.Position = UDim2.new(0, 8, 0.5, 0)
			ic.Parent = btn
			Tab._icon = ic
			old:Destroy()
		end

		function Tab:SetName(newName)
			nameLbl.Text = newName or ""
		end

		local function nextOrder()
			Tab._order = Tab._order + 1
			return Tab._order
		end

		local function newRow(height)
			local row = create("Frame", {
				BackgroundColor3 = Theme.Element,
				Size = UDim2.new(1, 0, 0, height or 38),
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			corner(row, 10)
			stroke(row, Theme.Stroke, STROKE_T)
			return row
		end

		local function hoverRow(row, btnEl)
			btnEl.MouseEnter:Connect(function()
				tween(row, { BackgroundColor3 = Theme.ElementHover })
			end)
			btnEl.MouseLeave:Connect(function()
				tween(row, { BackgroundColor3 = Theme.Element })
			end)
		end

		local function titleAndDesc(parent, name, desc, widthOffset, iconName)
		local hasDesc = desc ~= nil and desc ~= ""
		local hasIcon = iconName ~= nil and iconName ~= ""
		local startX = hasIcon and 36 or 10
		if hasIcon then
			local ic = makeIcon(iconName, 16, Theme.SubText)
			ic.AnchorPoint = Vector2.new(0, 0.5)
			ic.Position = UDim2.new(0, 10, 0, hasDesc and 17 or 19)
			ic.Parent = parent
		end
		local title = create("TextLabel", {
			BackgroundTransparency = 1,
			Text = name,
			Font = FONT_MEDIUM,
			TextColor3 = Theme.Text,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.new(0, startX, 0, hasDesc and 7 or 0),
			Size = UDim2.new(1, -(startX - 10 + (widthOffset or 20)), 0, hasDesc and 18 or 48),
			TextYAlignment = hasDesc and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			Parent = parent,
		})
		if hasDesc then
			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = desc,
				Font = FONT_MAIN,
				TextColor3 = Theme.SubText,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				Position = UDim2.new(0, startX, 0, 26),
				Size = UDim2.new(1, -(startX - 10 + (widthOffset or 20)), 0, 22),
				Parent = parent,
			})
		end
		return title
	end

		function Tab:CreateSection(text, iconName)
			local row = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 26),
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			local startX = 2
			if iconName ~= nil and iconName ~= "" then
				local ic = makeIcon(iconName, 15, accent)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 2, 0.5, 0)
				ic.Parent = row
				startX = 24
			end
			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = text or "Section",
				Font = FONT_BOLD,
				TextColor3 = Theme.Text,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, startX, 0, 0),
				Size = UDim2.new(1, -startX, 1, 0),
				Parent = row,
			})
			return { Instance = row }
		end

		function Tab:CreateDivider()
			local row = create("Frame", {
				BackgroundColor3 = Theme.Stroke,
				BackgroundTransparency = STROKE_T,
				Size = UDim2.new(1, 0, 0, 1),
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			return { Instance = row }
		end

		function Tab:CreateLabel(text, iconName)
			local row = create("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			local startX = 4
			if iconName ~= nil and iconName ~= "" then
				local ic = makeIcon(iconName, 15, Theme.SubText)
				ic.Position = UDim2.new(0, 4, 0, 4)
				ic.Parent = row
				startX = 26
			end
			local lbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Text = text or "Label",
				Font = FONT_MAIN,
				TextColor3 = Theme.SubText,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, -(startX + 4), 0, 0),
				Position = UDim2.new(0, startX, 0, 0),
				Parent = row,
			})
			create("UIPadding", {
				PaddingTop = UDim.new(0, 3),
				PaddingBottom = UDim.new(0, 3),
				Parent = row,
			})
			return {
				Set = function(_, t) lbl.Text = t end,
				Get = function() return lbl.Text end,
				Instance = row,
			}
		end
		Tab.CreateParagraph = Tab.CreateLabel

		function Tab:CreateWarning(text)
			local row = newRow(0)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.BackgroundColor3 = Color3.fromRGB(40, 34, 20)
			for _, s in ipairs(row:GetChildren()) do
				if s:IsA("UIStroke") then
					s.Color = Theme.Warning
					s.Transparency = 0.5
				end
			end
			create("UIPadding", {
				PaddingTop = UDim.new(0, 9),
				PaddingBottom = UDim.new(0, 9),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				Parent = row,
			})
			local ico = makeIcon("triangle-exclamation", 18, Theme.Warning)
			ico.AnchorPoint = Vector2.new(0, 0.5)
			ico.Position = UDim2.new(0, 0, 0.5, 0)
			ico.Parent = row
			local lbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Text = text or "Warning",
				Font = FONT_MEDIUM,
				TextColor3 = Theme.Warning,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, -26, 0, 0),
				Position = UDim2.new(0, 24, 0, 0),
				Parent = row,
			})
			return {
				Set = function(_, t) lbl.Text = t end,
				Instance = row,
			}
		end

		function Tab:CreateStat(scfg)
			if typeof(scfg) == "string" then
				scfg = { Name = scfg }
			end
			scfg = scfg or {}
			local row = newRow(44)
			local startX = 10
			if scfg.Icon ~= nil and scfg.Icon ~= "" then
				local ic = makeIcon(scfg.Icon, 15, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0.5, 0)
				ic.Parent = row
				startX = 32
			end
			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = scfg.Name or scfg.Title or "Stat",
				Font = FONT_MAIN,
				TextColor3 = Theme.SubText,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, startX, 0.5, 0),
				Size = UDim2.new(0.55, -startX, 1, 0),
				Parent = row,
			})
			local valLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Text = tostring(scfg.Value or "-"),
				Font = FONT_MONO,
				TextColor3 = Theme.SubText,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.new(0.45, -10, 1, 0),
				Parent = row,
			})
			if scfg.Flag then NoirUI.Flags[scfg.Flag] = valLbl.Text end
			return {
				Set = function(_, v)
					valLbl.Text = tostring(v)
					if scfg.Flag then NoirUI.Flags[scfg.Flag] = valLbl.Text end
				end,
				Get = function() return valLbl.Text end,
				Instance = row,
			}
		end

		function Tab:CreateButton(bcfg)
			if typeof(bcfg) == "string" then
				bcfg = { Name = bcfg }
			end
			bcfg = bcfg or {}
			local btnEl = create("TextButton", {
				Text = "",
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Element,
				Size = UDim2.new(1, 0, 0, 40),
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			corner(btnEl, 10)
			stroke(btnEl, Theme.Stroke, STROKE_T)
			local hasIcon = bcfg.Icon ~= nil and bcfg.Icon ~= ""
			if hasIcon then
				local ic = makeIcon(bcfg.Icon, 16, accent)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 12, 0.5, 0)
				ic.Parent = btnEl
			end
			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = bcfg.Name or bcfg.Title or "Button",
				Font = FONT_MEDIUM,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = hasIcon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
				Position = hasIcon and UDim2.new(0, 36, 0, 0) or UDim2.new(0, 0, 0, 0),
				Size = hasIcon and UDim2.new(1, -48, 1, 0) or UDim2.new(1, 0, 1, 0),
				Parent = btnEl,
			})
			btnEl.MouseEnter:Connect(function()
				tween(btnEl, { BackgroundColor3 = Theme.ElementHover })
			end)
			btnEl.MouseLeave:Connect(function()
				tween(btnEl, { BackgroundColor3 = Theme.Element })
			end)
			btnEl.Activated:Connect(function()
				tween(btnEl, { BackgroundColor3 = accent })
				task.wait(0.12)
				tween(btnEl, { BackgroundColor3 = Theme.Element })
				if bcfg.Callback then task.spawn(bcfg.Callback) end
			end)
			return { Instance = btnEl }
		end

		function Tab:CreateToggle(tocfg)
			tocfg = tocfg or {}
			local name = tocfg.Name or tocfg.Title or "Toggle"
			local hasDesc = tocfg.Desc ~= nil and tocfg.Desc ~= ""
			local state = tocfg.Default or false
			local row = newRow(hasDesc and 56 or 48)

			local btnEl = create("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				Parent = row,
			})
			titleAndDesc(btnEl, name, tocfg.Desc, 66, tocfg.Icon)

			local track = create("Frame", {
				BackgroundColor3 = state and accent or Theme.Off,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(42, 24),
				BorderSizePixel = 0,
				Parent = btnEl,
			})
			corner(track, 12)
			local knob = create("Frame", {
				BackgroundColor3 = state and Theme.Background or Theme.SubText,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BorderSizePixel = 0,
				Parent = track,
			})
			corner(knob, 9)

			local api = {}
			function api:Set(v, silent)
				state = v and true or false
				tween(track, { BackgroundColor3 = state and accent or Theme.Off })
				tween(knob, { Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
					BackgroundColor3 = state and Theme.Background or Theme.SubText })
				if tocfg.Flag then NoirUI.Flags[tocfg.Flag] = state end
				if not silent and tocfg.Callback then task.spawn(tocfg.Callback, state) end
			end
			function api:Get() return state end
			function api:Toggle() api:Set(not state) end

			btnEl.Activated:Connect(function() api:Set(not state) end)
			hoverRow(row, btnEl)

			if tocfg.Flag then NoirUI.Flags[tocfg.Flag] = state end
			if state and tocfg.Callback then task.spawn(tocfg.Callback, true) end
			api.Instance = row
			return api
		end

		function Tab:CreateSlider(slcfg)
			slcfg = slcfg or {}
			local name = slcfg.Name or slcfg.Title or "Slider"
			local hasDesc = slcfg.Desc ~= nil and slcfg.Desc ~= ""
			local min = slcfg.Min or 0
			local max = slcfg.Max or 100
			local step = slcfg.Step or 1
			local value = slcfg.Default or min
			local row = newRow(hasDesc and 72 or 64)

			titleAndDesc(row, name, slcfg.Desc, 90, slcfg.Icon)

			local valueLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Text = "",
				Font = FONT_MONO,
				TextColor3 = Theme.SubText,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, hasDesc and 7 or 0),
				Size = UDim2.fromOffset(80, 18),
				Parent = row,
			})

			local trackY = hasDesc and 46 or 34
			local track = create("Frame", {
				BackgroundColor3 = Theme.Off,
				Position = UDim2.new(0, 10, 0, trackY),
				Size = UDim2.new(1, -20, 0, 6),
				BorderSizePixel = 0,
				Parent = row,
			})
			corner(track, 3)
			local fill = create("Frame", {
				BackgroundColor3 = accent,
				Size = UDim2.new(0, 0, 1, 0),
				BorderSizePixel = 0,
				Parent = track,
			})
			corner(fill, 3)
			local knob = create("Frame", {
				BackgroundColor3 = accent,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BorderSizePixel = 0,
				ZIndex = 2,
				Parent = track,
			})
			corner(knob, 7)

			local function render()
				local alpha = (value - min) / (max - min)
				fill.Size = UDim2.new(alpha, 0, 1, 0)
				knob.Position = UDim2.new(alpha, 0, 0.5, 0)
				if slcfg.Suffix then
					valueLbl.Text = formatNumber(value, step) .. slcfg.Suffix
				else
					valueLbl.Text = formatNumber(value, step)
				end
			end

			local api = {}
			function api:Set(v, silent)
				value = math.clamp(roundToStep(v, step), min, max)
				render()
				if slcfg.Flag then NoirUI.Flags[slcfg.Flag] = value end
				if not silent and slcfg.Callback then task.spawn(slcfg.Callback, value) end
			end
			function api:Get() return value end

			bindDrag(track, function(ax)
				api:Set(min + ax * (max - min))
			end)

			if slcfg.Flag then NoirUI.Flags[slcfg.Flag] = value end
			render()
			api.Instance = row
			return api
		end

		function Tab:CreateTextbox(txcfg)
			if typeof(txcfg) == "string" then
				txcfg = { Name = txcfg }
			end
			txcfg = txcfg or {}
			local name = txcfg.Name or txcfg.Title or "Textbox"
			local hasDesc = txcfg.Desc ~= nil and txcfg.Desc ~= ""
			local row = newRow(hasDesc and 86 or 48)

			titleAndDesc(row, name, txcfg.Desc, hasDesc and 20 or 180, txcfg.Icon)

			local box = create("TextBox", {
				BackgroundColor3 = Theme.Secondary,
				Text = txcfg.Default or "",
				PlaceholderText = txcfg.Placeholder or "...",
				PlaceholderColor3 = Theme.SubText,
				Font = FONT_MAIN,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				AnchorPoint = hasDesc and Vector2.new(0, 0) or Vector2.new(1, 0.5),
				Position = hasDesc and UDim2.new(0, 10, 0, 48) or UDim2.new(1, -8, 0.5, 0),
				Size = hasDesc and UDim2.new(1, -20, 0, 28) or UDim2.new(0.52, -8, 0, 24),
				Parent = row,
			})
			corner(box, 8)
			stroke(box, Theme.Stroke, STROKE_T)
			create("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				Parent = box,
			})

			local api = {}
			function api:Set(t) box.Text = t or "" end
			function api:Get() return box.Text end

			box.FocusLost:Connect(function(enterPressed)
				if enterPressed and txcfg.Callback then
					task.spawn(txcfg.Callback, box.Text)
				end
			end)
			api.Instance = row
			return api
		end
		Tab.CreateInput = Tab.CreateTextbox

		function Tab:CreateDropdown(dcfg)
			dcfg = dcfg or {}
			local name = dcfg.Name or dcfg.Title or "Dropdown"
			local options = dcfg.Options or {}
			local multi = dcfg.Multi or false
			local selected = {}
			local selectedSet = {}

			local function setSingle(v, silent)
				selected = { v }
				selectedSet = { [v] = true }
				if dcfg.Flag then NoirUI.Flags[dcfg.Flag] = v end
				if not silent and dcfg.Callback then task.spawn(dcfg.Callback, v) end
			end

			local container = create("Frame", {
				BackgroundColor3 = Theme.Element,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			corner(container, 10)
			stroke(container, Theme.Stroke, STROKE_T)

			local header = create("TextButton", {
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 48),
				Parent = container,
			})
			local startX = 10
			if dcfg.Icon ~= nil and dcfg.Icon ~= "" then
				local ic = makeIcon(dcfg.Icon, 16, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0.5, 0)
				ic.Parent = header
				startX = 34
			end
			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = name,
				Font = FONT_MEDIUM,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.new(0, startX, 0, 0),
				Size = UDim2.new(1, -(startX + 100), 1, 0),
				Parent = header,
			})
			local valueLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Text = "",
				Font = FONT_MEDIUM,
				TextColor3 = Theme.SubText,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -28, 0.5, 0),
				Size = UDim2.new(0, 80, 0, 20),
				Parent = header,
			})
			local chevron = makeIcon("chevron-down", 16, Theme.SubText)
			chevron.AnchorPoint = Vector2.new(1, 0.5)
			chevron.Position = UDim2.new(1, -10, 0.5, 0)
			chevron.Parent = header

			local list = create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0, 48),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Visible = false,
				Parent = container,
			}, {
				create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
				create("UIPadding", {
					PaddingTop = UDim.new(0, 4),
					PaddingBottom = UDim.new(0, 6),
					PaddingLeft = UDim.new(0, 6),
					PaddingRight = UDim.new(0, 6),
				}),
			})

			local function renderValue()
				if multi then
					if #selected == 0 then
						valueLbl.Text = "None"
					elseif #selected == 1 then
						valueLbl.Text = tostring(selected[1])
					else
						valueLbl.Text = #selected .. " selected"
					end
				else
					valueLbl.Text = tostring(selected[1] or "None")
				end
			end

			local optionBtns = {}
			local function buildOptions(opts)
				for _, b in ipairs(optionBtns) do b:Destroy() end
				optionBtns = {}
				for i, opt in ipairs(opts) do
					local ob = create("TextButton", {
						Text = "",
						AutoButtonColor = false,
						BackgroundColor3 = Theme.Secondary,
						Size = UDim2.new(1, 0, 0, 28),
						LayoutOrder = i,
						Parent = list,
					})
					corner(ob, 8)
					local ol = create("TextLabel", {
						BackgroundTransparency = 1,
						Text = tostring(opt),
						Font = FONT_MAIN,
						TextColor3 = Theme.SubText,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
						Position = UDim2.new(0, 10, 0, 0),
						Size = UDim2.new(1, -32, 1, 0),
						Parent = ob,
					})
					local check = makeIcon("check", 14, accent)
					check.AnchorPoint = Vector2.new(1, 0.5)
					check.Position = UDim2.new(1, -8, 0.5, 0)
					check.Parent = ob
					local function refreshOpt()
						local isSel = selectedSet[opt] == true
						ol.TextColor3 = isSel and accent or Theme.SubText
						check.Visible = isSel
						tween(ob, { BackgroundColor3 = isSel and Theme.ElementHover or Theme.Secondary })
					end
					ob.MouseEnter:Connect(function()
						tween(ob, { BackgroundColor3 = Theme.ElementHover })
					end)
					ob.MouseLeave:Connect(function() refreshOpt() end)
					ob.Activated:Connect(function()
						if multi then
							if selectedSet[opt] then
								selectedSet[opt] = nil
								for j, v in ipairs(selected) do
									if v == opt then
									table.remove(selected, j)
									break
								end
								end
							else
								selectedSet[opt] = true
								table.insert(selected, opt)
							end
							renderValue()
							refreshOpt()
							if dcfg.Flag then NoirUI.Flags[dcfg.Flag] = selected end
							if dcfg.Callback then task.spawn(dcfg.Callback, selected) end
						else
							setSingle(opt)
							renderValue()
							buildOptions(options)
							list.Visible = false
							tween(chevron, { Rotation = 0 })
						end
					end)
					refreshOpt()
					table.insert(optionBtns, ob)
				end
			end

			header.Activated:Connect(function()
				list.Visible = not list.Visible
				tween(chevron, { Rotation = list.Visible and 180 or 0 })
			end)

			local api = {}
			function api:Set(v, silent)
				if multi then
					selected = {}
					selectedSet = {}
					for _, o in ipairs(v or {}) do
						selectedSet[o] = true
						table.insert(selected, o)
					end
					if dcfg.Flag then NoirUI.Flags[dcfg.Flag] = selected end
					if not silent and dcfg.Callback then task.spawn(dcfg.Callback, selected) end
				else
					setSingle(v, silent)
				end
				renderValue()
				buildOptions(options)
			end
			function api:Get()
				if multi then return selected end
				return selected[1]
			end
			function api:Refresh(newOpts)
				options = newOpts or {}
				buildOptions(options)
			end

			if dcfg.Default ~= nil then
				if multi then
					api:Set(dcfg.Default, true)
				else
					setSingle(dcfg.Default, true)
				end
			end
			renderValue()
			buildOptions(options)
			api.Instance = container
			return api
		end

		function Tab:CreateColorPicker(ccfg)
			ccfg = ccfg or {}
			local name = ccfg.Name or ccfg.Title or "Color"
			local color = ccfg.Default or Color3.fromRGB(255, 255, 255)
			local h, s, v = color:ToHSV()

			local container = create("Frame", {
				BackgroundColor3 = Theme.Element,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = nextOrder(),
				BorderSizePixel = 0,
				Parent = page,
			})
			corner(container, 10)
			stroke(container, Theme.Stroke, STROKE_T)

			local header = create("TextButton", {
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 48),
				Parent = container,
			})
			local startX = 10
			if ccfg.Icon ~= nil and ccfg.Icon ~= "" then
				local ic = makeIcon(ccfg.Icon, 16, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0.5, 0)
				ic.Parent = header
				startX = 34
			end
			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = name,
				Font = FONT_MEDIUM,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, startX, 0, 0),
				Size = UDim2.new(1, -(startX + 50), 1, 0),
				Parent = header,
			})
			local preview = create("Frame", {
				BackgroundColor3 = color,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(30, 20),
				BorderSizePixel = 0,
				Parent = header,
			})
			corner(preview, 4)
			stroke(preview, Theme.Stroke, 0.4)

			local panel = create("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0, 48),
				Size = UDim2.new(1, 0, 0, 130),
				Visible = false,
				Parent = container,
			}, {
				create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
			})

			local sv = create("Frame", {
				BackgroundColor3 = Color3.fromHSV(h, 1, 1),
				Size = UDim2.new(1, -34, 1, 0),
				BorderSizePixel = 0,
				Parent = panel,
			})
			corner(sv, 4)
			create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Parent = sv }, {
				create("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }),
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			})
			create("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Parent = sv }, {
				create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(0, 0, 0)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }),
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			})
			local svCursor = create("Frame", {
				BackgroundColor3 = Color3.new(1, 1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(s, 0, 1 - v, 0),
				Size = UDim2.fromOffset(10, 10),
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = sv,
			})
			corner(svCursor, 5)
			stroke(svCursor, Color3.new(0, 0, 0), 0.2)

			local hueBar = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 22, 1, 0),
				BorderSizePixel = 0,
				Parent = panel,
			}, {
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
						ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
						ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
						ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
					}),
				}),
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			})
			local hueCursor = create("Frame", {
				BackgroundColor3 = Color3.new(1, 1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, h, 0),
				Size = UDim2.new(1, 4, 0, 4),
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = hueBar,
			})
			corner(hueCursor, 2)
			stroke(hueCursor, Color3.new(0, 0, 0), 0.2)

			local function apply(silent)
				color = Color3.fromHSV(h, s, v)
				sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
				hueCursor.Position = UDim2.new(0.5, 0, h, 0)
				preview.BackgroundColor3 = color
				if ccfg.Flag then NoirUI.Flags[ccfg.Flag] = color end
				if not silent and ccfg.Callback then task.spawn(ccfg.Callback, color) end
			end

			bindDrag(sv, function(ax, ay)
				s = ax
				v = 1 - ay
				apply()
			end)
			bindDrag(hueBar, function(_, ay)
				h = ay
				apply()
			end)

			header.Activated:Connect(function()
				panel.Visible = not panel.Visible
			end)

			local api = {}
			function api:Set(c, silent)
				h, s, v = c:ToHSV()
				apply(silent)
			end
			function api:Get() return color end

			apply(true)
			api.Instance = container
			return api
		end

		function Tab:CreateKeybind(kcfg)
			kcfg = kcfg or {}
			local name = kcfg.Name or kcfg.Title or "Keybind"
			local bind = kcfg.Default or Enum.KeyCode.None
			local mode = kcfg.Mode or "Toggle"
			local state = false
			local listening = false
			local row = newRow(44)

			local btnEl = create("TextButton", {
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				Parent = row,
			})
			titleAndDesc(btnEl, name, kcfg.Desc, 110, kcfg.Icon)

			local bindBtn = create("TextButton", {
				Text = bind.Name,
				AutoButtonColor = false,
				Font = FONT_BOLD,
				TextColor3 = Theme.Text,
				TextSize = 12,
				BackgroundColor3 = Theme.Secondary,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(92, 24),
				Parent = btnEl,
			})
			corner(bindBtn, 8)
			stroke(bindBtn, Theme.Stroke, STROKE_T)

			local function keyName(kc)
				if kc == Enum.KeyCode.None then return "None" end
				return kc.Name
			end

			local function setState(newState)
				if state == newState then return end
				state = newState
				if kcfg.Callback then task.spawn(kcfg.Callback, state) end
				if kcfg.Flag then NoirUI.Flags[kcfg.Flag] = state end
			end

			if kcfg.Flag then NoirUI.Flags[kcfg.Flag] = state end

			local function isBind(inp)
				if bind == Enum.KeyCode.MouseButton1 then
					return inp.UserInputType == Enum.UserInputType.MouseButton1
				end
				return inp.KeyCode == bind
			end

			local conns = {}
			conns[#conns + 1] = bindBtn.Activated:Connect(function()
				listening = true
				bindBtn.Text = "..."
			end)
			conns[#conns + 1] = UserInputService.InputBegan:Connect(function(inp, gp)
				if listening then
					if gp then return end
					if inp.KeyCode ~= Enum.KeyCode.None or inp.UserInputType == Enum.UserInputType.MouseButton1 then
						bind = inp.KeyCode ~= Enum.KeyCode.None and inp.KeyCode or Enum.KeyCode.MouseButton1
						bindBtn.Text = keyName(bind)
						listening = false
					end
					return
				end
				if gp or not isBind(inp) then return end
				if mode == "Hold" then
					setState(true)
				else
					setState(not state)
				end
			end)
			conns[#conns + 1] = UserInputService.InputEnded:Connect(function(inp)
				if mode == "Hold" and isBind(inp) then
					setState(false)
				end
			end)

			for _, conn in ipairs(conns) do
				Tab._conns[#Tab._conns + 1] = conn
			end

			local api = {}
			function api:Set(kc)
				bind = kc
				bindBtn.Text = keyName(bind)
			end
			function api:Get() return bind end
			function api:GetState() return state end
			function api:Destroy()
				for _, conn in ipairs(conns) do conn:Disconnect() end
				row:Destroy()
			end
			api.Instance = row
			return api
		end

		function Tab:CreateProgressBar(pcfg)
			pcfg = pcfg or {}
			local name = pcfg.Name or pcfg.Title or "Progress"
			local progress = pcfg.Default or 0
			local row = newRow(52)

			create("TextLabel", {
				BackgroundTransparency = 1,
				Text = name,
				Font = FONT_MEDIUM,
				TextColor3 = Theme.Text,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 10, 0, 6),
				Size = UDim2.new(1, -80, 0, 18),
				Parent = row,
			})
			local pctLbl = create("TextLabel", {
				BackgroundTransparency = 1,
				Text = "0%",
				Font = FONT_MONO,
				TextColor3 = Theme.SubText,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 6),
				Size = UDim2.fromOffset(60, 18),
				Parent = row,
			})
			local track = create("Frame", {
				BackgroundColor3 = Theme.Off,
				Position = UDim2.new(0, 10, 0, 28),
				Size = UDim2.new(1, -20, 0, 8),
				BorderSizePixel = 0,
				Parent = row,
			})
			corner(track, 4)
			local fill = create("Frame", {
				BackgroundColor3 = accent,
				Size = UDim2.new(0, 0, 1, 0),
				BorderSizePixel = 0,
				Parent = track,
			})
			corner(fill, 4)

			local api = {}
			function api:Set(v)
				progress = math.clamp(v, 0, 1)
				tween(fill, { Size = UDim2.new(progress, 0, 1, 0) }, TI_S)
				pctLbl.Text = math.floor(progress * 100 + 0.5) .. "%"
			end
			function api:Get() return progress end
			api:Set(progress)
			api.Instance = row
			return api
		end

		function Tab:Section(text, icon)
			return Tab:CreateSection(text, icon)
		end
		function Tab:Divider()
			return Tab:CreateDivider()
		end
		function Tab:Warning(text)
			return Tab:CreateWarning(text)
		end
		function Tab:Button(name, cb)
			return Tab:CreateButton({ Name = name, Callback = cb })
		end
		function Tab:Stat(name, value)
			return Tab:CreateStat({ Name = name, Value = value })
		end
		function Tab:Toggle(name, default, cb)
			return Tab:CreateToggle({ Name = name, Default = default, Callback = cb })
		end
		function Tab:Slider(name, min, max, default, cb)
			return Tab:CreateSlider({ Name = name, Min = min, Max = max, Default = default, Callback = cb })
		end
		function Tab:Textbox(name, default, cb)
			return Tab:CreateTextbox({ Name = name, Default = default, Callback = cb })
		end
		function Tab:Dropdown(name, options, default, cb)
			return Tab:CreateDropdown({ Name = name, Options = options, Default = default, Callback = cb })
		end
		function Tab:ColorPicker(name, default, cb)
			return Tab:CreateColorPicker({ Name = name, Default = default, Callback = cb })
		end
		function Tab:Keybind(name, default, cb)
			return Tab:CreateKeybind({ Name = name, Default = default, Callback = cb })
		end
		function Tab:Progress(name, value)
			return Tab:CreateProgressBar({ Name = name, Default = value })
		end
		function Tab:Label(text)
			return Tab:CreateLabel(text)
		end

		return Tab
	end

	function Window:Tab(name, icon)
		return Window:CreateTab({ Name = name, Icon = icon })
	end

	return Window
end

print("[NoirUI] v" .. VERSION .. " carregada")

return NoirUI

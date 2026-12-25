-- didyoulikeit?
local VERSION = "1.6.2"

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = {
	Background = Color3.fromRGB(16, 16, 16),
	Secondary  = Color3.fromRGB(27, 27, 27),
	Element    = Color3.fromRGB(34, 34, 34),
	ElementHover = Color3.fromRGB(42, 42, 42),
	Off        = Color3.fromRGB(55, 55, 55),
	Stroke     = Color3.fromRGB(171, 171, 171),
	Text       = Color3.fromRGB(255, 255, 255),
	SubText    = Color3.fromRGB(175, 175, 175),
	Warning    = Color3.fromRGB(255, 190, 70),
	Accent     = Color3.fromRGB(100, 160, 255),
	Edge       = Color3.fromRGB(35, 35, 35),
	Divider    = Color3.fromRGB(30, 30, 30),
	Tab        = Color3.fromRGB(8, 8, 8),
	TabActive  = Color3.fromRGB(20, 20, 20),
	Muted      = Color3.fromRGB(120, 120, 120),
}

local BUILDER_ICONS = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
local FONT_TITLE = Enum.Font.GothamBold
local FONT_MAIN  = Enum.Font.GothamMedium

local TI    = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TI_S  = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local STROKE_T = 0.83

local function create(class, props, children)
	local inst = Instance.new(class)
	for k, v in props do
		if k ~= "Parent" then inst[k] = v end
	end
	if children then
		for _, c in children do c.Parent = inst end
	end
	if props.Parent then inst.Parent = props.Parent end
	return inst
end

local function corner(parent, r)
	return create("UICorner", { CornerRadius = UDim.new(0, r or 6), Parent = parent })
end

local function stroke(parent, color, trans, thick)
	return create("UIStroke", {
		Color = color or Theme.Stroke,
		Transparency = trans or 0.5,
		Thickness = thick or 1,
		Parent = parent,
	})
end

local function addShadow(parent, blur, trans)
	local ok, shadow = pcall(function()
		return create("UIShadow", {
			BlurRadius = UDim.new(0, blur or 16),
			Transparency = trans or 0.5,
			Parent = parent,
		})
	end)
	return ok and shadow or nil
end

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info or TI, props)
	t:Play()
	return t
end

local function icon(name, size, filled, color)
	return create("TextLabel", {
		BackgroundTransparency = 1,
		Text = name or "",
		FontFace = Font.new(BUILDER_ICONS, filled and Enum.FontWeight.Bold or Enum.FontWeight.Regular),
		TextColor3 = color or Theme.Text,
		TextScaled = true,
		Size = UDim2.fromOffset(size or 18, size or 18),
	})
end

local function makeDraggable(frame, handle)
	local dragging, dragInput, startPos, startFramePos
	handle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startPos = inp.Position
			startFramePos = frame.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	handle.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			dragInput = inp
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if inp == dragInput and dragging then
			local delta = inp.Position - startPos
			frame.Position = UDim2.new(
				startFramePos.X.Scale, startFramePos.X.Offset + delta.X,
				startFramePos.Y.Scale, startFramePos.Y.Offset + delta.Y)
		end
	end)
end

local function bindDrag(region, onUpdate)
	local dragging = false
	local function upd(inp)
		local ap, sz = region.AbsolutePosition, region.AbsoluteSize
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

local function getGuiParent()
	if gethui then return gethui() end
	local ok, cg = pcall(function()
		return (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
	end)
	return ok and cg or game:GetService("CoreGui")
end

local NoirUI = {}
NoirUI.__index = NoirUI
NoirUI.Theme = Theme
NoirUI.Version = VERSION

function NoirUI:GetVersion()
	return VERSION
end

local ScreenGui = create("ScreenGui", {
	Name = "NoirUI",
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end end)
ScreenGui.Parent = getGuiParent()

local NotifHolder = create("Frame", {
	Name = "Notifications",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.new(0, 260, 1, -32),
	Parent = ScreenGui,
}, {
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

function NoirUI:Notify(cfg)
	cfg = cfg or {}
	local dur = cfg.Duration or 4

	local card = create("Frame", {
		BackgroundColor3 = Theme.Secondary,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 260, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ClipsDescendants = true,
		Parent = NotifHolder,
	})
	corner(card, 8)
	local st = stroke(card, Theme.Stroke, 1)

	local accent = create("Frame", {
		BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1,
		Size = UDim2.new(0, 3, 1, 0), BorderSizePixel = 0, Parent = card,
	})

	local content = create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = card,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 11) }),
	})

	local titleLbl = create("TextLabel", {
		BackgroundTransparency = 1, Text = cfg.Title or "Notification", TextTransparency = 1,
		Font = FONT_TITLE, TextColor3 = Theme.Text, TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1, Parent = content,
	})
	local bodyLbl
	if cfg.Content then
		bodyLbl = create("TextLabel", {
			BackgroundTransparency = 1, Text = cfg.Content, TextTransparency = 1,
			Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2, Parent = content,
		})
	end

	card.Position = UDim2.new(0, 26, 0, 0)
	tween(card, TI_S, { BackgroundTransparency = 0, Position = UDim2.new(0, 0, 0, 0) })
	tween(st, TI_S, { Transparency = STROKE_T })
	tween(accent, TI_S, { BackgroundTransparency = 0 })
	tween(titleLbl, TI_S, { TextTransparency = 0 })
	if bodyLbl then tween(bodyLbl, TI_S, { TextTransparency = 0 }) end

	local dismissed = false
	local function close()
		if dismissed then return end
		dismissed = true
		tween(card, TI, { BackgroundTransparency = 1, Position = UDim2.new(0, 26, 0, 0) })
		tween(st, TI, { Transparency = 1 })
		tween(accent, TI, { BackgroundTransparency = 1 })
		tween(titleLbl, TI, { TextTransparency = 1 })
		if bodyLbl then tween(bodyLbl, TI, { TextTransparency = 1 }) end
		task.wait(0.2)
		card:Destroy()
	end

	create("TextButton", {
		Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0), Parent = card,
	}).Activated:Connect(close)

	task.delay(dur, close)
end

NoirUI.Flags = {}
NoirUI._windows = {}

function NoirUI:CreateWindow(cfg)
	cfg = cfg or {}
	if cfg.Accent then Theme.Accent = cfg.Accent end

	local Window = { Tabs = {}, _current = nil, _conns = {} }

	local W, H = 532, 410
	if cfg.Size then
		W = cfg.Size.X.Offset
		H = cfg.Size.Y.Offset
	end

	local BG = create("CanvasGroup", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.5, -math.floor(H / 2)),
		Size = UDim2.fromOffset(W, H),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Parent = ScreenGui,
	})
	corner(BG, 10)
	stroke(BG, Theme.Edge, 0)
	addShadow(BG, 20, 0.5)

	local TopBar = create("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 50),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = BG,
	})

	create("Frame", {
		Name = "Divider",
		BackgroundColor3 = Theme.Divider,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, 50),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 5,
		Parent = TopBar,
	})

	local startX = 20
	if cfg.Icon then
		local wIcon = icon(cfg.Icon, 20, false, Theme.Text)
		wIcon.AnchorPoint = Vector2.new(0, 0.5)
		wIcon.Position = UDim2.new(0, 20, 0.5, 0)
		wIcon.Parent = TopBar
		startX = 42
	end

	local titleLbl = create("TextLabel", {
		Name = "Title", Text = cfg.Title or "NoirUI",
		Font = FONT_TITLE, TextColor3 = Theme.Text, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(0, 300, 0, 22),
		Parent = TopBar,
	})

	local function ctrlBtn(iconName, offsetX, hoverColor)
		local b = create("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundColor3 = Theme.Element,
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, offsetX, 0.5, 0), Size = UDim2.fromOffset(26, 26),
			Parent = TopBar,
		})
		corner(b, 6)
		local ic = icon(iconName, 16, false, Theme.SubText)
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.new(0.5, 0, 0.5, 0)
		ic.Parent = b
		b.MouseEnter:Connect(function()
			tween(b, TI, { BackgroundTransparency = 0 })
			tween(ic, TI, { TextColor3 = hoverColor or Theme.Text })
		end)
		b.MouseLeave:Connect(function()
			tween(b, TI, { BackgroundTransparency = 1 })
			tween(ic, TI, { TextColor3 = Theme.SubText })
		end)
		return b
	end

	local CloseBtn = ctrlBtn("x", -10, Color3.fromRGB(255, 90, 90))
	local MinBtn   = ctrlBtn("minus", -42, Theme.Text)

	local Body = create("Frame", {
		Name = "Body", BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 50), Size = UDim2.new(1, 0, 1, -50),
		Parent = BG,
	})

	local TabList = create("ScrollingFrame", {
		Name = "TabList", BackgroundColor3 = Theme.Secondary, BackgroundTransparency = 1,
		BorderSizePixel = 0, Size = UDim2.new(0, 140, 1, 0),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke, ScrollBarImageTransparency = 0.5,
		Parent = Body,
	}, {
		create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		create("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 24), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
	})

	create("TextLabel", {
		Name = "Version", Text = cfg.Subtitle or ("v" .. VERSION),
		BackgroundTransparency = 1, Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -8),
		Size = UDim2.new(0, 120, 0, 16), ZIndex = 2, Parent = Body,
	})

	local Content = create("Frame", {
		Name = "Content", BackgroundTransparency = 1,
		Position = UDim2.new(0, 141, 0, 0), Size = UDim2.new(1, -141, 1, 0),
		Parent = Body,
	})

	create("Frame", {
		Name = "SideDivider", BackgroundColor3 = Theme.Divider,
		BorderSizePixel = 0, Position = UDim2.new(0, 140, 0, 0), Size = UDim2.new(0, 1, 1, 0),
		ZIndex = 2, Parent = Body,
	})

	makeDraggable(BG, TopBar)

	function Window:Destroy()
		for _, conn in ipairs(Window._conns) do conn:Disconnect() end
		Window._conns = {}
		for i, w in ipairs(NoirUI._windows) do
			if w == Window then
				table.remove(NoirUI._windows, i)
				break
			end
		end
		BG:Destroy()
	end

	local function keepOnScreen()
		local vp = workspace.CurrentCamera.ViewportSize
		local y = BG.AbsolutePosition.Y
		local ny = math.clamp(y, 0, math.max(0, vp.Y - 50))
		if ny ~= y then
			BG.Position = BG.Position + UDim2.fromOffset(0, ny - y)
		end
	end

	function Window:Show()
		BG.Visible = true
		BG.GroupTransparency = 1
		tween(BG, TI_S, { GroupTransparency = 0 })
	end

	function Window:Hide()
		BG.Visible = false
	end

	function Window:Toggle()
		if BG.Visible then
			Window:Hide()
		else
			Window:Show()
		end
	end

	function Window:SetTitle(text)
		titleLbl.Text = text
	end

	CloseBtn.Activated:Connect(function()
		Window:Hide()
	end)

	local minimized = false
	MinBtn.Activated:Connect(function()
		minimized = not minimized
		if minimized then
			Body.Visible = false
			tween(BG, TI_S, { Size = UDim2.fromOffset(W, 50) })
		else
			tween(BG, TI_S, { Size = UDim2.fromOffset(W, H) })
			task.wait(0.12)
			Body.Visible = true
			keepOnScreen()
		end
	end)

	Window._conns[#Window._conns + 1] = UserInputService.InputBegan:Connect(function(inp, gp)
		if gp then return end
		if inp.KeyCode == (cfg.ToggleKey or Enum.KeyCode.RightShift) then
			Window:Toggle()
		end
	end)

	function Window:CreateTab(tcfg)
		if type(tcfg) == "string" then tcfg = { Name = tcfg } end
		tcfg = tcfg or {}
		local Tab = {}

		local btn = create("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundColor3 = Theme.Element,
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34),
			Parent = TabList,
		})
		corner(btn, 6)
		local btnStroke = stroke(btn, Theme.Edge, 1)

		local ic = icon(tcfg.Icon or "circle", 18, false, Theme.Muted)
		ic.AnchorPoint = Vector2.new(0, 0.5)
		ic.Position = UDim2.new(0, 8, 0.5, 0)
		ic.Parent = btn

		local nameLbl = create("TextLabel", {
			BackgroundTransparency = 1, Text = tcfg.Name or "Tab",
			Font = FONT_MAIN, TextColor3 = Theme.Muted, TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 34, 0.5, 0),
			Size = UDim2.new(1, -40, 1, 0), Parent = btn,
		})

		local pageWrap = create("CanvasGroup", {
			Name = "Page", BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0), Visible = false, GroupTransparency = 0,
			Parent = Content,
		})
		local page = create("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0), CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.Stroke, ScrollBarImageTransparency = 0.5,
			Parent = pageWrap,
		}, {
			create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			create("UIPadding", {
				PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
			}),
		})

		local function select()
			if Window._current == Tab then return end
			for _, t in Window.Tabs do
				if t ~= Tab then t._wrap.Visible = false end
				tween(t._btn, TI, { BackgroundTransparency = 1 })
				tween(t._stroke, TI, { Transparency = 1 })
				tween(t._icon, TI, { TextColor3 = Theme.Muted })
				t._icon.FontFace = Font.new(BUILDER_ICONS, Enum.FontWeight.Regular)
				tween(t._name, TI, { TextColor3 = Theme.Muted })
			end
			Window._current = Tab
			pageWrap.Visible = true
			pageWrap.GroupTransparency = 1
			pageWrap.Position = UDim2.new(0.04, 0, 0, 0)
			tween(pageWrap, TI_S, { GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0) })
			tween(btn, TI, { BackgroundTransparency = 0, BackgroundColor3 = Theme.TabActive })
			tween(btnStroke, TI, { Transparency = 0 })
			tween(ic, TI, { TextColor3 = Theme.Text })
			ic.FontFace = Font.new(BUILDER_ICONS, Enum.FontWeight.Bold)
			tween(nameLbl, TI, { TextColor3 = Theme.Text })
		end

		btn.MouseEnter:Connect(function()
			if not pageWrap.Visible then tween(btn, TI, { BackgroundTransparency = 0.6 }) end
		end)
		btn.MouseLeave:Connect(function()
			if not pageWrap.Visible then tween(btn, TI, { BackgroundTransparency = 1 }) end
		end)
		btn.Activated:Connect(select)

		Tab._btn, Tab._icon, Tab._name, Tab._page, Tab._wrap, Tab._select, Tab._stroke = btn, ic, nameLbl, page, pageWrap, select, btnStroke
		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then select() end

		local PageHost = { Frame = page, Order = 0 }

		local function nextOrder(host)
			host.Order += 1
			return host.Order
		end

		local function newRow(host, height)
			local row = create("Frame", {
				BackgroundColor3 = Theme.Element, Size = UDim2.new(1, 0, 0, height or 36),
				LayoutOrder = nextOrder(host), BorderSizePixel = 0, Parent = host.Frame,
			})
			corner(row, 6)
			stroke(row, Theme.Stroke, STROKE_T)
			return row
		end

		local function addLabel(host, text)
			local row = create("Frame", {
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(host),
				BorderSizePixel = 0, Parent = host.Frame,
			})
			local lbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = text or "Label",
				Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -8, 0, 0),
				Position = UDim2.new(0, 4, 0, 0), Parent = row,
			})
			create("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), Parent = row })
			return { Set = function(_, t) lbl.Text = t end, Instance = row }
		end

		local function addWarning(host, text)
			local row = newRow(host, 0)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.BackgroundColor3 = Color3.fromRGB(40, 34, 20)
			for _, s in row:GetChildren() do
				if s:IsA("UIStroke") then
					s.Color = Theme.Warning
					s.Transparency = 0.5
				end
			end
			create("UIPadding", {
				PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9),
				PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = row,
			})
			local ico = icon("triangle-exclamation", 18, false, Theme.Warning)
			ico.AnchorPoint = Vector2.new(0, 0.5)
			ico.Position = UDim2.new(0, 0, 0.5, 0)
			ico.Parent = row
			local lbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = text or "Warning",
				Font = FONT_MAIN, TextColor3 = Theme.Warning, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
				TextWrapped = true, AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, -28, 0, 0), Position = UDim2.new(0, 28, 0, 0), Parent = row,
			})
			return { Set = function(_, t) lbl.Text = t end, Instance = row }
		end

		local function addParagraph(host, cfg)
			if type(cfg) == "string" then cfg = { Content = cfg } end
			cfg = cfg or {}

			local row = create("Frame", {
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(host),
				BorderSizePixel = 0, Parent = host.Frame,
			}, {
				create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
				create("UIPadding", {
					PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
					PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
				}),
			})

			local titleLbl
			if cfg.Title or cfg.Name then
				titleLbl = create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Title or cfg.Name,
					Font = FONT_TITLE, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = 1, Parent = row,
				})
			end

			local contentLbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = cfg.Content or cfg.Desc or "",
				Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 2, Parent = row,
			})

			local function setContent(_, t) contentLbl.Text = t end
			return {
				Set = setContent,
				SetContent = setContent,
				SetTitle = function(_, t) if titleLbl then titleLbl.Text = t end end,
				Get = function() return contentLbl.Text end,
				Instance = row,
			}
		end

		local function addDivider(host)
			local row = create("Frame", {
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 9),
				LayoutOrder = nextOrder(host), BorderSizePixel = 0, Parent = host.Frame,
			})
			create("Frame", {
				BackgroundColor3 = Theme.Stroke, BackgroundTransparency = STROKE_T,
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = row,
			})
			return {
				Set = function(_, v) row.Visible = v end,
				Instance = row,
			}
		end

		local function addButton(host, cfg)
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local btnEl = create("TextButton", {
				Text = "", AutoButtonColor = false, BackgroundColor3 = Theme.Element,
				Size = UDim2.new(1, 0, 0, hasDesc and 52 or 36), LayoutOrder = nextOrder(host), BorderSizePixel = 0, Parent = host.Frame,
			})
			corner(btnEl, 6)
			stroke(btnEl, Theme.Stroke, STROKE_T)

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, hasDesc and 0 or 0.5, hasDesc and 17 or 0)
				ic.Parent = btnEl
				startX = 32
			end

			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Button",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.new(0, startX, 0, 7), Size = UDim2.new(1, -(startX + 10), 0, 18), Parent = btnEl,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 26), Size = UDim2.new(1, -(startX + 10), 0, 18), Parent = btnEl,
				})
			elseif cfg.Icon then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Button",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, startX + 4, 0.5, 0), Size = UDim2.new(1, -(startX + 12), 1, 0), Parent = btnEl,
				})
			else
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Button",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					Size = UDim2.new(1, 0, 1, 0), Parent = btnEl,
				})
			end
			btnEl.MouseEnter:Connect(function() tween(btnEl, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			btnEl.MouseLeave:Connect(function() tween(btnEl, TI, { BackgroundColor3 = Theme.Element }) end)
			btnEl.Activated:Connect(function()
				tween(btnEl, TI, { BackgroundColor3 = Theme.Accent })
				task.wait(0.12)
				tween(btnEl, TI, { BackgroundColor3 = Theme.Element })
				if cfg.Callback then task.spawn(cfg.Callback) end
			end)
			return { Instance = btnEl }
		end

		local function addToggle(host, cfg)
			local state = cfg.Default or false
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local row = newRow(host, hasDesc and 52 or 36)
			local btnEl = create("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = row })

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, hasDesc and 0 or 0.5, hasDesc and 17 or 0)
				ic.Parent = btnEl
				startX = 32
			end

			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Toggle",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.new(0, startX, 0, 7), Size = UDim2.new(1, -(startX + 60), 0, 18), Parent = btnEl,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 26), Size = UDim2.new(1, -(startX + 60), 0, 18), Parent = btnEl,
				})
			else
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Toggle",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(1, -(startX + 60), 1, 0), Parent = btnEl,
				})
			end

			local track = create("Frame", {
				BackgroundColor3 = state and Theme.Accent or Theme.Off,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(40, 20), BorderSizePixel = 0, Parent = btnEl,
			})
			corner(track, 10)
			local knob = create("Frame", {
				BackgroundColor3 = Theme.Text, AnchorPoint = Vector2.new(0, 0.5),
				Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(16, 16), BorderSizePixel = 0, Parent = track,
			})
			corner(knob, 8)

			local api = {}
			function api:Set(v, silent)
				state = v and true or false
				tween(track, TI, { BackgroundColor3 = state and Theme.Accent or Theme.Off })
				tween(knob, TI, { Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
				if cfg.Flag then NoirUI.Flags[cfg.Flag] = state end
				if not silent and cfg.Callback then task.spawn(cfg.Callback, state) end
			end
			function api:Get() return state end
			function api:Toggle() api:Set(not state) end
			btnEl.Activated:Connect(function() api:Set(not state) end)
			btnEl.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			btnEl.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = state end
			if state and cfg.Callback then task.spawn(cfg.Callback, true) end
			api.Instance = row
			return api
		end

		local function addStat(host, cfg)
			if type(cfg) == "string" then cfg = { Name = cfg } end
			local row = newRow(host, 34)
			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 16, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0.5, 0)
				ic.Parent = row
				startX = 32
			end
			create("TextLabel", {
				BackgroundTransparency = 1, Text = cfg.Name or "Stat",
				Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(0.5, -startX, 1, 0), Parent = row,
			})
			local valLbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = tostring(cfg.Value or "-"),
				Font = FONT_TITLE, TextColor3 = Theme.Accent, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.new(0.5, -10, 1, 0), Parent = row,
			})
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = valLbl.Text end
			row.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			row.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			return {
				Set = function(_, v)
					valLbl.Text = tostring(v)
					if cfg.Flag then NoirUI.Flags[cfg.Flag] = valLbl.Text end
				end,
				Get = function() return valLbl.Text end,
				Instance = row,
			}
		end

		local function addSlider(host, cfg)
			local min, max = cfg.Min or 0, cfg.Max or 100
			local inc = cfg.Increment or cfg.Step or 1
			local value = math.clamp(cfg.Default or min, min, max)
			local suffix = cfg.Suffix or ""
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local row = newRow(host, hasDesc and 66 or 50)

			local function ratioOf(v)
				if max == min then return 0 end
				return (v - min) / (max - min)
			end

			local function fmt(v)
				if inc < 1 then
					local s = tostring(inc)
					local dot = string.find(s, ".", 1, true)
					local dec = dot and (#s - dot) or 0
					return string.format("%." .. dec .. "f", v)
				end
				return tostring(math.floor(v))
			end

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0, 14)
				ic.Parent = row
				startX = 32
			end

			create("TextLabel", {
				BackgroundTransparency = 1, Text = cfg.Name or "Slider",
				Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, startX, 0, 6),
				Size = UDim2.new(1, -(startX + 60), 0, 16), Parent = row,
			})
			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 24), Size = UDim2.new(1, -(startX + 10), 0, 16), Parent = row,
				})
			end
			local valLbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = fmt(value) .. suffix,
				Font = FONT_TITLE, TextColor3 = Theme.Accent, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 6), Size = UDim2.new(0, 60, 0, 16), Parent = row,
			})
			local track = create("Frame", {
				BackgroundColor3 = Theme.Off, AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 1, -14), Size = UDim2.new(1, -20, 0, 6),
				BorderSizePixel = 0, Parent = row,
			})
			corner(track, 3)
			local fill = create("Frame", {
				BackgroundColor3 = Theme.Accent, Size = UDim2.new(ratioOf(value), 0, 1, 0),
				BorderSizePixel = 0, Parent = track,
			})
			corner(fill, 3)
			local knob = create("Frame", {
				BackgroundColor3 = Theme.Text, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(ratioOf(value), 0, 0.5, 0),
				Size = UDim2.fromOffset(14, 14), BorderSizePixel = 0, ZIndex = 2, Parent = track,
			})
			corner(knob, 7)

			local api = {}
			local function apply(alpha, fire)
				local raw = min + (max - min) * alpha
				value = math.clamp(math.floor(raw / inc + 0.5) * inc, min, max)
				local a = ratioOf(value)
				fill.Size = UDim2.new(a, 0, 1, 0)
				knob.Position = UDim2.new(a, 0, 0.5, 0)
				valLbl.Text = fmt(value) .. suffix
				if cfg.Flag then NoirUI.Flags[cfg.Flag] = value end
				if fire and cfg.Callback then task.spawn(cfg.Callback, value) end
			end
			row.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			row.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			bindDrag(track, function(ax) apply(ax, true) end)
			function api:Set(v) apply(ratioOf(math.clamp(v, min, max)), true) end
			function api:Get() return value end
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = value end
			api.Instance = row
			return api
		end

		local function addTextbox(host, cfg)
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local row = newRow(host, hasDesc and 52 or 36)

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, hasDesc and 0 or 0.5, hasDesc and 17 or 0)
				ic.Parent = row
				startX = 32
			end

			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Textbox",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.new(0, startX, 0, 7), Size = UDim2.new(0.4, -startX, 0, 18), Parent = row,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 26), Size = UDim2.new(1, -(startX + 10), 0, 18), Parent = row,
				})
			else
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Textbox",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(0.4, -startX, 1, 0), Parent = row,
				})
			end

			local boxWrap = create("Frame", {
				BackgroundColor3 = Theme.Secondary, AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 0, 0, 24),
				AutomaticSize = Enum.AutomaticSize.X, ClipsDescendants = true,
				BorderSizePixel = 0, Parent = row,
			}, {
				create("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
			})
			corner(boxWrap, 5)
			local tbStroke = stroke(boxWrap, Theme.Stroke, STROKE_T)
			local tb = create("TextBox", {
				BackgroundTransparency = 1, Text = cfg.Default or "",
				PlaceholderText = cfg.Placeholder or "...", PlaceholderColor3 = Theme.SubText,
				Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 13,
				ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), Parent = boxWrap,
			}, {
				create("UISizeConstraint", {
					MinSize = Vector2.new(cfg.MinWidth or 56, 0),
					MaxSize = Vector2.new(cfg.MaxWidth or 180, math.huge),
				}),
			})
			row.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			row.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			tb.Focused:Connect(function() tween(tbStroke, TI, { Color = Theme.Accent, Transparency = 0.2 }) end)
			tb.FocusLost:Connect(function()
				tween(tbStroke, TI, { Color = Theme.Stroke, Transparency = STROKE_T })
				if cfg.Flag then NoirUI.Flags[cfg.Flag] = tb.Text end
				if cfg.Callback then task.spawn(cfg.Callback, tb.Text) end
			end)
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = tb.Text end
			return {
				Set = function(_, t) tb.Text = t end,
				Get = function() return tb.Text end,
				Instance = row,
			}
		end

		local function addDropdown(host, cfg)
			local options = cfg.Options or {}
			local multi = cfg.Multi or false
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local headerH = hasDesc and 52 or 36
			local selected = {}
			if cfg.Default then
				if type(cfg.Default) == "table" then
					for _, d in cfg.Default do selected[d] = true end
				else
					selected[cfg.Default] = true
				end
			end

			local function saveFlag()
				if not cfg.Flag then return end
				if multi then
					local out = {}
					for _, o in options do
						if selected[o] then table.insert(out, o) end
					end
					NoirUI.Flags[cfg.Flag] = out
				else
					for _, o in options do
						if selected[o] then
							NoirUI.Flags[cfg.Flag] = o
							break
						end
					end
				end
			end

			local row = newRow(host, headerH)
			row.ClipsDescendants = true
			local header = create("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, headerH), Parent = row })

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, hasDesc and 0 or 0.5, hasDesc and 17 or 0)
				ic.Parent = header
				startX = 32
			end

			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Dropdown",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.new(0, startX, 0, 7), Size = UDim2.new(1, -(startX + 20), 0, 18), Parent = header,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 26), Size = UDim2.new(1, -(startX + 20), 0, 18), Parent = header,
				})
			else
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Dropdown",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(0.5, -startX, 1, 0), Parent = header,
				})
			end

			local valLbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = "",
				Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -32, 0.5, 0),
				Size = UDim2.new(0.5, -8, 1, 0), Parent = header,
			})
			local chev = icon("chevron-small-down", 16, false, Theme.SubText)
			chev.AnchorPoint = Vector2.new(0.5, 0.5)
			chev.Position = UDim2.new(1, -18, 0.5, 0)
			chev.Parent = header

			local list = create("Frame", {
				BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, headerH),
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				Visible = false, Parent = row,
			}, {
				create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
				create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
			})

			local function updateValLabel()
				local picked = {}
				for _, o in options do
					if selected[o] then table.insert(picked, o) end
				end
				valLbl.Text = #picked == 0 and "None" or table.concat(picked, ", ")
			end

			local api = {}
			local optionBtns = {}

			local function rebuild()
				for _, b in optionBtns do b.btn:Destroy() end
				table.clear(optionBtns)
				for i, opt in options do
					local ob = create("TextButton", {
						Text = "", AutoButtonColor = false, BackgroundColor3 = Theme.Secondary,
						Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i, BorderSizePixel = 0, Parent = list,
					})
					corner(ob, 5)
					local txt = create("TextLabel", {
						BackgroundTransparency = 1, Text = opt, Font = FONT_MAIN,
						TextColor3 = selected[opt] and Theme.Accent or Theme.SubText, TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 8, 0, 0),
						Size = UDim2.new(1, -30, 1, 0), Parent = ob,
					})
					local check = icon("check", 14, false, Theme.Accent)
					check.AnchorPoint = Vector2.new(1, 0.5)
					check.Position = UDim2.new(1, -8, 0.5, 0)
					check.Visible = selected[opt] == true
					check.Parent = ob

					ob.MouseEnter:Connect(function() tween(ob, TI, { BackgroundColor3 = Theme.ElementHover }) end)
					ob.MouseLeave:Connect(function() tween(ob, TI, { BackgroundColor3 = Theme.Secondary }) end)
					ob.Activated:Connect(function()
						if multi then
							selected[opt] = not selected[opt]
						else
							table.clear(selected)
							selected[opt] = true
						end
						for _, b in optionBtns do
							local on = selected[b.opt] == true
							b.check.Visible = on
							tween(b.txt, TI, { TextColor3 = on and Theme.Accent or Theme.SubText })
						end
						updateValLabel()
						saveFlag()
						if cfg.Callback then
							if multi then
								local out = {}
								for _, o in options do
									if selected[o] then table.insert(out, o) end
								end
								task.spawn(cfg.Callback, out)
							else
								task.spawn(cfg.Callback, opt)
							end
						end
						if not multi then
							task.wait(0.05)
							api._toggle(false)
						end
					end)
					table.insert(optionBtns, { btn = ob, opt = opt, txt = txt, check = check })
				end
				updateValLabel()
			end

			local function openHeight()
				local n = #options
				if n == 0 then return headerH + 8 end
				return headerH + (n * 28) + ((n - 1) * 2) + 8
			end

			local open = false
			function api._toggle(force)
				if force ~= nil then open = force else open = not open end
				if open then list.Visible = true end
				tween(row, TI_S, { Size = UDim2.new(1, 0, 0, open and openHeight() or headerH) })
				tween(chev, TI, { Rotation = open and 180 or 0 })
				tween(chev, TI, { TextColor3 = open and Theme.Accent or Theme.SubText })
				if not open then task.delay(0.12, function() if not open then list.Visible = false end end) end
			end
			header.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			header.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			header.Activated:Connect(function() api._toggle() end)

			function api:Refresh(newOpts)
				options = newOpts or options
				rebuild()
				saveFlag()
				if open then api._toggle(true) end
			end
			function api:Set(val)
				table.clear(selected)
				if type(val) == "table" then
					for _, x in val do selected[x] = true end
				else
					selected[val] = true
				end
				rebuild()
				saveFlag()
			end
			function api:Get()
				local out = {}
				for _, o in options do
					if selected[o] then table.insert(out, o) end
				end
				return multi and out or out[1]
			end
			api.Instance = row
			rebuild()
			saveFlag()
			return api
		end

		local function addColorPicker(host, cfg)
			local color = cfg.Default or Color3.fromRGB(255, 0, 0)
			local h, s, v = color:ToHSV()
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local headerH = hasDesc and 52 or 36

			local row = newRow(host, headerH)
			row.ClipsDescendants = true
			local header = create("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, headerH), Parent = row })

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, hasDesc and 0 or 0.5, hasDesc and 17 or 0)
				ic.Parent = header
				startX = 32
			end

			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Color",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.new(0, startX, 0, 7), Size = UDim2.new(1, -(startX + 60), 0, 18), Parent = header,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 26), Size = UDim2.new(1, -(startX + 60), 0, 18), Parent = header,
				})
			else
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Color",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(1, -(startX + 60), 1, 0), Parent = header,
				})
			end

			local swatch = create("Frame", {
				BackgroundColor3 = color, AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 18),
				BorderSizePixel = 0, Parent = header,
			})
			corner(swatch, 4)
			stroke(swatch, Theme.Stroke, 0.4)

			local body = create("Frame", {
				BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, headerH),
				Size = UDim2.new(1, 0, 0, 130), Visible = false, Parent = row,
			}, {
				create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
			})

			local sv = create("Frame", {
				BackgroundColor3 = Color3.fromHSV(h, 1, 1), Size = UDim2.new(1, -34, 1, 0),
				BorderSizePixel = 0, Parent = body,
			})
			corner(sv, 4)
			create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Parent = sv }, {
				create("UIGradient", {
					Color = ColorSequence.new(Color3.new(1, 1, 1)),
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
				}),
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			})
			create("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, Parent = sv }, {
				create("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new(Color3.new(0, 0, 0)),
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
				}),
				create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			})
			local svCursor = create("Frame", {
				BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(s, 0, 1 - v, 0), Size = UDim2.fromOffset(8, 8),
				BorderSizePixel = 0, ZIndex = 5, Parent = sv,
			})
			corner(svCursor, 4)
			stroke(svCursor, Color3.new(0, 0, 0), 0.2)

			local hue = create("Frame", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0, 22, 1, 0), BorderSizePixel = 0, Parent = body,
			})
			corner(hue, 4)
			create("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
					ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
					ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
					ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
					ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
					ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
				}),
				Parent = hue,
			})
			local hueCursor = create("Frame", {
				BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, h, 0), Size = UDim2.new(1, 4, 0, 4),
				BorderSizePixel = 0, ZIndex = 5, Parent = hue,
			})
			corner(hueCursor, 2)
			stroke(hueCursor, Color3.new(0, 0, 0), 0.2)

			local function refresh(fire)
				color = Color3.fromHSV(h, s, v)
				sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
				hueCursor.Position = UDim2.new(0.5, 0, h, 0)
				swatch.BackgroundColor3 = color
				if cfg.Flag then NoirUI.Flags[cfg.Flag] = color end
				if fire and cfg.Callback then task.spawn(cfg.Callback, color) end
			end
			bindDrag(sv, function(ax, ay) s = ax; v = 1 - ay; refresh(true) end)
			bindDrag(hue, function(_, ay) h = ay; refresh(true) end)

			local open = false
			header.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			header.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			header.Activated:Connect(function()
				open = not open
				if open then body.Visible = true end
				tween(row, TI_S, { Size = UDim2.new(1, 0, 0, open and (headerH + 136) or headerH) })
				if not open then task.delay(0.12, function() if not open then body.Visible = false end end) end
			end)

			local api = {}
			function api:Set(c) h, s, v = c:ToHSV(); refresh(true) end
			function api:Get() return color end
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = color end
			api.Instance = row
			return api
		end

		local function addKeybind(host, cfg)
			local bind = cfg.Default or Enum.KeyCode.None
			local mode = cfg.Mode or "Toggle"
			local state = false
			local listening = false
			local hasDesc = cfg.Desc ~= nil and cfg.Desc ~= ""
			local row = newRow(host, hasDesc and 52 or 36)
			local btnEl = create("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Parent = row })

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, hasDesc and 0 or 0.5, hasDesc and 17 or 0)
				ic.Parent = btnEl
				startX = 32
			end

			if hasDesc then
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Keybind",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left,
					Position = UDim2.new(0, startX, 0, 7), Size = UDim2.new(1, -(startX + 110), 0, 18), Parent = btnEl,
				})
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Desc,
					Font = FONT_MAIN, TextColor3 = Theme.SubText, TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
					Position = UDim2.new(0, startX, 0, 26), Size = UDim2.new(1, -(startX + 110), 0, 18), Parent = btnEl,
				})
			else
				create("TextLabel", {
					BackgroundTransparency = 1, Text = cfg.Name or "Keybind",
					Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
					TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, startX, 0.5, 0), Size = UDim2.new(1, -(startX + 110), 1, 0), Parent = btnEl,
				})
			end

			local function keyName(kc)
				if kc == Enum.KeyCode.None then return "None" end
				if kc == Enum.KeyCode.MouseButton1 then return "Mouse1" end
				return kc.Name
			end

			local bindBtn = create("TextButton", {
				Text = keyName(bind), AutoButtonColor = false,
				BackgroundColor3 = Theme.Secondary, Font = FONT_MAIN,
				TextColor3 = Theme.Text, TextSize = 12,
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
				Size = UDim2.fromOffset(92, 24), Parent = btnEl,
			})
			corner(bindBtn, 5)
			stroke(bindBtn, Theme.Stroke, STROKE_T)
			bindBtn.MouseEnter:Connect(function() tween(bindBtn, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			bindBtn.MouseLeave:Connect(function() tween(bindBtn, TI, { BackgroundColor3 = Theme.Secondary }) end)

			local function setState(newState)
				if state == newState then return end
				state = newState
				if cfg.Flag then NoirUI.Flags[cfg.Flag] = state end
				if cfg.Callback then task.spawn(cfg.Callback, state) end
			end

			local function isBind(inp)
				if bind == Enum.KeyCode.None then return false end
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
			btnEl.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			btnEl.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			conns[#conns + 1] = btnEl.Activated:Connect(function()
				if mode == "Toggle" then setState(not state) end
			end)
			conns[#conns + 1] = UserInputService.InputBegan:Connect(function(inp, gp)
				if listening then
					if gp then return end
					if inp.KeyCode == Enum.KeyCode.Escape then
						listening = false
						bindBtn.Text = keyName(bind)
						return
					end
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
				if mode == "Hold" and isBind(inp) then setState(false) end
			end)

			for _, conn in ipairs(conns) do
				Window._conns[#Window._conns + 1] = conn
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
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = state end
			api.Instance = row
			return api
		end

		local function addProgress(host, cfg)
			local progress = math.clamp(cfg.Default or 0, 0, 1)
			local row = newRow(host, 52)

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 18, false, Theme.SubText)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0, 15)
				ic.Parent = row
				startX = 32
			end

			create("TextLabel", {
				BackgroundTransparency = 1, Text = cfg.Name or "Progress",
				Font = FONT_MAIN, TextColor3 = Theme.Text, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, startX, 0, 6), Size = UDim2.new(1, -(startX + 70), 0, 18), Parent = row,
			})
			local pctLbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = math.floor(progress * 100) .. "%",
				Font = FONT_TITLE, TextColor3 = Theme.Accent, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6),
				Size = UDim2.fromOffset(60, 18), Parent = row,
			})
			local track = create("Frame", {
				BackgroundColor3 = Theme.Off,
				Position = UDim2.new(0, 10, 0, 30), Size = UDim2.new(1, -20, 0, 8),
				BorderSizePixel = 0, Parent = row,
			})
			corner(track, 4)
			local fill = create("Frame", {
				BackgroundColor3 = Theme.Accent, Size = UDim2.new(progress, 0, 1, 0),
				BorderSizePixel = 0, Parent = track,
			})
			corner(fill, 4)

			row.MouseEnter:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.ElementHover }) end)
			row.MouseLeave:Connect(function() tween(row, TI, { BackgroundColor3 = Theme.Element }) end)
			local api = {}
			function api:Set(v)
				progress = math.clamp(v, 0, 1)
				pctLbl.Text = math.floor(progress * 100) .. "%"
				tween(fill, TI, { Size = UDim2.new(progress, 0, 1, 0) })
				if cfg.Flag then NoirUI.Flags[cfg.Flag] = progress end
			end
			function api:Get() return progress end
			if cfg.Flag then NoirUI.Flags[cfg.Flag] = progress end
			api.Instance = row
			return api
		end

		local function attach(obj, host)
			obj.CreateLabel = function(_, text) return addLabel(host, text) end
			obj.CreateParagraph = function(_, cfg) return addParagraph(host, cfg or {}) end
			obj.CreateWarning = function(_, text) return addWarning(host, text) end
			obj.CreateDivider = function() return addDivider(host) end
			obj.CreateButton = function(_, cfg) return addButton(host, cfg or {}) end
			obj.CreateToggle = function(_, cfg) return addToggle(host, cfg or {}) end
			obj.CreateSlider = function(_, cfg) return addSlider(host, cfg or {}) end
			obj.CreateTextbox = function(_, cfg) return addTextbox(host, cfg or {}) end
			obj.CreateDropdown = function(_, cfg) return addDropdown(host, cfg or {}) end
			obj.CreateColorPicker = function(_, cfg) return addColorPicker(host, cfg or {}) end
			obj.CreateKeybind = function(_, cfg) return addKeybind(host, cfg or {}) end
			obj.CreateStat = function(_, cfg) return addStat(host, cfg or {}) end
			obj.CreateProgressBar = function(_, cfg) return addProgress(host, cfg or {}) end
			return obj
		end

		attach(Tab, PageHost)

		function Tab:CreateSection(cfg, iconName)
			if type(cfg) == "string" then cfg = { Name = cfg, Icon = iconName } end
			cfg = cfg or {}

			local box = create("Frame", {
				BackgroundColor3 = Theme.Secondary, Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(PageHost),
				BorderSizePixel = 0, Parent = page,
			})
			corner(box, 6)
			stroke(box, Theme.Stroke, STROKE_T)

			local startX = 10
			if cfg.Icon then
				local ic = icon(cfg.Icon, 16, false, Theme.Accent)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0, 17)
				ic.Parent = box
				startX = 32
			end

			local titleLbl = create("TextLabel", {
				BackgroundTransparency = 1, Text = cfg.Name or "Section",
				Font = FONT_TITLE, TextColor3 = Theme.Text, TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.new(0, startX, 0, 8), Size = UDim2.new(1, -(startX + 10), 0, 18), Parent = box,
			})

			local holder = create("Frame", {
				BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 32),
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BorderSizePixel = 0, Parent = box,
			}, {
				create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
				create("UIPadding", {
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
				}),
			})

			local Section = { Instance = box }
			attach(Section, { Frame = holder, Order = 0 })

			function Section:SetName(text)
				titleLbl.Text = text
			end

			return Section
		end

		function Tab:SetName(text)
			nameLbl.Text = text
		end

		function Tab:SetIcon(iconName)
			ic.Text = iconName
		end

		return Tab
	end

	Window.Instance = BG
	table.insert(NoirUI._windows, Window)
	return Window
end

function NoirUI:DestroyAll()
	local wins = NoirUI._windows
	NoirUI._windows = {}
	for _, w in ipairs(wins) do
		pcall(function() w:Destroy() end)
	end
end

return NoirUI

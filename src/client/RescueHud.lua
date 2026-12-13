-- Küçük ikonlar yerel UI parçalarıyla çizilir. Harici görsel veya kare döngüsü yok.
local Hud = {}
local ink = Color3.fromRGB(16, 24, 47)
local white = Color3.fromRGB(249, 253, 255)
local ice = Color3.fromRGB(115, 244, 255)

local function build(parent, class, props)
	local obj = Instance.new(class)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function round(obj, r)
	build(obj, "UICorner", { CornerRadius = UDim.new(0, r) })
end

local function border(obj, color, width)
	build(obj, "UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = color, Thickness = width })
end

local function block(parent, x, y, w, h, color, r, angle)
	local part = build(parent, "Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h), BackgroundColor3 = color,
		BorderSizePixel = 0, Rotation = angle or 0,
	})
	round(part, r or 3)
	return part
end

local function symbol(parent, glyph, size)
	return build(parent, "TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = glyph,
		Font = Enum.Font.GothamBlack, TextSize = size, TextColor3 = white,
		TextStrokeColor3 = ink, TextStrokeTransparency = 0,
	})
end

function Hud.tile(button, key, slot)
	local x = ((slot - 1) % 2) * 112
	local y = math.floor((slot - 1) / 2) * 102
	button.Position = UDim2.fromOffset(x, y)
	button.Size = UDim2.fromOffset(102, 91)
	button.Name = key
	border(button, ink, 3)
	build(button, "UIGradient", {
		Rotation = 90, Color = ColorSequence.new(white, Color3.fromRGB(166, 182, 225)),
	})
	-- Asıl metin, öğretici vurgusu ve erişilebilirlik için düğmede kalır.
	local caption = block(button, 51, 73, 94, 28, ink, 9)
	local title = symbol(caption, button.Text, 16)
	title.TextScaled = true
	build(title, "UITextSizeConstraint", { MinTextSize = 9, MaxTextSize = 16 })
	button.TextTransparency = 1
	if key == "garage" then
		block(button, 51, 35, 52, 36, ink, 6)
		block(button, 51, 37, 38, 30, white, 3)
		for i = 0, 2 do
			block(button, 51, 33 + i * 7, 32, 3, ink)
		end
		block(button, 38, 17, 36, 9, ink, 4, -24)
		block(button, 64, 17, 36, 9, ink, 4, 24)
	elseif key == "robot" then
		block(button, 51, 15, 5, 14, ink)
		block(button, 51, 9, 10, 10, white, 5)
		block(button, 51, 35, 60, 19, ink, 5)
		local head = block(button, 51, 35, 48, 34, white, 10)
		border(head, ink, 3)
		block(button, 51, 34, 39, 20, ink, 7)
		for _, eye in ipairs({42, 60}) do
			block(button, eye, 34, 6, 10, ice)
		end
	elseif key == "missions" then
		local plate = block(button, 51, 32, 38, 42, white, 6)
		border(plate, ink, 3)
		block(button, 51, 12, 22, 9, ink)
		block(button, 45, 36, 15, 7, ink, 3, 45)
		block(button, 56, 33, 23, 7, ink, 3, -48)
	else
		local core = block(button, 51, 31, 34, 34, ink, 8, 45)
		border(core, white, 2)
		for _, y0 in ipairs({26, 36}) do
			block(button, 46, y0, 17, 6, ice, 3, -35)
			block(button, 56, y0, 17, 6, ice, 3, 35)
		end
	end
end

local function grid(drawer, name, y, height)
	local frame = build(drawer, "Frame", {
		Name = name, BackgroundTransparency = 1, Size = UDim2.fromOffset(340, height),
		Position = UDim2.fromOffset(14, y),
	})
	build(frame, "UIGridLayout", {
		CellSize = UDim2.fromOffset(164, 56), CellPadding = UDim2.fromOffset(12, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	return frame
end

function Hud.mount(gui, menu, quick, stats, scale)
	local drawer = build(menu, "Frame", {
		Name = "Drawer", Size = UDim2.fromOffset(368, 480),
		BackgroundColor3 = ink, BackgroundTransparency = 0.06, Visible = false,
	})
	round(drawer, 20)
	border(drawer, ice, 2)
	grid(drawer, "ProgressDock", 14, 122)
	grid(drawer, "RewardCol", 146, 56)
	grid(drawer, "Extras", 212, 122)
	local toggle = build(menu, "TextButton", {
		Name = "More", Size = UDim2.fromOffset(56, 88), BackgroundColor3 = Color3.fromRGB(38, 104, 209),
		Text = "", AutoButtonColor = true,
	})
	round(toggle, 15)
	border(toggle, ink, 3)
	local arrow = symbol(toggle, "›", 48)
	local dot = block(toggle, 50, 6, 21, 21, Color3.fromRGB(250, 60, 81), 11)
	border(dot, ink, 2)
	symbol(dot, "!", 16)
	local marks = {}
	local function updateDot()
		dot.Visible = false
		for _, mark in ipairs(marks) do
			if mark.Visible and mark.Parent.Visible and not drawer.Visible then
				dot.Visible = true
				break
			end
		end
	end
	drawer.DescendantAdded:Connect(function(obj)
		if obj:IsA("TextButton") then
			obj.Activated:Connect(function()
				drawer.Visible = false
			end)
		elseif obj.Name == "Notice" then
			table.insert(marks, obj)
			obj:GetPropertyChangedSignal("Visible"):Connect(updateDot)
			updateDot()
		end
	end)
	local menuScale = build(menu, "UIScale", {})
	local statsScale = build(stats, "UIScale", {})
	local input = game:GetService("UserInputService")
	local panels = {}
	local function layout()
		local open = drawer.Visible
		quick.Visible = not open
		arrow.Text = open and "‹" or "›"
		local drawerHeight = drawer:GetAttribute("HasShop") and 480 or 414
		drawer.Size = UDim2.fromOffset(368, drawerHeight)
		local width, height = open and 368 or 214, open and drawerHeight or 193
		menu.Size = UDim2.fromOffset(width, height)
		toggle.Position = UDim2.new(1, 10, 0.5, -44)
		local screen = gui.AbsoluteSize
		local w, h = screen.X, screen.Y
		local unit = math.clamp(math.min(w / 1150, h / 690), 0.65, 1.12)
		local touch = input.TouchEnabled
		local portrait = touch and w <= h
		local compact = open and (h < 540 or portrait)
		local blocked = false
		for _, panel in ipairs(panels) do
			if panel.Visible then blocked = true end
		end
		menu.Visible = not blocked and not menu:GetAttribute("InRun")
		stats.Visible = not compact and not blocked
		local reserve = compact and 0 or 128 * unit + (portrait and 132 or 0)
		local factor = math.max(0.1, math.min(unit, (w - 28) / (width + 66), (h - 24 - reserve) / height))
		menuScale.Scale = factor / scale.Scale
		statsScale.Scale = math.min(unit, w / 500) / scale.Scale
		local left = touch and w > h and math.min(h < 480 and 138 or 224, w * 0.26) or 14
		stats.Position = UDim2.new(0, left / scale.Scale, 1, -(portrait and 144 or 12) / scale.Scale)
		local offset = compact and touch and math.max(14, (w - (width + 66) * factor) / 2) or 14
		menu.Position = UDim2.new(0, offset / scale.Scale, 0.5, -reserve * 0.5 / scale.Scale)
		updateDot()
	end
	local function watch(screenName, panelName)
		task.spawn(function()
			local screen = gui.Parent:WaitForChild(screenName)
			local panel = screen:WaitForChild(panelName)
			table.insert(panels, panel)
			panel:GetPropertyChangedSignal("Visible"):Connect(layout)
			layout()
		end)
	end
	watch("RescueRobotUI", "MainPanel")
	watch("RescueRobotUI", "Summary")
	watch("RescueProgress", "ProgressPanel")
	watch("RescueExtras", "ExtrasPanel")
	menu:GetAttributeChangedSignal("InRun"):Connect(layout)
	toggle.Activated:Connect(function()
		drawer.Visible = not drawer.Visible
	end)
	menu:GetPropertyChangedSignal("Visible"):Connect(function()
		if not menu.Visible then drawer.Visible = false end
	end)
	drawer:GetPropertyChangedSignal("Visible"):Connect(layout)
	drawer:GetAttributeChangedSignal("HasShop"):Connect(layout)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	input:GetPropertyChangedSignal("TouchEnabled"):Connect(layout)
	scale:GetPropertyChangedSignal("Scale"):Connect(layout)
	layout()
end

return Hud

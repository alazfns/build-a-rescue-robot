-- Küçük ikonlar yerel UI parçalarıyla çizilir. Harici görsel veya kare döngüsü yok.
local Hud = {}
local TweenService = game:GetService("TweenService")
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
	elseif key == "bots" then
		for _,x0 in ipairs({34,68}) do
			local pod = block(button,x0,32,27,38,ink,8)
			border(pod,white,2)
			block(button,x0,29,19,10,ice,4)
			block(button,x0,43,12,3,white,2)
		end
		block(button,51,53,77,5,white,2)
	else
		local core = block(button, 51, 31, 34, 34, ink, 8, 45)
		border(core, white, 2)
		for _, y0 in ipairs({26, 36}) do
			block(button, 46, y0, 17, 6, ice, 3, -35)
			block(button, 56, y0, 17, 6, ice, 3, 35)
		end
	end
end

function Hud.mount(gui, menu, quick, stats, scale)
	local function box(parent,name,w,h)
		return build(parent,"Frame",{Name=name,Size=UDim2.fromOffset(w,h),BackgroundTransparency=1})
	end
	local function grid(parent,name,count,y)
		local g = box(parent,name,166,52*count)
		g.Position = UDim2.fromOffset(12,y)
		build(g,"UIGridLayout",{CellSize=UDim2.fromOffset(166,45),CellPadding=UDim2.fromOffset(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
	end
	local drawer = box(menu,"Drawer",190,225)
	drawer.BackgroundColor3,drawer.BackgroundTransparency,drawer.Visible = ink,0.06,false
	drawer.AnchorPoint,drawer.Position = Vector2.new(0,0.5),UDim2.new(0,280,0.5,0)
	round(drawer,18)
	border(drawer,ice,2)
	grid(drawer,"ProgressDock",3,12)
	grid(drawer,"Extras",1,168)
	local top = box(gui,"RewardCol",474,46)
	top.AnchorPoint,top.Position = Vector2.new(0.5,0),UDim2.new(0.5,0,0,8)
	build(top,"UIGridLayout",{CellSize=UDim2.fromOffset(150,46),CellPadding=UDim2.fromOffset(12,0),SortOrder=Enum.SortOrder.LayoutOrder})
	local shop = box(gui,"ShopDock",140,56)
	shop.AnchorPoint,shop.Position = Vector2.new(1,0.5),UDim2.new(1,-14,0.43,0)
	local toggle = build(menu,"TextButton",{Name="More",Size=UDim2.fromOffset(45,80),
		Position=UDim2.new(0,222,0.5,-40),BackgroundColor3=Color3.fromRGB(38,104,209),Text=""})
	round(toggle,14)
	border(toggle,ink,3)
	local arrow = symbol(toggle,"›",42)
	local dot = block(toggle,39,5,18,18,Color3.fromRGB(250,60,81),9)
	symbol(dot,"!",14)
	local marks,panels = {},{}
	local open,slide = false,nil
	local function updateDot()
		dot.Visible = false
		for _,mark in ipairs(marks) do
			if not open and mark.Parent and mark.Visible then dot.Visible = true break end
		end
	end
	local function expand(value)
		if slide then slide:Cancel() end
		open = value
		arrow.Text = open and "‹" or "›"
		if open then
			drawer.Position = UDim2.new(0,237,0.5,0)
			drawer.Visible = true
		end
		slide = TweenService:Create(drawer,TweenInfo.new(0.2,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
			Position=UDim2.new(0,open and 280 or 237,0.5,0),BackgroundTransparency=open and 0.06 or 1})
		slide.Completed:Once(function(status)
			if status == Enum.PlaybackState.Completed and not open then drawer.Visible = false end
		end)
		slide:Play()
		updateDot()
	end
	drawer.DescendantAdded:Connect(function(obj)
		if obj.Name=="Notice" then
			table.insert(marks,obj)
			obj:GetPropertyChangedSignal("Visible"):Connect(updateDot)
			updateDot()
		end
	end)
	toggle.Activated:Connect(function() expand(not open) end)
	menu.Size = UDim2.fromOffset(214,193)
	local ms,ss,ts,rs = build(menu,"UIScale",{}),build(stats,"UIScale",{}),build(top,"UIScale",{}),build(shop,"UIScale",{})
	local function layout()
		local screen = gui.AbsoluteSize
		local w,h = screen.X,screen.Y
		local unit = math.clamp(math.min(w/1140,h/720),0.59,1.1)
		local touch = game:GetService("UserInputService").TouchEnabled
		local blocked = false
		for _,p in ipairs(panels) do if p.Visible then blocked=true end end
		menu.Visible = not blocked and not menu:GetAttribute("InRun")
		top.Visible,shop.Visible = menu.Visible,menu.Visible
		if not menu.Visible and open then expand(false) end
		stats.Visible = not blocked
		local u = math.max(scale.Scale,0.01)
		ms.Scale = math.min(unit,math.max(0.1,(w-32)/475))/u
		ss.Scale = math.min(unit,w/580)/u
		ts.Scale = math.max(0.1,math.min(unit,(w-24)/478))/u
		rs.Scale = unit/u
		menu.Position = UDim2.new(0,12/u,0.5,-(touch and 28 or 10)/u)
		local inset = touch and w>h and math.min(124,w*0.18) or 10
		stats.Position = UDim2.new(0,inset/u,1,-(touch and w<=h and 140 or 10)/u)
	end
	for _,pair in ipairs({{"RescueRobotUI","MainPanel"},{"RescueRobotUI","Summary"},{"RescueProgress","ProgressPanel"},{"RescueExtras","ExtrasPanel"}}) do
		task.spawn(function()
			local panel = gui.Parent:WaitForChild(pair[1]):WaitForChild(pair[2])
			table.insert(panels,panel)
			panel:GetPropertyChangedSignal("Visible"):Connect(layout)
			layout()
		end)
	end
	menu:GetAttributeChangedSignal("InRun"):Connect(layout)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	scale:GetPropertyChangedSignal("Scale"):Connect(layout)
	layout()
end

return Hud

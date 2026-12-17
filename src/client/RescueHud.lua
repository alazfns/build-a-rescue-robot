-- Küçük ikonlar yerel UI parçalarıyla çizilir. Harici görsel veya kare döngüsü yok.
local Hud = {}
local UserInputService = game:GetService("UserInputService")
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

local function storefront(parent)
	block(parent,51,35,50,36,ink,5)
	block(parent,51,39,40,21,white,3)
	block(parent,59,42,11,17,ink,2)
	block(parent,41,38,12,9,ice,2)
	block(parent,51,19,58,20,ink,5)
	for i = -2,2 do
		block(parent,51+i*10,19,10,14,i%2==0 and white or Color3.fromRGB(255,101,67),4)
	end
end

function Hud.tile(button, key, slot, responsive)
	local function place()
		local index = slot - 1
		local columns = 2
		if key == "rebirth" then button.Position = UDim2.fromOffset(56,102) return end
		if responsive and button.Parent.Size.X.Offset > 214 then
			columns = 4
		end
		button.Position = UDim2.fromOffset((index % columns)*112, math.floor(index/columns)*102)
	end
	place()
	if responsive then button.Parent:GetPropertyChangedSignal("Size"):Connect(place) end
	button.Size = UDim2.fromOffset(102, 91)
	button.Name = key
	border(button, ink, 3)
	-- Asıl metin, öğretici vurgusu ve erişilebilirlik için düğmede kalır.
	local caption = block(button, 51, 73, 94, 28, ink, 9)
	local title = symbol(caption, button.Text, 16)
	title.TextScaled = true
	if key == "bots" then
		title.Position, title.Size = UDim2.fromOffset(3,0), UDim2.new(1,-6,1,0)
	end
	build(title, "UITextSizeConstraint", { MinTextSize = key == "bots" and 6 or 9, MaxTextSize = 16 })
	button.TextTransparency = 1
	if key == "shop" then
		storefront(button)
	elseif key == "daily" or key == "weekly" then
		local calendar = key == "weekly"
		block(button,51,32,calendar and 50 or 40,44,ink,7)
		block(button,51,34,calendar and 42 or 32,31,white,4)
		if calendar then
			for _,x0 in ipairs({38,64}) do block(button,x0,12,6,12,ice) end
			for i = 0,5 do
				block(button,39+(i%3)*12,28+math.floor(i/3)*12,8,8,i==4 and button.BackgroundColor3 or ink,2)
			end
		else
			block(button,51,13,20,9,ice,4)
			for i = 0,2 do
				block(button,41,25+i*9,5,5,button.BackgroundColor3)
				block(button,55,25+i*9,15,4,ink)
			end
		end
	elseif key == "rewards" then
		for _,side in ipairs({-1,1}) do
			local loop = block(button,51+10*side,16,17,10,ice,5,-side*30)
			border(loop,ink,3)
		end
		block(button,51,37,44,32,ink,5)
		block(button,51,39,36,20,white,2)
		block(button,51,26,54,14,ink,4)
		block(button,51,26,46,6,white,2)
		block(button,51,35,9,30,button.BackgroundColor3,2)
	elseif key == "garage" then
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

function Hud.clock(button)
	local pill = block(button,51,100,90,24,ink,9)
	local label = symbol(pill,"",18)
	label.TextColor3 = ice
	return label
end

function Hud.notice(button)
	local dot = block(button,97,5,23,23,Color3.fromRGB(242,58,81),12)
	dot.Name, dot.Visible, dot.ZIndex = "Notice",false,3
	border(dot,white,2)
	symbol(dot,"!",17)
	return dot
end

function Hud.shopArt(card)
	local sign = block(card,0,0,102,64,Color3.fromRGB(255,194,58),12)
	sign.Position = UDim2.fromScale(0.5,0.41)
	border(sign,ink,3)
	storefront(sign)
	local scale = build(sign,"UIScale",{})
	local function fit()
		scale.Scale = math.clamp(card.Parent.Size.Y.Offset/190,0.6,2.3)
	end
	card:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	for _,side in ipairs({-1,1}) do
		for i=0,2 do
			local dash = block(card,0,0,32,7,i==1 and white or ice,4,side*(i-1)*29)
			dash.Position = UDim2.new(0.5,side*(154+10*(i%2)),0.41,(i-1)*36)
		end
	end
end

-- Aynı sabit başlık, kaydırılabilir gövde ve güvenli ekran alanı.
-- Eski paneller kendi içerik ölçülerini ve animasyonlarını korur.
function Hud.bindSheet(panel, scale, close, content)
	local gui = panel.Parent
	local rootScale = gui:FindFirstChildOfClass("UIScale")
	local scroll = build(panel,"ScrollingFrame",{
		Name="Cards", BackgroundTransparency=1, BorderSizePixel=0, Visible=false,
		Position=UDim2.fromOffset(8,70), Size=UDim2.new(1,-16,1,-78),
		CanvasSize=UDim2.fromOffset(0,432), ScrollingDirection=Enum.ScrollingDirection.Y,
		ScrollBarThickness=5, ScrollBarImageColor3=ice,
	})
	local normalSize,normalPos = content.Size,content.Position
	local closeSize,closePos = close.Size,close.Position
	local shop,slide
	local function resize()
		if not scroll.Visible then return end
		local screen = gui.AbsoluteSize
		-- Telefonda altta, tablette iki yanda kontrol alanı bırak.
		local touch = UserInputService.TouchEnabled
		local tablet = touch and screen.Y >= 450
		local bottom = 0
		local width = screen.X-24
		if tablet and screen.X >= 980 then
			width = screen.X-440
		elseif touch then
			bottom = tablet and 216 or 110
		end
		local unit = math.max(0.1,math.min(width/800, math.clamp(screen.Y/570,0.72,1.15)))
		local height = math.min(510,(screen.Y-bottom-16)/unit)
		scale.Scale = unit / math.max(rootScale.Scale,0.01)
		panel.Size = UDim2.fromOffset(800,height)
		if slide then slide:Cancel() end
		panel.Position = UDim2.new(0.5,0,0.5,-bottom/(2*rootScale.Scale))
		-- Mağaza kartı tek ekrana sığar, uzun listelerde başlık sabit kalır.
		local body = shop and height-94 or 416
		content.Size = UDim2.fromOffset(760,body)
		scroll.CanvasSize = UDim2.fromOffset(0,body+16)
		local hit = math.max(52,math.ceil(45/unit))
		close.Size = UDim2.fromOffset(hit,hit)
		close.Position = UDim2.new(1,-14,0,math.max(0,34-hit/2))
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	rootScale:GetPropertyChangedSignal("Scale"):Connect(resize)
	return function(enabled,fresh,isShop)
		shop = isShop
		if enabled then
			scroll.Visible = true
			content.Parent = scroll
			content.Position = UDim2.fromOffset(12,8)
			resize()
			if fresh then
				scroll.CanvasPosition = Vector2.new()
				local target = panel.Position
				panel.Position = target + UDim2.fromOffset(0,8)
				slide = TweenService:Create(panel,TweenInfo.new(0.14,Enum.EasingStyle.Quad),{Position=target})
				slide:Play()
			end
		elseif scroll.Visible then
			if slide then slide:Cancel() end
			scroll.Visible = false
			content.Parent = panel
			content.Size,content.Position = normalSize,normalPos
			panel.Size,panel.Position = UDim2.fromOffset(800,500),UDim2.fromScale(0.5,0.53)
			close.Size,close.Position = closeSize,closePos
			scale.Scale = 1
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
	local top = box(gui,"RewardCol",438,112)
	top.AnchorPoint = Vector2.new(0.5,0)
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
		top.Visible = menu.Visible and not value
		if slide then slide:Cancel() end
		open = value
		arrow.Text = open and "‹" or "›"
		if open then
			drawer.Position = UDim2.new(0,237,0.5,0)
			drawer.Visible = true
		end
		slide = TweenService:Create(drawer,TweenInfo.new(0.2,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
			Position=UDim2.new(0,open and (235 + toggle.Size.X.Offset) or 237,0.5,0),BackgroundTransparency=open and 0.06 or 1})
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
	local ms,ss,ts = build(menu,"UIScale",{}),build(stats,"UIScale",{}),build(top,"UIScale",{})
	local function layout()
		local screen = gui.AbsoluteSize
		local w,h = screen.X,screen.Y
		local unit = math.clamp(math.min(w/1140,h/720),0.53,1.0)
		local touch = UserInputService.TouchEnabled
		local blocked = false
		for _,p in ipairs(panels) do if p.Visible then blocked=true end end
		menu.Visible = not blocked and not menu:GetAttribute("InRun")
		top.Visible = menu.Visible and not open
		if not menu.Visible and open then expand(false) end
		stats.Visible = not blocked
		local u = math.max(scale.Scale,0.01)
		ms.Scale = math.min(unit,math.max(0.1,(w-32)/475))/u
		toggle.Size = UDim2.fromOffset(math.max(45,math.ceil(45/(ms.Scale*u))),80)
		if open then expand(true) end
		ss.Scale = math.min(unit*0.93,w/580)/u
		ts.Scale = math.clamp(math.min(w/1360,h/860),0.50,0.88)/u
		if h >= 480 and w >= 850 then
			-- Geniş ekranda dünya tabelası ortada, bildirimler sağ altta kalır.
			top.Size = UDim2.fromOffset(214,214)
			top.AnchorPoint = Vector2.new(1,0.5)
			top.Position = UDim2.new(1,-12/u,0.40,0)
		else
			top.Size = UDim2.fromOffset(438,112)
			top.AnchorPoint = Vector2.new(0.5,0)
			top.Position = UDim2.new(0.5,0,0,10/u)
		end
		menu.Position = UDim2.new(0,12/u,0.5,-(touch and 28 or 10)/u)
		local inset = touch and w>h and (h>=450 and 222 or 124) or 10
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
	UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(layout)
	layout()
end

return Hud

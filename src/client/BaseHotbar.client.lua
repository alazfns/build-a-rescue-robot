-- Üs robot hotbarı: seçim klavye/dokunmatik, pad kullanımı ProximityPrompt.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(shared:WaitForChild("Config"))
local Inventory = require(shared:WaitForChild("HotbarInventory"))
local Strings = require(shared:WaitForChild("Strings"))
local Carry = require(script.Parent:WaitForChild("RobotCarry"))
local BotModels = require(shared:WaitForChild("BotModels"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local Request = remotes:WaitForChild("Request")
local lang = string.sub(string.lower(game:GetService("LocalizationService").RobloxLocaleId or "en"), 1, 2) == "tr" and "tr" or "en"
local inventory = Inventory.new(lang)
local pg = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "BaseRobotHotbar"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 20
gui.Parent = pg

local bar = Instance.new("Frame")
bar.Name = "Slots"
bar.AnchorPoint = Vector2.new(0.5, 1)
bar.Position = UDim2.new(0.5, 0, 1, -16)
bar.Size = UDim2.fromOffset(376, 82)
bar.BackgroundColor3 = Color3.fromRGB(18, 25, 43)
bar.BackgroundTransparency = 0.12
bar.Parent = gui
bar.Visible = false
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = bar
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(84, 106, 135)
stroke.Thickness = 1
stroke.Parent = bar

local state
local driving = false
local buttons = {}
local refreshPrompts
local prev, nextPage
local lastPickup

local function buildBot(botId, scale)
	scale = scale or 0.65
	local container = Instance.new("Model")
	container.Name = "SelectedRescueBot"

	local function piece(name, size, x, y, z, color, material, rotation, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * scale
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		if shape then p.Shape = shape end
		p.CFrame = CFrame.new(x * scale, y * scale, z * scale) * (rotation or CFrame.new())
		p.Parent = container
		return p
	end
	local ok = pcall(BotModels.Build, botId, piece)
	if not ok or not container:FindFirstChild("Body") then
		local def = Config.Bots[botId]
		piece("Body", Vector3.new(2, 2, 2), 0, 1, 0, def.Color)
	end

	return container
end

-- Önizlemede yalnız robot türü değiştiğinde yeni model ve kamera kurulur.
local function showBot(button, id)
	if button:GetAttribute("BotId") == id then return end
	button:SetAttribute("BotId", id)
	local view = button.Preview
	view:ClearAllChildren()
	if not id then return end
	local model = buildBot(id)
	model.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 28
	-- Her parçanın sekiz köşesini kare görünümde küçük bir kenar payıyla sığdır.
	local center = model:GetBoundingBox().Position
	local frame = CFrame.lookAt(center,center+Vector3.new(-0.29,-0.17,1))
	local slope = math.tan(math.rad(camera.FieldOfView/2))*0.93
	local distance = 0
	for _,part in ipairs(model:GetChildren()) do
		local cf = frame:ToObjectSpace(part.CFrame)
		for i=0,7 do
			local corner = Vector3.new(i%2, math.floor(i/2)%2, math.floor(i/4)) - Vector3.new(0.5,0.5,0.5)
			local p = cf * (part.Size * corner)
			distance = math.max(distance, p.Z + math.max(math.abs(p.X),math.abs(p.Y))/slope)
		end
	end
	camera.CFrame = frame * CFrame.new(0,0,distance)
	camera.Parent = view
	view.CurrentCamera = camera
end

local function label(parent, name, size, color)
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.TextColor3 = color
	t.Font = Enum.Font.GothamBold
	t.TextSize = size
	t.Text = ""
	t.ZIndex = 3
	t.Parent = parent
	return t
end

local white = Color3.fromRGB(248,251,255)
local ink = Color3.fromRGB(10,18,35)
local gold = Color3.fromRGB(255,213,90)
local pageLabel = label(bar,"Page",14,white)
pageLabel.BackgroundColor3 = ink
pageLabel.BackgroundTransparency = 0
pageLabel.AnchorPoint = Vector2.new(0.5,1)
pageLabel.Position = UDim2.new(0.5,0,0,2)
pageLabel.Size = UDim2.fromOffset(54,21)
Instance.new("UICorner", pageLabel).CornerRadius = UDim.new(0,7)

local card = Instance.new("Frame")
card.Name = "RobotInfo"
card.BackgroundColor3 = ink
card.Visible = false
card.ZIndex = 5
card.Parent = gui
Instance.new("UICorner",card).CornerRadius = UDim.new(0,12)
local rim = Instance.new("UIStroke",card)
rim.Thickness = 2
local function line(name, size, color)
	local t = label(card,name,size,color)
	t.ZIndex = 6
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextScaled = true
	Instance.new("UITextSizeConstraint",t).MaxTextSize = size
	return t
end
local botName = line("BotName",18,white)
local rarityName = line("Rarity",15,white)
local income = line("Income",15,Color3.fromRGB(101,234,159))

local hover, press
local function dismiss()
	if press then press.changed:Disconnect() end
	hover, press = nil, nil
	card.Visible = false
end

UserInputService.WindowFocusReleased:Connect(dismiss)

local function showInfo(button)
	local id = button:GetAttribute("BotId")
	if not id or not gui.Enabled or not bar.Visible then return end
	local bot = Config.Bots[id]
	local rarity = Config.Rarities[bot.Rarity]
	botName.Text = bot.Name[lang]
	rarityName.Text = rarity.Name[lang]
	rarityName.TextColor3 = rarity.Color
	rim.Color = rarity.Color
	income.Text = Strings.Get(lang,"hotbar_income",tostring(Config.BotIncome(id)))
	-- Alçak ekranlarda iki satır kullanarak üst menüyü ve sayfa numarasını açık bırak.
	local compact = bar.AbsolutePosition.Y < 210
	local width, height = compact and 224 or 206, compact and 56 or 92
	card.Size = UDim2.fromOffset(width,height)
	botName.Position = UDim2.fromOffset(13,compact and 3 or 6)
	botName.Size = UDim2.fromOffset(compact and 104 or 180,24)
	rarityName.Position = compact and UDim2.fromOffset(121,3) or UDim2.fromOffset(13,31)
	rarityName.Size = UDim2.fromOffset(compact and 90 or 180,24)
	rarityName.TextXAlignment = compact and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
	income.Position = UDim2.fromOffset(13,compact and 28 or 59)
	income.Size = UDim2.new(1,-26,0,24)
	local screen = gui.AbsoluteSize
	local x = button.AbsolutePosition.X + button.AbsoluteSize.X/2 - width/2
	local y = bar.AbsolutePosition.Y - height - 28
	local right = math.max(6,screen.X-width-6)
	local left = compact and math.min(198,right) or 6
	card.Position = UDim2.fromOffset(math.clamp(x,left,right),math.max(6,y))
	card.Visible = true
end

-- Ölçeklenmeyen piksel ölçüleri. Dar telefonda çubuk sayaçların üstüne geçer.
local stats
local function resizeForScreen()
	local w,h = gui.AbsoluteSize.X,gui.AbsoluteSize.Y
	if w <= 0 or h <= 0 then return end
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch or UserInputService.TouchEnabled
	local margin = touch and (h >= 450 and 186 or 114) or 8
	local left = stats and stats.AbsolutePosition.X + stats.AbsoluteSize.X + 10 or margin
	local right, bottom = w-margin, 12
	local paged = inventory.pages > 1
	local arrow = paged and 49 or 0
	local slots = math.min(5,math.max(1,#inventory.entries - (inventory.page-1)*5))
	local capacity = paged and 5 or slots
	local overhead = 12 + arrow*2 + (capacity-1)*5
	if right-left < overhead + capacity*48 then
		bottom = stats and h-stats.AbsolutePosition.Y+10 or 80
		left = math.max(margin,math.min(198,right-overhead-capacity*44))
		if right-left < overhead+capacity*44 then
			-- Çok kısa ekranlarda yan kontrollerin de üstünde kal.
			left,right = 8,w-8
			bottom = math.max(bottom,touch and (h >= 450 and 224 or 110) or 0)
		end
	end
	local side = math.clamp(math.floor((right-left-overhead)/capacity),44,h >= 450 and 78 or 60)
	local width = 12 + slots*side + (slots-1)*5 + arrow*2
	local center = math.max(left+width/2,math.min(w/2,right-width/2))
	bar.Size = UDim2.fromOffset(width,side+12)
	bar.Position = UDim2.fromOffset(math.floor(center),math.floor(h-bottom))
	for i,b in ipairs(buttons) do
		b.Size = UDim2.fromOffset(side,side)
		b.Position = UDim2.fromOffset(6+arrow+(i-1)*(side+5),6)
		b.Key.Visible = not touch
		b.Count.Size = UDim2.fromOffset(math.min(side-2,math.max(30,#b.Count.Text*8)),side < 60 and 17 or 20)
	end
end

local function refresh()
	prev.Visible = inventory.page > 1
	nextPage.Visible = inventory.page < inventory.pages
	pageLabel.Visible = inventory.pages > 1
	pageLabel.Text = pageLabel.Visible and (inventory.page .. "/" .. inventory.pages) or ""
	for i,b in ipairs(buttons) do
		local id = inventory:at(i)
		if b:GetAttribute("BotId") ~= id and (hover == b or (press and press.button == b)) then dismiss() end
		showBot(b,id)
		b.Visible = id ~= nil
		if id then
			local count = inventory.counts[id]
			local active = inventory.selected == id
			b.Count.Text = count > 1 and ("×" .. count) or ""
			b.Count.Visible = count > 1
			b.BackgroundColor3 = active and Color3.fromRGB(54,69,91) or Color3.fromRGB(34,47,68)
			b.UIStroke.Color = active and gold or Color3.fromRGB(65,83,110)
			b.UIStroke.Thickness = active and 3 or 1
		end
	end
	bar.Visible = #inventory.entries > 0 and not driving
	if refreshPrompts then refreshPrompts() end
end

local function selectSlot(i)
	if driving or not gui.Enabled then return end
	inventory:selectSlot(i)
	refresh()
end

for i=1,5 do
	local b = Instance.new("TextButton")
	b.Name = "Slot"..i
	b.Text = ""
	b.Visible = false
	b.BorderSizePixel = 0
	b.Parent = bar
	local view = Instance.new("ViewportFrame")
	view.Name = "Preview"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1,1)
	view.Ambient = Color3.fromRGB(195,205,224)
	view.LightColor = Color3.fromRGB(255,245,222)
	view.LightDirection = Vector3.new(-1,-2,2)
	view.Parent = b
	local key = label(b,"Key",14,white)
	key.Text = tostring(i)
	key.Size = UDim2.fromOffset(16,18)
	key.TextStrokeTransparency = 0.25
	local count = label(b,"Count",15,white)
	count.TextScaled = true
	count.BackgroundColor3 = ink
	count.BackgroundTransparency = 0.02
	count.AnchorPoint = Vector2.new(1,1)
	count.Position = UDim2.new(1,-1,1,-1)
	Instance.new("UITextSizeConstraint", count).MaxTextSize = 15
	Instance.new("UICorner", count).CornerRadius = UDim.new(0,6)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
	Instance.new("UIStroke", b).ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	b.MouseEnter:Connect(function()
		if press or UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse then return end
		hover = b
		showInfo(b)
	end)
	b.MouseLeave:Connect(function()
		if hover == b then dismiss() end
	end)
	b.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch then return end
		dismiss()
		local gesture = {button=b, input=input, start=input.Position, time=os.clock()}
		press = gesture
		gesture.changed = input:GetPropertyChangedSignal("UserInputState"):Connect(function()
			if press ~= gesture then return end
			local status = input.UserInputState
			if status == Enum.UserInputState.Cancel then
				dismiss()
			elseif status == Enum.UserInputState.End then
				dismiss()
				if not gesture.held and os.clock()-gesture.time < 0.4 then selectSlot(i) end
			end
		end)
		task.delay(0.4,function()
			if press == gesture then
				gesture.held = true
				showInfo(b)
			end
		end)
	end)
	b.Activated:Connect(function(input)
		-- Dokunmayı yalnız yukarıdaki basış izleyicisi işler. Uzun basıştan sonraki Activated seçim yapmaz.
		if input.UserInputType == Enum.UserInputType.Touch then return end
		dismiss()
		selectSlot(i)
	end)
	buttons[i] = b
end

UserInputService.TouchMoved:Connect(function(input)
	if press and input == press.input and (input.Position-press.start).Magnitude > 12 then dismiss() end
end)

local function turnPage(delta)
	if not inventory:turn(delta) then return end
	dismiss()
	refresh()
	resizeForScreen()
end

local function arrow(name,delta)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.fromOffset(44,44)
	b.AnchorPoint = Vector2.new(delta < 0 and 0 or 1,0.5)
	b.Position = UDim2.new(b.AnchorPoint.X,-delta*6,0.5,0)
	b.BackgroundColor3 = Color3.fromRGB(47,66,98)
	b.Text = delta < 0 and "‹" or "›"
	b.TextColor3 = white
	b.Font = Enum.Font.GothamBold
	b.TextSize = 32
	b.Visible = false
	b.Parent = bar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,9)
	b.Activated:Connect(function() turnPage(delta) end)
	return b
end
prev = arrow("PreviousPage",-1)
nextPage = arrow("NextPage",1)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	dismiss()
	resizeForScreen()
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(resizeForScreen)
resizeForScreen()
task.spawn(function()
	stats = pg:WaitForChild("RescueRobotUI"):WaitForChild("Stats")
	stats:GetPropertyChangedSignal("AbsolutePosition"):Connect(resizeForScreen)
	stats:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeForScreen)
	resizeForScreen()
end)

Carry.start(buildBot)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or driving or not gui.Enabled then return end
	local number = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
	if number >= 1 and number <= 5 then
		selectSlot(number)
	elseif input.KeyCode == Enum.KeyCode.LeftBracket then
		turnPage(-1)
	elseif input.KeyCode == Enum.KeyCode.RightBracket then
		turnPage(1)
	end
end)

local hooked = {}
local watched = {}
local ownedPrompts = {}
local shown, preview, outline, previewId
local inside = false

local function clearPreview()
	if preview then preview:Destroy() end
	if outline then outline:Destroy() end
	preview, outline, previewId = nil,nil,nil
end

local function drawPreview()
	local id = inventory.selected
	local pad = shown and shown.Parent
	local plot = shown and hooked[shown]
	if not pad or not plot or plot:GetAttribute("OwnerId") ~= player.UserId or not inside
		or not shown.Enabled or not id or not state or not gui.Enabled or driving
		or shown:GetAttribute("Slot") > state.slots or pad:GetAttribute("Occupant")
		or (state.placed and state.placed[tostring(shown:GetAttribute("Slot"))]) then
		clearPreview()
		return
	end
	if previewId == id and outline and outline.Adornee == pad then return end
	clearPreview()
	previewId = id
	outline = Instance.new("Highlight")
	outline.Adornee = pad
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.FillColor = Color3.fromRGB(67, 255, 165)
	outline.FillTransparency = 0.66
	outline.OutlineColor = Color3.fromRGB(206,255,214)
	outline.Parent = pad
	preview = buildBot(id,1.6)
	preview.Name = "StandPreview"
	local origin = pad.CFrame * CFrame.new(0,pad.Size.Y/2,0) * CFrame.Angles(0,math.pi,0)
	for _,part in ipairs(preview:GetChildren()) do
		part.CFrame = origin * part.CFrame
		part.Transparency = 0.39
	end
	preview.Parent = workspace.CurrentCamera
end

local function clearSelection()
	inventory.selected, lastPickup, shown = nil,nil,nil
	dismiss()
	clearPreview()
	refresh()
end

-- Üs sınırı, döndürülmüş karşı parsellerde de aynı zemin parçasından okunur.
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed = elapsed + dt
	if elapsed < 0.08 then return end
	elapsed = 0
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local wasInside = inside
	inside = false
	if root then
		for plot in pairs(watched) do
			local floor = plot:FindFirstChild("Floor")
			if floor and plot:GetAttribute("OwnerId") == player.UserId then
				local pos = floor.CFrame:PointToObjectSpace(root.Position)
				inside = math.abs(pos.X) <= floor.Size.X/2 and math.abs(pos.Z) <= floor.Size.Z/2
				break
			end
		end
	end
	if wasInside and not inside and inventory.selected then clearSelection() end
	if shown then drawPreview() end
end)

refreshPrompts = function()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local active = gui.Enabled and not driving and hum ~= nil and hum.Health > 0
	Carry.select(active and inventory.selected or nil, Request)
	for prompt, plot in pairs(ownedPrompts) do
		if prompt.Parent and prompt:IsDescendantOf(workspace) then
			local slot = prompt:GetAttribute("Slot")
			local placed = state and state.placed and state.placed[tostring(slot)]
			prompt.ActionText = placed and (lang == "tr" and "Robotu geri al" or "Take robot") or (lang == "tr" and "Robot yerleştir" or "Place robot")
			prompt.Enabled = active and plot:GetAttribute("OwnerId") == player.UserId
				and state ~= nil and slot <= state.slots and (placed or inventory.selected) ~= nil
			if prompt.Enabled then
				prompt.ObjectText = Config.Bots[placed or inventory.selected].Name[lang]
			end
		end
	end
	drawPreview()
end
local function updateInventory()
	local pickup
	if not driving then pickup,lastPickup = lastPickup,nil end
	inventory:update(state and state.bots, state and state.placed, pickup)
	if lastPickup and (inventory.counts[lastPickup] or 0) <= 0 then lastPickup = nil end
	refresh()
	resizeForScreen()
end

remotes:WaitForChild("State").OnClientEvent:Connect(function(newState)
	if state and newState.major then
		for _, id in ipairs(Config.BotOrder) do
			local n = (newState.major.bots or {})[id] or 0
			if n > ((state.bots and state.bots[id]) or 0) then lastPickup = id end
		end
	end
	state = newState.major
	updateInventory()
end)

task.delay(3, function()
	if state then return end
	local ok, result = pcall(function() return Request:InvokeServer("GetState") end)
	if ok and result and result.state and not state then
		state = result.state.major
		updateInventory()
	end
end)

-- Aynı karede birden çok kat yüklenebilir.
local refreshQueued = false
local function queuePromptRefresh()
	if refreshQueued then return end
	refreshQueued = true
	task.defer(function()
		refreshQueued = false
		refreshPrompts()
	end)
end

local function bindPrompt(prompt)
	if not prompt:IsA("ProximityPrompt") or prompt.Name ~= "RobotSlotPrompt" or hooked[prompt] then return end
	local pad = prompt.Parent
	local plot = pad
	local bases = workspace:FindFirstChild("Bases")
	while plot and plot.Parent ~= bases do plot = plot.Parent end
	if not plot then return end
	hooked[prompt] = plot
	local group = watched[plot]
	if not group then
		group = {}
		watched[plot] = group
		-- Misafir üslerini yalnız sahiplik değiştiğinde güncelle.
		plot:GetAttributeChangedSignal("OwnerId"):Connect(function()
			local mine = plot:GetAttribute("OwnerId") == player.UserId
			for item in pairs(group) do
				ownedPrompts[item] = mine and plot or nil
				if not mine then item.Enabled = false end
			end
			refreshPrompts()
		end)
		plot.Destroying:Connect(function() watched[plot] = nil end)
	end
	group[prompt] = true
	prompt.Enabled = false
	if plot:GetAttribute("OwnerId") == player.UserId then
		ownedPrompts[prompt] = plot
		queuePromptRefresh()
	end
	local function hide()
		if shown == prompt then
			shown = nil
			clearPreview()
		end
	end
	prompt.PromptShown:Connect(function()
		shown = prompt
		drawPreview()
	end)
	prompt.PromptHidden:Connect(hide)
	prompt.Destroying:Connect(function()
		hide()
		hooked[prompt] = nil
		group[prompt] = nil
		ownedPrompts[prompt] = nil
	end)
	prompt.Triggered:Connect(function()
		if plot:GetAttribute("OwnerId") ~= player.UserId then return end
		local slot = prompt:GetAttribute("Slot")
		local placed = state and state.placed and state.placed[tostring(slot)]
		if placed then
			Request:InvokeServer("RemoveBot", slot)
		elseif inventory.selected then
			Request:InvokeServer("PlaceBot", inventory.selected, slot)
		end
	end)
end

local bases = workspace:WaitForChild("Bases", 60)
if bases then
	for _, item in ipairs(bases:GetDescendants()) do bindPrompt(item) end
	bases.DescendantAdded:Connect(bindPrompt)
end

player.CharacterRemoving:Connect(clearSelection)
local function watchCharacter(character)
	local function syncDriving()
		if player.Character ~= character then return end
		driving = character:GetAttribute("Driving") == true
		if driving then
			clearSelection()
		end
		updateInventory()
	end
	character:GetAttributeChangedSignal("Driving"):Connect(syncDriving)
	syncDriving()
	local hum = character:WaitForChild("Humanoid",10)
	if hum and player.Character == character then
		hum.Died:Connect(function()
			if player.Character == character then clearSelection() end
		end)
		refreshPrompts()
	end
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then watchCharacter(player.Character) end

-- Menü açıkken çubuk ve kısayol tuşları devre dışı kalır.
gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if not gui.Enabled then dismiss() end
	refreshPrompts()
end)
local windows = {}
local function syncWindows()
	for _,window in ipairs(windows) do
		if window.Visible then gui.Enabled = false return end
	end
	gui.Enabled = true
end
for _,pair in ipairs({{"RescueProgress","ProgressPanel"},{"RescueExtras","ExtrasPanel"},{"RescueRobotUI","MainPanel"},{"RescueRobotUI","Summary"}}) do
	task.spawn(function()
		local window = pg:WaitForChild(pair[1]):WaitForChild(pair[2])
		table.insert(windows,window)
		window:GetPropertyChangedSignal("Visible"):Connect(syncWindows)
		syncWindows()
	end)
end

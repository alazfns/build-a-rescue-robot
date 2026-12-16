-- Üs robot hotbarı: seçim klavye/dokunmatik, pad kullanımı ProximityPrompt.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(shared:WaitForChild("Config"))
local BotModels = require(shared:WaitForChild("BotModels"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local Request = remotes:WaitForChild("Request")
local lang = string.sub(string.lower(player.LocaleId or "en"), 1, 2) == "tr" and "tr" or "en"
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
local uiScale = Instance.new("UIScale")
uiScale.Parent = bar
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = bar
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(70, 200, 255)
stroke.Thickness = 2
stroke.Parent = bar

local state, entries, selected, page = nil, {}, nil, 1
local driving = false
local buttons = {}
local refreshPrompts
local prev, nextPage
local lastPickup
local function remaining(botId)
	local count = (state and state.bots and state.bots[botId]) or 0
	for _, placedId in pairs((state and state.placed) or {}) do
		if placedId == botId then count = count - 1 end
	end
	return count
end

local function refresh()
	entries = {}
	for _, botId in ipairs(Config.BotOrder) do
		if remaining(botId) > 0 then table.insert(entries, botId) end
	end
	if lastPickup and remaining(lastPickup) <= 0 then lastPickup = nil end
	local pageCount = math.max(1, math.ceil(#entries / 5))
	page = math.min(page, pageCount)
	local index = selected and table.find(entries, selected)
	if index then
		page = math.ceil(index / 5)
	else
		selected = nil
	end
	prev.Visible = page > 1
	nextPage.Visible = page < pageCount
	for i = 1, 5 do
		local id = entries[(page - 1) * 5 + i]
		local b = buttons[i]
		if id then
			local def = Config.Bots[id]
			b.Visible = true
			b.BackgroundColor3 = def.Color:Lerp(Color3.new(1,1,1),0.32)
			b.Text = tostring(i) .. "\n" .. (def.Name[lang] or def.Name.en) .. " ×" .. remaining(id)
			b.UIStroke.Color = selected == id and Color3.fromRGB(255, 214, 70) or Color3.fromRGB(220, 230, 255)
			b.UIStroke.Thickness = selected == id and 3 or 1
			b:SetAttribute("BotId", id)
		else
			b.Visible = false
			b:SetAttribute("BotId", nil)
		end
	end
	bar.Visible = #entries > 0 and not driving
	if refreshPrompts then refreshPrompts() end
end

-- İki ScreenGui aynı güvenli alanı kullanır. Sayaçlar ve sayfa okları için yer bırak.
local stats
local function resizeForScreen()
	local w, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
	if w <= 0 or h <= 0 then return end
	local touch = UserInputService.TouchEnabled
	local portrait = touch and w <= h
	local right = w - (touch and not portrait and (h >= 450 and 186 or 114) or 8)
	local left = 8
	local bottom = 14
	if stats and not portrait then
		left = math.max(left, stats.AbsolutePosition.X + stats.AbsoluteSize.X + 10)
		if right - left < 218 then
			-- Çok dar ekranlarda çubuğu sayaçların üstüne taşı.
			bottom = stats.AbsoluteSize.Y + 22
			left, right = 8, w - 8
		end
	end
	local scale = math.min(1, (right - left) / 412, math.max(0.6, h / 510))
	local half = 206 * scale
	uiScale.Scale = scale
	bar.Position = UDim2.fromOffset(math.max(left + half, math.min(w / 2, right - half)), h - bottom)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeForScreen)
UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(resizeForScreen)
resizeForScreen()
task.spawn(function()
	stats = pg:WaitForChild("RescueRobotUI"):WaitForChild("Stats")
	stats:GetPropertyChangedSignal("AbsolutePosition"):Connect(resizeForScreen)
	stats:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeForScreen)
	resizeForScreen()
end)

for i = 1, 5 do
	local b = Instance.new("TextButton")
	b.Name = "Slot" .. i
	b.Size = UDim2.fromOffset(68, 62)
	b.Position = UDim2.fromOffset(10 + (i - 1) * 72, 10)
	b.BackgroundColor3 = Color3.fromRGB(55, 70, 100)
	b.TextColor3 = Color3.fromRGB(15, 22, 36)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextWrapped = true
	b.AutoButtonColor = true
	b.Parent = bar
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(220, 230, 255)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = b
	b.Activated:Connect(function()
		local id = b:GetAttribute("BotId")
		if selected == id then selected = nil else selected = id end
		refresh()
	end)
	buttons[i] = b
end

local function turnPage(delta)
	local target = page + delta
	if target < 1 or target > math.ceil(#entries / 5) then return end
	selected = nil
	page = target
	refresh()
end

prev = Instance.new("TextButton")
prev.Name = "PreviousPage"
prev.Size = UDim2.fromOffset(24, 62)
prev.Position = UDim2.fromOffset(-18, 10)
prev.BackgroundColor3 = Color3.fromRGB(34, 44, 74)
prev.Text = "‹"
prev.TextColor3 = Color3.new(1, 1, 1)
prev.TextSize = 22
prev.Parent = bar
prev.Activated:Connect(function() turnPage(-1) end)
prev.Visible = false
nextPage = prev:Clone()
nextPage.Name = "NextPage"
nextPage.Position = UDim2.new(1, -6, 0, 10)
nextPage.Text = "›"
nextPage.Parent = bar
nextPage.Activated:Connect(function() turnPage(1) end)

local function heldModel(botId)
	local container = Instance.new("Model")
	container.Name = "SelectedRescueBot"
	local pieces = {}
	local function piece(name, size, x, y, z, color, material, rotation, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * 0.65
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		if shape then p.Shape = shape end
		local localCf = CFrame.new(x * 0.65, y * 0.65, z * 0.65) * (rotation or CFrame.new())
		pieces[#pieces + 1] = { part = p, cf = localCf }
		p.Parent = container
		return p
	end
	local ok = pcall(BotModels.Build, botId, piece)
	if not ok or #pieces == 0 then
		local def = Config.Bots[botId]
		piece("Body", Vector3.new(2, 2, 2), 0, 1, 0, def.Color)
	end
	container.Parent = workspace.CurrentCamera
	return container, pieces
end

local held, heldPieces, heldId
local function updateHeld()
	local visibleId = gui.Enabled and selected or nil
	if visibleId ~= heldId then
		if held then held:Destroy() end
		held, heldPieces, heldId = nil, nil, visibleId
		if visibleId then held, heldPieces = heldModel(visibleId) end
	end
	if held then
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local base = root.CFrame * CFrame.new(1.4, 0.2, -1.6) * CFrame.Angles(0, math.rad(180), 0)
			for _, item in ipairs(heldPieces) do item.part.CFrame = base * item.cf end
		end
	end
end
RunService.RenderStepped:Connect(updateHeld)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or driving or not gui.Enabled then return end
	local number = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
	if number >= 1 and number <= 5 then
		local id = entries[(page - 1) * 5 + number]
		if id then if selected == id then selected = nil else selected = id end; refresh() end
	elseif input.KeyCode == Enum.KeyCode.LeftBracket then
		turnPage(-1)
	elseif input.KeyCode == Enum.KeyCode.RightBracket then
		turnPage(1)
	end
end)

local hooked = {}
local watched = {}
refreshPrompts = function()
	for prompt, plot in pairs(hooked) do
		if prompt.Parent and prompt:IsDescendantOf(workspace) then
			prompt.Enabled = gui.Enabled and not driving and plot:GetAttribute("OwnerId") == player.UserId
			local slot = prompt:GetAttribute("Slot")
			local placed = state and state.placed and state.placed[tostring(slot)]
			prompt.ActionText = placed and (lang == "tr" and "Robotu geri al" or "Take robot") or (lang == "tr" and "Robot yerleştir" or "Place robot")
			if placed or selected then
				prompt.ObjectText = Config.Bots[placed or selected].Name[lang]
			else
				prompt.Enabled = false
			end
		end
	end
end
remotes:WaitForChild("State").OnClientEvent:Connect(function(newState)
	if state and newState.major then
		for _, id in ipairs(Config.BotOrder) do
			local n = (newState.major.bots or {})[id] or 0
			if n > ((state.bots and state.bots[id]) or 0) then lastPickup = id end
		end
	end
	state = newState.major
	if not driving and lastPickup then selected,lastPickup = lastPickup,nil end
	refresh()
end)

task.delay(3, function()
 if state then return end
 local ok, result = pcall(function() return Request:InvokeServer("GetState") end)
 if ok and result and result.state and not state then
  state = result.state.major
  refresh()
  refreshPrompts()
 end
end)

local function bindPrompt(prompt)
	if not prompt:IsA("ProximityPrompt") or prompt.Name ~= "RobotSlotPrompt" or hooked[prompt] then return end
	local pad = prompt.Parent
	local plot = pad
	local bases = workspace:FindFirstChild("Bases")
	while plot and plot.Parent ~= bases do plot = plot.Parent end
	if not plot then return end
	hooked[prompt] = plot
	if not watched[plot] then
		watched[plot] = true
		plot:GetAttributeChangedSignal("OwnerId"):Connect(refreshPrompts)
	end
	prompt.Enabled = false
	if plot:GetAttribute("OwnerId") == player.UserId then task.defer(refreshPrompts) end
	prompt.Destroying:Connect(function() hooked[prompt] = nil end)
	prompt.Triggered:Connect(function()
		if plot:GetAttribute("OwnerId") ~= player.UserId then return end
		local slot = prompt:GetAttribute("Slot")
		local placed = state and state.placed and state.placed[tostring(slot)]
		if placed then
			Request:InvokeServer("RemoveBot", slot)
		elseif selected then
			Request:InvokeServer("PlaceBot", selected, slot)
		end
	end)
end

local bases = workspace:WaitForChild("Bases", 60)
if bases then
	for _, item in ipairs(bases:GetDescendants()) do bindPrompt(item) end
	bases.DescendantAdded:Connect(bindPrompt)
end

local function watchCharacter(character)
	local function syncDriving()
		driving = character:GetAttribute("Driving") == true
		if driving then selected = nil
		elseif lastPickup then selected,lastPickup = lastPickup,nil end
		refresh()
	end
	character:GetAttributeChangedSignal("Driving"):Connect(syncDriving)
	syncDriving()
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then watchCharacter(player.Character) end

-- Menü açıkken çubuk ve kısayol tuşları devre dışı kalır.
gui:GetPropertyChangedSignal("Enabled"):Connect(refreshPrompts)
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

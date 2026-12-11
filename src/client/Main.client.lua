-- Main (istemci): arayüz, görev HUD'u, bildirimler, küçük efektler.
-- İstemci hiçbir ekonomik karar vermez; yalnız istek gönderir ve sunucu durumunu gösterir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local LocalizationService = game:GetService("LocalizationService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Request = Remotes:WaitForChild("Request")

-- Dil: Türkçe cihazlarda Türkçe, diğerlerinde İngilizce
local lang = "en"
pcall(function()
	local loc = string.lower(LocalizationService.RobloxLocaleId or "")
	if string.sub(loc, 1, 2) == "tr" then
		lang = "tr"
	end
end)
local function L(key, ...)
	return Strings.Get(lang, key, ...)
end

local TH = {
	bg = Color3.fromRGB(16, 21, 38),
	panel = Color3.fromRGB(24, 31, 54),
	card = Color3.fromRGB(34, 44, 74),
	orange = Color3.fromRGB(255, 146, 38),
	yellow = Color3.fromRGB(255, 204, 52),
	cyan = Color3.fromRGB(70, 200, 255),
	green = Color3.fromRGB(70, 210, 120),
	red = Color3.fromRGB(235, 70, 70),
	gray = Color3.fromRGB(90, 98, 120),
	text = Color3.fromRGB(245, 247, 255),
	muted = Color3.fromRGB(165, 175, 205),
}
local FONT = Enum.Font.GothamBold
local FONT_REG = Enum.Font.Gotham
local FONT_TITLE = Enum.Font.FredokaOne

local state = nil
local openPanelName = nil
local selectedSlot = "Drive"
local warnedSave = false

---------------------------------------------------------------- yardımcılar
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function corner(inst, r)
	make("UICorner", { CornerRadius = UDim.new(0, r or 12) }, inst)
end

local function stroke(inst, color, thickness)
	make("UIStroke", { Color = color, Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
end

local function text(parent, props)
	local base = {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = TH.text,
		TextScaled = false,
		TextSize = 20,
		TextWrapped = true,
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return make("TextLabel", base, parent)
end

local function button(parent, label, color, size, onClick)
	local b = make("TextButton", {
		Size = size,
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Font = FONT,
		Text = label,
		TextSize = 20,
		TextColor3 = TH.bg,
	}, parent)
	corner(b, 12)
	local scale = make("UIScale", { Scale = 1 }, b)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.08), { Scale = 0.94 }):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	if onClick then
		b.Activated:Connect(onClick)
	end
	return b
end

local function clear(frame)
	for _, c in ipairs(frame:GetChildren()) do
		if not c:IsA("UIListLayout") and not c:IsA("UIGridLayout") and not c:IsA("UIPadding") then
			c:Destroy()
		end
	end
end

---------------------------------------------------------------- ekran
local gui = make("ScreenGui", {
	Name = "RescueRobotUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = false,
}, player:WaitForChild("PlayerGui"))

local uiScale = make("UIScale", {}, gui)
local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local s = math.min(vp.X / 1280, vp.Y / 720)
	local minScale = UserInputService.TouchEnabled and 0.62 or 0.5
	uiScale.Scale = math.clamp(s, minScale, 1.25)
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Üst şerit: para, seviye, kurtarılan
local topBar = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(540, 46),
	BackgroundTransparency = 1,
}, gui)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Padding = UDim.new(0, 10),
}, topBar)

local function pill(color, width)
	local f = make("Frame", { Size = UDim2.fromOffset(width, 46), BackgroundColor3 = TH.panel, BackgroundTransparency = 0.08 }, topBar)
	corner(f, 23)
	stroke(f, color, 2)
	return text(f, { Size = UDim2.fromScale(1, 1), TextSize = 22, TextColor3 = color, Text = "" })
end
local cashLabel = pill(TH.green, 200)
local levelLabel = pill(TH.yellow, 120)
local rescuedLabel = pill(TH.cyan, 190)

-- Sol menü
local menu = make("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.56, 0), -- sol üstteki Roblox sohbet kutusunun altında
	Size = UDim2.fromOffset(190, 230),
	BackgroundTransparency = 1,
}, gui)
make("UIListLayout", { Padding = UDim.new(0, 12) }, menu)

local openPanel -- ileri bildirim
button(menu, L("garage"), TH.orange, UDim2.fromOffset(190, 64), function()
	openPanel("garage")
end)
button(menu, L("missions"), TH.cyan, UDim2.fromOffset(190, 64), function()
	openPanel("missions")
end)
button(menu, L("ranks"), TH.yellow, UDim2.fromOffset(190, 64), function()
	openPanel("ranks")
end)

-- Panel
local panel = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.53),
	Size = UDim2.fromOffset(800, 500),
	BackgroundColor3 = TH.panel,
	Visible = false,
}, gui)
corner(panel, 18)
stroke(panel, TH.orange, 3)
local panelTitle = text(panel, {
	Position = UDim2.fromOffset(24, 12),
	Size = UDim2.new(1, -110, 0, 44),
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = FONT_TITLE,
	TextSize = 34,
	TextColor3 = TH.yellow,
	Text = "",
})
local closeBtn = button(panel, L("close"), TH.red, UDim2.fromOffset(52, 52), function()
	openPanel(nil)
end)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -14, 0, 10)
closeBtn.TextColor3 = TH.text
local content = make("Frame", {
	Position = UDim2.fromOffset(20, 68),
	Size = UDim2.new(1, -40, 1, -84),
	BackgroundTransparency = 1,
}, panel)

-- Görev HUD
local missionHud = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 62),
	Size = UDim2.fromOffset(520, 104),
	BackgroundColor3 = TH.panel,
	BackgroundTransparency = 0.08,
	Visible = false,
}, gui)
corner(missionHud, 16)
stroke(missionHud, TH.cyan, 2)
local hudTitle = text(missionHud, {
	Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -32, 0, 28),
	Font = FONT_TITLE, TextSize = 26, TextColor3 = TH.yellow, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
})
local hudTime = text(missionHud, {
	Position = UDim2.new(1, -16, 0, 6), AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(200, 28),
	TextSize = 22, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
})
local barBack = make("Frame", {
	Position = UDim2.fromOffset(16, 40), Size = UDim2.new(1, -32, 0, 16), BackgroundColor3 = TH.bg,
}, missionHud)
corner(barBack, 8)
local barFill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = TH.green }, barBack)
corner(barFill, 8)
local hudInfo = text(missionHud, {
	Position = UDim2.fromOffset(16, 64), Size = UDim2.new(1, -32, 0, 30),
	TextSize = 20, TextColor3 = TH.text, Text = "",
})

local hint = text(gui, {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 174), Size = UDim2.fromOffset(640, 50),
	TextSize = 20, TextColor3 = TH.yellow, TextStrokeTransparency = 0.4, Text = "", Visible = false,
})

local returnBtn = button(gui, L("return_garage"), TH.red, UDim2.fromOffset(240, 56), function()
	task.spawn(function()
		Request:InvokeServer("ReturnToGarage")
	end)
end)
-- sağ ortada: Roblox oyuncu listesi (sağ üst) ve mobil joystick (sol alt) ile çakışmaz
returnBtn.AnchorPoint = Vector2.new(1, 0.5)
returnBtn.Position = UDim2.new(1, -16, 0.5, 0)
returnBtn.TextColor3 = TH.text
returnBtn.Visible = false

-- Bildirimler
local toasts = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 230), Size = UDim2.fromOffset(520, 300),
	BackgroundTransparency = 1,
}, gui)
make("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center }, toasts)

local function toast(msg, color)
	local f = make("Frame", { Size = UDim2.fromOffset(480, 46), BackgroundColor3 = TH.panel, BackgroundTransparency = 0.05 }, toasts)
	corner(f, 12)
	stroke(f, color or TH.yellow, 2)
	local t = text(f, { Size = UDim2.fromScale(1, 1), TextSize = 20, Text = msg, TextColor3 = color or TH.text })
	task.delay(2.6, function()
		if f.Parent then
			TweenService:Create(f, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(t, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
			task.wait(0.4)
			f:Destroy()
		end
	end)
	local children = 0
	for _, c in ipairs(toasts:GetChildren()) do
		if c:IsA("Frame") then
			children = children + 1
		end
	end
	if children > 4 then
		for _, c in ipairs(toasts:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
				break
			end
		end
	end
end

local function showResult(res)
	if type(res) ~= "table" or not res.msg then
		return
	end
	local args = type(res.args) == "table" and res.args or {}
	toast(L(res.msg, unpack(args)), res.ok and TH.green or TH.red)
end

local function invoke(action, arg)
	task.spawn(function()
		local ok, res = pcall(function()
			return Request:InvokeServer(action, arg)
		end)
		if ok then
			showResult(res)
		end
	end)
end

---------------------------------------------------------------- paneller
local function partStatText(id)
	local p = Config.Parts[id]
	if p.Slot == "Drive" then
		return string.format("%s x%.2f\n%s x%.2f\n%s x%.2f", L("ground"), p.GroundMult, L("rubble"), p.RubbleMult, L("water"), p.WaterMult)
	elseif p.Slot == "Motor" then
		return L("speed") .. ": " .. p.Speed .. " studs/s"
	elseif p.Slot == "Tool" then
		return L("range") .. ": " .. p.Range .. "\n" .. L("capacity") .. ": " .. p.Capacity
	elseif p.Slot == "Battery" then
		return L("duration") .. ": " .. p.Duration .. "s"
	elseif p.RubbleReduction then
		return "-" .. math.floor(p.RubbleReduction * 100) .. "% " .. L("rubble_slow")
	elseif p.RangeBonus then
		return "+" .. p.RangeBonus .. " " .. L("range")
	end
	return "-"
end

local function renderGarage()
	panelTitle.Text = L("garage")
	clear(content)
	if not state then
		return
	end
	local tabs = make("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, tabs)
	for _, slot in ipairs(Config.Slots) do
		local active = slot == selectedSlot
		local b = button(tabs, L(slot), active and TH.orange or TH.card, UDim2.fromOffset(144, 46), function()
			selectedSlot = slot
			renderGarage()
		end)
		b.TextColor3 = active and TH.bg or TH.text
	end

	local s = Config.GetStats(state.equipped)
	text(content, {
		Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 28), TextSize = 18, TextColor3 = TH.cyan,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.format("%s %d   |   %s %d   |   %s %d   |   %s %ds",
			L("speed"), s.Speed, L("range"), s.Range, L("capacity"), s.Capacity, L("duration"), s.Duration),
	})

	local row = make("Frame", { Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 1, -90), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 14), HorizontalAlignment = Enum.HorizontalAlignment.Center }, row)
	for _, id in ipairs(Config.PartsForSlot(selectedSlot)) do
		local p = Config.Parts[id]
		local owned = state.owned[id] == true
		local equipped = state.equipped[p.Slot] == id
		local card = make("Frame", { Size = UDim2.fromOffset(238, 318), BackgroundColor3 = TH.card }, row)
		corner(card, 14)
		stroke(card, equipped and TH.green or TH.gray, equipped and 3 or 1)
		text(card, { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 0, 30), Font = FONT_TITLE, TextSize = 24, TextColor3 = TH.yellow, Text = p.Name })
		text(card, { Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 0, 50), Font = FONT_REG, TextSize = 17, TextColor3 = TH.muted, Text = p.Desc[lang] or p.Desc.en })
		text(card, { Position = UDim2.fromOffset(12, 104), Size = UDim2.new(1, -24, 0, 80), TextSize = 18, TextColor3 = TH.cyan, Text = partStatText(id) })
		text(card, { Position = UDim2.fromOffset(12, 192), Size = UDim2.new(1, -24, 0, 30), TextSize = 22, TextColor3 = TH.green, Text = (p.Price == 0) and L("free") or ("$" .. p.Price) })
		local label, color, action
		if equipped then
			label, color = L("equipped"), TH.gray
		elseif owned then
			label, color, action = L("equip"), TH.green, "Equip"
		else
			label = L("buy") .. "  $" .. p.Price
			color = (state.cash >= p.Price) and TH.orange or TH.gray
			action = "Buy"
		end
		local b = button(card, label, color, UDim2.new(1, -24, 0, 56), function()
			if action then
				invoke(action, id)
			end
		end)
		b.Position = UDim2.new(0, 12, 1, -68)
	end
end

local function renderMissions()
	panelTitle.Text = L("missions")
	clear(content)
	if not state then
		return
	end
	local row = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 18), HorizontalAlignment = Enum.HorizontalAlignment.Center }, row)
	for _, id in ipairs(Config.MissionOrder) do
		local m = Config.Missions[id]
		local unlocked = state.unlocked[id] == true
		local done = state.completed[id] == true
		local card = make("Frame", { Size = UDim2.fromOffset(360, 400), BackgroundColor3 = TH.card }, row)
		corner(card, 16)
		stroke(card, unlocked and (m.Hazard == "Water" and TH.cyan or TH.orange) or TH.gray, 2)
		text(card, { Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 40), Font = FONT_TITLE, TextSize = 32, TextColor3 = TH.yellow, Text = m.Name })
		text(card, { Position = UDim2.fromOffset(16, 60), Size = UDim2.new(1, -32, 0, 60), Font = FONT_REG, TextSize = 18, TextColor3 = TH.muted, Text = m.Desc[lang] or m.Desc.en })
		local best = state.bestTimes and state.bestTimes[id]
		local info = string.format("%s: %d\n%s: $%d\n%s: $%d", L("robots"), m.RobotCount, L("reward"), m.RewardPerRobot, L("bonus"), m.CompletionBonus)
		if best then
			info = info .. string.format("\n%s: %.1fs", L("best"), best)
		end
		text(card, { Position = UDim2.fromOffset(16, 128), Size = UDim2.new(1, -32, 0, 120), TextSize = 21, TextColor3 = TH.text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = info })
		local b
		if unlocked then
			b = button(card, done and L("replay") or L("start"), TH.green, UDim2.new(1, -32, 0, 60), function()
				openPanel(nil)
				invoke("StartMission", id)
			end)
		else
			local prev = nil
			for _, other in ipairs(Config.MissionOrder) do
				if Config.Missions[other].Unlocks == id then
					prev = Config.Missions[other].Name
				end
			end
			b = button(card, L("locked"), TH.gray, UDim2.new(1, -32, 0, 60), nil)
			text(card, { Position = UDim2.new(0, 16, 1, -120), Size = UDim2.new(1, -32, 0, 40), TextSize = 17, TextColor3 = TH.muted, Text = L("unlock_req", prev or "?") })
		end
		b.Position = UDim2.new(0, 16, 1, -76)
	end
end

local function renderRanks()
	panelTitle.Text = L("ranks")
	clear(content)
	local header = text(content, { Size = UDim2.new(1, 0, 0, 30), TextSize = 18, TextColor3 = TH.cyan, Text = L("loading") })
	local list = make("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { Padding = UDim.new(0, 6) }, list)
	task.spawn(function()
		local ok, res = pcall(function()
			return Request:InvokeServer("GetLeaderboard")
		end)
		if openPanelName ~= "ranks" or not header.Parent then
			return
		end
		if not ok or type(res) ~= "table" or not res.ok then
			header.Text = L("server_board")
			return
		end
		header.Text = res.board.global and L("global_board") or L("server_board")
		header.TextColor3 = res.board.global and TH.cyan or TH.yellow
		if #res.board.entries == 0 then
			text(list, { Size = UDim2.new(1, 0, 0, 30), TextColor3 = TH.muted, Text = L("empty_board") })
		end
		for i, e in ipairs(res.board.entries) do
			if i > 10 then
				break
			end
			local r = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = (i % 2 == 0) and TH.card or TH.bg }, list)
			corner(r, 8)
			local medal = (i == 1 and TH.yellow) or (i == 2 and Color3.fromRGB(210, 215, 225)) or (i == 3 and TH.orange) or TH.text
			text(r, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 60, 1, 0), TextSize = 20, TextColor3 = medal, TextXAlignment = Enum.TextXAlignment.Left, Text = "#" .. i })
			text(r, { Position = UDim2.fromOffset(72, 0), Size = UDim2.new(1, -220, 1, 0), TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(e.name) })
			text(r, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0), Size = UDim2.new(0, 140, 1, 0), TextSize = 20, TextColor3 = TH.green, TextXAlignment = Enum.TextXAlignment.Right, Text = tostring(e.value) })
		end
	end)
end

openPanel = function(name)
	if name == nil or (state and state.run) then
		openPanelName = nil
		panel.Visible = false
		return
	end
	openPanelName = name
	panel.Visible = true
	if name == "garage" then
		renderGarage()
	elseif name == "missions" then
		renderMissions()
	elseif name == "ranks" then
		renderRanks()
	end
end

---------------------------------------------------------------- görev sonu penceresi
local summary = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 330),
	BackgroundColor3 = TH.panel, Visible = false, ZIndex = 5,
}, gui)
corner(summary, 18)
local summaryStroke = make("UIStroke", { Color = TH.green, Thickness = 3 }, summary)
-- Gotham: FredokaOne'da Türkçe büyük "İ" düzgün çizilmiyor
local summaryTitle = text(summary, { Position = UDim2.fromOffset(20, 20), Size = UDim2.new(1, -40, 0, 50), Font = Enum.Font.GothamBlack, TextSize = 36, ZIndex = 5, Text = "" })
local summaryBody = text(summary, { Position = UDim2.fromOffset(24, 84), Size = UDim2.new(1, -48, 0, 150), TextSize = 22, ZIndex = 5, Text = "" })
local okBtn = button(summary, L("ok"), TH.green, UDim2.fromOffset(200, 56), function()
	summary.Visible = false
end)
okBtn.AnchorPoint = Vector2.new(0.5, 1)
okBtn.Position = UDim2.new(0.5, 0, 1, -20)
okBtn.ZIndex = 5

Remotes:WaitForChild("MissionEnded").OnClientEvent:Connect(function(s)
	local titles = { complete = "end_complete", battery = "end_battery", returned = "end_returned", lost = "end_lost" }
	local good = s.reason == "complete"
	summaryTitle.Text = L(titles[s.reason] or "end_returned")
	summaryTitle.TextColor3 = good and TH.green or TH.yellow
	summaryStroke.Color = good and TH.green or TH.orange
	local lines = { L("end_earned", s.earned or 0) }
	if (s.bonus or 0) > 0 then
		table.insert(lines, L("end_bonus", s.bonus))
	end
	if s.unlocked then
		table.insert(lines, L("end_unlocked", s.unlocked))
	end
	if not good and (s.earned or 0) > 0 then
		table.insert(lines, L("end_keep"))
	end
	summaryBody.Text = table.concat(lines, "\n")
	summary.Visible = true
	summary.Size = UDim2.fromOffset(470, 300)
	TweenService:Create(summary, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(520, 330) }):Play()
end)

---------------------------------------------------------------- durum
local function applyState(s)
	local oldCash = state and state.cash
	state = s
	cashLabel.Text = "$ " .. tostring(s.cash)
	levelLabel.Text = L("level") .. " " .. tostring(s.level)
	rescuedLabel.Text = L("rescued") .. ": " .. tostring(s.totalRescued)
	if oldCash and s.cash > oldCash then
		cashLabel.TextSize = 28
		TweenService:Create(cashLabel, TweenInfo.new(0.3), { TextSize = 22 }):Play()
	end

	local inRun = s.run ~= nil
	menu.Visible = not inRun
	missionHud.Visible = inRun
	returnBtn.Visible = inRun
	if inRun then
		panel.Visible = false
		openPanelName = nil
		local m = Config.Missions[s.run.missionId]
		hudTitle.Text = m and m.Name or ""
		hudInfo.Text = string.format("%s %d/%d    %s %d/%d    %s $%d",
			L("rescued"), s.run.delivered, s.run.total,
			L("carrying"), s.run.carrying, s.run.capacity,
			L("earned"), s.run.earned)
	elseif openPanelName then
		openPanel(openPanelName)
	end

	if s.saveEnabled == false and not warnedSave then
		warnedSave = true
		toast(L("save_disabled"), TH.red)
	end
end

local lastRunId = nil
Remotes:WaitForChild("State").OnClientEvent:Connect(function(s)
	local wasRun = state and state.run
	applyState(s)
	if s.run and not wasRun then
		hint.Text = L("mission_hint")
		hint.Visible = true
		lastRunId = (lastRunId or 0) + 1
		local myId = lastRunId
		task.delay(9, function()
			if lastRunId == myId then
				hint.Visible = false
			end
		end)
	elseif not s.run then
		hint.Visible = false
	end
end)

Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(key, args)
	args = type(args) == "table" and args or {}
	local color = TH.text
	if key == "delivered" or key == "pickup" then
		color = TH.green
	elseif key == "too_far" or key == "full" or key == "nothing_to_deliver" then
		color = TH.red
	end
	toast(L(key, unpack(args)), color)
end)

-- Batarya sayacı
RunService.RenderStepped:Connect(function()
	if not state or not state.run then
		return
	end
	local total = Config.GetStats(state.equipped).Duration
	if state.run.completed then
		hudTime.Text = "✓"
		barFill.Size = UDim2.fromScale(1, 1)
		barFill.BackgroundColor3 = TH.green
		return
	end
	local left = math.max(0, state.run.endTime - workspace:GetServerTimeNow())
	hudTime.Text = L("battery") .. " " .. math.ceil(left) .. "s"
	local f = math.clamp(left / total, 0, 1)
	barFill.Size = UDim2.fromScale(f, 1)
	if f < 0.2 then
		barFill.BackgroundColor3 = TH.red
	elseif f < 0.45 then
		barFill.BackgroundColor3 = TH.yellow
	else
		barFill.BackgroundColor3 = TH.green
	end
end)

---------------------------------------------------------------- karakter ve efektler
local function onCharacter(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	end
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end

-- SOS ışıkları yanıp söner
local function pulse(part)
	if part:IsA("BasePart") then
		TweenService:Create(part, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.75 }):Play()
	end
end
CollectionService:GetInstanceAddedSignal("SOSBeacon"):Connect(pulse)
for _, p in ipairs(CollectionService:GetTagged("SOSBeacon")) do
	pulse(p)
end

-- İlk durum (sunucu veriyi yüklerken birkaç kez dener)
task.spawn(function()
	for _ = 1, 30 do
		local ok, res = pcall(function()
			return Request:InvokeServer("GetState")
		end)
		if ok and type(res) == "table" and res.ok and res.state then
			if not state then
				applyState(res.state)
			end
			return
		end
		task.wait(1)
	end
end)

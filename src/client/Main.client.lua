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
-- FredokaOne Türkçe "ş", "ğ", "İ" çizemiyor; Türkçede Gotham Black kullanılır
local FONT_TITLE = (lang == "tr") and Enum.Font.GothamBlack or Enum.Font.FredokaOne

local state = nil
local openPanelName = nil
local selectedSlot = "Drive"
local selectedLevel = {} -- görev id -> seçilen seviye
local boostLeft = { power = 0, cash = 0 } -- state geldiği andaki kalan saniyeler
local boostRecv = os.clock()
local trainHudRef = nil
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
	return make("UIStroke", { Color = color, Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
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
	uiScale.Scale = math.min(vp.X / 820, math.clamp(s, minScale, 1.25))
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Üst şerit: para, seviye, kurtarılan
local topBar = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(780, 46),
	BackgroundTransparency = 1,
}, gui)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	Padding = UDim.new(0, 8),
}, topBar)

local function pill(color, width)
	local f = make("Frame", { Size = UDim2.fromOffset(width, 46), BackgroundColor3 = TH.panel, BackgroundTransparency = 0.08 }, topBar)
	corner(f, 23)
	stroke(f, color, 2)
	local lbl = text(f, { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), TextSize = 22, TextColor3 = color, Text = "", TextWrapped = false })
	lbl.TextScaled = true
	make("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 9 }, lbl)
	make("UIScale", { Scale = 1 }, f)
	return lbl
end
local function abbr(n)
	n = tonumber(n) or 0
	local a = math.abs(n)
	local out
	if a >= 1e12 then
		out = string.format("%.1fT", n / 1e12)
	elseif a >= 1e9 then
		out = string.format("%.1fB", n / 1e9)
	elseif a >= 1e6 then
		out = string.format("%.1fM", n / 1e6)
	elseif a >= 1e4 then
		out = string.format("%.1fK", n / 1e3)
	else
		out = tostring(math.floor(n + 0.5))
	end
	out = string.gsub(out, "%.0(%a)$", "%1")
	return out
end
local cashLabel = pill(TH.green, 170)
local powerLabel = pill(TH.orange, 140)
local rebirthLabel = pill(Color3.fromRGB(190, 120, 255), 110)
local levelLabel = pill(TH.yellow, 130)
local rescuedLabel = pill(TH.cyan, 150)

-- x2 takviye rozetleri (üst şeridin altında)
local badges = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56), Size = UDim2.fromOffset(400, 22), BackgroundTransparency = 1,
}, gui)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8),
}, badges)
local function badge(color)
	local f = make("Frame", { Size = UDim2.fromOffset(150, 22), BackgroundColor3 = TH.panel, Visible = false }, badges)
	corner(f, 11)
	stroke(f, color, 2)
	return text(f, { Size = UDim2.fromScale(1, 1), TextSize = 15, TextColor3 = color, Text = "" })
end
local powerBadge = badge(TH.orange)
local cashBadge = badge(TH.green)

-- Sol menü
local menu = make("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.52, -12), -- Kısa ekranlarda alt hedef kartına yer bırakır.
	Size = UDim2.fromOffset(190, 346),
	BackgroundTransparency = 1,
}, gui)
menu.Name = "Menu"
make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, menu)

local openPanel -- ileri bildirim
button(menu, L("garage"), TH.orange, UDim2.fromOffset(190, 56), function()
	openPanel("garage")
end).LayoutOrder = 1
button(menu, L("robot"), TH.green, UDim2.fromOffset(190, 56), function()
	openPanel("robot")
end).LayoutOrder = 2
button(menu, L("missions"), TH.cyan, UDim2.fromOffset(190, 56), function()
	openPanel("missions")
end).LayoutOrder = 3
-- Progress.client.lua buraya TANKLAR / ROBOTLARIM / REBIRTH / KOZMETİK / INDEX düğmelerini koyar
local dock = make("Frame", { Name = "ProgressDock", Size = UDim2.fromOffset(190, 148), BackgroundTransparency = 1, LayoutOrder = 10 }, menu)
make("UIGridLayout", { CellSize = UDim2.fromOffset(91, 44), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, dock)

-- Panel
local panel = make("Frame", {
	Name = "MainPanel",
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
	Position = UDim2.new(0.5, 0, 0, 84),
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
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 196), Size = UDim2.fromOffset(640, 50),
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
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 252), Size = UDim2.fromOffset(520, 300),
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

local function invoke(action, arg, arg2)
	task.spawn(function()
		local ok, res = pcall(function()
			return Request:InvokeServer(action, arg, arg2)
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

	local s = state.robot or Config.GetStats(state.equipped, state.stats)
	text(content, {
		Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 28), TextSize = 16, TextColor3 = TH.cyan,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = string.format("%s %.1f | %s %d | %s %d | %s %ds | %s %d° | %s %d%s",
			L("speed"), s.Speed, L("range"), s.Range, L("capacity"), s.Capacity, L("duration"), s.Duration,
			L("climb"), s.Climb, L("power"), s.Power, s.Floats and (" | " .. L("floats")) or ""),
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

local function renderRobot()
	panelTitle.Text = L("robot") .. "  -  " .. L("robot_level", state and state.robotLevel or 1)
	clear(content)
	if not state then
		return
	end
	text(content, {
		Size = UDim2.new(1, 0, 0, 26), TextSize = 18, TextColor3 = TH.cyan, Text = L("train_where"),
	})
	local list = make("Frame", { Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 0, 330), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { Padding = UDim.new(0, 5) }, list)
	for _, name in ipairs(Config.StatOrder) do
		local def = Config.Stats[name]
		local st = state.stats and state.stats[name] or { Level = 1, Xp = 0 }
		local maxed = st.Level >= def.Max
		local row = make("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = TH.card }, list)
		corner(row, 12)
		stroke(row, def.Color, 2)
		text(row, { Position = UDim2.fromOffset(14, 3), Size = UDim2.new(0.5, 0, 0, 24), Font = FONT_TITLE, TextSize = 20, TextColor3 = def.Color, TextXAlignment = Enum.TextXAlignment.Left,
			Text = L("stat_" .. name) .. "  " .. L("level") .. " " .. st.Level .. "/" .. def.Max })
		text(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 4), Size = UDim2.new(0.55, -14, 0, 22), Font = FONT_REG, TextSize = 14, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Right,
			Text = L("station_" .. name) .. "  •  " .. L("eff_" .. name) })
		local back = make("Frame", { Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -150, 0, 13), BackgroundColor3 = TH.bg }, row)
		corner(back, 6)
		local need = Config.XpToNext(st.Level)
		local fill = make("Frame", { Size = UDim2.fromScale(maxed and 1 or math.clamp(st.Xp / need, 0, 1), 1), BackgroundColor3 = def.Color }, back)
		corner(fill, 6)
		text(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 26), Size = UDim2.fromOffset(124, 22), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right,
			Text = maxed and L("maxed") or string.format("%d / %d", math.floor(st.Xp), need) })
	end
	text(content, {
		Position = UDim2.new(0, 0, 1, -48), Size = UDim2.new(1, 0, 0, 22), TextSize = 17, TextColor3 = TH.green,
		Text = L("p_base_income", string.format("%.1f", (state.major and state.major.income) or 0)),
	})
	text(content, {
		Position = UDim2.new(0, 0, 1, -24), Size = UDim2.new(1, 0, 0, 22), Font = FONT_REG, TextSize = 15, TextColor3 = TH.muted,
		Text = L("rate_tip"),
	})
end

local function renderMissions()
	panelTitle.Text = L("missions")
	clear(content)
	if not state then
		return
	end
	local robot = state.robot or Config.GetStats(state.equipped, state.stats)
	local row = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 18), HorizontalAlignment = Enum.HorizontalAlignment.Center }, row)
	for _, id in ipairs(Config.MissionOrder) do
		local m = Config.Missions[id]
		local maxLevel = (state.missionLevels and state.missionLevels[id]) or 0
		local unlocked = maxLevel >= 1
		local card = make("Frame", { Size = UDim2.fromOffset(360, 410), BackgroundColor3 = TH.card }, row)
		corner(card, 16)
		stroke(card, unlocked and (m.Hazard == "Water" and TH.cyan or TH.orange) or TH.gray, 2)
		text(card, { Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 36), Font = FONT_TITLE, TextSize = 30, TextColor3 = TH.yellow, Text = m.Name })
		text(card, { Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 40), Font = FONT_REG, TextSize = 16, TextColor3 = TH.muted, Text = m.Desc[lang] or m.Desc.en })
		if not unlocked then
			local prev = nil
			for _, other in ipairs(Config.MissionOrder) do
				if Config.Missions[other].Unlocks == id then
					prev = Config.Missions[other].Name
				end
			end
			local b = button(card, L("locked"), TH.gray, UDim2.new(1, -32, 0, 60), nil)
			b.Position = UDim2.new(0, 16, 1, -76)
			text(card, { Position = UDim2.new(0, 16, 1, -120), Size = UDim2.new(1, -32, 0, 40), TextSize = 17, TextColor3 = TH.muted, Text = L("unlock_req", prev or "?") })
		else
			local lv = math.clamp(selectedLevel[id] or maxLevel, 1, maxLevel)
			selectedLevel[id] = lv
			local spec = Config.MissionSpec(id, lv)

			-- seviye seçici
			local prevB = button(card, "<", lv > 1 and TH.orange or TH.gray, UDim2.fromOffset(48, 44), function()
				if lv > 1 then
					selectedLevel[id] = lv - 1
					renderMissions()
				end
			end)
			prevB.Position = UDim2.fromOffset(16, 92)
			local nextB = button(card, ">", lv < maxLevel and TH.orange or TH.gray, UDim2.fromOffset(48, 44), function()
				if lv < maxLevel then
					selectedLevel[id] = lv + 1
					renderMissions()
				end
			end)
			nextB.AnchorPoint = Vector2.new(1, 0)
			nextB.Position = UDim2.new(1, -16, 0, 92)
			text(card, { Position = UDim2.fromOffset(70, 92), Size = UDim2.new(1, -140, 0, 44), Font = FONT_TITLE, TextSize = 30, TextColor3 = TH.text,
				Text = L("level") .. " " .. lv .. " / " .. maxLevel })

			local best = (lv == 1) and state.bestTimes and state.bestTimes[id]
			local info = string.format("%s: %d   %s: $%d\n%s: $%d", L("robots"), spec.robots, L("reward"), spec.reward, L("bonus"), spec.bonus)
			if best then
				info = info .. string.format("   %s: %.1fs", L("best"), best)
			end
			text(card, { Position = UDim2.fromOffset(16, 146), Size = UDim2.new(1, -32, 0, 56), TextSize = 19, TextColor3 = TH.text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = info })

			-- gereksinimler: robot bunları karşılıyor mu
			local reqs = {}
			local allOk = true
			local function req(label, ok)
				table.insert(reqs, { label, ok })
				allOk = allOk and ok
			end
			if spec.slope then
				req(L("need_climb", spec.slope) .. "  (" .. robot.Climb .. "°)", robot.Climb >= spec.slope)
			end
			if spec.power then
				req(L("need_power_req", spec.power) .. "  (" .. robot.Power .. ")", robot.Power >= spec.power)
			end
			if spec.floats then
				req(L("need_floats"), robot.Floats == true)
			end
			-- önerilenler: kapı değil ama yetmezse görev çok zorlaşır
			local function rec(label, ok)
				table.insert(reqs, { label, ok, true })
			end
			rec(L("rec_battery", spec.recBattery) .. "  (" .. robot.Duration .. ")", robot.Duration >= spec.recBattery)
			rec(L("rec_capacity", spec.recCapacity) .. "  (" .. robot.Capacity .. ")", robot.Capacity >= spec.recCapacity)
			text(card, { Position = UDim2.fromOffset(16, 206), Size = UDim2.new(1, -32, 0, 24), TextSize = 17, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = L("requirements") .. ":" })
			for i, r in ipairs(reqs) do
				local color = r[2] and TH.green or (r[3] and TH.yellow or TH.red)
				local mark = r[2] and "✓ " or (r[3] and "! " or "X ")
				local suffix = (r[3] and not r[2]) and ("  (" .. L("recommended") .. ")") or ""
				text(card, { Position = UDim2.fromOffset(16, 204 + i * 22), Size = UDim2.new(1, -32, 0, 22), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = color, Text = mark .. r[1] .. suffix })
			end

			local b = button(card, (allOk and L("start") or L("not_ready")) .. "  " .. L("level") .. " " .. lv, allOk and TH.green or TH.orange, UDim2.new(1, -32, 0, 60), function()
				openPanel(nil)
				invoke("StartMission", id, lv)
			end)
			b.Position = UDim2.new(0, 16, 1, -76)
		end
	end
end

openPanel = function(name)
	if name == nil or (state and state.run) then
		openPanelName = nil
		panel.Visible = false
		return
	end
	openPanelName = name
	panel.Visible = true
	gui:SetAttribute("ProgressClose", os.clock())
	if trainHudRef then
		trainHudRef.Visible = false
	end
	if name == "garage" then
		renderGarage()
	elseif name == "missions" then
		renderMissions()
	elseif name == "robot" then
		renderRobot()
	end
end

---------------------------------------------------------------- görev sonu penceresi
local summary = make("Frame", {
	Name = "Summary",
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
	if s.cashMult and s.cashMult > 1.001 then
		local why = {}
		local mi = s.multInfo or {}
		if mi.event then
			table.insert(why, L("why_event"))
		end
		if (mi.warm or 0) > 0 then
			table.insert(why, L("why_warm"))
		end
		if (mi.combo or 0) > 0 then
			table.insert(why, L("why_combo", mi.combo))
		end
		table.insert(lines, L("end_mult", s.cashMult, table.concat(why, ", ")))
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

---------------------------------------------------------------- Sağ sütun: ÖDÜLLER ve GİRİŞ düğmelerini Progress.client.lua doldurur
local rewardCol = make("Frame", {
	Name = "RewardCol",
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.38, 0), Size = UDim2.fromOffset(200, 122),
	BackgroundTransparency = 1,
}, gui)
make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, rewardCol)

local trainHud = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(460, 92),
	BackgroundColor3 = TH.panel, BackgroundTransparency = 0.05, Visible = false,
}, gui)
corner(trainHud, 16)
trainHudRef = trainHud
local trainStroke = stroke(trainHud, TH.orange, 3)
local trainTitle = text(trainHud, { Position = UDim2.fromOffset(16, 6), Size = UDim2.new(1, -190, 0, 30), Font = FONT_TITLE, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
local trainRate = text(trainHud, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 8), Size = UDim2.fromOffset(160, 26), TextSize = 18, TextColor3 = TH.green, TextXAlignment = Enum.TextXAlignment.Right, Text = "" })
local trainBack = make("Frame", { Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 24), BackgroundColor3 = TH.bg }, trainHud)
corner(trainBack, 12)
local trainFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = TH.orange }, trainBack)
corner(trainFill, 12)
local trainText = text(trainBack, { Size = UDim2.fromScale(1, 1), TextSize = 16, ZIndex = 2, Text = "" })

Remotes:WaitForChild("Training").OnClientEvent:Connect(function(info)
	if type(info) ~= "table" then
		trainHud.Visible = false
		return
	end
	local def = Config.Stats[info.stat]
	local color = def and def.Color or TH.orange
	trainHud.Visible = not panel.Visible
	trainStroke.Color = color
	trainFill.BackgroundColor3 = color
	trainTitle.TextColor3 = color
	trainTitle.Text = L("stat_" .. info.stat) .. "  " .. L("level") .. " " .. info.level
	local maxed = info.level >= info.max
	trainRate.Text = maxed and L("maxed") or L("rate", info.rate)
	local f = maxed and 1 or math.clamp(info.xp / info.need, 0, 1)
	TweenService:Create(trainFill, TweenInfo.new(0.9, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(f, 1) }):Play()
	trainText.Text = maxed and L("maxed") or string.format("%d / %d XP", math.floor(info.xp), info.need)
	if openPanelName == "robot" and state and state.stats and state.stats[info.stat] then
		state.stats[info.stat].Xp = info.xp
		state.stats[info.stat].Level = info.level
	end
end)

---------------------------------------------------------------- durum
local function applyState(s)
	local oldCash = state and state.cash
	state = s
	cashLabel.Text = "$ " .. abbr(s.cash)
	levelLabel.Text = L("robot_level", s.robotLevel or 1)
	local mj = s.major
	powerLabel.Text = "⚡ " .. abbr(mj and mj.power or 0)
	rebirthLabel.Text = "♻ " .. tostring(mj and mj.rebirths or 0)
	boostLeft.power = mj and mj.boosts and mj.boosts.power or 0
	boostLeft.cash = mj and mj.boosts and mj.boosts.cash or 0
	boostRecv = os.clock()
	rescuedLabel.Text = L("rescued") .. ": " .. tostring(s.totalRescued)
	if oldCash and s.cash > oldCash then
		local ps = cashLabel.Parent:FindFirstChildOfClass("UIScale")
		if ps then
			ps.Scale = 1.12
			TweenService:Create(ps, TweenInfo.new(0.3), { Scale = 1 }):Play()
		end
	end

	local inRun = s.run ~= nil
	menu.Visible = not inRun
	missionHud.Visible = inRun
	returnBtn.Visible = inRun
	rewardCol.Visible = not inRun
	if inRun then
		trainHud.Visible = false
	end
	if inRun then
		panel.Visible = false
		openPanelName = nil
		local m = Config.Missions[s.run.missionId]
		hudTitle.Text = (m and m.Name or "") .. "  " .. L("level") .. " " .. tostring(s.run.level or 1)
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
		summary.Visible = false
		task.delay(0.8, function()
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local cam = workspace.CurrentCamera
			if hrp and cam then
				cam.CFrame = CFrame.lookAt((hrp.CFrame * CFrame.new(0, 10, 24)).Position, hrp.Position + Vector3.new(0, 3, 0))
			end
		end)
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
	if string.sub(tostring(key), 1, 2) == "x_" then
		return -- Progress.client.lua işler
	end
	local color = TH.text
	if key == "level_up" then
		args = { L("stat_" .. tostring(args[1])), args[2] }
		color = TH.yellow
	elseif key == "delivered" or key == "pickup" or key == "worker_pay" or key == "debris_cleared" then
		color = TH.green
	elseif key == "too_far" or key == "full" or key == "nothing_to_deliver" or key == "need_power" or key == "blocked" then
		color = TH.red
	end
	toast(L(key, unpack(args)), color)
end)

-- x2 takviye rozetleri: kalan süre her yarım saniyede güncellenir
task.spawn(function()
	while true do
		local el = os.clock() - boostRecv
		local pl = boostLeft.power - el
		local cl = boostLeft.cash - el
		powerBadge.Parent.Visible = pl > 0
		cashBadge.Parent.Visible = cl > 0
		if pl > 0 then
			powerBadge.Text = string.format("⚡ x2  %d:%02d", math.floor(pl / 60), math.floor(pl % 60))
		end
		if cl > 0 then
			cashBadge.Text = string.format("💰 x2  %d:%02d", math.floor(cl / 60), math.floor(cl % 60))
		end
		task.wait(0.5)
	end
end)

-- Batarya sayacı
RunService.RenderStepped:Connect(function()
	if not state or not state.run then
		return
	end
	local total = state.run.duration or Config.GetStats(state.equipped, state.stats).Duration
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

---------------------------------------------------------------- Kullanım (Handling): araç gibi sürüş
-- Robot anında dönmez: en çok TurnRate derece/sn döner, hızı Accel saniyede tam değere çıkar.
-- Geri tuşu robotu çevirmez, yarım hızla geri gider. Değerler sunucunun yazdığı özniteliklerden gelir.
local driveFactor = 0
-- Girdi doğrudan PlayerModule'den okunur. Humanoid.MoveDirection okunmaz: bizim Move çağrımızı
-- geri yansıttığı için robot hiç dönmezdi.
local controls = nil
task.spawn(function()
	local ok, pm = pcall(function()
		return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
	end)
	if ok and pm then
		controls = pm:GetControls()
	end
end)
local function wantedDirection()
	local cam = workspace.CurrentCamera
	if not controls or not cam then
		return Vector3.zero
	end
	local mv = controls:GetMoveVector() -- x: sağ, z: geri (kameraya göre)
	if mv.Magnitude < 0.05 then
		return Vector3.zero
	end
	local look = cam.CFrame.LookVector
	local fwd = Vector3.new(look.X, 0, look.Z)
	if fwd.Magnitude < 0.01 then
		fwd = Vector3.new(0, 0, -1)
	end
	fwd = fwd.Unit
	local right = Vector3.new(-fwd.Z, 0, fwd.X)
	-- v2.0: geri (S) yalnız geri vitestir; ileri ve yan girdiler kameranın yatay yönüne göre hedeftir.
	-- Kameranın yukarı/aşağı açısı yön hesabına girmez (yalnız yatay bileşen).
	if mv.Z > 0.5 and math.abs(mv.X) < 0.5 then
		return Vector3.zero, true
	end
	local d = right * mv.X - fwd * math.min(mv.Z, 0)
	if d.Magnitude < 0.05 then
		d = fwd
	end
	return d.Unit, false
end
RunService:BindToRenderStep("RobotDrive", Enum.RenderPriority.Character.Value + 1, function(dt)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 or hrp.Anchored then
		return
	end
	local base = char:GetAttribute("BaseSpeed")
	local turn = char:GetAttribute("TurnRate")
	local accel = char:GetAttribute("Accel")
	if not base or not turn or not accel then
		return
	end
	hum.AutoRotate = false
	local want, reverse = wantedDirection()
	local look = hrp.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		return
	end
	flatLook = flatLook.Unit
	local moving = reverse or want.Magnitude > 0.1
	local dir = Vector3.zero
	if moving then
		if reverse then
			-- geri vites: dönmeden yarım hızla geri
			dir = -flatLook * 0.5
		else
			-- v2.0 (PDF 11): W ile tank kameranın baktığı yöne gider; kamera dönünce tank da döner.
			-- Dönüş hızlı ve yumuşak: üstel yaklaşma + Handling'e bağlı en düşük açısal hız.
			local w = Vector3.new(want.X, 0, want.Z).Unit
			local dot = flatLook:Dot(w)
			local cross = flatLook:Cross(w).Y
			local angle = math.acos(math.clamp(dot, -1, 1))
			local fast = math.rad(math.max(turn * 3, 360)) * dt
			local smooth = angle * (1 - math.exp(-14 * dt))
			local step = math.min(angle, math.max(fast, smooth))
			local sign = (cross >= 0) and -1 or 1
			-- yalnız Y ekseninde döndür (konum korunur, titreme olmaz)
			hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, -sign * step, 0) * (hrp.CFrame - hrp.Position)
			local newLook = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z).Unit
			dir = newLook * math.max(0.55, newLook:Dot(w))
		end
		driveFactor = math.min(1, driveFactor + dt / accel)
	else
		driveFactor = math.max(0, driveFactor - dt / 0.35)
	end
	hum.WalkSpeed = base * math.max(0.05, driveFactor)
	if moving then
		hum:Move(dir, false)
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

-- Eğitim istasyonu animasyonları (yalnız görsel)
local function animateTag(tag, fn)
	CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
	for _, p in ipairs(CollectionService:GetTagged(tag)) do
		fn(p)
	end
end
local belts = {}
animateTag("Treadmill", function(part)
	local tex = part:FindFirstChildOfClass("Texture")
	if tex then
		table.insert(belts, tex)
	end
end)
RunService.Heartbeat:Connect(function(dt)
	for _, tex in ipairs(belts) do
		tex.OffsetStudsV = (tex.OffsetStudsV + dt * 14) % 4
	end
end)
animateTag("LocLabel", function(bb)
	local label = bb:FindFirstChild("Label")
	local key = bb:GetAttribute("Key")
	if label and key then
		local arg = bb:GetAttribute("Arg")
		label.Text = (arg ~= nil) and L(key, arg) or L(key)
	end
end)
-- E tuşu yazıları oyuncunun dilinde
game:GetService("ProximityPromptService").PromptShown:Connect(function(prompt)
	local a = prompt:GetAttribute("ActionKey")
	if a then
		prompt.ActionText = L(a)
	end
	local o = prompt:GetAttribute("ObjectKey")
	if o then
		local arg = prompt:GetAttribute("ObjectArg")
		prompt.ObjectText = (arg ~= nil) and L(o, arg) or L(o)
	end
end)
animateTag("Spin", function(part)
	local base = part.CFrame
	local t0 = os.clock()
	RunService.Heartbeat:Connect(function()
		if part.Parent then
			part.CFrame = CFrame.new(base.Position) * CFrame.Angles(0, (os.clock() - t0) * 1.5, 0) * (base - base.Position)
		end
	end)
end)
animateTag("Claw", function(part)
	TweenService:Create(part, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = part.CFrame - Vector3.new(0, 6, 0) }):Play()
end)
animateTag("PressHead", function(part)
	TweenService:Create(part, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In, -1, true, 0.3), { CFrame = part.CFrame - Vector3.new(0, 5.5, 0) }):Play()
end)
animateTag("Piston", function(part)
	TweenService:Create(part, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = part.CFrame + Vector3.new(0, 0.8, 0) }):Play()
end)
animateTag("Pulse", function(part)
	TweenService:Create(part, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.6, Size = part.Size * 1.25 }):Play()
end)

-- Extras betiği kendi panelini açınca bizimki kapanır
gui:GetAttributeChangedSignal("CloseMain"):Connect(function()
	openPanel(nil)
end)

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

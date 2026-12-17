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
	card = Color3.fromRGB(37, 61, 96),
	orange = Color3.fromRGB(255, 146, 38),
	yellow = Color3.fromRGB(255, 204, 52),
	cyan = Color3.fromRGB(70, 224, 246),
	green = Color3.fromRGB(70, 210, 120),
	red = Color3.fromRGB(235, 70, 70),
	gray = Color3.fromRGB(90, 98, 120),
	text = Color3.fromRGB(245, 247, 255),
	muted = Color3.fromRGB(189, 210, 236),
}
local FONT = Enum.Font.GothamBold
local FONT_REG = Enum.Font.Gotham
-- FredokaOne Türkçe "ş", "ğ", "İ" çizemiyor; Türkçede Gotham Black kullanılır
local FONT_TITLE = (lang == "tr") and Enum.Font.GothamBlack or Enum.Font.FredokaOne

local state = nil
local openPanelName = nil
local selectedSlot = "Drive"
local cashBoostLeft = 0 -- State geldiği andaki kalan saniyeler
local boostRecv = os.clock()
local warnedSave = false

---------------------------------------------------------------- yardımcılar
local stylePanel = require(script.Parent:WaitForChild("OrbitPanel"))
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if class == "Frame" or class == "TextButton" then stylePanel(inst,TH) end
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

local Hud = require(script.Parent:WaitForChild("RescueHud"))
local stats = make("Frame", {
	Name = "Stats", AnchorPoint = Vector2.new(0, 1), Size = UDim2.fromOffset(316, 98),
	BackgroundColor3 = TH.bg, BackgroundTransparency = 0.1,
}, gui)
corner(stats, 16)
stroke(stats, TH.card, 2)
local function stat(name, color, x, y, width, height, fontSize)
	local f = make("Frame", {
		Name = name, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(width, height),
		BackgroundTransparency = 1,
	}, stats)
	local lbl = text(f, {
		Size = UDim2.fromScale(1, 1), Font = FONT_TITLE, TextColor3 = color,
		TextScaled = true, Text = "", TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left,
	})
	make("UITextSizeConstraint", { MaxTextSize = fontSize, MinTextSize = 9 }, lbl)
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
local cashLabel = stat("Cash", TH.green, 12, 4, 152, 46, 34)
make("UIScale", { Scale = 1 }, cashLabel.Parent)
local rescuedLabel = stat("Rescued", TH.cyan, 172, 6, 134, 42, 19)
local powerLabel = stat("Power", TH.orange, 12, 54, 102, 34, 21)
local rebirthLabel = stat("Rebirth", Color3.fromRGB(204, 157, 255), 118, 54, 74, 34, 20)
local levelLabel = stat("Level", TH.yellow, 196, 54, 110, 34, 18)
make("Frame", { Size = UDim2.fromOffset(292, 2), Position = UDim2.fromOffset(12, 50), BackgroundColor3 = TH.card, BorderSizePixel = 0 }, stats)
local badges = make("Frame", {
	Position = UDim2.fromOffset(0, -28), Size = UDim2.fromOffset(316, 22), BackgroundTransparency = 1,
}, stats)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
}, badges)
local function badge(color)
	local f = make("Frame", { Size = UDim2.fromOffset(150, 22), BackgroundColor3 = TH.panel, Visible = false }, badges)
	corner(f, 11)
	stroke(f, color, 2)
	return text(f, { Size = UDim2.fromScale(1, 1), TextSize = 15, TextColor3 = color, Text = "" })
end
local cashBadge = badge(TH.green)

-- Hızlı erişim ve katlanır menü
local menu = make("Frame", {
	Name = "Menu", AnchorPoint = Vector2.new(0, 0.5), BackgroundTransparency = 1,
}, gui)
local quick = make("Frame", { Name = "Quick", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, menu)
local openPanel
local function shortcut(name, color, slot)
	local b = button(quick, L(name), color, UDim2.fromOffset(102, 91), function()
		openPanel(name)
	end)
	Hud.tile(b, name, slot)
end
shortcut("garage", TH.orange, 1)
shortcut("robot", TH.green, 2)
Hud.mount(gui, menu, quick, stats, uiScale)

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
	Position = UDim2.fromOffset(70, 12),
	Size = UDim2.new(1, -200, 0, 44),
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
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.fromOffset(520, 104),
	BackgroundColor3 = TH.panel,
	BackgroundTransparency = 0.08,
	Visible = false,
}, gui)
local missionScale = make("UIScale", {Scale = 0.84}, missionHud)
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

local signal = text(missionHud, {
	Name = "Signal", Position = UDim2.fromOffset(0,94), Size = UDim2.new(1,0,0,27),
	TextSize = 18, TextColor3 = TH.cyan, Text = "",
})
local function updateSignal()
	local run = state and state.run
	signal.Visible = run ~= nil and run.missionId == "rubble_run" and not run.completed
	missionHud.Size = UDim2.fromOffset(520,signal.Visible and 128 or 104)
	if not signal.Visible then return end
	local strength = player:GetAttribute("MarsSignal")
	if strength == nil then
		signal.Text = ""
	elseif strength == 0 then
		signal.Text = L("signal_home")
	else
		signal.Text = L("signal_" .. strength)
	end
	signal.TextColor3 = (strength == 3 or strength == 0) and TH.green or TH.cyan
end
player:GetAttributeChangedSignal("MarsSignal"):Connect(updateSignal)

local returnBtn = button(gui, L("return_garage"), TH.red, UDim2.fromOffset(162, 46), function()
	task.spawn(function()
		Request:InvokeServer("ReturnToGarage")
	end)
end)
-- sağ ortada: Roblox oyuncu listesi (sağ üst) ve mobil joystick (sol alt) ile çakışmaz
returnBtn.AnchorPoint = Vector2.new(1, 0.5)
returnBtn.Position = UDim2.new(1, -16, 0.5, 0)
returnBtn.TextColor3 = TH.text
returnBtn.TextSize = 16
local function fitReturn()
	returnBtn.Size = UDim2.fromOffset(162, math.max(46, 40 / uiScale.Scale))
end
uiScale:GetPropertyChangedSignal("Scale"):Connect(fitReturn)
fitReturn()
returnBtn.Visible = false

-- Bildirimler
local toast = require(script.Parent:WaitForChild("RescueNotice"))
local quietGuideToasts

local function showResult(res)
	if type(res) ~= "table" or not res.msg then
		return
	end
	if res.ok and res.msg == "boarded" and quietGuideToasts and quietGuideToasts() then return end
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
			Text = L("eff_" .. name) })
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

openPanel = function(name)
	if name == nil or (state and state.run) then
		openPanelName = nil
		panel.Visible = false
		return
	end
	openPanelName = name
	panel.Visible = true
	gui:SetAttribute("ProgressClose", os.clock())
	if name == "garage" then
		renderGarage()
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

---------------------------------------------------------------- durum
local lighting = game:GetService("Lighting")
local air = lighting:FindFirstChildOfClass("Atmosphere")
local homeTime = lighting.ClockTime
local homeOutdoor = lighting.OutdoorAmbient
local homeFog = {lighting.FogColor, lighting.FogStart, lighting.FogEnd}
local homeAir = air and {air.Color, air.Decay, air.Haze, air.Density}
local tint = make("ColorCorrectionEffect", {
	Name = "MarsDust", Enabled = false, TintColor = Color3.fromRGB(255, 232, 211),
	Contrast = 0.035, Saturation = 0.08,
}, lighting)
local function marsSky(enabled,ares)
	if tint.Enabled == enabled then return end
	tint.Enabled = enabled
	lighting.ClockTime = enabled and (ares and 15.6 or 16.9) or homeTime
	lighting.OutdoorAmbient = enabled and Color3.fromRGB(174,137,122) or homeOutdoor
	-- Ares'te parçacık yerine mesafeyle artan hafif toz. Atmosphere sisi geçersiz kılar.
	lighting.FogColor = ares and Color3.fromRGB(225,139,94) or homeFog[1]
	lighting.FogStart = ares and 80 or homeFog[2]
	lighting.FogEnd = ares and 1350 or homeFog[3]
	if air and homeAir then
		if ares then
			air.Parent = nil
			return
		end
		air.Parent = lighting
		air.Color = enabled and Color3.fromRGB(255, 192, 141) or homeAir[1]
		air.Decay = enabled and Color3.fromRGB(201, 106, 67) or homeAir[2]
		air.Haze = enabled and 3.1 or homeAir[3]
		air.Density = enabled and 0.39 or homeAir[4]
	end
end

-- Boş izler dahil tüm yüzey ayrıntıları araç yaklaşınca belirir.
local function watchSurface(arena)
	if arena.Name ~= "Arena_" .. player.UserId .. "_rubble_run" then return end
	local surface = arena:WaitForChild("Surface",5)
	if not surface then return end
	local fades = {}
	while arena.Parent do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local reduced = lighting:GetAttribute("ReducedFX")
			for _,patch in ipairs(surface:GetChildren()) do
				if patch.PrimaryPart then
					local distance = (patch.PrimaryPart.Position-root.Position).Magnitude
					local fade = math.clamp((distance-22)/26,0,1)
					-- Aynı eşik her izde geçerli. Düşük ayarda ara saydamlık çizme.
					if reduced then fade = distance >= 35 and 1 or 0 end
					if fades[patch] ~= fade then
						fades[patch] = fade
						for _,part in ipairs(patch:GetChildren()) do
							part.LocalTransparencyModifier = fade
						end
					end
				end
			end
		end
		task.wait(0.15)
	end
end
workspace.ChildAdded:Connect(watchSurface)
for _,child in ipairs(workspace:GetChildren()) do
	if child:IsA("Folder") then task.spawn(watchSurface,child) end
end

quietGuideToasts = require(script.Parent:WaitForChild("FirstRescueGuide")).mount(gui, lang, TH, function()
	local extras = gui.Parent:FindFirstChild("RescueExtras")
	local progress = gui.Parent:FindFirstChild("RescueProgress")
	local extrasPanel = extras and extras:FindFirstChild("ExtrasPanel")
	local progressPanel = progress and progress:FindFirstChild("ProgressPanel")
	local covered = panel.Visible or summary.Visible or (extrasPanel and extrasPanel.Visible)
		or (progressPanel and progressPanel.Visible)
	local drawer = menu:FindFirstChild("Drawer")
	local rewards = gui:FindFirstChild("RewardCol")
	local top = 10
	if missionHud.Visible then
		top = 10 + missionHud.Size.Y.Offset * missionScale.Scale
	elseif rewards and rewards.Visible and rewards.AnchorPoint.Y == 0 then
		top = (10 + rewards.AbsoluteSize.Y) / math.max(uiScale.Scale, 0.01)
	end
	return state, covered or (menu.Visible and drawer and drawer.Visible), top
end)

local function applyState(s)
	local oldCash = state and state.cash
	state = s
	cashLabel.Text = "$ " .. abbr(s.cash)
	levelLabel.Text = L("robot_level", s.robotLevel or 1)
	local mj = s.major
	powerLabel.Text = "⚡ " .. abbr(mj and mj.power or 0)
	rebirthLabel.Text = "♻ " .. tostring(mj and mj.rebirths or 0)
	cashBoostLeft = mj and mj.boosts and mj.boosts.cash or 0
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
	marsSky(inRun, inRun and s.run.missionId == "rubble_run")
	menu:SetAttribute("InRun", inRun or s.boarded == true)
	missionHud.Visible = inRun
	updateSignal()
	returnBtn.Visible = inRun or s.boarded == true
	returnBtn.Text = L("return_garage")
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

Remotes:WaitForChild("State").OnClientEvent:Connect(function(s)
	local wasRun = state and state.run
	applyState(s)
	if s.run and not wasRun then
		summary.Visible = false
		task.delay(0.8, function()
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local cam = workspace.CurrentCamera
			if hrp and cam and state and state.run then
				cam.CFrame = CFrame.lookAt((hrp.CFrame * CFrame.new(0, 7, 12)).Position, hrp.Position + Vector3.new(0, 3, 0))
			end
		end)


	end
end)

Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(key, args)
	args = type(args) == "table" and args or {}
	if key == "mission_started" then return end
	if string.sub(tostring(key), 1, 2) == "x_" then
		return -- Progress.client.lua işler
	end
	local color = TH.text
	if key == "pickup" then
		local bot = Config.Bots[args[1]]
		local name = bot and bot.Name
		args = { type(name) == "table" and (name[lang] or name.en) or tostring(name), tostring(args[2]) }
		color = TH.yellow
	elseif key == "level_up" then
		args = { L("stat_" .. tostring(args[1])), args[2] }
		color = TH.yellow
	elseif key == "delivered" or key == "worker_pay" or key == "debris_cleared" then
		color = TH.green
	elseif key == "too_far" or key == "full" or key == "nothing_to_deliver" or key == "need_power" or key == "blocked" then
		color = TH.red
	end
	toast(L(key, unpack(args)), color)
end)

-- x2 Gold takviyesinin kalan süresi her yarım saniyede güncellenir.
task.spawn(function()
	while true do
		local el = os.clock() - boostRecv
		local cl = cashBoostLeft - el
		cashBadge.Parent.Visible = cl > 0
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
	if not char:GetAttribute("Driving") then
		driveFactor = 0
		hum.AutoRotate = true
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
		local function refreshMode()
			local driving = char:GetAttribute("Driving") == true
			local inZone = char:GetAttribute("InMoveZone") == true
			local settings = Config.MoveZones
			local canJump = not (driving or (inZone and settings.DisableJump))
			-- Humanoid durum izinleri sunucu ve istemci arasında kendiliğinden eşitlenmez.
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, canJump)
			if not canJump then hum.Jump = false end
			if not driving then
				hum.WalkSpeed = inZone and settings.WalkSpeed or settings.NormalWalkSpeed
				hum.AutoRotate = true
			end
		end
		char:GetAttributeChangedSignal("Driving"):Connect(refreshMode)
		char:GetAttributeChangedSignal("InMoveZone"):Connect(refreshMode)
		refreshMode()
	end
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then
	task.spawn(onCharacter, player.Character)
end

-- SOS ışıkları yanıp söner
local pulses = {}
local function stopPulse(part)
	if pulses[part] then
		pulses[part]:Cancel()
		pulses[part] = nil
		part.Transparency = 0
	end
end
local function pulse(part)
	if not part:IsA("BasePart") then return end
	stopPulse(part)
	if lighting:GetAttribute("ReducedFX") then return end
	local tween = TweenService:Create(part, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.75 })
	pulses[part] = tween
	tween:Play()
end
local function refreshPulses()
	for _,part in ipairs(CollectionService:GetTagged("SOSBeacon")) do pulse(part) end
end
CollectionService:GetInstanceAddedSignal("SOSBeacon"):Connect(pulse)
CollectionService:GetInstanceRemovedSignal("SOSBeacon"):Connect(stopPulse)
lighting:GetAttributeChangedSignal("ReducedFX"):Connect(refreshPulses)
refreshPulses()

-- Dünya etiketleri ve çevre efektleri
local function animateTag(tag, fn)
	CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
	for _, p in ipairs(CollectionService:GetTagged(tag)) do
		fn(p)
	end
end
-- İstem yalnızca araç sahibinin cihazında oluşur. Sunucu ayrıca arsayı ve mesafeyi denetler.
animateTag("ParkedVehicle", function(chassis)
	if chassis:GetAttribute("OwnerId") ~= player.UserId or chassis:FindFirstChild("BoardVehicle") then return end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "BoardVehicle"
	prompt.ActionText = L("board_vehicle")
	prompt.ObjectText = player.DisplayName
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		invoke("BoardVehicle", chassis)
	end)
	prompt.Parent = chassis
end)
animateTag("LocLabel", function(bb)
	local label = bb:WaitForChild("Label", 5)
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

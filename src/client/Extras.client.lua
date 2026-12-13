-- Extras (v0.3): seviye ödül kartı, KOLEKSİYON / GÜNLÜK / MAĞAZA panelleri, dron pet'ler, rehber yol izi.
-- Main.client.lua'dan bağımsız çalışır; durumu aynı State olayından okur.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local LocalizationService = game:GetService("LocalizationService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Strings = require(Shared:WaitForChild("Strings"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Request = Remotes:WaitForChild("Request")

local lang = "en"
pcall(function()
	if string.sub(string.lower(LocalizationService.RobloxLocaleId or ""), 1, 2) == "tr" then
		lang = "tr"
	end
end)
local function L(key, ...)
	return Strings.Get(lang, key, ...)
end
local function N(t) -- {en=, tr=} adı
	return type(t) == "table" and (t[lang] or t.en) or tostring(t)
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
	purple = Color3.fromRGB(170, 120, 255),
	gray = Color3.fromRGB(90, 98, 120),
	text = Color3.fromRGB(245, 247, 255),
	muted = Color3.fromRGB(165, 175, 205),
}
local FONT = Enum.Font.GothamBold
local FONT_REG = Enum.Font.Gotham
-- FredokaOne Türkçe "ş", "ğ", "İ" çizemiyor; Türkçede Gotham Black kullanılır
local FONT_TITLE = (lang == "tr") and Enum.Font.GothamBlack or Enum.Font.FredokaOne

local state = nil
local openName = nil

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
local function stroke(inst, color, th)
	return make("UIStroke", { Color = color, Thickness = th or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
end
local function text(parent, props)
	local base = { BackgroundTransparency = 1, Font = FONT, TextColor3 = TH.text, TextSize = 20, TextWrapped = true }
	for k, v in pairs(props) do
		base[k] = v
	end
	return make("TextLabel", base, parent)
end
local function button(parent, label, color, size, onClick)
	local b = make("TextButton", { Size = size, BackgroundColor3 = color, AutoButtonColor = false, Font = FONT, Text = label, TextSize = 18, TextColor3 = TH.bg }, parent)
	corner(b, 10)
	local sc = make("UIScale", { Scale = 1 }, b)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.08), { Scale = 0.94 }):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	b.MouseLeave:Connect(function()
		sc.Scale = 1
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

local toastFn -- arayüz kurulunca atanır
local function invoke(action, arg)
	task.spawn(function()
		local ok, res = pcall(function()
			return Request:InvokeServer(action, arg)
		end)
		if ok and type(res) == "table" and res.msg and toastFn then
			local args = type(res.args) == "table" and res.args or {}
			toastFn(L(res.msg, unpack(args)), res.ok)
		end
	end)
end

---------------------------------------------------------------- sesler
-- Yalnız Roblox istemcisinin kendi içinde gelen sesler (rbxasset://sounds/...), dışarıdan asset ID yok.
local SoundService = game:GetService("SoundService")
local SND = {
	click = "rbxasset://sounds/volume_slider.ogg",
	thud = "rbxasset://sounds/action_jump_land.mp3",
	boom = "rbxasset://sounds/impact_explosion_03.mp3",
	splash = "rbxasset://sounds/impact_water.mp3",
}
local function play(id, volume, speed)
	local snd = Instance.new("Sound")
	snd.SoundId = SND[id]
	snd.Volume = volume or 0.5
	snd.PlaybackSpeed = speed or 1
	snd.Parent = SoundService
	snd:Play()
	snd.Ended:Connect(function()
		snd:Destroy()
	end)
	task.delay(5, function()
		if snd.Parent then
			snd:Destroy()
		end
	end)
end
-- küçük "ding ding ding": aynı tık sesi artan perdeyle
local function chime(notes, volume)
	task.spawn(function()
		for _, sp in ipairs(notes) do
			play("click", volume or 0.6, sp)
			task.wait(0.09)
		end
	end)
end
local CHIME_SMALL = { 1.5, 2 }
local CHIME_BIG = { 1, 1.26, 1.5, 2 }

-- bütün arayüz düğmelerine tık sesi
local function hookButton(b)
	if b:IsA("GuiButton") and not b:GetAttribute("Sfx") then
		b:SetAttribute("Sfx", true)
		b.Activated:Connect(function()
			play("click", 0.35, 1.2)
		end)
	end
end
local pg = player:WaitForChild("PlayerGui")
for _, d in ipairs(pg:GetDescendants()) do
	hookButton(d)
end
pg.DescendantAdded:Connect(hookButton)

game:GetService("ProximityPromptService").PromptShown:Connect(function(prompt)
	local model = prompt.Parent and prompt.Parent.Parent
	local rarity = model and model:GetAttribute("RescueRarity")
	local def = rarity and Config.Rarities[rarity]
	if def and def.Order >= 5 then
		chime(CHIME_BIG, 0.45)
	elseif def and def.Order >= 3 then
		chime(CHIME_SMALL, 0.45)
	end
end)

local function rarityChime(rarity, volume)
	local def = Config.Rarities[rarity]
	chime((def and def.Order >= 5) and CHIME_BIG or CHIME_SMALL, volume)
end
local SOUND_FOR = {
	x_bot = function(args)
		rarityChime(args and args[2], 0.5)
	end,
	x_rare = function()
		chime(CHIME_BIG, 0.8)
	end,
	x_crate = function(args)
		local def = Config.Rarities[args and args[3]]
		chime((def and def.Order >= 4) and CHIME_BIG or CHIME_SMALL, 0.7)
	end,
	pickup = function()
		play("thud", 0.7, 1.3)
	end,
	delivered = function()
		chime(CHIME_SMALL)
	end,
	debris_cleared = function()
		play("boom", 0.25, 1.1)
	end,
	level_up = function()
		chime(CHIME_BIG)
	end,
	quest_done = function()
		chime(CHIME_BIG, 0.5)
	end,
	purchase_ok = function()
		chime(CHIME_BIG)
	end,
	event_start = function()
		chime({ 2, 1.5, 2, 1.5 }, 0.7)
	end,
	starter_step = function()
		chime(CHIME_SMALL, 0.5)
	end,
	worker_pay = function()
		play("click", 0.3, 1.8)
	end,
	blocked = function()
		play("thud", 0.5, 0.6)
	end,
	need_power = function()
		play("thud", 0.5, 0.6)
	end,
	full = function()
		play("thud", 0.5, 0.6)
	end,
	too_far = function()
		play("thud", 0.4, 0.7)
	end,
}
Remotes:WaitForChild("Notify").OnClientEvent:Connect(function(key, args)
	local fn = SOUND_FOR[key]
	if fn then
		fn(type(args) == "table" and args or nil)
	end
end)

-- suya girince şapırtı
task.spawn(function()
	local wasWater = false
	while true do
		task.wait(0.25)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local inWater = hum ~= nil and hum.FloorMaterial == Enum.Material.Water
		if inWater and not wasWater then
			play("splash", 0.5, 1)
		end
		wasWater = inWater
	end
end)

---------------------------------------------------------------- arayüz iskeleti
local gui = make("ScreenGui", { Name = "RescueExtras", ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2 }, player:WaitForChild("PlayerGui"))
local uiScale = make("UIScale", {}, gui)
local function updateScale()
	local cam = workspace.CurrentCamera
	if cam then
		local v = cam.ViewportSize
		uiScale.Scale = math.min(v.X / 820, math.clamp(math.min(v.X / 1280, v.Y / 720), 0.55, 1.2))
	end
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Sağda, hediye/günlük ödül sütununun altında
local menu = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0.38, 80), Size = UDim2.fromOffset(200, 170), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { Padding = UDim.new(0, 8) }, menu)

local panel = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53), Size = UDim2.fromOffset(800, 500), BackgroundColor3 = TH.panel, Visible = false }, gui)
corner(panel, 18)
local panelStroke = stroke(panel, TH.purple, 3)
local panelTitle = text(panel, { Position = UDim2.fromOffset(24, 12), Size = UDim2.new(1, -110, 0, 44), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 32, TextColor3 = TH.yellow, Text = "" })
local content = make("Frame", { Position = UDim2.fromOffset(20, 68), Size = UDim2.new(1, -40, 1, -84), BackgroundTransparency = 1 }, panel)

-- kısa bildirim (bu panellerin istek sonuçları)
local toastLabel = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 180), Size = UDim2.fromOffset(480, 46), BackgroundColor3 = TH.panel, Font = FONT, TextSize = 20, TextColor3 = TH.text, Visible = false, ZIndex = 30 }, gui)
corner(toastLabel, 12)
local toastStroke = stroke(toastLabel, TH.yellow, 2)
local toastId = 0
toastFn = function(msg, good)
	toastId = toastId + 1
	local my = toastId
	toastLabel.Text = msg
	toastLabel.TextColor3 = good and TH.green or TH.red
	toastStroke.Color = good and TH.green or TH.red
	toastLabel.Visible = true
	task.delay(2.4, function()
		if toastId == my then
			toastLabel.Visible = false
		end
	end)
end

local renderers = {}
local updateTutorialRef -- aşağıda atanır
local function openPanel(name)
	openName = name
	task.defer(function()
		if updateTutorialRef and state then
			updateTutorialRef(state)
		end
	end)
	if not name or not state then
		panel.Visible = false
		return
	end
	clear(content)
	panel.Visible = true
	local main = player.PlayerGui:FindFirstChild("RescueRobotUI")
	if main then
		main:SetAttribute("CloseMain", os.clock())
	end
	local prog = player.PlayerGui:FindFirstChild("RescueProgress")
	if prog then
		prog:SetAttribute("CloseProgress", os.clock())
	end
	renderers[name]()
end
gui:GetAttributeChangedSignal("CloseExtras"):Connect(function()
	if panel.Visible then
		openPanel(nil)
	end
end)
local closeBtn = button(panel, "X", TH.red, UDim2.fromOffset(52, 52), function()
	openPanel(nil)
end)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -14, 0, 10)
closeBtn.TextColor3 = TH.text

-- Aynı düğmeye ikinci tıklama paneli kapatır.
-- (Eski hali `x and nil or y` idi; bu her zaman y döndüğü için panel hiç kapanmıyordu.
-- luau-analyze MisleadingAndOr uyarısıyla bulundu, 12 Aralık.)
local function togglePanel(name)
	if openName == name then
		openPanel(nil)
	else
		openPanel(name)
	end
end

local dailyBtn = button(menu, L("m_daily"), TH.yellow, UDim2.fromOffset(200, 48), function()
	togglePanel("daily")
end)
local dailyDot = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = TH.red, Visible = false }, dailyBtn)
corner(dailyDot, 9)
button(menu, L("m_collection"), TH.purple, UDim2.fromOffset(200, 48), function()
	togglePanel("collection")
end)
local shopBtn = button(menu, L("m_shop"), TH.green, UDim2.fromOffset(200, 48), function()
	togglePanel("shop")
end)

---------------------------------------------------------------- GÜNLÜK
renderers.daily = function()
	panelTitle.Text = L("m_daily")
	panelStroke.Color = TH.yellow
	local r = state.rewards
	local q = r and r.quests
	if not q then
		return
	end
	text(content, { Size = UDim2.new(1, 0, 0, 26), Font = FONT_REG, TextSize = 17, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = L("daily_tip") })
	for i, item in ipairs(q.list) do
		local def = Config.Quests[item.id]
		local done = item.progress >= item.goal
		local row = make("Frame", { Position = UDim2.fromOffset(0, 34 + (i - 1) * 78), Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = TH.card }, content)
		corner(row, 12)
		stroke(row, done and TH.green or TH.gray, 2)
		text(row, { Position = UDim2.fromOffset(16, 6), Size = UDim2.new(0.7, 0, 0, 28), Font = FONT_TITLE, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left, Text = (done and "✓ " or "") .. N(def.Text) })
		text(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 8), Size = UDim2.fromOffset(160, 24), TextSize = 18, TextColor3 = TH.green, TextXAlignment = Enum.TextXAlignment.Right, Text = "+$" .. item.reward })
		local back = make("Frame", { Position = UDim2.fromOffset(16, 42), Size = UDim2.new(1, -32, 0, 16), BackgroundColor3 = TH.bg }, row)
		corner(back, 8)
		local shown = item.progress
		if item.id == "train" then
			shown = math.floor(item.progress / 60)
		end
		local goal = item.id == "train" and math.floor(item.goal / 60) or item.goal
		local fill = make("Frame", { Size = UDim2.fromScale(math.clamp(item.progress / item.goal, 0, 1), 1), BackgroundColor3 = done and TH.green or TH.yellow }, back)
		corner(fill, 8)
		text(back, { Size = UDim2.fromScale(1, 1), TextSize = 13, ZIndex = 2, Text = shown .. " / " .. goal })
	end
	-- sandık
	local chest = make("Frame", { Position = UDim2.new(0, 0, 1, -110), Size = UDim2.new(1, 0, 0, 100), BackgroundColor3 = TH.bg }, content)
	corner(chest, 14)
	stroke(chest, TH.yellow, 2)
	text(chest, { Position = UDim2.fromOffset(20, 10), Size = UDim2.new(1, -260, 0, 34), Font = FONT_TITLE, TextSize = 26, TextColor3 = TH.yellow, TextXAlignment = Enum.TextXAlignment.Left, Text = "🎁 " .. L("chest_title") })
	text(chest, { Position = UDim2.fromOffset(20, 48), Size = UDim2.new(1, -260, 0, 44), Font = FONT_REG, TextSize = 16, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = L("chest_tip", q.done) })
	local label, color = L("chest_open"), TH.yellow
	if q.chest then
		label, color = L("chest_claimed"), TH.gray
	elseif q.done < 3 then
		label, color = q.done .. "/3", TH.gray
	end
	local b = button(chest, label, color, UDim2.fromOffset(200, 60), function()
		invoke("ClaimChest")
	end)
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -20, 0.5, 0)
end

---------------------------------------------------------------- KOLEKSİYON
local collTab = "Claw"
renderers.collection = function()
	panelTitle.Text = L("m_collection") .. "   ★ " .. (state.rewards and state.rewards.totalStars or 0)
	panelStroke.Color = TH.purple
	local r = state.rewards
	if not r then
		return
	end
	local rareN = 0
	local mj = state.major
	if mj and mj.bots then
		for bid, cnt in pairs(mj.bots) do
			local bdef = Config.Bots[bid]
			if bdef and cnt > 0 and Config.Rarities[bdef.Rarity].Order >= Config.Rarities.rare.Order then
				rareN = rareN + cnt
			end
		end
	end
	panelTitle.Text = panelTitle.Text .. " · " .. L("rare_count", rareN)
	local tabs = make("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, tabs)
	for _, t in ipairs({ "Claw", "Pets", "PetSkin" }) do
		button(tabs, L("tab_" .. t), collTab == t and TH.purple or TH.gray, UDim2.fromOffset(150, 40), function()
			collTab = t
			openPanel("collection")
		end)
	end
	local grid = make("ScrollingFrame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54), BackgroundTransparency = 1, ScrollBarThickness = 6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0 }, content)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(176, 160), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)

	if collTab == "Pets" then
		for _, id in ipairs(Config.PetOrder) do
			local pet = Config.Pets[id]
			local owned = r.pets.owned[id] == true
			local on = table.find(r.pets.equipped, id) ~= nil
			local card = make("Frame", { LayoutOrder = pet.Order, BackgroundColor3 = TH.card }, grid)
			corner(card, 12)
			stroke(card, on and TH.green or (owned and TH.cyan or TH.gray), on and 3 or 2)
			text(card, { Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, 26), Font = FONT_TITLE, TextSize = 19, Text = "🛸 " .. N(pet.Name) })
			text(card, { Position = UDim2.fromOffset(8, 34), Size = UDim2.new(1, -16, 0, 60), Font = FONT_REG, TextSize = 14, TextColor3 = TH.muted, Text = N(pet.Desc) })
			local label, color, fn
			if owned then
				label = on and L("unequip") or L("equip")
				color = on and TH.gray or TH.green
				fn = function()
					invoke("TogglePet", id)
				end
			elseif pet.Price > 0 then
				label, color = "$" .. pet.Price, TH.yellow
				fn = function()
					invoke("BuyPet", id)
				end
			else
				label, color = L("pet_milestone_lock"), TH.gray
			end
			local b = button(card, label, color, UDim2.new(1, -16, 0, 40), fn)
			b.Position = UDim2.new(0, 8, 1, -48)
			b.TextSize = 15
		end
		text(content, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 10), Size = UDim2.fromOffset(160, 24), Font = FONT_REG, TextSize = 15, TextColor3 = TH.muted, TextXAlignment = Enum.TextXAlignment.Right,
			Text = L("pet_slots", #r.pets.equipped, r.pets.slots) })
		return
	end

	local list = {}
	for id, c in pairs(Config.Cosmetics) do
		if c.Kind == collTab then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		return Config.Cosmetics[a].Order < Config.Cosmetics[b].Order
	end)
	for _, id in ipairs(list) do
		local c = Config.Cosmetics[id]
		local owned = r.cosmetics.Owned[id] == true
		local on = r.cosmetics[collTab] == id
		local card = make("Frame", { LayoutOrder = c.Order, BackgroundColor3 = TH.card }, grid)
		corner(card, 12)
		stroke(card, on and TH.green or (owned and TH.cyan or TH.gray), on and 3 or 2)
		local sw = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(60, 42), BackgroundColor3 = c.Color, BackgroundTransparency = owned and 0 or 0.6 }, card)
		corner(sw, 10)
		text(card, { Position = UDim2.fromOffset(6, 56), Size = UDim2.new(1, -12, 0, 24), TextSize = 16, Text = N(c.Name) })
		text(card, { Position = UDim2.fromOffset(6, 80), Size = UDim2.new(1, -12, 0, 22), Font = FONT_REG, TextSize = 13, TextColor3 = TH.muted, Text = owned and "" or L("src_" .. c.Source) })
		local label, color, fn
		if on then
			label, color = L("equipped"), TH.gray
		elseif owned then
			label, color = L("equip"), TH.green
			fn = function()
				invoke("EquipCosmetic", id)
			end
		else
			label, color = "🔒", TH.gray
		end
		local b = button(card, label, color, UDim2.new(1, -16, 0, 40), fn)
		b.Position = UDim2.new(0, 8, 1, -48)
		b.TextSize = 15
	end
end

---------------------------------------------------------------- MAĞAZA (Robux)
renderers.shop = function()
	panelTitle.Text = L("m_shop")
	panelStroke.Color = TH.green
	local cat = state.catalog or { passes = {}, products = {} }
	local grid = make("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 6, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0 }, content)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(240, 150), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	if #cat.passes + #cat.products == 0 then
		text(content, { Size = UDim2.fromScale(1, 1), TextSize = 20, TextColor3 = TH.muted, Text = L("shop_empty") })
		return
	end
	for _, key in ipairs(cat.passes) do
		local p = Config.GamePasses[key]
		local owned = state.passes and state.passes[key]
		local card = make("Frame", { LayoutOrder = p.Order, BackgroundColor3 = TH.card }, grid)
		corner(card, 12)
		stroke(card, owned and TH.green or TH.yellow, 2)
		text(card, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 28), Font = FONT_TITLE, TextSize = 21, Text = "⭐ " .. N(p.Name) })
		text(card, { Position = UDim2.fromOffset(10, 36), Size = UDim2.new(1, -20, 0, 54), Font = FONT_REG, TextSize = 14, TextColor3 = TH.muted, Text = N(p.Desc) })
		local b = button(card, owned and L("owned") or L("buy_robux"), owned and TH.gray or TH.green, UDim2.new(1, -20, 0, 40), (not owned) and function()
			if not state or state.saveEnabled ~= true then return end
			MarketplaceService:PromptGamePassPurchase(player, p.Id)
		end or nil)
		b.Position = UDim2.new(0, 10, 1, -48)
	end
	for _, key in ipairs(cat.products) do
		local p = Config.Products[key]
		local hidden = (p.Kind == "battery" and not state.run) or (p.Kind == "cosmetic" and state.rewards and state.rewards.cosmetics.Owned[p.Cosmetic])
		if not hidden then
			local card = make("Frame", { LayoutOrder = 10 + p.Order, BackgroundColor3 = TH.card }, grid)
			corner(card, 12)
			stroke(card, TH.cyan, 2)
			text(card, { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 60), Font = FONT_TITLE, TextSize = 22, Text = N(p.Name) })
			local b = button(card, L("buy_robux"), TH.cyan, UDim2.new(1, -20, 0, 40), function()
				if not state or state.saveEnabled ~= true then return end
				MarketplaceService:PromptProductPurchase(player, p.Id)
			end)
			b.Position = UDim2.new(0, 10, 1, -48)
		end
	end
	if state.rewards and state.rewards.boostLeft > 0 then
		text(content, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 24), TextSize = 17, TextColor3 = TH.green,
			Text = L("boost_left", math.ceil(state.rewards.boostLeft / 60)) })
	end
end

---------------------------------------------------------------- görevde batarya doldurma (yalnız ürün ID'si girildiyse)
local batteryBtn = button(gui, L("battery_refill"), TH.yellow, UDim2.fromOffset(240, 52), function()
	local p = Config.Products.battery
	if p and p.Id ~= 0 then
		if not state or state.saveEnabled ~= true then return end
		MarketplaceService:PromptProductPurchase(player, p.Id)
	end
end)
batteryBtn.AnchorPoint = Vector2.new(1, 0)
batteryBtn.Position = UDim2.new(1, -16, 0.38, 60)
batteryBtn.Visible = false
task.spawn(function()
	while true do
		task.wait(0.5)
		local show = false
		if state and state.run and not state.run.completed and state.catalog and table.find(state.catalog.products, "battery") then
			local left = state.run.endTime - workspace:GetServerTimeNow()
			show = left > 0 and left < 25
		end
		batteryBtn.Visible = show
	end
end)

---------------------------------------------------------------- seviye / sandık kutlama kartı
local queue = {}
local showing = false
local card = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromOffset(520, 340), BackgroundColor3 = TH.panel, Visible = false, ZIndex = 20 }, gui)
corner(card, 20)
stroke(card, TH.yellow, 4)
local cardTitle = text(card, { Position = UDim2.fromOffset(20, 18), Size = UDim2.new(1, -40, 0, 54), Font = Enum.Font.GothamBlack, TextSize = 40, TextColor3 = TH.yellow, ZIndex = 20, Text = "" })
local cardSub = text(card, { Position = UDim2.fromOffset(20, 72), Size = UDim2.new(1, -40, 0, 30), TextSize = 22, TextColor3 = TH.cyan, ZIndex = 20, Text = "" })
local cardBody = text(card, { Position = UDim2.fromOffset(30, 110), Size = UDim2.new(1, -60, 0, 140), TextSize = 22, ZIndex = 20, Text = "" })
local cardOk = button(card, L("great"), TH.yellow, UDim2.fromOffset(220, 56), nil)
cardOk.AnchorPoint = Vector2.new(0.5, 1)
cardOk.Position = UDim2.new(0.5, 0, 1, -20)
cardOk.ZIndex = 20

local function gainedLine(g)
	if g.kind == "cash" then
		return "💰 +$" .. g.amount
	elseif g.kind == "cosmetic" then
		return "🎨 " .. N(Config.Cosmetics[g.id].Name)
	elseif g.kind == "pet" then
		return "🛸 " .. N(Config.Pets[g.id].Name)
	elseif g.kind == "title" then
		return "🏅 " .. N(Config.Titles[g.id])
	elseif g.kind == "petslot" then
		return "➕ " .. L("pet_slot_gained")
	end
	return ""
end

local function showNext()
	if showing or #queue == 0 or (state and state.run) then
		return
	end
	showing = true
	local item = table.remove(queue, 1)
	if item.starterDone then
		cardTitle.Text = L("starter_done_title")
		cardSub.Text = L("starter_done_sub")
	elseif item.chest then
		cardTitle.Text = "🎁 " .. L("chest_title")
		cardSub.Text = ""
	elseif item.stars then
		cardTitle.Text = "★ " .. item.stars
		cardSub.Text = L("stars_unlock")
	else
		cardTitle.Text = L("robot_level_up")
		cardSub.Text = L("level") .. " " .. item.level
	end
	local lines = {}
	for _, g in ipairs(item.gained) do
		table.insert(lines, gainedLine(g))
	end
	if item.starterDone then
		table.insert(lines, "")
		table.insert(lines, L("come_back"))
	end
	cardBody.Text = table.concat(lines, "\n")
	card.Visible = true
	card.Size = UDim2.fromOffset(300, 200)
	TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(520, 340) }):Play()
end
cardOk.Activated:Connect(function()
	card.Visible = false
	showing = false
	showNext()
end)

Remotes:WaitForChild("Milestone").OnClientEvent:Connect(function(list)
	chime(CHIME_BIG, 0.7)
	for _, item in ipairs(list) do
		-- ara seviyelerde yalnız para varsa kart yerine sessiz geç (seri seviye atlamada kart yağmasın)
		local big = item.chest or item.stars or item.starterDone or Config.Milestones[item.level] ~= nil
		if big then
			table.insert(queue, item)
		end
	end
	showNext()
end)

---------------------------------------------------------------- yıldızlar: görev sonu penceresine ek
Remotes:WaitForChild("MissionEnded").OnClientEvent:Connect(function(s)
	if s.reason == "complete" then
		chime(CHIME_BIG, 0.7)
	end
	if type(s.stars) ~= "table" then
		return
	end
	local strip = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 175), Size = UDim2.fromOffset(520, 96), BackgroundColor3 = TH.panel, ZIndex = 6 }, gui)
	corner(strip, 14)
	stroke(strip, TH.yellow, 2)
	local labels = { L("star_finish"), L("star_time", s.stars.par), L("star_" .. tostring(s.stars.special)) }
	for i = 1, 3 do
		local got = s.stars.earned[i]
		local col = make("Frame", { Position = UDim2.new((i - 1) / 3, 0, 0, 0), Size = UDim2.new(1 / 3, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 6 }, strip)
		local star = text(col, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 44), TextSize = 1, Font = Enum.Font.GothamBlack, ZIndex = 6, Text = "★", TextColor3 = got and TH.yellow or TH.gray })
		text(col, { Position = UDim2.fromOffset(4, 50), Size = UDim2.new(1, -8, 0, 40), Font = FONT_REG, TextSize = 13, TextColor3 = got and TH.text or TH.muted, ZIndex = 6, Text = labels[i] })
		task.delay(0.3 * i, function()
			TweenService:Create(star, TweenInfo.new(0.35, Enum.EasingStyle.Back), { TextSize = 42 }):Play()
		end)
	end
	if (s.stars.cash or 0) > 0 then
		text(strip, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 4), Size = UDim2.fromOffset(150, 20), TextSize = 15, TextColor3 = TH.green, ZIndex = 7, TextXAlignment = Enum.TextXAlignment.Right, Text = "+$" .. s.stars.cash })
	end
	task.delay(9, function()
		strip:Destroy()
	end)
end)

---------------------------------------------------------------- dron pet'ler + rehber yol
local petFolder = make("Folder", { Name = "MyPets" }, workspace)
local drones = {} -- [id] = model
local trailFolder = make("Folder", { Name = "GuideTrail" }, workspace)

local function skinColor()
	local id = player:GetAttribute("PetSkin")
	local c = Config.Cosmetics[id] or Config.Cosmetics.petskin_default
	return c.Color, c.Material or Enum.Material.SmoothPlastic
end

local PET_ACCENT = { scout = TH.cyan, spark = TH.yellow, magnet = TH.red }
local function buildDrone(id)
	local m = make("Model", { Name = id }, petFolder)
	local color, mat = skinColor()
	local body = make("Part", { Name = "Body", Shape = Enum.PartType.Ball, Size = Vector3.new(1.3, 1.3, 1.3), Color = color, Material = mat, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false }, m)
	make("Part", { Name = "Eye", Size = Vector3.new(0.8, 0.4, 0.2), Color = PET_ACCENT[id] or TH.cyan, Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false }, m)
	make("Part", { Name = "Rotor", Size = Vector3.new(2.6, 0.1, 0.4), Color = TH.gray, Anchored = true, CanCollide = false, CanQuery = false }, m)
	m.PrimaryPart = body
	return m
end

local function syncDrones()
	local wanted = {}
	for id in string.gmatch(player:GetAttribute("Pets") or "", "[^,]+") do
		if Config.Pets[id] then
			wanted[id] = true
			if not drones[id] then
				drones[id] = buildDrone(id)
			end
		end
	end
	for id, m in pairs(drones) do
		if not wanted[id] then
			m:Destroy()
			drones[id] = nil
		end
	end
	local color, mat = skinColor()
	for _, m in pairs(drones) do
		m.Body.Color = color
		m.Body.Material = mat
	end
end
player:GetAttributeChangedSignal("Pets"):Connect(syncDrones)
player:GetAttributeChangedSignal("PetSkin"):Connect(syncDrones)
syncDrones()

local guideTarget = nil
local guidePoints = {}
local lastPath = 0

local function hasGuide()
	for id in pairs(drones) do
		if Config.Pets[id].Guide then
			return true
		end
	end
	return false
end

local function findTarget(hrp)
	local best, bestD = nil, math.huge
	local carrying = state and state.run and state.run.carrying or 0
	local capacity = state and state.run and state.run.capacity or 1
	local wantSafe = carrying > 0 and carrying >= capacity
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") then
			local ok = false
			if wantSafe then
				ok = d:GetAttribute("SafeOwner") == player.UserId
			else
				ok = d:GetAttribute("SOSOwner") == player.UserId
			end
			if ok then
				local dist = (d.Position - hrp.Position).Magnitude
				if dist < bestD then
					best, bestD = d, dist
				end
			end
		end
	end
	-- hiç SOS kalmadıysa ve elde robot varsa güvenli bölge
	if not best and carrying > 0 then
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("SafeOwner") == player.UserId then
				return d
			end
		end
	end
	return best
end

local function drawTrail(points)
	trailFolder:ClearAllChildren()
	for i, p in ipairs(points) do
		if i > 1 and i % 2 == 0 then
			local dot = make("Part", { Shape = Enum.PartType.Ball, Size = Vector3.new(0.7, 0.7, 0.7), Position = p + Vector3.new(0, 0.6, 0), Color = TH.cyan, Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false, Transparency = 0.15 }, trailFolder)
			dot:SetAttribute("Idx", i)
		end
	end
end

-- Çaylak zincirinde "eğitim" adımı: yol izi en yakın eğitim istasyonuna (dron gerekmez)
local STATION_X = { -75, -45, -15, 15, 45, 75 }
local stationMarker = make("Part", { Name = "TrainGuideMarker", Size = Vector3.new(1, 1, 1), Transparency = 1, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }, workspace)
local function trainGuideWanted()
	local r = state and state.retention
	return r ~= nil and r.starter ~= nil and r.starter.id == "train" and state.run == nil
end
local function computePath(hrp)
	if trainGuideWanted() then
		local best, bestD = nil, math.huge
		for _, x in ipairs(STATION_X) do
			local p = Vector3.new(x, 1, 42)
			local d = (p - hrp.Position).Magnitude
			if d < bestD then
				best, bestD = p, d
			end
		end
		stationMarker.Position = best
		if bestD < 8 then
			guideTarget = nil
			trailFolder:ClearAllChildren()
			return
		end
		guideTarget = stationMarker
	else
		guideTarget = findTarget(hrp)
	end
	if not guideTarget then
		guidePoints = {}
		trailFolder:ClearAllChildren()
		return
	end
	local path = PathfindingService:CreatePath({ AgentRadius = 3.5, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 3 })
	local ok = pcall(function()
		path:ComputeAsync(hrp.Position, guideTarget.Position)
	end)
	local pts = {}
	if ok and path.Status == Enum.PathStatus.Success then
		for _, w in ipairs(path:GetWaypoints()) do
			table.insert(pts, w.Position)
		end
	else
		-- yol bulunamazsa düz çizgi (ör. tırmanma açısı yetmeyen tepe)
		local a, b = hrp.Position, guideTarget.Position
		local n = math.max(2, math.floor((b - a).Magnitude / 4))
		for i = 0, n do
			table.insert(pts, a:Lerp(b, i / n) - Vector3.new(0, 2, 0))
		end
	end
	guidePoints = pts
	drawTrail(pts)
end

local t0 = os.clock()
RunService.RenderStepped:Connect(function(dt)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local i = 0
	local now = os.clock() - t0
	for _, m in pairs(drones) do
		i = i + 1
		local side = (i % 2 == 1) and -1 or 1
		local goal = hrp.CFrame * CFrame.new(side * (3 + i), 5 + math.sin(now * 2 + i) * 0.4, -1.5)
		local cur = m.PrimaryPart.CFrame
		local pos = cur.Position:Lerp(goal.Position, math.clamp(dt * 5, 0, 1))
		-- rehber dron hedefe baksın
		local lookAt = (guideTarget and hasGuide() and Config.Pets[m.Name].Guide) and guideTarget.Position or (pos + hrp.CFrame.LookVector)
		local cf = CFrame.lookAt(pos, Vector3.new(lookAt.X, pos.Y, lookAt.Z))
		m.Body.CFrame = cf
		m.Eye.CFrame = cf * CFrame.new(0, 0.1, -0.75)
		m.Rotor.CFrame = cf * CFrame.new(0, 0.95, 0) * CFrame.Angles(0, now * 25, 0)
	end
	-- iz noktaları nabız gibi parlar, robot geçince söner
	for _, dot in ipairs(trailFolder:GetChildren()) do
		local d = (dot.Position - hrp.Position).Magnitude
		dot.Transparency = d < 5 and 1 or (0.2 + 0.3 * math.abs(math.sin(now * 3 - (dot:GetAttribute("Idx") or 0) * 0.3)))
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp and trainGuideWanted() then
			if os.clock() - lastPath > 2.5 then
				lastPath = os.clock()
				computePath(hrp)
			end
		elseif hrp and state and state.run and hasGuide() then
			if os.clock() - lastPath > 2.5 or not guideTarget or not guideTarget.Parent or (guideTarget:GetAttribute("SOSOwner") == nil and guideTarget:GetAttribute("SafeOwner") == nil) then
				lastPath = os.clock()
				computePath(hrp)
			end
		elseif #trailFolder:GetChildren() > 0 then
			trailFolder:ClearAllChildren()
			guideTarget = nil
		end
	end
end)

---------------------------------------------------------------- sıradaki hedef + ısınma / seri / acil çağrı
local tracker = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -16), Size = UDim2.fromOffset(340, 104), BackgroundColor3 = TH.panel, BackgroundTransparency = 0.08, Visible = false }, gui)
corner(tracker, 14)
local trackerStroke = stroke(tracker, TH.yellow, 2)
local trHead = text(tracker, { Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 20), TextSize = 14, TextColor3 = TH.yellow, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
local trText = text(tracker, { Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -90, 0, 40), TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "" })
local trReward = text(tracker, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 28), Size = UDim2.fromOffset(80, 22), TextSize = 16, TextColor3 = TH.green, TextXAlignment = Enum.TextXAlignment.Right, Text = "" })
local trBack = make("Frame", { Position = UDim2.new(0, 14, 1, -24), Size = UDim2.new(1, -28, 0, 12), BackgroundColor3 = TH.bg }, tracker)
corner(trBack, 6)
local trFill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = TH.yellow }, trBack)
corner(trFill, 6)

-- ısınma satırı (tracker'ın üstünde)
local boostLine = text(gui, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -124), Size = UDim2.fromOffset(340, 22), TextSize = 16, TextColor3 = TH.orange, TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.5, Text = "" })

-- acil çağrı / seri şeridi (üst orta, görev HUD'unun altında kalmasın diye garajda)
local alert = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 86), Size = UDim2.fromOffset(560, 46), BackgroundColor3 = TH.red, Visible = false }, gui)
corner(alert, 12)
local alertText = text(alert, { Size = UDim2.fromScale(1, 1), TextSize = 19, TextColor3 = TH.text, Text = "" })

local retRecv = 0 -- state.retention'ın geldiği an (geri sayımlar için)
local lastStarterIndex = nil
local function fmt(sec)
	sec = math.max(0, math.floor(sec))
	return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

local function goalLine()
	local r = state and state.retention
	if r and r.starter then
		local st = r.starter
		local def = Config.Starter[st.index]
		return L("starter_head", st.index, st.total), N(def.Text), "+$" .. st.cash .. (st.pet and " 🛸" or ""), st.progress / st.goal, st.progress .. "/" .. st.goal
	end
	-- zincir bittiyse: en yakın günlük görev, yoksa sıradaki robot seviyesi ödülü
	local wk = state and state.major and state.major.weekly
	if wk and wk.day and state.rewards and not state.rewards.cosmetics.Owned.paint_weekly then
		local day = wk.day
		local hint = wk.available and L("p_wk_goal_claim", day) or L("p_wk_goal_wait", day)
		return L("p_wk_streak_head"), hint, L("p_wk_goal_skin"), (wk.available and (day - 1) or day) / 7, nil
	end
	local q = state and state.rewards and state.rewards.quests
	if q then
		for _, item in ipairs(q.list) do
			if item.progress < item.goal then
				local def = Config.Quests[item.id]
				return L("m_daily"), N(def.Text), "+$" .. item.reward, item.progress / item.goal, nil
			end
		end
	end
	local lvl = state and state.robotLevel or 1
	for target = lvl + 1, lvl + 40 do
		if Config.Milestones[target] then
			return L("next_milestone"), L("reach_robot_level", target), "🎁", 0, nil
		end
	end
	return nil
end

local function refreshHud()
	if not state then
		return
	end
	local head, body, reward, frac = goalLine()
	local mainUi = pg:FindFirstChild("RescueRobotUI")
	local mainPanel = mainUi and mainUi:FindFirstChild("MainPanel")
	local summaryUi = mainUi and mainUi:FindFirstChild("Summary")
	tracker.Visible = head ~= nil and not card.Visible and not panel.Visible and not (mainPanel and mainPanel.Visible) and not (summaryUi and summaryUi.Visible)
	if head then
		trHead.Text = head
		trText.Text = body
		trReward.Text = reward
		trFill.Size = UDim2.fromScale(math.clamp(frac or 0, 0, 1), 1)
	end
	local r = state.retention
	if not r then
		boostLine.Text = ""
		alert.Visible = false
		return
	end
	local el = os.clock() - retRecv
	local parts = {}
	if state.run and state.run.cashMult and state.run.cashMult > 1.001 then
		table.insert(parts, L("cash_mult", state.run.cashMult))
	end
	if r.warmup > 0 then
		table.insert(parts, L("warmup", math.floor(r.warmup * 100 + 0.5)))
	end
	if r.nextWarmup and not state.run then
		if r.warmup > 0 then
			table.insert(parts, L("warmup_next", fmt(r.nextWarmup - el)))
		else
			table.insert(parts, L("warmup_soon", fmt(r.nextWarmup - el)))
		end
	end
	boostLine.Text = table.concat(parts, "   ")

	local eventLeft = r.eventLeft - el
	local comboLeft = r.comboLeft - el
	if not state.run and eventLeft > 0 then
		alert.Visible = true
		alert.BackgroundColor3 = TH.red
		alertText.Text = L("event_banner", fmt(eventLeft))
	elseif not state.run and comboLeft > 0 then
		alert.Visible = true
		alert.BackgroundColor3 = TH.purple
		alertText.Text = L("combo_banner", r.combo + 1, math.floor((r.combo + 1) * Config.ComboPer * 100 + 0.5), fmt(comboLeft))
	else
		alert.Visible = false
	end
end

task.spawn(function()
	while true do
		task.wait(0.25)
		refreshHud()
		if alert.Visible then
			alert.BackgroundTransparency = 0.1 + 0.15 * math.sin(os.clock() * 6)
		end
	end
end)

-- zincir adımı geçince tracker parlar
local function onRetention(s)
	retRecv = os.clock()
	local st = s.retention and s.retention.starter
	local idx = st and st.index or 999
	if lastStarterIndex and idx > lastStarterIndex then
		trackerStroke.Color = TH.green
		trackerStroke.Thickness = 5
		TweenService:Create(trackerStroke, TweenInfo.new(1.2), { Thickness = 2 }):Play()
		task.delay(1.2, function()
			trackerStroke.Color = TH.yellow
		end)
		chime(CHIME_SMALL, 0.6)
	end
	lastStarterIndex = idx
	refreshHud()
end

---------------------------------------------------------------- yeni oyuncu rehberi + unvan çevirisi
local tutBanner = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -132), Size = UDim2.fromOffset(640, 58), BackgroundColor3 = TH.panel, Visible = false }, gui)
corner(tutBanner, 14)
local tutStroke = stroke(tutBanner, TH.cyan, 3)
local tutText = text(tutBanner, { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), TextSize = 20, TextColor3 = TH.text, Text = "" })
local highlight = nil
local function setHighlight(label)
	if highlight then
		highlight:Destroy()
		highlight = nil
	end
	local main = pg:FindFirstChild("RescueRobotUI")
	if not label or not main then
		return
	end
	for _, d in ipairs(main:GetDescendants()) do
		if d:IsA("TextButton") and d.Text == label then
			highlight = make("UIStroke", { Color = TH.text, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, d)
			break
		end
	end
end
local tutTick = 0
task.spawn(function()
	while true do
		task.wait(0.05)
		tutTick = tutTick + 1
		if tutTick % 8 == 0 and state and updateTutorialRef then
			updateTutorialRef(state)
		end
		if highlight and highlight.Parent then
			highlight.Transparency = 0.5 + 0.5 * math.sin(os.clock() * 6)
		end
		if tutBanner.Visible then
			tutStroke.Transparency = 0.4 + 0.4 * math.sin(os.clock() * 4)
		end
	end
end)
local STEP_BUTTON = { start = "missions", complete = "missions", level2 = "missions", rescue = nil, buy = "garage" }
local function updateTutorial(s)
	-- yönlendirme artık sol alttaki hedef kartında; burada yalnız ilgili düğme yanıp söner
	tutBanner.Visible = false
	local st = s.retention and s.retention.starter
	local key = st and not s.run and STEP_BUTTON[st.id] or nil
	setHighlight(key and L(key) or nil)
end

local function translateTitle(d)
	if lang == "tr" and d:IsA("TextLabel") and d.Name == "Title" and d:GetAttribute("TitleTr") then
		d.Text = d:GetAttribute("TitleTr")
	end
end
for _, d in ipairs(workspace:GetDescendants()) do
	translateTitle(d)
end
workspace.DescendantAdded:Connect(translateTitle)

---------------------------------------------------------------- durum
local function applyState(s)
	state = s
	local inRun = s.run ~= nil
	menu.Visible = not inRun
	if inRun then
		panel.Visible = false
		openName = nil
	elseif openName then
		openPanel(openName)
	end
	local q = s.rewards and s.rewards.quests
	dailyDot.Visible = q ~= nil and q.done >= 3 and not q.chest
	shopBtn.Visible = s.catalog ~= nil and (#s.catalog.passes + #s.catalog.products) > 0
	updateTutorial(s)
	onRetention(s)
	if not inRun then
		task.delay(1.5, showNext) -- görevde bekleyen ödül kartları
	end
end
updateTutorialRef = updateTutorial
Remotes:WaitForChild("State").OnClientEvent:Connect(applyState)
task.spawn(function()
	for _ = 1, 30 do
		task.wait(1.5)
		if state then
			return
		end
		local ok, res = pcall(function()
			return Request:InvokeServer("GetState")
		end)
		if ok and type(res) == "table" and res.ok and res.state and not state then
			applyState(res.state)
			return
		end
	end
end)

-- Ana menüdeki panel açılınca bizimki kapansın (üst üste binmesin)
task.spawn(function()
	local main = player:WaitForChild("PlayerGui"):WaitForChild("RescueRobotUI", 20)
	if not main then
		return
	end
	for _, d in ipairs(main:GetDescendants()) do
		if d:IsA("TextButton") then
			d.Activated:Connect(function()
				if panel.Visible then
					openPanel(nil)
				end
			end)
		end
	end
end)

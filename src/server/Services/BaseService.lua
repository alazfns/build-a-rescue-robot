-- BaseService (v2.0): her oyuncunun robot üssü (tycoon alanı) ve pasif Gold geliri.
--  * Sunucuda 8 arsa; oyuncu girince boş bir arsa alır, çıkınca arsa boşalır.
--  * Kurtarılan robotlar envanterde durur; üsse yerleştirilenler saniyelik Gold üretir.
--  * Gold arsadaki toplayıcıda birikir (üst sınırlı), oyuncu TOPLA ile alır.
--  * Çevrim dışı kazanç: en çok Config.OfflineCapHours saat, Config.OfflineRate oranında.
--  * Diğer oyuncular üsleri ziyaret edebilir; robot almak için hiçbir istek yok (yalnız sahibi değiştirir).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local okModels, BotModels = pcall(function()
	return require(Shared:WaitForChild("BotModels", 5))
end)
if not okModels then
	BotModels = nil
end

local BaseService = {}
BaseService.OnChanged = function() end
BaseService.OnNotify = function() end
BaseService.GoldMult = function()
	return 1
end
BaseService.HasPremiumSlots = function()
	return 0
end
BaseService.Teleport = function() end

local plots = {}      -- [i] = { cf, folder, owner, pads = {}, bankLabel, nameLabel }
local plotOf = {}     -- [player] = i
local PAD_COLS, PAD_ROWS = 4, 4

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function part(parent, name, size, cf, color, material, collide)
	return make("Part", {
		Name = name, Size = size, CFrame = cf, Color = color, Material = material or Enum.Material.SmoothPlastic,
		Anchored = true, CanCollide = collide ~= false, CanTouch = false, CanQuery = collide ~= false,
		TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
	}, parent)
end

local function billboard(adornee, size, offset, maxDist)
	local bb = make("BillboardGui", {
		Name = "Info", Size = size, StudsOffsetWorldSpace = offset, AlwaysOnTop = false,
		MaxDistance = maxDist or 90, LightInfluence = 0, Adornee = adornee,
	}, adornee)
	return bb
end

local function label(parent, props)
	local base = {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.3, Text = "",
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return make("TextLabel", base, parent)
end

local function short(n)
	n = math.floor(n or 0)
	if n >= 1e6 then
		return string.format("%.1fM", n / 1e6)
	elseif n >= 1e4 then
		return string.format("%.1fK", n / 1e3)
	end
	return tostring(n)
end

-- pad'in arsa içindeki yeri (4x4 ızgara, girişe yakın sıra 1-4)
local function padOffset(i)
	local col = (i - 1) % PAD_COLS
	local row = math.floor((i - 1) / PAD_COLS)
	return CFrame.new((col - 1.5) * 14, 0, 14 - row * 11)
end

---------------------------------------------------------------- arsa kurulumu
local function buildPlot(index, cf)
	local folder = make("Model", { Name = "Plot" .. index }, workspace:FindFirstChild("Bases"))
	part(folder, "Floor", Vector3.new(76, 0.4, 62), cf * CFrame.new(0, 0.2, 0), Color3.fromRGB(44, 52, 70), Enum.Material.Concrete)
	part(folder, "Border", Vector3.new(78, 0.2, 64), cf * CFrame.new(0, 0.05, 0), Color3.fromRGB(255, 146, 38), Enum.Material.Neon, false)
	-- arka duvar ve tabela (katı)
	local back = part(folder, "BackWall", Vector3.new(76, 10, 1.4), cf * CFrame.new(0, 5, -31), Color3.fromRGB(24, 31, 54))
	back.CollisionGroup = "Solid"
	local sign = part(folder, "Sign", Vector3.new(34, 7, 0.6), cf * CFrame.new(0, 13, -31), Color3.fromRGB(24, 31, 54))
	sign.CollisionGroup = "Solid"
	local sg = make("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 30, LightInfluence = 0 }, sign)
	local nameLabel = label(sg, { TextColor3 = Color3.fromRGB(255, 204, 52), Text = "EMPTY BASE" })
	nameLabel:SetAttribute("Base", "empty")

	local pads = {}
	for i = 1, Config.BaseMaxSlots do
		local pcf = cf * padOffset(i)
		local pad = part(folder, "Pad" .. i, Vector3.new(9, 0.5, 8), pcf * CFrame.new(0, 0.45, 0), Color3.fromRGB(34, 44, 74), Enum.Material.DiamondPlate, false)
		local rim = part(folder, "PadRim" .. i, Vector3.new(9.4, 0.2, 8.4), pcf * CFrame.new(0, 0.25, 0), Color3.fromRGB(90, 98, 120), Enum.Material.Neon, false)
		local bb = billboard(pad, UDim2.new(8, 0, 2.2, 0), Vector3.new(0, 7.5, 0), 80)
		local info = label(bb, { Text = "" })
		pads[i] = { cf = pcf, pad = pad, rim = rim, info = info, model = nil, bot = nil }
	end

	-- toplayıcı (giriş tarafında)
	local collector = part(folder, "Collector", Vector3.new(10, 0.6, 6), cf * CFrame.new(0, 0.5, 27), Color3.fromRGB(70, 210, 120), Enum.Material.Neon, false)
	local cbb = billboard(collector, UDim2.new(12, 0, 3, 0), Vector3.new(0, 5, 0), 120)
	local bankLabel = label(cbb, { TextColor3 = Color3.fromRGB(120, 255, 160), Text = "$0" })
	local prompt = make("ProximityPrompt", {
		ActionText = "Collect", ObjectText = "Base Gold", KeyboardKeyCode = Enum.KeyCode.E, HoldDuration = 0,
		MaxActivationDistance = 14, RequiresLineOfSight = false,
	}, collector)
	prompt:SetAttribute("ActionKey", "p_collect")
	prompt:SetAttribute("ObjectKey", "p_base_gold")
	prompt.Triggered:Connect(function(who)
		if plots[index].owner == who then
			local res = BaseService.Collect(who)
			if res.msg then
				BaseService.OnNotify(who, res.msg, res.args)
			end
		end
	end)

	plots[index] = {
		cf = cf, folder = folder, owner = nil, pads = pads, bankLabel = bankLabel, nameLabel = nameLabel,
		entrance = cf * CFrame.new(0, 3.5, 36) * CFrame.Angles(0, 0, 0),
	}
end

function BaseService.Build()
	local folder = Instance.new("Folder")
	folder.Name = "Bases"
	folder.Parent = workspace
	local i = 0
	for _, z in ipairs(Config.PlotRows) do
		for _, x in ipairs(Config.PlotCols) do
			i = i + 1
			-- arsanın önü (+Z) merkeze bakar
			buildPlot(i, CFrame.new(x, 0, z))
		end
	end
	-- garajdan üslere giden yol (görsel)
	local road = Instance.new("Part")
	road.Name = "BaseRoad"
	road.Size = Vector3.new(420, 0.25, 10)
	road.CFrame = CFrame.new(0, 0.12, (Config.PlotRows[1] + Config.PlotRows[2]) / 2 + 2)
	road.Color = Color3.fromRGB(58, 61, 68)
	road.Material = Enum.Material.Asphalt
	road.Anchored = true
	road.CanCollide = false
	road.Parent = folder
end

---------------------------------------------------------------- hesaplar
function BaseService.Slots(player)
	local data = DataService.Get(player)
	if not data then
		return Config.BaseStartSlots
	end
	local n = Config.BaseStartSlots + data.Base.SlotsBought
	for _, r in ipairs(Config.RebirthSlots) do
		if data.Rebirths >= r then
			n = n + 1
		end
	end
	n = n + BaseService.HasPremiumSlots(player)
	return math.min(n, Config.BaseMaxSlots)
end

-- Ham saniyelik gelir (premium/boost hariç)
local function rawIncome(player, data)
	local slots = BaseService.Slots(player)
	local total = 0
	for k, id in pairs(data.Base.Placed) do
		if tonumber(k) <= slots then
			total = total + Config.BotIncome(id)
		end
	end
	return total
end

function BaseService.Income(player)
	local data = DataService.Get(player)
	if not data then
		return 0
	end
	return rawIncome(player, data) * BaseService.GoldMult(player)
end

local function bankCap(income)
	return math.max(1000, income * 3600 * Config.BankCapHours)
end

local function placedCount(data, botId)
	local n = 0
	for _, id in pairs(data.Base.Placed) do
		if id == botId then
			n = n + 1
		end
	end
	return n
end

---------------------------------------------------------------- görünüm
local function clearPadModel(p)
	if p.model then
		p.model:Destroy()
		p.model = nil
	end
	p.bot = nil
end

local function buildBotModel(parent, botId, cf)
	local model = Instance.new("Model")
	model.Name = "Bot_" .. botId
	local s = 1.6
	local function piece(name, size, x, y, z, color, material, rot, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * s
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		if shape then
			p.Shape = shape
		end
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = cf * CFrame.new(x * s, y * s, z * s) * (rot or CFrame.new())
		p.Parent = model
		return p
	end
	local ok = BotModels and pcall(BotModels.Build, botId, piece)
	if not ok then
		local b = Config.Bots[botId]
		piece("Body", Vector3.new(2, 2, 2), 0, 1, 0, b and b.Color or Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
	end
	model.Parent = parent
	return model
end

function BaseService.Refresh(player)
	local i = plotOf[player]
	local plot = i and plots[i]
	local data = DataService.Get(player)
	if not plot or not data then
		return
	end
	local slots = BaseService.Slots(player)
	for idx, p in ipairs(plot.pads) do
		local botId = data.Base.Placed[tostring(idx)]
		local unlocked = idx <= slots
		p.rim.Color = unlocked and (botId and Config.Rarities[Config.Bots[botId].Rarity].Color or Color3.fromRGB(70, 200, 255)) or Color3.fromRGB(60, 64, 78)
		if p.bot ~= botId then
			clearPadModel(p)
			if botId then
				-- robot girişe (+Z) bakar
				p.model = buildBotModel(plot.folder, botId, p.cf * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, math.pi, 0))
				p.bot = botId
			end
		end
		if botId then
			local b = Config.Bots[botId]
			local r = Config.Rarities[b.Rarity]
			p.info.Text = string.format("%s\n%s · $%s/s", b.Name.en, r.Name.en, tostring(Config.BotIncome(botId)))
			p.info.TextColor3 = r.Color
			p.info:SetAttribute("Bot", botId)
		elseif unlocked then
			p.info.Text = ""
			p.info:SetAttribute("Bot", nil)
		else
			p.info.Text = "🔒"
			p.info.TextColor3 = Color3.fromRGB(165, 175, 205)
			p.info:SetAttribute("Bot", nil)
		end
	end
	plot.bankLabel.Text = "$" .. short(data.Base.Bank)
end

local function assignPlot(player)
	for i, plot in ipairs(plots) do
		if not plot.owner then
			plot.owner = player
			plotOf[player] = i
			plot.nameLabel.Text = string.upper(player.DisplayName) .. "'S BASE"
			plot.nameLabel:SetAttribute("Base", "owner")
			plot.nameLabel:SetAttribute("Owner", player.DisplayName)
			plot.folder:SetAttribute("OwnerId", player.UserId)
			return i
		end
	end
	return nil
end

---------------------------------------------------------------- oyuncu yaşam döngüsü
function BaseService.PlayerAdded(player)
	local data = DataService.Get(player)
	if not data then
		return
	end
	if not plotOf[player] then
		assignPlot(player)
	end
	-- çevrim dışı kazanç
	local now = os.time()
	if data.Base.LastSeen > 0 and now > data.Base.LastSeen then
		local secs = math.min(now - data.Base.LastSeen, Config.OfflineCapHours * 3600)
		local earned = math.floor(rawIncome(player, data) * secs * Config.OfflineRate)
		if earned > 0 then
			data.Base.Bank = math.min(bankCap(BaseService.Income(player)), data.Base.Bank + earned)
			task.delay(4, function()
				if player.Parent then
					BaseService.OnNotify(player, "offline_earned", { earned })
				end
			end)
		end
	end
	data.Base.LastSeen = now
	BaseService.Refresh(player)
end

function BaseService.PlayerRemoving(player)
	local i = plotOf[player]
	local data = DataService.Get(player)
	if data then
		data.Base.LastSeen = os.time()
	end
	if i then
		local plot = plots[i]
		for _, p in ipairs(plot.pads) do
			clearPadModel(p)
			p.info.Text = ""
		end
		plot.owner = nil
		plot.nameLabel.Text = "EMPTY BASE"
		plot.nameLabel:SetAttribute("Base", "empty")
		plot.nameLabel:SetAttribute("Owner", nil)
		plot.bankLabel.Text = ""
		plot.folder:SetAttribute("OwnerId", nil)
	end
	plotOf[player] = nil
end

---------------------------------------------------------------- istekler
function BaseService.Place(player, botId, slotIndex)
	local data = DataService.Get(player)
	slotIndex = math.floor(tonumber(slotIndex) or 0)
	if not data or not Config.Bots[botId] then
		return { ok = false }
	end
	if slotIndex < 1 or slotIndex > BaseService.Slots(player) then
		return { ok = false, msg = "base_slot_locked" }
	end
	local key = tostring(slotIndex)
	local current = data.Base.Placed[key]
	local free = (data.Bots[botId] or 0) - placedCount(data, botId) + ((current == botId) and 1 or 0)
	if free <= 0 then
		return { ok = false, msg = "base_no_bot" }
	end
	data.Base.Placed[key] = botId
	BaseService.Refresh(player)
	BaseService.OnChanged(player)
	return { ok = true, msg = "base_placed" }
end

function BaseService.Remove(player, slotIndex)
	local data = DataService.Get(player)
	slotIndex = math.floor(tonumber(slotIndex) or 0)
	if not data or not data.Base.Placed[tostring(slotIndex)] then
		return { ok = false }
	end
	data.Base.Placed[tostring(slotIndex)] = nil
	BaseService.Refresh(player)
	BaseService.OnChanged(player)
	return { ok = true, msg = "base_removed" }
end

function BaseService.Collect(player)
	local data = DataService.Get(player)
	if not data then
		return { ok = false }
	end
	local amount = math.floor(data.Base.Bank)
	if amount <= 0 then
		return { ok = false, msg = "base_empty" }
	end
	data.Base.Bank = data.Base.Bank - amount
	data.Cash = data.Cash + amount
	BaseService.Refresh(player)
	BaseService.OnChanged(player)
	return { ok = true, msg = "base_collected", args = { amount } }
end

function BaseService.BuySlot(player)
	local data = DataService.Get(player)
	if not data then
		return { ok = false }
	end
	local price = Config.SlotPrices[data.Base.SlotsBought + 1]
	if not price then
		return { ok = false, msg = "slot_max" }
	end
	if data.Cash < price then
		return { ok = false, msg = "not_enough_cash" }
	end
	data.Cash = data.Cash - price
	data.Base.SlotsBought = data.Base.SlotsBought + 1
	BaseService.Refresh(player)
	BaseService.OnChanged(player)
	return { ok = true, msg = "slot_bought" }
end

function BaseService.Visit(player, userId)
	local target = player
	if userId ~= nil then
		target = Players:GetPlayerByUserId(tonumber(userId) or 0)
	end
	local i = target and plotOf[target]
	if not i then
		return { ok = false, msg = "visit_none" }
	end
	BaseService.Teleport(player, plots[i].entrance)
	return { ok = true }
end

function BaseService.List()
	local list = {}
	for i, plot in ipairs(plots) do
		if plot.owner then
			table.insert(list, { userId = plot.owner.UserId, name = plot.owner.DisplayName, plot = i })
		end
	end
	return list
end

function BaseService.State(player)
	return { slots = BaseService.Slots(player), income = BaseService.Income(player), plot = plotOf[player] or 0 }
end

---------------------------------------------------------------- gelir döngüsü
function BaseService.Start()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in ipairs(Players:GetPlayers()) do
				local data = DataService.Get(player)
				local i = plotOf[player]
				if data and i then
					local income = BaseService.Income(player)
					if income > 0 then
						data.Base.Bank = math.min(bankCap(income), data.Base.Bank + income)
						plots[i].bankLabel.Text = "$" .. short(data.Base.Bank)
					end
					data.Base.LastSeen = os.time()
				end
			end
		end
	end)
end

return BaseService

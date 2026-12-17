-- BaseService (v2.0): her oyuncunun robot üssü (tycoon alanı) ve aktif oyun geliri.
--  * Sunucuda 8 arsa; oyuncu girince boş bir arsa alır, çıkınca arsa boşalır.
--  * Kurtarılan robotlar envanterde durur; üsse yerleştirilenler saniyelik Gold üretir.
--  * Gold arsadaki toplayıcıda birikir (üst sınırlı), oyuncu TOPLA ile alır.
--  * Hareketsiz veya çevrim dışı geçen süre için üretim yapılmaz.
--  * Diğer oyuncular üsleri ziyaret edebilir; robot almak için hiçbir istek yok (yalnız sahibi değiştirir).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local DataService = require(script.Parent.DataService)
local RobotService = require(script.Parent.RobotService)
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
BaseService.Teleport = function() end

local plots = {}      -- [i] = { cf, folder, owner, pads = {}, bankLabel, nameLabel }
local plotOf = {}     -- [player] = i
local FLOOR_HEIGHT = 18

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

-- Kenar, işaret ve yazıları mevcut yüzeylere çiz. Yürüme hacmine parça ekleme.
local function plate(base, color, inside)
	base.Color = color
	local face = make("SurfaceGui", {
		Name = "Plate", Face = Enum.NormalId.Top, LightInfluence = 0.15, MaxDistance = 120,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 32,
	}, base)
	local center = make("Frame", {
		Position = UDim2.fromScale(0.04, 0.05), Size = UDim2.fromScale(0.92, 0.9),
		BackgroundColor3 = inside, BorderSizePixel = 0,
	}, face)
	make("UICorner", { CornerRadius = UDim.new(0.12, 0) }, center)
	-- Top yüzündeki yazıları girişe (+Z) döndür.
	local ratio = base.Size.X/base.Size.Z
	return make("Frame", { AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5),
		Size = UDim2.fromScale(ratio,1/ratio), Rotation = 90, BackgroundTransparency = 1 }, center)
end

local emptyColor = Color3.fromRGB(81, 205, 245)
local function markStand(p, botId)
	local color = botId and Config.Rarities[Config.Bots[botId].Rarity].Color or emptyColor
	p.pad.Color = color
	p.pad:SetAttribute("Occupant", botId)
	p.icon.Text = botId and "✓" or "+"
	p.icon.Position = botId and UDim2.fromScale(0.71,0.59) or UDim2.fromScale(0.24,0.02)
	p.icon.Size = botId and UDim2.fromScale(0.25,0.35) or UDim2.fromScale(0.52,0.56)
	p.icon.TextColor3 = color
	p.panel.Parent.BackgroundColor3 = botId and Color3.fromRGB(23, 53, 83) or Color3.fromRGB(34, 99, 147)
end

-- Üst katların ön kenarı z=18'de biter. Park, kasa ve kapı açıkta kalır.
-- Rampalar sırayla sağ ve solda, +12'den -16'ya yükselir. Son 12 stud düz sahanlıktır.
local function buildUpperFloor(folder, cf, level, navy, blue, yellow)
	local side = level == 2 and 1 or -1
	local y = (level - 1) * FLOOR_HEIGHT
	local deck = make("Model", { Name = "Floor" .. level }, folder)
	local function slab(name, size, x, dy, z, color)
		return part(deck, name, size, cf * CFrame.new(x, y + dy, z), color)
	end
	slab("Deck", Vector3.new(62, 1, 46), -5 * side, -0.1, -5, navy)
	slab("Landing", Vector3.new(10, 1, 12), side * 31, -0.1, -22, navy)
	slab("BackRail", Vector3.new(72, 2.6, 0.6), 0, 1.7, -27.7, blue)
	slab("SideRail", Vector3.new(0.6, 2.6, 45), -side * 35.7, 1.7, -5, blue)
	local front = slab("FrontRail", Vector3.new(62, 2.4, 0.6), -5 * side, 1.6, 17.7, blue)
	local face = make("SurfaceGui", { Face = Enum.NormalId.Back, MaxDistance = 180,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 18 }, front)
	local number = label(face, { TextColor3 = yellow })

	local ramp = Instance.new("Model")
	ramp.Name = "Ramp" .. level
	local length = math.sqrt(28 * 28 + FLOOR_HEIGHT * FLOOR_HEIGHT)
	local slope = cf * CFrame.new(side * 31, y + 0.4 - FLOOR_HEIGHT / 2, -2)
		* CFrame.Angles(math.atan(FLOOR_HEIGHT / 28), 0, 0)
	part(ramp, "Slope", Vector3.new(10, 0.6, length), slope * CFrame.new(0, -0.3, 0), blue)
	for _, edge in ipairs({ -1, 1 }) do
		part(ramp, "Handrail", Vector3.new(0.4, 2, length), slope * CFrame.new(edge * 4.8, 1, 0), yellow)
	end
	local entry = part(folder, "Entry" .. level, Vector3.new(9, 0.08, 4),
		cf * CFrame.new(side * 31, y - FLOOR_HEIGHT + 0.45, 14.5), yellow, nil, false)
	local arrow = label(plate(entry, yellow, navy), { TextColor3 = yellow })
	local sign = billboard(entry, UDim2.fromOffset(110, 27), Vector3.new(0, 4, 0), 78)
	local badge = label(sign, { BackgroundColor3 = navy, BackgroundTransparency = 0.08, TextColor3 = yellow })
	make("UICorner", { CornerRadius = UDim.new(0.24, 0) }, badge)
	return { deck = deck, ramp = ramp, number = number, entry = entry, arrow = arrow, badge = badge }
end

local function showFloors(plot, floors)
	for level, f in pairs(plot.upper) do
		local open = level <= floors
		f.deck.Parent = open and plot.folder or nil
		f.ramp.Parent = open and f.deck or nil
		-- Kapalı kat gizli kalır. Kilit ve yuva aralığı bir alt kattaki giriştedir.
		f.entry.Parent = level <= floors + 1 and plot.folder or nil
		local range = string.format("%02d–%02d", Config.BaseCapacity(level - 1) + 1, Config.BaseCapacity(level))
		f.number.Text = string.format("▲  %02d", level)
		f.arrow.Text = (open and "▲  " or "🔒  ") .. level
		f.badge.Text = (open and "▲ " or "🔒 ") .. level .. "  |  " .. range
		f.entry.Color = open and Color3.fromRGB(255, 205, 52) or Color3.fromRGB(148, 161, 184)
	end
end

---------------------------------------------------------------- arsa kurulumu
local function buildPlot(index, cf, container)
	local folder = make("Model", { Name = "Plot" .. index }, container)
	local decor = make("Folder", { Name = "BrickDecor" }, folder)
	local navy = Color3.fromRGB(25, 49, 80)
	local blue = Color3.fromRGB(35, 111, 191)
	local teal = Color3.fromRGB(24, 140, 151)
	local orange = Color3.fromRGB(244, 124, 37)
	local yellow = Color3.fromRGB(255, 204, 52)
	local function brick(name, size, localCF, color)
		return part(decor, name, size, cf * localCF, color, Enum.Material.SmoothPlastic, false)
	end
	local function surface(parent, face)
		return make("SurfaceGui", {
			Name = "BrickPattern", Face = face, LightInfluence = 1, MaxDistance = 170,
		}, parent)
	end
	local function tile(parent, x, y, width, height, color)
		make("Frame", {
			Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(width, height),
			BackgroundColor3 = color, BorderSizePixel = 0,
		}, parent)
	end
	local wallColors = { blue, teal, Color3.fromRGB(49, 83, 144) }
	local function brickWall(parent, face, columns)
		local gui = surface(parent, face)
		local sideFace = face == Enum.NormalId.Left or face == Enum.NormalId.Right
		local width = sideFace and parent.Size.Z or parent.Size.X
		local joint = 0.18 * columns / width
		for row = 0, 1 do
			for col = 0, columns do
				local left = math.max(0, col - row * 0.5) + joint
				local right = math.min(columns, col + 1 - row * 0.5) - joint
				if right > left then
					tile(gui, left / columns, row * 0.5 + 0.02, (right - left) / columns, 0.46,
						wallColors[(col + row) % #wallColors + 1])
				end
			end
		end
	end

	-- Tabanın çarpışma yüzeyi aynı, desen alttaki dekor yüzünde; pad kenarları açık kalır.
	local floor = part(folder, "Floor", Vector3.new(76, 0.4, 62), cf * CFrame.new(0, 0.2, 0), navy)
	floor.Transparency = 1
	local floorFrame = cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, math.pi / 2, 0)
	part(folder, "Border", Vector3.new(64, 0.2, 78), floorFrame, navy, nil, false)
	-- Büyük tek SurfaceGui yarı saydam robotun önüne çizilebiliyor.
	-- Dört opak karo ve iki kılavuz şerit aynı yürüyüş koridorunu açık tutar.
	for _, side in ipairs({-1,1}) do
		for _, row in ipairs({-1,1}) do
			local color = side == row and Color3.fromRGB(43,99,147) or Color3.fromRGB(36,112,131)
			brick("FloorBrick", Vector3.new(33,0.1,30), CFrame.new(side*21,0.205,row*15.4), color)
		end
		brick("LaneEdge", Vector3.new(0.38,0.1,60), CFrame.new(side*3.6,0.205,0), yellow)
	end

	-- arka duvar ve tabela (katı)
	local back = part(folder, "BackWall", Vector3.new(76, 10, 1.4), cf * CFrame.new(0, 5, -31), navy)
	back.CollisionGroup = "Solid"
	brickWall(back, Enum.NormalId.Back, 6)
	local sign = part(folder, "Sign", Vector3.new(34, 4.5, 0.6), cf * CFrame.new(0, 12.25, 30.2), navy)
	sign.CollisionGroup = "Solid"
	local sg = make("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 30, LightInfluence = 0 }, sign)
	tile(sg, 0, 0.04, 1, 0.045, orange)
	tile(sg, 0, 0.915, 1, 0.045, orange)
	local nameLabel = label(sg, {
		Position = UDim2.fromScale(0.05, 0.11), Size = UDim2.fromScale(0.9, 0.78),
		TextColor3 = yellow, Text = "EMPTY BASE",
	})
	nameLabel:SetAttribute("Base", "empty")

	-- Alçak çevre tuğlaları +Z yönünde kemere bağlanır.
	for _, side in ipairs({ -1, 1 }) do
		local sideWall = brick("SideBrickWall", Vector3.new(1.8, 2.6, 61), CFrame.new(side * 37.1, 1.45, 0), navy)
		sideWall.CanCollide, sideWall.CanQuery, sideWall.CollisionGroup = true, true, "Solid"
		brickWall(sideWall, Enum.NormalId.Left, 5)
		brickWall(sideWall, Enum.NormalId.Right, 5)
		local frontWall = brick("FrontBrickWall", Vector3.new(21, 2.6, 1.8), CFrame.new(side * 27.4, 1.45, 30.2), navy)
		frontWall.CanCollide, frontWall.CanQuery, frontWall.CollisionGroup = true, true, "Solid"
		brickWall(frontWall, Enum.NormalId.Front, 2)
		brickWall(frontWall, Enum.NormalId.Back, 2)
		local pillar = brick("GatePillar", Vector3.new(4.2, 6.6, 4), CFrame.new(side * 15, 3.45, 30.2), blue)
		pillar.CanCollide, pillar.CanQuery, pillar.CollisionGroup = true, true, "Solid"
		local cap = brick("GatePillarCap", Vector3.new(4.8, 1.5, 4.4), CFrame.new(side * 15, 7.53, 30.2), orange)
		cap.CanCollide, cap.CanQuery, cap.CollisionGroup = true, true, "Solid"
	end
	local beam = brick("GateLintel", Vector3.new(35.4, 1.7, 4.6), CFrame.new(0, 9.15, 30.2), yellow)
	beam.CanCollide, beam.CanQuery, beam.CollisionGroup = true, true, "Solid"
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local band = surface(beam, face)
		for _, x in ipairs({ 0.02, 0.91 }) do
			tile(band, x, 0.12, 0.07, 0.76, orange)
		end
	end

	local upper, pads = {}, {}
	for level, def in ipairs(Config.BaseFloors) do
		if level > 1 then
			upper[level] = buildUpperFloor(folder, cf, level, navy, blue, yellow)
			for _, x in ipairs({ -25, 25 }) do
				for _, z in ipairs({ -25, 17 }) do
					part(upper[level].deck, "Support", Vector3.new(1.5, FLOOR_HEIGHT, 1.5),
						cf * CFrame.new(x, (level - 1) * FLOOR_HEIGHT - FLOOR_HEIGHT / 2, z), blue)
				end
			end
		end
		local parent = level == 1 and folder or upper[level].deck
		local perSide = def.Slots / 2
		for slot = 1, def.Slots do
			local i = #pads + 1
			local side = slot <= perSide and -1 or 1
			local row = (slot - 1) % perSide
			local x = side * 20
			local z = 13 - row * (def.Slots == 10 and 9 or 11)
			local pcf = cf * CFrame.new(x, (level - 1) * FLOOR_HEIGHT, z)
			local pad = part(parent, "Pad" .. i, Vector3.new(9, 0.35, 8), pcf * CFrame.new(0, 0.525, 0), navy, nil, false)
			local panel = plate(pad, emptyColor, blue)
			local icon = label(panel, {})
			label(panel, { Position = UDim2.fromScale(0, 0.62), Size = UDim2.fromScale(1, 0.34),
				Text = string.format("%02d", i) })
			local bb = billboard(pad, UDim2.new(4, 46, 1.2, 14), Vector3.new(0, 7.5, 0), 42)
			local info = label(bb, { Text = "" })
			local slotPrompt = make("ProximityPrompt", {
				Name = "RobotSlotPrompt", Enabled = false, ActionText = "Place robot", ObjectText = "Empty robot pad",
				KeyboardKeyCode = Enum.KeyCode.E, GamepadKeyCode = Enum.KeyCode.ButtonX,
				HoldDuration = 0, MaxActivationDistance = 10, RequiresLineOfSight = false,
			}, pad)
			slotPrompt:SetAttribute("Slot", i)
			pads[i] = { cf = pcf, pad = pad, panel = panel, icon = icon, info = info, prompt = slotPrompt }
			markStand(pads[i])
		end
	end

	-- Sahibi basamağa bastığında kasayı tahsil eder.
	local cashCF = CFrame.new(22, 0, 24)
	local collector = part(folder, "Collector", Vector3.new(12, 0.35, 8), cf * cashCF * CFrame.new(0, 0.575, 0), navy, nil, false)
	collector.CanTouch = true
	local mint = Color3.fromRGB(113, 255, 164)
	local emerald = Color3.fromRGB(9, 115, 80)
	label(plate(collector, mint, emerald), { Text = "›  $  ‹", TextColor3 = mint })
	local cbb = billboard(collector, UDim2.fromOffset(124, 52), Vector3.new(0, 5, 0), 85)
	local panel = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 51, 55) }, cbb)
	make("UICorner", { CornerRadius = UDim.new(0.18, 0) }, panel)
	make("UIStroke", { Color = mint, Thickness = 2 }, panel)
	local title = label(panel, { Text = "COLLECT", Size = UDim2.fromScale(1, 0.32), Position = UDim2.fromScale(0, 0.05) })
	title:SetAttribute("Base", "collect")
	local bankLabel = label(panel, { TextColor3 = mint, Text = "$0", Position = UDim2.fromScale(0.04, 0.37),
		Size = UDim2.fromScale(0.92, 0.58) })
	local collecting = {}
	collector.Touched:Connect(function(hit)
		local character = hit and hit.Parent
		local who = character and Players:GetPlayerFromCharacter(character)
		if who and plots[index] and plots[index].owner == who and not collecting[who] then
			collecting[who] = true
			local res = BaseService.Collect(who)
			if res.ok and res.msg then BaseService.OnNotify(who, res.msg, res.args) end
			task.delay(1, function() collecting[who] = nil end)
		end
	end)

	-- Girişte, altın toplayıcısının karşı tarafındaki boş şerit.
	local bay = CFrame.new(-22, 0.46, 24) * CFrame.Angles(0, -math.pi / 2, 0)
	brick("ParkingBay", Vector3.new(9, 0.08, 14), bay, blue)
	for _, side in ipairs({ -1, 1 }) do
		brick("ParkingLine", Vector3.new(0.3, 0.06, 14), bay * CFrame.new(side * 4.4, 0.06, 0), yellow)
		brick("ParkingArrow", Vector3.new(0.45, 0.06, 2.6),
			bay * CFrame.new(side * 0.9, 0.06, -6) * CFrame.Angles(0, side * math.pi / 4, 0), yellow)
	end
	brick("ParkingLine", Vector3.new(9, 0.06, 0.3), bay * CFrame.new(0, 0.06, 6.9), yellow)
	plots[index] = {
		upper = upper,
		parking = cf * bay * CFrame.new(0, 0.04, 0),
		cf = cf, folder = folder, owner = nil, pads = pads, bankLabel = bankLabel, nameLabel = nameLabel,
		entrance = cf * CFrame.new(0, 3.5, 36) * CFrame.Angles(0, 0, 0),
	}
	showFloors(plots[index], 1)
end

function BaseService.Build(parent)
	local folder = Instance.new("Folder")
	folder.Name = "Bases"
	folder.Parent = parent or workspace
	local i = 0
	-- İlk iki kişi karşılıklı, sonraki çiftler komşu parsellerde.
	for _, x in ipairs(Config.PlotCols) do
		for row, z in ipairs(Config.PlotRows) do
			i = i + 1
			buildPlot(i, CFrame.new(x, 0, z) * CFrame.Angles(0, row == 1 and 0 or math.pi, 0), folder)
		end
	end
end

---------------------------------------------------------------- hesaplar
function BaseService.Slots(player)
	local data = DataService.Get(player)
	return Config.BaseCapacity(data and data.Base.Floors or 1)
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

-- Yalnız tür kimliği çoğaltılır. Poz ve model her izleyicide yerel olarak çizilir.
function BaseService.Carry(player, id)
	local character = player.Character
	if not character then return false end
	if id ~= nil then
		local data = DataService.Get(player)
		local hum = character:FindFirstChildOfClass("Humanoid")
		if not data or not Config.Bots[id] or not hum or hum.Health <= 0 or character:GetAttribute("Driving")
			or (data.Bots[id] or 0) <= placedCount(data, id) then return false end
	end
	character:SetAttribute("CarriedBot", id)
	return true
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

function BaseService.Refresh(player, newSlot)
	local i = plotOf[player]
	local plot = i and plots[i]
	local data = DataService.Get(player)
	if not plot or not data then
		return
	end
	showFloors(plot, data.Base.Floors)
	local slots = BaseService.Slots(player)
	for idx, p in ipairs(plot.pads) do
		local unlocked = idx <= slots
		local botId = unlocked and data.Base.Placed[tostring(idx)] or nil
		markStand(p, botId)
		if p.bot ~= botId then
			clearPadModel(p)
			if botId then
				-- robot girişe (+Z) bakar
				p.model = buildBotModel(p.pad.Parent, botId, p.cf * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, math.pi, 0))
				p.bot = botId
				if idx == newSlot then
					p.model:SetAttribute("PieceCount", #p.model:GetChildren())
					p.model:SetAttribute("PlacedAt", workspace:GetServerTimeNow())
					p.model:SetAttribute("PlacedBy", player.UserId)
					p.model:AddTag("StandArrival")
				end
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
	data.Base.LastSeen = os.time()
	BaseService.Refresh(player)
end

function BaseService.ParkVehicle(player, look)
	local plot = plots[plotOf[player]]
	local data = DataService.Get(player)
	if not plot or not data then return end
	if plot.vehicle then plot.vehicle:Destroy() end
	local car = RobotService.BuildParked(plot.parking, data.Equipped, data.Stats, look)
	car.Name = "ParkedVehicle"
	car.Chassis:SetAttribute("OwnerId", player.UserId)
	car.Chassis:AddTag("ParkedVehicle")
	plot.vehicle = car
	car.Parent = plot.folder
end

function BaseService.ParkingExit(player)
	local plot = plots[plotOf[player]]
	if plot then
		return plot.parking * CFrame.new(0, 3.5, -9) * CFrame.Angles(0, math.pi, 0)
	end
end

function BaseService.BoardPosition(player, chassis, position)
	local plot = plots[plotOf[player]]
	if not plot or not plot.vehicle or plot.vehicle.Chassis ~= chassis then return nil end
	if (position - chassis.Position).Magnitude > 11 then return nil end
	return plot.parking * CFrame.new(0, 3.5, 0)
end

function BaseService.RemoveVehicle(player)
	local plot = plots[plotOf[player]]
	if plot and plot.vehicle then
		plot.vehicle:Destroy()
		plot.vehicle = nil
	end
end

function BaseService.PlayerRemoving(player)
	BaseService.RemoveVehicle(player)
	local i = plotOf[player]
	local data = DataService.Get(player)
	if data then
		data.Base.LastSeen = os.time()
	end
	if i then
		local plot = plots[i]
		showFloors(plot, 1)
		for _, p in ipairs(plot.pads) do
			clearPadModel(p)
			p.info:SetAttribute("Bot", nil)
			p.info.Text = ""
			markStand(p)
			p.prompt.Enabled = false
		end
		plot.owner = nil
		plot.nameLabel.Text = "EMPTY BASE"
		plot.nameLabel:SetAttribute("Base", "empty")
		plot.nameLabel:SetAttribute("Owner", nil)
		plot.bankLabel.Text = "$0"
		plot.folder:SetAttribute("OwnerId", nil)
	end
	plotOf[player] = nil
end

---------------------------------------------------------------- istekler
-- Gecikmiş yerleştirme ve geri alma isteklerini de sunucuda denetle.
local function standRoot(character)
	if not character or character:GetAttribute("Driving") then return nil end
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return character:FindFirstChild("HumanoidRootPart")
end

function BaseService.Place(player, botId, slotIndex)
	local data = DataService.Get(player)
	slotIndex = math.floor(tonumber(slotIndex) or 0)
	local plotIndex = plotOf[player]
	local plot = plotIndex and plots[plotIndex]
	local pad = plot and plot.pads[slotIndex]
	local character = player.Character
	local root = standRoot(character)
	if not data or not Config.Bots[botId] or not plot or plot.owner ~= player or not pad or not root
		or (root.Position - pad.pad.Position).Magnitude > 13 then
		return { ok = false }
	end
	if slotIndex < 1 or slotIndex > BaseService.Slots(player) then
		return { ok = false, msg = "base_slot_locked" }
	end
	local key = tostring(slotIndex)
	local current = data.Base.Placed[key]
	if current then
		return { ok = false, msg = "base_pad_occupied" }
	end
	local free = (data.Bots[botId] or 0) - placedCount(data, botId)
	if free <= 0 then
		return { ok = false, msg = "base_no_bot" }
	end
	data.Base.Placed[key] = botId
	if character:GetAttribute("CarriedBot") == botId and free == 1 then
		character:SetAttribute("CarriedBot", nil)
	end
	BaseService.Refresh(player, slotIndex)
	BaseService.OnChanged(player)
	return { ok = true, msg = "base_placed" }
end

function BaseService.Remove(player, slotIndex)
	local data = DataService.Get(player)
	slotIndex = math.floor(tonumber(slotIndex) or 0)
	local plotIndex = plotOf[player]
	local plot = plotIndex and plots[plotIndex]
	local pad = plot and plot.pads[slotIndex]
	local character = player.Character
	local root = standRoot(character)
	if not data or not plot or plot.owner ~= player or not pad or not root
		or (root.Position - pad.pad.Position).Magnitude > 13
		or slotIndex < 1 or slotIndex > BaseService.Slots(player) or not data.Base.Placed[tostring(slotIndex)] then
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
	player:SetAttribute("ActiveBank", math.floor(data.Base.Bank))
	data.Cash = data.Cash + amount
	BaseService.Refresh(player)
	BaseService.OnChanged(player)
	return { ok = true, msg = "base_collected", args = { amount } }
end

-- İstemci yalnız istediği katı bildirir. Arsa, sıra ve fiyat sunucudan gelir.
function BaseService.UnlockFloor(player, floor)
	local data = DataService.Get(player)
	if not data then return { ok = false } end
	local nextFloor = data.Base.Floors + 1
	local def = Config.BaseFloors[nextFloor]
	if not def or floor ~= nextFloor then
		return { ok = false, msg = "floor_order" }
	end
	if data.Cash < def.Price then
		return { ok = false, msg = "floor_funds", args = { def.Price - data.Cash } }
	end
	if data.Rebirths < (def.Rebirths or 0) then
		return { ok = false, msg = "floor_rebirths", args = { def.Rebirths or 0 } }
	end
	data.Cash = data.Cash - def.Price
	data.Base.Floors = nextFloor
	BaseService.Refresh(player)
	BaseService.OnChanged(player)
	return { ok = true, msg = "floor_opened", args = { nextFloor } }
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

-- Yalnız sunucunun saydığı aktif saniyeler gelir üretir.
function BaseService.Accrue(player)
	local data = DataService.Get(player)
	local i = plotOf[player]
	if not data or not i then return end
	local income = BaseService.Income(player)
	if income > 0 then
		local previous = data.Base.Bank
		data.Base.Bank = math.max(previous, math.min(bankCap(income), previous + income))
		plots[i].bankLabel.Text = "$" .. short(data.Base.Bank)
	end
end

return BaseService

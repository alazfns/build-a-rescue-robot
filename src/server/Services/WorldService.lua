-- WorldService: merkez atölyeyi, AFK eğitim istasyonlarını ve oyuncuya özel görev alanlarını kodla kurar.
-- Bütün harita bloklardan oluşur (low poly), dışarıdan model/Free Model yok.
--
-- Fizik kuralları (v0.2):
--  * "Solid" grubu (duvar, makine, ev, araba, oda duvarı, enkaz kapısı) robot gövdesini durdurur.
--  * Tepeler gerçek rampa: Humanoid.MaxSlopeAngle (robotun tırmanma açısı) yetmezse kayıp geri iner.
--  * Derin su çevresindeki görünmez sınır yalnız yüzdürücüsüz robot gövdesini durdurur.
--  * Küçük moloz ve devrik kütükler alçaktır, robot üstünden geçer (içinden değil).

local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local okBots, BotModels = pcall(function()
	return require(Shared:WaitForChild("BotModels", 5))
end)
if not okBots then
	BotModels = nil
end

local WorldService = {}

local C = {
	navy = Color3.fromRGB(25, 69, 139),
	navyLight = Color3.fromRGB(131, 205, 244),
	blue = Color3.fromRGB(24, 119, 239),
	orange = Color3.fromRGB(255, 124, 23),
	yellow = Color3.fromRGB(255, 208, 34),
	cyan = Color3.fromRGB(0, 197, 210),
	green = Color3.fromRGB(48, 195, 78),
	red = Color3.fromRGB(240, 44, 52),
	concrete = Color3.fromRGB(216, 188, 148),
	steel = Color3.fromRGB(105, 174, 212),
	dark = Color3.fromRGB(47, 103, 152),
	asphalt = Color3.fromRGB(129, 173, 194),
	water = Color3.fromRGB(19, 164, 227),
	deep = Color3.fromRGB(19, 104, 203),
	rubble = Color3.fromRGB(199, 151, 104),
	dirt = Color3.fromRGB(235, 159, 67),
	grass = Color3.fromRGB(103, 193, 94),
}
WorldService.Colors = C

local BRICK_COLORS = { C.red, C.blue, C.yellow, C.green, C.cyan, C.orange }
local STUD_ROTATION = CFrame.Angles(0, 0, math.pi / 2)

function WorldService.SetupCollision()
	for _, g in ipairs({ "Solid", "Hull", "HullFloat", "DeepBarrier" }) do
		pcall(function()
			PhysicsService:RegisterCollisionGroup(g)
		end)
	end
	-- Robot gövdesi zeminle/rampayla çarpışmaz (Humanoid yürütür), yalnız katı engellerle çarpışır
	PhysicsService:CollisionGroupSetCollidable("Hull", "Default", false)
	PhysicsService:CollisionGroupSetCollidable("HullFloat", "Default", false)
	-- Derin su sınırı: yalnız yüzdürücüsüz gövde durur
	PhysicsService:CollisionGroupSetCollidable("DeepBarrier", "Default", false)
	PhysicsService:CollisionGroupSetCollidable("DeepBarrier", "Solid", false)
	PhysicsService:CollisionGroupSetCollidable("DeepBarrier", "HullFloat", false)
end

local function block(parent, name, size, cf, color, material, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then
		for k, v in pairs(opts) do
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end
WorldService.Block = block

local function solid(parent, name, size, cf, color, material, opts)
	local p = block(parent, name, size, cf, color, material, opts)
	p.CollisionGroup = "Solid"
	return p
end

local function decor(parent, name, size, cf, color, material, opts)
	local p = block(parent, name, size, cf, color, material, opts)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	return p
end

local function studRow(parent, surface, color, count, spacing, diameter)
	local height = diameter * 0.24
	local size = Vector3.new(height, diameter, diameter)
	for i = 1, count do
		local offset = (i - (count + 1) / 2) * spacing
		decor(parent, "BrickStud", size, surface * CFrame.new(offset, height / 2, 0) * STUD_ROTATION,
			color, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder, CastShadow = false })
	end
end

local function looseBrick(parent, cf, size, color)
	decor(parent, "LooseBrick", size, cf, color, Enum.Material.SmoothPlastic, { Reflectance = 0.05 })
	studRow(parent, cf * CFrame.new(0, size.Y / 2, 0), color, 2, size.X / 2, size.Z * 0.55)
end

local function wedge(parent, name, size, cf, color, material)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material or Enum.Material.Concrete
	w.Anchored = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = parent
	return w
end

local function sign(parent, text, size, cf, face, bg, fg)
	local p = solid(parent, "Sign", size, cf, bg or C.navy, Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = fg or C.yellow
	label.Text = text
	label.Parent = gui
	return p
end

-- key/arg: istemci yazıyı oyuncunun diline çevirir (LocLabel etiketi)
local function billboard(adornee, text, color, offsetY, size, key, arg)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info"
	bb.Size = size or UDim2.fromOffset(220, 46)
	bb.StudsOffsetWorldSpace = Vector3.new(0, offsetY or 6, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 180
	bb.LightInfluence = 0
	bb.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.25
	label.Parent = bb
	if key then
		bb:SetAttribute("Key", key)
		if arg ~= nil then
			bb:SetAttribute("Arg", arg)
		end
		CollectionService:AddTag(bb, "LocLabel")
	end
	bb.Parent = adornee
	return bb
end

function WorldService.SetupLighting()
	Lighting.ClockTime = 13.5
	Lighting.Brightness = 2.3
	Lighting.ExposureCompensation = -0.18
	Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = Color3.fromRGB(132, 148, 167)
	Lighting.Ambient = Color3.fromRGB(105, 116, 137)
	Lighting.EnvironmentDiffuseScale = 0.2
	Lighting.EnvironmentSpecularScale = 0.55
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atm = Instance.new("Atmosphere")
		atm.Density = 0.21
		atm.Haze = 0.65
		atm.Color = Color3.fromRGB(171, 218, 255)
		atm.Parent = Lighting
	end
	if not Lighting:FindFirstChildOfClass("BloomEffect") then
		local bloom = Instance.new("BloomEffect")
		bloom.Intensity = 0.08
		bloom.Size = 16
		bloom.Threshold = 2.2
		bloom.Parent = Lighting
	end
end

---------------------------------------------------------------- Merkez + AFK istasyonları
local stations = {} -- { stat, minX, maxX, minZ, maxZ, y }

local STATION_DEFS = {
	{ stat = "Engine", x = -75, title = "ENGINE DYNO" },
	{ stat = "Handling", x = -45, title = "SLALOM TRACK" },
	{ stat = "Grip", x = -15, title = "CLAW CAGE" },
	{ stat = "Battery", x = 15, title = "CHARGING DOCK" },
	{ stat = "Suspension", x = 45, title = "SUSPENSION RIG" },
	{ stat = "Power", x = 75, title = "HYDRAULIC PRESS" },
}

local function buildStation(hub, def)
	local z = 42
	local color = Config.Stats[def.stat].Color
	local folder = Instance.new("Model")
	folder.Name = "Station_" .. def.stat
	folder.Parent = hub

	-- taban: 0.6 yüksek, robot rahatça çıkar
	local pad = block(folder, "Pad", Vector3.new(16, 0.6, 16), CFrame.new(def.x, 0.3, z), C.navy, Enum.Material.SmoothPlastic)
	decor(folder, "Rim", Vector3.new(16.4, 0.2, 16.4), CFrame.new(def.x, 0.05, z), color, Enum.Material.SmoothPlastic)
	for _, side in ipairs({ -1, 1 }) do
		local edge = pad.CFrame * CFrame.new(side * 7.1, pad.Size.Y / 2, 0) * CFrame.Angles(0, math.pi / 2, 0)
		studRow(folder, edge, color, 4, 2.6, 1.35)
	end

	if def.stat == "Engine" then
		-- koşu bandı: kayan bant (istemci dokuyu kaydırır) + silindirler
		local belt = decor(folder, "Belt", Vector3.new(10, 0.1, 14), CFrame.new(def.x, 0.65, z), Color3.fromRGB(30, 30, 34), Enum.Material.SmoothPlastic)
		local tex = Instance.new("Texture")
		tex.Name = "BeltTexture"
		tex.Face = Enum.NormalId.Top
		tex.Texture = "rbxasset://textures/terrain/pavement.png"
		tex.StudsPerTileU = 4
		tex.StudsPerTileV = 4
		tex.Transparency = 0.4
		tex.Parent = belt
		CollectionService:AddTag(belt, "Treadmill")
		for _, dz in ipairs({ -7.2, 7.2 }) do
			decor(folder, "Roller", Vector3.new(10.4, 1.2, 1.2), CFrame.new(def.x, 0.6, z + dz) * CFrame.Angles(0, 0, 0), C.steel, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder, CFrame = CFrame.new(def.x, 0.6, z + dz) })
		end
		solid(folder, "Console", Vector3.new(6, 4, 1.4), CFrame.new(def.x, 2, z - 9), C.steel, Enum.Material.Metal)
		decor(folder, "Screen", Vector3.new(5, 2.4, 0.1), CFrame.new(def.x, 2.6, z - 8.25), color, Enum.Material.Neon, { Transparency = 0.3 })
	elseif def.stat == "Handling" then
		-- dönen platform + slalom dubaları
		local disc = decor(folder, "Turntable", Vector3.new(0.3, 12, 12), CFrame.new(def.x, 0.65, z) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 50, 90), Enum.Material.DiamondPlate, { Shape = Enum.PartType.Cylinder })
		CollectionService:AddTag(disc, "Spin")
		for i = -1, 1 do
			for _, sx in ipairs({ -6.8, 6.8 }) do
				decor(folder, "Cone", Vector3.new(1, 1.6, 1), CFrame.new(def.x + sx, 1.4, z + i * 5), C.orange, Enum.Material.SmoothPlastic)
			end
		end
	elseif def.stat == "Grip" then
		-- vinç kafesi: dört direk, üstte inip kalkan pençe
		for _, c in ipairs({ { -7.3, -7.3 }, { 7.3, -7.3 }, { -7.3, 7.3 }, { 7.3, 7.3 } }) do
			solid(folder, "CagePost", Vector3.new(1, 12, 1), CFrame.new(def.x + c[1], 6, z + c[2]), C.steel, Enum.Material.Metal)
		end
		decor(folder, "CageTop", Vector3.new(16, 0.8, 16), CFrame.new(def.x, 12.4, z), color, Enum.Material.Metal, { Transparency = 0.5 })
		local claw = decor(folder, "CageClaw", Vector3.new(3, 2, 3), CFrame.new(def.x, 10.5, z), C.yellow, Enum.Material.Metal)
		CollectionService:AddTag(claw, "Claw")
	elseif def.stat == "Battery" then
		for _, c in ipairs({ { -7, -7 }, { 7, -7 }, { -7, 7 }, { 7, 7 } }) do
			solid(folder, "Coil", Vector3.new(1.4, 7, 1.4), CFrame.new(def.x + c[1], 3.5, z + c[2]), C.steel, Enum.Material.Metal)
			local orb = decor(folder, "CoilTop", Vector3.new(1.8, 1.8, 1.8), CFrame.new(def.x + c[1], 7.6, z + c[2]), color, Enum.Material.Neon, { Shape = Enum.PartType.Ball })
			CollectionService:AddTag(orb, "Pulse")
		end
		local l = Instance.new("PointLight")
		l.Color = color
		l.Range = 16
		l.Parent = pad
	elseif def.stat == "Suspension" then
		for i = -2, 2 do
			decor(folder, "Bump", Vector3.new(12, 0.3, 1), CFrame.new(def.x, 0.75, z + i * 2.8), color, Enum.Material.SmoothPlastic)
		end
		for _, c in ipairs({ { -7, -7 }, { 7, -7 }, { -7, 7 }, { 7, 7 } }) do
			local piston = decor(folder, "Piston", Vector3.new(1, 3, 1), CFrame.new(def.x + c[1], 1.5, z + c[2]), C.steel, Enum.Material.Metal)
			CollectionService:AddTag(piston, "Piston")
		end
	elseif def.stat == "Power" then
		solid(folder, "FrameL", Vector3.new(1.4, 14, 1.4), CFrame.new(def.x - 7.5, 7, z), C.steel, Enum.Material.Metal)
		solid(folder, "FrameR", Vector3.new(1.4, 14, 1.4), CFrame.new(def.x + 7.5, 7, z), C.steel, Enum.Material.Metal)
		decor(folder, "FrameTop", Vector3.new(16.4, 1.6, 2), CFrame.new(def.x, 14.2, z), C.steel, Enum.Material.Metal)
		local head = decor(folder, "PressHead", Vector3.new(12, 1.6, 10), CFrame.new(def.x, 11.5, z), color, Enum.Material.Metal)
		CollectionService:AddTag(head, "PressHead")
	end

	local anchor = decor(folder, "LabelAnchor", Vector3.new(1, 1, 1), CFrame.new(def.x, 9, z), color, Enum.Material.SmoothPlastic, { Transparency = 1 })
	-- Giriş plakaları istasyonun kendi rengini ve simgesini zeminde tekrarlar.
	local symbols = { Engine = "»", Handling = "S", Grip = "∪", Battery = "+", Suspension = "≈", Power = "↓" }
	local plate = decor(folder, "ApproachPlate", Vector3.new(8, 0.12, 5), CFrame.new(def.x, 0.3, z - 13), C.dark, Enum.Material.Metal)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Top
	face.CanvasSize = Vector2.new(240, 150)
	face.Parent = plate
	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.fromScale(1, 1)
	icon.BackgroundTransparency = 1
	icon.Font = Enum.Font.GothamBlack
	icon.TextScaled = true
	icon.TextColor3 = color
	icon.Text = symbols[def.stat]
	icon.Parent = face
	billboard(anchor, def.title, color, 0, UDim2.fromOffset(240, 40), "station_" .. def.stat)
	local sub = billboard(anchor, "AFK HERE TO LEVEL UP", Color3.fromRGB(240, 240, 255), -1.6, UDim2.fromOffset(220, 26), "afk_here")
	sub.Name = "Sub"
	-- v2.0: boyut yarı stud yarı piksel. Uzakta stud kısmı küçülür (istasyonlar 30 stud aralıklı,
	-- yazılar birbirine binmez), yakında piksel kısmı sabit kalır (istasyonun üstündeyken ekranı kapatmaz).
	for _, g in ipairs(anchor:GetChildren()) do
		if g:IsA("BillboardGui") then
			g.MaxDistance = 260
			g.AlwaysOnTop = false
			g.Size = (g.Name == "Sub") and UDim2.new(5, 60, 0.6, 10) or UDim2.new(7, 70, 1.2, 16)
			g.StudsOffsetWorldSpace = Vector3.new(0, (g.Name == "Sub") and -1.6 or 0, 0)
		end
	end

	table.insert(stations, {
		stat = def.stat,
		minX = def.x - 8, maxX = def.x + 8,
		minZ = z - 8, maxZ = z + 8,
	})
end

---------------------------------------------------------------- v2.0: GÜÇ TEZGÂHLARI (Power Bench)
-- Eğitim alanının arkasında ayrı bir sıra. Üstünde durdukça Güç kazanılır (ProgressService).
-- Kilit oyuncuya göre değiştiği için yazıyı istemci günceller (BenchLabel etiketi, "Bench" özniteliği).
local benchZones = {}

local function buildBench(hub, index, def, x, z)
	local folder = Instance.new("Model")
	folder.Name = "PowerBench" .. index
	folder.Parent = hub
	local color = def.Color
	block(folder, "Pad", Vector3.new(16, 0.6, 14), CFrame.new(x, 0.3, z), C.blue, Enum.Material.DiamondPlate)
	decor(folder, "Rim", Vector3.new(16.4, 0.2, 14.4), CFrame.new(x, 0.05, z), color, Enum.Material.SmoothPlastic)
	for _, side in ipairs({ -1, 1 }) do
		local edge = CFrame.new(x + side * 6.9, 0.6, z) * CFrame.Angles(0, math.pi / 2, 0)
		studRow(folder, edge, color, 5, 2.55, 1.65)
	end
	-- arka güç kulesi: kademe yükseldikçe daha uzun ve daha çok halka
	local height = 6 + index * 1.5
	solid(folder, "Pylon", Vector3.new(3, height, 3), CFrame.new(x, height / 2, z + 8.2), C.blue, Enum.Material.SmoothPlastic)
	local rings = def.Pass and 3 or math.min(index, 5)
	for r = 1, rings do
		decor(folder, "Ring", Vector3.new(0.5, 5, 5), CFrame.new(x, 2 + r * (height - 2) / (rings + 1), z + 8.2) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, Transparency = 0.25 })
	end
	local core = decor(folder, "Core", Vector3.new(2.6, 2.6, 2.6), CFrame.new(x, height + 1.6, z + 8.2), color, Enum.Material.Neon, { Shape = Enum.PartType.Ball })
	CollectionService:AddTag(core, "Pulse")
	-- zemindeki ağırlık plakaları (bench hissi)
	for _, dx in ipairs({ -5, 5 }) do
		decor(folder, "Plate", Vector3.new(0.8, 3.2, 3.2), CFrame.new(x + dx, 1.9, z + 4.5), color, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	end
	decor(folder, "Bar", Vector3.new(11, 0.4, 0.4), CFrame.new(x, 1.9, z + 4.5), C.steel, Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })

	local anchor = decor(folder, "LabelAnchor", Vector3.new(1, 1, 1), CFrame.new(x, height + 5, z + 8.2), color, Enum.Material.SmoothPlastic, { Transparency = 1 })
	local bb = billboard(anchor, def.Pass and "PREMIUM" or ("BENCH " .. index), color, 0, UDim2.new(8, 70, 1.4, 16))
	bb.Name = "BenchLabel"
	bb.MaxDistance = 260
	bb.AlwaysOnTop = false
	bb:SetAttribute("Bench", index)
	CollectionService:AddTag(bb, "BenchLabel")

	table.insert(benchZones, { index = index, minX = x - 8, maxX = x + 8, minZ = z - 7, maxZ = z + 7 })
end

function WorldService.BuildBenches(hub)
	local z = Config.BenchRowZ
	block(hub, "BenchFloor", Vector3.new(184, 0.2, 30), CFrame.new(0, 0.1, z + 2), C.navyLight, Enum.Material.Concrete)
	for i, def in ipairs(Config.Benches) do
		buildBench(hub, i, def, Config.BenchX[i], z)
	end
	sign(hub, "POWER BENCHES", Vector3.new(30, 4, 0.5), CFrame.new(0, 16, z + 14), Enum.NormalId.Front, C.navy, C.yellow)
	for _, sx in ipairs({ -13, 13 }) do
		solid(hub, "SignPost", Vector3.new(0.8, 14, 0.8), CFrame.new(sx, 7, z + 14), C.dark, Enum.Material.Metal)
	end
end

function WorldService.BenchAt(position)
	if position.Y > 12 then
		return nil
	end
	for _, s in ipairs(benchZones) do
		if position.X >= s.minX and position.X <= s.maxX and position.Z >= s.minZ and position.Z <= s.maxZ then
			return s.index
		end
	end
	return nil
end

function WorldService.StationAt(position)
	if position.Y > 12 then
		return nil
	end
	for _, s in ipairs(stations) do
		if position.X >= s.minX and position.X <= s.maxX and position.Z >= s.minZ and position.Z <= s.maxZ then
			return s.stat
		end
	end
	return nil
end

local function buildGarageWall(parent, face, width, bricksPerRow, studCount, paletteOffset)
	local palette = {
		Color3.fromRGB(36, 97, 156), C.blue, C.navy, Color3.fromRGB(12, 143, 158),
		C.orange, Color3.fromRGB(46, 116, 184), C.cyan, Color3.fromRGB(22, 113, 138),
	}
	local brickWidth = width / bricksPerRow
	for row = 0, 3 do
		local stagger = row % 2
		for column = 0, bricksPerRow + stagger - 1 do
			local left = math.max(0, (column - stagger * 0.5) * brickWidth)
			local right = math.min(width, (column + 1 - stagger * 0.5) * brickWidth)
			local x = (left + right - width) / 2
			local color = palette[(column + row * 3 + paletteOffset) % #palette + 1]
			decor(parent, "WallBrick", Vector3.new(right - left - 0.28, 6.15, 0.22),
				face * CFrame.new(x, 3.4 + row * 6.4, 0), color, Enum.Material.SmoothPlastic, { CastShadow = false })
		end
	end
	-- Tek çıkıntı sırası üst silmede. Duvarın içinden bakınca kirişlerin altında görünür.
	decor(parent, "WallCap", Vector3.new(width - 3, 0.6, 1.6), face * CFrame.new(0, 23.85, 0.8),
		C.navy, Enum.Material.SmoothPlastic, { CastShadow = false })
	studRow(parent, face * CFrame.new(0, 24.15, 0.8), C.yellow, studCount, width / studCount, 1.5)
end

local function buildGarageDecor(hub, backWall, leftWall, rightWall)
	local garage = Instance.new("Folder")
	garage.Name = "GarageBrickDecor"
	garage.Parent = hub

	local slate = Color3.fromRGB(44, 68, 99)
	local blueGray = Color3.fromRGB(52, 82, 112)
	local teal = Color3.fromRGB(25, 104, 124)
	local blue = Color3.fromRGB(33, 90, 153)
	local floorRows = {
		{ teal, slate, blueGray, blue },
		{ blue, blueGray, slate, teal },
		{ teal, slate, blueGray, blue },
		{ blue, blueGray, slate, teal },
	}
	for row, colors in ipairs(floorRows) do
		for column, color in ipairs(colors) do
			decor(garage, "FloorPlate", Vector3.new(20.7, 0.04, 15.7),
				CFrame.new((column - 2.5) * 21, 0.21, -42 + (row - 1) * 16),
				color, Enum.Material.Plastic, { CastShadow = false })
		end
	end

	buildGarageWall(garage, backWall.CFrame * CFrame.new(0, -13, 1), 81.6, 5, 7, 0)
	buildGarageWall(garage, leftWall.CFrame * CFrame.new(1, -13, 0) * CFrame.Angles(0, math.pi / 2, 0), 63.6, 4, 5, 2)
	buildGarageWall(garage, rightWall.CFrame * CFrame.new(-1, -13, 0) * CFrame.Angles(0, -math.pi / 2, 0), 63.6, 4, 5, 4)

	-- Köşelerde ve raf önlerinde, sürüş koridorunun dışında duran oyuncak tuğlalar.
	for _, brick in ipairs({
		{ x = -28.5, z = -46, angle = -15, color = C.red, size = Vector3.new(7.4, 2.6, 4.2) },
		{ x = 31, z = -44, angle = 20, color = C.yellow, size = Vector3.new(8, 2.9, 4.6) },
		{ x = 31.4, z = -11, angle = -25, color = C.green, size = Vector3.new(7.2, 2.5, 4.3) },
		{ x = -35, z = 7, angle = 28, color = C.orange, size = Vector3.new(6.8, 2.5, 4.1) },
	}) do
		local frame = CFrame.new(brick.x, 0.23 + brick.size.Y / 2, brick.z) * CFrame.Angles(0, math.rad(brick.angle), 0)
		looseBrick(garage, frame, brick.size, brick.color)
	end
end

function WorldService.BuildHub()
	local hub = Instance.new("Folder")
	hub.Name = "Hub"
	hub.Parent = workspace

	block(hub, "Ground", Vector3.new(600, 2, 600), CFrame.new(0, -1, 0), C.grass, Enum.Material.Concrete)
	block(hub, "WorkshopFloor", Vector3.new(84, 0.2, 64), CFrame.new(0, 0.1, -18), Color3.fromRGB(26, 43, 64), Enum.Material.Plastic)
	block(hub, "YardFloor", Vector3.new(180, 0.2, 40), CFrame.new(0, 0.1, 42), Color3.fromRGB(33, 73, 92), Enum.Material.Plastic)

	for _, x in ipairs({ -30, 30 }) do
		decor(hub, "Stripe", Vector3.new(1, 0.05, 60), CFrame.new(x, 0.23, -18), C.yellow, Enum.Material.Plastic, { CastShadow = false })
	end

	local mortar = Color3.fromRGB(28, 58, 89)
	local backWall = solid(hub, "BackWall", Vector3.new(84, 26, 2), CFrame.new(0, 13, -51), mortar)
	local leftWall = solid(hub, "WallL", Vector3.new(2, 26, 64), CFrame.new(-42, 13, -18), mortar)
	local rightWall = solid(hub, "WallR", Vector3.new(2, 26, 64), CFrame.new(42, 13, -18), mortar)
	buildGarageDecor(hub, backWall, leftWall, rightWall)

	for i = 0, 4 do
		decor(hub, "Beam", Vector3.new(84, 1.6, 1.6), CFrame.new(0, 25.5, -46 + i * 14), C.yellow, Enum.Material.SmoothPlastic)
	end

	sign(hub, "BUILD A RESCUE ROBOT!", Vector3.new(56, 7, 0.6), CFrame.new(0, 18, -49.6), Enum.NormalId.Back)
	decor(hub, "SignBacking", Vector3.new(60, 8.2, 0.6), CFrame.new(0, 18, -49.8), C.red, Enum.Material.SmoothPlastic)
	decor(hub, "SignCap", Vector3.new(60, 1.2, 2.8), CFrame.new(0, 22.1, -48.9), C.red, Enum.Material.SmoothPlastic)
	studRow(hub, CFrame.new(0, 22.7, -48.9), C.red, 12, 5, 2.05)

	-- Girişten görülen montaj tezgâhı: askıda robot şasisi ve maşa.
	decor(hub, "AssemblyBench", Vector3.new(19, 1, 7), CFrame.new(0, 3, -44), C.cyan, Enum.Material.SmoothPlastic)
	for _, x in ipairs({ -7, 7 }) do
		decor(hub, "BenchFoot", Vector3.new(2, 2.5, 5), CFrame.new(x, 1.25, -44), C.dark, Enum.Material.Metal)
	end
	decor(hub, "PrototypeBody", Vector3.new(8, 3.2, 4), CFrame.new(0, 6, -44), C.orange, Enum.Material.SmoothPlastic)
	decor(hub, "PrototypeVisor", Vector3.new(5, 0.65, 0.25), CFrame.new(0, 6.6, -41.9), C.cyan, Enum.Material.Neon)
	decor(hub, "HoistCable", Vector3.new(0.25, 12, 0.25), CFrame.new(0, 18, -46), C.steel, Enum.Material.Metal)
	decor(hub, "HoistBar", Vector3.new(9, 0.8, 1), CFrame.new(0, 12, -46), C.yellow, Enum.Material.Metal)
	for _, x in ipairs({ -4, 4 }) do
		decor(hub, "HoistJaw", Vector3.new(0.8, 4, 1), CFrame.new(x, 10, -46), C.yellow, Enum.Material.Metal)
	end
	for _, x in ipairs({ -22, 22 }) do
		local lamp = decor(hub, "TaskLight", Vector3.new(14, 0.4, 1), CFrame.new(x, 24.5, -32), Color3.fromRGB(255, 220, 165), Enum.Material.Neon)
		local light = Instance.new("SurfaceLight")
		light.Face = Enum.NormalId.Bottom
		light.Color = lamp.Color
		light.Range = 30
		light.Brightness = 0.9
		light.Parent = lamp
	end

	for _, x in ipairs({ -24, 24 }) do
		local screen = decor(hub, "HoloScreen", Vector3.new(14, 7, 0.2), CFrame.new(x, 8, -49.8),
			Color3.fromRGB(18, 163, 195), Enum.Material.SmoothPlastic, { Transparency = 0.25 })
		local light = Instance.new("PointLight")
		light.Color = C.cyan
		light.Range = 14
		light.Brightness = 0.65
		light.Parent = screen
	end

	-- tezgâhlar ve raflar (dekor)
	for i = 0, 2 do
		local z = -40 + i * 16
		solid(hub, "Workbench", Vector3.new(6, 3.5, 10), CFrame.new(-36, 1.75, z), C.steel, Enum.Material.Metal)
		decor(hub, "BenchTop", Vector3.new(6.2, 0.3, 10.2), CFrame.new(-36, 3.6, z), C.orange, Enum.Material.SmoothPlastic)
		solid(hub, "Rack", Vector3.new(4, 10, 12), CFrame.new(38, 5, z), C.dark, Enum.Material.Metal)
		for s = 0, 2 do
			decor(hub, "Crate", Vector3.new(3, 2, 3), CFrame.new(38, 2 + s * 3.2, z - 3 + (s % 2) * 5), s == 1 and C.yellow or C.orange, Enum.Material.SmoothPlastic)
		end
	end

	sign(hub, "TRAINING YARD", Vector3.new(30, 4, 0.5), CFrame.new(0, 12, 63), Enum.NormalId.Front, C.navy, C.cyan)
	for _, x in ipairs({ -13, 13 }) do
		solid(hub, "SignPost", Vector3.new(0.8, 10, 0.8), CFrame.new(x, 5, 63), C.dark, Enum.Material.Metal)
	end
	local yardTeal = Color3.fromRGB(47, 113, 124)
	local yardBlue = Color3.fromRGB(54, 97, 131)
	for index, def in ipairs(STATION_DEFS) do
		decor(hub, "YardPlate", Vector3.new(29.6, 0.04, 39.6), CFrame.new(def.x, 0.21, 42),
			index % 2 == 1 and yardTeal or yardBlue, Enum.Material.Plastic, { CastShadow = false })
		buildStation(hub, def)
	end
	WorldService.BuildBenches(hub)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "GarageSpawn"
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(0, 0.5, -10)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = C.orange
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = hub

	WorldService.HomeCFrame = CFrame.new(0, 5, -4)
	return hub
end

---------------------------------------------------------------- Kurtarılacak küçük robot
function WorldService.MakeStrandedRobot(parent, position, rng, index, botId)
	local palette = {
		Color3.fromRGB(120, 210, 255), Color3.fromRGB(255, 120, 150),
		Color3.fromRGB(170, 255, 140), Color3.fromRGB(255, 220, 110), Color3.fromRGB(200, 160, 255),
	}
	local color = palette[(index - 1) % #palette + 1]
	local model = Instance.new("Model")
	model.Name = "StrandedRobot" .. index
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local tilt = CFrame.Angles(math.rad(rng:NextInteger(-20, 20)), math.rad(rng:NextInteger(0, 359)), math.rad(rng:NextInteger(-25, 25)))
	local base = CFrame.new(position + Vector3.new(0, 1.3, 0)) * tilt

	-- v2.0: robotun kendi modeli (Config.Bots / BotModels). Yoksa eski genel model.
	local body, beacon
	if botId and BotModels then
		local origin = CFrame.new(position + Vector3.new(0, 0.35, 0)) * tilt
		local ok = pcall(BotModels.Build, botId, function(name, size, x, y, z, pcolor, material, rot, shape)
			return decor(model, name, size, origin * CFrame.new(x, y, z) * (rot or CFrame.new()), pcolor, material, shape and { Shape = shape } or nil)
		end)
		body = ok and model:FindFirstChild("Body")
		beacon = ok and model:FindFirstChild("Beacon")
		if not (body and beacon and model:FindFirstChild("Visor")) then
			model:ClearAllChildren()
			body, beacon = nil, nil
		end
	end
	if not body then
		body = decor(model, "Body", Vector3.new(2, 1.8, 1.8), base, color, Enum.Material.SmoothPlastic)
		decor(model, "Head", Vector3.new(1.6, 1.2, 1.4), base * CFrame.new(0, 1.55, 0), Color3.fromRGB(235, 238, 245), Enum.Material.SmoothPlastic)
		decor(model, "Visor", Vector3.new(1.2, 0.45, 0.1), base * CFrame.new(0, 1.6, -0.72), Color3.fromRGB(30, 35, 50), Enum.Material.SmoothPlastic)
		decor(model, "EyeL", Vector3.new(0.22, 0.22, 0.05), base * CFrame.new(-0.3, 1.62, -0.78), C.cyan, Enum.Material.Neon)
		decor(model, "EyeR", Vector3.new(0.22, 0.22, 0.05), base * CFrame.new(0.3, 1.62, -0.78), C.cyan, Enum.Material.Neon)
		decor(model, "Antenna", Vector3.new(0.12, 0.9, 0.12), base * CFrame.new(0, 2.6, 0), C.dark, Enum.Material.Metal)
		beacon = decor(model, "Beacon", Vector3.new(0.45, 0.45, 0.45), base * CFrame.new(0, 3.15, 0), Color3.fromRGB(255, 60, 60), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
		for _, x in ipairs({ -1.15, 1.15 }) do
			decor(model, "Arm", Vector3.new(0.3, 1.2, 0.3), base * CFrame.new(x, -0.1, 0) * CFrame.Angles(0, 0, x > 0 and -0.5 or 0.5), Color3.fromRGB(200, 205, 215), Enum.Material.SmoothPlastic)
		end
	end
	body.CanQuery = true -- görüş hattı ışını robotu bulabilsin
	CollectionService:AddTag(beacon, "SOSBeacon")

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 70, 70)
	light.Range = 12
	light.Brightness = 2
	light.Parent = beacon

	local bb = Instance.new("BillboardGui")
	bb.Name = "Tag"
	bb.Size = UDim2.fromOffset(90, 34)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 5.2, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 300
	bb.LightInfluence = 0
	bb.Adornee = body
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Text = "SOS!"
	label.TextColor3 = Color3.fromRGB(255, 70, 70)
	label.TextStrokeTransparency = 0.2
	label.Parent = bb
	bb.Parent = body

	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") and p ~= body then
			local w = Instance.new("WeldConstraint")
			w.Part0 = body
			w.Part1 = p
			w.Parent = p
		end
	end
	model.PrimaryPart = body
	model.Parent = parent
	return model, body
end

---------------------------------------------------------------- Engel türleri
local function addZone(zones, kind, origin, cx, cz, sx, sz)
	table.insert(zones, {
		kind = kind,
		minX = origin.X + cx - sx / 2, maxX = origin.X + cx + sx / 2,
		minZ = origin.Z + cz - sz / 2, maxZ = origin.Z + cz + sz / 2,
	})
end

local function addRubbleBed(folder, origin, cx, cz, sx, sz, rng, zones, chunks)
	decor(folder, "RubbleBed", Vector3.new(sx, 0.2, sz), CFrame.new(origin + Vector3.new(cx, 0.1, cz)), C.rubble, Enum.Material.SmoothPlastic)
	for _ = 1, chunks do
		local px = cx + (rng:NextNumber() - 0.5) * (sx - 2)
		local pz = cz + (rng:NextNumber() - 0.5) * (sz - 2)
		local s = rng:NextNumber(0.6, 1.4)
		-- yassı moloz: robot üstünden geçer, görsel olarak da gömülü durur
		decor(folder, "Gravel", Vector3.new(s, s * 0.35, s * rng:NextNumber(0.7, 1.3)),
			CFrame.new(origin + Vector3.new(px, 0.2 + s * 0.1, pz)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6.28), rng:NextNumber(-0.3, 0.3)),
			BRICK_COLORS[rng:NextInteger(1, 4)], Enum.Material.SmoothPlastic)
	end
	local pile = CFrame.new(origin + Vector3.new(cx + math.min(sx / 3, 23), 0.75, cz + sz / 4))
	looseBrick(folder, pile * CFrame.Angles(0, 0.33, 0), Vector3.new(4.6, 1.2, 2.7), C.red)
	looseBrick(folder, pile * CFrame.new(-0.35, 1.1, 0.1) * CFrame.Angles(0, -0.28, 0),
		Vector3.new(3.2, 1, 1.9), C.yellow)
	addZone(zones, "Rubble", origin, cx, cz, sx, sz)
end

-- Tepe: üstü düz platform, dört yanı verilen açıda rampa. Robot ancak tırmanma açısı yeterse çıkar.
local PLATEAU_TOP = 20
local PLATEAU_H = 6
local function buildPlateau(folder, center, slope, color)
	local L = PLATEAU_H / math.tan(math.rad(slope))
	local half = PLATEAU_TOP / 2
	block(folder, "Plateau", Vector3.new(PLATEAU_TOP, PLATEAU_H, PLATEAU_TOP), CFrame.new(center + Vector3.new(0, PLATEAU_H / 2, 0)), color, Enum.Material.Concrete)
	local y = PLATEAU_H / 2
	-- WedgePart: yüksek kenar +Z'de. Her rampanın yüksek kenarı platforma bakar.
	local sides = {
		{ CFrame.new(center + Vector3.new(0, y, -half - L / 2)), 0 },
		{ CFrame.new(center + Vector3.new(0, y, half + L / 2)), math.pi },
		{ CFrame.new(center + Vector3.new(-half - L / 2, y, 0)), math.pi / 2 },
		{ CFrame.new(center + Vector3.new(half + L / 2, y, 0)), -math.pi / 2 },
	}
	for _, s in ipairs(sides) do
		wedge(folder, "Ramp", Vector3.new(PLATEAU_TOP, PLATEAU_H, L), s[1] * CFrame.Angles(0, s[2], 0), color, Enum.Material.Concrete)
	end
	-- uyarı şeritleri (dikliği renkle anlatır)
	decor(folder, "TopStripe", Vector3.new(PLATEAU_TOP + 0.1, 0.4, PLATEAU_TOP + 0.1), CFrame.new(center + Vector3.new(0, PLATEAU_H - 0.15, 0)), C.yellow, Enum.Material.SmoothPlastic)
	local anchor = decor(folder, "SlopeLabel", Vector3.new(1, 1, 1), CFrame.new(center + Vector3.new(0, PLATEAU_H + 6, 0)), C.yellow, Enum.Material.SmoothPlastic, { Transparency = 1 })
	billboard(anchor, "CLIMB " .. slope .. "°", C.yellow, 0, nil, "need_climb", slope)
	return center + Vector3.new(0, PLATEAU_H, 0), L
end

-- Çökmüş oda: dört duvar, güvenli bölgeye bakan kapıyı enkaz kapatıyor
local function buildRoom(folder, center, power, wallColor)
	local half, h, t, door = 12, 10, 2, 9
	solid(folder, "RoomWall", Vector3.new(24 + t, h, t), CFrame.new(center + Vector3.new(0, h / 2, -half)), wallColor, Enum.Material.SmoothPlastic)
	solid(folder, "RoomWall", Vector3.new(t, h, 24), CFrame.new(center + Vector3.new(-half, h / 2, 0)), wallColor, Enum.Material.SmoothPlastic)
	solid(folder, "RoomWall", Vector3.new(t, h, 24), CFrame.new(center + Vector3.new(half, h / 2, 0)), wallColor, Enum.Material.SmoothPlastic)
	local seg = (24 + t - door) / 2
	local left = solid(folder, "RoomWall", Vector3.new(seg, h, t), CFrame.new(center + Vector3.new(-half - t / 2 + seg / 2, h / 2, half)), wallColor, Enum.Material.SmoothPlastic)
	local right = solid(folder, "RoomWall", Vector3.new(seg, h, t), CFrame.new(center + Vector3.new(half + t / 2 - seg / 2, h / 2, half)), wallColor, Enum.Material.SmoothPlastic)
	decor(folder, "Lintel", Vector3.new(door, 2, t), CFrame.new(center + Vector3.new(0, h - 1, half)), C.yellow, Enum.Material.SmoothPlastic)
	for _, wall in ipairs({ left, right }) do
		studRow(folder, wall.CFrame * CFrame.new(0, h / 2, 0), wallColor, 3, 2.6, 1.35)
	end

	local debris = Instance.new("Model")
	debris.Name = "Debris"
	local main = solid(debris, "DebrisBlock", Vector3.new(door + 0.4, 7, 3), CFrame.new(center + Vector3.new(0, 3.5, half + 0.5)) * CFrame.Angles(0, 0, math.rad(4)), C.red, Enum.Material.SmoothPlastic)
	local slab = solid(debris, "DebrisSlab", Vector3.new(5, 2.4, 3.4), CFrame.new(center + Vector3.new(-1.5, 7.4, half + 0.6)) * CFrame.Angles(0, 0.2, math.rad(-12)), C.cyan, Enum.Material.SmoothPlastic)
	solid(debris, "DebrisBeam", Vector3.new(11, 1.2, 1.2), CFrame.new(center + Vector3.new(0.5, 2, half + 2.2)) * CFrame.Angles(0, 0, math.rad(18)), C.orange, Enum.Material.SmoothPlastic)
	studRow(debris, slab.CFrame * CFrame.new(0, slab.Size.Y / 2, 0), slab.Color, 2, 2.35, 1.65)
	debris.PrimaryPart = main
	debris.Parent = folder
	billboard(main, "POWER " .. power, C.red, 6.5, nil, "need_power_req", power)
	return center, debris
end

-- Ada: derin su havuzu, ortada kara parçası. Sınır yalnız yüzdürücüsüz robotu durdurur.
local function buildIsland(folder, center, zones, origin)
	local size, isl = 56, 16
	decor(folder, "DeepWater", Vector3.new(size, 1.6, size), CFrame.new(center + Vector3.new(0, 0.7, 0)), C.deep, Enum.Material.Glass, { Transparency = 0.25 })
	block(folder, "Island", Vector3.new(isl, 1.2, isl), CFrame.new(center + Vector3.new(0, 0.6, 0)), C.grass, Enum.Material.Grass)
	local walls = {
		{ Vector3.new(size, 10, 1), Vector3.new(0, 5, -size / 2) },
		{ Vector3.new(size, 10, 1), Vector3.new(0, 5, size / 2) },
		{ Vector3.new(1, 10, size), Vector3.new(-size / 2, 5, 0) },
		{ Vector3.new(1, 10, size), Vector3.new(size / 2, 5, 0) },
	}
	for _, w in ipairs(walls) do
		block(folder, "DeepBarrier", w[1], CFrame.new(center + w[2]), C.deep, Enum.Material.SmoothPlastic, {
			Transparency = 1, CanQuery = false, CollisionGroup = "DeepBarrier",
		})
	end
	-- kenarda şamandıra halatı: sınırın nerede olduğunu gösterir
	for i = -3, 3 do
		for _, side in ipairs({ { i * 8, -size / 2 }, { i * 8, size / 2 }, { -size / 2, i * 8 }, { size / 2, i * 8 } }) do
			decor(folder, "Buoy", Vector3.new(1.2, 1.2, 1.2), CFrame.new(center + Vector3.new(side[1], 1.6, side[2])), C.orange, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Ball })
		end
	end
	local anchor = decor(folder, "DeepLabel", Vector3.new(1, 1, 1), CFrame.new(center + Vector3.new(0, 9, 0)), C.cyan, Enum.Material.SmoothPlastic, { Transparency = 1 })
	billboard(anchor, "DEEP WATER - FLOATS", C.cyan, 0, UDim2.fromOffset(260, 44), "deep_water")
	table.insert(zones, 1, {
		kind = "Deep",
		minX = center.X - size / 2, maxX = center.X + size / 2,
		minZ = center.Z - size / 2, maxZ = center.Z + size / 2,
	})
	return center + Vector3.new(0, 1.2, 0)
end

---------------------------------------------------------------- Görev haritaları
-- Silüetler sınır duvarının dışındadır. Arena klasörü silindiğinde dekor da kaldırılır.
local function ruinedSkyline(folder, origin)
	local back = -Config.ArenaHalf - 10
	for i, floors in ipairs({ 3, 5, 2, 4 }) do
		local x = (i - 2.5) * 54
		local height = floors * 6
		local frame = CFrame.new(origin + Vector3.new(x, 0, back))
		local color = BRICK_COLORS[i]
		local trim = i == 3 and C.orange or C.yellow
		for _, side in ipairs({ -11, 11 }) do
			local top = height + (side < 0 and 7 or 2)
			decor(folder, "BrokenPier", Vector3.new(2, top, 6), frame * CFrame.new(side, top / 2, 0), color, Enum.Material.SmoothPlastic)
			studRow(folder, frame * CFrame.new(side, top, 0) * CFrame.Angles(0, math.pi / 2, 0), color, 2, 2.7, 1.55)
		end
		for floor = 1, floors do
			decor(folder, "ExposedFloor", Vector3.new(24, 1.2, 8), frame * CFrame.new(0, floor * 6, 0),
				floor % 2 == 0 and color or trim, Enum.Material.SmoothPlastic)
			decor(folder, "WallBrick", Vector3.new(4.5, 4.8, 5), frame * CFrame.new(floor % 2 == 0 and -4 or 3, floor * 6 - 3, 0),
				color, Enum.Material.SmoothPlastic)
		end
		decor(folder, "TwistedGirder", Vector3.new(16, 1, 1), frame * CFrame.new(-3, height + 4, 0) * CFrame.Angles(0, 0, -0.28), trim, Enum.Material.SmoothPlastic)
		looseBrick(folder, frame * CFrame.new(-8, height + 5.4, 0) * CFrame.Angles(0, 0, -0.28),
			Vector3.new(6.2, 2.1, 4.6), color)
	end
end

local function floodLandmarks(folder, origin)
	local frame = CFrame.new(origin + Vector3.new(-54, 0, -Config.ArenaHalf - 12))
	for _, x in ipairs({ -5, 5 }) do
		for _, z in ipairs({ -5, 5 }) do
			decor(folder, "TowerLeg", Vector3.new(1, 28, 1), frame * CFrame.new(x, 14, z), C.red, Enum.Material.SmoothPlastic)
		end
	end
	decor(folder, "Reservoir", Vector3.new(13, 18, 18), frame * CFrame.new(0, 33, 0) * STUD_ROTATION, C.cyan, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	decor(folder, "TankRim", Vector3.new(1, 19, 19), frame * CFrame.new(0, 40, 0) * STUD_ROTATION, C.yellow, Enum.Material.SmoothPlastic, { Shape = Enum.PartType.Cylinder })
	for _, z in ipairs({ -3.2, 3.2 }) do
		studRow(folder, frame * CFrame.new(0, 40.5, z), C.yellow, 3, 5, 3.3)
	end
	for _, x in ipairs({ -94, 94 }) do
		local gauge = CFrame.new(origin + Vector3.new(x, 0, 46))
		decor(folder, "FloodGauge", Vector3.new(2, 9, 0.6), gauge * CFrame.new(0, 4.5, 0), C.yellow, Enum.Material.SmoothPlastic)
		for tick = 1, 4 do
			decor(folder, "DepthMark", Vector3.new(1.3, 0.32, 0.1), gauge * CFrame.new(-0.3, tick * 2, 0.35), C.navy, Enum.Material.SmoothPlastic)
		end
	end
end

local function scatterBricks(folder, origin, locations)
	for i, location in ipairs(locations) do
		local cf = CFrame.new(origin + Vector3.new(location[1], location[2], location[3]))
		looseBrick(folder, cf * CFrame.Angles(0, location[4], 0), Vector3.new(3.8, 1.5, 2.3), BRICK_COLORS[i])
	end
end

local function brickPile(folder, frame, baseColor, topColor)
	decor(folder, "LooseBrick", Vector3.new(10.5, 2.8, 6.2), frame * CFrame.new(0, 1.4, 0), baseColor,
		Enum.Material.SmoothPlastic, { Reflectance = 0.05 })
	looseBrick(folder, frame * CFrame.new(-0.8, 3.85, 0.2) * CFrame.Angles(0, -0.23, 0),
		Vector3.new(7.5, 2.1, 4.3), topColor)
	looseBrick(folder, frame * CFrame.new(5.4, 1.05, 3.3) * CFrame.Angles(0, 0.64, 0.16),
		Vector3.new(4.9, 1.45, 2.8), C.yellow)
end

-- Hücreler yakından uzağa sıralı; zor robotlar uzak hücrelere düşer.
local LAYOUTS = {
	rubble_run = {
		floor = C.concrete, floorMat = Enum.Material.Concrete, wall = C.blue, roomWall = C.blue,
		cells = {
			Vector3.new(0, 0, 40), Vector3.new(-75, 0, 40), Vector3.new(75, 0, 40),
			Vector3.new(0, 0, -20), Vector3.new(-75, 0, -20), Vector3.new(75, 0, -20),
			Vector3.new(0, 0, -80), Vector3.new(-75, 0, -80), Vector3.new(75, 0, -80),
		},
		build = function(folder, origin, rng, zones)
			addRubbleBed(folder, origin, 0, 78, 250, 10, rng, zones, 40)
			ruinedSkyline(folder, origin)
			scatterBricks(folder, origin, {
				{ -27, 0.75, 83, -0.4 }, { 17, 0.75, 90, 0.7 }, { -55, 0.75, 56, 0.2 },
				{ 58, 0.75, 51, -0.6 }, { -24, 0.75, -31, 0.8 }, { 32, 0.75, -97, -0.2 },
			})
			brickPile(folder, CFrame.new(origin + Vector3.new(-22, 0, 66)) * CFrame.Angles(0, -0.24, 0), C.blue, C.red)
			brickPile(folder, CFrame.new(origin + Vector3.new(53, 0, 28)) * CFrame.Angles(0, 0.55, 0), C.red, C.cyan)
			brickPile(folder, CFrame.new(origin + Vector3.new(-103, 0, -53)) * CFrame.Angles(0, -0.6, 0), C.green, C.blue)
			-- makineler ve kolonlar: katı, robot gövdesi çarpar
			local machines = {
				{ -37, 10, 9, 7, 8 }, { 37, 10, 9, 7, 8 }, { -37, -50, 9, 7, 8 }, { 37, -50, 9, 7, 8 },
				{ 0, 10, 7, 5, 6 }, { 0, -50, 7, 5, 6 },
			}
			for i, m in ipairs(machines) do
				solid(folder, "Machine", Vector3.new(m[3], m[4], m[5]), CFrame.new(origin + Vector3.new(m[1], m[4] / 2, m[2])) * CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), 0), BRICK_COLORS[i], Enum.Material.SmoothPlastic)
				decor(folder, "Stripe", Vector3.new(m[3] + 0.1, 0.6, m[5] + 0.1), CFrame.new(origin + Vector3.new(m[1], m[4] * 0.7, m[2])), C.yellow, Enum.Material.SmoothPlastic)
			end
			for _, p in ipairs({ { -118, -118 }, { 118, -118 }, { -118, 10 }, { 118, 10 }, { -118, 70 }, { 118, 70 } }) do
				solid(folder, "Column", Vector3.new(4, 22, 4), CFrame.new(origin + Vector3.new(p[1], 11, p[2])), C.cyan, Enum.Material.SmoothPlastic)
			end
			-- devrik kütük/kirişler: alçak (0.9), robot üstünden geçer
			for _, b in ipairs({ { -40, 62, 0.3 }, { 45, 62, -0.5 }, { 0, -110, 0.1 } }) do
				block(folder, "FallenBeam", Vector3.new(20, 0.9, 0.9), CFrame.new(origin + Vector3.new(b[1], 0.45, b[2])) * CFrame.Angles(0, b[3], 0), C.orange, Enum.Material.Metal)
			end
		end,
	},
	flood_zone = {
		floor = C.asphalt, floorMat = Enum.Material.Asphalt, wall = C.cyan, roomWall = C.green,
		cells = {
			Vector3.new(0, 0, 40), Vector3.new(-80, 0, 40), Vector3.new(80, 0, 40),
			Vector3.new(0, 0, -25), Vector3.new(-80, 0, -25), Vector3.new(80, 0, -25),
			Vector3.new(0, 0, -90), Vector3.new(-80, 0, -90), Vector3.new(80, 0, -90),
		},
		build = function(folder, origin, rng, zones)
			-- sığ su bütün sokakları kaplar (girişteki yol kuru)
			floodLandmarks(folder, origin)
			decor(folder, "Water", Vector3.new(256, 1.2, 178), CFrame.new(origin + Vector3.new(0, 0.5, -38)), C.water, Enum.Material.Glass, { Transparency = 0.4 })
			addZone(zones, "Water", origin, 0, -38, 256, 178)
			scatterBricks(folder, origin, {
				{ -25, 0.75, 71, 0.42 }, { 24, 0.75, 58, -0.6 }, { -54, 1.4, 39, -0.25 },
				{ 58, 1.4, 33, 0.7 }, { -73, 1.4, -62, 0.5 }, { 46, 1.4, -101, -0.35 },
			})
			brickPile(folder, CFrame.new(origin + Vector3.new(-32, 0, 54)) * CFrame.Angles(0, 0.42, 0), C.cyan, C.red)
			brickPile(folder, CFrame.new(origin + Vector3.new(107, 0, -33)) * CFrame.Angles(0, -0.36, 0), C.blue, C.green)
			for i, h in ipairs({ { -122, -60 }, { -122, 5 }, { 122, -60 }, { 122, 5 }, { -40, -122 }, { 40, -122 } }) do
				local height = rng:NextInteger(14, 24)
				local trim = BRICK_COLORS[i % #BRICK_COLORS + 1]
				solid(folder, "House", Vector3.new(14, height, 14), CFrame.new(origin + Vector3.new(h[1], height / 2, h[2])), BRICK_COLORS[i], Enum.Material.SmoothPlastic)
				decor(folder, "Roof", Vector3.new(15, 1.2, 15), CFrame.new(origin + Vector3.new(h[1], height + 0.6, h[2])), trim, Enum.Material.SmoothPlastic)
				studRow(folder, CFrame.new(origin + Vector3.new(h[1], height + 1.2, h[2] + 4)), trim, 3, 4.3, 2.7)
				for _, x in ipairs({ -3.3, 3.3 }) do
					decor(folder, "Window", Vector3.new(3.8, 4.2, 0.2),
						CFrame.new(origin + Vector3.new(h[1] + x, height * 0.68, h[2] + 7)), C.navy, Enum.Material.SmoothPlastic)
				end
			end
			for _, c in ipairs({ { -40, 8, 0.3 }, { 40, 8, 1.4 }, { -40, -58, 2.2 }, { 40, -58, 0.1 } }) do
				solid(folder, "Car", Vector3.new(5, 3, 9), CFrame.new(origin + Vector3.new(c[1], 1.5, c[2])) * CFrame.Angles(0, c[3], 0), Color3.fromRGB(rng:NextInteger(60, 230), rng:NextInteger(60, 230), rng:NextInteger(60, 230)), Enum.Material.SmoothPlastic)
			end
			for _, z in ipairs({ -60, 5, 70 }) do
				for _, x in ipairs({ -110, 110 }) do
					solid(folder, "LampPost", Vector3.new(0.8, 12, 0.8), CFrame.new(origin + Vector3.new(x, 6, z)), C.dark, Enum.Material.Metal)
					decor(folder, "Lamp", Vector3.new(2, 0.8, 2), CFrame.new(origin + Vector3.new(x, 12.4, z)), C.yellow, Enum.Material.Neon)
				end
			end
		end,
	},
}

-- Görev alanı kurar. spec: Config.MissionSpec sonucu
function WorldService.BuildArena(missionId, origin, owner, spec)
	local layout = LAYOUTS[missionId]
	local mission = Config.Missions[missionId]
	local rng = Random.new()
	local H = Config.ArenaHalf
	local folder = Instance.new("Folder")
	folder.Name = "Arena_" .. owner.UserId .. "_" .. missionId

	block(folder, "Floor", Vector3.new(H * 2, 2, H * 2), CFrame.new(origin + Vector3.new(0, -1, 0)), layout.floor, layout.floorMat)
	local walls = {
		{ Vector3.new(H * 2 + 4, 14, 2), Vector3.new(0, 7, -H - 1) },
		{ Vector3.new(H * 2 + 4, 14, 2), Vector3.new(0, 7, H + 1) },
		{ Vector3.new(2, 14, H * 2 + 4), Vector3.new(-H - 1, 7, 0) },
		{ Vector3.new(2, 14, H * 2 + 4), Vector3.new(H + 1, 7, 0) },
	}
	for _, w in ipairs(walls) do
		solid(folder, "Wall", w[1], CFrame.new(origin + w[2]), layout.wall, Enum.Material.SmoothPlastic)
		decor(folder, "WallStripe", w[1] + Vector3.new(0.2, -12.6, 0.2), CFrame.new(origin + w[2] + Vector3.new(0, 5.5, 0)), C.orange, Enum.Material.SmoothPlastic)
	end

	local zones = {}
	layout.build(folder, origin, rng, zones)

	-- Robot yerleri: her robot bir hücreye, türüne göre engelle
	local spots = {}
	local debrisList = {}
	local cellIndex = 0
	local pendingPair = nil
	for i, kind in ipairs(spec.types) do
		if pendingPair and kind == "open" then
			spots[i] = { position = pendingPair + Vector3.new(6, 0, 2), kind = kind }
			pendingPair = nil
		else
			pendingPair = nil
			cellIndex = cellIndex + 1
			local cellOffset = layout.cells[cellIndex]
			local cell = origin + cellOffset
			local pos
			if kind == "plateau" then
				pos = buildPlateau(folder, cell, spec.slope, missionId == "flood_zone" and C.dirt or C.rubble)
			elseif kind == "room" then
				local center, debris = buildRoom(folder, cell, spec.power, layout.roomWall)
				pos = center
				table.insert(debrisList, { model = debris, power = spec.power, position = debris.PrimaryPart.Position })
			elseif kind == "island" then
				pos = buildIsland(folder, cell, zones, origin)
			else
				pos = cell + Vector3.new(rng:NextNumber(-4, 0), 0, rng:NextNumber(-4, 4))
				if spec.pairs then
					pendingPair = pos
				end
				if missionId == "rubble_run" then
					addRubbleBed(folder, origin, cellOffset.X, cellOffset.Z, 30, 26, rng, zones, 14)
				end
			end
			spots[i] = { position = pos, kind = kind }
		end
	end

	-- Güvenli bölge
	local padCenter = origin + Vector3.new(0, 0, H - 16)
	decor(folder, "SafeZone", Vector3.new(30, 0.3, 18), CFrame.new(padCenter + Vector3.new(0, 0.15, 0)), C.green, Enum.Material.Neon, { Transparency = 0.25 })
	sign(folder, "SAFE ZONE", Vector3.new(20, 4, 0.5), CFrame.new(padCenter + Vector3.new(0, 9, 9)), Enum.NormalId.Front, C.navy, C.green)
	for _, x in ipairs({ -9, 9 }) do
		solid(folder, "SignPost", Vector3.new(0.8, 7, 0.8), CFrame.new(padCenter + Vector3.new(x, 3.5, 9)), C.dark, Enum.Material.Metal)
	end
	local deliverPoint = decor(folder, "DeliverPoint", Vector3.new(1, 1, 1), CFrame.new(padCenter + Vector3.new(0, 2.5, 0)), C.green, Enum.Material.SmoothPlastic, { Transparency = 1 })

	sign(folder, mission.Name .. "  LV " .. spec.level, Vector3.new(40, 5, 0.5), CFrame.new(origin + Vector3.new(0, 10, -H)), Enum.NormalId.Back, C.navy, C.yellow)

	folder.Parent = workspace
	return {
		folder = folder,
		origin = origin,
		padCenter = padCenter,
		deliverPoint = deliverPoint,
		spawnCFrame = CFrame.lookAt(origin + Vector3.new(0, 5, H - 32), origin + Vector3.new(0, 5, 0)),
		spots = spots,
		debris = debrisList,
		zones = zones,
		rng = rng,
	}
end

function WorldService.ZoneAt(arena, position)
	for _, z in ipairs(arena.zones) do
		if position.X >= z.minX and position.X <= z.maxX and position.Z >= z.minZ and position.Z <= z.maxZ then
			return z.kind
		end
	end
	return nil
end

-- Enkazı parçalayıp savurur (görsel), sonra siler
function WorldService.BreakDebris(model)
	local TweenService = game:GetService("TweenService")
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanQuery = false
			local dir = Vector3.new(math.random() - 0.5, 0.6, math.random() + 0.3).Unit
			TweenService:Create(p, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				CFrame = p.CFrame * CFrame.Angles(math.random() * 2, math.random() * 2, 0) + dir * 9,
				Transparency = 1,
				Size = p.Size * 0.5,
			}):Play()
		elseif p:IsA("BillboardGui") then
			p:Destroy()
		end
	end
	task.delay(0.8, function()
		model:Destroy()
	end)
end

return WorldService

-- WorldService: garajı, güç tezgâhlarını ve Mars bölgelerini kodla kurar.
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

local WorldService = { Charge = function() end }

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
	local bb = billboard(anchor, def.Pass and "PREMIUM" or ("BENCH " .. index), color, 1.5, UDim2.new(8, 70, 1.4, 16))
	bb.Name = "BenchLabel"
	bb.MaxDistance = 90
	bb.AlwaysOnTop = false
	bb:SetAttribute("Bench", index)
	CollectionService:AddTag(bb, "BenchLabel")

	local charge = Instance.new("ProximityPrompt")
	charge.ActionText = "Charge • 10s"
	charge:SetAttribute("ActionKey", "bench_charge")
	charge.ObjectText = "Rebirth " .. index
	charge.HoldDuration = 0.45
	charge.MaxActivationDistance = 10
	charge.RequiresLineOfSight = false
	charge.Parent = folder.Pad
	charge.Triggered:Connect(function(player)
		WorldService.Charge(player, index)
	end)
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

	-- Garajdaki ortak önizleme. Görev seçilince oyuncunun kendi aracı kullanılır.
	local rover = Instance.new("Model")
	rover.Name = "MarsShuttle"
	local bay = CFrame.new(10, 0.24, -27) * CFrame.Angles(0, math.rad(125), 0)
	local tanks = require(Shared:WaitForChild("TankModels"))
	tanks.Build("starter", { drive = "road_wheels", paint = C.orange, paintMaterial = Enum.Material.SmoothPlastic },
		function(name, size, x, y, z, color, material, rot, shape)
			return decor(rover, name, size, bay * CFrame.new(x,y,z) * (rot or CFrame.new()), color, material, shape and { Shape = shape } or nil)
		end)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "MarsBoard"
	prompt:SetAttribute("ActionKey", "missions")
	prompt.ActionText = "Missions"
	prompt.ObjectText = "MARS"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 12
	prompt.Parent = rover.Chassis
	rover.Parent = hub
	for _, x in ipairs({1,17}) do
		decor(hub, "BayLight", Vector3.new(0.3,0.08,12), CFrame.new(x,0.27,-27), C.cyan, Enum.Material.Neon)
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

	WorldService.HomeCFrame = CFrame.new(0, 5, -10)
	return hub
end

---------------------------------------------------------------- Kurtarılacak küçük robot
function WorldService.MakeStrandedRobot(parent, position, rng, index, botId)
	local palette = {
		Color3.fromRGB(120, 210, 255), Color3.fromRGB(255, 120, 150),
		Color3.fromRGB(170, 255, 140), Color3.fromRGB(255, 220, 110), Color3.fromRGB(200, 160, 255),
	}
	local color = palette[1]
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
	billboard(anchor, "CLIMB " .. slope .. "°", C.yellow, 6, UDim2.fromOffset(120, 26), "need_climb", slope).MaxDistance = 68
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
-- Katmanlı bazalt sırtları ve araştırma kubbeleri. Fizik ve görev yolları değişmez.
local function marsHorizon(folder, origin)
	local rng = Random.new(703)
	local rock = Color3.fromRGB(139, 56, 39)
	local ochre = Color3.fromRGB(217, 109, 58)
	local chalk = Color3.fromRGB(246, 218, 181)
	for side = 0, 3 do
		local edge = CFrame.new(origin) * CFrame.Angles(0, side * math.pi / 2, 0)
		for i = -4, 4 do
			local h = rng:NextInteger(21, 56)
			local at = edge * CFrame.new(i * 34, 0, -Config.ArenaHalf - 30) * CFrame.Angles(0, rng:NextNumber(-0.3,0.3),0)
			decor(folder,"Mesa",Vector3.new(48,h,36),at*CFrame.new(0,h/2,0),rock,Enum.Material.Slate)
			decor(folder,"Strata",Vector3.new(41,4,32),at*CFrame.new(0,h+2,0),ochre,Enum.Material.Sandstone)
			decor(folder,"Cap",Vector3.new(34,8,26),at*CFrame.new(0,h+8,0),rock,Enum.Material.Rock)
		end
	end
	for _, x in ipairs({-68,72}) do
		local at = CFrame.new(origin + Vector3.new(x,0,-114))
		decor(folder,"Habitat",Vector3.new(25,23,25),at, chalk,Enum.Material.SmoothPlastic,{ Shape = Enum.PartType.Ball })
		for i = 0, 7 do
			decor(folder,"Port",Vector3.new(6,2,0.6),at*CFrame.Angles(0,i*math.pi/4,0)*CFrame.new(0,4,11.6),C.navy,Enum.Material.Glass)
		end
		decor(folder,"Mast",Vector3.new(0.5,13,0.5),at*CFrame.new(0,17,0),chalk,Enum.Material.Metal)
		decor(folder,"Signal",Vector3.new(1,1,1),at*CFrame.new(0,24,0),C.cyan,Enum.Material.Neon)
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

	block(folder, "Floor", Vector3.new(H * 2, 2, H * 2), CFrame.new(origin + Vector3.new(0, -1, 0)), Color3.fromRGB(192, 85, 47), Enum.Material.Sandstone)
	local walls = {
		{ Vector3.new(H * 2 + 4, 14, 2), Vector3.new(0, 7, -H - 1) },
		{ Vector3.new(H * 2 + 4, 14, 2), Vector3.new(0, 7, H + 1) },
		{ Vector3.new(2, 14, H * 2 + 4), Vector3.new(-H - 1, 7, 0) },
		{ Vector3.new(2, 14, H * 2 + 4), Vector3.new(H + 1, 7, 0) },
	}
	for _, w in ipairs(walls) do
		solid(folder, "Wall", w[1], CFrame.new(origin + w[2]), Color3.fromRGB(154, 65, 41), Enum.Material.Slate)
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

	for _, part in ipairs(folder:GetChildren()) do
		if part:IsA("BasePart") then
			local n = part.Name
			if n == "RubbleBed" or n == "Gravel" or n == "LooseBrick" or n == "BrickStud" then
				part.Color = Color3.fromRGB(129, 58, 42)
				part.Material = Enum.Material.Slate
			elseif n == "Column" or n == "Machine" or n == "House" or n == "Car" then
				part.Color = Color3.fromRGB(199, 167, 141)
				part.Material = Enum.Material.Metal
			end
		end
	end
	marsHorizon(folder, origin)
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

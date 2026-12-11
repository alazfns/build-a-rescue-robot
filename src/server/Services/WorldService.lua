-- WorldService: merkez atölyeyi ve oyuncuya özel görev alanlarını kodla kurar.
-- Bütün harita bloklardan oluşur (low poly), dışarıdan model/Free Model yok.

local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local WorldService = {}

local C = {
	navy = Color3.fromRGB(24, 31, 54),
	navyLight = Color3.fromRGB(36, 46, 78),
	orange = Color3.fromRGB(255, 146, 38),
	yellow = Color3.fromRGB(255, 204, 52),
	cyan = Color3.fromRGB(70, 200, 255),
	green = Color3.fromRGB(70, 225, 125),
	concrete = Color3.fromRGB(112, 108, 104),
	steel = Color3.fromRGB(88, 92, 102),
	dark = Color3.fromRGB(42, 45, 52),
	asphalt = Color3.fromRGB(58, 61, 68),
	water = Color3.fromRGB(48, 132, 214),
	rubble = Color3.fromRGB(122, 98, 74),
}
WorldService.Colors = C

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

local function decor(parent, name, size, cf, color, material, opts)
	-- Görsel parça: çarpışma ve sorgu yok, fizik maliyeti düşük
	local p = block(parent, name, size, cf, color, material, opts)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	return p
end

local function sign(parent, text, size, cf, face, bg, fg)
	local p = block(parent, "Sign", size, cf, bg or C.navy, Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = fg or C.yellow
	label.Text = text
	label.Parent = gui
	return p
end

function WorldService.SetupLighting()
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2.5
	Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 140)
	Lighting.Ambient = Color3.fromRGB(70, 70, 85)
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atm = Instance.new("Atmosphere")
		atm.Density = 0.28
		atm.Haze = 1
		atm.Color = Color3.fromRGB(200, 210, 230)
		atm.Parent = Lighting
	end
end

-- Merkez: oyuncuların doğduğu atölye
function WorldService.BuildHub()
	local hub = Instance.new("Folder")
	hub.Name = "Hub"
	hub.Parent = workspace

	block(hub, "Ground", Vector3.new(600, 2, 600), CFrame.new(0, -1, 0), Color3.fromRGB(78, 86, 98), Enum.Material.Concrete)
	block(hub, "WorkshopFloor", Vector3.new(84, 0.2, 64), CFrame.new(0, 0.1, -18), C.navyLight, Enum.Material.SmoothPlastic)

	-- sarı güvenlik şeritleri
	for _, x in ipairs({ -30, 30 }) do
		decor(hub, "Stripe", Vector3.new(1, 0.05, 60), CFrame.new(x, 0.23, -18), C.yellow, Enum.Material.Neon)
	end

	-- duvarlar
	block(hub, "BackWall", Vector3.new(84, 26, 2), CFrame.new(0, 13, -51), C.navy)
	block(hub, "WallL", Vector3.new(2, 26, 64), CFrame.new(-42, 13, -18), C.navy)
	block(hub, "WallR", Vector3.new(2, 26, 64), CFrame.new(42, 13, -18), C.navy)

	-- tavan kirişleri (çatı yok: kamera rahat)
	for i = 0, 4 do
		block(hub, "Beam", Vector3.new(84, 1.6, 1.6), CFrame.new(0, 25.5, -46 + i * 14), C.orange, Enum.Material.Metal)
	end

	sign(hub, "BUILD A RESCUE ROBOT!", Vector3.new(56, 7, 0.6), CFrame.new(0, 18, -49.6), Enum.NormalId.Back)

	-- holografik ekranlar
	for _, x in ipairs({ -24, 24 }) do
		local screen = decor(hub, "HoloScreen", Vector3.new(14, 7, 0.2), CFrame.new(x, 8, -49.8), C.cyan, Enum.Material.Neon, { Transparency = 0.45 })
		local light = Instance.new("PointLight")
		light.Color = C.cyan
		light.Range = 14
		light.Brightness = 1.5
		light.Parent = screen
	end

	-- tezgâhlar ve raflar
	for i = 0, 2 do
		local z = -40 + i * 16
		block(hub, "Workbench", Vector3.new(6, 3.5, 10), CFrame.new(-36, 1.75, z), C.steel, Enum.Material.Metal)
		decor(hub, "BenchTop", Vector3.new(6.2, 0.3, 10.2), CFrame.new(-36, 3.6, z), C.orange, Enum.Material.SmoothPlastic)
		block(hub, "Rack", Vector3.new(4, 10, 12), CFrame.new(38, 5, z), C.dark, Enum.Material.Metal)
		for s = 0, 2 do
			decor(hub, "Crate", Vector3.new(3, 2, 3), CFrame.new(38, 2 + s * 3.2, z - 3 + (s % 2) * 5), s == 1 and C.yellow or C.orange, Enum.Material.SmoothPlastic)
		end
	end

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

	WorldService.HomeCFrame = CFrame.new(0, 5, -4) -- atölye duvarına bakar
	return hub
end

-- Kurtarılacak küçük robot
function WorldService.MakeStrandedRobot(parent, position, rng, index)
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

	local body = decor(model, "Body", Vector3.new(2, 1.8, 1.8), base, color, Enum.Material.SmoothPlastic)
	local head = decor(model, "Head", Vector3.new(1.6, 1.2, 1.4), base * CFrame.new(0, 1.55, 0), Color3.fromRGB(235, 238, 245), Enum.Material.SmoothPlastic)
	decor(model, "Visor", Vector3.new(1.2, 0.45, 0.1), base * CFrame.new(0, 1.6, -0.72), Color3.fromRGB(30, 35, 50), Enum.Material.SmoothPlastic)
	decor(model, "EyeL", Vector3.new(0.22, 0.22, 0.05), base * CFrame.new(-0.3, 1.62, -0.78), C.cyan, Enum.Material.Neon)
	decor(model, "EyeR", Vector3.new(0.22, 0.22, 0.05), base * CFrame.new(0.3, 1.62, -0.78), C.cyan, Enum.Material.Neon)
	decor(model, "Antenna", Vector3.new(0.12, 0.9, 0.12), base * CFrame.new(0, 2.6, 0), C.dark, Enum.Material.Metal)
	local beacon = decor(model, "Beacon", Vector3.new(0.45, 0.45, 0.45), base * CFrame.new(0, 3.15, 0), Color3.fromRGB(255, 60, 60), Enum.Material.Neon, { Shape = Enum.PartType.Ball })
	CollectionService:AddTag(beacon, "SOSBeacon")
	for _, x in ipairs({ -1.15, 1.15 }) do
		decor(model, "Arm", Vector3.new(0.3, 1.2, 0.3), base * CFrame.new(x, -0.1, 0) * CFrame.Angles(0, 0, x > 0 and -0.5 or 0.5), Color3.fromRGB(200, 205, 215), Enum.Material.SmoothPlastic)
	end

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
	bb.MaxDistance = 260
	bb.LightInfluence = 0
	bb.Adornee = body
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = "SOS!"
	label.TextColor3 = Color3.fromRGB(255, 70, 70)
	label.TextStrokeTransparency = 0.2
	label.Parent = bb
	bb.Parent = body

	-- bütün parçaları gövdeye kaynakla (taşınırken tek parça hareket etsin)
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
	return model, body, head
end

local function addRubbleZone(folder, origin, cx, cz, sx, sz, rng, zones, chunkBudget)
	decor(folder, "RubbleBed", Vector3.new(sx, 0.2, sz), CFrame.new(origin + Vector3.new(cx, 0.1, cz)), C.rubble, Enum.Material.Slate)
	local count = math.min(chunkBudget, math.floor(sx * sz / 55))
	local tones = { Color3.fromRGB(130, 125, 118), Color3.fromRGB(105, 88, 70), Color3.fromRGB(150, 140, 128), C.steel }
	for i = 1, count do
		local px = cx + (rng:NextNumber() - 0.5) * (sx - 2)
		local pz = cz + (rng:NextNumber() - 0.5) * (sz - 2)
		local s = rng:NextNumber(0.8, 2.6)
		decor(folder, "Chunk", Vector3.new(s, s * rng:NextNumber(0.4, 0.9), s * rng:NextNumber(0.7, 1.3)),
			CFrame.new(origin + Vector3.new(px, s * 0.25, pz)) * CFrame.Angles(rng:NextNumber(0, 1), rng:NextNumber(0, 6.28), rng:NextNumber(0, 1)),
			tones[rng:NextInteger(1, #tones)], Enum.Material.Concrete)
	end
	table.insert(zones, { kind = "Rubble", minX = origin.X + cx - sx / 2, maxX = origin.X + cx + sx / 2, minZ = origin.Z + cz - sz / 2, maxZ = origin.Z + cz + sz / 2 })
	return count
end

local function addWaterZone(folder, origin, cx, cz, sx, sz, zones)
	decor(folder, "Water", Vector3.new(sx, 1.4, sz), CFrame.new(origin + Vector3.new(cx, 0.6, cz)), C.water, Enum.Material.Glass, { Transparency = 0.35 })
	table.insert(zones, { kind = "Water", minX = origin.X + cx - sx / 2, maxX = origin.X + cx + sx / 2, minZ = origin.Z + cz - sz / 2, maxZ = origin.Z + cz + sz / 2 })
end

local LAYOUTS = {
	rubble_run = {
		floor = C.concrete, floorMat = Enum.Material.Concrete, wall = C.steel,
		-- Başlangıç bataryasıyla (95 sn) 3 robot iyi sürüşle yetişir, rahatlık için yükseltme gerekir
		spots = { Vector3.new(-45, 0, -8), Vector3.new(45, 0, -28), Vector3.new(0, 0, -52) },
		build = function(folder, origin, rng, zones)
			local budget = 140
			budget = budget - addRubbleZone(folder, origin, 0, 36, 200, 14, rng, zones, 40)
			budget = budget - addRubbleZone(folder, origin, -45, -8, 40, 32, rng, zones, 30)
			budget = budget - addRubbleZone(folder, origin, 45, -28, 40, 32, rng, zones, 30)
			addRubbleZone(folder, origin, 0, -54, 60, 24, rng, zones, math.max(budget, 10))
			-- kırık makineler ve kolonlar (çarpışır)
			local machines = {
				{ -15, 12, 10, 8, 6 }, { 22, 10, 8, 6, 12 }, { -85, 50, 14, 10, 10 }, { 85, 18, 12, 8, 14 },
				{ 25, -62, 6, 5, 6 }, { -30, -45, 8, 6, 8 }, { 75, -88, 10, 7, 10 },
			}
			for _, m in ipairs(machines) do
				block(folder, "Machine", Vector3.new(m[3], m[4], m[5]), CFrame.new(origin + Vector3.new(m[1], m[4] / 2, m[2])) * CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), 0), C.steel, Enum.Material.DiamondPlate)
				decor(folder, "Stripe", Vector3.new(m[3] + 0.1, 0.6, m[5] + 0.1), CFrame.new(origin + Vector3.new(m[1], m[4] * 0.7, m[2])), C.yellow, Enum.Material.SmoothPlastic)
			end
			for _, p in ipairs({ { -40, 62 }, { 40, 62 }, { -95, -95 }, { 95, -95 }, { -95, 0 }, { 95, -10 } }) do
				block(folder, "Column", Vector3.new(4, 20, 4), CFrame.new(origin + Vector3.new(p[1], 10, p[2])), C.dark, Enum.Material.Metal)
			end
			-- devrilmiş kirişler (görsel, üstünden geçilir)
			for _, b in ipairs({ { -8, -42, 0.5 }, { 45, -20, -0.7 }, { -55, 10, 0.2 } }) do
				decor(folder, "FallenBeam", Vector3.new(30, 1.6, 1.6), CFrame.new(origin + Vector3.new(b[1], 0.8, b[2])) * CFrame.Angles(0, b[3], 0.05), C.orange, Enum.Material.Metal)
			end
			block(folder, "Conveyor", Vector3.new(40, 3, 6), CFrame.new(origin + Vector3.new(-62, 1.5, 72)), C.dark, Enum.Material.Metal)
		end,
	},
	flood_zone = {
		floor = C.asphalt, floorMat = Enum.Material.Asphalt, wall = Color3.fromRGB(150, 140, 130),
		spots = { Vector3.new(-35, 0, 15), Vector3.new(40, 0, 15), Vector3.new(0, 0, -45), Vector3.new(-80, 0, -15) },
		build = function(folder, origin, rng, zones)
			addWaterZone(folder, origin, 0, 15, 200, 40, zones)
			addWaterZone(folder, origin, 0, -45, 90, 60, zones)
			addWaterZone(folder, origin, -80, -15, 36, 30, zones)
			-- evler (sokak düzeni)
			local houseColors = {
				Color3.fromRGB(240, 200, 160), Color3.fromRGB(170, 210, 235), Color3.fromRGB(235, 170, 170),
				Color3.fromRGB(200, 230, 180), Color3.fromRGB(245, 230, 170),
			}
			local i = 0
			for _, x in ipairs({ -72, 72 }) do
				for _, z in ipairs({ -85, -45, 45 }) do
					i = i + 1
					local h = rng:NextInteger(14, 24)
					block(folder, "House", Vector3.new(26, h, 24), CFrame.new(origin + Vector3.new(x, h / 2, z)), houseColors[(i - 1) % #houseColors + 1], Enum.Material.SmoothPlastic)
					decor(folder, "Roof", Vector3.new(28, 1.2, 26), CFrame.new(origin + Vector3.new(x, h + 0.6, z)), Color3.fromRGB(150, 80, 70), Enum.Material.SmoothPlastic)
				end
			end
			-- terk edilmiş arabalar
			for _, c in ipairs({ { 20, -20, 0.3 }, { -50, 40, 1.4 }, { 55, -40, 2.2 }, { -20, 60, 0.1 } }) do
				block(folder, "Car", Vector3.new(5, 3, 9), CFrame.new(origin + Vector3.new(c[1], 1.5, c[2])) * CFrame.Angles(0, c[3], 0), Color3.fromRGB(rng:NextInteger(60, 230), rng:NextInteger(60, 230), rng:NextInteger(60, 230)), Enum.Material.SmoothPlastic)
			end
			-- sokak lambaları
			for _, z in ipairs({ -95, -20, 60 }) do
				for _, x in ipairs({ -45, 45 }) do
					block(folder, "LampPost", Vector3.new(0.8, 12, 0.8), CFrame.new(origin + Vector3.new(x, 6, z)), C.dark, Enum.Material.Metal)
					decor(folder, "Lamp", Vector3.new(2, 0.8, 2), CFrame.new(origin + Vector3.new(x, 12.4, z)), C.yellow, Enum.Material.Neon)
				end
			end
		end,
	},
}

-- Görev alanı kurar. Dönüş: arena tablosu
function WorldService.BuildArena(missionId, origin, owner)
	local layout = LAYOUTS[missionId]
	local mission = Config.Missions[missionId]
	local rng = Random.new()
	local folder = Instance.new("Folder")
	folder.Name = "Arena_" .. owner.UserId .. "_" .. missionId

	block(folder, "Floor", Vector3.new(220, 2, 220), CFrame.new(origin + Vector3.new(0, -1, 0)), layout.floor, layout.floorMat)
	local walls = {
		{ Vector3.new(224, 14, 2), Vector3.new(0, 7, -111) },
		{ Vector3.new(224, 14, 2), Vector3.new(0, 7, 111) },
		{ Vector3.new(2, 14, 224), Vector3.new(-111, 7, 0) },
		{ Vector3.new(2, 14, 224), Vector3.new(111, 7, 0) },
	}
	for _, w in ipairs(walls) do
		block(folder, "Wall", w[1], CFrame.new(origin + w[2]), layout.wall, Enum.Material.Concrete)
		decor(folder, "WallStripe", w[1] + Vector3.new(0.2, -12.6, 0.2), CFrame.new(origin + w[2] + Vector3.new(0, 5.5, 0)), C.orange, Enum.Material.SmoothPlastic)
	end

	local zones = {}
	layout.build(folder, origin, rng, zones)

	-- Güvenli bölge (teslim noktası)
	local padCenter = origin + Vector3.new(0, 0, 92)
	decor(folder, "SafeZone", Vector3.new(30, 0.3, 18), CFrame.new(padCenter + Vector3.new(0, 0.15, 0)), C.green, Enum.Material.Neon, { Transparency = 0.25 })
	sign(folder, "SAFE ZONE", Vector3.new(20, 4, 0.5), CFrame.new(padCenter + Vector3.new(0, 9, 9)), Enum.NormalId.Front, C.navy, C.green)
	for _, x in ipairs({ -9, 9 }) do
		block(folder, "SignPost", Vector3.new(0.8, 7, 0.8), CFrame.new(padCenter + Vector3.new(x, 3.5, 9)), C.dark, Enum.Material.Metal)
	end
	local deliverPoint = decor(folder, "DeliverPoint", Vector3.new(1, 1, 1), CFrame.new(padCenter + Vector3.new(0, 2.5, 0)), C.green, Enum.Material.SmoothPlastic, { Transparency = 1 })

	local spots = {}
	for i, s in ipairs(layout.spots) do
		spots[i] = origin + s + Vector3.new(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4))
	end

	sign(folder, mission.Name, Vector3.new(30, 5, 0.5), CFrame.new(origin + Vector3.new(0, 10, -110)), Enum.NormalId.Back, C.navy, C.yellow)

	folder.Parent = workspace
	return {
		folder = folder,
		origin = origin,
		padCenter = padCenter,
		deliverPoint = deliverPoint,
		spawnCFrame = CFrame.lookAt(origin + Vector3.new(0, 5, 78), origin + Vector3.new(0, 5, 0)),
		spots = spots,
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

return WorldService

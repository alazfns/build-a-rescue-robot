-- BotModels: kurtarilacak kucuk robotlarin govdesini cizer (yaklasik 2 genislik, 3-3.5 yukseklik).
-- Kullanim: BotModels.Build(botId, piece) -> Body parcasi
--   piece(name, size, x, y, z, color, material, rot, shape) -> Part  (cagiranin verdigi fonksiyon)
--   Koordinatlar robotun yerel uzayi: y = 0 robotun tabani, on = -Z.
-- ZORUNLU adlar (MissionService isimle arar): "Body", "Visor", "Beacon" (Ball, Neon, kirmizi SOS isigi).
-- Govde bicimi Config.Bots[id].Shape'ten, renk Config.Bots[id].Color'dan gelir. Ayni bicimi paylasan
-- robotlar kucuk susle ayrilir (VARIANT tablosu ya da id'ye gore ozet) ve goz rengiyle.
-- Epik ve ustu nadirliklerde (Rarities.Order >= 4) her bicimde birkac ekstra parca vardir.
-- Her robot en fazla 14 parca. Bilinmeyen botId -> "bolt". Dis asset yok.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local BotModels = {}

local V = Vector3.new
local C = Color3.fromRGB
local BALL = Enum.PartType.Ball
local CYL = Enum.PartType.Cylinder
local MAT = Enum.Material

local function ang(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local EYES = {
	C(70, 200, 255), C(120, 255, 140), C(255, 200, 80), C(255, 130, 190), C(235, 245, 255),
}
local FALLBACK_BOT = { Shape = "box", Rarity = "common", Color = Color3.fromRGB(120, 210, 255) }
local DARK_JOINT = C(45, 48, 58)
local LIGHT_JOINT = C(205, 210, 220)

-- Ayni bicimi paylasan robotlarin ornament numarasi (0, 1, 2). Listede yoksa id'den turetilir.
local VARIANT = {
	bolt = 0,
	gizmo = 1,
	tinker = 0,
	medic = 1,
	rusty = 2,
	piston = 1,
	sprocket = 1,
	scout_bot = 0,
	frost = 1,
	beacon = 1,
	aurora = 2,
	volt = 1,
	nova = 2,
	omega_core = 0,
	drill = 0,
	ember = 2,
	atlas = 0,
	titan_bot = 1,
	glitch = 2,
	phantom = 1,
	nebula = 2,
}

local function hashId(id)
	local h = 0
	for i = 1, #id do
		h = (h * 31 + string.byte(id, i)) % 9973
	end
	return h
end

local function shape_box(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(2, 1.4, 1.6), 0, 1.15, 0, BODY, MAT.SmoothPlastic)
	P("Head", V(1.5, 0.95, 1.3), 0, 2.3, 0, HEAD, MAT.SmoothPlastic)
	P("Visor", V(1.2, 0.4, 0.1), 0, 2.32, -0.67, EYE, MAT.Neon)
	P("Leg", V(0.5, 0.45, 0.6), 0.5, 0.225, 0, JOINT, MAT.SmoothPlastic)
	P("Leg", V(0.5, 0.45, 0.6), -0.5, 0.225, 0, JOINT, MAT.SmoothPlastic)
	P("Arm", V(0.3, 1.1, 0.3), 1.2, 1.2, 0, HEAD, MAT.SmoothPlastic, ang(0, 0, -25))
	P("Arm", V(0.3, 1.1, 0.3), -1.2, 1.2, 0, HEAD, MAT.SmoothPlastic, ang(0, 0, 25))
	P("Stalk", V(0.1, 0.35, 0.1), 0, 3, 0, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.3, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("Ear", V(0.25, 0.5, 0.5), 0.85, 2.3, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
		P("Ear", V(0.25, 0.5, 0.5), -0.85, 2.3, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
	elseif c.v == 2 then
		P("Fin", V(0.15, 0.5, 0.6), 0, 2.95, 0.4, JOINT, MAT.SmoothPlastic)
	end
	if c.fancy then
		P("ShoulderPad", V(0.6, 0.35, 0.7), 1.1, 1.9, 0, ACC, MAT.SmoothPlastic)
		P("ShoulderPad", V(0.6, 0.35, 0.7), -1.1, 1.9, 0, ACC, MAT.SmoothPlastic)
		P("ChestGem", V(0.3, 0.3, 0.3), 0, 1.3, -0.82, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local function shape_round(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(2.2, 2.2, 2.2), 0, 1.4, 0, BODY, MAT.SmoothPlastic, nil, BALL)
	P("Visor", V(1.3, 0.45, 0.15), 0, 1.65, -1.04, EYE, MAT.Neon)
	P("Foot", V(0.6, 0.6, 0.6), 0.5, 0.3, 0.05, JOINT, MAT.SmoothPlastic, nil, BALL)
	P("Foot", V(0.6, 0.6, 0.6), -0.5, 0.3, 0.05, JOINT, MAT.SmoothPlastic, nil, BALL)
	P("Hand", V(0.5, 0.5, 0.5), 1.35, 1.1, 0, HEAD, MAT.SmoothPlastic, nil, BALL)
	P("Hand", V(0.5, 0.5, 0.5), -1.35, 1.1, 0, HEAD, MAT.SmoothPlastic, nil, BALL)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 2.9, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 0 then
		P("Cap", V(0.25, 1.1, 1.1), 0, 2.45, 0, HEAD, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
	elseif c.v == 1 then
		P("Ear", V(0.3, 0.7, 0.7), 1.1, 1.7, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
		P("Ear", V(0.3, 0.7, 0.7), -1.1, 1.7, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
	elseif c.v == 2 then
		P("Band", V(0.15, 2.3, 2.3), 0, 0.9, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
	end
	if c.id == "medic" then
		P("CrossV", V(0.25, 0.8, 0.1), 0, 0.95, -1.03, C(220, 50, 50), MAT.SmoothPlastic)
		P("CrossH", V(0.8, 0.25, 0.1), 0, 0.95, -1.03, C(220, 50, 50), MAT.SmoothPlastic)
	end
	if c.fancy then
		P("OrbitRing", V(0.1, 2.9, 2.9), 0, 1.4, 0, ACC, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
		P("Spark", V(0.3, 0.3, 0.3), 1.75, 1.4, 0, ACC, MAT.Neon, nil, BALL)
		P("Spark", V(0.3, 0.3, 0.3), -1.75, 1.4, 0, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local function shape_tall(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(1.6, 2, 1.3), 0, 1.4, 0, BODY, MAT.SmoothPlastic)
	P("Head", V(1.3, 0.7, 1.1), 0, 2.75, 0, HEAD, MAT.SmoothPlastic)
	P("Visor", V(1, 0.3, 0.1), 0, 2.78, -0.58, EYE, MAT.Neon)
	P("Leg", V(0.4, 0.4, 0.5), 0.4, 0.2, 0, JOINT, MAT.SmoothPlastic)
	P("Leg", V(0.4, 0.4, 0.5), -0.4, 0.2, 0, JOINT, MAT.SmoothPlastic)
	P("Arm", V(0.25, 1.5, 0.25), 1, 1.5, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, -12))
	P("Arm", V(0.25, 1.5, 0.25), -1, 1.5, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, 12))
	P("ChestPanel", V(1, 0.6, 0.1), 0, 1.75, -0.68, JOINT, MAT.SmoothPlastic)
	P("Stalk", V(0.1, 0.3, 0.1), 0, 3.25, 0, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.55, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("Piston", V(0.9, 0.35, 0.35), 1, 2.75, 0, C(150, 155, 168), MAT.Metal, ang(0, 0, 90), CYL)
		P("Piston", V(0.9, 0.35, 0.35), -1, 2.75, 0, C(150, 155, 168), MAT.Metal, ang(0, 0, -90), CYL)
	elseif c.v == 2 then
		P("BeltBand", V(1.65, 0.2, 1.35), 0, 0.9, 0, JOINT, MAT.SmoothPlastic)
		P("BackTank", V(0.8, 1.2, 0.4), 0, 1.6, 0.85, JOINT, MAT.SmoothPlastic)
	end
	if c.fancy then
		P("Collar", V(1.5, 0.15, 1.3), 0, 2.45, 0, ACC, MAT.SmoothPlastic)
		P("ChestCore", V(0.35, 0.35, 0.35), 0, 1.35, -0.7, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local function shape_wheel(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	P("Wheel", V(0.9, 1.4, 1.4), 0, 0.7, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
	P("Hub", V(1, 0.7, 0.7), 0, 0.7, 0, HEAD, MAT.Metal, nil, CYL)
	local body = P("Body", V(1.5, 1.2, 1.3), 0, 1.9, 0, BODY, MAT.SmoothPlastic)
	P("Head", V(1.2, 0.5, 1), 0, 2.75, 0, HEAD, MAT.SmoothPlastic)
	P("Visor", V(0.9, 0.3, 0.1), 0, 2.75, -0.52, EYE, MAT.Neon)
	P("Arm", V(0.25, 1, 0.25), 1, 1.9, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, -15))
	P("Arm", V(0.25, 1, 0.25), -1, 1.9, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, 15))
	P("Stalk", V(0.1, 0.3, 0.1), 0, 3.15, 0, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.4, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("TrainWheel", V(0.3, 0.5, 0.5), 0.75, 0.25, 0.45, JOINT, MAT.SmoothPlastic, nil, CYL)
		P("TrainWheel", V(0.3, 0.5, 0.5), -0.75, 0.25, 0.45, JOINT, MAT.SmoothPlastic, nil, CYL)
	elseif c.v == 2 then
		P("Mudguard", V(1, 0.15, 1.6), 0, 1.5, 0, ACC, MAT.SmoothPlastic)
	end
	if c.fancy then
		P("HubGlow", V(1.05, 0.4, 0.4), 0, 0.7, 0, ACC, MAT.Neon, nil, CYL)
		P("BodyBand", V(1.55, 0.15, 1.35), 0, 2.35, 0, ACC, MAT.SmoothPlastic)
	end
	return body
end

local function shape_spider(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(1.7, 1, 1.7), 0, 1.9, 0, BODY, MAT.SmoothPlastic)
	P("Visor", V(1.3, 0.35, 0.1), 0, 2.05, -0.9, EYE, MAT.Neon)
	P("LegUpper", V(0.2, 1.1, 0.2), 1.05, 2.15, -0.5, JOINT, MAT.SmoothPlastic, ang(0, 0, 65))
	P("LegUpper", V(0.2, 1.1, 0.2), -1.05, 2.15, -0.5, JOINT, MAT.SmoothPlastic, ang(0, 0, -65))
	P("LegLower", V(0.18, 2.1, 0.18), 1.55, 1.05, -0.5, JOINT, MAT.SmoothPlastic)
	P("LegLower", V(0.18, 2.1, 0.18), -1.55, 1.05, -0.5, JOINT, MAT.SmoothPlastic)
	P("LegUpper", V(0.2, 1.1, 0.2), 1.05, 2.15, 0.5, JOINT, MAT.SmoothPlastic, ang(0, 0, 65))
	P("LegUpper", V(0.2, 1.1, 0.2), -1.05, 2.15, 0.5, JOINT, MAT.SmoothPlastic, ang(0, 0, -65))
	P("LegLower", V(0.18, 2.1, 0.18), 1.55, 1.05, 0.5, JOINT, MAT.SmoothPlastic)
	P("LegLower", V(0.18, 2.1, 0.18), -1.55, 1.05, 0.5, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 2.75, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("BackSpike", V(0.3, 0.5, 0.3), 0, 2.6, 0.5, JOINT, MAT.SmoothPlastic)
	elseif c.v == 2 then
		P("Dome", V(0.3, 1, 1), 0, 2.55, 0.2, HEAD, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
	end
	if c.fancy then
		P("GlowSpot", V(0.3, 0.3, 0.3), 0.5, 2.45, 0.4, ACC, MAT.Neon, nil, BALL)
		P("GlowSpot", V(0.3, 0.3, 0.3), -0.5, 2.45, 0.4, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local function shape_antenna(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(1.7, 1.6, 1.4), 0, 1.2, 0, BODY, MAT.SmoothPlastic)
	P("Leg", V(0.5, 0.4, 0.5), 0.5, 0.2, 0, JOINT, MAT.SmoothPlastic)
	P("Leg", V(0.5, 0.4, 0.5), -0.5, 0.2, 0, JOINT, MAT.SmoothPlastic)
	P("Visor", V(1.2, 0.4, 0.1), 0, 1.5, -0.72, EYE, MAT.Neon)
	P("Mast", V(0.2, 1.3, 0.2), 0, 2.65, 0, JOINT, MAT.SmoothPlastic)
	P("CrossBar", V(1.7, 0.12, 0.12), 0, 2.85, 0, HEAD, MAT.SmoothPlastic)
	P("Arm", V(0.25, 1, 0.25), 1.05, 1.2, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, -15))
	P("Arm", V(0.25, 1, 0.25), -1.05, 1.2, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, 15))
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.5, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("CrossBar2", V(1.2, 0.12, 0.12), 0, 3.1, 0, HEAD, MAT.SmoothPlastic)
	elseif c.v == 2 then
		P("Dish", V(0.15, 1, 1), 0.6, 3, -0.1, HEAD, MAT.Metal, ang(0, 70, 0), CYL)
	end
	if c.fancy then
		P("WaistRing", V(0.1, 2.2, 2.2), 0, 2, 0, ACC, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
		P("ShoulderPad", V(0.5, 0.3, 0.6), 1, 1.85, 0, ACC, MAT.SmoothPlastic)
		P("ShoulderPad", V(0.5, 0.3, 0.6), -1, 1.85, 0, ACC, MAT.SmoothPlastic)
	end
	return body
end

local function shape_orb(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(1.9, 1.9, 1.9), 0, 1.95, 0, BODY, MAT.SmoothPlastic, nil, BALL)
	P("Visor", V(1.1, 0.45, 0.12), 0, 2, -0.97, EYE, MAT.Neon)
	P("Pad", V(0.2, 1.3, 1.3), 0, 0.1, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
	P("Stem", V(0.8, 0.25, 0.25), 0, 0.6, 0, JOINT, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
	P("Ring", V(0.1, 2.6, 2.6), 0, 1.95, 0, ACC, MAT.SmoothPlastic, ang(0, 0, 90), CYL)
	P("Stalk", V(0.1, 0.3, 0.1), 0, 3.05, 0, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.35, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("SideNub", V(0.25, 0.5, 0.5), 1, 1.95, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
		P("SideNub", V(0.25, 0.5, 0.5), -1, 1.95, 0, JOINT, MAT.SmoothPlastic, nil, CYL)
	elseif c.v == 2 then
		P("Ring2", V(0.08, 2.2, 2.2), 0, 1.95, 0, JOINT, MAT.SmoothPlastic, ang(60, 0, 90), CYL)
	end
	if c.fancy then
		P("Spark", V(0.32, 0.32, 0.32), 1.55, 1.95, 0, ACC, MAT.Neon, nil, BALL)
		P("Spark", V(0.32, 0.32, 0.32), -1.55, 1.95, 0, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local function shape_drill(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	P("Tread", V(0.6, 0.5, 1.9), 0.65, 0.25, 0, JOINT, MAT.Metal)
	P("Tread", V(0.6, 0.5, 1.9), -0.65, 0.25, 0, JOINT, MAT.Metal)
	local body = P("Body", V(1.8, 1.5, 1.5), 0, 1.3, 0, BODY, MAT.SmoothPlastic)
	P("Head", V(1.4, 0.8, 1.2), 0, 2.45, 0, HEAD, MAT.SmoothPlastic)
	P("Visor", V(1, 0.35, 0.1), 0, 2.5, -0.62, EYE, MAT.Neon)
	P("DrillA", V(0.7, 1, 1), 0, 1.3, -1.1, C(150, 155, 168), MAT.Metal, ang(0, 90, 0), CYL)
	P("DrillB", V(0.7, 0.7, 0.7), 0, 1.3, -1.75, C(150, 155, 168), MAT.Metal, ang(0, 90, 0), CYL)
	P("DrillC", V(0.6, 0.4, 0.4), 0, 1.3, -2.3, C(150, 155, 168), MAT.Metal, ang(0, 90, 0), CYL)
	P("Stalk", V(0.1, 0.3, 0.1), 0, 3, 0, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.3, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		P("Exhaust", V(0.7, 0.25, 0.25), 0.55, 2.35, 0.55, JOINT, MAT.Metal, ang(0, 0, 90), CYL)
	elseif c.v == 2 then
		P("Arm", V(0.3, 0.9, 0.3), 1.05, 1.3, 0, JOINT, MAT.SmoothPlastic)
		P("Arm", V(0.3, 0.9, 0.3), -1.05, 1.3, 0, JOINT, MAT.SmoothPlastic)
	end
	if c.fancy then
		P("DrillBand", V(0.15, 1.05, 1.05), 0, 1.3, -0.8, ACC, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("HeadGem", V(0.3, 0.3, 0.3), 0, 2.95, -0.1, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local function shape_mech(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	P("Leg", V(0.6, 1.2, 0.7), 0.55, 0.6, 0, JOINT, MAT.SmoothPlastic)
	P("Leg", V(0.6, 1.2, 0.7), -0.55, 0.6, 0, JOINT, MAT.SmoothPlastic)
	local body = P("Body", V(1.8, 1.3, 1.4), 0, 1.8, 0, BODY, MAT.SmoothPlastic)
	P("Head", V(1, 0.7, 0.9), 0, 2.8, 0, HEAD, MAT.SmoothPlastic)
	P("Visor", V(0.8, 0.3, 0.1), 0, 2.85, -0.5, EYE, MAT.Neon)
	P("Shoulder", V(0.6, 0.6, 0.7), 1.2, 2.25, 0, HEAD, MAT.SmoothPlastic)
	P("Shoulder", V(0.6, 0.6, 0.7), -1.2, 2.25, 0, HEAD, MAT.SmoothPlastic)
	P("Arm", V(0.35, 1.2, 0.35), 1.3, 1.4, 0, JOINT, MAT.SmoothPlastic)
	P("Arm", V(0.35, 1.2, 0.35), -1.3, 1.4, 0, JOINT, MAT.SmoothPlastic)
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.35, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 0 then
		P("ChestCore", V(0.4, 0.4, 0.4), 0, 1.8, -0.75, ACC, MAT.Neon, nil, BALL)
	elseif c.v == 1 then
		P("Backpack", V(1.1, 1.1, 0.5), 0, 1.9, 0.95, JOINT, MAT.SmoothPlastic)
	elseif c.v == 2 then
		P("Crest", V(0.2, 0.35, 0.5), 0, 3.3, 0.35, ACC, MAT.SmoothPlastic)
	end
	if c.fancy then
		P("Pauldron", V(0.7, 0.2, 0.8), 1.2, 2.65, 0, ACC, MAT.SmoothPlastic)
		P("Pauldron", V(0.7, 0.2, 0.8), -1.2, 2.65, 0, ACC, MAT.SmoothPlastic)
	end
	return body
end

local function shape_ghost(P, c)
	local BODY, HEAD, JOINT, EYE, ACC = c.body, c.head, c.joint, c.eye, c.acc
	local body = P("Body", V(1.9, 1.9, 1.9), 0, 2.1, 0, BODY, MAT.SmoothPlastic, nil, BALL)
	body.Transparency = 0.2
	do local s = P("Skirt", V(1.7, 1.1, 1.5), 0, 1.2, 0, BODY, MAT.SmoothPlastic); s.Transparency = 0.2 end
	do local s = P("Tip", V(0.8, 0.8, 0.8), -0.6, 0.4, 0, BODY, MAT.SmoothPlastic, nil, BALL); s.Transparency = 0.2 end
	do local s = P("Tip", V(0.8, 0.8, 0.8), 0, 0.4, 0, BODY, MAT.SmoothPlastic, nil, BALL); s.Transparency = 0.2 end
	do local s = P("Tip", V(0.8, 0.8, 0.8), 0.6, 0.4, 0, BODY, MAT.SmoothPlastic, nil, BALL); s.Transparency = 0.2 end
	P("Visor", V(1.1, 0.35, 0.1), 0, 2.15, -0.97, EYE, MAT.Neon)
	do local s = P("Hand", V(0.5, 0.5, 0.5), 1.15, 1.5, 0, BODY, MAT.SmoothPlastic, nil, BALL); s.Transparency = 0.2 end
	do local s = P("Hand", V(0.5, 0.5, 0.5), -1.15, 1.5, 0, BODY, MAT.SmoothPlastic, nil, BALL); s.Transparency = 0.2 end
	P("Beacon", V(0.4, 0.4, 0.4), 0, 3.35, 0, C(255, 60, 60), MAT.Neon, nil, BALL)
	if c.v == 1 then
		do local s = P("Tail", V(0.5, 0.5, 0.5), 0, 1, 0.9, BODY, MAT.SmoothPlastic, nil, BALL); s.Transparency = 0.3 end
	elseif c.v == 2 then
		P("Scarf", V(1.8, 0.25, 1.7), 0, 1.75, 0, ACC, MAT.SmoothPlastic)
	end
	if c.fancy then
		P("Orbiter", V(0.3, 0.3, 0.3), 1.7, 2.6, 0, ACC, MAT.Neon, nil, BALL)
		P("Orbiter", V(0.3, 0.3, 0.3), -1.7, 2.6, 0, ACC, MAT.Neon, nil, BALL)
	end
	return body
end

local SHAPES = {
	box = shape_box,
	round = shape_round,
	tall = shape_tall,
	wheel = shape_wheel,
	spider = shape_spider,
	antenna = shape_antenna,
	orb = shape_orb,
	drill = shape_drill,
	mech = shape_mech,
	ghost = shape_ghost,
}

function BotModels.Build(botId, piece)
	local id = botId
	local bot = Config.Bots and Config.Bots[botId]
	if not bot then
		id = "bolt"
		bot = (Config.Bots and Config.Bots.bolt) or FALLBACK_BOT
	end
	local rarity = (Config.Rarities and Config.Rarities[bot.Rarity]) or { Order = 1, Color = C(200, 205, 215) }
	local color = bot.Color or FALLBACK_BOT.Color
	local h = hashId(id)
	local lum = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	local c = {
		id = id,
		body = color,
		head = color:Lerp(Color3.new(1, 1, 1), 0.45),
		joint = (lum > 0.35) and DARK_JOINT or LIGHT_JOINT,
		eye = EYES[math.floor(h / 3) % #EYES + 1],
		acc = rarity.Color,
		v = VARIANT[id] or (h % 3),
		fancy = (rarity.Order or 1) >= 4,
	}
	local build = SHAPES[bot.Shape] or SHAPES.box
	return build(piece, c)
end

return BotModels

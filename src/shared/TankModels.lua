-- TankModels: tank govdesini (sasi, kabin, vizor, yuruyus takimi, tanka ozgu suslemeler) cizer.
-- Kullanim: TankModels.Build(tankId, opts, piece)
--   piece(name, size, x, y, z, color, material, rot, shape) -> Part  (cagiranin verdigi fonksiyon;
--   sunucuda HumanoidRootPart'a kaynaklanir, istemcide ViewportFrame onizlemesinde kullanilir)
--   opts = { drive = "road_wheels" | "crawler_tracks" | "amphibious_floats", paint = Color3, paintMaterial = Enum.Material }
-- Koordinatlar robotun yerel uzayi: y = 0 zemin, on = -Z, sag = +X.
-- ZORUNLU adlar: "Chassis", "Cab", "Visor" (Neon). Donus: olusturulan parcalarin listesi.
--
-- Yerlesim kisitlari (RobotService diger parcalari buraya koyar):
--   taban izi x [-3.6, 3.6], z [-3.6, 4.2]  (starter yuzer/palet kenari eski gorunumu koruyor, 4.15'e kadar)
--   motor/batarya alani   : x [-1.5, 1.5], z [2.2, 4.2], y > 2.0 bos
--   alet (masa) alani     : z < -3.0, x [-1, 1], y [2, 4] bos
--   kargo alani           : y > 4.1 hicbir sey yok, x [-3.3, 3.3], z [-0.4, 1.8]  (kabin catisi y = 4.1 duz)
-- Dis asset yok: yalniz Part (Block / Cylinder / Ball) ve Material.
-- Her tank tek bir build_* fonksiyonu; elle duzenlenebilir (degisirse kisit bolgelerini yeniden kontrol et).

local TankModels = {}

local V = Vector3.new
local C = Color3.fromRGB
local CYL = Enum.PartType.Cylinder
local BALL = Enum.PartType.Ball
local MAT = Enum.Material

local function ang(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local DARK = C(42, 45, 52)
local STEEL = C(120, 126, 138)
local YELLOW = C(255, 204, 52)
local CYAN = C(70, 200, 255)
local WHITE = C(240, 240, 235)
local RED = C(200, 40, 40)
local GOLD = C(255, 205, 60)

-- Mars kazıcı. Kol sağda, yük platformu ve kabin görüşü ortada kalır.
local function excavator(P, paint, material, edge, reach)
	local function link(name, a, b, w, h, color, mat)
		local mid = (a+b)*0.5
		P(name, V(w,h,(b-a).Magnitude), mid.X, mid.Y, mid.Z, color, mat, CFrame.lookAt(mid,b)-mid)
	end
	local foot = V(1.55,2.85,-1.6)
	local elbow = V(1.55,6.35,-3.85)
	local wrist = V(1.55,2.35,-5.65-reach)
	P("Slew", V(1.5,0.86,1.75), 1.55,2.67,-1.65,DARK,MAT.Metal)
	link("Boom",foot,elbow,0.84,0.94,paint,material)
	link("Dipper",elbow,wrist,0.68,0.72,paint,material)
	for _, joint in ipairs({foot,elbow,wrist}) do
		P("Knuckle",V(1.12,1,1),joint.X,joint.Y,joint.Z,DARK,MAT.Metal,nil,CYL)
		P("Pin",V(1.22,0.52,0.52),joint.X,joint.Y,joint.Z,YELLOW,MAT.Metal,nil,CYL)
	end
	local ram = V(1.55,2.7,-2.95)
	local endPin = elbow + V(0,-0.48,-0.1)
	local seam = ram:Lerp(endPin,0.55)
	link("Hydraulic",ram,seam,0.4,0.4,DARK,MAT.Metal)
	link("Piston",seam,endPin,0.21,0.21,WHITE,MAT.Metal)
	link("ReturnHose", foot+V(0.47,0.2,0),elbow+V(0.47,0,0),0.13,0.13,DARK,MAT.Rubber)
	local z = wrist.Z
	P("Bucket",V(2.65,1.42,0.44),1.55,1.93,z,edge,MAT.Metal,ang(-16,0,0))
	P("Scoop",V(2.65,0.28,1.58),1.55,1.3,z-0.62,DARK,MAT.Metal,ang(6,0,0))
	for _, x in ipairs({0.31,2.79}) do
		P("BucketSide",V(0.19,0.88,1.3),x,1.72,z-0.61,edge,MAT.Metal,ang(-16,0,0))
	end
	for i=-2,2 do
		P("Tooth",V(0.29,0.25,0.66),1.55+i*0.54,1.43,z-1.57,STEEL,MAT.DiamondPlate,ang(6,0,0))
	end
end

local function build_starter(opts, P, PAINT, PMAT)
	local glass = C(31,65,88)
	P("Chassis", V(5, 1.4, 6), 0, 1.9, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.5, 0, DARK, MAT.SmoothPlastic)
	P("Cab",V(2.65,1.52,3.38),-0.86,3.26,0.14,DARK,MAT.Metal)
	P("Glazing",V(2.74,1.13,3.04),-0.86,3.34,0.13,glass,MAT.Glass)
	P("Visor",V(2.33,0.85,0.15),-0.86,3.35,-1.57,CYAN,MAT.Neon,ang(-10,0,0))
	P("RearGlass",V(2.28,0.81,0.13),-0.86,3.36,1.87,glass,MAT.Glass)
	P("Roof",V(3.02,0.22,3.7),-0.86,3.98,0.14,PAINT,PMAT)
	P("Counterweight",V(1.82,1.25,2.8),1.44,3.1,0.65,PAINT,PMAT)
	for i=0,2 do
		P("Vent",V(0.94,0.1,0.14),1.58,3.42-i*0.23,2.06,DARK,MAT.Metal)
	end
	for _,side in ipairs({-1,1}) do
		P("Pillar",V(0.14,1.34,0.19),-0.86+side*1.37,3.3,0.2,DARK,MAT.Metal)
		P("Fender",V(1.27,0.29,6.34),side*2.73,2.4,0,PAINT,PMAT)
		P("TailLight",V(0.82,0.27,0.17),side*2.02,1.99,3.06,RED,MAT.Neon)
		P("WorkLight",V(0.6,0.32,0.16),side*2.07,2.21,-3.06,WHITE,MAT.Neon)
	end
	P("RearGuard",V(5.12,0.38,0.52),0,1.32,3.22,DARK,MAT.DiamondPlate)
	P("Beacon",V(0.35,0.41,0.41),-2.01,4.27,-1.34,YELLOW,MAT.Neon,ang(0,0,90),CYL)
	if not opts.tool or opts.tool == "rescue_claw" then
		excavator(P, PAINT, PMAT, opts.edge or YELLOW, math.min(0.65,(opts.grip or 1)*0.06))
	end
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.2, 1.8, 6.8), -3.05, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.3, 1.1, 1.1), -3.05, 0.9, -2.4, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.3, 1.1, 1.1), -3.05, 0.9, 0, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.3, 1.1, 1.1), -3.05, 0.9, 2.4, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("Track", V(1.2, 1.8, 6.8), 3.05, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.3, 1.1, 1.1), 3.05, 0.9, -2.4, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.3, 1.1, 1.1), 3.05, 0.9, 0, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.3, 1.1, 1.1), 3.05, 0.9, 2.4, YELLOW, MAT.SmoothPlastic, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(7, 1.9, 1.9), -3.2, 1, 0, C(240, 240, 235), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(1.95, 0.6, 1.95), -3.2, 1, 0, C(255, 146, 38), MAT.SmoothPlastic)
		P("Float", V(7, 1.9, 1.9), 3.2, 1, 0, C(240, 240, 235), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(1.95, 0.6, 1.95), 3.2, 1, 0, C(255, 146, 38), MAT.SmoothPlastic)
	else
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, -2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), -2.9, 1.1, -2, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, 2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), -2.9, 1.1, 2, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, -2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), 2.9, 1.1, -2, YELLOW, MAT.SmoothPlastic, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, 2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), 2.9, 1.1, 2, YELLOW, MAT.SmoothPlastic, nil, CYL)
	end
end

-- scout: alcak ince sasi, one egimli kama burun, kucuk hizli tekerlekler, egik anten.
local function build_scout(opts, P, PAINT, PMAT)
	P("Chassis", V(3.8, 1.1, 5.2), 0, 1.85, 0.5, PAINT, PMAT)
	P("Nose", V(3.4, 0.45, 2), 0, 1.6, -2.55, WHITE, MAT.SmoothPlastic, ang(-22, 0, 0))
	P("Cab", V(2.2, 1.7, 2), 0, 3.25, 0.5, C(45, 55, 75), MAT.Metal)
	P("Visor", V(1.8, 0.4, 0.12), 0, 3.55, -0.56, CYAN, MAT.Neon)
	P("SideStripe", V(0.1, 0.28, 4.6), 1.92, 1.95, 0.4, WHITE, MAT.SmoothPlastic)
	P("SideStripe", V(0.1, 0.28, 4.6), -1.92, 1.95, 0.4, WHITE, MAT.SmoothPlastic)
	P("HoodStripe", V(0.5, 0.05, 1.6), 0, 2.43, -1.3, C(255, 70, 70), MAT.SmoothPlastic)
	P("Antenna", V(0.07, 3, 0.07), -1.65, 3.9, 2, DARK, MAT.Metal, ang(8, 0, 0))
	P("AntennaTip", V(0.3, 0.3, 0.3), -1.65, 5.4, 2.21, C(255, 60, 60), MAT.Neon, nil, BALL)
	P("Exhaust", V(1.2, 0.42, 0.42), 1.8, 1.7, 3.5, STEEL, MAT.Metal, ang(0, 90, 0), CYL)
	P("Exhaust", V(1.2, 0.42, 0.42), -1.8, 1.7, 3.5, STEEL, MAT.Metal, ang(0, -90, 0), CYL)
	if opts.drive == "crawler_tracks" then
		P("Track", V(0.9, 1.3, 5.4), -2.4, 0.65, 0.4, DARK, MAT.Slate)
		P("TrackWheel", V(0.94, 1.1, 1.1), -2.4, 0.65, -2, C(255, 70, 70), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(0.94, 1.1, 1.1), -2.4, 0.65, 2.7, C(255, 70, 70), MAT.SmoothPlastic, nil, CYL)
		P("Track", V(0.9, 1.3, 5.4), 2.4, 0.65, 0.4, DARK, MAT.Slate)
		P("TrackWheel", V(0.94, 1.1, 1.1), 2.4, 0.65, -2, C(255, 70, 70), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(0.94, 1.1, 1.1), 2.4, 0.65, 2.7, C(255, 70, 70), MAT.SmoothPlastic, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(6, 1.3, 1.3), -2.5, 0.7, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.38, 1.38), -2.5, 0.7, 0, C(255, 70, 70), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(6, 1.3, 1.3), 2.5, 0.7, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.38, 1.38), 2.5, 0.7, 0, C(255, 70, 70), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.7, 1.5, 1.5), -2.4, 0.75, -1.6, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.7, 0.7), -2.4, 0.75, -1.6, C(230, 60, 60), MAT.Metal, nil, CYL)
		P("Wheel", V(0.7, 1.5, 1.5), -2.4, 0.75, 2.3, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.7, 0.7), -2.4, 0.75, 2.3, C(230, 60, 60), MAT.Metal, nil, CYL)
		P("Wheel", V(0.7, 1.5, 1.5), 2.4, 0.75, -1.6, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.7, 0.7), 2.4, 0.75, -1.6, C(230, 60, 60), MAT.Metal, nil, CYL)
		P("Wheel", V(0.7, 1.5, 1.5), 2.4, 0.75, 2.3, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.7, 0.7), 2.4, 0.75, 2.3, C(230, 60, 60), MAT.Metal, nil, CYL)
	end
end

-- heavy: genis kutu govde, tekerlek ustu zirh paneller, one kalin tampon, dikey bacalar.
local function build_heavy(opts, P, PAINT, PMAT)
	P("Chassis", V(5, 1.6, 6), 0, 1.9, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.35, 0, DARK, MAT.SmoothPlastic)
	P("Cab", V(3.4, 1.4, 2.6), 0, 3.4, 0.7, C(70, 76, 88), MAT.Metal)
	P("Visor", V(2.6, 0.45, 0.12), 0, 3.6, -0.66, C(255, 190, 60), MAT.Neon)
	P("HoodArmor", V(4, 0.4, 1.6), 0, 2.9, -1.9, STEEL, MAT.DiamondPlate)
	P("Fender", V(1.2, 0.3, 5.8), 3, 2.75, 0, PAINT, PMAT)
	P("Fender", V(1.2, 0.3, 5.8), -3, 2.75, 0, PAINT, PMAT)
	P("Bumper", V(5, 0.9, 0.7), 0, 1, -3.25, STEEL, MAT.Metal)
	P("Lamp", V(0.6, 0.4, 0.2), 2, 2.3, -3.15, C(255, 235, 140), MAT.SmoothPlastic)
	P("Lamp", V(0.6, 0.4, 0.2), -2, 2.3, -3.15, C(255, 235, 140), MAT.SmoothPlastic)
	P("Stack", V(2.4, 0.5, 0.5), 2, 3.9, 2.7, STEEL, MAT.Metal, ang(0, 0, 90), CYL)
	P("Stack", V(2.4, 0.5, 0.5), -2, 3.9, 2.7, STEEL, MAT.Metal, ang(0, 0, -90), CYL)
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.1, 2.4, 6.8), -3, 1.2, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.14, 1.8, 1.8), -3, 1.2, -2.5, YELLOW, MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.14, 1.8, 1.8), -3, 1.2, 2.5, YELLOW, MAT.Metal, nil, CYL)
		P("Track", V(1.1, 2.4, 6.8), 3, 1.2, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.14, 1.8, 1.8), 3, 1.2, -2.5, YELLOW, MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.14, 1.8, 1.8), 3, 1.2, 2.5, YELLOW, MAT.Metal, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(6.8, 2, 2), -2.55, 1.05, 0, C(240, 240, 235), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), -2.55, 1.05, -2, C(255, 146, 38), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), -2.55, 1.05, 2, C(255, 146, 38), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(6.8, 2, 2), 2.55, 1.05, 0, C(240, 240, 235), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), 2.55, 1.05, -2, C(255, 146, 38), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), 2.55, 1.05, 2, C(255, 146, 38), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(1.1, 2.3, 2.3), -3, 1.15, -2.35, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.2, 1.2), -3, 1.15, -2.35, YELLOW, MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.3, 2.3), -3, 1.15, 0, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.2, 1.2), -3, 1.15, 0, YELLOW, MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.3, 2.3), -3, 1.15, 2.35, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.2, 1.2), -3, 1.15, 2.35, YELLOW, MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.3, 2.3), 3, 1.15, -2.35, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.2, 1.2), 3, 1.15, -2.35, YELLOW, MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.3, 2.3), 3, 1.15, 0, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.2, 1.2), 3, 1.15, 0, YELLOW, MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.3, 2.3), 3, 1.15, 2.35, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.2, 1.2), 3, 1.15, 2.35, YELLOW, MAT.Metal, nil, CYL)
	end
end

-- rescue: beyaz-kirmizi, kaput ustunde kirmizi/mavi siren, yan merdiven, on makara ve kanca.
local function build_rescue(opts, P, PAINT, PMAT)
	P("Chassis", V(5, 1.4, 6), 0, 1.9, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.5, 0, C(200, 40, 40), MAT.SmoothPlastic)
	P("Cab", V(3, 1.5, 2.6), 0, 3.35, 0.7, C(238, 238, 242), MAT.SmoothPlastic)
	P("CabStripe", V(3.04, 0.3, 2.64), 0, 3.85, 0.7, C(200, 40, 40), MAT.SmoothPlastic)
	P("Visor", V(2.4, 0.5, 0.15), 0, 3.5, -0.62, CYAN, MAT.Neon)
	P("SirenBase", V(2.6, 0.3, 0.7), 0, 2.75, -1.6, DARK, MAT.SmoothPlastic)
	P("SirenRed", V(0.9, 0.55, 0.55), -0.7, 3.17, -1.6, C(255, 40, 40), MAT.Neon)
	P("SirenBlue", V(0.9, 0.55, 0.55), 0.7, 3.17, -1.6, C(60, 110, 255), MAT.Neon)
	P("LadderRail", V(0.14, 0.14, 3.8), 1.75, 2.72, 0.7, C(200, 205, 215), MAT.Metal)
	P("LadderRail", V(0.14, 0.14, 3.8), 2.35, 2.72, 0.7, C(200, 205, 215), MAT.Metal)
	P("LadderRung", V(0.7, 0.1, 0.12), 2.05, 2.72, -0.8, C(200, 205, 215), MAT.Metal)
	P("LadderRung", V(0.7, 0.1, 0.12), 2.05, 2.72, 0.1, C(200, 205, 215), MAT.Metal)
	P("LadderRung", V(0.7, 0.1, 0.12), 2.05, 2.72, 1, C(200, 205, 215), MAT.Metal)
	P("LadderRung", V(0.7, 0.1, 0.12), 2.05, 2.72, 1.9, C(200, 205, 215), MAT.Metal)
	P("WinchDrum", V(2, 0.9, 0.9), 0, 1.2, -3.1, STEEL, MAT.Metal, nil, CYL)
	P("WinchCable", V(0.08, 0.8, 0.08), 0.7, 0.75, -3.4, DARK, MAT.SmoothPlastic)
	P("WinchHook", V(0.3, 0.3, 0.3), 0.7, 0.3, -3.4, YELLOW, MAT.Metal, nil, BALL)
	P("CrossV", V(0.05, 0.85, 0.26), 1.52, 3.35, 0.7, C(200, 40, 40), MAT.SmoothPlastic)
	P("CrossV", V(0.05, 0.85, 0.26), -1.52, 3.35, 0.7, C(200, 40, 40), MAT.SmoothPlastic)
	P("CrossH", V(0.05, 0.26, 0.85), 1.52, 3.35, 0.7, C(200, 40, 40), MAT.SmoothPlastic)
	P("CrossH", V(0.05, 0.26, 0.85), -1.52, 3.35, 0.7, C(200, 40, 40), MAT.SmoothPlastic)
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.2, 1.8, 6.8), -2.95, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, -2.4, C(220, 40, 40), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 0, C(220, 40, 40), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 2.4, C(220, 40, 40), MAT.SmoothPlastic, nil, CYL)
		P("Track", V(1.2, 1.8, 6.8), 2.95, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, -2.4, C(220, 40, 40), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 0, C(220, 40, 40), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 2.4, C(220, 40, 40), MAT.SmoothPlastic, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(7, 1.9, 1.9), -2.6, 1, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), -2.6, 1, 0, C(220, 40, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(7, 1.9, 1.9), 2.6, 1, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), 2.6, 1, 0, C(220, 40, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, -2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), -2.9, 1.1, -2.1, C(220, 40, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, 2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), -2.9, 1.1, 2.1, C(220, 40, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, -2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), 2.9, 1.1, -2.1, C(220, 40, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, 2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), 2.9, 1.1, 2.1, C(220, 40, 40), MAT.Metal, nil, CYL)
	end
end

-- military: haki, yanda alcak taret ve namlu, bidonlar, uzun anten, egik on zirh.
local function build_military(opts, P, PAINT, PMAT)
	P("Chassis", V(5, 1.4, 6), 0, 1.9, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.45, 0, C(45, 52, 38), MAT.SmoothPlastic)
	P("Glacis", V(4.6, 0.45, 2), 0, 2, -2.5, PAINT, PMAT, ang(-28, 0, 0))
	P("Cab", V(2.9, 1.5, 2.6), 0, 3.35, 0.7, C(62, 74, 50), MAT.Metal)
	P("Visor", V(2.1, 0.4, 0.14), 0, 3.5, -0.62, C(110, 255, 120), MAT.Neon)
	P("CamoA", V(1.8, 0.06, 1), -1.1, 2.63, -1, C(48, 58, 36), MAT.SmoothPlastic)
	P("CamoB", V(1.2, 0.06, 0.9), 1.3, 2.63, -1.1, C(118, 108, 66), MAT.SmoothPlastic)
	P("TurretRing", V(0.3, 1.3, 1.3), 2.15, 2.75, 2.3, DARK, MAT.Metal, ang(0, 0, 90), CYL)
	P("TurretBody", V(1.3, 0.7, 1.4), 2.15, 3.25, 2.3, C(70, 82, 55), MAT.Metal)
	P("Barrel", V(2.8, 0.2, 0.2), 2.15, 3.3, 0.5, DARK, MAT.Metal, ang(0, 90, 0), CYL)
	P("FuelCan", V(0.7, 0.95, 0.5), -2.1, 3.08, 1.9, C(75, 90, 50), MAT.SmoothPlastic)
	P("FuelCan", V(0.7, 0.95, 0.5), -2.1, 3.08, 2.7, C(75, 90, 50), MAT.SmoothPlastic)
	P("AntennaBase", V(0.3, 0.3, 0.3), -2.4, 2.75, 3, STEEL, MAT.Metal)
	P("Antenna", V(0.07, 3.4, 0.07), -2.4, 4.3, 3, DARK, MAT.Metal, ang(6, 0, 0))
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.2, 1.8, 6.8), -2.95, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, -2.4, C(80, 92, 56), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 0, C(80, 92, 56), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 2.4, C(80, 92, 56), MAT.SmoothPlastic, nil, CYL)
		P("Track", V(1.2, 1.8, 6.8), 2.95, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, -2.4, C(80, 92, 56), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 0, C(80, 92, 56), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 2.4, C(80, 92, 56), MAT.SmoothPlastic, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(7, 1.9, 1.9), -2.6, 1, 0, C(110, 118, 90), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), -2.6, 1, -1.8, DARK, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), -2.6, 1, 1.8, DARK, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(7, 1.9, 1.9), 2.6, 1, 0, C(110, 118, 90), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), 2.6, 1, -1.8, DARK, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), 2.6, 1, 1.8, DARK, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.8, 2, 2), -2.9, 1, -2.4, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), -2.9, 1, -2.4, C(80, 92, 56), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2, 2), -2.9, 1, 0, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), -2.9, 1, 0, C(80, 92, 56), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2, 2), -2.9, 1, 2.4, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), -2.9, 1, 2.4, C(80, 92, 56), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2, 2), 2.9, 1, -2.4, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), 2.9, 1, -2.4, C(80, 92, 56), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2, 2), 2.9, 1, 0, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), 2.9, 1, 0, C(80, 92, 56), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2, 2), 2.9, 1, 2.4, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 0.9, 0.9), 2.9, 1, 2.4, C(80, 92, 56), MAT.Metal, nil, CYL)
	end
end

-- cyber: koseli egik yan paneller, neon seritler, ince dikey vizor, arka yuzgecler.
local function build_cyber(opts, P, PAINT, PMAT)
	P("Chassis", V(4.8, 1.4, 5.8), 0, 1.9, 0.1, PAINT, PMAT)
	P("SidePanel", V(0.35, 1.5, 4.8), 2.55, 1.95, 0, C(28, 32, 48), MAT.Metal, ang(0, 0, 14))
	P("SidePanel", V(0.35, 1.5, 4.8), -2.55, 1.95, 0, C(28, 32, 48), MAT.Metal, ang(0, 0, -14))
	P("FrontWedge", V(4.4, 0.5, 1.7), 0, 1.9, -2.55, PAINT, PMAT, ang(-30, 0, 0))
	P("Cab", V(2.6, 1.5, 2.6), 0, 3.35, 0.7, C(30, 34, 52), MAT.Metal)
	P("Visor", V(0.5, 1, 0.12), 0, 3.4, -0.66, CYAN, MAT.Neon)
	P("VisorWing", V(1, 0.2, 0.12), 0.95, 3.7, -0.66, CYAN, MAT.Neon, ang(0, 0, 20))
	P("VisorWing", V(1, 0.2, 0.12), -0.95, 3.7, -0.66, CYAN, MAT.Neon, ang(0, 0, -20))
	P("NeonStrip", V(0.08, 0.14, 4.4), 2.82, 1.7, 0, C(255, 40, 200), MAT.Neon)
	P("NeonStrip", V(0.08, 0.14, 4.4), -2.82, 1.7, 0, C(255, 40, 200), MAT.Neon)
	P("HoodStrip", V(0.14, 0.05, 1.7), 0, 2.62, -1.5, CYAN, MAT.Neon)
	P("Fin", V(0.12, 1.5, 1.5), 1.9, 3.6, 2.8, PAINT, PMAT, ang(-20, 0, 0))
	P("Fin", V(0.12, 1.5, 1.5), -1.9, 3.6, 2.8, PAINT, PMAT, ang(-20, 0, 0))
	if opts.drive == "crawler_tracks" then
		P("Track", V(1, 1.6, 6.4), -3, 0.8, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.04, 1, 1), -3, 0.8, -2.2, CYAN, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.04, 1, 1), -3, 0.8, 0, CYAN, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.04, 1, 1), -3, 0.8, 2.2, CYAN, MAT.SmoothPlastic, nil, CYL)
		P("Track", V(1, 1.6, 6.4), 3, 0.8, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.04, 1, 1), 3, 0.8, -2.2, CYAN, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.04, 1, 1), 3, 0.8, 0, CYAN, MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.04, 1, 1), 3, 0.8, 2.2, CYAN, MAT.SmoothPlastic, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(6.8, 1.7, 1.7), -2.7, 0.9, 0, C(25, 28, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.78, 1.78), -2.7, 0.9, 0, CYAN, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(6.8, 1.7, 1.7), 2.7, 0.9, 0, C(25, 28, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.78, 1.78), 2.7, 0.9, 0, CYAN, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.7, 2, 2), -2.95, 1, -2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.9, 0.9), -2.95, 1, -2.1, C(255, 40, 200), MAT.Metal, nil, CYL)
		P("Wheel", V(0.7, 2, 2), -2.95, 1, 2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.9, 0.9), -2.95, 1, 2.1, C(255, 40, 200), MAT.Metal, nil, CYL)
		P("Wheel", V(0.7, 2, 2), 2.95, 1, -2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.9, 0.9), 2.95, 1, -2.1, C(255, 40, 200), MAT.Metal, nil, CYL)
		P("Wheel", V(0.7, 2, 2), 2.95, 1, 2.1, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.75, 0.9, 0.9), 2.95, 1, 2.1, C(255, 40, 200), MAT.Metal, nil, CYL)
	end
end

-- plasma: iki plazma bobini, parlayan kureler, yari saydam on kalkan.
local function build_plasma(opts, P, PAINT, PMAT)
	P("Chassis", V(5, 1.4, 6), 0, 1.9, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.5, 0, DARK, MAT.SmoothPlastic)
	P("Cab", V(2.8, 1.5, 2.6), 0, 3.35, 0.7, C(36, 40, 70), MAT.Metal)
	P("Visor", V(2.2, 0.4, 0.14), 0, 3.5, -0.62, C(180, 110, 255), MAT.Neon)
	P("CoilCore", V(1.6, 0.6, 0.6), 2.1, 3.4, -1.7, C(210, 130, 60), MAT.Metal, ang(0, 0, 90), CYL)
	P("CoilCore", V(1.6, 0.6, 0.6), -2.1, 3.4, -1.7, C(210, 130, 60), MAT.Metal, ang(0, 0, -90), CYL)
	P("CoilRing", V(0.2, 1, 1), 2.1, 3, -1.7, STEEL, MAT.Metal, ang(0, 0, 90), CYL)
	P("CoilRing", V(0.2, 1, 1), -2.1, 3, -1.7, STEEL, MAT.Metal, ang(0, 0, -90), CYL)
	P("CoilRing", V(0.2, 1, 1), 2.1, 3.8, -1.7, STEEL, MAT.Metal, ang(0, 0, 90), CYL)
	P("CoilRing", V(0.2, 1, 1), -2.1, 3.8, -1.7, STEEL, MAT.Metal, ang(0, 0, -90), CYL)
	P("CoilOrb", V(0.8, 0.8, 0.8), 2.1, 4.5, -1.7, C(150, 100, 255), MAT.Neon, nil, BALL)
	P("CoilOrb", V(0.8, 0.8, 0.8), -2.1, 4.5, -1.7, C(150, 100, 255), MAT.Neon, nil, BALL)
	P("CenterOrb", V(1.2, 1.2, 1.2), 0, 3.2, -1.8, C(110, 220, 255), MAT.Neon, nil, BALL)
	P("Arc", V(1.2, 0.12, 0.12), 1.2, 3.2, -1.8, C(170, 130, 255), MAT.SmoothPlastic)
	P("Arc", V(1.2, 0.12, 0.12), -1.2, 3.2, -1.8, C(170, 130, 255), MAT.SmoothPlastic)
	do local s = P("ShieldPane", V(4.4, 1.7, 0.12), 0, 3.55, -2.65, C(150, 120, 255), MAT.Glass); s.Transparency = 0.6 end
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.2, 1.8, 6.8), -2.95, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, -2.4, C(160, 100, 255), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 0, C(160, 100, 255), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 2.4, C(160, 100, 255), MAT.SmoothPlastic, nil, CYL)
		P("Track", V(1.2, 1.8, 6.8), 2.95, 0.9, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, -2.4, C(160, 100, 255), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 0, C(160, 100, 255), MAT.SmoothPlastic, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 2.4, C(160, 100, 255), MAT.SmoothPlastic, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(7, 1.9, 1.9), -2.6, 1, 0, C(35, 40, 70), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), -2.6, 1, 0, C(160, 100, 255), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(7, 1.9, 1.9), 2.6, 1, 0, C(35, 40, 70), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), 2.6, 1, 0, C(160, 100, 255), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, -2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1, 1), -2.9, 1.1, -2, C(160, 100, 255), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, 2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1, 1), -2.9, 1.1, 2, C(160, 100, 255), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, -2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1, 1), 2.9, 1.1, -2, C(160, 100, 255), MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, 2, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1, 1), 2.9, 1.1, 2, C(160, 100, 255), MAT.Metal, nil, CYL)
	end
end

-- titan: en genis/agir govde, 6 tekerlek/buyuk palet, yan zirh, 4 baca, genis kabin.
local function build_titan(opts, P, PAINT, PMAT)
	P("Chassis", V(5, 1.5, 6), 0, 1.95, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.4, 0, DARK, MAT.SmoothPlastic)
	P("SideArmor", V(1.2, 0.7, 6.2), 3, 2.9, 0, C(90, 95, 108), MAT.DiamondPlate)
	P("SideArmor", V(1.2, 0.7, 6.2), -3, 2.9, 0, C(90, 95, 108), MAT.DiamondPlate)
	P("Bumper", V(5, 1, 0.5), 0, 1.1, -3.35, STEEL, MAT.Metal)
	P("Cab", V(3.8, 1.9, 2.8), 0, 3.15, 0.7, C(80, 86, 100), MAT.Metal)
	P("Visor", V(3, 0.5, 0.14), 0, 3.6, -0.77, C(255, 90, 60), MAT.Neon)
	P("FrontStack", V(2.4, 0.55, 0.55), 2.3, 3.9, -1.8, STEEL, MAT.Metal, ang(0, 0, 90), CYL)
	P("FrontStack", V(2.4, 0.55, 0.55), -2.3, 3.9, -1.8, STEEL, MAT.Metal, ang(0, 0, -90), CYL)
	P("RearStack", V(2.4, 0.55, 0.55), 2.3, 3.9, 2.9, STEEL, MAT.Metal, ang(0, 0, 90), CYL)
	P("RearStack", V(2.4, 0.55, 0.55), -2.3, 3.9, 2.9, STEEL, MAT.Metal, ang(0, 0, -90), CYL)
	P("Lamp", V(0.7, 0.5, 0.4), 1.6, 3, -0.9, C(255, 240, 170), MAT.SmoothPlastic)
	P("Lamp", V(0.7, 0.5, 0.4), -1.6, 3, -0.9, C(255, 240, 170), MAT.SmoothPlastic)
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.1, 2.6, 7), -3, 1.3, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.14, 1.6, 1.6), -3, 1.3, -2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.14, 1.6, 1.6), -3, 1.3, 0, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.14, 1.6, 1.6), -3, 1.3, 2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("Track", V(1.1, 2.6, 7), 3, 1.3, 0, DARK, MAT.Slate)
		P("TrackWheel", V(1.14, 1.6, 1.6), 3, 1.3, -2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.14, 1.6, 1.6), 3, 1.3, 0, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.14, 1.6, 1.6), 3, 1.3, 2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(7, 2, 2), -2.55, 1.05, 0, C(235, 235, 230), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), -2.55, 1.05, -2, C(230, 150, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), -2.55, 1.05, 2, C(230, 150, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(7, 2, 2), 2.55, 1.05, 0, C(235, 235, 230), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), 2.55, 1.05, -2, C(230, 150, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 2.08, 2.08), 2.55, 1.05, 2, C(230, 150, 40), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(1.1, 2.4, 2.4), -3, 1.2, -2.3, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.4, 1.4), -3, 1.2, -2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.4, 2.4), -3, 1.2, 0, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.4, 1.4), -3, 1.2, 0, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.4, 2.4), -3, 1.2, 2.3, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.4, 1.4), -3, 1.2, 2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.4, 2.4), 3, 1.2, -2.3, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.4, 1.4), 3, 1.2, -2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.4, 2.4), 3, 1.2, 0, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.4, 1.4), 3, 1.2, 0, C(230, 150, 40), MAT.Metal, nil, CYL)
		P("Wheel", V(1.1, 2.4, 2.4), 3, 1.2, 2.3, DARK, MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(1.15, 1.4, 1.4), 3, 1.2, 2.3, C(230, 150, 40), MAT.Metal, nil, CYL)
	end
end

-- omega: ince govde etrafinda dikdortgen halkalar, parlak hatlar, yuzen cekirdek.
local function build_omega(opts, P, PAINT, PMAT)
	P("Chassis", V(4.4, 1.3, 6), 0, 1.95, 0, PAINT, PMAT)
	P("Nose", V(2.8, 0.45, 1.7), 0, 1.55, -2.6, WHITE, MAT.SmoothPlastic, ang(-18, 0, 0))
	P("Cab", V(2.6, 1.4, 2.6), 0, 3.4, 0.7, C(22, 25, 40), MAT.Metal)
	P("Visor", V(2, 0.28, 0.12), 0, 3.6, -0.66, C(120, 230, 255), MAT.Neon)
	P("RingTop", V(4.8, 0.18, 0.35), 0, 2.72, -1.9, WHITE, MAT.Metal)
	P("RingBottom", V(4.8, 0.18, 0.35), 0, 1.28, -1.9, WHITE, MAT.Metal)
	P("RingSide", V(0.18, 1.7, 0.35), 2.4, 2, -1.9, WHITE, MAT.Metal)
	P("RingSide", V(0.18, 1.7, 0.35), -2.4, 2, -1.9, WHITE, MAT.Metal)
	P("RingTop", V(4.8, 0.18, 0.35), 0, 2.72, 1.5, WHITE, MAT.Metal)
	P("RingBottom", V(4.8, 0.18, 0.35), 0, 1.28, 1.5, WHITE, MAT.Metal)
	P("RingSide", V(0.18, 1.7, 0.35), 2.4, 2, 1.5, WHITE, MAT.Metal)
	P("RingSide", V(0.18, 1.7, 0.35), -2.4, 2, 1.5, WHITE, MAT.Metal)
	P("GlowLine", V(0.07, 0.07, 5), 1.95, 2.64, 0, C(120, 230, 255), MAT.Neon)
	P("GlowLine", V(0.07, 0.07, 5), -1.95, 2.64, 0, C(120, 230, 255), MAT.Neon)
	P("Core", V(0.8, 0.8, 0.8), 0, 3.3, -1.9, C(255, 255, 255), MAT.Neon, nil, BALL)
	if opts.drive == "crawler_tracks" then
		P("Track", V(0.9, 1.4, 6.4), -2.9, 0.7, 0, C(30, 34, 50), MAT.Slate)
		P("TrackWheel", V(0.94, 1, 1), -2.9, 0.7, -2.2, WHITE, MAT.Metal, nil, CYL)
		P("TrackWheel", V(0.94, 1, 1), -2.9, 0.7, 0, WHITE, MAT.Metal, nil, CYL)
		P("TrackWheel", V(0.94, 1, 1), -2.9, 0.7, 2.2, WHITE, MAT.Metal, nil, CYL)
		P("Track", V(0.9, 1.4, 6.4), 2.9, 0.7, 0, C(30, 34, 50), MAT.Slate)
		P("TrackWheel", V(0.94, 1, 1), 2.9, 0.7, -2.2, WHITE, MAT.Metal, nil, CYL)
		P("TrackWheel", V(0.94, 1, 1), 2.9, 0.7, 0, WHITE, MAT.Metal, nil, CYL)
		P("TrackWheel", V(0.94, 1, 1), 2.9, 0.7, 2.2, WHITE, MAT.Metal, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(6.6, 1.5, 1.5), -2.6, 0.8, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.58, 1.58), -2.6, 0.8, 0, C(80, 200, 235), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(6.6, 1.5, 1.5), 2.6, 0.8, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.58, 1.58), 2.6, 0.8, 0, C(80, 200, 235), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.6, 2, 2), -2.85, 1, -2.2, C(25, 28, 40), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.65, 1.3, 1.3), -2.85, 1, -2.2, WHITE, MAT.Metal, nil, CYL)
		P("Wheel", V(0.6, 2, 2), -2.85, 1, 2.2, C(25, 28, 40), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.65, 1.3, 1.3), -2.85, 1, 2.2, WHITE, MAT.Metal, nil, CYL)
		P("Wheel", V(0.6, 2, 2), 2.85, 1, -2.2, C(25, 28, 40), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.65, 1.3, 1.3), 2.85, 1, -2.2, WHITE, MAT.Metal, nil, CYL)
		P("Wheel", V(0.6, 2, 2), 2.85, 1, 2.2, C(25, 28, 40), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.65, 1.3, 1.3), 2.85, 1, 2.2, WHITE, MAT.Metal, nil, CYL)
	end
end

-- legendary: altin/beyaz, kanat paneller, kaputta tac.
local function build_legendary(opts, P, PAINT, PMAT)
	P("Chassis", V(5, 1.4, 6), 0, 1.9, 0, PAINT, PMAT)
	P("ChassisStripe", V(5.1, 0.35, 6.1), 0, 1.5, 0, WHITE, MAT.SmoothPlastic)
	P("Cab", V(3, 1.5, 2.6), 0, 3.35, 0.7, C(245, 245, 248), MAT.Metal)
	P("CabTrim", V(3.08, 0.18, 2.68), 0, 3.9, 0.7, GOLD, MAT.Metal)
	P("Visor", V(2.4, 0.5, 0.15), 0, 3.5, -0.62, C(255, 235, 150), MAT.Neon)
	P("WingA", V(0.1, 1.6, 3.6), 2.6, 3, 1.4, WHITE, MAT.Metal, ang(0, 0, -22))
	P("WingA", V(0.1, 1.6, 3.6), -2.6, 3, 1.4, WHITE, MAT.Metal, ang(0, 0, 22))
	P("WingB", V(0.1, 1.1, 3), 3, 2.6, 1.7, GOLD, MAT.Metal, ang(0, 0, -22))
	P("WingB", V(0.1, 1.1, 3), -3, 2.6, 1.7, GOLD, MAT.Metal, ang(0, 0, 22))
	P("WingC", V(0.1, 0.7, 2.4), 3.3, 2.3, 2, WHITE, MAT.Metal, ang(0, 0, -22))
	P("WingC", V(0.1, 0.7, 2.4), -3.3, 2.3, 2, WHITE, MAT.Metal, ang(0, 0, 22))
	P("CrownBand", V(2, 0.3, 0.6), 0, 2.75, -1.9, GOLD, MAT.Metal)
	P("CrownSpike", V(0.22, 0.8, 0.22), -0.8, 3.25, -1.9, GOLD, MAT.Metal)
	P("CrownSpike", V(0.22, 1.1, 0.22), -0.4, 3.4, -1.9, GOLD, MAT.Metal)
	P("CrownSpike", V(0.22, 1.4, 0.22), 0, 3.55, -1.9, GOLD, MAT.Metal)
	P("CrownSpike", V(0.22, 1.1, 0.22), 0.4, 3.4, -1.9, GOLD, MAT.Metal)
	P("CrownSpike", V(0.22, 0.8, 0.22), 0.8, 3.25, -1.9, GOLD, MAT.Metal)
	P("CrownGem", V(0.4, 0.4, 0.4), 0, 2.75, -2.2, C(255, 235, 150), MAT.Neon, nil, BALL)
	P("Prow", V(3.6, 0.5, 0.6), 0, 1.2, -3.25, GOLD, MAT.Metal)
	if opts.drive == "crawler_tracks" then
		P("Track", V(1.2, 1.8, 6.8), -2.95, 0.9, 0, C(235, 235, 238), MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, -2.4, GOLD, MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 0, GOLD, MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), -2.95, 0.9, 2.4, GOLD, MAT.Metal, nil, CYL)
		P("Track", V(1.2, 1.8, 6.8), 2.95, 0.9, 0, C(235, 235, 238), MAT.Slate)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, -2.4, GOLD, MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 0, GOLD, MAT.Metal, nil, CYL)
		P("TrackWheel", V(1.24, 1.1, 1.1), 2.95, 0.9, 2.4, GOLD, MAT.Metal, nil, CYL)
	elseif opts.drive == "amphibious_floats" then
		P("Float", V(7, 1.9, 1.9), -2.6, 1, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), -2.6, 1, 0, C(255, 205, 60), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("Float", V(7, 1.9, 1.9), 2.6, 1, 0, WHITE, MAT.SmoothPlastic, ang(0, 90, 0), CYL)
		P("FloatBand", V(0.6, 1.98, 1.98), 2.6, 1, 0, C(255, 205, 60), MAT.SmoothPlastic, ang(0, 90, 0), CYL)
	else
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, -2, C(240, 240, 244), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), -2.9, 1.1, -2, GOLD, MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), -2.9, 1.1, 2, C(240, 240, 244), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), -2.9, 1.1, 2, GOLD, MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, -2, C(240, 240, 244), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), 2.9, 1.1, -2, GOLD, MAT.Metal, nil, CYL)
		P("Wheel", V(0.8, 2.2, 2.2), 2.9, 1.1, 2, C(240, 240, 244), MAT.SmoothPlastic, nil, CYL)
		P("Hub", V(0.85, 1.2, 1.2), 2.9, 1.1, 2, GOLD, MAT.Metal, nil, CYL)
	end
end

local BUILDERS = {
	starter = build_starter,
	scout = build_scout,
	heavy = build_heavy,
	rescue = build_rescue,
	military = build_military,
	cyber = build_cyber,
	plasma = build_plasma,
	titan = build_titan,
	omega = build_omega,
	legendary = build_legendary,
}

local DEFAULT_PAINT = {
	starter = C(255, 146, 38),
	scout = C(40, 190, 160),
	heavy = C(225, 165, 35),
	rescue = C(238, 238, 242),
	military = C(84, 98, 60),
	cyber = C(30, 30, 45),
	plasma = C(60, 70, 140),
	titan = C(150, 152, 160),
	omega = C(235, 240, 250),
	legendary = C(255, 200, 50),
}

local DEFAULT_MAT = {
	starter = MAT.SmoothPlastic,
	scout = MAT.SmoothPlastic,
	heavy = MAT.SmoothPlastic,
	rescue = MAT.SmoothPlastic,
	military = MAT.SmoothPlastic,
	cyber = MAT.SmoothPlastic,
	plasma = MAT.SmoothPlastic,
	titan = MAT.SmoothPlastic,
	omega = MAT.SmoothPlastic,
	legendary = MAT.Metal,
}

function TankModels.Build(tankId, opts, piece)
	opts = opts or {}
	local id = BUILDERS[tankId] and tankId or "starter"
	local list = {}
	local function P(...)
		local part = piece(...)
		list[#list + 1] = part
		return part
	end
	BUILDERS[id](opts, P, opts.paint or DEFAULT_PAINT[id], opts.paintMaterial or DEFAULT_MAT[id])
	return list
end

return TankModels

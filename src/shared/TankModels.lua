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

-- Ortak yürüyüş takımı ve kasa bağlantıları. Yön -Z, üst güverte kargo için boş.
local ink, pearl = C(17,24,42), C(233,242,248)
local metal, glow, shell = MAT.Metal, MAT.Neon, MAT.SmoothPlastic
local face = ang(0,90,0)
local sides = {-1,1}
local function runningGear(P,drive,trim,accent,axles,radius)
	for _,s in ipairs(sides) do
		local floating = drive == "amphibious_floats"
		local tracks = drive == "crawler_tracks"
		if floating then
			P("Pontoon",V(1.48,1.42,6.2),s*2.78,0.88,0,ink,MAT.Rubber)
			P("Keel",V(0.14,0.32,5.9),s*3.51,0.88,0,trim,metal)
			for _,z in ipairs({-2.9,2.9}) do
				P("FloatCap",V(1.48,1.42,1.36),s*2.78,0.88,z,trim,shell,nil,BALL)
			end
		else
			local r = tracks and 0.81 or radius
			if tracks then
				P("Track",V(1.27,1.7,4.55),s*2.78,0.88,0,ink,MAT.Rubber)
				P("Tread",V(1.3,0.19,4.8),s*2.78,0.1,0,DARK,MAT.DiamondPlate)
			end
			local count = tracks and 4 or axles
			for n=1,count do
				local z = ((n-1)/(count-1)-0.5)*(tracks and 4.55 or 4.28)
				P("Tyre",V(1.32,2*r,2*r),2.78*s,r,z,ink,MAT.Rubber,nil,CYL)
				P("Rim",V(0.12,r*1.4,r*1.4),3.44*s,r,z,trim,metal,nil,CYL)
				P("Axle",V(0.12,r*0.67,r*0.67),3.54*s,r,z,accent,shell,nil,CYL)
			end
		end
	end
end

local function frame(o,P,paint,mat,width,trim,light,axles,r,roof)
	P("Chassis",V(width,1.18,5.86),0,1.83,0.1,paint,mat)
	P("Undertray",V(4.55,0.44,5.75),0,1.15,0.15,ink,metal)
	P("Cab",V(3.16,1.42,2.85),0,3.1,0.1,ink,metal)
	P("Visor",V(2.84,0.66,0.16),0,3.27,-1.39,light,glow,ang(-12,0,0))
	P("Crown",V(roof,0.3,3.25),0,3.94,0.05,paint,mat)
	P("Brow",V(3.28,0.16,0.31),0,3.73,-1.49,trim,metal)
	P("Hood",V(3.25,0.32,1.54),0,2.45,-2.09,trim,metal,ang(-11,0,0))
	for _,s in ipairs(sides) do
		P("SideGlass",V(0.09,0.73,2.15),s*1.6,3.22,0,C(39,78,104),MAT.Glass)
		P("RearLamp",V(0.68,0.25,0.18),s*1.87,1.94,3.08,C(255,68,36),glow)
		P("Headlight",V(0.65,0.29,0.19),s*1.62,1.9,-2.86,light,glow)
	end
	runningGear(P,o.drive,trim,light,axles,r)
end

-- İki kişilik keşif buggy'si, açık yaylar ve rüzgârlık.
local function build_scout(o,P,p,m)
	frame(o,P,p,m,4.12,pearl,C(113,255,208),2,0.93,3.35)
	for _,s in ipairs(sides) do
		P("Runner",V(0.4,0.38,5.4),s*2.26,2.07,0,p,m)
		P("Brace",V(0.21,1.56,0.24),s*2.02,2.94,0.78,pearl,metal,ang(34,0,0))
		P("Fin",V(0.24,1.12,1.85),s*2.31,2.79,2.05,p,m,ang(23,0,0))
		for _,z in ipairs({-2.14,2.14}) do
			P("Mudguard",V(1.26,0.2,1.84),s*2.8,2.07,z,p,m,ang(z*4,0,0))
		end
	end
	P("Spoiler",V(5.18,0.16,0.65),0,3.67,1.75,pearl,metal,ang(12,0,0))
end

-- Maden çekicisi, köşeli teker mahfazaları ve ön kaldırma plakası.
local function build_heavy(o,P,p,m)
	frame(o,P,p,m,4.96,DARK,YELLOW,3,1.05,4.5)
	for _,s in ipairs(sides) do
		P("Sill",V(1.5,0.65,6.24),s*2.77,2.46,0,p,m)
		P("Winch",V(1.3,1.18,1.18),s*2.58,3.26,0.56,ink,metal,nil,CYL)
		P("Hub",V(0.19,0.77,0.77),s*3.27,3.26,0.56,YELLOW,metal,nil,CYL)
		for i=-1,1 do P("Hazard",V(0.08,0.52,0.29),s*3.53,2.46,i*0.67-1.61,ink,shell,ang(-29,0,0)) end
	end
	P("Blade",V(6.7,1.02,0.32),0,1.04,-3.32,STEEL,MAT.DiamondPlate,ang(-14,0,0))
	P("Lip",V(6.88,0.18,0.41),0,0.55,-3.43,YELLOW,metal)
end

local function build_rescue(o,P,p,m)
	frame(o,P,p,m,4.8,RED,C(139,240,255),3,0.94,3.65)
	for _,s in ipairs(sides) do
		P("MedBay",V(1.55,1.81,4.95),s*2.56,2.94,0.32,p,m)
		P("Reflector",V(0.09,0.25,4.98),s*3.36,2.41,0.32,RED,shell)
		P("Badge",V(0.13,1.14,1.2),s*3.4,3.16,-0.42,pearl,shell)
		for _,k in ipairs({0,90}) do P("Aid",V(0.11,0.28,0.92),s*3.5,3.16,-0.42,C(0,148,160),shell,ang(k,0,0)) end
		P("Beacon",V(1.12,0.36,0.68),s*2.55,3.95,-1.52,s<0 and CYAN or RED,glow)
		P("Locker",V(0.98,1.2,0.15),s*2.55,3.03,2.84,STEEL,MAT.DiamondPlate)
	end
end

-- Arazi arama aracı, kafesli farlar ve sefer çantaları.
local function build_military(o,P,p,m)
	local sand = C(191,167,119)
	frame(o,P,p,m,4.68,sand,C(255,200,94),2,1.14,3.95)
	for _,s in ipairs(sides) do
		P("Arch",V(1.4,0.35,6.15),s*2.8,2.52,0,p,m)
		P("Pack",V(1.27,1.14,2.21),s*2.62,3.18,1.43,sand,MAT.Fabric)
		for _,z in ipairs({0.88,1.98}) do P("Strap",V(1.31,1.19,0.22),s*2.62,3.18,z,ink,MAT.Rubber) end
		P("Guard",V(0.26,1.55,0.26),s*2.16,1.75,-3.08,ink,metal,ang(-11,0,0))
		P("Cage",V(0.18,1.43,0.22),s*1.85,3.18,-1.16,sand,metal,ang(-19,0,0))
	end
	P("TowRail",V(5.5,0.27,0.28),0,1.43,-3.18,ink,metal)
	P("Radio",V(0.11,2.28,0.11),-2.65,4.47,2.39,ink,metal,ang(13,0,0))
end

local function build_cyber(o,P,p,m)
	local mint = C(40,255,223)
	frame(o,P,p,m,4.36,C(80,52,145),mint,2,0.94,3.56)
	for _,s in ipairs(sides) do
		for _,d in ipairs(sides) do
			P("Facet",V(1.57,0.96,3.08),s*2.62,2.67,d*1.6,p,m,ang(11*d,0,0))
			P("LightRail",V(0.11,0.16,3.09),s*3.42,2.65,d*1.6,d<0 and mint or C(252,58,196),glow,ang(11*d,0,0))
		end
		P("Louver",V(0.42,0.48,3.7),s*2.32,3.52,0.61,ink,metal,ang(9,0,0))
		P("Circuit",V(0.16,0.1,3.4),s*2.32,3.78,0.61,mint,glow,ang(9,0,0))
	end
end

local function build_plasma(o,P,p,m)
	local violet = C(184,99,255)
	frame(o,P,p,m,4.72,pearl,violet,3,0.93,4.28)
	for _,s in ipairs(sides) do
		P("Cradle",V(1.52,0.41,5.72),s*2.61,2.22,0,p,m)
		P("Cell",V(4.64,1.07,1.07),s*2.65,3.06,0,violet,glow,face,CYL)
		for _,z in ipairs({-2.23,-0.85,0.85,2.23}) do
			P("Coil",V(0.36,1.52,1.52),s*2.65,3.06,z,pearl,metal,face,CYL)
		end
		P("Spine",V(0.44,0.24,4.69),s*2.65,3.78,0,p,m)
		P("Collector",V(0.64,0.64,0.64),s*2.65,3.06,-2.34,CYAN,glow,nil,BALL)
	end
end

local function build_titan(o,P,p,m)
	local bronze = C(215,116,52)
	frame(o,P,p,m,5.04,bronze,C(255,161,58),3,1.06,4.9)
	for _,s in ipairs(sides) do
		P("Gantry",V(1.22,1.14,5.87),s*2.65,2.78,0,p,m)
		P("Beam",V(0.27,0.31,5.99),s*3.29,2.94,0,ink,metal)
		for _,z in ipairs({-2.27,0,2.27}) do
			P("Rib",V(1.31,1.45,0.4),s*2.72,2.97,z,bronze,metal)
			P("Bolt",V(0.16,0.25,0.25),s*3.45,2.96,z,pearl,metal,nil,CYL)
		end
		P("Lift",V(1.69,0.93,0.93),s*2.52,3.97,2.49,ink,metal,ang(0,0,90),CYL)
		P("Beacon",V(0.26,1,1),s*2.52,4.82,2.49,YELLOW,glow,ang(0,0,90),CYL)
	end
end

local function build_omega(o,P,p,m)
	local blue = C(57,144,255)
	frame(o,P,p,m,4.44,C(37,59,100),CYAN,2,1.04,3.61)
	for _,s in ipairs(sides) do
		P("Wing",V(1.53,0.58,5.85),s*2.53,2.68,0,p,m,ang(8,0,0))
		P("Tip",V(0.19,0.5,4.12),s*3.32,2.91,0.64,blue,metal,ang(8,0,0))
		P("Rudder",V(0.25,1.26,2.13),s*2.7,3.76,2.3,p,m,ang(29,0,0))
		P("Fan",V(1.16,1.65,1.65),s*2.61,2.31,2.76,ink,metal,face,CYL)
		P("Ring",V(0.17,1.36,1.36),s*2.61,2.31,3.37,CYAN,glow,face,CYL)
		P("Cap",V(0.24,0.93,0.93),s*2.61,2.31,3.45,blue,metal,face,CYL)
	end
	P("OmegaLens",V(0.19,0.91,0.91),0,2,-2.87,blue,glow,face,CYL)
end

-- Güneş kuşu: üç katlı kanatlar, kristal burun, altın çerçeveli çift güneş diski.
local function build_legendary(o,P,p,m)
	local gold,night,azure = C(255,183,54),C(20,26,60),C(58,238,255)
	frame(o,P,p,m,4.76,gold,azure,3,1.02,4.14)
	P("Mantle",V(4.68,0.52,1.28),0,2.29,-2.19,night,metal,ang(-14,0,0))
	P("SunMount",V(0.3,1.45,1.45),0,1.87,-2.93,gold,metal,face,CYL)
	P("Eclipse",V(0.17,1.14,1.14),0,1.87,-3.14,night,metal,face,CYL)
	P("Crystal",V(0.67,0.67,0.26),0,1.87,-3.27,azure,glow,ang(0,0,45))
	for _,s in ipairs(sides) do
		P("Shoulder",V(1.46,1.22,5.89),s*2.55,2.66,0,night,metal)
		P("GoldRail",V(1.48,0.18,5.94),s*2.62,2.18,0,gold,metal)
		P("Cheek",V(0.29,0.29,1.69),s*1.36,2.79,-2.12,gold,metal,ang(-20,-s*19,0))
		P("Crest",V(0.28,0.32,2.07),s*1.81,3.81,-0.84,pearl,metal,ang(-5,0,0))
		for i=0,2 do
			local x,y,z = s*(2.03+i*0.46),3.45-i*0.08,0.56-i*0.61
			local tilt = ang(11+i*4,0,-s*10)
			P("Plume",V(0.48,0.56,4.61-i*0.53),x,y,z,i==1 and pearl or p,i==1 and metal or m,tilt)
			P("Gilding",V(0.18,0.12,4.47-i*0.53),x,y+0.33,z,i==1 and azure or gold,i==1 and glow or metal,tilt)
		end
		P("SunWheel",V(0.19,1.68,1.68),s*3.29,2.75,0,gold,metal,nil,CYL)
		P("Corona",V(0.13,1.37,1.37),s*3.4,2.75,0,azure,glow,nil,CYL)
		P("Shadow",V(0.1,1.08,1.08),s*3.48,2.75,0,night,metal,nil,CYL)
		P("Star",V(0.13,0.59,0.59),s*3.57,2.75,0,gold,metal,ang(45,0,0))
		P("Tail",V(1.07,1.06,0.54),s*2.57,2.75,2.96,gold,metal)
		P("Afterglow",V(0.63,0.63,0.18),s*2.57,2.75,3.28,azure,glow,ang(0,0,45))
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
	local factory = opts.paintId == "paint_default" or not opts.paint
	local color = factory and DEFAULT_PAINT[id] or opts.paint
	local material = factory and DEFAULT_MAT[id] or opts.paintMaterial or MAT.SmoothPlastic
	BUILDERS[id](opts, P, color, material)
	return list
end

return TankModels

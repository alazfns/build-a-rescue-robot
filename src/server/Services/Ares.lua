-- Ares'in adayları ve seçim sonucu yalnız sunucudadır. Harita seçimden bağımsız çizilir.
local Config = require(game.ReplicatedStorage.Shared.Config)
local Ares = { Limit = 4, Reach = 12 }
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB

-- Her grup kendi düz sürüş koridorlarından örneklenir. İlk iki iz kalkış yolunda.
local plots = {
	{ {4,137}, {-5,96} },
	{ {-54,166}, {-112,178}, {-175,155}, {-183,83}, {-108,96}, {-43,65}, {-89,19}, {-155,21} },
	{ {49,159}, {52,104}, {96,169}, {186,186}, {145,96}, {116,32}, {58,39}, {186,10} },
	{ {-183,-54}, {-185,-145}, {-107,-42}, {-106,-101}, {-109,-164}, {-38,-187}, {-20,-87}, {-31,-17} },
	{ {18,-147}, {61,-177}, {124,-174}, {180,-152}, {177,-74}, {108,-43}, {42,-42}, {54,-104} },
}

function Ares.Select(rng)
	local selected = {}
	for region, cells in ipairs(plots) do
		local pool = table.clone(cells)
		local count = region == 1 and 1 or (region == 3 and 2 or 3)
		for i = 1, count do
			-- İkinci kısa rota sağdaki iki kum izinden birine çıkar.
			local n = region == 3 and i == 1 and 2 or #pool
			local cell = table.remove(pool, rng:NextInteger(1,n))
			table.insert(selected, cell)
		end
	end
	return selected
end

function Ares.CanDig(run)
	return not run.ended and not run.completed and run.missionId == "rubble_run"
		and run.delivered + #run.carrying < Ares.Limit
end

local rust, clay, ochre = rgb(128,51,40),rgb(187,76,43),rgb(225,117,58)
local basalt, sand, honey = rgb(83,45,48),rgb(238,148,68),rgb(255,184,85)
local bone, steel, glass = rgb(241,222,177),rgb(52,65,80),rgb(50,164,185)
local stone, dust = Enum.Material.Slate,Enum.Material.Sandstone

local function landscape(folder, origin, solid, decor, wedge)
	local function at(x,y,z)
		return CF(origin + V(x,y,z))
	end
	local function disc(x,z,r,y,color)
		decor(folder,"Sediment",V(0.08,r*2,r*2),at(x,y,z)*rot(0,0,math.pi/2),color,dust,{Shape=Enum.PartType.Cylinder})
	end
	-- Dış sırada kesintisiz, görünür kaya duvarı. Dekor dahil yarı genişlik 252 stud altında.
	local rng = Random.new(481)
	for side = 0,3 do
		local frame = CF(origin)*rot(0,side*math.pi/2,0)
		for i=-3,3 do
			local h = rng:NextInteger(22,56)
			local cf = frame*CF(i*60,0,-Config.AresHalf-21)*rot(0,rng:NextNumber(-0.14,0.14),0)
			decor(folder,"Mesa",V(68,h,29),cf*CF(0,h/2,0),rust,stone)
			decor(folder,"Cap",V(61,7,27),cf*CF(0,h+3,0),ochre,dust)
		end
	end

	-- Krater: iç içe tortu katmanları ve dört geniş geçidi olan kırık bir çember.
	local function crater(x,z,r)
		disc(x,z,r*1.18,0,ochre)
		disc(x,z,r,0.025,rust)
		disc(x,z,r*0.79,0.05,rgb(158,64,41))
		disc(x,z,r*0.57,0.075,clay)
		for i=0,15 do
			if i%4 ~= 0 then
				local cf = at(x,0,z)*rot(0,i*math.pi/8,0)*CF(0,0,r)
				local height = rng:NextNumber(4,11)*r/49
				cf = cf*rot(0,rng:NextNumber(-0.12,0.12),0)
				solid(folder,"Rim",V(r*0.44,height,r*0.20),cf*CF(0,height/2,0),rust,stone)
				decor(folder,"Strata",V(r*0.42,1.5,r*0.19),cf*CF(0,height+0.7,0),ochre,dust)
				local ledge = cf*CF(0,height*0.21,5)*rot(0,0.12,-0.14)
				decor(folder,"Breccia",V(11,height*0.51,6),ledge,clay,stone)
				decor(folder,"Breccia",V(6,3,4),cf*CF(-4,0.9,-5)*rot(-0.18,0.38,0.1),basalt,stone)
			end
		end
	end
	crater(-108,96,49)
	disc(-34,12,22,0,ochre)
	disc(-34,12,17,0.03,rust)
	disc(-34,12,13,0.06,clay)

	-- Bazalt geçidi: iki paralel sırt ve aracın çok üzerinde kalan doğal köprü.
	disc(-108,-103,97,0,rgb(167,67,43))
	for _,side in ipairs({-1,1}) do
		for i=-1,1 do
			local h = 34 + (i==0 and 13 or 0) + side*i*6
			local cf = at(-106+side*(40+i*4),0,-101+i*41)
			solid(folder,"Butte",V(35,h,44),cf*CF(0,h/2,0),basalt,stone)
			decor(folder,"Vein",V(36,3,45),cf*CF(0,h*0.53,0),clay,dust)
			decor(folder,"Vein",V(36,1.5,45),cf*CF(0,h*0.65,0),sand,dust)
			decor(folder,"Cap",V(32,6,39),cf*CF(0,h+3,0),rust,stone)
			decor(folder,"Cap",V(23,6,32),cf*CF(0,h+8,0)*rot(0,0.16,0),ochre,dust)
			local foot = cf*CF(-17*side,0,-4)*rot(0,side*0.18,0)
			solid(folder,"Flank",V(10,14,19),foot*CF(0,7,0),rust,stone)
			decor(folder,"Strata",V(10,2,19),foot*CF(0,15,0),ochre,dust)
			decor(folder,"Shale",V(15,5,12),foot*CF(-2*side,2,6)*rot(-0.05,0.3,0.24*side),clay,stone)
		end
	end
	solid(folder,"Span",V(62,10,22),at(-106,38,-101),rust,stone)
	decor(folder,"Crest",V(56,4,20),at(-106,45,-101),ochre,dust)
	for _,side in ipairs({-1,1}) do
		for i=1,3 do
			decor(folder,"Arch",V(8,10,18),at(-106+side*(7+i*4),35-i*2,-101),rust,stone)
		end
	end

	-- Kumullar: iki yönden çıkılabilen 12–16 derecelik eğimler.
	disc(111,103,93,0,rgb(222,113,46))
	for _,d in ipairs({{94,94,42,28,8},{159,49,38,24,6},{153,153,44,22,6}}) do
		local x,z,w,l,h = unpack(d)
		local cf = at(x,h/2,z)*rot(0,x==94 and -0.24 or 0.22,0)
		for _,side in ipairs({-1,1}) do
			wedge(folder,"Dune",V(w,h,l),cf*CF(0,0,side*l/2)*rot(0,side==1 and math.pi or 0,0),
				side==1 and honey or sand,Enum.Material.Sand)
		end
		for j=1,3 do
			decor(folder,"Drift",V(w-j*5,0.10,1.5),cf*CF(0,0.06-h/2,l+j*2.5)*rot(0,0.08*j,0),sand,dust)
		end
	end

	-- Terk edilmiş gözlemevi. Kırık anten, turkuaz pencereler, devrilmiş güneş panelleri.
	disc(107,-106,64,0,rgb(173,81,55))
	local lab = at(107,-1,-107)*rot(0,-0.19,-0.11)
	solid(folder,"Habitat",V(45,19,32),lab*CF(0,9.5,0),bone)
	decor(folder,"Glass",V(46,6,33),lab*CF(0,12,0),steel)
	for i=-2,2 do
		decor(folder,"Port",V(6,4,1),lab*CF(i*8,12,16.5),glass)
	end
	for _,x in ipairs({-19,19}) do
		decor(folder,"Brace",V(4,21,34),lab*CF(x,10,0),ochre)
	end
	local mast = lab*CF(0,19,0)*rot(0,0,-0.26)
	decor(folder,"Receiver",V(5,17,5),mast*CF(0,8,0),steel)
	local dish = mast*CF(0,17,0)*rot(0,0.6,0.82)
	for i=0,2 do
		decor(folder,"Dish",V(3,22+i*7,22+i*7),dish*CF(i*2,0,0),i==1 and steel or bone,Enum.Material.SmoothPlastic,{Shape=Enum.PartType.Cylinder})
	end
	decor(folder,"Feed",V(14,1.5,1.5),dish*CF(10,0,0),steel)
	decor(folder,"Receiver",V(4,4,4),dish*CF(17,0,0),glass)
	for _,side in ipairs({-1,1}) do
		local panel = at(107+38*side,2.4,-79)*rot(-0.22,side*0.25,side*0.13)
		solid(folder,"Array",V(24,5,15),panel,steel)
		for i=-2,2 do
			decor(folder,"Solar",V(4,0.4,14),panel*CF(i*4.6,2.6,0),glass)
		end
	end
	for i=0,3 do
		decor(folder,"BrokenRib",V(3,4+i,16),lab*CF(-12+i*6,19,-1)*rot(0,0,0.22*i),i%2==0 and steel or ochre)
	end
	-- Rüzgârın sürüklediği taş ve kum kümeleri, kazı seçiminden bağımsız.
	for i=1,24 do
		local x,z = rng:NextInteger(-198,198),rng:NextInteger(-198,198)
		local cf = at(x,0,z)*rot(0,rng:NextNumber(-0.5,0.5),0)
		decor(folder,"Shale",V(3,0.8,2),cf*CF(0,0.12,0)*rot(0.12,0.42,0.15),rust,stone)
		decor(folder,"Shale",V(1.3,0.5,1.3),cf*CF(2.5,0.1,1.5),clay,stone)
		decor(folder,"Drift",V(12,0.12,1.2),cf*CF(-3,0.05,2),ochre,dust)
	end
end

-- Aynı çizim ve sıra tüm adaylarda kullanılır. Boş izler de dolular da işaretsizdir.
function Ares.Build(folder,origin,rng,solid,decor,wedge)
	landscape(folder,origin,solid,decor,wedge)
	local surface = Instance.new("Folder")
	surface.Name = "Surface"
	surface.Parent = folder
	local markers = {}
	local art = Random.new(811)
	for _,cells in ipairs(plots) do
		for _,cell in ipairs(cells) do
			local pos = origin+V(cell[1],0,cell[2])
			local cf = CF(pos)*rot(0,art:NextNumber(0,6.28),0)
			local patch = Instance.new("Model")
			patch.Name = "Regolith"
			local tone = cell[1]>60 and cell[2]>0 and ochre or rgb(161,65,42)
			patch.PrimaryPart = decor(patch,"Dust",V(0.16,4.6,6.6),cf*CF(0,0.13,0)*rot(0,0,math.pi/2),tone,dust,{Shape=Enum.PartType.Cylinder})
			decor(patch,"Seam",V(3.3,0.08,0.31),cf*CF(-0.95,0.23,-0.4)*rot(0,-0.4,0),basalt,stone)
			decor(patch,"Seam",V(2,0.08,0.25),cf*CF(1.0,0.23,-0.2)*rot(0,0.72,0),basalt,stone)
			decor(patch,"Scrap",V(2.3,1.15,0.8),cf*CF(0.3,0.23,0.7)*rot(0.1,0.3,0.26),rgb(141,153,157),Enum.Material.Metal)
			decor(patch,"Drift",V(3.2,0.25,0.65),cf*CF(-0.5,0.20,1.4)*rot(0,-0.25,0),ochre,dust)
			patch.Parent = surface
			markers[cell] = { position=pos, kind="dig", marker=patch }
		end
	end
	local spots = {}
	for _,cell in ipairs(Ares.Select(rng)) do
		table.insert(spots,markers[cell])
	end
	return spots
end

return Ares

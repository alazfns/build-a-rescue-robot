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

local rust, clay, ochre = rgb(132,57,45),rgb(188,83,51),rgb(233,135,72)
local basalt, sand, honey = rgb(83,53,61),rgb(239,153,81),rgb(255,194,111)
local bone, steel, glass = rgb(241,222,177),rgb(52,65,80),rgb(50,164,185)
local stone, dust = Enum.Material.Slate,Enum.Material.Sandstone

local function landscape(folder, origin, solid, decor, wedge)
	local function at(x,y,z)
		return CF(origin + V(x,y,z))
	end
	local function disc(x,z,r,y,color)
		decor(folder,"Sediment",V(0.04,r*2,r*2),at(x,y,z)*rot(0,0,math.pi/2),color,dust,{Shape=Enum.PartType.Cylinder})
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
			end
		end
	end
	crater(-108,96,49)
	-- Sabit kaya grupları ve çift teker izi. Kazı seçimiyle hiçbir veri paylaşmaz.
	local function outcrop(x,z,angle,h)
		local frame = at(x,0,z)*rot(0,angle,0)
		for i,v in ipairs({{-5,0,0.68},{1,0,1},{6,3,0.44}}) do
			local height = h*v[3]
			local base = frame*CF(v[1],0,v[2])*rot(0,0.36*i,0)
			decor(folder,"Outcrop",V(8,height,8),base*CF(0,height*0.43,0)*rot(0.09,0,-0.16),basalt,stone)
			decor(folder,"SandCap",V(8.4,height*0.22,8.4),base*CF(0.7,height*0.90,0)*rot(0.09,0,-0.16),ochre,dust)
		end
	end
	outcrop(-35,12,-0.32,13)
	outcrop(27,69,0.55,8)
	outcrop(17,-64,0.38,15)
	outcrop(-59,-23,-0.64,9)

	local function trail(points)
		for i=2,#points do
			local a,b = origin+points[i-1],origin+points[i]
			local mid = (a+b)/2
			local frame = CFrame.lookAt(mid,b)
			for _,side in ipairs({-1,1}) do
				decor(folder,"WheelTrack",V(1.65,0.04,(a-b).Magnitude+0.8),
					frame*CF(side*3,0,0),rgb(237,150,91),Enum.Material.Sand,{CastShadow=false})
			end
		end
	end
	trail({V(-7,0.07,184),V(-19,0.07,112),V(-17,0.07,82),V(-6,0.07,46),
		V(-4,0.07,4),V(-11,0.07,-49),V(-5,0.07,-98),V(-7,0.07,-146)})
	trail({V(-4,0.08,39),V(16,0.08,21),V(52,0.08,4),V(91,0.08,-11),V(124,0.08,-43)})

	-- Bazalt geçidi: iki paralel sırt ve aracın çok üzerinde kalan doğal köprü.
	disc(-108,-103,97,0,rgb(167,67,43))
	for _,side in ipairs({-1,1}) do
		for i=-1,1 do
			local h = 34 + (i==0 and 13 or 0) + side*i*6
			local cf = at(-106+side*(40+i*4),0,-101+i*41)
			solid(folder,"Butte",V(35,h,44),cf*CF(0,h/2,0),basalt,stone)
			decor(folder,"Vein",V(36,3,45),cf*CF(0,h*0.53,0),clay,dust)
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

	-- Sürüş yüzeyleri eski eğim ve ölçülerinde. Rüzgârın biçimlendirdiği kabuklar
	-- çarpışmasız ve opak. Yerleşik küreyi farklı eksenlerde esnet.
	disc(111,103,93,0,rgb(221,115,58))
	for _,d in ipairs({{94,94,42,28,8},{159,49,38,24,6},{153,153,44,22,6}}) do
		local x,z,w,l,h = unpack(d)
		local wind = x == 159 and -1 or 1
		local cf = at(x,0,z)*rot(0,x==94 and -0.24 or 0.22,0)
		for _,side in ipairs({-1,1}) do
			local slope = wedge(folder,"Dune",V(w,h,l),cf*CF(0,h/2,side*l/2)*rot(0,side==1 and math.pi or 0,0),
				sand,Enum.Material.Sand)
			slope.Transparency = 1
			slope.CastShadow = false
		end
		local function drift(size,offset,color)
			local p = decor(folder,"Drift",size,cf*offset,color,Enum.Material.Sand,{CastShadow=false})
			local shape = Instance.new("SpecialMesh")
			shape.MeshType = Enum.MeshType.Sphere
			shape.Parent = p
		end
		drift(V(w*1.44,h*1.28,l*2.24),CF(0,-h*0.10,0),sand)
		drift(V(w*1.36,h*1.65,l*1.52),CF(0,0,0)*rot(0,wind*0.1,0),rgb(244,165,88))
		drift(V(w*1.35,h*1.95,l*0.72),CF(0,0,0)*rot(0,wind*0.04,0),honey)
		drift(V(w*1.02,h*0.62,l*0.34),CF(w*0.16,-0.2,l*0.85)*rot(0,wind*0.13,0),sand)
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
			decor(patch,"Scrap",V(2.3,1.15,0.8),cf*CF(0.3,0.23,0.7)*rot(0.1,0.3,0.26),rgb(141,153,157),Enum.Material.Metal)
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

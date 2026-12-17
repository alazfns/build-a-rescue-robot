-- Garaj ve karşılıklı üsler arasındaki yaya yolları ve fırlatma sahası.
local Spaceport = {}
local rgb, v, cf, rot = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local ink, deck, ice = rgb(18,43,69), rgb(53,83,111), rgb(235,245,248)
local amber, teal, coral = rgb(255,186,42), rgb(44,227,211), rgb(250,79,48)
local glow = Enum.Material.Neon
local upright = rot(0,0,math.pi/2)

function Spaceport.Build(hub, config, decor, block)
	block(hub, "Ground", v(730,2,540), cf(0,-1,100), rgb(205,126,85), Enum.Material.Sandstone)
	local site = Instance.new("Folder")
	site.Name = "Spaceport"
	site.Parent = hub
	local function part(name, size, frame, color, mat)
		-- İnce zemin işaretleri hariç yapılar oyuncuları ve araçları durdurur.
		if size.Y >= 0.6 and name ~= "PadLight" then
			return block(site, name, size, frame, color, mat, { CollisionGroup = "Solid" })
		end
		return decor(site, name, size, frame, color, mat, { CastShadow = false })
	end
	local function disc(name, x,y,z, diameter, height, color, mat)
		local p = part(name, v(height,diameter,diameter), cf(x,y,z)*upright, color, mat)
		p.Shape = Enum.PartType.Cylinder
		p.CastShadow = height > 2
		return p
	end
	local function stripe(x,z,w,d,color)
		part("Marking", v(w,0.04,d), cf(x,0.18,z), color)
	end
	local function road(x,z,w,d)
		part("BaseRoad", v(w,0.12,d), cf(x,0.06,z), deck, Enum.Material.SmoothPlastic)
	end
	local mid = (config.PlotRows[1]+config.PlotRows[2])/2
	road(0,mid,630,32)
	road(0,42,28,56)
	road(0,137.5,28,103)
	road(0,78,590,16)
	-- Ana aksın çift sarı kenarı ve kesik beyaz şeritleri, gölgesizken de okunur.
	for _,s in ipairs({-1,1}) do
		stripe(s*12,42,1,54,amber)
		stripe(s*151,78,280,0.65,ice)
	end
	for z=22,66,11 do stripe(0,z,1.4,5,ice) end
	for _,x in ipairs(config.PlotCols) do
		for _,s in ipairs({-1,1}) do
			road(x,mid+s*33,26,34)
			for i=-1,1 do stripe(x+i*6,mid+s*16,3,10,ice) end
			-- Kapı yanlarındaki işaretler görüş hattının dışında.
			local px,pz = x+18,mid+s*42
			part("Beacon",v(1.5,9,1.5),cf(px,4.5,pz),ink)
			part("Signal",v(1.7,3,1.7),cf(px,8,pz),s==1 and teal or amber,glow)
		end
	end
	for i=-10,10 do
		if i~=0 then stripe(i*30,mid,15,1,amber) end
	end
	for _, lane in ipairs(config.SpeedLanes) do
		local horizontal = lane[3] > lane[4]
		local length = math.max(lane[3],lane[4])
		local angle = horizontal and (lane[1] > 0 and math.pi/2 or -math.pi/2) or 0
		local frame = cf(lane[1],0.23,lane[2])*rot(0,angle,0)
		part("SpeedBelt",v(10,0.04,length),frame,ink)
		for _,side in ipairs({-1,1}) do
			part("BeltEdge",v(0.35,0.05,length),frame*cf(side*4.8,0.04,0),teal,glow)
			for z=-length/2+6,length/2-3,12 do
				part("BeltArrow",v(4.4,0.04,0.85),frame*cf(side*1.8,0.05,z)*rot(0,side*0.55,0),ice)
			end
		end
	end
	disc("Junction",0,0.14,mid,32,0.04,teal)
	disc("Inset",0,0.18,mid,29,0.04,ink)
	for _,s in ipairs({-1,1}) do
		part("RescueCross",v(6,0.06,19),cf(0,0.25+s*0.01,mid)*rot(0,(s+1)*math.pi/4,0),ice)
		road(s*150,137.5,18,103)
		road(s*150,274,18,106)
		road(s*305,105.5,20,167)
		road(s*305,281,20,120)
		road(s*178.5,14,273,16)
		stripe(s*150,137,1,88,teal)
		stripe(s*150,274,1,91,teal)
		stripe(s*12,136,1,96,amber)
		stripe(s*305,122,1,95,amber)
		stripe(s*305,278,1,91,amber)
		road(s*154,46,20,48)
		road(s*147.5,334,295,14)
		stripe(s*147.5,334,285,0.8,ice)
		road(s*79,-21,74,54)
		stripe(s*79,-45,65,1,teal)
	end

	-- Batı iskelesinde geri dönüş kapsülü, çift kuyruk ve iyon motorları.
	local ship = cf(-80,0,-22) * rot(0,math.rad(21),0)
	local function hull(name, size, offset, color, material)
		return part(name, size, ship * offset, color, material)
	end
	hull("Keel",v(13,6,30),cf(0,7,0),ice)
	hull("Belly",v(12,2,27),cf(0,4,0),ink)
	hull("Nose",v(10,4,7),cf(0,7,17),amber)
	hull("FlightDeck",v(10,6,13),cf(0,11,6)*rot(0.15,0,0),ink)
	hull("Canopy",v(9,4,10),cf(0,12.6,7)*rot(0.15,0,0),rgb(37,175,213),Enum.Material.SmoothPlastic)
	for _,side in ipairs({-1,1}) do
		hull("Wing",v(18,1.8,10),cf(side*12,6,-2)*rot(0,side*0.43,0),ice)
		hull("Fin",v(2,10,8),cf(side*9,11,-10)*rot(-0.3,0,-side*0.22),coral)
		hull("EnginePod",v(5,5,16),cf(side*9,6,-9),deck)
		hull("EngineRing",v(4,4,1),cf(side*9,6,-17),teal,glow)
		for _,z in ipairs({-8,10}) do
			hull("Strut",v(2,4,2),cf(side*4,2,z),ink)
			hull("Foot",v(4,0.8,5),cf(side*4,0.5,z),amber)
		end
	end

	-- Doğu yaşam kubbeleri, basınç kapıları ve küçük koloni ekibi.
	local function habitat(x,z,r,color)
		disc("LockRing",x,1,z,r*2+2,2,ink)
		local dome=part("Dome",v(2*r,2*r,2*r),cf(x,1,z),ice)
		dome.Shape=Enum.PartType.Ball
		disc("Panorama",x,6,z,2*r-0.4,3,rgb(20,103,150))
		disc("DomeCap",x,r+1,z,6,1.2,color)
		part("Airlock",v(7,9,4),cf(x,4.5,z+r-1),color)
		part("Door",v(5,7,1),cf(x,3.5,z+r+1),ink)
		part("Glass",v(3,1,0.4),cf(x,5,z+r+1.6),teal,glow)
	end
	habitat(70,-27,13,amber)
	habitat(99,-19,10,teal)
	part("Link",v(24,6,8),cf(85,3,-23)*rot(0,-0.27,0),deck)
	for i,x in ipairs({57,91,107}) do
		local frame=cf(x,0,-5+i%2*4)*rot(0,-0.65,0)
		local suit=i==2 and amber or ice
		part("Suit",v(3,3.6,2.4),frame*cf(0,2,0),suit)
		part("Helmet",v(3.6,3,3),frame*cf(0,5,0),ice).Shape=Enum.PartType.Ball
		part("Visor",v(2.8,1.4,1),frame*cf(0,5,1.05),ink)
		part("Pack",v(2,2.6,1),frame*cf(0,2.6,-1.5),teal)
		for _,side in ipairs({-1,1}) do
			part("Glove",v(1,2,1.4),frame*cf(side*1.85,2.5,0)*rot(0,0,side*0.3),suit)
		end
	end

	local function launch(x,z,color)
		disc("LaunchPad",x,0.1,z,92,0.2,ink)
		disc("SafetyRing",x,0.23,z,75,0.08,color)
		disc("Apron",x,0.3,z,70,0.08,deck)
		disc("BlastPlate",x,0.39,z,44,0.12,ink)
		for i=1,8 do
			part("PadLight",v(6,0.3,1),cf(x,0.45,z)*rot(0,i*math.pi/4,0)*cf(0,0,41),ice,glow)
		end
		disc("Engine",x,5,z,15,9,ink)
		disc("Booster",x,28,z,20,40,ice)
		disc("Band",x,15,z,20.4,6,color)
		disc("Collar",x,49,z,20,3,ink)
		disc("Capsule",x,56,z,19,11,ice)
		disc("Glass",x,56,z,19.4,5,rgb(22,83,130))
		disc("Roof",x,63,z,17,4,color)
		disc("Nose",x,67,z,12,5,color)
		disc("Tip",x,71,z,6,4,ice)
		for _,s in ipairs({-1,1}) do
			local bx = x+s*13
			disc("SideEngine",bx,4,z,7,7,ink)
			disc("SideTank",bx,20,z,8,27,color)
			disc("Cap",bx,35,z,6,4,ice)
			part("Fin",v(5,19,7),cf(x+s*18,11,z)*rot(0,0,s*0.44),color)
		end
		local tx = x+math.sign(x)*29
		part("Gantry",v(8,58,10),cf(tx,29,z),ink)
		for i=1,4 do
			part("Platform",v(13,2,14),cf(tx,i*14,z),color)
		end
		part("Bridge",v(18,3,5),cf((tx+x)/2,43,z),deck)
		part("Warning",v(2,3,2),cf(tx,59,z),coral,glow)
	end
	launch(-160,-30,coral)
	launch(160,-30,amber)

	-- Uçuş kontrol kulesi ve güneş çiftliği.
	disc("TowerBase",0,2,-100,56,4,ink)
	disc("Tower",0,24,-100,20,42,ice)
	disc("Balcony",0,44,-100,42,4,amber)
	disc("Control",0,51,-100,38,10,rgb(25,99,146))
	disc("Roof",0,57,-100,44,3,ink)
	disc("Trim",0,59,-100,42,1,teal,glow)
	disc("Mast",0,67,-100,2,16,ice)
	disc("Light",0,76,-100,3,3,coral,glow)
	for _,s in ipairs({-1,1}) do
		for i=1,3 do
			local x = s*(i*48+28)
			local frame = cf(x,7,-107)*rot(-0.38,0,0)
			part("Support",v(5,7,5),cf(x,3.5,-107),ink)
			part("Solar",v(42,1,23),frame,rgb(39,73,151))
			for j=-2,2 do
				part("Grid",v(0.5,0.2,23),frame*cf(j*10,0.55,0),ice)
			end
			part("Bus",v(42,0.2,0.5),frame*cf(0,0.56,0),ice)
		end
	end

	for _,side in ipairs({-1,1}) do
		for _,axis in ipairs({0,1}) do
			local size=axis==0 and v(730,60,2) or v(2,60,540)
			local pos=axis==0 and cf(0,27,100+side*269) or cf(side*364,27,100)
			block(site,"Perimeter",size,pos,ink,nil,{Transparency=1,CollisionGroup="Solid",CastShadow=false})
		end
	end
	local rng = Random.new(419)
	for _,s in ipairs({-1,1}) do
		for i=-5,5 do
			local function ridge(x,z,w,d)
				local h = rng:NextNumber(14,46)
				local frame = cf(x,0,z)*rot(0,rng:NextNumber(-0.15,0.15),0)
				part("Mesa",v(w,h,d),frame,rgb(156,77,58),Enum.Material.Slate)
				part("Sandstone",v(w*0.84,h*0.38,d*0.84),frame*cf(0,h*0.65,0),rgb(234,145,89),Enum.Material.Sandstone)
			end
			ridge(i*66,100+s*259,72,24)
			if math.abs(i)<5 then ridge(s*352,100+i*55,30,60) end
		end
	end
end

return Spaceport

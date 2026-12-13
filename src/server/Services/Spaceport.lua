-- Garaj ve karşılıklı üsler arasındaki yaya yolları ve fırlatma sahası.
local Spaceport = {}
local rgb, v, cf, rot = Color3.fromRGB, Vector3.new, CFrame.new, CFrame.Angles
local ink, deck, ice = rgb(26,39,61), rgb(68,91,118), rgb(219,237,247)
local amber, teal, coral = rgb(255,174,40), rgb(43,231,222), rgb(244,74,45)
local glow = Enum.Material.Neon
local upright = rot(0,0,math.pi/2)

function Spaceport.Build(hub, config, decor, block)
	block(hub, "Ground", v(600,2,460), cf(0,-1,70), rgb(185,103,73), Enum.Material.Sand)
	local site = Instance.new("Folder")
	site.Name = "Spaceport"
	site.Parent = hub
	local function part(name, size, frame, color, mat)
		return decor(site, name, size, frame, color, mat, { CastShadow = size.Y > 2 })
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
		part("BaseRoad", v(w,0.12,d), cf(x,0.06,z), deck, Enum.Material.Asphalt)
	end
	local mid = (config.PlotRows[1]+config.PlotRows[2])/2
	road(0,mid,512,32)
	road(0,35.5,28,43)
	road(0,112.5,28,79)
	road(0,65,472,16)
	for _,x in ipairs(config.PlotCols) do
		for _,s in ipairs({-1,1}) do
			road(x,mid+s*23.5,26,15)
			for i=-2,2 do stripe(x+i*4,mid+s*16,2,10,ice) end
			-- Kapı yanlarındaki işaretler görüş hattının dışında.
			local px,pz = x+18,mid+s*24
			part("Beacon",v(1.5,9,1.5),cf(px,4.5,pz),ink)
			part("Signal",v(1.7,3,1.7),cf(px,8,pz),s==1 and teal or amber,glow)
		end
	end
	for i=-12,12 do
		if i~=0 then stripe(i*20,mid,10,0.9,amber) end
	end
	disc("Junction",0,0.14,mid,32,0.04,teal)
	disc("Inset",0,0.18,mid,29,0.04,ink)
	for _,s in ipairs({-1,1}) do
		part("RescueCross",v(6,0.06,19),cf(0,0.25+s*0.01,mid)*rot(0,(s+1)*math.pi/4,0),ice)
		road(s*120,108.5,18,87)
		road(s*120,225,18,82)
		road(s*246,87,20,130)
		road(s*246,204,20,40)
		road(s*149,14,214,16)
		stripe(s*120,111,1,68,teal)
		stripe(s*120,225,1,64,teal)
		stripe(s*12,103,1,88,amber)
		stripe(s*246,112,1,70,amber)
		stripe(s*246,204,1,32,amber)
		-- Apron walkways and return loop behind the second row.
		road(s*149,39.5,20,35)
		road(s*55.5,271,111,10)
		road(s*180,271,102,10)
		road(s*120,271,18,10)
		road(s*240,250,18,52)
		stripe(s*120,271,230,0.8,ice)
		-- Two parking bays beside the workshop.
		local x = s*78
		part("ServiceBay",v(55,0.12,60),cf(x,0.06,-25),deck)
		for j=-1,1 do
			stripe(x+j*20,-25,0.9,44,ice)
		end
		for _,offset in ipairs({-10,10}) do
			local frame = cf(x+offset,0,-38)
			part("Cargo",v(15,9,16),frame*cf(0,4.5,0),offset<0 and amber or teal)
			for _,k in ipairs({-5,5}) do
				part("Clamp",v(1.5,9.3,16.3),frame*cf(k,4.65,0),ink)
			end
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

	local rng = Random.new(419)
	for _,s in ipairs({-1,1}) do
		for i=-5,5 do
			local function ridge(x,z,w,d)
				local h = rng:NextNumber(14,46)
				local frame = cf(x,0,z)*rot(0,rng:NextNumber(-0.15,0.15),0)
				part("Mesa",v(w,h,d),frame,rgb(144,68,54),Enum.Material.Slate)
				part("Sandstone",v(w*0.84,h*0.38,d*0.84),frame*cf(0,h*0.65,0),rgb(215,122,74),Enum.Material.Sandstone)
			end
			ridge(i*54,70+s*219,58,24)
			if math.abs(i)<5 then ridge(s*285,70+i*46,30,51) end
		end
	end
end

return Spaceport

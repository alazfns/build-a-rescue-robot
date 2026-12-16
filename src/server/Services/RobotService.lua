-- RobotService: oyuncunun karakterini görünmez yapar ve takılı parçalara göre
-- low poly robot gövdesini HumanoidRootPart'a kaynaklar.
-- Hareket Humanoid ile yapılır (kinematik, kontrollü çarpışma). Bu tam fizik
-- mühendisliği DEĞİLDİR; v0.1 için bilinçli seçim.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local okTanks, TankModels = pcall(function()
	return require(Shared:WaitForChild("TankModels", 5))
end)
if not okTanks then
	TankModels = nil
end

local RobotService = {}

local ORANGE = Color3.fromRGB(255, 146, 38)
local YELLOW = Color3.fromRGB(255, 204, 52)
local DARK = Color3.fromRGB(42, 45, 52)
local STEEL = Color3.fromRGB(120, 126, 138)
local CYAN = Color3.fromRGB(70, 200, 255)

-- Karakterin zemine olan uzaklığı (HRP merkezinden ayak tabanına)
local function groundOffset(humanoid, hrp)
	if humanoid.RigType == Enum.HumanoidRigType.R15 then
		return humanoid.HipHeight + hrp.Size.Y / 2
	end
	return hrp.Size.Y / 2 + 2
end

local function isRobotPart(inst)
	local robot = inst:FindFirstAncestor("RescueRobot")
	return robot ~= nil or inst:FindFirstAncestor("Cargo") ~= nil
end

-- Araca binerken avatarı sakla. Aksesuarları silmeden önceki görünümü koru.
local drivers = {}
function RobotService.HideCharacter(character)
	if drivers[character] then return end
	local session = { parts = {} }
	drivers[character] = session
	local function hide(inst)
		if isRobotPart(inst) or session.parts[inst] then return end
		if inst:IsA("BasePart") or inst:IsA("Decal") then
			session.parts[inst] = { inst.Transparency, inst:IsA("BasePart") and inst.CastShadow }
			inst.Transparency = 1
			if inst:IsA("BasePart") then inst.CastShadow = false end
		end
	end
	for _, d in ipairs(character:GetDescendants()) do hide(d) end
	session.connection = character.DescendantAdded:Connect(hide)
	local hum = character:FindFirstChildOfClass("Humanoid")
	session.walk, session.slope = hum.WalkSpeed, hum.MaxSlopeAngle
	character:SetAttribute("Driving", true)
	hum.JumpPower, hum.JumpHeight, hum.Jump = 0, 0, false
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
end

function RobotService.Dismount(character)
	local session = drivers[character]
	if not session then return end
	drivers[character] = nil
	session.connection:Disconnect()
	local car = character:FindFirstChild("RescueRobot")
	if car then car:Destroy() end
	for inst, old in pairs(session.parts) do
		if inst.Parent then
			inst.Transparency = old[1]
			if inst:IsA("BasePart") then inst.CastShadow = old[2] end
		end
	end
	character:SetAttribute("Driving", nil)
	for _, key in ipairs({"BaseSpeed", "TurnRate", "Accel"}) do character:SetAttribute(key, nil) end
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed, hum.MaxSlopeAngle, hum.AutoRotate = session.walk, session.slope, true
	end
end

-- Parkta ve sürüşte aynı parça ve kozmetiklerden tek araç görünümü üret.
local function buildModel(equipped, statLevels, look, origin, hrp, g)
	local model = Instance.new("Model")
	model.Name = "RescueRobot"

	local animated = look and (look.paintId == "paint_neon" or look.paintId == "paint_galaxy"
		or look.paintId == "paint_cyber" or look.paintId == "paint_diamond" or look.paintId == "paint_mint")
	local function piece(name, size, x, y, z, color, material, rot, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		if animated and color == look.paint then
			p:SetAttribute("PaintBase",color)
			p:SetAttribute("PaintPhase", (x + 2*z) * 0.04)
			CollectionService:AddTag(p,"PrismPaint")
		end
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Anchored = hrp == nil
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.CFrame = origin * CFrame.new(x, y - g, z) * (rot or CFrame.new())
		if hrp then
			local w = Instance.new("WeldConstraint")
			w.Part0 = hrp
			w.Part1 = p
			w.Parent = p
		end
		p.Parent = model
		return p
	end

	local CYL = Enum.PartType.Cylinder
	-- kozmetik: gövde boyası ve maşa rengi
	local PAINT = (look and look.paint) or ORANGE
	local PAINT_MAT = (look and look.paintMaterial) or Enum.Material.SmoothPlastic
	local CLAW = (look and look.claw) or YELLOW
	local CLAW_MAT = (look and look.clawMaterial) or Enum.Material.Metal
	-- Maşa (Grip) seviyesi aleti büyütür: kol öne uzar, uçlar kalınlaşır
	local gripLevel = (statLevels and statLevels.Grip and statLevels.Grip.Level) or 1
	local ts = 1 + 0.05 * (gripLevel - 1)
	local function toolPiece(name, size, x, y, z, color, material, rot, shape)
		return piece(name, size * ts, x * ts, 2.6 + (y - 2.6) * ts, -3 + (z + 3) * ts, color, material, rot, shape)
	end
	local BALL = Enum.PartType.Ball

	-- v2.0: gövde + yürüyüş takımı tankın kendi modelinden (TankModels). Model yoksa eski görünüm.
	local tankId = (look and look.tank) or "starter"
	local tankOk = false
	if TankModels then
		tankOk = pcall(TankModels.Build, tankId, { drive = equipped.Drive, paintId = look and look.paintId, paint = PAINT, paintMaterial = PAINT_MAT, edge = CLAW, grip = gripLevel, tool = equipped.Tool }, piece)
		if tankOk and not (model:FindFirstChild("Chassis") and model:FindFirstChild("Visor")) then
			tankOk = false
		end
		if not tankOk then
			model:ClearAllChildren()
		end
	end
	if not tankOk then
	-- Şasi ve kabin
	piece("Chassis", Vector3.new(5, 1.4, 6), 0, 1.9, 0, PAINT, PAINT_MAT)
	piece("ChassisStripe", Vector3.new(5.1, 0.35, 6.1), 0, 1.5, 0, DARK, Enum.Material.SmoothPlastic)
	piece("Cab", Vector3.new(3, 1.5, 2.6), 0, 3.35, 0.7, Color3.fromRGB(55, 62, 80), Enum.Material.Metal)
	piece("Visor", Vector3.new(2.4, 0.5, 0.15), 0, 3.5, -0.62, CYAN, Enum.Material.Neon)

	-- Sürüş
	if equipped.Drive == "crawler_tracks" then
		for _, x in ipairs({ -3.05, 3.05 }) do
			piece("Track", Vector3.new(1.2, 1.8, 6.8), x, 0.9, 0, DARK, Enum.Material.Slate)
			for _, z in ipairs({ -2.4, 0, 2.4 }) do
				piece("TrackWheel", Vector3.new(1.3, 1.1, 1.1), x, 0.9, z, YELLOW, Enum.Material.SmoothPlastic, nil, CYL)
			end
		end
	elseif equipped.Drive == "amphibious_floats" then
		for _, x in ipairs({ -3.2, 3.2 }) do
			piece("Float", Vector3.new(7, 1.9, 1.9), x, 1.0, 0, Color3.fromRGB(240, 240, 235), Enum.Material.SmoothPlastic, CFrame.Angles(0, math.rad(90), 0), CYL)
			piece("FloatBand", Vector3.new(1.95, 0.6, 1.95), x, 1.0, 0, ORANGE, Enum.Material.SmoothPlastic)
		end
	else
		for _, x in ipairs({ -2.9, 2.9 }) do
			for _, z in ipairs({ -2, 2 }) do
				piece("Wheel", Vector3.new(0.8, 2.2, 2.2), x, 1.1, z, DARK, Enum.Material.SmoothPlastic, nil, CYL)
				piece("Hub", Vector3.new(0.85, 0.9, 0.9), x, 1.1, z, YELLOW, Enum.Material.SmoothPlastic, nil, CYL)
			end
		end
	end
	end -- tankOk değilse

	-- Motor (arka)
	if equipped.Motor == "turbo_motor" then
		piece("Motor", Vector3.new(2.8, 1.6, 1.4), 0, 2.4, 3.4, Color3.fromRGB(210, 50, 50), Enum.Material.Metal)
		for _, x in ipairs({ -0.8, 0.8 }) do
			piece("Exhaust", Vector3.new(1.2, 0.5, 0.5), x, 3.4, 3.7, STEEL, Enum.Material.Metal, CFrame.Angles(0, 0, math.rad(90)), CYL)
		end
	elseif equipped.Motor == "ion_motor" then
		piece("Motor", Vector3.new(2.8, 1.6, 1.4), 0, 2.4, 3.4, Color3.fromRGB(35, 40, 60), Enum.Material.Metal)
		piece("IonCore", Vector3.new(1.3, 1.3, 1.3), 0, 2.4, 4.0, CYAN, Enum.Material.Neon, nil, BALL)
	else
		piece("Motor", Vector3.new(2.4, 1.4, 1.2), 0, 2.3, 3.3, STEEL, Enum.Material.Metal)
	end

	-- Batarya (kabin arkası)
	if equipped.Battery == "lithium_pack" then
		piece("Battery", Vector3.new(2, 1.2, 1.2), 0, 3.2, 2.5, Color3.fromRGB(40, 110, 230), Enum.Material.SmoothPlastic)
	elseif equipped.Battery == "fusion_core" then
		piece("BatteryCase", Vector3.new(1.8, 1.6, 1.4), 0, 3.3, 2.5, DARK, Enum.Material.Metal)
		piece("Fusion", Vector3.new(1.2, 1.2, 1.2), 0, 4.3, 2.5, Color3.fromRGB(190, 90, 255), Enum.Material.Neon, nil, BALL)
	else
		piece("Battery", Vector3.new(1.2, 1, 1.2), 0, 3.1, 2.4, Color3.fromRGB(80, 220, 110), Enum.Material.Neon)
	end

	-- Alet (ön)
	if equipped.Tool == "magnetic_arm" then
		toolPiece("Arm", Vector3.new(0.6, 0.6, 4.2), 0, 2.9, -4.6, STEEL, Enum.Material.Metal, CFrame.Angles(math.rad(-10), 0, 0))
		toolPiece("Magnet", Vector3.new(0.8, 1.8, 1.8), 0, 3.3, -6.8, (look and look.claw) and CLAW or Color3.fromRGB(220, 40, 40), (look and look.clawMaterial) or Enum.Material.SmoothPlastic, CFrame.Angles(0, math.rad(90), 0), CYL)
	elseif equipped.Tool == "heavy_crane" then
		piece("CranePost", Vector3.new(0.8, 3, 0.8), 0, 4.0, -2.2, YELLOW, Enum.Material.Metal)
		toolPiece("CraneBoom", Vector3.new(0.6, 0.6, 5), 0, 5.6, -4.3, CLAW, CLAW_MAT, CFrame.Angles(math.rad(12), 0, 0))
		toolPiece("Cable", Vector3.new(0.12, 2.6, 0.12), 0, 4.0, -6.6, DARK, Enum.Material.SmoothPlastic)
		toolPiece("Hook", Vector3.new(0.8, 0.5, 0.8), 0, 2.6, -6.6, STEEL, Enum.Material.Metal)
	elseif tankId ~= "starter" or not tankOk then
		toolPiece("Arm", Vector3.new(0.6, 0.6, 2.4), 0, 2.6, -3.8, STEEL, Enum.Material.Metal)
		toolPiece("ClawL", Vector3.new(0.3, 0.3, 1.2), -0.45, 2.6, -5.2, CLAW, CLAW_MAT, CFrame.Angles(0, math.rad(20), 0))
		toolPiece("ClawR", Vector3.new(0.3, 0.3, 1.2), 0.45, 2.6, -5.2, CLAW, CLAW_MAT, CFrame.Angles(0, math.rad(-20), 0))
	end
	-- kapasite kadar taşıma yuvası (kabin üstünde sarı çerçeve)
	local cap = Config.GetStats(equipped, statLevels, tankId).Capacity
	for i = 1, cap do
		local x, z = RobotService.CargoSlot(i, cap)
		piece("CargoPad", Vector3.new(2.1, 0.15, 2.1), x, 4.18, z, YELLOW, Enum.Material.Neon)
	end

	-- Yardımcı
	if equipped.Utility == "impact_shield" then
		piece("Shield", Vector3.new(5.6, 1.8, 0.4), 0, 1.6, -3.25, STEEL, Enum.Material.DiamondPlate)
	elseif equipped.Utility == "rescue_scanner" then
		piece("ScannerMast", Vector3.new(0.25, 1.2, 0.25), 2.1, 4.6, -1.65, DARK, Enum.Material.Metal)
		piece("ScannerDish", Vector3.new(0.3, 1.6, 1.6), 2.1, 5.3, -1.65, CYAN, Enum.Material.Neon, CFrame.Angles(0, math.rad(90), math.rad(30)), CYL)
	end

	-- Parkta sürüş çarpışması, far ve sürücü etiketi gerekmez.
	if not hrp then return model end

	-- Gövde kutusu: görünmez, yalnız katı engellerle (duvar, makine, ev, enkaz) çarpışır.
	-- Zemin ve rampalarla çarpışmaz; yürüyüşü Humanoid yapar. Böylece robot duvarın içine girmez.
	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = Vector3.new(6.6, 2.4, 7.4)
	hull.Transparency = 1
	hull.CanCollide = true
	hull.CanQuery = false
	hull.CanTouch = false
	hull.Massless = true
	hull.CollisionGroup = (equipped.Drive == "amphibious_floats") and "HullFloat" or "Hull"
	hull.CFrame = hrp.CFrame * CFrame.new(0, 2.3 - g, 0)
	local hw = Instance.new("WeldConstraint")
	hw.Part0 = hrp
	hw.Part1 = hull
	hw.Parent = hull
	hull.Parent = model

	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Range = 30
	light.Angle = 70
	light.Brightness = 2
	light.Color = Color3.fromRGB(255, 240, 210)
	light.Parent = model:FindFirstChild("Visor")

	-- v2.0 efektler: ucuz (düşük Rate), hepsi "RobotFX" etiketli; Performans modunda istemci kapatır.
	local fx = look and look.effect
	if fx and fx.Fx and fx.Fx ~= "none" then
		RobotService.AddEffect(model, fx.Fx, fx.Color or Color3.new(1, 1, 1), g)
	end

	-- İsim + unvan etiketi (başkaları görür, oyuncunun kendisi görmez)
	if look and look.name then
		local tag = Instance.new("BillboardGui")
		tag.Name = "NameTag"
		tag.Size = UDim2.fromOffset(220, 54)
		tag.StudsOffset = Vector3.new(0, 7.5, 0)
		tag.MaxDistance = 90
		tag.AlwaysOnTop = false
		tag.PlayerToHideFrom = look.player
		local nameLabel = Instance.new("TextLabel")
		nameLabel.BackgroundTransparency = 1
		nameLabel.Size = UDim2.new(1, 0, 0.55, 0)
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextScaled = true
		nameLabel.TextColor3 = Color3.new(1, 1, 1)
		nameLabel.TextStrokeTransparency = 0.4
		nameLabel.Text = look.name
		-- VIP / MVP etiketi (MVP sahibinde yalnız MVP)
		local prem = look.premium and Config.Premium[look.premium]
		if prem then
			nameLabel.RichText = true
			local c = prem.TagColor
			nameLabel.Text = string.format('<font color="rgb(%d,%d,%d)">%s</font> %s', math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255), prem.Tag, look.name)
			nameLabel.TextColor3 = prem.NameColor
		end
		nameLabel.Parent = tag
		if look.title then
			local t = Instance.new("TextLabel")
			t.Name = "Title"
			t.BackgroundTransparency = 1
			t.Position = UDim2.fromScale(0, 0.55)
			t.Size = UDim2.new(1, 0, 0.45, 0)
			t.Font = Enum.Font.GothamBlack
			t.TextScaled = true
			t.TextColor3 = Color3.fromRGB(255, 204, 52)
			t.TextStrokeTransparency = 0.4
			t.Text = look.title.en
			t:SetAttribute("TitleTr", look.title.tr)
			t.Parent = tag
		end
		tag.Adornee = model:FindFirstChild("Chassis")
		tag.Parent = model
	end

	return model
end

function RobotService.BuildParked(cf, equipped, statLevels, look)
	return buildModel(equipped, statLevels, look, cf, nil, 0)
end

function RobotService.Build(character, equipped, statLevels, look)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp then return nil end
	local old = character:FindFirstChild("RescueRobot")
	if old then old:Destroy() end
	local model = buildModel(equipped, statLevels, look, hrp.CFrame, hrp, groundOffset(humanoid, hrp))
	model.Parent = character
	return model
end

-- Efekt kurulumu. Kaynak: yalnız Roblox'un yerleşik varsayılan parçacık dokusu (asset ID yok).
local function emitter(parent, color, props)
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(color:Lerp(Color3.new(1,1,1),0.4),color)
	e.LightEmission = 0.6
	e.Rate = 8
	e.Lifetime = NumberRange.new(0.5, 0.9)
	e.Speed = NumberRange.new(1, 3)
	e.Size = NumberSequence.new(0.6, 0)
	e.SpreadAngle = Vector2.new(25, 25)
	for k, v in pairs(props or {}) do
		e[k] = v
	end
	e.Parent = parent
	CollectionService:AddTag(e, "RobotFX")
	return e
end

local function fxAttachment(parent, pos)
	local a = Instance.new("Attachment")
	a.Position = pos
	a.Parent = parent
	return a
end

function RobotService.AddEffect(model, kind, color, g)
	local chassis = model:FindFirstChild("Chassis")
	if not chassis then
		return
	end
	-- Chassis'in kendi uzayında: arka = +Z, alt yüz = -Size.Y/2
	local back = fxAttachment(chassis, Vector3.new(0, 0.6, 3.2))
	local under = fxAttachment(chassis, Vector3.new(0, -chassis.Size.Y / 2 - 0.4, 0))
	if kind == "fire" then
		emitter(back, color, { Rate = 18, Speed = NumberRange.new(3, 5), Size = NumberSequence.new(1.1, 0), Acceleration = Vector3.new(0, 6, 0), LightEmission = 1 })
	elseif kind == "electric" then
		emitter(chassis, color, { Rate = 10, Speed = NumberRange.new(4, 7), Lifetime = NumberRange.new(0.15, 0.3), Size = NumberSequence.new(0.35, 0), LightEmission = 1 })
	elseif kind == "neon" then
		local l = Instance.new("PointLight")
		l.Color = color
		l.Range = 12
		l.Brightness = 2.5
		l.Parent = under
		CollectionService:AddTag(l, "RobotFX")
	elseif kind == "trail" or kind == "aura_trail" then
		local a0 = fxAttachment(chassis, Vector3.new(-2.2, -0.3, 3))
		local a1 = fxAttachment(chassis, Vector3.new(2.2, -0.3, 3))
		local t = Instance.new("Trail")
		t.Attachment0, t.Attachment1 = a0, a1
		t.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0,color:Lerp(Color3.new(1,1,1),0.65)),
			ColorSequenceKeypoint.new(0.32,color),
			ColorSequenceKeypoint.new(1,Color3.fromRGB(93,56,223)),
		})
		t.WidthScale = NumberSequence.new(1,0.06)
		t.Transparency = NumberSequence.new(0.3, 1)
		t.Lifetime = 0.45
		t.LightEmission = 0.7
		t.Parent = chassis
		CollectionService:AddTag(t, "RobotFX")
		if kind == "aura_trail" then
			emitter(under, color, { Rate = 10, Speed = NumberRange.new(0.5, 1.5), Size = NumberSequence.new(1.4, 0), Lifetime = NumberRange.new(0.8, 1.2), Acceleration = Vector3.new(0, 3, 0) })
		end
	elseif kind == "smoke" then
		emitter(back, color, { Rate = 7, LightEmission = 0, Speed = NumberRange.new(1, 2), Size = NumberSequence.new(0.8, 2), Transparency = NumberSequence.new(0.4, 1), Lifetime = NumberRange.new(1, 1.6), Acceleration = Vector3.new(0, 2, 0) })
	elseif kind == "rescue" then
		local l = Instance.new("PointLight")
		l.Color = color
		l.Range = 14
		l.Brightness = 3
		l.Parent = chassis
		CollectionService:AddTag(l, "RobotFX")
		CollectionService:AddTag(l, "SirenLight")
	elseif kind == "aura" then
		emitter(under, color, { Rate = 12, Speed = NumberRange.new(0.5, 1.5), Size = NumberSequence.new(1.6, 0), Lifetime = NumberRange.new(0.9, 1.4), Acceleration = Vector3.new(0, 3, 0) })
	elseif kind == "rebirth" then
		emitter(under, color, { Rate = 6, Speed = NumberRange.new(2, 3), Size = NumberSequence.new(0.5, 0), Lifetime = NumberRange.new(1, 1.5), Acceleration = Vector3.new(0, 4, 0), LightEmission = 1 })
		local l = Instance.new("PointLight")
		l.Color = color
		l.Range = 10
		l.Brightness = 1.5
		l.Parent = under
		CollectionService:AddTag(l, "RobotFX")
	elseif kind == "sparkle" then
		emitter(chassis, color, { Rate = 6, Speed = NumberRange.new(0.5, 1), Size = NumberSequence.new(0.4, 0), Lifetime = NumberRange.new(0.8, 1.2), LightEmission = 1 })
	end
end

function RobotService.CargoSlot(slotIndex, capacity)
	-- Her sırayı ayrı ortala. Vinç, Grip ve tank birlikte altı yuva açabilir.
	local columns = math.min(3, math.ceil(capacity / math.ceil(capacity / 3)))
	local row = math.floor((slotIndex - 1) / columns)
	local count = math.min(columns, capacity - row * columns)
	local x = ((slotIndex - 1) % columns - (count - 1) / 2) * 3
	return x, 0.7 + row * 2.6
end

-- Taşınan robotların robot üstündeki yeri
function RobotService.CargoOffset(character, slotIndex, capacity)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local g = groundOffset(humanoid, hrp)
	local x, z = RobotService.CargoSlot(slotIndex, capacity)
	-- kabin üstü 4.1, robot gövdesinin yarı yüksekliği 0.9
	return CFrame.new(x, 4.1 + 0.95 - g, z)
end

-- İstemci bu öznitelikleri okuyup ivme ve dönüş sınırını uygular (Handling)
function RobotService.ApplySpeed(humanoid, speed)
	if not humanoid then
		return
	end
	local char = humanoid.Parent
	if char and char:GetAttribute("BaseSpeed") ~= speed then
		char:SetAttribute("BaseSpeed", speed)
	end
	if math.abs(humanoid.WalkSpeed - speed) > 0.05 then
		humanoid.WalkSpeed = speed
	end
end

function RobotService.ApplyHandling(humanoid, turn, accel)
	local char = humanoid and humanoid.Parent
	if char then
		char:SetAttribute("TurnRate", turn)
		char:SetAttribute("Accel", accel)
	end
end

-- Tırmanma açısı: bundan dik rampada robot kayıp geri iner
function RobotService.ApplyClimb(humanoid, degrees)
	if humanoid then
		humanoid.MaxSlopeAngle = math.clamp(degrees, 1, 89)
	end
end

return RobotService

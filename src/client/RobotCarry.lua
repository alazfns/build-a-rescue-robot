-- Her istemci kendi kamerası için çizer. Ağdan yalnız doğrulanmış robot kimliği gelir.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local me = Players.LocalPlayer
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local Carry = {}
local actors = {}
local playerList = {}
local selected, buildBot
local function ease(t)
	return t*t*(3-2*t)
end

local function destroy(a)
	for _,arm in ipairs(a.arms) do
		if arm.ik then
			arm.ik:Destroy()
			arm.target:Destroy()
		elseif arm.joint.Parent and arm.original then
			arm.joint.Transform = arm.original
		end
	end
	a.model:Destroy()
end

local function create(character, hum, torso, id)
	local r6 = hum.RigType == Enum.HumanoidRigType.R6
	local arms = {}
	for _,name in ipairs({"Left","Right"}) do
		local upper = character:FindFirstChild(name .. (r6 and " Arm" or "UpperArm"))
		local hand = r6 and upper or character:FindFirstChild(name.."Hand")
		local shoulder = r6 and torso:FindFirstChild(name.." Shoulder")
		if not upper or not hand or (r6 and not shoulder) then return end
		table.insert(arms,{side=name == "Left" and -1 or 1, upper=upper, hand=hand, joint=shoulder})
	end
	local model = buildBot(id)
	model.WorldPivot = CFrame.identity
	local center, size = model:GetBoundingBox()
	model.WorldPivot = center
	local scale = math.min(torso.Size.X*0.84/size.X, torso.Size.Z*1.28/size.Z,
		torso.Size.Y*(r6 and 0.95 or 1.28)/size.Y)
	model:ScaleTo(scale)
	local width = size.X*scale
	local reach = torso.Size.Z/2 + size.Z*scale/2 + 0.26*torso.Size.Z
	local height = torso.Size.Y*(r6 and 0.04 or -0.15)
	for _,arm in ipairs(arms) do
		local x = arm.side*(width*0.43 + arm.hand.Size.X*0.31)
		arm.grip = Vector3.new(x,height, -reach)
		if not r6 then
			local target = Instance.new("Attachment")
			target.Name = "CarryTarget"
			target.Position = arm.grip
			target.Parent = torso
			local ik = Instance.new("IKControl")
			ik.Name = "CarryArm"
			ik.Type = Enum.IKControlType.Position
			ik.ChainRoot = arm.upper
			ik.EndEffector = arm.hand
			ik.Target = target
			ik.Weight = 0
			ik.SmoothTime = 0.045
			ik.Parent = hum
			arm.ik, arm.target = ik, target
		else
			-- R6'nın tek parçalı kolu için omuzun yerel eksenine dön.
			local basis = arm.joint:IsA("AnimationConstraint") and arm.joint.Attachment0.CFrame.Rotation or arm.joint.C0.Rotation
			local tilt = math.atan((math.abs(x)-torso.Size.X/2-arm.upper.Size.X/2)/arm.upper.Size.Y)
			arm.pose = basis:Inverse() * CFrame.Angles(math.rad(75),0,arm.side*tilt) * basis
		end
	end
	model.Parent = workspace.CurrentCamera
	return {torso=torso, torsoSize=torso.Size, id=id, arms=arms, model=model,
		offset=Vector3.new(0,height,-reach), phase=0, walk=0, weight=0}
end

-- Animator önceki karedeki R6 pozunu devralmasın.
local function beforeAnimation(dt)
	for pl in pairs(playerList) do
		local char = pl.Character
		local id = selected
		if pl ~= me then id = char and char:GetAttribute("CarriedBot") end
		local a = actors[pl]
		local tracking = char and (id or a)
		local hum = tracking and char:FindFirstChildOfClass("Humanoid")
		local torso = tracking and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
		local ready = torso and char.Parent and hum and hum.Health > 0 and not char:GetAttribute("Driving")
		if a and (not ready or a.torso ~= torso or a.torsoSize ~= torso.Size or (id and a.id ~= id)) then
			destroy(a)
			a, actors[pl] = nil, nil
		end
		if ready and id and not a then
			a = create(char,hum,torso,id)
			actors[pl] = a
		end
		if a then
			a.weight = math.clamp(a.weight + (id and dt/0.23 or -dt/0.16),0,1)
			local speed = (torso.AssemblyLinearVelocity*Vector3.new(1,0,1)).Magnitude
			a.walk = a.walk + (math.clamp(speed/10,0,1)-a.walk)*math.min(1,dt*10)
			a.phase = a.phase + dt*math.min(12,speed*0.6)
			local lift = ease(a.weight)
			a.bob = Vector3.new(0.055*math.sin(a.phase)*a.walk,
				0.055*math.sin(2*a.phase)*a.walk - (1-lift)*0.65,0)*torso.Size.Z
			for _,arm in ipairs(a.arms) do
				if arm.ik then
					arm.target.Position = arm.grip + a.bob
					arm.ik.Weight = lift
				elseif arm.original and arm.joint.Parent then
					arm.joint.Transform = arm.original
					arm.original = nil
				end
			end
			if not id and a.weight <= 0 then
				destroy(a)
				actors[pl] = nil
			end
		end
	end
end

local function poseR6()
	for _,a in pairs(actors) do
		for _,arm in ipairs(a.arms) do
			if arm.joint and arm.joint.Parent then
				arm.original = arm.joint.Transform
				arm.joint.Transform = arm.original:Lerp(arm.pose,ease(a.weight))
			end
		end
	end
end

local function render()
	local camera = workspace.CurrentCamera
	if not camera then return end
	for pl,a in pairs(actors) do
		local frame = a.torso.CFrame * CFrame.new(a.offset+a.bob)
			* CFrame.Angles(0,0,0.045*a.walk*math.sin(a.phase))
		local visible = not a.placing and (camera.CFrame.Position-frame.Position).Magnitude > 1.6
		if pl == me and a.torso.LocalTransparencyModifier > 0.6 then visible = false end
		local parent = visible and camera or nil
		if a.model.Parent ~= parent then a.model.Parent = parent end
		a.model:PivotTo(frame)
	end
end

-- Yalnız sunucunun gerçekten yerleştirdiği modeli hareket ettir. Eski kayıtlar sabit kalır.
local function arrive(model)
	if not model:IsDescendantOf(workspace) or workspace:GetServerTimeNow()-(model:GetAttribute("PlacedAt") or 0) > 1 then return end
	local userId = model:GetAttribute("PlacedBy")
	if not userId then return end
	local pl = Players:GetPlayerByUserId(userId)
	-- Etiket modelin parçalarından önce gelebilir.
	local count = model:GetAttribute("PieceCount") or 1
	local deadline = os.clock()+0.5
	while model.Parent and #model:GetChildren() < count and os.clock() < deadline do
		RunService.PreRender:Wait()
	end
	if not model.Parent or #model:GetChildren() < count then return end
	local a = actors[pl]
	local root = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	if not root or not model:FindFirstChild("Body") then return end
	local finish = model:GetPivot()
	local start = a and a.model:GetPivot() or root.CFrame*CFrame.new(0,0,-1.5)
	if (start.Position-finish.Position).Magnitude > 18 then return end
	-- Elde ve uçuşta aynı robotu iki kez gösterme.
	if a and model.Name == "Bot_" .. a.id then
		a.placing = model
		a.model.Parent = nil
	end
	local t = 0
	while model.Parent and t < 1 do
		local u = ease(t)
		model:ScaleTo(0.36 + u*0.64)
		model:PivotTo(start:Lerp(finish,u) + Vector3.new(0,math.sin(math.pi*u)*1.1,0))
		t = t + RunService.PreRender:Wait()/0.28
	end
	if model.Parent then
		model:ScaleTo(1)
		model:PivotTo(finish)
	end
	if a and a.placing == model then
		a.placing = nil
		a.weight = 0
	end
end

function Carry.start(builder)
	buildBot = builder
	for _, pl in ipairs(Players:GetPlayers()) do playerList[pl] = true end
	Players.PlayerAdded:Connect(function(pl) playerList[pl] = true end)
	RunService.PreAnimation:Connect(beforeAnimation)
	RunService.PreSimulation:Connect(poseR6)
	RunService.PreRender:Connect(render)
	CollectionService:GetInstanceAddedSignal("StandArrival"):Connect(arrive)
	Players.PlayerRemoving:Connect(function(pl)
		playerList[pl] = nil
		if actors[pl] then destroy(actors[pl]) end
		actors[pl] = nil
	end)
end

-- Hızlı seçimlerde ara istekleri birleştir. Son iptal de sunucuya ulaşır.
local sending = false
function Carry.select(id,request)
	if selected == id then return end
	selected = id
	if sending then return end
	sending = true
	task.spawn(function()
		while true do
			local sent = selected
			local ok, res = pcall(request.InvokeServer,request,"CarryBot",sent)
			if sent == selected and (not ok or not res or res.msg ~= "slow_down") then break end
			task.wait(Config.RequestInterval + 0.02)
		end
		sending = false
	end)
end

return Carry

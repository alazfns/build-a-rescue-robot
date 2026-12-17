local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Input = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local Strings = require(game.ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Strings"))
local locale = game:GetService("LocalizationService").RobloxLocaleId:lower():sub(1, 2)
local function label(key, ...)
	return Strings.Get(locale, key, ...)
end

local gui = Instance.new("ScreenGui")
gui.Name = "RescuePreferences"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function rounded(box)
	local corners = Instance.new("UICorner")
	corners.CornerRadius = UDim.new(0, 9)
	corners.Parent = box
end

-- Roblox kendi grafik kalite düzeyini uygular. Ek efektleri düşük seviyede kıs.
local settings = UserSettings():GetService("UserGameSettings")
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")

-- Robot efektleri ("RobotFX" etiketi): performans modunda yerelde kapanır, detayda geri açılır
local isReduced = false
local fxOff = setmetatable({}, { __mode = "k" }) -- bizim kapattıklarımız
local function fxToggle(inst)
	local alpha = inst:GetAttribute("DetailTransparency")
	if alpha and inst:IsA("BasePart") then
		inst.Transparency = isReduced and 0 or alpha
	elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Light") then
		if isReduced then
			if inst.Enabled then
				fxOff[inst] = true
				inst.Enabled = false
			end
		elseif fxOff[inst] then
			fxOff[inst] = nil
			inst.Enabled = true
		end
	end
end
local function fxApply(inst)
	fxToggle(inst)
	for _, d in ipairs(inst:GetDescendants()) do
		fxToggle(d)
	end
end
local tags = {"RobotFX", "WorldFX"}
for _,tag in ipairs(tags) do
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
		task.defer(fxApply, inst)
	end)
end

local function apply()
	local quality = settings.SavedQualityLevel.Value
	local reduced = (quality == 0 and Input.TouchEnabled) or (quality > 0 and quality <= 3)
	isReduced = reduced
	Lighting:SetAttribute("ReducedFX",reduced)
	for _,tag in ipairs(tags) do
		for _,inst in ipairs(CollectionService:GetTagged(tag)) do fxApply(inst) end
	end
	Lighting.GlobalShadows = not reduced
	if bloom then bloom.Enabled = not reduced end
end
settings:GetPropertyChangedSignal("SavedQualityLevel"):Connect(apply)
Input:GetPropertyChangedSignal("TouchEnabled"):Connect(apply)
apply()

local event = Instance.new("Frame")
event.Name = "CommunityProgress"
event.AnchorPoint = Vector2.new(1, 0)
event.Position = UDim2.new(1, -8, 0, 82)
event.Size = UDim2.fromOffset(132, 20)
event.BackgroundColor3 = Color3.fromRGB(27, 37, 57)
event.Parent = gui
rounded(event)
local fill = Instance.new("Frame")
fill.BorderSizePixel = 0
fill.BackgroundColor3 = Color3.fromRGB(37, 123, 103)
fill.Parent = event
rounded(fill)
local caption = Instance.new("TextLabel")
caption.Size = UDim2.fromScale(1, 1)
caption.BackgroundTransparency = 1
caption.TextColor3 = Color3.fromRGB(240, 244, 255)
caption.Font = Enum.Font.GothamBold
caption.TextSize = 11
caption.TextScaled = true
caption.Parent = event
local function updateEvent()
	local goal = workspace:GetAttribute("RescueGoal") or 0
	local count = workspace:GetAttribute("RescueCount") or 0
	event.Visible = goal > 0
	if goal > 0 then
		fill.Size = UDim2.fromScale(math.clamp(count / goal, 0, 1), 1)
		caption.Text = label("community_goal", count, goal)
	end
end
workspace:GetAttributeChangedSignal("RescueCount"):Connect(updateEvent)
workspace:GetAttributeChangedSignal("RescueGoal"):Connect(updateEvent)
updateEvent()

-- Tek yerel renk döngüsü. Düşük kalitede ve uzakta özgün boya korunur.
local painting = {}
task.spawn(function()
	while true do
		task.wait(isReduced and 0.7 or 0.12)
		local camera = workspace.CurrentCamera
		local phase = workspace:GetServerTimeNow() / 9
		for _,part in ipairs(CollectionService:GetTagged("PrismPaint")) do
			local base = part:GetAttribute("PaintBase")
			if base and camera and not isReduced and (camera.CFrame.Position - part.Position).Magnitude < 90 then
				local rgb = Color3.fromHSV((phase + (part:GetAttribute("PaintPhase") or 0)) % 1, 0.78, 1)
				part.Color = base:Lerp(rgb,0.8)
				painting[part] = true
			elseif base and painting[part] then
				part.Color = base
				painting[part] = nil
			end
		end
	end
end)
CollectionService:GetInstanceRemovedSignal("PrismPaint"):Connect(function(part) painting[part] = nil end)

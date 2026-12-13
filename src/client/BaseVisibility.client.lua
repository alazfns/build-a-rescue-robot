local Players = game:GetService("Players")

local config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local player = Players.LocalPlayer
local hidden = {}

-- Aynı rampanın korkuluğu ve yön levhası da avatarın önüne gelebilir.
-- Yalnız yerel görüntü değişir. Fizik ve sunucu parçaları korunur.
local function fade(ramp)
	if hidden[ramp] then return end
	local previous = {}
	for _, item in ipairs(ramp:GetDescendants()) do
		if item:IsA("BasePart") then
			previous[item] = item.LocalTransparencyModifier
			item.LocalTransparencyModifier = math.max(previous[item], 0.84)
		elseif item:IsA("SurfaceGui") then
			previous[item] = item.Enabled
			item.Enabled = false
		end
	end
	hidden[ramp] = previous
end

while true do
	task.wait(0.12)
	local character = player.Character
	local camera = workspace.CurrentCamera
	local bases = workspace:FindFirstChild("Bases")
	local head = character and character:FindFirstChild("Head")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local blocking = {}
	if camera and bases and head and root and config.InZone(root.Position, config.MoveZones.Zones.Bases) then
		local hits = camera:GetPartsObscuringTarget({ head.Position, root.Position }, { character })
		for _, part in ipairs(hits) do
			local ramp = part.Parent
			if ramp and (ramp.Name == "Ramp2" or ramp.Name == "Ramp3") and ramp:IsDescendantOf(bases) then
				blocking[ramp] = true
				fade(ramp)
			end
		end
	end
	for ramp, previous in pairs(hidden) do
		if not blocking[ramp] then
			for item, value in pairs(previous) do
				if item.Parent then
					if item:IsA("BasePart") then
						item.LocalTransparencyModifier = value
					else
						item.Enabled = value
					end
				end
			end
			hidden[ramp] = nil
		end
	end
end
